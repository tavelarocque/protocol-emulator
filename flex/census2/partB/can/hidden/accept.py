#!/usr/bin/env python3
"""Hidden acceptance test for the blind CAN transmitting node (decoder `can`,
the one packaged with sigrok-cli 0.7.2).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (can.s, run_args.txt) and pe_sim, which may be a
wrapper script: it is always invoked as RUN_DIR/pe_sim.

The chip is a classic CAN node that transmits (ISO 11898-1, classic CAN
data frames, base and extended format) on one bus line, P0, open-drain:
a wired-AND line, recessive 1, dominant 0. It stuffs the bits, makes the
CRC-15 and arbitrates. Two scripted nodes share the line, given to the
simulator as -stimulus: node B, an ordinary node that transmits frames
of its own and retries those that lose, and node C, which acknowledges
every frame. Everyone works on one bit grid that the task sheet fixes, so
the script lines up.

For each case (the chip's frames and node B's frames) the test
  1. works out the bus schedule the task sheet defines: at every free
     point the chip (while it has frames) and node B (while it has frames)
     both start a frame; the one whose bit is dominant at the first bit
     where the two differ wins, the other one stops sending; the chip
     never sends a lost frame again (single shot), node B does;
  2. builds the TX words of the task sheet and node B and C's stimulus,
     and first requires sigrok's CAN decoder to decode an ideal capture
     of the whole bus (an ideal chip plus that stimulus) to exactly the
     frames that win, so the input is a real CAN bus;
  3. runs RUN_DIR/pe_sim on RUN_DIR/can.s with those words and stimulus;
  4. checks the chip's P0 output directly against the ideal one: the same
     edges, each within +-2 cycles of its ideal place counted from cycle
     0 (no error adds up), and no others. That covers every bit, every
     stuff bit, the CRC, the delimiters, letting go of the line at the
     bit where arbitration is lost, keeping off it until the next free
     point, and staying off it after the last frame;
  5. turns the bus (chip AND nodes B and C) into a logic capture (a VCD at
     10 MHz, one sample per cycle) and has sigrok-cli's CAN decoder read
     it: its field and warning annotations must be exactly the wanted
     ones, in order, nothing extra, no warning. The decoder does not
     check the CRC, so the test recomputes each frame's CRC-15 and
     compares it with the one the decoder read;
  6. requires the "rx" words to be the task sheet's report words (1 for a
     frame that went out, 0 for one that lost arbitration), in order,
     nothing extra, each pushed inside its window.

Nothing is adjusted in what the decoder is handed: it reads the bus as it
is.

Prints one line per case, then for the last passing case
    RATE bytes=<payload bytes> cycles=<cycles from first to last pin change>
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
# test uses them. CAN_DECODERS in the environment overrides the folder; an
# empty value means sigrok-cli's built-in search path.
DECODERS = os.environ.get("CAN_DECODERS", "/usr/share/libsigrokdecode/decoders")

CLOCK_HZ = 10_000_000      # core clock: one cycle = 100 ns
BITRATE = 62_500           # 62.5 kbit/s
BIT = 160                  # cycles per bit
T0 = 2000                  # cycle at which bit slot 0 (the first free point) starts
TOL = 2                    # cycles an edge may be from its place
TAIL = 2000                # cycles the run goes on after the last free point
MAX_CHIP = 6
MAX_B = 4

BUS = 0                    # P0
REQUIRED_MODES = {0: "od"}
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")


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


def arbitration_len(frame):
    """Bits SOF to RTR, before stuffing: 13 in base format, 33 in extended."""
    return 33 if frame[0] else 13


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


def frame_info(frame):
    """(levels of every bit the transmitter sends, SOF to the last EOF bit,
    the transmitter's ACK slot recessive; index of the ACK slot; number of
    stuffed bits up to and including RTR (the arbitration field); CRC)."""
    body = raw_bits(frame)
    crc = crc15(body)
    stuffed = stuff(body + msb_bits(crc, 15))
    arb = len(stuff(body[:arbitration_len(frame)]))
    sent = stuffed + [1, 1, 1] + [1] * 7
    return sent, len(stuffed) + 1, arb, crc


def arbitration_value(frame):
    """What decides arbitration: the bits from SOF to RTR."""
    return tuple(raw_bits(frame)[:arbitration_len(frame)])


def contest(a, b):
    """(winner 'a' or 'b', index in the sent bits of the first bit where the
    two differ). Both are stuffed alike up to that bit, so it is one of the
    arbitration bits of both; the one sending dominant (0) there wins."""
    sa, _, arb_a, _ = frame_info(a)
    sb, _, arb_b, _ = frame_info(b)
    for j, (x, y) in enumerate(zip(sa, sb)):
        if x != y:
            if j >= min(arb_a, arb_b):
                raise ValueError("frames %r and %r do not differ in arbitration" % (a, b))
            return ("a" if x == 0 else "b"), j
    raise ValueError("frames %r and %r are the same" % (a, b))


def schedule(chip, other):
    """The bus, attempt by attempt: [(slot of the free point, winner 'chip'
    or 'B', the winning frame, the chip's frame or None, node B's frame or
    None, bit index where the loser stops or None)], and the slot of the
    last free point (after the last frame's intermission).

    At every free point the chip starts its next frame while it has any;
    node B starts its next frame while it has any. Each frame is SOF to
    EOF; 3 intermission bits follow; the next free point is right after
    them. A chip frame is tried once; node B tries a frame again until it
    goes out."""
    out, slot, ci, bq = [], 0, 0, list(other)
    while ci < len(chip) or bq:
        c = chip[ci] if ci < len(chip) else None
        b = bq[0] if bq else None
        if c is not None and b is not None:
            who, j = contest(c, b)
            winner = "chip" if who == "a" else "B"
        elif c is not None:
            winner, j = "chip", None
        else:
            winner, j = "B", None
        frame = c if winner == "chip" else b
        out.append((slot, winner, frame, c, b, j))
        if c is not None:
            ci += 1
        if winner == "B":
            bq.pop(0)
        sent, _, _, _ = frame_info(frame)
        slot += len(sent) + 3
    return out, slot


def start(slot):
    """Cycle at which bit slot `slot` starts."""
    return T0 + BIT * slot


def run_cycles(chip, other):
    return start(schedule(chip, other)[1]) + TAIL


def sent_bytes(chip, other):
    sched, _ = schedule(chip, other)
    return sum(len(f[2]) for f in sched if f[1] == "chip")


def id_ok(ext, ident):
    """The decoder reports a base identifier (the first 11 identifier bits)
    whose bits 10..4 are all 1 as an error, as classic CAN forbids it."""
    base = ident >> 18 if ext else ident
    return (base & 0x7F0) != 0x7F0 and 0 <= ident < (1 << (29 if ext else 11))


# ------------------------------------------------------- the host interface

def tx_words(chip):
    """The task sheet's TX words, frame after frame: a control word (DLC in
    bits 3..0, bit 7 set for extended format), the identifier (base: one
    word, bits 10..0; extended: ID bits 28..16 in bits 12..0, then ID bits
    15..0), then the data bytes two to a word, the first in bits 15..8
    (an odd last byte with 0 in bits 7..0). Payload only."""
    words = []
    for ext, ident, data in chip:
        words.append((0x80 if ext else 0) | len(data))
        if ext:
            words += [ident >> 16, ident & 0xFFFF]
        else:
            words.append(ident)
        for k in range(0, len(data), 2):
            words.append((data[k] << 8) | (data[k + 1] if k + 1 < len(data) else 0))
    return words


def rx_words(chip, other):
    """One word per chip frame: 1 if it went out, 0 if it lost arbitration."""
    sched, _ = schedule(chip, other)
    return [1 if a[1] == "chip" else 0 for a in sched if a[3] is not None]


def rx_windows(chip, other):
    """[(first cycle, last cycle)] in which each report word may be pushed:
    from the start of that frame's SOF to the next free point."""
    sched, last = schedule(chip, other)
    slots = [a[0] for a in sched] + [last]
    return [(start(slots[i]), start(slots[i + 1]))
            for i, a in enumerate(sched) if a[3] is not None]


