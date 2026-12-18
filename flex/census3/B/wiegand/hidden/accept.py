#!/usr/bin/env python3
"""Hidden acceptance test for the blind Wiegand receiver firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (wiegand.s, run_args.txt, notes.md, and
wiegand_t1.s if run_args.txt names it) and pe_sim, which may be a wrapper
script: it is always invoked as RUN_DIR/pe_sim. The chip only receives: the
host sends no words.

For each case the test
  1. builds what a Wiegand card reader puts on the two data lines: frames of
     26 and 34 bits (data, a leading even parity bit over the first half and
     a trailing odd parity bit over the second half, some of them damaged
     on purpose), with pulse widths of 20 to 100 us and pulse intervals of
     200 us to 20 ms, and writes it as a -stimulus file (P0 = DATA0,
     P1 = DATA1, idle high, a pulse is low),
  2. has sigrok-cli's packaged `wiegand` decoder read that same signal and
     requires it to report exactly the frames the case intends, bit for bit,
     each starting at its first pulse, and nothing else (no "invalid"),
  3. runs RUN_DIR/pe_sim on RUN_DIR/wiegand.s with that stimulus and the
     flags of run_args.txt,
  4. requires the "rx" words (thread 0's RX FIFO) to be exactly three per
     frame, in order, with nothing extra: the first 16 data bits, the
     remaining data bits, and a status word (bit 0: a 34-bit frame; bit 1:
     the leading parity bit is wrong; bit 2: the trailing parity bit is
     wrong), each pushed no earlier than its frame's first pulse begins and
     no later than 40 ms after its frame's last pulse begins.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<data bits of its frames / 8> cycles=<cycles from the first
    to the last change of the lines in the stimulus>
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

CLOCK_HZ = 1_000_000          # core clock: one cycle = 1 us
US = 1
MS = 1000
WIDTH = (20 * US, 100 * US)   # a pulse is this long (line low)
INTERVAL = (200 * US, 20 * MS)  # from one pulse's start to the next one's, in a frame
GAP = (50 * MS, 150 * MS)     # from a frame's last pulse start to the next frame's first
FIRST_AT = (2 * MS, 50 * MS)  # the run's first pulse begins in this window
DUE = 40 * MS                 # a frame's words, at the latest, after its last pulse begins
TAIL = 60 * MS                # the run goes on this long after the last pulse begins
IDLE = 0x03                   # both lines high, P2..P7 low
NAME = "wiegand"
BITWIDTH_MS = 32              # the decoder's option: longer than any interval, shorter than any gap

# pe_sim run's flags. The hand-in may give the first group; the test gives the
# second; the rest are refused too.
ALLOWED = ("config", "config1", "mode", "sampler", "bypass", "thread1")
TEST_GIVES = ("tx", "tx1", "cycles", "inputs", "stimulus")
SIM_FLAGS = ALLOWED + TEST_GIVES + ("lines", "help", "?")


# ------------------------------------------------------------ the frames

class Frame:
    """One Wiegand frame: `nbits` (26 or 34), the data between the parity
    bits as a number (first bit sent most significant), and which parity
    bits are damaged (inverted)."""

    def __init__(self, nbits, data, bad_lead=False, bad_trail=False):
        assert nbits in (26, 34)
        self.nbits, self.data = nbits, data
        self.bad_lead, self.bad_trail = bad_lead, bad_trail
        n = nbits - 2
        assert 0 <= data < 1 << n
        d = [(data >> (n - 1 - k)) & 1 for k in range(n)]
        first, second = d[:n // 2], d[n // 2:]
        lead = sum(first) % 2              # even parity over bit 1 and the first half
        trail = 1 - sum(second) % 2        # odd parity over the second half and the last bit
        self.bits = [lead ^ bad_lead] + d + [trail ^ bad_trail]

    def words(self):
        return words_for(self.nbits, self.data, self.bad_lead, self.bad_trail)

    def data_bits(self):
        return self.nbits - 2


def words_for(nbits, data, bad_lead, bad_trail):
    """The three RX words of one frame, as the task sheet defines them."""
    rest = nbits - 2 - 16
    return [data >> rest, data & ((1 << rest) - 1),
            (1 if nbits == 34 else 0) | (2 if bad_lead else 0) | (4 if bad_trail else 0)]


def timing(style, n, rng, width=None, interval=None):
    """[(width, interval to the next pulse)] for a frame of n bits."""
    out = []
    if style == "steady":
        w = width if width is not None else rng.randint(*WIDTH)
        i = interval if interval is not None else log_uniform(rng, *INTERVAL)
        out = [(w, i)] * n
    elif style == "wild":
        out = [(rng.randint(*WIDTH), log_uniform(rng, *INTERVAL)) for _ in range(n)]
    elif style == "alternate":
        out = [(WIDTH[k % 2], INTERVAL[k % 2]) for k in range(n)]
    else:
        raise ValueError(style)
    return out


def log_uniform(rng, lo, hi):
    """Spread over the decades, both ends reachable."""
    r = rng.random()
    if r < 0.08:
        return lo
    if r > 0.92:
        return hi
    return min(hi, max(lo, int(round(lo * (hi / lo) ** rng.random()))))


class Case:
    """A run: frames, each with its pulse timing, and the gaps between them.
    pulses: [(start, end, bit, frame index)]; changes: [(cycle, input HEX)];
    expected: [(word, earliest cycle, latest cycle)]."""

    def __init__(self, name, frames, times, gaps, first_at):
        assert len(frames) == len(times) and len(gaps) == len(frames) - 1
        self.name, self.frames = name, frames
        pulses, t = [], first_at
        self.frame_span = []
        for k, (fr, tm) in enumerate(zip(frames, times)):
            assert len(tm) == fr.nbits
            begin = t
            for j, (bit, (w, i)) in enumerate(zip(fr.bits, tm)):
                assert WIDTH[0] <= w <= WIDTH[1] and INTERVAL[0] <= i <= INTERVAL[1] and w < i
                pulses.append((t, t + w, bit, k))
                last = t
                if j < fr.nbits - 1:
                    t += i
            self.frame_span.append((begin, last))
            if k < len(gaps):
                assert GAP[0] <= gaps[k] <= GAP[1]
                t = last + gaps[k]
        self.pulses = pulses
        changes = [(0, IDLE)]
        for s, e, bit, _ in pulses:
            line = 1 if bit else 0               # a 0 is a pulse on DATA0 (P0), a 1 on DATA1 (P1)
            changes += [(s, IDLE & ~(1 << line)), (e, IDLE)]
        self.changes = changes
        self.cycles = pulses[-1][0] + TAIL
        self.expected = []
        for fr, (begin, last) in zip(frames, self.frame_span):
            self.expected += [(w, begin, last + DUE) for w in fr.words()]

    def payload_bytes(self):
        return sum(fr.data_bits() for fr in self.frames) // 8


def cases_for(seed):
    R = random.Random
    fixed = []
    # 0: the sheet's examples, at a typical reader's pace.
    fixed.append(Case("the sheet's examples: 50 us pulses 2 ms apart",
                      [Frame(26, 0x413039), Frame(34, 0x12345678), Frame(26, 0x413039, bad_trail=True)],
                      [timing("steady", 26, None, 50, 2 * MS), timing("steady", 34, None, 50, 2 * MS),
                       timing("steady", 26, None, 50, 2 * MS)],
                      [60 * MS, 60 * MS], 10 * MS))
    rng = R(201)
    fixed.append(Case("fastest: 20 us pulses 200 us apart, shortest gaps",
                      [Frame(26, rng.getrandbits(24)), Frame(34, rng.getrandbits(32)),
                       Frame(34, rng.getrandbits(32)), Frame(26, rng.getrandbits(24))],
                      [timing("steady", n, None, 20, 200) for n in (26, 34, 34, 26)],
                      [GAP[0]] * 3, FIRST_AT[0]))
    rng = R(202)
    fixed.append(Case("slowest: 100 us pulses 20 ms apart, longest gap",
                      [Frame(34, rng.getrandbits(32)), Frame(26, rng.getrandbits(24))],
                      [timing("steady", 34, None, 100, 20 * MS), timing("steady", 26, None, 100, 20 * MS)],
                      [GAP[1]], FIRST_AT[1]))
    rng = R(203)
    fixed.append(Case("widest pulses at the shortest interval: 100 us pulses 200 us apart",
                      [Frame(34, rng.getrandbits(32)), Frame(26, rng.getrandbits(24))],
                      [timing("steady", 34, None, 100, 200), timing("steady", 26, None, 100, 200)],
                      [GAP[0]], 5 * MS))
    rng = R(204)
    fixed.append(Case("narrowest pulses at the longest interval: 20 us pulses 20 ms apart",
                      [Frame(26, rng.getrandbits(24)), Frame(34, rng.getrandbits(32))],
                      [timing("steady", 26, None, 20, 20 * MS), timing("steady", 34, None, 20, 20 * MS)],
                      [GAP[0]], 3 * MS))
    rng = R(205)
    fixed.append(Case("intervals alternating 20 ms and 200 us, widths 20 and 100 us",
                      [Frame(34, rng.getrandbits(32)), Frame(26, rng.getrandbits(24))],
                      [timing("alternate", 34, None), timing("alternate", 26, None)],
                      [GAP[0]], 4 * MS))
    rng = R(206)
    damaged = [Frame(26, rng.getrandbits(24), bad_lead=True), Frame(26, rng.getrandbits(24), bad_trail=True),
               Frame(34, rng.getrandbits(32), bad_lead=True, bad_trail=True),
               Frame(34, rng.getrandbits(32), bad_lead=True), Frame(34, rng.getrandbits(32), bad_trail=True),
               Frame(26, rng.getrandbits(24), bad_lead=True, bad_trail=True)]
    fixed.append(Case("parity damaged: leading, trailing and both, in both lengths",
                      damaged, [timing("steady", f.nbits, None, 40, 1 * MS) for f in damaged],
                      [70 * MS] * 5, 6 * MS))
    extremes = [Frame(26, 0), Frame(26, (1 << 24) - 1), Frame(34, 0), Frame(34, (1 << 32) - 1),
                Frame(26, 0xFFF000), Frame(34, 0x0000FFFF)]
    fixed.append(Case("data all 0s, all 1s and one half of each",
                      extremes, [timing("steady", f.nbits, None, 60, 1500) for f in extremes],
                      [55 * MS] * 5, 8 * MS))
    rng = R(208)
    wild = [Frame(34, rng.getrandbits(32)), Frame(26, rng.getrandbits(24)), Frame(34, rng.getrandbits(32))]
    fixed.append(Case("every pulse's width and interval drawn on its own",
                      wild, [timing("wild", f.nbits, rng) for f in wild], [GAP[0], GAP[1]], 20 * MS))
    rng = R(seed)
    rand = []
    for n in range(8):
        frames, times = [], []
        style = rng.choice(["steady", "steady", "wild"])
        for _ in range(rng.randint(1, 4)):
            nbits = rng.choice((26, 34))
            bad = rng.random()
            fr = Frame(nbits, rng.getrandbits(nbits - 2),
                       bad_lead=bad < 0.15 or 0.25 <= bad < 0.3, bad_trail=0.15 <= bad < 0.3)
            frames.append(fr)
            times.append(timing(style, nbits, rng))
        gaps = [rng.randint(*GAP) for _ in frames[1:]]
        rand.append(Case("random %d, %s" % (n, style), frames, times, gaps, rng.randint(*FIRST_AT)))
    return fixed + rand


# ---------------------------------------------------- sigrok on the stimulus

def write_vcd(path, changes, cycles):
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! D0 $end\n$var wire 1 \" D1 $end\n")
        f.write("$upscope $end\n$enddefinitions $end\n")
        for cycle, levels in changes:
            f.write("#%d\n%d!\n%d\"\n" % (cycle, levels & 1, (levels >> 1) & 1))
        f.write("#%d\n" % cycles)


def sigrok_annotations(case):
    """[(start sample, end sample, row, text)] from sigrok's packaged wiegand
    decoder (no SIGROKDECODE_DIR: the decoders sigrok-cli 0.7.2 ships)."""
    env = {k: v for k, v in os.environ.items() if k != "SIGROKDECODE_DIR"}
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "lines.vcd")
        write_vcd(path, case.changes, case.cycles)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd",
               "-P", "wiegand:d0=D0:d1=D1:active=low:bitwidth_ms=%d" % BITWIDTH_MS,
               "-A", "wiegand=bits:state", "--protocol-decoder-samplenum"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or out.stderr.strip():
        raise RuntimeError("sigrok-cli failed: " + out.stderr.strip()[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) wiegand-\d+: (.*)$", line)
        if m:
            found.append((int(m.group(1)), int(m.group(2)), m.group(3)))
        elif line.strip():
            raise RuntimeError("sigrok-cli printed %r" % line[:100])
    return found


def check_stimulus(case):
    """sigrok must read every frame the case intends, bit for bit, starting
    at its first pulse, and nothing else."""
    anns = sigrok_annotations(case)
    frames = [(ss, text) for ss, _, text in anns if text not in ("0", "1")]
    bits = [(ss, text) for ss, _, text in anns if text in ("0", "1")]
    want_frames = [(begin, "%d bits %s" % (fr.nbits, "".join(map(str, fr.bits))))
                   for fr, (begin, _) in zip(case.frames, case.frame_span)]
    want_bits = [(s, str(b)) for s, _, b, _ in case.pulses]
    errs = []
    if frames != want_frames:
        k = next((k for k, (a, b) in enumerate(zip(frames, want_frames)) if a != b), min(len(frames), len(want_frames)))
        errs.append("sigrok read %d frames, the case has %d; first difference at frame %d: %r, wanted %r"
                    % (len(frames), len(want_frames), k, frames[k] if k < len(frames) else None,
                       want_frames[k] if k < len(want_frames) else None))
    if sorted(bits) != want_bits:
        errs.append("sigrok's bits differ from the case's pulses (%d read, %d sent)" % (len(bits), len(want_bits)))
    return errs


# ------------------------------------------------------------ the rx check

def rx_words(sim_stdout):
    """[(cycle, word)] that thread 0 pushed ("rx" lines; "rx1" is thread 1's
    and the host does not read it)."""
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
    for k, ((cycle, w), (ew, lo, hi)) in enumerate(zip(got, want)):
        fr, which = k // 3, ("first data word", "second data word", "status word")[k % 3]
        if w != ew:
            errs.append("word %d (frame %d, %s) is 0x%04x, wanted 0x%04x"
                        % (k, fr, which, w, ew))
            break
        if not lo <= cycle <= hi:
            errs.append("word %d (frame %d, %s) pushed at cycle %d; allowed %d to %d"
                        " (its frame's first pulse, to 40 ms after its last pulse begins)"
                        % (k, fr, which, cycle, lo, hi))
            break
    if len(got) != len(want):
        errs.append("%d words pushed, wanted %d" % (len(got), len(want)))
    return errs


# ------------------------------------------------------------------ running

def resolve(flag):
    """pe_sim's rule: an exact name, or else a prefix of exactly one."""
    name = flag[1:] if flag.startswith("-") and len(flag) > 1 else None
    if name is None:
        return None, "%r is not a flag" % flag
    if name in SIM_FLAGS:
        return name, None
    hits = [f for f in SIM_FLAGS if f.startswith(name)]
    if len(hits) == 1:
        return hits[0], None
    return None, ("%s is an ambiguous prefix" % flag) if hits else ("unknown flag %s" % flag)


