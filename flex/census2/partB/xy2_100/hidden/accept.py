#!/usr/bin/env python3
"""Hidden acceptance test for the blind XY2-100 controller firmware
(decoder `xy2-100`, sigrok's newer source, run with SIGROKDECODE_DIR).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (xy2_100.s, run_args.txt) and pe_sim, which may be
a wrapper script: it is always invoked as RUN_DIR/pe_sim. The task sheet
fixes what the TX words mean, and this test builds them itself.

The chip is an XY2-100 controller driving two galvanometer axes on one
thread: CLK on P0, SYNC on P1, X data on P2, Y data on P3, all push-pull,
core clock 50 MHz (one cycle = 20 ns), bit clock 2 MHz (25 cycles a bit),
20-bit frames back to back (100 kHz), one frame per pair the host sends;
after the last, one more rising edge of CLK closes the parity bit and the
lines then stay still.

For each case (a list of (X, Y) position pairs) the test
  1. builds the TX words the task sheet defines: X's 16-bit word, then Y's,
     for each pair in order,
  2. runs RUN_DIR/pe_sim on RUN_DIR/xy2_100.s with those words and the
     flags of run_args.txt (only -config and -mode; P0 to P3 must be
     push-pull and P4 to P7 left as inputs),
  3. checks, from the printed pin changes themselves: CLK driven low by
     cycle 100, the first rising edge of CLK by cycle 1000, every rising
     edge within +-1 cycle of its place on a 25-cycle grid counted from the
     first, high and low times of 10 to 15 cycles, exactly 20 rising edges
     per pair and one more that closes the last frame, then CLK high with no
     edge to the end of the run; SYNC, X and Y changing at least 5 cycles
     away from every falling edge of CLK, at most once between two falling
     edges, and after the closing rising edge at most once, within 10
     cycles of it; and the level of SYNC, X and Y at every falling edge
     equal to the ideal stream, bit for bit,
  4. turns the four lines, exactly as printed, into a logic capture (a VCD
     at 50 MHz, one sample per cycle) and has sigrok-cli's xy2-100 decoder
     read it twice, once with data=X and once with data=Y. Each must give,
     for each pair, a 16-bit position frame with parity OK and the wanted
     position, in order, with nothing else and no warning.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<payload bytes> cycles=<cycles from the first change of P0 to P3 to the last>
(none if no case passed), and a last line, ACCEPT PASS or ACCEPT FAIL. The
exit status is 0 only on a full pass. Python standard library and sigrok-cli
only. Written apart from the firmware and kept from its author."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

DECODERS = os.environ.get(
    "XY2_DECODERS",
    "/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4/scratchpad/flexB/decoders_extra")

NAME = "xy2_100"
CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
BIT = 25                     # cycles a bit: 2 MHz
FRAME_BITS = 20
FRAME = BIT * FRAME_BITS     # 500 cycles a frame: 100 kHz
TOL = 1                      # cycles a rising edge of CLK may be from its place
HIGH_MIN, HIGH_MAX = 10, 15  # CLK high time, cycles (200 to 300 ns)
LOW_MIN, LOW_MAX = 10, 15    # CLK low time, cycles, inside the stream
SETUP = 5                    # SYNC, X, Y stable this long before a falling edge (100 ns)
HOLD = 5                     # and this long after it (100 ns)
LOW_BY = 100                 # CLK must be driven low by this cycle
START_MAX = 1000             # the first rising edge of CLK, by this cycle
SETTLE = 10                  # after the closing rising edge, SYNC, X, Y may change once, this soon
MAX_PAIRS = 64
QUIET = 550                  # cycles after the latest closing rising edge in a run
CLK, SYNC, XD, YD = 0, 1, 2, 3
LINES = ("clk", "sync", "x", "y")
CONTROL = [0, 0, 1]          # the three control bits of a 16-bit position frame
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")  # pe_sim run's
REQUIRED_MODES = {0: "pp", 1: "pp", 2: "pp", 3: "pp"}
ANNOTATIONS = "xy2-100=type:parity:position:warning"


# ---------------------------------------------------------------- the code

def frame_bits(word):
    """The 20 bits of one 16-bit position frame, in the order sent: the
    control bits 0 0 1, the 16 position bits most significant first, and
    even parity (the XOR of the 19 bits before it)."""
    bits = CONTROL + [(word >> k) & 1 for k in range(15, -1, -1)]
    par = 0
    for b in bits:
        par ^= b
    return bits + [par]


def sync_bit(i):
    """SYNC during bit i of a frame: high for bits 0 to 18, low for the parity bit."""
    return 1 if i < FRAME_BITS - 1 else 0


def frame_pair(pairs, j):
    """The pair sent in frame j."""
    return pairs[j]


def signed(word):
    return word - 65536 if word >= 32768 else word


# ------------------------------------------------------- the host interface

def tx_words(pairs):
    """The TX words of one run, as the task sheet defines them: for each
    pair in order, X's 16-bit position word, then Y's. Payload only."""
    words = []
    for x, y in pairs:
        words += [x & 0xFFFF, y & 0xFFFF]
    return words


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else (pe_sim takes any unambiguous prefix of a flag's name).
    -mode must make P0 to P3 push-pull and leave P4 to P7 inputs."""
    i, modes = 0, {}
    while i < len(args):
        name = args[i][1:] if args[i].startswith("-") else None
        hits = [name] if name in SIM_FLAGS else [f for f in SIM_FLAGS if name and f.startswith(name)]
        if hits == ["tx"] or hits == ["cycles"]:
            return "run_args.txt must not give -%s: the test does" % hits[0]
        if len(hits) != 1 or hits[0] not in ("config", "mode"):
            return "run_args.txt may hold only -config and -mode flags, not %r" % args[i]
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        if hits[0] == "mode":
            m = re.fullmatch(r"([0-7])=(pp|od|in)", args[i + 1])
            if not m:
                return "run_args.txt: bad -mode value %r" % args[i + 1]
            modes[int(m.group(1))] = m.group(2)
        i += 2
    for pin, mode in REQUIRED_MODES.items():
        if modes.get(pin) != mode:
            return "run_args.txt must make P%d push-pull (-mode %d=pp)" % (pin, pin)
    for pin in range(4, 8):
        if modes.get(pin, "in") != "in":
            return "run_args.txt must leave P%d an input" % pin
    return None