# ------------------------------------------------------------ the levels

def ideal_chip_levels(chip, other, cycles):
    """The chip's ideal P0 output, one value per cycle."""
    sched, _ = schedule(chip, other)
    lv = [1] * cycles
    for slot, winner, frame, c, b, j in sched:
        if c is None:
            continue
        sent, _, _, _ = frame_info(c)
        n = len(sent) if winner == "chip" else j
        for k in range(n):
            if sent[k] == 0:
                for t in range(start(slot + k), start(slot + k + 1)):
                    lv[t] = 0
    return lv


def stimulus(chip, other):
    """[(cycle, levels)]: nodes B and C on the line, bit 0 of each value
    (P1 to P7 read 1). Node B sends its frame from each free point at which
    it has one, up to the bit where it loses; node C pulls the line low
    for the ACK slot of every frame that goes out. Both change the line
    exactly at bit boundaries."""
    sched, last = schedule(chip, other)
    level = {}
    for slot, winner, frame, c, b, j in sched:
        if b is not None:
            sent, _, _, _ = frame_info(b)
            n = len(sent) if winner == "B" else j
            for k in range(n):
                if sent[k] == 0:
                    level[slot + k] = 0
        _, ack, _, _ = frame_info(frame)
        level[slot + ack] = 0
    lines, cur = [(0, 0xFF)], 1
    for s in range(last + 1):
        v = level.get(s, 1)
        if v != cur:
            lines.append((start(s), 0xFE if v == 0 else 0xFF))
            cur = v
    return lines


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