def args_problem(args, run_dir):
    """run_args.txt may hold -config, -mode, -sampler, -bypass, -config1 and
    -thread1 wiegand_t1.s, each with a value, and nothing else. P0 and P1
    must stay inputs. Returns (problem or None, args with -thread1's file
    made absolute)."""
    out, i = [], 0
    while i < len(args):
        name, why = resolve(args[i])
        if name in TEST_GIVES:
            return "run_args.txt must not give -%s: the test gives it" % name, None
        if name not in ALLOWED:
            return "run_args.txt may hold only -%s, not %r (%s)" % (
                ", -".join(ALLOWED), args[i], why or "not a hand-in flag"), None
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i], None
        value = args[i + 1]
        if name == "mode":
            # pe_sim reads the pin as any OCaml integer (0x0, +0, 00) and the
            # mode in any case: only the plain form is accepted here.
            m = re.match(r"^([0-7])=(pp|od|in)$", value, re.IGNORECASE)
            if not m:
                return "run_args.txt: -mode %r is not of the form P=pp|od|in with P a digit 0 to 7" % value, None
            if int(m.group(1)) in (0, 1) and m.group(2).lower() != "in":
                return "run_args.txt: P%s is a data line and must be an input, not %r" % (m.group(1), value), None
        if name == "thread1":
            if value != NAME + "_t1.s":
                return "run_args.txt: -thread1 must name %s_t1.s, not %r" % (NAME, value), None
            if not os.path.isfile(os.path.join(run_dir, value)):
                return "run_args.txt names %s, which is not in the hand-in" % value, None
            value = os.path.join(run_dir, value)
        out += [args[i], value]
        i += 2
    return None, out


def run_case(run_dir, args, case):
    """Every objection to one case, each marked with the check that made it."""
    errs = ["stimulus: " + e for e in check_stimulus(case)]
    with tempfile.TemporaryDirectory() as d:
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, v) for c, v in case.changes))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-stimulus", st, "-cycles", str(case.cycles)] + args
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
    for name in ("pe_sim", NAME + ".s", "run_args.txt", "notes.md"):
        if not os.path.exists(os.path.join(run_dir, name)):
            setup.append("%s is missing from %s" % (name, run_dir))
    args = []
    if not setup:
        try:
            with open(os.path.join(run_dir, "run_args.txt")) as f:
                lines = [l for l in f.read().splitlines() if l.strip()]
            if len(lines) > 1:
                setup.append("run_args.txt must be one line")
            problem, args = args_problem(shlex.split(" ".join(lines)), run_dir)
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
            rate = (case.payload_bytes(), moved[-1] - moved[0])
        shown = []
        for kind in ("judge:", "stimulus:", "simulator:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d frames of %s bits, %d words): %s"
              % (n, case.name, len(case.frames), "/".join(str(f.nbits) for f in case.frames),
                 len(case.expected), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
