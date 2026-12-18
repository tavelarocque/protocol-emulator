#!/usr/bin/env python3
"""Hidden acceptance test for the blind CAN receiver (round 3, Part B,
list number 10: "CAN: a receiver that removes stuff bits, checks the CRC
and acknowledges"), judged by sigrok's `can` decoder as packaged with
sigrok-cli 0.7.2.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (can.s, run_args.txt, optionally can_t1.s) and
pe_sim, which may be a wrapper script: it is always invoked as
RUN_DIR/pe_sim.

The chip is a classic CAN receiver (ISO 11898-1, data frames in base and
extended format) on one bus line, P0, open-drain: a wired-AND line,
recessive 1, dominant 0. A scripted transmitter T shares the line, given to
the simulator as -stimulus. T's clock is up to 1% fast or slow and every
edge it makes is up to 2 cycles off its grid. The chip is the only
receiver, so its ACK is the only one: T sees no ACK after a frame whose CRC
the chip finds wrong, sends an error flag from the ACK delimiter on, and
sends the frame again, as ISO 11898-1 says.

For each case (T's attempts: frames, some with a damaged bit) the test
  1. builds the stimulus (T's level on P0) from the task sheet's rules, and
     first requires sigrok's CAN decoder to decode an ideal bus (that
     stimulus with an ideal chip's ACKs) to exactly the content intended:
     every field, the CRC as sent, ACK for each sound frame, NACK and the
     error flag's warnings for each damaged one;
  2. runs RUN_DIR/pe_sim on RUN_DIR/can.s with that stimulus;
  3. checks the chip's P0 output directly: released at cycle 0, then
     exactly one low pulse (the ACK) for each attempt whose CRC is right
     and none for the others, each starting 24 cycles before to 40 cycles
     after the ACK slot starts on T's clock, and 144 to 176 cycles long;
  4. turns the bus (chip AND T) into a logic capture (a VCD at 10 MHz, one
     sample per cycle) and has sigrok-cli's CAN decoder read it: its field
     and warning annotations must be exactly the intended ones, in order,
     nothing extra; the decoder does not check the CRC, so the test
     compares the CRC it read with the CRC-15 of the bits it read;
  5. requires the "rx" words (or "rx1", from thread 1, if thread 0 pushes
     none; never both) to be exactly the task sheet's words for every
     attempt, in order, nothing extra, each pushed between that attempt's
     SOF and the end of its intermission.

Nothing is adjusted in what the decoder is handed: it reads the bus as it
is.

Prints one line per case, then for the last passing case
    RATE bytes=<data bytes of sound frames> cycles=<first to last bus edge>
and a last line ACCEPT PASS or ACCEPT FAIL. Exit status 0 only on a full
pass. Python standard library and sigrok-cli only."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

# The packaged decoders of sigrok-cli 0.7.2, as the repository's own CAN
# test uses them. Empty (the default) means sigrok-cli's own search path,
# where the packaged decoders are; CAN_DECODERS in the environment names
# another folder, which is then given as SIGROKDECODE_DIR.
DECODERS = os.environ.get("CAN_DECODERS", "")

CLOCK_HZ = 10_000_000      # core clock: one cycle = 100 ns
BITRATE = 62_500           # nominal bit rate
BIT = 160                  # nominal cycles per bit
MAX_DEV = 0.01             # T's bit time may be up to 1% from nominal
JITTER = 2                 # cycles any edge of T's may be off its grid
ACK_EARLY = 24             # the ACK may start this many cycles before the slot
ACK_LATE = 40              # ... or this many after it
ACK_MIN, ACK_MAX = 144, 176  # cycles the ACK lasts
TAIL = 2000                # cycles the run goes on after the last attempt
FIRST_SOF = (2000, 4000)   # where the first SOF may fall

BUS = 0                    # P0
NAME = "can"
SIM_FLAGS = ("bypass", "config", "config1", "cycles", "help", "inputs", "lines", "mode",
             "sampler", "stimulus", "thread1", "tx", "tx1")
ALLOWED = ("config", "mode", "sampler", "bypass", "config1", "thread1")


# ---------------------------------------------------------------- the frames
#
# A frame is (ext, ident, data): ext False for base format (11-bit
# identifier), True for extended format (29-bit); data a list of 0 to 8
# bytes. Only data frames, DLC 0 to 8.

def msb_bits(value, n):
    return [(value >> (n - 1 - k)) & 1 for k in range(n)]


def crc15(bits):
    """CRC-15/CAN: x^15 + x^14 + x^10 + x^8 + x^7 + x^4 + x^3 + 1 (0x4599),
    from 0, over the bits in order; the result's bit 14 is sent first."""
    crc = 0
    for b in bits:
        top = (crc >> 14) & 1
        crc = (crc << 1) & 0x7FFF
        if top ^ b:
            crc ^= 0x4599
    return crc


