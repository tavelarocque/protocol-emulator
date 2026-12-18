#!/usr/bin/env python3
"""Hidden acceptance test for the blind TDM audio receiver firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (tdm_audio.s, run_args.txt, and tdm_audio_t1.s if
run_args.txt names it) and pe_sim, which may be a wrapper script: it is
always invoked as RUN_DIR/pe_sim.

For each case the test
  1. builds a TDM stream as a sender clocking it would drive it: BCLK on P0,
     FS on P1, DATA on P2, at one bit clock rate from 512 kHz to 3.072 MHz,
     BCLK high for 40 % to 60 % of each period, DATA and FS changing 0 to
     2 cycles after each falling edge of BCLK, FS high for 1 to 16M - 1 bit
     clocks one bit ahead of each frame of M 16-bit slots, joined before
     the first frame and stopped after the last one or part way into the
     next, and writes it as a -stimulus file,
  2. has sigrok-cli's `tdm_audio` decoder read that same stream and requires
     it to give exactly the slots this test put in, in order, each ending
     at the rising edge of BCLK that carries its last bit,
  3. runs RUN_DIR/pe_sim on RUN_DIR/tdm_audio.s with that stimulus and the
     one TX word (the slot count N) on both threads' TX FIFOs,
  4. requires the "rx" words to be exactly slots 1 to N of every frame, in
     order, nothing extra, each pushed no earlier than the rising edge of
     BCLK that carries the slot's last bit and no later than 16 bit periods
     after it.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<payload bytes: 2 per expected word> cycles=<cycles from the
    first to the last change of the stimulus>
(none if no case passed), and a last line, ACCEPT PASS or ACCEPT FAIL. The
exit status is 0 only on a full pass. Python standard library and sigrok-cli
only. Written apart from the firmware and kept from its author."""
import math
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

NAME = "tdm_audio"
CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
F_MIN, F_MAX = 512_000, 3_072_000   # bit clock (BCLK) range
DUTY = (0.40, 0.60)          # BCLK high for this share of each period
DELAY_MAX = 2.0              # DATA and FS change 0 to 2 cycles after BCLK falls
BITS = 16                    # bits per slot
SLOTS_MAX = 8                # slots in a frame on the wire, and N, at most
FIRST_RISE_MIN = 200         # FS's first rise is seen no earlier than this cycle
LEAD_MAX = 160               # bit clocks before FS's first rise, at most
TAIL = 400                   # the run goes on this much past the last deadline
BCLK, FS, DATA = 0, 1, 2     # pins
# pe_sim run's flags, and what run_args.txt may hold
SIM_FLAGS = ("bypass", "config", "config1", "cycles", "inputs", "lines", "mode",
             "sampler", "stimulus", "thread1", "tx", "tx1", "help")
ALLOWED = ("config", "config1", "mode", "sampler", "bypass", "thread1")


def rnd(x):
    return int(math.floor(x + 0.5))


# ------------------------------------------------------------ one test case

