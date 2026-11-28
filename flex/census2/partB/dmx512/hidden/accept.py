#!/usr/bin/env python3
"""Hidden acceptance test for the blind DMX512 transmitter firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (dmx512.s, run_args.txt) and pe_sim, which may be
a wrapper script: it is always invoked as RUN_DIR/pe_sim. The task sheet
fixes what the TX words mean, and this test builds them itself.

For each case (a list of packets, each a start code and its data slots)
the test
  1. builds the TX words the task sheet defines: one word per byte, the
     start code first, bits 7..0 the byte, bit 8 set on the last byte of a
     packet, the rest 0,
  2. runs RUN_DIR/pe_sim on RUN_DIR/dmx512.s with those words and the flags
     in run_args.txt (only -config and -mode; P0 must be push-pull),
  3. turns the printed changes of P0 into a logic capture (VCD, one sample
     per core clock cycle, 50 MHz), cuts it at the fall that begins each
     BREAK (a low run of more than 88 us), and has sigrok-cli's packaged
     `dmx512` decoder read each packet on its own, from its BREAK's fall to
     the next BREAK's fall. Each must decode as Break, MAB, then exactly
     the packet's bytes as start code and channels 1..n, in order, with no
     "Invalid" annotation, and there must be one such packet per packet
     sent,
  4. checks, from the pin changes themselves, every limit of the task
     sheet: the BREAK and MAB lengths, every edge of every slot within 4
     cycles of its ideal place counted from that slot's start-bit fall,
     both stop bits, the MTBF and the MBB (4 cycles at least), BREAK to BREAK, the first BREAK by
     cycle 50,000, and no edge anywhere else.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<payload bytes, start codes included> cycles=<P0's first change to its last>
(none if no case passed), and a last line, ACCEPT PASS or ACCEPT FAIL. The
exit status is 0 only on a full pass. Python standard library and
sigrok-cli only. Written apart from the firmware and kept from its author.

The decoder is sigrok-cli 0.7.2's packaged one. DMX512_DECODERS in the
environment, if set, names a folder to use as SIGROKDECODE_DIR instead."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

DECODERS = os.environ.get("DMX512_DECODERS", "")   # "" = the packaged decoders

CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
BIT = 200                    # 4 us a bit at 250 kbit/s
SLOT = 11 * BIT              # start bit, 8 data bits, 2 stop bits: 2200 cycles
TOL = 4                      # cycles an edge in a slot may be from its ideal place
BREAK_MIN, BREAK_MAX = 4_600, 50_000      # 92 us to 1 ms
MAB_MIN, MAB_MAX = 600, 50_000            # 12 us to 1 ms
MARK_MIN = 4                              # MTBF and MBB at least 4 cycles (80 ns)
MTBF_MAX = 5_000                          # 100 us
MBB_MAX = 100_000                         # 2 ms
B2B_MIN = 60_200                          # 1204 us, BREAK fall to BREAK fall
START_MAX = 50_000                        # first BREAK's fall, at the latest
MAX_SLOTS = 512              # data slots in a packet, 0 to this
MAX_PACKETS = 5              # packets in one run
LAST = 0x100                 # bit 8 of a TX word: the last byte of a packet
DECODER_BREAK = 88 * CLOCK_HZ // 1_000_000  # the decoder takes a low run longer
                                            # than 88 us as a BREAK: 4400 cycles
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")  # pe_sim run's
PIN = 0                      # P0
DECODER = "dmx512:dmx=P0"
NAME = "dmx512"


# ---------------------------------------------------------------- the code

def slot_bits(byte):
    """The 11 bits of a slot: start bit 0, the byte LSB first, two stop bits 1."""
    return [0] + [(byte >> k) & 1 for k in range(8)] + [1, 1]


def slot_edges(byte):
    """Where the edges inside one slot belong, in cycles after its start-bit
    fall (the fall itself is offset 0 and is listed): wherever two
    neighbouring bits differ, the line high before the slot."""
    bits = [1] + slot_bits(byte)
    return [BIT * (i - 1) for i in range(1, len(bits)) if bits[i] != bits[i - 1]]


# ------------------------------------------------------- the host interface

def tx_words(packets):
    """The TX words of one run, as the task sheet defines them: one word per
    byte in order, the start code first, the byte in bits 7..0, bit 8 set on
    the last byte of each packet, every other bit 0. Payload only."""
    words = []
    for packet in packets:
        for i, byte in enumerate(packet):
            words.append(byte | (LAST if i == len(packet) - 1 else 0))
    return words


def flag_name(arg):
    """The pe_sim flag an argument names (any unambiguous prefix), or None."""
    if not arg.startswith("-") or len(arg) < 2:
        return None
    name = arg[1:]
    hits = [name] if name in SIM_FLAGS else [f for f in SIM_FLAGS if f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else; P0 must end up push-pull."""
    i = 0
    while i < len(args):
        name = flag_name(args[i])
        if name in ("tx", "cycles", "stimulus", "inputs"):
            return "run_args.txt must not give -%s: the test does or does not use it" % name
        if name not in ("config", "mode"):
            return "run_args.txt may hold only -config and -mode flags, not %r" % args[i]
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        i += 2
    try:
        modes = modes_of(args)
    except ValueError as e:
        return "run_args.txt: bad -mode value %s" % e
    if modes[PIN] != "pp":
        return "run_args.txt must make P0 push-pull (it is %s)" % modes[PIN]
    return None