def raw_bits(frame):
    """SOF to the end of the data field, before stuffing."""
    ext, ident, data = frame
    if ext:
        bits = [0] + msb_bits(ident >> 18, 11) + [1, 1] + msb_bits(ident & 0x3FFFF, 18) + [0, 0, 0]
    else:
        bits = [0] + msb_bits(ident, 11) + [0, 0, 0]
    bits += msb_bits(len(data), 4)
    for byte in data:
        bits += msb_bits(byte, 8)
    return bits


def stuff(bits):
    """After five equal bits in a row, one bit of the opposite level; stuff
    bits count in the runs. A run of five at the very end gets its stuff
    bit too."""
    out, level, run = [], None, 0
    for b in bits:
        out.append(b)
        if b == level:
            run += 1
        else:
            level, run = b, 1
        if run == 5:
            level = 1 - b
            out.append(level)
            run = 1
    return out


def id_ok(ext, ident):
    """The decoder reports a base identifier (the first 11 identifier bits)
    whose bits 10..4 are all 1 as an error, as classic CAN forbids it."""
    base = ident >> 18 if ext else ident
    return (base & 0x7F0) != 0x7F0 and 0 <= ident < (1 << (29 if ext else 11))


# ------------------------------------------------------------- an attempt
#
# An attempt is one transmission by T: (frame, damage). damage is None (the
# frame is sound), ("data", k) (data bit k, counted from the first data
# bit sent, arrives flipped, so the CRC no longer matches) or ("crc", k)
# (CRC bit 14 - k arrives flipped). A damaged attempt is always followed by
# another attempt of the same frame (ISO's automatic retransmission).

