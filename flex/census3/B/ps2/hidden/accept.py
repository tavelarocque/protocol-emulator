#!/usr/bin/env python3
"""Hidden acceptance test for the blind PS/2 host receiver (decoder `ps2`,
the one packaged with sigrok-cli 0.7.2).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (ps2.s, run_args.txt, and ps2_t1.s if
run_args.txt names it) and pe_sim, which may be a wrapper script: it is
always invoked as RUN_DIR/pe_sim, with RUN_DIR as its working folder.

The chip is the host end of a PS/2 keyboard port: P0 is CLOCK, P1 is DATA,
both inputs, both driven only by a scripted keyboard given to the
simulator as -stimulus. The chip drives nothing and gets no TX words.

For each case the test
  1. builds the keyboard's frames (start bit 0, 8 data bits least
     significant first, odd parity, stop bit 1; some frames with the parity
     bit deliberately wrong), with every clock phase, every DATA change, the
     start-bit setup and the idle time between frames placed inside the
     limits the PS/2 specification gives (and the task sheet repeats), at
     the extremes in the fixed cases and at random in the others;
  2. has sigrok-cli's `ps2` decoder read those two lines and requires it to
     find exactly those frames, in order: the 11 bits of each, the start
     bit at the frame's first falling clock edge, the byte, "Parity OK" or
     "Parity error" as intended, and the stop bit, and nothing else. So the
     input is a real instance of PS/2 as an independent decoder reads it;
  3. runs RUN_DIR/pe_sim on RUN_DIR/ps2.s with that stimulus;
  4. requires the "rx" words to be exactly the task sheet's words (the byte
     in bits 7..0, bit 8 set when the parity is wrong), one per frame, in
     order, nothing extra, each pushed no earlier than the frame's tenth
     falling edge of CLOCK and no later than 1000 cycles after its
     eleventh; and requires thread 1 to push nothing.

The one adjustment made to what the decoder is handed (only the decoder's
copy, never the chip's stimulus): after each frame's last rising edge of
CLOCK, one extra low pulse of CLOCK, from 10 us to 20 us after that edge.
The decoder (libsigrokdecode 0.5.3) emits a frame only when it sees the
falling edge after the stop bit, and takes that edge as a twelfth bit that
it throws away; without the extra pulse it would eat the next frame's start
bit. The repository's own test does the same by handing it each frame alone
followed by one more falling edge.

Prints one line per case, then for the last passing case
    RATE bytes=<frames> cycles=<cycles from the first to the last change of
    the lines in the stimulus>
and a last line ACCEPT PASS or ACCEPT FAIL. The exit status is 0 only on
a full pass. Python standard library and sigrok-cli only. Written apart
from the firmware and kept from its author."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

# The decoders packaged with sigrok-cli 0.7.2 are used, so SIGROKDECODE_DIR is
# removed from sigrok-cli's environment. PS2_DECODERS, if set and not empty,
# is passed as SIGROKDECODE_DIR instead.
DECODERS = os.environ.get("PS2_DECODERS", "")

CLOCK_HZ = 10_000_000        # core clock: one cycle = 100 ns
US = CLOCK_HZ // 1_000_000   # 10 cycles a microsecond
PHASE = (30 * US, 50 * US)   # every low phase, and every high phase inside a frame
DATA_AFTER_RISE = 5 * US     # DATA changes at least this long after CLOCK rises
DATA_BEFORE_FALL = (5 * US, 25 * US)  # and this long before CLOCK falls
SETUP = (5 * US, 25 * US)    # start bit: DATA falls, CLOCK falls this much later
IDLE_MIN = 50 * US           # both lines high between frames, at least
IDLE_MAX = 20_000 * US       # and in this test at most 20 ms
FIRST = (100 * US, 2000 * US)  # the first frame's DATA fall, from cycle 0
DEADLINE = 100 * US          # a word is due within this of the stop bit's falling edge
TAIL = 2000 * US             # the run goes on this long after the last rising edge
MAX_FRAMES = 24
PARITY_ERR = 0x100           # bit 8 of an RX word
KICK = (10 * US, 20 * US)    # the decoder's extra clock pulse, after a frame's last rise

CLK, DATA = 0, 1             # P0, P1
NAME = "ps2"

# pe_sim run's flags (`pe_sim run -help`), which it also takes as any
# unambiguous prefix; an exact name wins over a longer one (-tx, -config).
SIM_FLAGS = ("bypass", "config", "config1", "cycles", "help", "inputs", "lines", "mode",
             "sampler", "stimulus", "thread1", "tx", "tx1")
ALLOWED = ("config", "mode", "sampler", "bypass", "config1", "thread1")
THE_TESTS = ("stimulus", "cycles", "inputs", "tx", "tx1")


# --------------------------------------------------------- the host words

def odd_parity_bit(byte):
    """The parity bit a keyboard sends: makes the 9 bits' ones odd."""
    return 1 - bin(byte & 0xFF).count("1") % 2