def modes_of(args):
    """{pin: mode} from the -mode flags (pe_sim's default is input)."""
    modes = {p: "in" for p in range(8)}
    for i in range(0, len(args) - 1, 2):
        if flag_name(args[i]) == "mode":
            p, _, m = args[i + 1].partition("=")
            if m not in ("pp", "od", "in") or not p.isdigit() or not 0 <= int(p) < 8:
                raise ValueError(repr(args[i + 1]))
            modes[int(p)] = m
    return modes


# ------------------------------------------------- from pe_sim to a capture

def p0_changes(sim_stdout):
    """[(cycle, level)] of P0 from pe_sim's "pins CYCLE XX" lines: the level
    at the first line, then only the cycles at which it changed."""
    out = []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            cycle, level = int(part[1]), (int(part[2], 16) >> PIN) & 1
            if not out or out[-1][1] != level:
                out.append((cycle, level))
    return out


def level_at(changes, t):
    lv = changes[0][1]
    for c, v in changes:
        if c > t:
            break
        lv = v
    return lv


def write_vcd(path, changes, start, end):
    """Samples start to end of the capture, renumbered from 0."""
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! P0 $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        f.write("#0\n%d!\n" % level_at(changes, start))
        for cycle, level in changes:
            if start < cycle < end:
                f.write("#%d\n%d!\n" % (cycle - start, level))
        f.write("#%d\n" % (end - start))


def sigrok_annotations(changes, start, end):
    """sigrok's dmx512 decoder on one stretch of the capture: its
    annotations' texts, in order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "p0.vcd")
        write_vcd(path, changes, start, end)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER,
               "-A", "dmx512", "--protocol-decoder-samplenum"]
        env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
        if DECODERS:
            env["SIGROKDECODE_DIR"] = DECODERS
        else:
            env.pop("SIGROKDECODE_DIR", None)
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=900, env=env)
    if out.returncode != 0:
        raise RuntimeError("sigrok-cli failed: " + " ".join(out.stderr.split())[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append(m.group(3).strip())
    return found


# ------------------------------------------------------------ the two checks

def decoder_breaks(changes):
    """The falls that begin a low run longer than the decoder's 88 us."""
    out = []
    for (c, v), nxt in zip(changes, changes[1:] + [None]):
        if v == 0 and c > 0 and nxt is not None and nxt[0] - c > DECODER_BREAK:
            out.append(c)
        elif v == 0 and c > 0 and nxt is None:
            out.append(c)   # a line left low at the end: let the decoder see it
    return out


def decoded_packet(names):
    """(bytes the decoder read, objections) for one packet's annotations."""
    errs, got = [], []
    if names[:2] != ["Break", "MAB"]:
        errs.append("the decoder's packet does not open with Break, MAB (%s)" % ", ".join(names[:3]))
    labels = []
    for n in names:
        if "nvalid" in n:
            errs.append("the decoder said %r" % n)
        m = re.match(r"(\d+) / 0x([0-9a-f]+)$", n)
        if m:
            got.append(int(m.group(1)))
        if n == "Start code" or n.startswith("Channel "):
            labels.append(n)
    want_labels = ["Start code"] + ["Channel %d" % k for k in range(1, len(got))]
    if labels != want_labels:
        errs.append("the decoder's slot labels are not Start code, Channel 1.. in order")
    if names.count("Break") != 1 or names.count("MAB") != 1:
        errs.append("the decoder saw %d Breaks and %d MABs in one packet"
                    % (names.count("Break"), names.count("MAB")))
    if names.count("Start bit") != len(got) or names.count("Stop bit") != 2 * len(got):
        errs.append("the decoder's start and stop bits do not match its %d slots" % len(got))
    return got, errs