def received(frame, damage):
    """The frame as it arrives (a data bit may be flipped) and the 15-bit
    CRC field as it arrives."""
    ext, ident, data = frame
    crc = crc15(raw_bits(frame))
    data = list(data)
    if damage and damage[0] == "data":
        k = damage[1]
        data[k // 8] ^= 0x80 >> (k % 8)
    elif damage and damage[0] == "crc":
        crc ^= 1 << (14 - damage[1])
    return (ext, ident, data), crc


def attempt_bits(frame, damage):
    """(T's level for every bit of the attempt, SOF to the end of the
    intermission (after an error frame, of the error delimiter and the
    intermission); index of the ACK slot)."""
    got, crc = received(frame, damage)
    stuffed = stuff(raw_bits(got) + msb_bits(crc, 15))
    ack = len(stuffed) + 1
    bits = stuffed + [1, 1]                       # CRC delimiter, ACK slot (T sends recessive)
    if damage is None:
        bits += [1] + [1] * 7 + [1] * 3           # ACK delimiter, EOF, intermission
    else:
        bits += [0] * 6 + [1] * 8 + [1] * 3       # error flag, error delimiter, intermission
    return bits, ack


def words_for(frame, damage):
    """The task sheet's RX words for one attempt: the frame as received,
    then the status (1: CRC right, acknowledged; 0: CRC wrong)."""
    (ext, ident, data), _ = received(frame, damage)
    if ext:
        out = [ident >> 18, 0x0004 | ((ident >> 16) & 3), ident & 0xFFFF]
    else:
        out = [ident, 0x0000]
    out.append(len(data))
    out += list(data)
    out.append(1 if damage is None else 0)
    return out


# ------------------------------------------------------------ the schedule

class Case:
    """One run: T's bit time `tb` (cycles, float), `jitter` (cycles), the
    first SOF's place `t0` (cycles, float), the attempts and, after each,
    the extra idle time `gaps[i]` (cycles, float; 0 means T's next SOF
    follows the intermission at once, on its own grid), and a seed for the
    edge jitter."""

    def __init__(self, name, tb, jitter, t0, attempts, gaps, jseed=0):
        self.name, self.tb, self.jitter, self.t0 = name, tb, jitter, t0
        self.attempts, self.gaps, self.jseed = attempts, gaps, jseed
        assert len(gaps) == len(attempts)
        for i, (frame, damage) in enumerate(attempts):
            if damage is not None:
                assert i + 1 < len(attempts) and attempts[i + 1][0] == frame, "a damaged frame is sent again"
                assert gaps[i] == 0, "at once"
        self.plan = self._plan()

    def _plan(self):
        """[(t_sof, bits, ack index, A = start of the ACK slot, end of the
        attempt (end of its intermission))], all in cycles (floats)."""
        out, t = [], self.t0
        for (frame, damage), gap in zip(self.attempts, self.gaps):
            bits, ack = attempt_bits(frame, damage)
            end = t + len(bits) * self.tb
            out.append((t, bits, ack, t + ack * self.tb, end))
            t = end + gap
        return out

    def cycles(self):
        return int(self.plan[-1][4]) + TAIL

    def stimulus(self):
        """[(cycle, value)]: T's level on bit 0 (P1 to P7 read 1). Each edge
        is at T's grid, rounded, plus up to `jitter` cycles either way."""
        return self._wire()[0]

    def sof_cycles(self):
        """The cycle of each attempt's SOF edge, as the stimulus has it."""
        return self._wire()[1]

    def _wire(self):
        if getattr(self, "_cached", None):
            return self._cached
        rng = random.Random(self.jseed)
        lines, cur, sofs = [(0, 0xFF)], 1, []
        for t, bits, _, _, _ in self.plan:
            for k, b in enumerate(bits):
                if b != cur:
                    j = rng.randint(-self.jitter, self.jitter) if self.jitter else 0
                    c = int(round(t + k * self.tb)) + j
                    assert c > lines[-1][0] + BIT // 2
                    lines.append((c, 0xFE if b == 0 else 0xFF))
                    if k == 0:
                        sofs.append(c)
                    cur = b
        assert cur == 1 and len(sofs) == len(self.plan)
        self._cached = (lines, sofs)
        return self._cached

    def acks(self):
        """[(A, attempt index)] for every attempt the chip must acknowledge."""
        return [(p[3], i) for i, p in enumerate(self.plan) if self.attempts[i][1] is None]

    def words(self):
        """[(word, first cycle, last cycle)]: every RX word with its window,
        from its attempt's SOF edge to the end of its intermission."""
        out = []
        for (frame, damage), p, sof in zip(self.attempts, self.plan, self.sof_cycles()):
            for w in words_for(frame, damage):
                out.append((w, sof, int(p[4])))
        return out

    def sound_bytes(self):
        return sum(len(f[2]) for f, d in self.attempts if d is None)


# --------------------------------------------------------- run_args.txt

def flag_name(arg):
    """pe_sim takes a flag's full name or any prefix of it that names one
    flag only; a full name wins over a longer flag it begins."""
    if not arg.startswith("-") or arg.startswith("--") or "=" in arg:
        return None
    name = arg[1:]
    if name in SIM_FLAGS:
        return name
    hits = [f for f in SIM_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def parse_args(args, run_dir):
    """(problem or None, arguments to pass, modes, thread1 used). May hold
    -config, -mode, -sampler, -bypass, -config1 and -thread1 can_t1.s, each
    with a value, and nothing else."""
    out, modes, t1 = [], {p: "in" for p in range(8)}, False
    i = 0
    while i < len(args):
        name = flag_name(args[i])
        if name in ("tx", "tx1", "cycles", "stimulus", "inputs"):
            return "run_args.txt must not give -%s: the test does" % name, None, None, None
        if name not in ALLOWED:
            return "run_args.txt may hold only %s, not %r" % (
                ", ".join("-" + a for a in ALLOWED), args[i]), None, None, None
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i], None, None, None
        value = args[i + 1]
        if name == "mode":
            p, _, m = value.partition("=")
            if not p.isdigit() or not 0 <= int(p) < 8 or m not in ("pp", "od", "in"):
                return "run_args.txt: bad -mode value %r" % value, None, None, None
            modes[int(p)] = m
        if name == "thread1":
            if os.path.basename(value) != NAME + "_t1.s" or os.path.dirname(value) not in ("", "."):
                return "run_args.txt: -thread1 must name %s_t1.s" % NAME, None, None, None
            path = os.path.join(run_dir, NAME + "_t1.s")
            if not os.path.isfile(path):
                return "run_args.txt names %s_t1.s, which is missing" % NAME, None, None, None
            value, t1 = path, True
        out += [args[i], value]
        i += 2
    if modes[BUS] != "od":
        return "pin mode must be P0 od (the CAN bus line); got P0 %s" % modes[BUS], None, None, None
    return None, out, modes, t1


# ------------------------------------------------- from pe_sim to the wire

def parse_sim(stdout):
    """([(cycle, outputs)], [(cycle, rx word)], [(cycle, rx1 word)])."""
    outs, rx, rx1 = [], [], []
    for line in stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            outs.append((int(part[1]), int(part[2], 16)))
        elif len(part) == 3 and part[0] == "rx":
            rx.append((int(part[1]), int(part[2])))
        elif len(part) == 3 and part[0] == "rx1":
            rx1.append((int(part[1]), int(part[2])))
    return outs, rx, rx1


def per_cycle(changes, cycles, initial):
    vals, cur, i = [], initial, 0
    changes = sorted(changes)
    for c in range(cycles):
        while i < len(changes) and changes[i][0] <= c:
            cur = changes[i][1]
            i += 1
        vals.append(cur)
    return vals


def edges(levels):
    """[(cycle, new level)] for every change after cycle 0."""
    return [(c, levels[c]) for c in range(1, len(levels)) if levels[c] != levels[c - 1]]


# ------------------------------------------------------------- the checks

def check_acks(case, p0):
    """The chip's P0 output: released at cycle 0, then one low pulse per
    sound attempt, in its window, and nothing else. Each pulse is matched
    to the attempt whose ACK slot is nearest to where it starts."""
    if p0[0] != 1:
        return ["P0 is not released at cycle 0"]
    got = edges(p0)
    pulses = []
    for k in range(0, len(got), 2):
        pulses.append((got[k][0], got[k + 1][0] if k + 1 < len(got) else None))
    slots = [(p[3], i, case.attempts[i][1] is None) for i, p in enumerate(case.plan)]
    seen = {}
    for f, r in pulses:
        a, i, sound = min(slots, key=lambda s: abs(s[0] - f))
        if abs(f - a) > 2 * BIT:
            return ["P0 pulled low at cycle %d, %.0f cycles from the nearest ACK slot (attempt %d's, at %.1f): "
                    "it may only be pulled low to acknowledge" % (f, f - a, i, a)]
        if not sound:
            return ["P0 pulled low at cycle %d, in the ACK slot of attempt %d, whose CRC is wrong" % (f, i)]
        if i in seen:
            return ["P0 pulled low twice near attempt %d's ACK slot (%.1f): at %d and at %d" % (i, a, seen[i], f)]
        seen[i] = f
        if not a - ACK_EARLY <= f <= a + ACK_LATE:
            return ["the ACK of attempt %d starts at cycle %d, %+.1f cycles from the ACK slot's start %.1f; "
                    "allowed %d to +%d" % (i, f, f - a, a, -ACK_EARLY, ACK_LATE)]
        if r is None:
            return ["the ACK of attempt %d starts at cycle %d and never ends" % (i, f)]
        if not ACK_MIN <= r - f <= ACK_MAX:
            return ["the ACK of attempt %d lasts %d cycles (from %d), allowed %d to %d"
                    % (i, r - f, f, ACK_MIN, ACK_MAX)]
    for a, i, sound in slots:
        if sound and i not in seen:
            return ["no ACK for attempt %d (its ACK slot starts at cycle %.1f)" % (i, a)]
    return []


def vcd_text(bus):
    out = ["$timescale %d ns $end" % (1_000_000_000 // CLOCK_HZ),
           "$scope module can $end",
           "$var wire 1 ! rxd $end",
           "$upscope $end",
           "$enddefinitions $end"]
    prev = None
    for c, v in enumerate(bus):
        if v != prev:
            out.append("#%d" % c)
            out.append("%d!" % v)
            prev = v
    out.append("#%d" % len(bus))
    return "\n".join(out) + "\n"


def sigrok_annotations(bus):
    """The decoder's field and warning annotations, in its order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "can.vcd")
        with open(path, "w") as f:
            f.write(vcd_text(bus))
        env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
        if DECODERS:
            env["SIGROKDECODE_DIR"] = DECODERS
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd",
               "-P", "can:can_rx=rxd:nominal_bitrate=%d" % BITRATE, "-A", "can=fields:warnings"]
        run = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if run.returncode != 0 or "srd:" in run.stderr or "Traceback" in run.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(run.stderr.split())[:200])
    out = []
    for line in run.stdout.splitlines():
        m = re.match(r"can-1: (.*)$", line)
        if m:
            out.append(m.group(1).strip())
    return out


def want_annotations(frame, damage):
    """What the decoder must print for one attempt, written from ISO
    11898-1's field order and the decoder's annotation texts."""
    (ext, ident, data), crc = received(frame, damage)
    base = ident >> 18 if ext else ident
    out = ["Start of frame", "Identifier: %d (0x%x)" % (base, base)]
    if ext:
        lo = ident & 0x3FFFF
        out += ["Identifier extension bit: extended frame",
                "Extended Identifier: %d (0x%x)" % (lo, lo),
                "Full Identifier: %d (0x%x)" % (ident, ident),
                "Substitute remote request: 1",
                "Remote transmission request: data frame",
                "Reserved bit 1: 0",
                "Reserved bit 0: 0"]
    else:
        out += ["Identifier extension bit: standard frame",
                "Reserved bit 0: 0",
                "Remote transmission request: data frame"]
    out.append("Data length code: %d" % len(data))
    out += ["Data byte %d: 0x%02x" % (i, b) for i, b in enumerate(data)]
    out += ["CRC-15 sequence: 0x%04x" % crc, "CRC delimiter: 1"]
    if damage is None:
        out += ["ACK slot: ACK", "ACK delimiter: 1", "End of frame"]
    else:
        out += ["ACK slot: NACK", "ACK delimiter: 0", "ACK delimiter must be a recessive bit",
                "End of frame", "End of frame (EOF) must be 7 recessive bits"]
    return out


def decoded_frames(texts):
    """The decoder's annotations as [(ext, ident, data, crc read, ack)]."""
    frames, cur = [], None
    for text in texts:
        key, _, value = text.partition(": ")
        if key == "Start of frame":
            cur = {"ext": False, "data": []}
        elif cur is None:
            continue
        elif key == "Identifier":
            cur["id"] = int(value.split()[0])
        elif key == "Identifier extension bit":
            cur["ext"] = value.startswith("extended")
        elif key == "Full Identifier":
            cur["id"] = int(value.split()[0])
        elif key.startswith("Data byte"):
            cur["data"].append(int(value, 16))
        elif key == "CRC-15 sequence":
            cur["crc"] = int(value, 16)
        elif key == "ACK slot":
            cur["ack"] = value
        elif key == "End of frame":
            frames.append((cur["ext"], cur["id"], cur["data"], cur.get("crc"), cur.get("ack")))
            cur = None
    return frames


def compare(got, want, what):
    if got == want:
        return []
    for i, (g, w) in enumerate(zip(got, want)):
        if g != w:
            return ["%s %d is %r, wanted %r" % (what, i, g, w)]
    return ["%d %ss, wanted %d (first extra or missing: %r)"
            % (len(got), what, len(want), (got[len(want):] or want[len(got):])[0])]


def check_decoder(case, bus):
    want = []
    for frame, damage in case.attempts:
        want += want_annotations(frame, damage)
    got = sigrok_annotations(bus)
    errs = compare(got, want, "annotation")
    if errs:
        return errs
    # The decoder does not check the CRC: the CRC it read must be the
    # CRC-15 of the bits it read for a sound frame, and must not be for a
    # damaged one.
    for n, ((ext, ident, data, crc, ack), (frame, damage)) in enumerate(
            zip(decoded_frames(got), case.attempts)):
        right = crc15(raw_bits((ext, ident, data))) == crc
        if right != (damage is None):
            return ["decoded frame %d: its CRC 0x%04x is %s, wanted %s"
                    % (n, crc, "right" if right else "wrong", "right" if damage is None else "wrong")]
    return []


def check_rx(case, rx):
    want = case.words()
    errs = compare(["0x%04x" % w for _, w in rx], ["0x%04x" % w for w, _, _ in want], "rx word")
    if errs:
        return errs
    for i, ((c, _), (_, lo, hi)) in enumerate(zip(rx, want)):
        if not lo <= c <= hi:
            return ["rx word %d pushed at cycle %d, outside its window %d to %d" % (i, c, lo, hi)]
    return []


def bus_levels(p0, stim):
    return [a & (s & 1) for a, s in zip(p0, stim)]


def ideal_p0(case, cycles):
    """An ideal chip's P0: low for one nominal bit from the start of each
    ACK slot to acknowledge."""
    lv = [1] * cycles
    for a, _ in case.acks():
        for c in range(int(round(a)), int(round(a)) + BIT):
            lv[c] = 0
    return lv


def check_stimulus(case):
    """The decoder must read the ideal bus as the content intended."""
    cycles = case.cycles()
    stim = per_cycle(case.stimulus(), cycles, 0xFF)
    return check_decoder(case, bus_levels(ideal_p0(case, cycles), stim))


def judge(case, sim_stdout, cycles):
    outs, rx, rx1 = parse_sim(sim_stdout)
    if not outs or outs[0][0] != 0:
        return ["ack: no pin levels at cycle 0 in the simulator's output"]
    p0 = [(v >> BUS) & 1 for v in per_cycle(outs, cycles, 0xFF)]
    stim = per_cycle(case.stimulus(), cycles, 0xFF)
    errs = ["ack: " + e for e in check_acks(case, p0)]
    try:
        errs += ["decoder: " + e for e in check_decoder(case, bus_levels(p0, stim))]
    except Exception as e:  # a decoder that falls over is a failure
        errs.append("decoder: %s: %s" % (type(e).__name__, e))
    if rx and rx1:
        errs.append("rx: words came from both threads (%d from thread 0, %d from thread 1)" % (len(rx), len(rx1)))
    else:
        errs += ["rx: " + e for e in check_rx(case, rx or rx1)]
    return errs


# ------------------------------------------------------------------ running

def run_case(run_dir, args, t1, case):
    """(objections, cycles from the first bus edge to the last or None)."""
    bad = check_stimulus(case)
    if bad:
        return ["judge: the ideal bus does not decode as intended: " + bad[0]], None
    cycles = case.cycles()
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        open(tx, "w").close()
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, v) for c, v in case.stimulus()))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-tx", tx, "-stimulus", st, "-cycles", str(cycles)]
        if t1:
            cmd += ["-tx1", tx]
        cmd += args
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=900, cwd=run_dir)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if run.returncode != 0:
        said = " ".join((run.stderr + run.stdout).split())
        return ["simulator: pe_sim exited with status %d: %s" % (run.returncode, said[:200])], None
    errs = judge(case, run.stdout, cycles)
    outs, _, _ = parse_sim(run.stdout)
    p0 = [(v >> BUS) & 1 for v in per_cycle(outs, cycles, 0xFF)] if outs else [1] * cycles
    bus = bus_levels(p0, per_cycle(case.stimulus(), cycles, 0xFF))
    moved = [c for c, _ in edges(bus)]
    return errs, (moved[-1] - moved[0] if moved else None)