def word(byte, parity_ok):
    """The RX word for one frame, as the task sheet defines it."""
    return (byte & 0xFF) | (0 if parity_ok else PARITY_ERR)


# ------------------------------------------------------------- the frames

class Frame:
    def __init__(self, byte, parity_ok):
        self.byte = byte
        self.parity_ok = parity_ok
        p = odd_parity_bit(byte) ^ (0 if parity_ok else 1)
        self.bits = [0] + [(byte >> k) & 1 for k in range(8)] + [p, 1]
        self.dfall = None    # DATA's fall that starts the frame
        self.falls = []      # the 11 falling edges of CLOCK
        self.rises = []      # the 11 rising edges of CLOCK


class Timing:
    """How a case places its edges. Each number is fixed, a (lo, hi) range
    drawn from uniformly, or a list to choose from (see pick). `data` is one
    of 'early', 'late', 'mid', 'random': where in its allowed window a DATA
    change falls. `steady` draws one low and one high phase per frame
    instead of one per bit; `pairs` is a list of (low, high) that a frame's
    bits take in turn."""

    def __init__(self, low=None, high=None, data="random", setup=SETUP, idle=None,
                 steady=False, pairs=None):
        self.low, self.high = low or PHASE, high or PHASE
        self.data, self.setup, self.idle = data, setup, idle
        self.steady, self.pairs = steady, pairs


def pick(rng, v):
    """v itself, a uniform draw from a (lo, hi) tuple, or a choice from a list."""
    if isinstance(v, tuple):
        return rng.randint(*v)
    if isinstance(v, list):
        return pick(rng, rng.choice(v))
    return v


def default_idle(rng):
    r = rng.random()
    if r < 0.15:
        return IDLE_MIN
    if r < 0.85:
        return rng.randint(IDLE_MIN, 3000 * US)
    return rng.randint(3000 * US, IDLE_MAX)