def check_decoder(packets, changes, cycles):
    """Each packet, shown to the decoder on its own, must decode to exactly
    its bytes, and there must be no more and no fewer packets."""
    errs = []
    breaks = decoder_breaks(changes)
    if len(breaks) != len(packets):
        errs.append("%d BREAKs on the line (low runs over 88 us), wanted %d"
                    % (len(breaks), len(packets)))
    for k, b in enumerate(breaks):
        end = breaks[k + 1] if k + 1 < len(breaks) else cycles
        got, e = decoded_packet(sigrok_annotations(changes, b, end))
        errs += ["packet %d: %s" % (k, x) for x in e]
        if k < len(packets) and got != packets[k]:
            n = min(len(got), len(packets[k]))
            i = next((i for i in range(n) if got[i] != packets[k][i]), n)
            if i < n:
                errs.append("packet %d: slot %d decoded as 0x%02x, sent 0x%02x"
                            % (k, i, got[i], packets[k][i]))
            else:
                errs.append("packet %d: %d slots decoded, %d sent" % (k, len(got), len(packets[k])))
        elif k >= len(packets):
            errs.append("packet %d decoded but never sent (%d slots)" % (k, len(got)))
    return errs


def check_waveform(packets, changes, cycles):
    """Every limit of the task sheet, on P0's own edges."""
    if not changes or changes[0][0] != 0:
        return ["no level for P0 at cycle 0 in the simulator's output"]
    if changes[0][1] != 1:
        return ["P0 is low at cycle 0 (a push-pull pin starts high)"]
    edges = changes[1:]
    i = 0                      # next edge to account for

    def nxt():
        return edges[i] if i < len(edges) else None

    prev_break = None
    last_slot = None           # start-bit fall of the previous slot
    for k, packet in enumerate(packets):
        e = nxt()
        if e is None:
            return ["packet %d: no BREAK (the line has no more edges)" % k]
        b = e[0]               # an edge after high: a fall
        if k == 0:
            if b > START_MAX:
                return ["the first BREAK begins at cycle %d, limit %d" % (b, START_MAX)]
        else:
            if b - last_slot < SLOT + MARK_MIN:
                return ["packet %d: its BREAK falls %d cycles after the last slot's start bit, "
                        "at least %d wanted" % (k, b - last_slot, SLOT + MARK_MIN)]
            if b - last_slot - SLOT > MBB_MAX:
                return ["packet %d: MBB of %d cycles before its BREAK, at most %d"
                        % (k, b - last_slot - SLOT, MBB_MAX)]
            if b - prev_break < B2B_MIN:
                return ["packet %d: BREAK to BREAK %d cycles, at least %d" % (k, b - prev_break, B2B_MIN)]
        i += 1
        e = nxt()
        if e is None:
            return ["packet %d: the BREAK never ends" % k]
        brk = e[0] - b
        if not BREAK_MIN <= brk <= BREAK_MAX:
            return ["packet %d: BREAK of %d cycles, limits %d to %d" % (k, brk, BREAK_MIN, BREAK_MAX)]
        i += 1
        e = nxt()
        if e is None:
            return ["packet %d: no slot after the MAB" % k]
        mab = e[0] - (b + brk)
        if not MAB_MIN <= mab <= MAB_MAX:
            return ["packet %d: MAB of %d cycles, limits %d to %d" % (k, mab, MAB_MIN, MAB_MAX)]
        for j, byte in enumerate(packet):
            s = nxt()[0]
            if j > 0:
                if s - last_slot < SLOT + MARK_MIN:
                    return ["packet %d slot %d: start bit falls %d cycles after the previous "
                            "slot's, at least %d wanted" % (k, j, s - last_slot, SLOT + MARK_MIN)]
                if s - last_slot - SLOT > MTBF_MAX:
                    return ["packet %d slot %d: MTBF of %d cycles before it, at most %d"
                            % (k, j, s - last_slot - SLOT, MTBF_MAX)]
            want = slot_edges(byte)
            got = edges[i:i + len(want)]
            if len(got) < len(want):
                return ["packet %d slot %d: the line stops moving inside the slot" % (k, j)]
            for n, ((c, _), w) in enumerate(zip(got, want)):
                if abs(c - s - w) > TOL:
                    return ["packet %d slot %d (0x%02x): edge %d is %d cycles after its start bit, "
                            "ideal %d (limit +-%d)" % (k, j, byte, n, c - s, w, TOL)]
            i += len(want)
            last_slot = s
            e = nxt()
            if e is not None and e[0] - s < SLOT + MARK_MIN:
                return ["packet %d slot %d (0x%02x): an edge %d cycles after its start bit, "
                        "inside the slot where none belongs" % (k, j, byte, e[0] - s)]
            if j + 1 < len(packet) and e is None:
                return ["packet %d: the line stops after slot %d of %d" % (k, j, len(packet))]
        prev_break = b
    if i < len(edges):
        return ["an edge at cycle %d after the last packet, which nothing sent asks for"
                % edges[i][0]]
    if cycles - last_slot < SLOT:
        return ["the run ended before the last slot's stop bits"]
    return []


