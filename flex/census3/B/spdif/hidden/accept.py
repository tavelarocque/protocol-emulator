#!/usr/bin/env python3
"""Hidden acceptance test for the blind S/PDIF receiver firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (spdif.s, run_args.txt, optionally spdif_t1.s) and
pe_sim, which may be a wrapper script: it is always invoked as RUN_DIR/pe_sim.
The chip only receives: there are no TX words.

For each case the test
  1. builds the biphase-mark S/PDIF stream (IEC 60958) a source would put on
     P0: 48 kHz frames of two subframes, preambles B, M and W, 24-bit samples
     in time slots 4 to 27, validity, user and channel-status bits and an
     even parity bit, the stream up to 1000 ppm fast or slow and every edge
     moved up to 1 cycle (20 ns) from its exact place, joined part way
     through a block; some cases damage the parity of some subframes,
  2. has sigrok-cli's packaged `spdif` decoder read that same signal and
     requires it to give, for every subframe the firmware is to report, the
     preamble, the 24-bit sample, V, U, C and the parity bit the test put
     there, starting at the same sample, so the input is S/PDIF as an
     independent decoder reads it,
  3. runs RUN_DIR/pe_sim on RUN_DIR/spdif.s with that stimulus and the
     arguments of run_args.txt,
  4. requires the "rx" words to be exactly the expected words, in order,
     with nothing extra, each pushed no earlier than its subframe's first
     edge and no later than 600 cycles after the edge that ends it; thread 1
     must push nothing.

The words, as the task sheet fixes them: two per subframe, from the first B
preamble on. Word 1 is bits 15..0 of the 24-bit sample. Word 2 is: bits 7..0
the sample's bits 23..16, bit 8 V, bit 9 U, bit 10 C, bit 11 set when the
subframe's parity is wrong, bit 12 set in the second subframe of a frame
(preamble W), bit 13 set on a B preamble, bits 15..14 zero.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<3 per reported subframe> cycles=<cycles from the first
    reported subframe's first edge to the stream's last edge>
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

CLOCK_HZ = 50_000_000            # core clock: one cycle = 20 ns
FS = 48_000                      # sample rate: frames a second
UI = CLOCK_HZ / (FS * 128)       # one unit interval (half a time slot): 8.138 cycles
PPM = 1000                       # the stream may be this far fast or slow
JITTER = 1.0                     # cycles an edge may move from its exact place (before rounding)
CLEAN = 1100                     # edges before this cycle carry no jitter (see README)
DEADLINE = 600                   # cycles after a subframe's end edge its words are due by
TAIL = 4000                      # cycles the run goes on after the stream's last edge
VCD_NS = 10                      # VCD timescale: two samples a cycle (20 ns is no VCD unit)
SAMPLES_PER_CYCLE = 20 // VCD_NS
PIN = 0                          # P0
# Preambles as IEC 60958 draws them after a 0: eight UI (four time slots) each.
PREAMBLE = {"B": (1, 1, 1, 0, 1, 0, 0, 0),
            "M": (1, 1, 1, 0, 0, 0, 1, 0),
            "W": (1, 1, 1, 0, 0, 1, 0, 0)}
# pe_sim run's flags, and which of them run_args.txt may give.
SIM_FLAGS = ("bypass", "config", "config1", "cycles", "inputs", "lines", "mode",
             "sampler", "stimulus", "thread1", "tx", "tx1", "help")
ALLOWED = ("config", "mode", "sampler", "bypass", "config1", "thread1")
F_V, F_U, F_C, F_PERR, F_SUB2, F_BLOCK = 0x100, 0x200, 0x400, 0x800, 0x1000, 0x2000


# ------------------------------------------------------------ the interface

def words(sample, v, u, c, parity_bad, preamble):
    """The two RX words for one subframe, as the task sheet defines them."""
    w1 = sample & 0xFFFF
    w2 = (sample >> 16) & 0xFF
    w2 |= (F_V if v else 0) | (F_U if u else 0) | (F_C if c else 0)
    w2 |= F_PERR if parity_bad else 0
    w2 |= F_SUB2 if preamble == "W" else 0
    w2 |= F_BLOCK if preamble == "B" else 0
    return [w1, w2]


# ------------------------------------------------------------ the stream

def channel_status(rng, channel):
    """192 channel-status bits of a consumer (IEC 60958-3) source: consumer
    use, linear PCM, a random category code, the channel number, 48 kHz,
    Level II accuracy, 24-bit words. Only their values on the line matter
    here; nothing checks what they mean."""
    cs = [0] * 192
    cs[2] = rng.randrange(2)                     # copyright
    for k in range(8, 16):                       # category code
        cs[k] = rng.randrange(2)
    for k in range(4):                           # channel number, bits 20-23
        cs[20 + k] = (channel >> k) & 1
    cs[25] = 1                                   # 48 kHz
    cs[32] = 1                                   # word length: max 24 bits
    cs[33], cs[35] = 1, 1                        # ... 24 bits
    return cs


class Subframe:
    def __init__(self, preamble, sample, v, u, c, damaged):
        self.preamble, self.sample, self.v, self.u, self.c = preamble, sample, v, u, c
        data = [(sample >> k) & 1 for k in range(24)] + [v, u, c]
        self.parity = sum(data) % 2 ^ (1 if damaged else 0)
        self.damaged = damaged
        self.bits = data + [self.parity]         # time slots 4..31, one bit each
        self.first = self.end = None             # cycles of its first edge, and of the edge ending it


class Case:
    """One run: the stream on P0, and what must come of it.

    prefix whole frames (none of them a block start) follow part of one more
    frame, then `frames` frames from a block start, which are reported; then
    one more edge and the line holds its level until the run ends."""

    def __init__(self, name, rng, prefix, frames, ppm=0.0, jitter="random",
                 samples=None, damage=(), vrate=0.05, join=None):
        assert 2 <= prefix <= 190 and frames >= 1
        self.name = name
        cs = (channel_status(rng, 1), channel_status(rng, 2))
        if samples is None:
            samples = lambda n, ch: rng.randrange(1 << 24)  # noqa: E731
        subs = []
        first_n = 192 - prefix - 1                # the frame joined part way through
        total = prefix + 1 + frames
        for i in range(total):
            n = (first_n + i) % 192               # frame number within its block
            reported = i >= prefix + 1
            for ch in (0, 1):
                pre = "W" if ch else ("B" if n == 0 else "M")
                k = len(subs) - 2 * (prefix + 1)  # index among the reported subframes
                sample = samples(k // 2, ch) if reported else rng.randrange(1 << 24)
                v = int(rng.random() < vrate)
                subs.append(Subframe(pre, sample & 0xFFFFFF, v, rng.randrange(2), cs[ch][n],
                                     reported and k in damage))
        # Time slots: levels, and which slot each subframe starts at.
        level, slots, starts = rng.randrange(2), [], []
        for s in subs:
            starts.append(len(slots))
            pat = PREAMBLE[s.preamble]
            slots += [p ^ level for p in pat]
            level = slots[-1]
            for b in s.bits:
                a = 1 - level
                slots += [a, a ^ b]
                level = a ^ b
        end_slot = len(slots)
        slots.append(1 - level)                   # the edge that ends the last bit
        ui = UI / (1 + ppm * 1e-6)
        if join is None:
            join = rng.uniform(0, 128 * ui)       # cycles into the first (partial) frame
        self.ppm, self.ui = ppm, ui
        edge_at = {}
        changes = [(0, slots[0])]               # the level at cycle 0, then each change
        n_edge = 0
        for k in range(1, len(slots)):
            if slots[k] == slots[k - 1]:
                continue
            t = k * ui - join
            if t < CLEAN or jitter == "none":
                j = 0.0
            elif jitter == "extreme":
                j = JITTER if n_edge % 2 else -JITTER
            else:
                j = rng.uniform(-JITTER, JITTER)
            n_edge += 1
            c = int(math.floor(t + j + 0.5))
            if c <= 0:                            # before the run: sets the level at cycle 0
                changes[0] = (0, slots[k])
                continue
            assert c > changes[-1][0]
            changes.append((c, slots[k]))
            edge_at[k] = c
        self.changes = changes
        for i, s in enumerate(subs):
            s.first = edge_at.get(starts[i])
            s.end = edge_at.get(starts[i + 1] if i + 1 < len(subs) else end_slot)
        self.subs = subs
        self.reported = subs[2 * (prefix + 1):]
        assert all(s.first is not None and s.end is not None for s in self.reported)
        self.last_edge = changes[-1][0]
        self.cycles = self.last_edge + TAIL
        self.expected = []
        for s in self.reported:
            for w in words(s.sample, s.v, s.u, s.c, s.damaged, s.preamble):
                self.expected.append((w, s.first, s.end))


def cases_for(seed):
    def const(values):
        return lambda n, ch: values[(2 * n + ch) % len(values)]

    def sine(n, ch):
        amp = (1 << 23) - 1
        return int(round(amp * math.sin(2 * math.pi * 997 * n / FS + ch * math.pi / 2))) & 0xFFFFFF

    fixed = [
        Case("silence: every sample 0", random.Random(201), 2, 12, samples=const([0])),
        Case("full scale: 0xFFFFFF 0x800000 0x7FFFFF 0x000001 0xAAAAAA 0x555555",
             random.Random(202), 3, 12,
             samples=const([0xFFFFFF, 0x800000, 0x7FFFFF, 0x000001, 0xAAAAAA, 0x555555])),
        Case("1000 ppm slow, edges 1 cycle early and late in turn", random.Random(203), 4, 24,
             ppm=-PPM, jitter="extreme"),
        Case("1000 ppm fast, edges 1 cycle early and late in turn", random.Random(204), 5, 24,
             ppm=PPM, jitter="extreme"),
        Case("997 Hz sine, both channels, every V set", random.Random(205), 6, 40, samples=sine,
             vrate=1.0),
        Case("parity damaged in 5 subframes", random.Random(206), 7, 16,
             damage={0, 3, 4, 17, 31}),
        Case("joined 190 frames before the block start", random.Random(207), 190, 6),
        Case("across a block boundary: 197 frames, two B preambles", random.Random(208), 2, 197,
             damage={150, 385}),
        Case("joined in the first slot of a frame, no jitter", random.Random(209), 2, 8,
             jitter="none", join=0.5),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        frames = rng.randint(3, 40)
        damage = set()
        if rng.random() < 0.5:
            damage = set(rng.sample(range(2 * frames), rng.randint(1, 3)))
        rand.append(Case("random %d" % n, random.Random(rng.random()), rng.randint(2, 40), frames,
                         ppm=rng.uniform(-PPM, PPM), jitter="random", damage=damage,
                         vrate=rng.choice([0.0, 0.05, 0.5])))
    return fixed + rand


# ---------------------------------------------------- sigrok on the stimulus

def vcd_sample(cycle, origin):
    """The VCD sample of a cycle: the capture starts one sample before the
    stream's first edge (see README), two samples a cycle."""
    return (cycle - origin) * SAMPLES_PER_CYCLE + 1