# -------------------------------------------------------- run_args.txt

def flag_name(arg):
    if not arg.startswith("-"):
        return None
    name = arg.lstrip("-")
    hits = [name] if name in SIM_FLAGS else [f for f in SIM_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else (pe_sim takes any unambiguous prefix of a flag's name)."""
    i = 0
    while i < len(args):
        name = flag_name(args[i])
        if name in ("tx", "cycles", "stimulus", "inputs"):
            return "run_args.txt must not give -%s: the test does" % name
        if name not in ("config", "mode"):
            return "run_args.txt may hold only -config and -mode flags, not %r" % args[i]
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        i += 2
    return None


def modes_of(args):
    modes = {p: "in" for p in range(8)}
    for i in range(0, len(args) - 1, 2):
        if flag_name(args[i]) == "mode":
            p, _, m = args[i + 1].partition("=")
            if m not in ("pp", "od", "in") or not 0 <= int(p) < 8:
                raise ValueError(args[i + 1])
            modes[int(p)] = m
    return modes


def modes_problem(modes):
    bad = ["P%d=%s" % (p, modes[p]) for p, m in REQUIRED_MODES.items() if modes[p] != m]
    if bad:
        return "pin mode must be P0 od (the CAN bus line); got " + ", ".join(bad)
    return None


# ------------------------------------------------- from pe_sim to the wire

def parse_sim(stdout):
    """([(cycle, outputs)], [(cycle, rx word)])."""
    outs, rx = [], []
    for line in stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            outs.append((int(part[1]), int(part[2], 16)))
        elif len(part) == 3 and part[0] == "rx":
            rx.append((int(part[1]), int(part[2])))
    return outs, rx


# ------------------------------------------------------------- the checks

def check_waveform(chip, other, p0):
    """The chip's P0 output against the ideal one."""
    cycles = len(p0)
    ideal = ideal_chip_levels(chip, other, cycles)
    if p0[0] != 1:
        return ["P0 is not released at cycle 0"]
    got, want = edges(p0), edges(ideal)
    sched, _ = schedule(chip, other)

    def where(cycle):
        for slot, winner, frame, c, b, j in reversed(sched):
            if cycle >= start(slot) - TOL:
                k = (cycle - start(slot)) // BIT
                return "attempt at slot %d (chip %s), bit %d of it" % (
                    slot, "absent" if c is None else ("sends" if winner == "chip" else "loses at bit %d" % j), k)
        return "before the first free point"

    for i, (w, g) in enumerate(zip(want, got)):
        if g[1] != w[1] or abs(g[0] - w[0]) > TOL:
            return ["P0 edge %d %s at cycle %d, wanted %s at %d (+-%d): %s"
                    % (i, "rises" if g[1] else "falls", g[0], "a rise" if w[1] else "a fall",
                       w[0], TOL, where(w[0]))]
    if len(got) != len(want):
        if len(got) > len(want):
            extra = got[len(want)]
            return ["P0 has %d edges, wanted %d: an extra %s at cycle %d (%s)"
                    % (len(got), len(want), "rise" if extra[1] else "fall", extra[0], where(extra[0]))]
        miss = want[len(got)]
        return ["P0 has %d edges, wanted %d: the %s at cycle %d is missing (%s)"
                % (len(got), len(want), "rise" if miss[1] else "fall", miss[0], where(miss[0]))]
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


def want_annotations(frame):
    """What the decoder must print for one frame that goes out and is
    acknowledged, written from ISO 11898-1's field order and the
    decoder's annotation texts; the CRC is checked separately."""
    ext, ident, data = frame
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
    out += ["CRC-15 sequence: 0x%04x" % crc15(raw_bits(frame)),
            "CRC delimiter: 1", "ACK slot: ACK", "ACK delimiter: 1", "End of frame"]
    return out


def compare(got, want, what):
    if got == want:
        return []
    for i, (g, w) in enumerate(zip(got, want)):
        if g != w:
            return ["%s %d is %r, wanted %r" % (what, i, g, w)]
    return ["%d %ss, wanted %d (first extra or missing: %r)"
            % (len(got), what, len(want), (got[len(want):] or want[len(got):])[0])]


def check_decoder(chip, other, bus):
    sched, _ = schedule(chip, other)
    want = []
    for a in sched:
        want += want_annotations(a[2])
    got = sigrok_annotations(bus)
    return compare(got, want, "annotation")


def check_rx(chip, other, rx):
    errs = compare(["%d" % w for _, w in rx], ["%d" % w for w in rx_words(chip, other)], "rx word")
    if errs:
        return errs
    for i, ((c, _), (lo, hi)) in enumerate(zip(rx, rx_windows(chip, other))):
        if not lo <= c <= hi:
            return ["rx word %d pushed at cycle %d, outside its window %d to %d" % (i, c, lo, hi)]
    return []


def bus_levels(p0, stim):
    return [a & (s & 1) for a, s in zip(p0, stim)]


def check_stimulus(chip, other):
    """The decoder must read the ideal bus (an ideal chip plus the
    stimulus) as the frames that win: the scripted nodes are real CAN."""
    cycles = run_cycles(chip, other)
    p0 = ideal_chip_levels(chip, other, cycles)
    stim = per_cycle(stimulus(chip, other), cycles, 0xFF)
    return check_decoder(chip, other, bus_levels(p0, stim))


def judge(chip, other, sim_stdout, cycles):
    outs, rx = parse_sim(sim_stdout)
    if not outs or outs[0][0] != 0:
        return ["waveform: no pin levels at cycle 0 in the simulator's output"]
    p0 = [(v >> BUS) & 1 for v in per_cycle(outs, cycles, 0xFF)]
    stim = per_cycle(stimulus(chip, other), cycles, 0xFF)
    errs = ["waveform: " + e for e in check_waveform(chip, other, p0)]
    try:
        errs += ["decoder: " + e for e in check_decoder(chip, other, bus_levels(p0, stim))]
    except Exception as e:  # a decoder that falls over is a failure
        errs.append("decoder: %s: %s" % (type(e).__name__, e))
    errs += ["rx: " + e for e in check_rx(chip, other, rx)]
    return errs


# ------------------------------------------------------------------ running

def run_case(run_dir, args, chip, other):
    """(objections, cycles from the first pin change to the last or None)."""
    bad = check_stimulus(chip, other)
    if bad:
        return ["judge: the ideal bus does not decode: " + bad[0]], None
    cycles = run_cycles(chip, other)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("0x%04x\n" % w for w in tx_words(chip)))
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, v) for c, v in stimulus(chip, other)))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "can.s"),
               "-tx", tx, "-stimulus", st, "-cycles", str(cycles)] + args
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if run.returncode != 0:
        said = " ".join(run.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (run.returncode, said[:200])], None
    outs, _ = parse_sim(run.stdout)
    moved = [c for c, _ in outs[1:]]
    return judge(chip, other, run.stdout, cycles), (moved[-1] - moved[0] if moved else None)