def judge(packets, sim_stdout, cycles):
    """Every objection to one run, each marked with the check that made it."""
    changes = p0_changes(sim_stdout)
    errs = ["waveform: " + e for e in check_waveform(packets, changes, cycles)]
    if changes and changes[0][0] == 0:
        try:
            errs += ["decoder: " + e for e in check_decoder(packets, changes, cycles)]
        except Exception as e:  # a decoder that falls over is a failure
            errs.append("decoder: %s: %s" % (type(e).__name__, e))
    return errs


# ------------------------------------------------------------------ running

def run_cycles(packets):
    """Long enough for the latest first BREAK and the longest parts allowed."""
    return START_MAX + sum(200_000 + 7_200 * len(p) for p in packets)


def run_case(run_dir, args, packets):
    """(objections, cycles from P0's first change to its last or None)."""
    words = tx_words(packets)
    cycles = run_cycles(packets)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in words))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-tx", tx, "-cycles", str(cycles)] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])], None
    moved = [c for c, _ in p0_changes(out.stdout)[1:]]
    return judge(packets, out.stdout, cycles), (moved[-1] - moved[0] if moved else None)


def cases_for(seed):
    """(name, packets): fixed cases, then seeded random ones. A packet is
    [start code, slot 1, ..., slot n]."""
    fixed = [
        ("one slot of 0x00", [[0x00, 0x00]]),
        ("one slot of 0xFF", [[0x00, 0xFF]]),
        ("the task sheet's words", [[0x00, 0x01, 0xC3], [0x17, 0x41]]),
        ("alternating bits, both ends", [[0x00, 0x55, 0xAA, 0x01, 0x80, 0x7F, 0xFE, 0x0F, 0xF0]]),
        ("a full packet of 512 slots", [[0x00] + [(k * 73 + 29) & 0xFF for k in range(MAX_SLOTS)]]),
        ("five short packets, five start codes",
         [[sc, v] for sc, v in ((0x00, 0x3C), (0xCC, 0x00), (0x91, 0xFF), (0xFF, 0x18), (0x17, 0xE7))]),
        ("three packets of a start code alone", [[0x00], [0xA5], [0xFF]]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, MAX_PACKETS if n % 4 != 3 else 2)
        longest = MAX_SLOTS if n % 4 == 3 else 24
        packets = []
        for _ in range(count):
            sc = 0x00 if rng.random() < 0.5 else rng.randrange(256)
            packets.append([sc] + [rng.randrange(256) for _ in range(rng.randint(0, longest))])
        rand.append(("random %d" % n, packets))
    return fixed + rand


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    run_dir = os.path.abspath(argv[1])
    seed = int(argv[2]) if len(argv) > 2 else 1
    setup = []
    if shutil.which("sigrok-cli") is None:
        setup.append("sigrok-cli is not installed")
    if DECODERS and not os.path.isdir(os.path.join(DECODERS, "dmx512")):
        setup.append("the dmx512 decoder is not in %s" % DECODERS)
    for name in ("pe_sim", NAME + ".s", "run_args.txt"):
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
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    for n, (name, packets) in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, packets)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (sum(len(p) for p in packets), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        size = sum(len(p) for p in packets)
        print("case %d (%s: %d packet%s, %d byte%s): %s"
              % (n, name, len(packets), "" if len(packets) == 1 else "s",
                 size, "" if size == 1 else "s", status))
        sys.stdout.flush()
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
