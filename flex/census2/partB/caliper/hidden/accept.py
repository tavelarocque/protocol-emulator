#!/usr/bin/env python3
"""Hidden acceptance test for the blind digital caliper firmware (decoder
`caliper`, from sigrok's newer libsigrokdecode source).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (caliper.s, run_args.txt) and pe_sim, which may be
a wrapper script: it is always invoked as RUN_DIR/pe_sim.

The chip is the caliper: it drives the data port's CLK (P0, push-pull) and
DATA (P1, push-pull) and sends one 24-bit packet per reading the host gives
it, one packet every 20 ms. The host's words are the task sheet's: per
reading, the magnitude in counts, then a flags word (bit 0 negative, bit 1
inches).

For each case (a list of readings) the test
  1. builds the TX words the task sheet defines;
  2. runs RUN_DIR/pe_sim on RUN_DIR/caliper.s with those words and the flags
     in RUN_DIR/run_args.txt (only -config and -mode; P0 and P1 must be
     push-pull);
  3. checks the waveform directly, from the printed changes of P0 and P1:
     no change before the first packet, which starts by cycle 1,000,000;
     exactly 24 CLK pulses per reading and no other CLK edge; within each
     packet every CLK fall and rise within +-2 cycles of its place counted
     from the packet's first fall (fall of bit k at 650k, rise at 650k+325);
     packets 990,000 to 1,010,000 cycles apart, first fall to first fall;
     DATA changing only inside a CLK low phase, at least 25 cycles after
     the fall and at least 100 cycles before the rise, at most once per low
     phase; DATA at every CLK rise equal to the packet's bit, all 24 bits,
     reserved bits included;
  4. turns P0 and P1 into a logic capture (a VCD at 50 MHz, one sample per
     cycle, the printed changes exactly as printed, nothing adjusted) and
     has sigrok-cli's `caliper` decoder, default options, read it: its
     annotations must be exactly one measurement per reading, in order,
     each the text the decoder prints for that reading, and nothing else
     (no timeout warning).

Prints one line per case, then for the last passing case
    RATE bytes=<payload bytes> cycles=<cycles from first to last pin change>
(3 bytes per reading: the 24-bit packet; pin changes of P0 and P1) and a
last line ACCEPT PASS or ACCEPT FAIL. Exit status 0 only on a full pass.
Python standard library and sigrok-cli only."""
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
    "CALIPER_DECODERS",
    "/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4/scratchpad/flexB/decoders_extra")

CLOCK_HZ = 50_000_000       # core clock: one cycle = 20 ns
BIT = 650                   # cycles per bit (13.0 us, 76.9 kHz)
LOW = 325                   # CLK low for the first 325 cycles of a bit, high for the rest
TOL = 2                     # cycles an edge may be from its place
SETUP = 100                 # DATA settled at least this long before a CLK rise
AFTER_FALL = 25             # DATA changes no sooner than this after a CLK fall
FIRST_BY = 1_000_000        # first packet's first CLK fall by this cycle (20 ms)
PERIOD_MIN, PERIOD_MAX = 990_000, 1_010_000   # first fall to first fall (20 ms +-1%)
BITS = 24
MAX_READINGS = 6

CLK = 0                     # P0
DATA = 1                    # P1
REQUIRED_MODES = {0: "pp", 1: "pp"}
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")

NEG, INCH = 1, 2            # the flags word


# ---------------------------------------------------------------- readings
#
# A reading is (magnitude, negative, inch): magnitude in counts, 0 to 65535
# (0.01 mm, or 0.0005 in when inch), negative and inch 0 or 1.

def packet_bits(reading):
    """The 24 bits of a packet in the order sent: the magnitude least
    significant bit first (bits 0 to 15), four zeros (16 to 19), the sign
    (20), two zeros (21, 22), the unit (23)."""
    mag, neg, inch = reading
    return [(mag >> k) & 1 for k in range(16)] + [0, 0, 0, 0, neg, 0, 0, inch]


def decoder_text(reading):
    """What sigrok's caliper decoder prints for this reading, worked out the
    way the decoder does it (number / 100 for mm, / 2000 for inches)."""
    mag, neg, inch = reading
    number = -mag if neg else mag
    number = number / 2000 if inch else number / 100
    return "{}{}".format(number, "in" if inch else "mm")


def tx_words(readings):
    """The task sheet's TX words: per reading, the magnitude, then the flags
    (bit 0 negative, bit 1 inches). Payload only: nothing about the line."""
    words = []
    for mag, neg, inch in readings:
        words += [mag, (NEG if neg else 0) | (INCH if inch else 0)]
    return words


def run_cycles(readings):
    return 1_100_000 + 1_010_000 * (len(readings) - 1)


# -------------------------------------------------------- run_args.txt

