#!/usr/bin/env python3
"""Hidden acceptance test for the blind Sony SIRC receiver firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (sirc_rx.s, run_args.txt, optionally
sirc_rx_t1.s) and pe_sim, which may be a wrapper script: it is always
invoked as RUN_DIR/pe_sim. The chip only receives: there are no TX words.

For each case the test
  1. builds the demodulated SIRC signal an infrared receiver module would
     give on P0 (low during a burst): frames of 12, 15 and 20 bits, each on
     its own unit of 540 to 660 us, every edge up to 50 us off its place,
     repeats 75 units apart, and writes it as a -stimulus file,
  2. has sigrok's `ir_sirc` decoder (active-low) read that same signal and
     requires it to decode exactly the frames this test put there: the
     start, every bit, the command, the address and the extended field,
     with no warning, so the input is a real instance of SIRC,
  3. runs RUN_DIR/pe_sim on RUN_DIR/sirc_rx.s with that stimulus and the
     flags of run_args.txt,
  4. requires thread 0's "rx" words to be exactly two words per frame, in
     order, with nothing extra, each pushed no earlier than the frame's
     first fall and no later than 4000 cycles after the rise that ends its
     last burst, and thread 1 to push nothing.

The words, as the task sheet fixes them: (bits << 8) | command, then
(extended << 8) | address, extended being 0 unless the frame has 20 bits.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<payload bits of the case / 8, rounded up> cycles=<cycles
    from the first to the last change of P0 in the stimulus>
(none if no case passed), and a last line, ACCEPT PASS or ACCEPT FAIL. The
exit status is 0 only on a full pass. Python standard library and sigrok-cli
only. Written apart from the firmware and kept from its author.

sigrok's ir_sirc is not in the packaged sigrok-cli 0.7.2. It is taken from
the repository's test/extra_decoders (built by test/extra_decoders.sh), or
from the folder named by the environment variable SIRC_DECODERS."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
DECODERS = os.environ.get("SIRC_DECODERS", os.path.join(REPO, "test", "extra_decoders"))

NAME = "sirc_rx"
CLOCK_HZ = 1_000_000         # core clock: one cycle = 1 us
U_NOM, U_MIN, U_MAX = 600, 540, 660   # the remote's unit, in cycles
JITTER = 50                  # each edge may be this far from its place
REPEAT = 75                  # units from one repeat's start to the next's
MAX_START_GAP = 199_900      # grid start to grid start, so edges stay within 200 ms
FIRST_FALL = (1000, 20000)   # the first frame's first fall, in cycles of the run
DEADLINE = 4000              # a frame's words are due within this of its last rise
TAIL = 10000                 # the run goes on this long after the last rise
MIN_SILENCE = 5800           # P0 high at least this long between frames (the sheet)
# Measured on P0, in cycles, as the sheet's table gives them.
LIMITS = {"start": (2060, 2740), "zero": (440, 760), "one": (980, 1420), "space": (440, 760)}
PIN = 0                      # P0
FLAGS = ("bypass", "config", "config1", "cycles", "help", "inputs", "lines", "mode",
         "sampler", "stimulus", "thread1", "tx", "tx1")      # pe_sim run's flags
ALLOWED = ("bypass", "config", "config1", "mode", "sampler", "thread1")


# ------------------------------------------------------------------ frames

class Frame:
    """One SIRC frame as the remote sends it, and the edges P0 shows.

    nbits: 12, 15 or 20. extended is None unless nbits is 20. u: the unit,
    in cycles. grid: where the frame's first fall belongs (its place on the
    remote's grid). offsets: how far each edge is moved, a function of
    (edge index, falling?) giving cycles."""

    def __init__(self, nbits, command, address, extended=None):
        assert nbits in (12, 15, 20)
        assert 0 <= command < 128
        assert 0 <= address < (256 if nbits == 15 else 32)
        assert (extended is None) == (nbits != 20)
        assert extended is None or 0 <= extended < 256
        self.nbits, self.command, self.address, self.extended = nbits, command, address, extended
        self.u = U_NOM
        self.grid = None
        self.edges = None

    def bits(self):
        out = [(self.command >> k) & 1 for k in range(7)]
        out += [(self.address >> k) & 1 for k in range(8 if self.nbits == 15 else 5)]
        if self.nbits == 20:
            out += [(self.extended >> k) & 1 for k in range(8)]
        assert len(out) == self.nbits
        return out

    def words(self):
        """The two RX words, as the task sheet defines them."""
        return [(self.nbits << 8) | self.command, ((self.extended or 0) << 8) | self.address]

    def nominal(self):
        """[(cycles after the grid start, level)] on the remote's grid."""
        u = self.u
        out = [(0, 0), (4 * u, 1)]
        t = 5 * u
        for b in self.bits():
            out += [(t, 0), (t + (2 if b else 1) * u, 1)]
            t += (3 if b else 2) * u
        return out

    def place(self, grid, u, offset):
        self.grid, self.u = grid, u
        self.edges = [(grid + t + offset(k, level == 0), level) for k, (t, level) in enumerate(self.nominal())]

    def length(self):
        """Nominal cycles from the first fall to the last rise."""
        return self.nominal()[-1][0]