# ------------------------------------------------------------------- cases

def random_id(rng, ext):
    while True:
        ident = rng.randrange(1 << (29 if ext else 11))
        if id_ok(ext, ident):
            return ident


def random_frame(rng, ext=None):
    if ext is None:
        ext = rng.random() < 0.4
    n = rng.randint(0, 8)
    pick = rng.random()
    if pick < 0.15:
        data = [rng.choice((0x00, 0xFF)) for _ in range(n)]
    else:
        data = [rng.randrange(256) for _ in range(n)]
    return (ext, random_id(rng, ext), data)


def near(rng, frame):
    """A frame for node B whose arbitration field is close to `frame`'s: the
    same identifier with one or two bits changed, or the same base
    identifier in the other format."""
    ext, ident, _ = frame
    n = rng.randint(0, 8)
    data = [rng.randrange(256) for _ in range(n)]
    for _ in range(100):
        r = rng.random()
        if r < 0.25:
            e2 = not ext
            base = ident >> 18 if ext else ident
            new = (base << 18) | rng.randrange(1 << 18) if e2 else base
        else:
            e2 = ext
            width = 29 if ext else 11
            new = ident ^ (1 << rng.randrange(width))
            if rng.random() < 0.3:
                new ^= 1 << rng.randrange(width)
        if id_ok(e2, new) and arbitration_value((e2, new, [])) != arbitration_value(frame):
            return (e2, new, data)
    return random_frame(rng)