def flag_name(arg):
    """The pe_sim flag an argument names, or None (prefixes allowed)."""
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
    """{pin: mode} from the -mode flags (pe_sim's default is input)."""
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
        return "pin modes must be P0 pp (CLK) and P1 pp (DATA); got " + ", ".join(bad)
    return None


# ------------------------------------------------- from pe_sim to the wire

def parse_sim(stdout):
    """[(cycle, outputs)] from the simulator's 'pins' lines."""
    outs = []
    for line in stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            outs.append((int(part[1]), int(part[2], 16)))
    return outs


def line_changes(outs):
    """([(cycle, clk, data)]: the cycle-0 levels, then every cycle in which
    P0 or P1 changes."""
    out = []
    for c, v in outs:
        lv = ((v >> CLK) & 1, (v >> DATA) & 1)
        if not out or (out[-1][1], out[-1][2]) != lv:
            out.append((c, lv[0], lv[1]))
    return out


def edges(changes, which):
    """[(cycle, new level)] for one line (1 is CLK, 2 is DATA), changes only."""
    out, cur = [], changes[0][which]
    for ch in changes[1:]:
        if ch[which] != cur:
            cur = ch[which]
            out.append((ch[0], cur))
    return out


# ------------------------------------------------------------- the checks

def check_waveform(readings, changes):
    """The limits of the task sheet, from the printed levels of P0 and P1.
    Returns the objections."""
    errs = []
    if changes[0][0] != 0:
        return ["no pin levels at cycle 0 in the simulator's output"]
    if changes[0][1] != 1 or changes[0][2] != 1:
        return ["CLK and DATA are not high at cycle 0"]
    ce = edges(changes, 1)
    de = edges(changes, 2)
    n = len(readings)

    # CLK: alternate fall, rise; exactly 24 pulses per reading.
    for i, (c, v) in enumerate(ce):
        if v != (0 if i % 2 == 0 else 1):
            return ["CLK edge %d at cycle %d is not the expected %s" % (i, c, "fall" if i % 2 == 0 else "rise")]
    if len(ce) % 2:
        errs.append("CLK is low at the end of the run (last fall at cycle %d)" % ce[-1][0])
    pulses = [(ce[2 * i][0], ce[2 * i + 1][0]) for i in range(len(ce) // 2)]
    if len(pulses) != BITS * n:
        errs.append("CLK has %d pulses, wanted %d (24 per reading)" % (len(pulses), BITS * n))
    if errs:
        return errs
    if de and de[0][0] < pulses[0][0]:
        return ["DATA changes at cycle %d, before the first packet (first CLK fall %d)"
                % (de[0][0], pulses[0][0])]

    starts = []
    for j in range(n):
        p = pulses[BITS * j:BITS * j + BITS]
        t0 = p[0][0]
        starts.append(t0)
        for k, (f, r) in enumerate(p):
            if abs(f - (t0 + BIT * k)) > TOL:
                return ["packet %d: CLK falls for bit %d at cycle %d, ideal %d (limit +-%d)"
                        % (j, k, f, t0 + BIT * k, TOL)]
            if abs(r - (t0 + BIT * k + LOW)) > TOL:
                return ["packet %d: CLK rises for bit %d at cycle %d, ideal %d (limit +-%d)"
                        % (j, k, r, t0 + BIT * k + LOW, TOL)]
    if starts[0] > FIRST_BY:
        errs.append("the first packet starts at cycle %d, after cycle %d" % (starts[0], FIRST_BY))
    for j in range(1, n):
        gap = starts[j] - starts[j - 1]
        if not PERIOD_MIN <= gap <= PERIOD_MAX:
            errs.append("packet %d starts %d cycles after packet %d (%d to %d allowed)"
                        % (j, gap, j - 1, PERIOD_MIN, PERIOD_MAX))
            break
    if errs:
        return errs

    # DATA: changes only inside a low phase, in its window, once at most.
    used = {}
    for c, _ in de:
        home = None
        for i, (f, r) in enumerate(pulses):
            if f <= c <= r:
                home = i
                break
        if home is None:
            return ["DATA changes at cycle %d, while CLK is high" % c]
        f, r = pulses[home]
        j, k = divmod(home, BITS)
        if c < f + AFTER_FALL or c > r - SETUP:
            return ["packet %d, bit %d: DATA changes at cycle %d; CLK falls %d and rises %d, so "
                    "it may change only from %d to %d" % (j, k, c, f, r, f + AFTER_FALL, r - SETUP)]
        if home in used:
            return ["packet %d, bit %d: DATA changes twice in one low phase (cycles %d and %d)"
                    % (j, k, used[home], c)]
        used[home] = c

    # DATA at every rise.
    level, di = changes[0][2], 0
    for i, (f, r) in enumerate(pulses):
        while di < len(de) and de[di][0] <= r:
            level = de[di][1]
            di += 1
        j, k = divmod(i, BITS)
        want = packet_bits(readings[j])[k]
        if level != want:
            errs.append("packet %d, bit %d: DATA is %d at the CLK rise (cycle %d), wanted %d"
                        % (j, k, level, r, want))
            break
    return errs


def vcd_text(changes, cycles):
    out = ["$timescale %d ns $end" % (1_000_000_000 // CLOCK_HZ),
           "$scope module caliper $end",
           "$var wire 1 ! clk $end",
           "$var wire 1 \" data $end",
           "$upscope $end",
           "$enddefinitions $end"]
    pc = pd = None
    for c, a, b in changes:
        out.append("#%d" % c)
        if a != pc:
            out.append("%d!" % a)
        if b != pd:
            out.append("%d\"" % b)
        pc, pd = a, b
    out.append("#%d" % max(cycles, changes[-1][0] + 1))
    return "\n".join(out) + "\n"


def sigrok_annotations(changes, cycles):
    """Every annotation text of the caliper decoder, in order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "caliper.vcd")
        with open(path, "w") as f:
            f.write(vcd_text(changes, cycles))
        env = dict(os.environ, SIGROKDECODE_DIR=DECODERS, PYTHONDONTWRITEBYTECODE="1")
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", "caliper:clk=clk:data=data"]
        run = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if run.returncode != 0 or "srd:" in run.stderr or "Traceback" in run.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(run.stderr.split())[:200])
    got = []
    for line in run.stdout.splitlines():
        m = re.match(r"caliper-\d+: (.*)$", line)
        if m:
            got.append(m.group(1).strip())
        elif line.strip():
            got.append("(unparsed) " + line.strip())
    return got


def compare(got, want, what):
    if got == want:
        return []
    for i, (g, w) in enumerate(zip(got, want)):
        if g != w:
            return ["%s %d is %r, wanted %r" % (what, i, g, w)]
    return ["%d %ss, wanted %d (first extra or missing: %r)"
            % (len(got), what, len(want), (got[len(want):] or want[len(got):])[0])]


def check_decoder(readings, changes, cycles):
    return compare(sigrok_annotations(changes, cycles),
                   [decoder_text(r) for r in readings], "annotation")


def judge(readings, sim_stdout, cycles):
    outs = parse_sim(sim_stdout)
    if not outs or outs[0][0] != 0:
        return ["waveform: no pin levels at cycle 0 in the simulator's output"], []
    changes = line_changes(outs)
    errs = ["waveform: " + e for e in check_waveform(readings, changes)]
    try:
        errs += ["decoder: " + e for e in check_decoder(readings, changes, cycles)]
    except Exception as e:  # a decoder that falls over is a failure
        errs.append("decoder: %s: %s" % (type(e).__name__, e))
    return errs, changes


# ------------------------------------------------------------------ running

def run_case(run_dir, args, readings):
    """(objections, cycles from the first change of P0 or P1 to the last, or None)."""
    cycles = run_cycles(readings)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in tx_words(readings)))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "caliper.s"),
               "-tx", tx, "-cycles", str(cycles)] + args
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if run.returncode != 0:
        said = " ".join(run.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (run.returncode, said[:200])], None
    errs, changes = judge(readings, run.stdout, cycles)
    moved = [c for c, _, _ in changes[1:]]
    return errs, (moved[-1] - moved[0] if moved else None)


def describe(readings):
    return ", ".join(decoder_text(r) for r in readings)


def random_reading(rng):
    mag = rng.choice((rng.randrange(65536), rng.randrange(65536), rng.randrange(20001)))
    return (mag, rng.randint(0, 1), rng.randint(0, 1))


def cases_for(seed):
    """(name, readings): fixed cases, then seeded random ones."""
    fixed = [
        ("the task sheet's example", [(2540, 1, 0)]),
        ("the task sheet's two readings", [(2540, 1, 0), (2469, 0, 1)]),
        ("zero", [(0, 0, 0)]),
        ("the extremes", [(65535, 0, 0), (65535, 1, 1), (0, 1, 1), (1, 0, 0)]),
        ("alternating bits", [(0x5555, 0, 1), (0xAAAA, 1, 0), (0x00FF, 1, 1), (0xFF00, 0, 0)]),
        ("one reading six times", [(15000, 0, 0)] * 6),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, MAX_READINGS) if n % 2 else rng.randint(1, 3)
        rand.append(("random %d" % n, [random_reading(rng) for _ in range(count)]))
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
    if not os.path.isdir(os.path.join(DECODERS, "caliper")):
        setup.append("the caliper decoder is not in %s" % DECODERS)
    for name in ("pe_sim", "caliper.s", "run_args.txt"):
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
    for n, (name, readings) in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, readings)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (3 * len(readings), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d reading%s: %s): %s"
              % (n, name, len(readings), "" if len(readings) == 1 else "s",
                 describe(readings), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