# ------------------------------------------------- from pe_sim to a capture

def pin_changes(sim_stdout):
    """[(cycle, (clk, sync, x, y))] from pe_sim's "pins CYCLE XX" lines: the
    levels at the first line, then only the cycles at which P0 to P3 changed."""
    out = []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            value = int(part[2], 16)
            levels = tuple((value >> k) & 1 for k in range(4))
            if not out or out[-1][1] != levels:
                out.append((int(part[1]), levels))
    return out


def line_changes(changes, k):
    """[(cycle, level)] of one line: its level at the first entry, then its changes."""
    out = []
    for c, levels in changes:
        if not out or out[-1][1] != levels[k]:
            out.append((c, levels[k]))
    return out


def level_at(series, cycle):
    """The level of a line during a cycle (its latest change at or before it)."""
    lvl = series[0][1]
    for c, v in series:
        if c > cycle:
            break
        lvl = v
    return lvl


def write_vcd(path, changes, cycles):
    ids = ["!", '"', "#", "$"]
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n")
        for i, name in zip(ids, LINES):
            f.write("$var wire 1 %s %s $end\n" % (i, name))
        f.write("$upscope $end\n$enddefinitions $end\n")
        last = [None] * 4
        for cycle, levels in changes:
            if cycle >= cycles:
                break
            f.write("#%d\n" % cycle)
            for k in range(4):
                if levels[k] != last[k]:
                    f.write("%d%s\n" % (levels[k], ids[k]))
                    last[k] = levels[k]
        f.write("#%d\n" % cycles)