class Case:
    """A run's stream and what must come of it.

    f: bit clock in Hz. high: share of each period BCLK is high. delay: cycles
    from a falling edge of BCLK to DATA's and FS's change. n: the host's slot
    count. m: slots per frame on the wire. width: bit clocks FS stays high.
    lead: bit clocks before the one in which FS first rises. frames: the
    values of each whole frame, m each. tail: None (the stream stops after
    the last whole frame, FS staying low) or (t, values): FS rises once more
    and t more bits follow, whose first whole slots carry `values`.
    rng gives the lead-in bits and the bits of a slot the run does not finish.
    """

    def __init__(self, name, f, high, delay, n, m, width, lead, frames, tail, rng):
        assert F_MIN <= f <= F_MAX and DUTY[0] <= high <= DUTY[1] and 0 <= delay <= DELAY_MAX
        assert 1 <= n <= m <= SLOTS_MAX and 1 <= width <= BITS * m - 1
        assert frames and all(len(fr) == m for fr in frames)
        self.name, self.f, self.high, self.delay = name, f, high, delay
        self.n, self.m, self.width = n, m, width
        T = CLOCK_HZ / f
        self.T = T
        flen = BITS * m
        # Bits: (data, fs) for each bit clock, k = 0, 1, ...
        data, fs = [], []
        for _ in range(lead + 1):            # the lead-in and the sync bit
            data.append(rng.randrange(2))
            fs.append(0)
        slots = []                           # (frame, slot 1.., value, index of LSB bit)
        for j, fr in enumerate(frames):
            for s, v in enumerate(fr):
                for i in range(BITS - 1, -1, -1):
                    data.append((v >> i) & 1)
                    fs.append(0)
                slots.append((j, s + 1, v, len(data) - 1))
        syncs = [lead + flen * j for j in range(len(frames))]
        if tail is not None:
            t, values = tail
            assert 0 <= t <= flen - 1 and len(values) == t // BITS
            syncs.append(lead + flen * len(frames))
            for s, v in enumerate(values):
                for i in range(BITS - 1, -1, -1):
                    data.append((v >> i) & 1)
                    fs.append(0)
                slots.append((len(frames), s + 1, v, len(data) - 1))
            for _ in range(t % BITS):
                data.append(rng.randrange(2))
                fs.append(0)
        for k0 in syncs:
            for k in range(k0, min(k0 + width, len(fs))):
                fs[k] = 1
        self.bits = list(zip(data, fs))
        self.syncs = syncs
        nb = len(data)
        # Where the edges fall: bit k's BCLK falls at k T, DATA and FS change
        # delay after it, BCLK rises (1 - high) T after the fall.
        fall = [rnd(k * T) for k in range(nb + 1)]
        change = [rnd(k * T + delay) for k in range(nb + 1)]
        rise = [rnd(k * T + (1 - high) * T) for k in range(nb)]
        fall[0] = change[0] = 0
        self.rise = rise
        ev = {}
        for k in range(nb):
            ev.setdefault(fall[k], {})[BCLK] = 0
            ev.setdefault(change[k], {}).update({DATA: data[k], FS: fs[k]})
            ev.setdefault(rise[k], {})[BCLK] = 1
            assert fall[k] <= change[k] <= rise[k] - 3 and rise[k] < fall[k + 1]
        ev.setdefault(fall[nb], {})[BCLK] = 0     # the clock stops low
        ev.setdefault(change[nb], {}).update({DATA: 0, FS: 0})
        level, changes = {BCLK: 0, FS: 0, DATA: 0}, []
        for c in sorted(ev):
            level.update(ev[c])
            byte = sum(v << p for p, v in level.items())
            if not changes or changes[-1][1] != byte:
                changes.append((c, byte))
        self.changes = changes
        # Promises the task sheet makes about the start.
        assert fs[:lead] == [0] * lead and lead >= 2 and lead <= LEAD_MAX
        assert rise[lead] >= FIRST_RISE_MIN
        # Every slot the decoder must give, and the words the chip must push.
        self.slots = [(j, s, v, rise[k]) for j, s, v, k in slots]
        self.deadline = int(math.floor(BITS * T))
        self.expected = [(v, r) for j, s, v, r in self.slots if s <= n]
        self.cycles = changes[-1][0] + int(math.ceil(BITS * T)) + TAIL

    def tx_words(self):
        return [tx_word(self.n)]


def tx_word(n):
    """The one TX word, as the task sheet defines it: N in bits 3..0."""
    assert 1 <= n <= SLOTS_MAX
    return n


def mhz(x):
    return x * 1_000_000


def rand_values(rng, count):
    pick = [0x0000, 0xFFFF, 0x8000, 0x0001, 0x7FFF, 0xFFFE, 0xAAAA, 0x5555]
    return [rng.choice(pick) if rng.random() < 0.15 else rng.randrange(0x10000) for _ in range(count)]


def lead_min(f, high):
    T = CLOCK_HZ / f
    lead = 2
    while rnd(lead * T + (1 - high) * T) < FIRST_RISE_MIN:
        lead += 1
    return lead


def example():
    """The task sheet's example: 2 MHz, BCLK high 60 %, DATA and FS changing
    at the falling edge, two slots a frame, FS one bit wide, eight lead-in
    bits of 0, two frames, and the stream stops."""
    class Zero:
        def randrange(self, k):
            return 0
    return lambda n: Case("the sheet's example, N = %d" % n, mhz(2), 0.60, 0.0, n, 2, 1, 8,
                          [[0xA501, 0x3C69], [0x8000, 0x0FFF]], None, Zero())