def valid(chip, other):
    try:
        schedule(chip, other)
        return True
    except ValueError:
        return False


def random_case(rng, big):
    while True:
        chip = [random_frame(rng) for _ in range(rng.randint(1, MAX_CHIP if big else 3))]
        other = []
        for _ in range(rng.randint(0, MAX_B if big else 2)):
            other.append(near(rng, rng.choice(chip)) if rng.random() < 0.7 else random_frame(rng))
        if valid(chip, other):
            return chip, other


def cases_for(seed):
    """(name, chip frames, node B frames): fixed cases, then seeded random
    ones."""
    B, E = False, True
    fixed = [
        ("the task sheet's example", [(B, 0x0A5, [0x81, 0x00])], []),
        ("every length, both formats, no contest",
         [(B, 0x000, []), (E, 0x00000001, [0xFF]), (B, 0x7EF, [0x00, 0x00]),
          (E, 0x1FBFFFFF, [0xAA, 0x55, 0x00]), (B, 0x2B6, [0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88]),
          (E, 0x0ABCDE12, [0xFF] * 8)], []),
        ("lost at the first identifier bit, then sent",
         [(B, 0x400, [0x01]), (B, 0x401, [0x02])], [(B, 0x000, [0xFF, 0xFF])]),
        ("lost at the last identifier bit, after stuff bits",
         [(B, 0x001, [0x00]), (E, 0x00000000, [])], [(B, 0x000, [0x00])]),
        ("won, and node B goes after",
         [(B, 0x0E6, [0x12, 0x34])], [(B, 0x0EE, [0xCA, 0xFE]), (E, 0x12345678, [0x99])]),
        ("lost at SRR, an extended frame against a base one with the same base identifier",
         [(E, (0x155 << 18) | 0x3FFFF, [0x5A]), (B, 0x155, [0xA5])], [(B, 0x155, [0x00])]),
        ("lost deep in the identifier extension",
         [(E, 0x10000003, [0x7E]), (E, 0x10000002, [])], [(E, 0x10000002, [0x81])]),
        ("lost three times in a row, node B retrying",
         [(B, 0x300, [0xFF]), (B, 0x380, [0x00]), (B, 0x3C0, []), (B, 0x100, [0x01])],
         [(B, 0x200, [0x0F]), (B, 0x2FF, [0xF0]), (E, (0x0C0 << 18) | 5, [0x33, 0x44])]),
        ("a CRC that ends in five equal bits", None, []),
    ]
    fixed[-1] = (fixed[-1][0], [trailing_stuff_frame()], [])
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        chip, other = random_case(rng, n % 2 == 1)
        rand.append(("random %d" % n, chip, other))
    return fixed + rand


def trailing_stuff_frame():
    """The first base frame, by identifier, of one byte 0x00, whose stuffed
    bits end with a stuff bit after the last CRC bit."""
    for ident in range(0x800):
        frame = (False, ident, [0x00])
        if not id_ok(False, ident):
            continue
        body = raw_bits(frame)
        full = body + msb_bits(crc15(body), 15)
        if len(stuff(full)) > len(stuff(full[:-1])) + 1:
            return frame
    raise AssertionError("no such frame")


def describe(chip, other):
    sched, _ = schedule(chip, other)
    lost = sum(1 for a in sched if a[3] is not None and a[1] != "chip")
    return "%d chip frame%s, %d lost; %d node B frame%s" % (
        len(chip), "" if len(chip) == 1 else "s", lost, len(other), "" if len(other) == 1 else "s")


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
    for name in ("pe_sim", "can.s", "run_args.txt"):
        if not os.path.exists(os.path.join(run_dir, name)):
            setup.append("%s is missing from %s" % (name, run_dir))
    args = []
    if not setup:
        try:
            with open(os.path.join(run_dir, "run_args.txt")) as f:
                lines = [l for l in f.read().splitlines() if l.strip()]
            if len(lines) > 1:
                setup.append("run_args.txt must be one line")
            args = shlex.split(" ".join(lines))
        except (OSError, ValueError) as e:
            setup.append("run_args.txt: %s" % e)
        problem = args_problem(args)
        if problem:
            setup.append(problem)
        else:
            try:
                problem = modes_problem(modes_of(args))
                if problem:
                    setup.append(problem)
            except (ValueError, KeyError) as e:
                setup.append("run_args.txt: bad -mode value (%s)" % e)
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    for n, (name, chip, other) in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, chip, other)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (sent_bytes(chip, other), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %s): %s" % (n, name, describe(chip, other), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