def sigrok_texts(changes, cycles, axis):
    """sigrok's xy2-100 decoder on the capture, reading one axis's data line:
    its annotations' texts, in order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "bus.vcd")
        write_vcd(path, changes, cycles)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd",
               "-P", "xy2-100:clk=clk:sync=sync:data=%s" % axis,
               "-A", ANNOTATIONS, "--protocol-decoder-samplenum"]
        env = dict(os.environ, SIGROKDECODE_DIR=DECODERS, PYTHONDONTWRITEBYTECODE="1")
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0:
        raise RuntimeError("sigrok-cli failed: " + out.stderr.strip()[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append(m.group(3).strip())
    return found


# ------------------------------------------------------------ the two checks

def where(k):
    j, i = divmod(k, FRAME_BITS)
    if i < 3:
        name = "control bit %d" % i
    elif i < 19:
        name = "position bit %d" % (18 - i)
    else:
        name = "the parity bit"
    return "frame %d, %s" % (j, name)


def check_waveform(pairs, changes, cycles):
    """The task sheet's limits, from the pin changes themselves."""
    errs = []
    if not changes or changes[0][0] != 0:
        return ["no levels for P0 to P3 at cycle 0 in the simulator's output"]
    clk = line_changes(changes, CLK)
    edges = [(c, v) for c, v in clk[1:] if c < cycles]
    if clk[0][1] == 1:
        if not edges or edges[0][0] > LOW_BY:
            return ["CLK is not driven low by cycle %d" % LOW_BY]
        first_fall = edges[0][0]
        edges = edges[1:]
    else:
        first_fall = 0
    if not edges:
        return ["CLK never rises"]
    t0 = edges[0][0]
    if t0 > START_MAX:
        errs.append("the first rising edge of CLK is at cycle %d, limit %d" % (t0, START_MAX))
    if t0 - first_fall < LOW_MIN:
        errs.append("CLK is low only %d cycles before its first rising edge, at least %d wanted"
                    % (t0 - first_fall, LOW_MIN))
    rises = [c for c, v in edges if v == 1]
    falls = [c for c, v in edges if v == 0]
    for k, r in enumerate(rises):
        if abs(r - (t0 + BIT * k)) > TOL:
            errs.append("rising edge %d of CLK is %d cycles after the first, ideal %d (limit +-%d)"
                        % (k, r - t0, BIT * k, TOL))
            break
    for k, (c, v) in enumerate(edges[1:], 1):
        span = c - edges[k - 1][0]
        if v == 0 and not HIGH_MIN <= span <= HIGH_MAX:
            errs.append("CLK high for %d cycles from cycle %d, %d to %d allowed"
                        % (span, edges[k - 1][0], HIGH_MIN, HIGH_MAX))
            break
        if v == 1 and not LOW_MIN <= span <= LOW_MAX:
            errs.append("CLK low for %d cycles from cycle %d, %d to %d allowed"
                        % (span, edges[k - 1][0], LOW_MIN, LOW_MAX))
            break
    want_rises = FRAME_BITS * len(pairs) + 1
    if len(rises) != want_rises:
        errs.append("%d rising edges of CLK, wanted %d (20 for each of %d pairs and one to close the last)"
                    % (len(rises), want_rises, len(pairs)))
    elif len(falls) != want_rises - 1:
        errs.append("CLK falls again after the rising edge that closes the last frame (cycle %d)"
                    % rises[-1])
    closing = rises[-1]
    # SYNC, X and Y: set up and held around every falling edge, at most one
    # change between two falling edges, and the right level at each.
    for k, name in ((SYNC, "SYNC"), (XD, "X"), (YD, "Y")):
        series = line_changes(changes, k)
        moved = [c for c, _ in series[1:] if t0 <= c < cycles]
        bad = None
        for c in moved:
            near = [f for f in falls if f - SETUP < c < f + HOLD]
            if near:
                bad = "%s changes at cycle %d, %d cycles from a falling edge of CLK at %d (at least %d)" \
                      % (name, c, abs(c - near[0]), near[0], min(SETUP, HOLD))
                break
        if bad is None:
            late = [c for c in moved if c > closing + SETTLE]
            if late:
                bad = "%s changes at cycle %d, %d cycles after the rising edge that closes the last frame (at most %d)" \
                      % (name, late[0], late[0] - closing, SETTLE)
        if bad is None:
            bounds = [t0] + falls + [cycles]
            for a, b in zip(bounds, bounds[1:]):
                n = len([c for c in moved if a <= c < b])
                if n > 1:
                    bad = "%s changes %d times between cycles %d and %d, at most once between two falling edges of CLK" \
                          % (name, n, a, b)
                    break
        if bad:
            errs.append(bad)
    sampled = {k: line_changes(changes, k) for k in (SYNC, XD, YD)}
    for b, f in enumerate(falls[:FRAME_BITS * len(pairs)]):
        j, i = divmod(b, FRAME_BITS)
        x, y = frame_pair(pairs, j)
        want = {SYNC: sync_bit(i), XD: frame_bits(x)[i], YD: frame_bits(y)[i]}
        wrong = [nm for k, nm in ((SYNC, "SYNC"), (XD, "X"), (YD, "Y"))
                 if level_at(sampled[k], f) != want[k]]
        if wrong:
            errs.append("%s wrong at the falling edge of CLK at cycle %d (%s)"
                        % (" and ".join(wrong), f, where(b)))
            break
    return errs