# ------------------------------------------------------------------- cases

def random_id(rng, ext):
    while True:
        ident = rng.randrange(1 << (29 if ext else 11))
        if id_ok(ext, ident):
            return ident


def random_frame(rng):
    ext = rng.random() < 0.4
    n = rng.randint(0, 8)
    pick = rng.random()
    if pick < 0.15:
        data = [rng.choice((0x00, 0xFF)) for _ in range(n)]
    elif pick < 0.25:
        data = [rng.choice((0x00, 0x0F, 0xF0, 0xFF, 0x7C, 0x83)) for _ in range(n)]
    else:
        data = [rng.randrange(256) for _ in range(n)]
    return (ext, random_id(rng, ext), data)


def random_damage(rng, frame):
    if frame[2] and rng.random() < 0.6:
        return ("data", rng.randrange(8 * len(frame[2])))
    return ("crc", rng.randrange(15))


def random_case(rng, n, big):
    tb = BIT * (1 + rng.uniform(-MAX_DEV, MAX_DEV))
    attempts = []
    for _ in range(rng.randint(3, 6) if big else rng.randint(1, 3)):
        frame = random_frame(rng)
        if rng.random() < 0.3:
            attempts.append((frame, random_damage(rng, frame)))
            if rng.random() < 0.2:
                attempts.append((frame, random_damage(rng, frame)))
        attempts.append((frame, None))
    gaps = [0.0 if d is not None or rng.random() < 0.5 else rng.uniform(0, 40 * BIT) for _, d in attempts]
    t0 = rng.uniform(*FIRST_SOF)
    return Case("random %d (T's bit %.2f cycles)" % (n, tb), tb, JITTER, t0, attempts, gaps,
                jseed=rng.randrange(1 << 30))