def offset_rule(kind, rng):
    if kind == "zero":
        return lambda k, fall: 0
    if kind == "short":                      # every burst 100 short, every space 100 long
        return lambda k, fall: JITTER if fall else -JITTER
    if kind == "long":                       # every burst 100 long, every space 100 short
        return lambda k, fall: -JITTER if fall else JITTER
    assert kind == "random"
    return lambda k, fall: rng.randint(-JITTER, JITTER)


class Case:
    """A run: frames, each with its unit and edge rule, and the gaps.

    plan: [(frame, u, edge rule kind, cycles from the previous frame's grid
    start to this one's, or None for a repeat at 75 units)]; the first
    entry's gap is the grid start of the first frame in the run."""

    def __init__(self, name, plan, rng):
        self.name = name
        self.frames = []
        grid = None
        for frame, u, kind, gap in plan:
            if grid is None:
                grid = gap
            else:
                prev = self.frames[-1]
                grid = prev.grid + (REPEAT * prev.u if gap is None else gap)
            frame.place(grid, u, offset_rule(kind, rng))
            self.frames.append(frame)
        self.changes = [(0, 1)]
        for f in self.frames:
            self.changes += f.edges
        self.cycles = self.frames[-1].edges[-1][0] + TAIL
        self.expected = []                   # [(word, first fall, last rise of its frame)]
        for f in self.frames:
            self.expected += [(w, f.edges[0][0], f.edges[-1][0]) for w in f.words()]
        self.check_limits()

    def check_limits(self):
        """The generator keeps to the sheet: a case that does not is a
        fault in the judge, raised here before anything is run."""
        cyc = [c for c, _ in self.changes]
        assert cyc == sorted(cyc) and len(set(cyc)) == len(cyc), "edges out of order"
        assert [l for _, l in self.changes] == [1, 0] * (len(self.changes) // 2) + [1][:len(self.changes) % 2]
        first = self.frames[0].edges[0][0]
        assert FIRST_FALL[0] <= first <= FIRST_FALL[1], "first fall at %d" % first
        for i, f in enumerate(self.frames):
            assert U_MIN <= f.u <= U_MAX
            e = [c for c, _ in f.edges]
            pieces = [("start", e[1] - e[0])]
            for k, b in enumerate(f.bits()):
                pieces.append(("space", e[2 + 2 * k] - e[1 + 2 * k]))
                pieces.append(("one" if b else "zero", e[3 + 2 * k] - e[2 + 2 * k]))
            for kind, width in pieces:
                lo, hi = LIMITS[kind]
                assert lo <= width <= hi, "frame %d: %s of %d cycles" % (i, kind, width)
            if i + 1 < len(self.frames):
                nxt = self.frames[i + 1]
                assert nxt.edges[0][0] - e[-1] >= MIN_SILENCE, "frame %d: silence too short" % i
                assert nxt.grid - f.grid >= REPEAT * f.u
                assert nxt.edges[0][0] - e[0] <= 200_000

    def payload_bits(self):
        return sum(f.nbits for f in self.frames)


def cases_for(seed):
    F = Frame
    fixed = [
        Case("the sheet's example: 12, 15 and 20 bits, nominal, first fall at 20 ms",
             [(F(12, 0x2C, 0x1A), 600, "zero", 20000),
              (F(15, 0x0B, 0x97), 600, "zero", None),
              (F(20, 0x39, 0x1A, 0xE5), 600, "zero", None)], random.Random(201)),
        Case("unit 540 us, every burst 100 us short, every space 100 us long",
             [(F(12, 0x7F, 0x1F), 540, "short", 6000),
              (F(15, 0x00, 0x00), 540, "short", 60000),
              (F(20, 0x55, 0x0A, 0xA5), 540, "short", 50000),
              (F(12, 0x00, 0x00), 540, "short", None)], random.Random(202)),
        Case("unit 540 us, every burst 100 us long, every space 100 us short, a 20-bit key held",
             [(F(20, 0x7F, 0x1F, 0xFF), 540, "long", 3000),
              (F(20, 0x7F, 0x1F, 0xFF), 540, "long", None),
              (F(20, 0x7F, 0x1F, 0xFF), 540, "long", None),
              (F(15, 0x7F, 0xFF), 540, "long", None),
              (F(12, 0x00, 0x00), 540, "long", 70000)], random.Random(203)),
        Case("unit 660 us, every burst 100 us short, every space 100 us long",
             [(F(20, 0x2A, 0x15, 0x5A), 660, "short", 15000),
              (F(12, 0x7F, 0x1F), 660, "short", None),
              (F(15, 0x7F, 0xFF), 660, "short", 120000),
              (F(20, 0x00, 0x00, 0x00), 660, "short", None)], random.Random(204)),
        Case("unit 660 us, every burst 100 us long, every space 100 us short",
             [(F(15, 0x7F, 0xFF), 660, "long", 9000),
              (F(12, 0x00, 0x00), 660, "long", None),
              (F(20, 0x7F, 0x1F, 0xFF), 660, "long", 90000),
              (F(12, 0x7F, 0x1F), 660, "long", None)], random.Random(205)),
        Case("every length all zeros and all ones, edges spread at random",
             [(F(12, 0x00, 0x00), 600, "random", 12000),
              (F(15, 0x7F, 0xFF), 600, "random", None),
              (F(20, 0x00, 0x00, 0x00), 600, "random", None),
              (F(12, 0x7F, 0x1F), 600, "random", None),
              (F(15, 0x00, 0x00), 600, "random", None),
              (F(20, 0x7F, 0x1F, 0xFF), 600, "random", None)], random.Random(206)),
        Case("first fall at 1 ms, then the longest gap, 200 ms",
             [(F(12, 0x13, 0x03), 600, "long", 1050),
              (F(15, 0x4D, 0xA4), 600, "random", MAX_START_GAP),
              (F(20, 0x62, 0x11, 0x3C), 600, "random", MAX_START_GAP)], random.Random(207)),
        Case("each frame on its own clock, 540, 600 and 660 us, with repeats",
             [(F(20, 0x1E, 0x09, 0x71), 660, "random", 4000),
              (F(20, 0x1E, 0x09, 0x71), 660, "random", None),
              (F(12, 0x65, 0x10), 540, "random", REPEAT * 660),
              (F(12, 0x65, 0x10), 540, "random", None),
              (F(15, 0x31, 0x5C), 600, "random", REPEAT * 540),
              (F(20, 0x08, 0x17, 0x80), 660, "random", REPEAT * 600)], random.Random(208)),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        plan, frames = [], 0
        presses = rng.randint(1, 4)
        for p in range(presses):
            r = rng.random()
            u = U_MIN if r < 0.15 else U_MAX if r < 0.3 else rng.randint(U_MIN, U_MAX)
            r = rng.random()
            kind = "short" if r < 0.15 else "long" if r < 0.3 else "random"
            nbits = rng.choice((12, 15, 20))
            frame = (nbits, rng.randrange(128), rng.randrange(256 if nbits == 15 else 32),
                     rng.randrange(256) if nbits == 20 else None)
            repeats = min(rng.randint(1, 3), 12 - frames)
            if not plan:
                gap = rng.randint(FIRST_FALL[0] + JITTER, FIRST_FALL[1] - JITTER)
            else:
                prev_u = plan[-1][1]
                gap = rng.randint(REPEAT * prev_u, MAX_START_GAP) if rng.random() < 0.7 \
                    else REPEAT * prev_u
            for k in range(repeats):
                plan.append((Frame(*frame), u, kind, gap if k == 0 else None))
            frames += repeats
            if frames >= 12:
                break
        rand.append(Case("random %d" % n, plan, random.Random(rng.random())))
    return fixed + rand


# ---------------------------------------------------- sigrok on the stimulus

def write_vcd(path, changes, cycles):
    with open(path, "w") as f:
        f.write("$timescale %d us $end\n" % (1_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! ir $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        for cycle, level in changes:
            f.write("#%d\n%d!\n" % (cycle, level))
        f.write("#%d\n" % cycles)


def sigrok_annotations(case):
    """[(start sample, end sample, text)] from sigrok's ir_sirc decoder,
    rows bits, fields and warnings (the remotes row, a table lookup of the
    device's name, is left out)."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "p0.vcd")
        write_vcd(path, case.changes, case.cycles)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", "ir_sirc:ir=ir:polarity=active-low",
               "-A", "ir_sirc=bits:fields:warnings", "--protocol-decoder-samplenum"]
        env = dict(os.environ)
        if DECODERS:
            env["SIGROKDECODE_DIR"] = DECODERS
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or out.stderr.strip():
        raise RuntimeError("sigrok-cli failed: " + out.stderr.strip()[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append((int(m.group(1)), int(m.group(2)), m.group(3)))
    return found


def wanted_annotations(case):
    """[(start sample, text)] the decoder must give, written from SIRC's
    frame and the decoder's annotation texts, not from its output."""
    want = []
    for f in case.frames:
        e = [c for c, _ in f.edges]
        want += [(e[0], "AGC"), (e[1], "Pause"), (e[0], "Start")]
        want += [(e[2 + 2 * k], str(b)) for k, b in enumerate(f.bits())]
        want += [(e[2], "Command: 0x%02X" % f.command),
                 (e[2 + 2 * 7], "Address: 0x%02X" % f.address)]
        if f.nbits == 20:
            want.append((e[2 + 2 * 12], "Extended: 0x%02X" % f.extended))
    return want


def check_stimulus(case):
    """sigrok must decode exactly the frames the test put in, nothing else."""
    got = [(ss, text) for ss, _, text in sigrok_annotations(case)]
    want = wanted_annotations(case)
    for k, (g, w) in enumerate(zip(got, want)):
        if g != w:
            return ["sigrok's annotation %d is %r at %d, the test wants %r at %d" % (k, g[1], g[0], w[1], w[0])]
    if len(got) != len(want):
        extra = got[len(want):len(want) + 1]
        return ["sigrok gave %d annotations, the test wants %d%s"
                % (len(got), len(want), " (next: %r)" % extra[0][1] if extra else "")]
    return []


# ------------------------------------------------------------ the rx check

def rx_words(sim_stdout):
    """([(cycle, word)] of thread 0, number of words thread 1 pushed)."""
    out, t1 = [], 0
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "rx":
            out.append((int(part[1]), int(part[2])))
        elif len(part) == 3 and part[0] == "rx1":
            t1 += 1
    return out, t1


def check_rx(case, sim_stdout):
    got, t1 = rx_words(sim_stdout)
    want = case.expected
    errs = []
    if t1:
        errs.append("thread 1 pushed %d words; the words must come from thread 0" % t1)
    for k, ((cycle, w), (ew, fall, rise)) in enumerate(zip(got, want)):
        f = case.frames[k // 2]
        if w != ew:
            errs.append("word %d is 0x%04x, wanted 0x%04x (frame %d, %d bits, %s word)"
                        % (k, w, ew, k // 2, f.nbits, ("first", "second")[k % 2]))
            break
        if not fall <= cycle <= rise + DEADLINE:
            errs.append("word %d pushed at cycle %d; its frame runs from %d to %d, so it is due from %d to %d"
                        % (k, cycle, fall, rise, fall, rise + DEADLINE))
            break
    if len(got) != len(want):
        errs.append("%d words pushed, wanted %d" % (len(got), len(want)))
    return errs


# ------------------------------------------------------------------ running

def args_problem(args, run_dir):
    """run_args.txt may hold -config, -mode, -sampler, -bypass, -config1 and
    -thread1 sirc_rx_t1.s, each with a value, and nothing else (pe_sim takes
    any unambiguous prefix of a flag's name). Every pin stays an input."""
    i = 0
    while i < len(args):
        name = args[i][1:] if args[i].startswith("-") else None
        hits = [name] if name in FLAGS else [f for f in FLAGS if name and f.startswith(name)]
        if len(hits) != 1 or hits[0] not in ALLOWED:
            what = "-" + hits[0] if len(hits) == 1 else repr(args[i])
            return "run_args.txt may hold only -config, -mode, -sampler, -bypass, -config1 and -thread1, not %s" % what
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        value = args[i + 1]
        if hits[0] == "mode" and not re.fullmatch(r"[0-7]=in", value):
            return "run_args.txt: -mode %s: every pin must stay an input" % value
        if hits[0] == "thread1":
            if value not in (NAME + "_t1.s", "./" + NAME + "_t1.s"):
                return "run_args.txt: -thread1 must name %s_t1.s, not %r" % (NAME, value)
            if not os.path.exists(os.path.join(run_dir, NAME + "_t1.s")):
                return "run_args.txt names -thread1 but %s_t1.s is missing" % NAME
        i += 2
    return None


def sim_args(args, run_dir):
    """The flags with -thread1's file given as a full path."""
    out, i = [], 0
    while i < len(args):
        name = args[i][1:]
        flag = name if name in FLAGS else [f for f in FLAGS if f.startswith(name)][0]
        value = os.path.join(run_dir, NAME + "_t1.s") if flag == "thread1" else args[i + 1]
        out += [args[i], value]
        i += 2
    return out


def run_case(run_dir, args, case):
    """Every objection to one case, each marked with the check that made it."""
    errs = ["stimulus: " + e for e in check_stimulus(case)]
    with tempfile.TemporaryDirectory() as d:
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, level << PIN) for c, level in case.changes))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-stimulus", st, "-cycles", str(case.cycles)] + sim_args(args, run_dir)
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=900, cwd=run_dir)
        except (OSError, subprocess.TimeoutExpired) as e:
            return errs + ["simulator: %s" % e]
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return errs + ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])]
    return errs + ["rx: " + e for e in check_rx(case, out.stdout)]


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    run_dir = os.path.abspath(argv[1])
    seed = int(argv[2]) if len(argv) > 2 else 1
    setup = []
    if shutil.which("sigrok-cli") is None:
        setup.append("sigrok-cli is not installed")
    if DECODERS and not os.path.isdir(os.path.join(DECODERS, "ir_sirc")):
        setup.append("no ir_sirc decoder in %s (run test/extra_decoders.sh, or set SIRC_DECODERS)" % DECODERS)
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
        problem = args_problem(args, run_dir)
        if problem:
            setup.append(problem)
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    try:
        cases = cases_for(seed)
    except Exception as e:  # never report a pass because the judge fell over
        print("judge: FAIL: %s: %s" % (type(e).__name__, e))
        print("ACCEPT FAIL")
        return 1
    for n, case in enumerate(cases):
        try:
            errs = run_case(run_dir, args, case)
        except Exception as e:
            errs = ["judge: %s: %s" % (type(e).__name__, e)]
        if not errs:
            moved = [c for c, _ in case.changes[1:]]
            rate = ((case.payload_bits() + 7) // 8, moved[-1] - moved[0])
        shown = []
        for kind in ("judge:", "stimulus:", "simulator:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d frames, %d words): %s"
              % (n, case.name, len(case.frames), len(case.expected), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