def check_decoder(pairs, changes, cycles):
    """Both axes, decoded by sigrok, must be exactly the wanted frames."""
    complete = len(pairs)
    errs = []
    for k, axis in ((0, "x"), (1, "y")):
        got = sigrok_texts(changes, cycles, axis)
        want = []
        for j in range(complete):
            want += ["16 bit Position Frame", "OK", "%d" % signed(frame_pair(pairs, j)[k])]
        if got == want:
            continue
        n = min(len(got), len(want))
        i = next((i for i in range(n) if got[i] != want[i]), n)
        if i < n:
            errs.append("axis %s: annotation %d (frame %d) is %r, wanted %r"
                        % (axis.upper(), i, i // 3, got[i][:60], want[i]))
        else:
            errs.append("axis %s: %d annotations, wanted %d (%d frames)"
                        % (axis.upper(), len(got), len(want), complete))
    return errs


def judge(pairs, sim_stdout, cycles):
    """Every objection to one run, each marked with the check that made it."""
    changes = pin_changes(sim_stdout)
    errs = ["waveform: " + e for e in check_waveform(pairs, changes, cycles)]
    if changes and changes[0][0] == 0:
        errs += ["decoder: " + e for e in check_decoder(pairs, changes, cycles)]
    return errs


def span(sim_stdout):
    moved = [c for c, _ in pin_changes(sim_stdout)[1:]]
    return moved[-1] - moved[0] if moved else None


# ------------------------------------------------------------------ running

def run_cycles(pairs):
    """Long enough for the latest start, every pair, the closing rising
    edge and a stretch of stillness after it."""
    return START_MAX + FRAME * len(pairs) + QUIET


def run_case(run_dir, args, pairs):
    """(objections, cycles from the first change of P0 to P3 to the last, or None)."""
    words = tx_words(pairs)
    cycles = run_cycles(pairs)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in words))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-tx", tx, "-cycles", str(cycles)] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])], None
    return judge(pairs, out.stdout, cycles), span(out.stdout)


def cases_for(seed):
    """(name, pairs): fixed cases, then seeded random ones."""
    fixed = [
        ("one pair, both axes at the centre", [(0x8000, 0x8000)]),
        ("the task sheet's example", [(0x2A3C, 0xC0DE)]),
        ("all zeros and all ones, swapped", [(0x0000, 0xFFFF), (0xFFFF, 0x0000)]),
        ("alternating bits", [(0xAAAA, 0x5555), (0x5555, 0xAAAA), (0x00FF, 0xFF00)]),
        ("parity 0 and 1 on each axis", [(0x0001, 0x0003), (0x0003, 0x0001), (0x7FFE, 0x8001), (0x4000, 0x4000)]),
        ("the same pair three times", [(0x1357, 0x9BDF)] * 3),
        ("X and Y equal", [(0x6B6B, 0x6B6B), (0x0F0F, 0x0F0F)]),
        ("64 pairs, two ramps", [((k * 1031) & 0xFFFF, (0xFFFF - k * 517) & 0xFFFF) for k in range(MAX_PAIRS)]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, 8 if n % 2 else MAX_PAIRS)
        rand.append(("random %d" % n,
                     [(rng.randrange(65536), rng.randrange(65536)) for _ in range(count)]))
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
    if not os.path.isfile(os.path.join(DECODERS, "xy2-100", "pd.py")):
        setup.append("the xy2-100 decoder is not in %s" % DECODERS)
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
    for n, (name, pairs) in enumerate(cases_for(seed)):
        try:
            errs, cyc = run_case(run_dir, args, pairs)
        except Exception as e:  # never report a pass because the judge fell over
            errs, cyc = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (4 * len(pairs), cyc)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d pair%s): %s"
              % (n, name, len(pairs), "" if len(pairs) == 1 else "s", status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