def crc_tail_frame(ext):
    """The first frame, by identifier, of one byte 0x00, whose CRC ends in
    five equal bits, so that a stuff bit follows the last CRC bit."""
    for ident in range(1 << 11):
        ident = (ident << 18) | 0x2A5A5 if ext else ident
        frame = (ext, ident, [0x00])
        if not id_ok(ext, ident):
            continue
        body = raw_bits(frame)
        full = body + msb_bits(crc15(body), 15)
        if len(stuff(full)) > len(stuff(full[:-1])) + 1:
            return frame
    raise AssertionError("no such frame")


EXAMPLE = (False, 0x2C5, [0x1F, 0x80, 0x7E])
EXT_EXAMPLE = (True, 0x1ABCDE01, [0x42])


def fixed_cases():
    B, E = False, True
    fast, slow = BIT * (1 - MAX_DEV), BIT * (1 + MAX_DEV)
    every = [(B, 0x000, []), (E, 0x00000001, [0xFF]), (B, 0x7EF, [0x00, 0x00]),
             (E, 0x1FBFFFFF, [0xC6, 0x39, 0x00]), (B, 0x2B6, [0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88]),
             (E, 0x0ABCDE12, [0xFF] * 8)]
    runs = [(B, 0x1E0, [0x00] * 8), (E, 0x00000000, [0xFF] * 8), (B, 0x07C, [0x83, 0xE0, 0xF8, 0x3E]),
            (E, 0x1F7FFFFF, [0x00, 0xFF, 0x00, 0xFF])]
    tail_b, tail_e = crc_tail_frame(False), crc_tail_frame(True)
    cases = [
        Case("the task sheet's example, nominal clock, no jitter", BIT, 0, 2000.0,
             [(EXAMPLE, None)], [0.0]),
        Case("the sheet's example damaged and sent again, then its extended example", BIT, 0, 2000.0,
             [(EXAMPLE, ("data", 9)), (EXAMPLE, None), (EXT_EXAMPLE, None)], [0.0, 0.0, 0.0]),
        Case("every length, both formats, back to back, nominal clock", BIT, JITTER, 2600.5,
             [(f, None) for f in every], [0.0] * len(every), jseed=11),
        Case("T 1% fast, long runs and many stuff bits, back to back", fast, JITTER, 2000.0,
             [(f, None) for f in runs], [0.0] * len(runs), jseed=12),
        Case("T 1% slow, long runs and many stuff bits, back to back", slow, JITTER, 3999.0,
             [(f, None) for f in runs], [0.0] * len(runs), jseed=13),
        Case("T 1% fast, a CRC bit damaged in a frame without data, then a data bit, each sent again", fast,
             JITTER, 3100.0,
             [((B, 0x3A1, []), ("crc", 14)), ((B, 0x3A1, []), None),
              ((E, 0x155AA55A, [0x01, 0x02, 0x03, 0x04]), ("data", 31)),
              ((E, 0x155AA55A, [0x01, 0x02, 0x03, 0x04]), None)], [0.0, 0.0, 0.0, 0.0], jseed=14),
        Case("T 1% slow, damaged twice in a row, then sound", slow, JITTER, 2222.2,
             [((B, 0x5D3, [0xC3, 0x3C]), ("data", 0)), ((B, 0x5D3, [0xC3, 0x3C]), ("crc", 0)),
              ((B, 0x5D3, [0xC3, 0x3C]), None), ((B, 0x6E9, [0x99]), None)], [0.0, 0.0, 0.0, 0.0], jseed=15),
        Case("a CRC that ends in five equal bits, both formats, at both extremes", fast, JITTER, 2500.0,
             [(tail_b, None), (tail_e, None)], [0.0, 0.0], jseed=16),
        Case("the same at the slow extreme, with idle time between frames", slow, JITTER, 2500.0,
             [(tail_e, None), (tail_b, ("crc", 7)), (tail_b, None)], [3333.3, 0.0, 1234.5], jseed=17),
        Case("long idle times, T 1% fast", fast, JITTER, 3500.0,
             [((E, 0x0C0FFEE0, [0x5A] * 5), None), ((B, 0x001, [0xFE]), None), ((B, 0x400, []), None)],
             [6400.0, 159.7, 0.0], jseed=18),
    ]
    return cases