def write_vcd(path, changes, cycles):
    origin = changes[1][0]
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % VCD_NS)
        f.write("$scope module pins $end\n$var wire 1 ! P0 $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        f.write("#0\n%d!\n" % changes[0][1])
        for cycle, level in changes[1:]:
            f.write("#%d\n%d!\n" % (vcd_sample(cycle, origin), level))
        f.write("#%d\n" % vcd_sample(cycles, origin))


def sigrok_annotations(case):
    """[(start sample, end sample, text)] from sigrok's spdif decoder, in the
    order it gives them."""
    with tempfile.TemporaryDirectory() as d:
        vcd = os.path.join(d, "p0.vcd")
        write_vcd(vcd, case.changes, case.cycles)
        cmd = ["sigrok-cli", "-i", vcd, "-I", "vcd", "-P", "spdif:data=P0",
               "-A", "spdif", "--protocol-decoder-samplenum"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
    if out.returncode != 0 or out.stderr.strip():
        raise RuntimeError("sigrok-cli failed: " + out.stderr.strip()[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append((int(m.group(1)), int(m.group(2)), m.group(3).strip()))
    return found


def sigrok_subframes(anns, origin):
    """[{preamble, at, sample, v, u, c, p}] from the decoder's annotations:
    a record starts at each preamble and gathers the fields after it."""
    out, cur = [], None
    for ss, _, text in anns:
        m = re.match(r"Preamble ([BMW])$|Unknown Preamble$", text)
        if m:
            cur = {"preamble": m.group(1) or "?", "at": (ss - 1) / SAMPLES_PER_CYCLE + origin}
            out.append(cur)
            continue
        if cur is None:
            continue
        m = re.match(r"Audio 0x([0-9a-f]+)$", text)
        if m:
            cur["sample"] = int(m.group(1), 16)
        elif text in ("V", "E"):
            cur["v"] = int(text == "E")
        elif re.match(r"[SCP]: [01]$", text):
            cur[{"S": "u", "C": "c", "P": "p"}[text[0]]] = int(text[-1])
    return out


def check_stimulus(case):
    """sigrok must read every subframe to be reported as the test made it."""
    got = sigrok_subframes(sigrok_annotations(case), case.changes[1][0])
    want = case.reported
    starts = [g["at"] for g in got]
    if want[0].first not in starts:
        return ["sigrok found no preamble at the first B (cycle %d)" % want[0].first]
    k0 = starts.index(want[0].first)
    got = got[k0:]
    errs = []
    if len(got) != len(want):
        errs.append("sigrok read %d subframes from the first B, the test made %d" % (len(got), len(want)))
    for k, (g, s) in enumerate(zip(got, want)):
        mine = {"preamble": s.preamble, "at": s.first, "sample": s.sample, "v": s.v, "u": s.u,
                "c": s.c, "p": s.parity}
        if g != mine:
            errs.append("subframe %d: sigrok read %s, the test made %s" % (k, g, mine))
            break
    return errs


# ------------------------------------------------------------ the rx check

def rx_words(sim_stdout, tag="rx"):
    out = []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == tag:
            out.append((int(part[1]), int(part[2])))
    return out


def check_rx(case, sim_stdout):
    got = rx_words(sim_stdout)
    want = case.expected
    errs = []
    for k, ((cycle, w), (ew, first, end)) in enumerate(zip(got, want)):
        if w != ew:
            errs.append("word %d (subframe %d, word %d) is 0x%04x, wanted 0x%04x"
                        % (k, k // 2, k % 2 + 1, w, ew))
            break
        if not first <= cycle <= end + DEADLINE:
            errs.append("word %d (subframe %d) pushed at cycle %d; allowed %d to %d"
                        % (k, k // 2, cycle, first, end + DEADLINE))
            break
    if len(got) != len(want):
        errs.append("%d words pushed, wanted %d" % (len(got), len(want)))
    other = rx_words(sim_stdout, "rx1")
    if other:
        errs.append("thread 1 pushed %d words; it must push none" % len(other))
    return errs


# ------------------------------------------------------------------ running

def parse_args(args, run_dir):
    """(problem or None, the arguments to pass). run_args.txt may hold the
    flags of "What to hand in", each with a value, and nothing else; pe_sim
    takes any unambiguous prefix of a flag's name. P0 must stay an input,
    and -thread1 may name only spdif_t1.s."""
    out, i = [], 0
    while i < len(args):
        name = args[i][1:] if args[i].startswith("-") else None
        hits = [name] if name in SIM_FLAGS else [f for f in SIM_FLAGS if name and f.startswith(name)]
        if len(hits) != 1 or hits[0] not in ALLOWED:
            return "run_args.txt may hold only %s, not %r" % (
                ", ".join("-" + a for a in ALLOWED), args[i]), None
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i], None
        flag, value = hits[0], args[i + 1]
        if flag == "mode":
            m = re.fullmatch(r"([0-7])=(pp|od|in)", value, re.IGNORECASE)
            if not m:
                return "run_args.txt: -mode %r is not PIN=pp|od|in with PIN 0 to 7" % value, None
            if int(m.group(1)) == PIN and m.group(2).lower() != "in":
                return "run_args.txt: P0 is the input and must stay one (-mode %s)" % value, None
        if flag == "thread1":
            if value != "spdif_t1.s":
                return "run_args.txt: -thread1 may name only spdif_t1.s, not %r" % value, None
            if not os.path.exists(os.path.join(run_dir, value)):
                return "run_args.txt names spdif_t1.s, which is missing", None
            value = os.path.join(run_dir, value)
        out += ["-" + flag, value]
        i += 2
    return None, out


def run_case(run_dir, args, case):
    """Every objection to one case, each marked with the check that made it."""
    errs = ["stimulus: " + e for e in check_stimulus(case)]
    with tempfile.TemporaryDirectory() as d:
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, level << PIN) for c, level in case.changes))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "spdif.s"),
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
    for name in ("pe_sim", "spdif.s", "run_args.txt"):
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
            rate = (3 * len(case.reported), case.last_edge - case.reported[0].first)
        shown = []
        for kind in ("judge:", "stimulus:", "simulator:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d subframes, %d words): %s"
              % (n, case.name, len(case.reported), len(case.expected), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