def cases_for(seed):
    r = random.Random
    fixed = [
        example()(1),
        Case("fastest clock, 8 of 8 slots, FS one bit, BCLK high 40 %, changes 2 cycles late",
             F_MAX, 0.40, 2.0, 8, 8, 1, lead_min(F_MAX, 0.40),
             [rand_values(r(201), 8) for _ in range(3)], (5, []), r(202)),
        Case("fastest clock, BCLK high 60 %, changes at the falling edge, FS 63 bits",
             F_MAX, 0.60, 0.0, 2, 4, 63, 40,
             [rand_values(r(203), 4) for _ in range(4)], None, r(204)),
        Case("slowest clock, 1 of 8 slots, FS half the frame, three whole slots after",
             F_MIN, 0.50, 1.0, 1, 8, 64, 3,
             [rand_values(r(205), 8) for _ in range(2)], (3 * 16 + 7, rand_values(r(206), 3)), r(207)),
        Case("one slot a frame, FS 15 bits",
             F_MAX, 0.40, 2.0, 1, 1, 15, 30,
             [rand_values(r(208), 1) for _ in range(6)], (0, []), r(209)),
        Case("FS high through slots 1 to 3 and on: 3 of 6 slots, FS 95 bits",
             mhz(2.4), 0.45, 0.5, 3, 6, 95, 20,
             [rand_values(r(210), 6) for _ in range(3)], (60, rand_values(r(211), 3)), r(212)),
        Case("all ones, all zeros and single bits, 4 of 4 slots",
             F_MAX, 0.40, 0.0, 4, 4, 1, 17,
             [[0x0000, 0xFFFF, 0x8000, 0x0001], [0x7FFF, 0xFFFE, 0xAAAA, 0x5555],
              [0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF], [0x0001, 0x0000, 0x0000, 0x8000]], None, r(213)),
        Case("2 of 5 slots, four whole slots after the last frame",
             mhz(1.0), 0.55, 1.5, 2, 5, 16, 50,
             [rand_values(r(214), 5) for _ in range(2)], (4 * 16, rand_values(r(215), 4)), r(216)),
    ]
    rng = random.Random(seed)
    rand = []
    for k in range(8):
        f = rng.choice([F_MIN, F_MAX, rng.uniform(F_MIN, F_MAX), rng.uniform(F_MIN, F_MAX)])
        high = rng.choice([DUTY[0], DUTY[1], rng.uniform(*DUTY)])
        delay = rng.choice([0.0, DELAY_MAX, rng.uniform(0, DELAY_MAX)])
        n = rng.randint(1, SLOTS_MAX)
        m = rng.randint(n, SLOTS_MAX)
        width = rng.choice([1, rng.randint(1, BITS * m - 1), 8 * m, BITS * m - 1])
        lo = lead_min(f, high)
        lead = rng.randint(lo, min(LEAD_MAX, lo + BITS * m))
        frames = [rand_values(rng, m) for _ in range(rng.randint(1, 5))]
        tail = None
        if rng.random() < 0.67:
            t = rng.randint(0, BITS * m - 1)
            tail = (t, rand_values(rng, t // BITS))
        rand.append(Case("random %d" % k, f, high, delay, n, m, width, lead, frames, tail,
                         random.Random(rng.random())))
    return fixed + rand


# ---------------------------------------------------- sigrok on the stimulus

def write_vcd(path, changes, cycles):
    names = {BCLK: "BCLK", FS: "FS", DATA: "DATA"}
    ids = {BCLK: "!", FS: '"', DATA: "#"}
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n")
        for p in (BCLK, FS, DATA):
            f.write("$var wire 1 %s %s $end\n" % (ids[p], names[p]))
        f.write("$upscope $end\n$enddefinitions $end\n")
        last = {}
        for cycle, byte in changes:
            f.write("#%d\n" % cycle)
            for p in (BCLK, FS, DATA):
                v = (byte >> p) & 1
                if last.get(p) != v:
                    f.write("%d%s\n" % (v, ids[p]))
                    last[p] = v
        f.write("#%d\n" % cycles)


def sigrok_annotations(case):
    """[(start sample, end sample, text)] from sigrok's tdm_audio decoder."""
    decoders = os.environ.get("TDM_SIGROKDECODE_DIR")   # default: the packaged ones
    env = {k: v for k, v in os.environ.items() if k != "SIGROKDECODE_DIR"}
    if decoders:
        env["SIGROKDECODE_DIR"] = decoders
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "tdm.vcd")
        write_vcd(path, case.changes, case.cycles)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd",
               "-P", "tdm_audio:clock=BCLK:frame=FS:data=DATA:bps=16:channels=%d:edge=rising" % case.m,
               "-A", "tdm_audio", "--protocol-decoder-samplenum"]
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
    """sigrok must give exactly the slots this test put in, each slot's
    number and value, each ending at the rising edge of its last bit."""
    anns = sigrok_annotations(case)
    errs = []
    if len(anns) != len(case.slots):
        errs.append("sigrok gave %d slots, the test put in %d" % (len(anns), len(case.slots)))
    for k, ((_, end, text), (j, s, v, r)) in enumerate(zip(anns, case.slots)):
        want = "Channel %d: %04x" % (s, v)
        if text != want or end != r:
            errs.append("sigrok's slot %d is %r ending at %d, the test put %r ending at %d"
                        % (k, text, end, want, r))
            break
    return errs