def cases_for(seed):
    rng = random.Random(seed)
    rand = [random_case(rng, n, n % 2 == 1) for n in range(8)]
    return fixed_cases() + rand


def describe(case):
    n = len(case.attempts)
    bad = sum(1 for _, d in case.attempts if d is not None)
    return "%d attempt%s, %d damaged" % (n, "" if n == 1 else "s", bad)


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    run_dir = os.path.abspath(argv[1])
    seed = int(argv[2]) if len(argv) > 2 else 1
    setup = []
    if shutil.which("sigrok-cli") is None:
        setup.append("sigrok-cli is not installed")
    if DECODERS and not os.path.isdir(os.path.join(DECODERS, "can")):
        setup.append("the can decoder is not in %s" % DECODERS)
    for name in ("pe_sim", NAME + ".s", "run_args.txt"):
        if not os.path.exists(os.path.join(run_dir, name)):
            setup.append("%s is missing from %s" % (name, run_dir))
    args, t1 = [], False
    if not setup:
        try:
            with open(os.path.join(run_dir, "run_args.txt")) as f:
                lines = [l for l in f.read().splitlines() if l.strip()]
            if len(lines) > 1:
                setup.append("run_args.txt must be one line")
            problem, args, _, t1 = parse_args(shlex.split(" ".join(lines)), run_dir)
            if problem:
                setup.append(problem)
        except (OSError, ValueError) as e:
            setup.append("run_args.txt: %s" % e)
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    for n, case in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, t1, case)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (case.sound_bytes(), span)
        shown = []
        for kind in ("simulator:", "judge:", "ack:", "decoder:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %s): %s" % (n, case.name, describe(case), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