class Case:
    def __init__(self, name, frames, timing, rng, first=None):
        self.name = name
        self.frames = frames
        t = pick(rng, first if first is not None else FIRST)
        changes = [(0, 1, 1)]          # (cycle, clock, data) from then on
        clk, dat = 1, 1
        for n, fr in enumerate(frames):
            if n:
                idle = pick(rng, timing.idle) if timing.idle is not None else default_idle(rng)
                t = frames[n - 1].rises[-1] + idle
            fr.dfall = t
            changes.append((t, 1, 0))
            dat = 0
            fall = t + pick(rng, timing.setup)
            if timing.steady:
                lo_f, hi_f = pick(rng, timing.low), pick(rng, timing.high)
            for i, b in enumerate(fr.bits):
                if timing.pairs:
                    lo, hi = timing.pairs[i % len(timing.pairs)]
                elif timing.steady:
                    lo, hi = lo_f, hi_f
                else:
                    lo, hi = pick(rng, timing.low), pick(rng, timing.high)
                if i:
                    rise = fr.rises[-1]
                    fall = rise + hi
                    if b != dat:
                        a = max(rise + DATA_AFTER_RISE, fall - DATA_BEFORE_FALL[1])
                        z = fall - DATA_BEFORE_FALL[0]
                        at = {"early": a, "late": z, "mid": (a + z) // 2}.get(timing.data)
                        if at is None:
                            at = rng.randint(a, z)
                        changes.append((at, 1, b))
                        dat = b
                fr.falls.append(fall)
                changes.append((fall, 0, dat))
                fr.rises.append(fall + lo)
                changes.append((fall + lo, 1, dat))
            assert dat == 1
        self.changes = changes
        self.cycles = frames[-1].rises[-1] + TAIL
        self.expected = [(word(f.byte, f.parity_ok), f.falls[9], f.falls[10]) for f in frames]

    def stimulus_lines(self):
        return "".join("%d %02x\n" % (c, (k << CLK) | (d << DATA)) for c, k, d in self.changes)


def scan_sequences():
    """Scan code set 2 byte sequences a keyboard really sends."""
    return [
        [0x29], [0xF0, 0x29],                        # Space make, break
        [0x5A], [0xF0, 0x5A],                        # Enter
        [0x12, 0x1A, 0xF0, 0x1A, 0xF0, 0x12],        # Shift + Z
        [0xE0, 0x75], [0xE0, 0xF0, 0x75],            # up arrow
        [0xE0, 0x11], [0xE0, 0xF0, 0x11],            # right Alt
        [0xE0, 0x12, 0xE0, 0x7C],                    # Print Screen make
        [0xE0, 0xF0, 0x7C, 0xE0, 0xF0, 0x12],        # Print Screen break
        [0xE1, 0x14, 0x77, 0xE1, 0xF0, 0x14, 0xF0, 0x77],  # Pause
        [0xEE], [0xFE], [0x00], [0xFF],              # echo, resend, errors
    ]


def frames_of(byte_list, bad=()):
    return [Frame(b, k not in bad) for k, b in enumerate(byte_list)]


def cases_for(seed):
    fixed = [
        Case("a key pressed and released, steady 12.5 kHz clock (36/44 us), DATA anywhere allowed",
             frames_of([0x5A, 0xF0, 0x5A]),
             Timing(low=36 * US, high=44 * US, data="random", setup=12 * US,
                    idle=(1000 * US, 3000 * US)),
             random.Random(101)),
        Case("fastest clock (30/30 us), earliest DATA changes, 5 us setup, 50 us idle",
             frames_of([0xE0, 0x75, 0xE0, 0xF0, 0x75, 0x00, 0xFF, 0x55]),
             Timing(low=PHASE[0], high=PHASE[0], data="early", setup=SETUP[0], idle=IDLE_MIN),
             random.Random(102), first=FIRST[0]),
        Case("slowest clock (50/50 us), DATA 25 us before the fall, 25 us setup, idles to 20 ms",
             frames_of([0xE0, 0x12, 0xE0, 0x7C, 0xE0, 0xF0, 0x7C, 0xE0, 0xF0, 0x12]),
             Timing(low=PHASE[1], high=PHASE[1], data="early", setup=SETUP[1],
                    idle=[IDLE_MAX, (5000 * US, IDLE_MAX)]),
             random.Random(103), first=FIRST[1]),
        Case("asymmetric clock, 30/50 and 50/30 us in turn, DATA 5 us before the fall",
             frames_of([0xEE, 0xFE, 0x00, 0xFF, 0x80, 0x01, 0x55, 0x2A, 0xD4]),
             Timing(pairs=[(PHASE[0], PHASE[1]), (PHASE[1], PHASE[0])], data="late",
                    setup=SETUP[0], idle=IDLE_MIN),
             random.Random(104)),
        Case("wrong parity bits, every phase random",
             frames_of([0x29, 0xF0, 0x29, 0x00, 0xFF, 0x5A, 0x80, 0x7E], bad=(0, 3, 4, 7)),
             Timing(), random.Random(105)),
        Case("Pause key, back to back at the shortest idle, every phase random",
             frames_of([0xE1, 0x14, 0x77, 0xE1, 0xF0, 0x14, 0xF0, 0x77]),
             Timing(idle=IDLE_MIN), random.Random(106)),
        Case("24 bytes, each phase 30 or 50 us at random, first frame at 100 us",
             frames_of([random.Random(107).randrange(256) for _ in range(24)], bad=(11,)),
             Timing(low=list(PHASE), high=list(PHASE), data="random"),
             random.Random(108), first=FIRST[0]),
        Case("one byte, alone in the run, with a wrong parity bit",
             frames_of([0x5A], bad=(0,)), Timing(), random.Random(109)),
    ]
    rng = random.Random(seed)
    rand = []
    seqs = scan_sequences()
    for n in range(8):
        r = random.Random(rng.random())
        if r.random() < 0.3:
            want, bs = r.randint(1, MAX_FRAMES), []
            while len(bs) < want:
                bs += r.choice(seqs)
            bs = bs[:want]
        else:
            bs = [r.randrange(256) for _ in range(r.randint(1, MAX_FRAMES))]
        bad = [k for k in range(len(bs)) if r.random() < 0.12]
        steady = r.random() < 0.5
        rand.append(Case("random %d (%s clock)" % (n, "steady" if steady else "varying"),
                         frames_of(bs, bad), Timing(steady=steady), r))
    return fixed + rand


# ---------------------------------------------------- sigrok on the stimulus

def write_vcd(path, case):
    """The two lines as the decoder gets them: the stimulus, plus one extra
    low pulse of CLOCK after each frame's last rising edge (see the top)."""
    events = [(c, "c", k) for c, k, _ in case.changes] + [(c, "d", d) for c, _, d in case.changes]
    for fr in case.frames:
        r = fr.rises[-1]
        events += [(r + KICK[0], "c", 0), (r + KICK[1], "c", 1)]
    events.sort(key=lambda e: e[0])
    level = {"c": None, "d": None}
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 c clk $end\n$var wire 1 d data $end\n")
        f.write("$upscope $end\n$enddefinitions $end\n")
        last_t = None
        for t, ch, v in events:
            if level[ch] == v:
                continue
            if t != last_t:
                f.write("#%d\n" % t)
                last_t = t
            f.write("%d%s\n" % (v, ch))
            level[ch] = v
        f.write("#%d\n" % case.cycles)


def sigrok_annotations(case):
    """[(start sample, end sample, text)] from sigrok's ps2 decoder."""
    env = dict(os.environ)
    env.pop("SIGROKDECODE_DIR", None)
    if DECODERS:
        env["SIGROKDECODE_DIR"] = DECODERS
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "ps2.vcd")
        write_vcd(path, case)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", "ps2:clk=clk:data=data",
               "-A", "ps2", "--protocol-decoder-samplenum"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or out.stderr.strip():
        raise RuntimeError("sigrok-cli failed: " + out.stderr.strip()[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append((int(m.group(1)), int(m.group(2)), m.group(3).strip()))
    return found


def check_stimulus(case):
    """sigrok must read exactly the frames the case intends, in order."""
    anns = sigrok_annotations(case)
    want = []
    for fr in case.frames:
        want += [(None, str(b)) for b in fr.bits]
        want += [(fr.falls[0], "Start bit"), (None, "Data: %02x" % fr.byte),
                 (None, "Parity OK" if fr.parity_ok else "Parity error"), (None, "Stop bit")]
    for k, ((ss, _, text), (wss, wtext)) in enumerate(zip(anns, want)):
        if text != wtext or (wss is not None and ss != wss):
            return ["sigrok's annotation %d is %r at %d, the test intends %r%s (frame %d)"
                    % (k, text, ss, wtext, "" if wss is None else " at %d" % wss, k // 15)]
    if len(anns) != len(want):
        return ["sigrok gave %d annotations, the test intends %d (%d frames)"
                % (len(anns), len(want), len(case.frames))]
    return []


# ------------------------------------------------------------ the rx check

def rx_words(sim_stdout):
    rx, rx1 = [], []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] in ("rx", "rx1"):
            (rx if part[0] == "rx" else rx1).append((int(part[1]), int(part[2])))
    return rx, rx1


def check_rx(case, sim_stdout):
    got, got1 = rx_words(sim_stdout)
    want = case.expected
    errs = []
    if got1:
        errs.append("thread 1 pushed %d words (first 0x%04x at cycle %d); it must push none"
                    % (len(got1), got1[0][1], got1[0][0]))
    for k, ((cycle, w), (ew, f9, f10)) in enumerate(zip(got, want)):
        if w != ew:
            errs.append("word %d is 0x%04x, wanted 0x%04x (byte 0x%02x, parity %s)"
                        % (k, w, ew, ew & 0xFF, "wrong" if ew & PARITY_ERR else "right"))
            break
        if not f9 <= cycle <= f10 + DEADLINE:
            errs.append("word %d pushed at cycle %d; its frame's 10th falling edge is at %d and "
                        "the word is due by %d (100 us after the 11th, at %d)"
                        % (k, cycle, f9, f10 + DEADLINE, f10))
            break
    if len(got) != len(want):
        errs.append("%d words pushed, wanted %d" % (len(got), len(want)))
    return errs


# ------------------------------------------------------------------ running

def flag_name(arg):
    """pe_sim's name for a flag, or None. Exact names win, else a unique prefix."""
    if not arg.startswith("-") or arg.startswith("--") or len(arg) < 2:
        return None
    name = arg[1:]
    if name == "?":
        return "help"
    if name in SIM_FLAGS:
        return name
    hits = [f for f in SIM_FLAGS if f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def args_problem(args, run_dir):
    """run_args.txt may hold -config, -mode, -sampler, -bypass, -config1 and
    -thread1 ps2_t1.s, each with a value, and nothing else; P0 and P1 must
    stay inputs."""
    i = 0
    while i < len(args):
        name = flag_name(args[i])
        if name in THE_TESTS:
            return "run_args.txt must not give -%s: the test does" % name
        if name not in ALLOWED:
            return ("run_args.txt may hold only -config, -mode, -sampler, -bypass, -config1 "
                    "and -thread1, not %r" % args[i])
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        value = args[i + 1]
        if name == "thread1":
            if os.path.normpath(value) != NAME + "_t1.s":
                return "run_args.txt: -thread1 must name %s_t1.s, not %r" % (NAME, value)
            if not os.path.exists(os.path.join(run_dir, NAME + "_t1.s")):
                return "run_args.txt names %s_t1.s, which is missing" % NAME
        if name == "mode":
            m = re.fullmatch(r"([0-7])=(pp|od|in)", value, re.IGNORECASE)
            if not m:
                return "run_args.txt: -mode %r is not of the form P=pp|od|in with P 0 to 7" % value
            if int(m.group(1)) in (CLK, DATA) and m.group(2).lower() != "in":
                return ("run_args.txt makes P%s %s: P0 (CLOCK) and P1 (DATA) must be inputs"
                        % (m.group(1), m.group(2)))
        i += 2
    return None


def sim_args(args, run_dir):
    """The hand-in's arguments, with -thread1's file as a full path."""
    out = list(args)
    for i in range(0, len(out) - 1, 2):
        if flag_name(out[i]) == "thread1":
            out[i + 1] = os.path.join(run_dir, NAME + "_t1.s")
    return out


def run_case(run_dir, args, case):
    """Every objection to one case, each marked with the check that made it."""
    errs = ["stimulus: " + e for e in check_stimulus(case)]
    with tempfile.TemporaryDirectory() as d:
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write(case.stimulus_lines())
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
            moved = [c for c, _, _ in case.changes[1:]]
            rate = (len(case.frames), moved[-1] - moved[0])
        shown = []
        for kind in ("judge:", "stimulus:", "simulator:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d frames): %s" % (n, case.name, len(case.frames), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