# ------------------------------------------------------------ the rx check

def rx_words(sim_stdout):
    out = []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "rx":
            out.append((int(part[1]), int(part[2])))
    return out


def check_rx(case, sim_stdout):
    got = rx_words(sim_stdout)
    want = case.expected
    errs = []
    for k, ((cycle, w), (ew, r)) in enumerate(zip(got, want)):
        if w != ew:
            errs.append("word %d is 0x%04x, wanted 0x%04x" % (k, w, ew))
            break
        if not r <= cycle <= r + case.deadline:
            errs.append("word %d pushed at cycle %d, %d cycles after the rising edge of its last bit "
                        "(allowed 0 to %d)" % (k, cycle, cycle - r, case.deadline))
            break
    if len(got) != len(want):
        errs.append("%d words pushed, wanted %d" % (len(got), len(want)))
    return errs


# ------------------------------------------------------------------ running

def resolve(token):
    """The pe_sim flag a token names (pe_sim takes any unambiguous prefix),
    or None."""
    if not token.startswith("-") or len(token) < 2:
        return None
    name = token[1:]
    if name in SIM_FLAGS:
        return name
    hits = [f for f in SIM_FLAGS if f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def parse_args(args, run_dir):
    """(problem or None, the arguments to give pe_sim). run_args.txt may hold
    -config, -mode, -sampler, -bypass, -config1 and -thread1 tdm_audio_t1.s,
    each with a value, and nothing else; P0, P1 and P2 must stay inputs."""
    out, i = [], 0
    while i < len(args):
        flag = resolve(args[i])
        if flag in ("stimulus", "cycles", "tx", "tx1", "inputs"):
            return "run_args.txt must not give -%s: the test gives it" % flag, None
        if flag not in ALLOWED:
            return ("run_args.txt may hold only -config, -mode, -sampler, -bypass, -config1 "
                    "and -thread1, not %r" % args[i]), None
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i], None
        value = args[i + 1]
        if flag == "thread1":
            if os.path.normpath(value) != NAME + "_t1.s":
                return "run_args.txt: -thread1 must name %s_t1.s, not %r" % (NAME, value), None
            path = os.path.join(run_dir, NAME + "_t1.s")
            if not os.path.exists(path):
                return "%s_t1.s is missing from %s" % (NAME, run_dir), None
            value = path
        if flag == "mode":
            m = re.fullmatch(r"([0-7])=(pp|od|in)", value, re.IGNORECASE)
            if not m:
                return "run_args.txt: -mode %r is not P=pp, P=od or P=in with P from 0 to 7" % value, None
            if int(m.group(1)) in (BCLK, FS, DATA) and m.group(2).lower() != "in":
                return "run_args.txt: P%s must stay an input, not %r" % (m.group(1), value), None
        out += [args[i], value]
        i += 2
    return None, out


def run_case(run_dir, args, case):
    """Every objection to one case, each marked with the check that made it."""
    errs = ["stimulus: " + e for e in check_stimulus(case)]
    with tempfile.TemporaryDirectory() as d:
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, byte) for c, byte in case.changes))
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in case.tx_words()))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-tx", tx, "-tx1", tx, "-stimulus", st, "-cycles", str(case.cycles)] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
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
            problem, args = parse_args(shlex.split(" ".join(lines)), run_dir)
            if problem:
                setup.append(problem)
        except (OSError, ValueError) as e:
            setup.append("run_args.txt: %s" % e)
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
            rate = (2 * len(case.expected), moved[-1] - moved[0])
        shown = []
        for kind in ("judge:", "stimulus:", "simulator:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %.4f MHz, N=%d, M=%d, %d words): %s"
              % (n, case.name, case.f / 1e6, case.n, case.m, len(case.expected), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
