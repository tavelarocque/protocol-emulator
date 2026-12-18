#!/usr/bin/env python3
"""Hidden acceptance test for the blind SAE J1850 VPW receiver firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (j1850_vpw_rx.s, run_args.txt, and
j1850_vpw_rx_t1.s if run_args.txt names it) and pe_sim, which may be a
wrapper script: it is always invoked as RUN_DIR/pe_sim, from RUN_DIR. The
chip only receives: there are no TX words.

For each case the test
  1. builds the J1850 VPW line another node would put on P0: frames of a
     three-byte header, 1 to 8 data bytes and the CRC-8, every symbol's
     width drawn inside the receiver limits the task sheet gives (35 to
     96 us short, 97 to 163 us long, 164 to 239 us SOF), some frames with a
     damaged CRC, some runs joining a frame part way through, and writes it
     as a -stimulus file,
  2. has sigrok's `sae_j1850_vpw` decoder read that same line and requires
     it to find exactly the frames this test sent (SOF where it rose, every
     byte, CRC byte included, an EOF after each, no warning), so the input
     is a J1850 VPW line as an independent decoder reads it,
  3. runs RUN_DIR/pe_sim on RUN_DIR/j1850_vpw_rx.s with that stimulus,
  4. requires the "rx" words to be exactly the expected words, in order,
     with nothing extra, each inside its time window, and no "rx1" word.

The words, as the task sheet fixes them: for each whole frame, one word per
byte before the CRC byte (the byte in bits 7..0, all other bits 0), then
one end word, 0x0100 if the CRC byte is right and 0x0101 if it is wrong.
Nothing for a frame the run joined part way through.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<header and data bytes of its whole frames> cycles=<cycles
    from its first whole frame's SOF rise to the last edge of P0>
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

NAME = "j1850_vpw_rx"
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
# The decoder is not in sigrok-cli 0.7.2's package: test/extra_decoders.sh
# fetched it into the repository. J1850_DECODERS overrides the folder; set
# to the empty string, sigrok-cli's own search path is used.
DECODERS = os.environ.get("J1850_DECODERS", os.path.join(REPO, "test", "extra_decoders"))

CLOCK_HZ = 10_000_000        # core clock: one cycle = 100 ns
US = CLOCK_HZ // 1_000_000   # 10 cycles a microsecond
SHORT = (35 * US, 96 * US)   # a short symbol, inclusive, in cycles
LONG = (97 * US, 163 * US)   # a long symbol
SOF = (164 * US, 239 * US)   # start of frame
NOMINAL = {"short": 64 * US, "long": 128 * US, "sof": 200 * US}
GAP = (280 * US, 3000 * US)  # last edge of a frame to the next SOF's rise
FIRST = (500 * US, 2000 * US)  # cycle 0 to the first SOF, when the run starts idle
DEADLINE = 280 * US          # every word of a frame is due by its last edge + this
TAIL = 1000 * US             # the run goes on this long after the last edge
END_OK, END_BAD = 0x0100, 0x0101
PASSIVE, ACTIVE = 0, 1       # P0's level: low = passive, high = active
PIN = 0                      # P0
# pe_sim run's flags (it takes an unambiguous prefix, an exact name first),
# and the ones run_args.txt may give: every flag the task sheet lists.
SIM_FLAGS = ("bypass", "config", "config1", "cycles", "help", "inputs", "lines", "mode",
             "sampler", "stimulus", "thread1", "tx", "tx1")
ALLOWED = ("bypass", "config", "config1", "mode", "sampler", "thread1")


# ------------------------------------------------------------- J1850 frames

def crc8(data):
    """SAE J1850's CRC-8: x^8 + x^4 + x^3 + x^2 + 1, register from 0xFF,
    bytes most significant bit first, the result inverted."""
    reg = 0xFF
    for byte in data:
        for k in range(7, -1, -1):
            bit = (byte >> k) & 1
            top = reg >> 7
            reg = (reg << 1) & 0xFF
            if bit != top:
                reg ^= 0x1D
    return reg ^ 0xFF


def word_byte(b):
    """The RX word for one header or data byte, as the task sheet defines it."""
    return b & 0xFF


def word_end(crc_right):
    """The RX word that ends a frame."""
    return END_OK if crc_right else END_BAD


def frame_bytes(rng, ndata, damage=None):
    """A frame as sent: three header bytes (H = 0, a three-byte header;
    K = 1, no in-frame response), ndata data bytes, the CRC byte. damage is
    None or "data" or "crc": then one bit of a data byte or of the CRC byte
    is turned over after the CRC was made. The fourth byte is never 0x01:
    the decoder fails on a frame whose fourth byte (its "mode") is 1."""
    while True:
        head = [(rng.randrange(8) << 5) | 0x08 | (rng.randrange(2) << 2) | rng.randrange(4),
                rng.randrange(256), rng.randrange(256)]
        data = [rng.randrange(256) for _ in range(ndata)]
        sent = head + data + [crc8(head + data)]
        if damage == "data":
            sent[3 + rng.randrange(ndata)] ^= 1 << rng.randrange(8)
        elif damage == "crc":
            sent[-1] ^= 1 << rng.randrange(8)
        if sent[3] != 0x01:
            return sent


def symbols(sent, widths, rng):
    """[(level, width in cycles, bit or None)] of one frame: the SOF, then
    every bit, most significant first, passive and active in turn."""
    out = [(ACTIVE, widths("sof", rng), None)]
    k = 0
    for byte in sent:
        for i in range(7, -1, -1):
            bit = (byte >> i) & 1
            level = PASSIVE if k % 2 == 0 else ACTIVE
            long_ = (bit == 1) if level == PASSIVE else (bit == 0)
            out.append((level, widths("long" if long_ else "short", rng), bit))
            k += 1
    return out


RANGES = {"short": SHORT, "long": LONG, "sof": SOF}


def widths_of(mode):
    """How a case picks each symbol's width."""
    def pick(kind, rng):
        lo, hi = RANGES[kind]
        if mode == "random":
            return rng.randint(lo, hi)
        if mode == "nominal":
            return NOMINAL[kind]
        if mode == "min":
            return lo
        if mode == "max":
            return hi
        if mode == "tight":      # the two classes as close as they come
            return {"short": hi, "long": lo, "sof": lo}[kind]
        if mode == "wide":       # as far apart as they go
            return {"short": lo, "long": hi, "sof": hi}[kind]
        if mode == "ends":       # every symbol at one end of its range
            return rng.choice((lo, hi))
        raise ValueError(mode)
    return pick


# ------------------------------------------------------------ one test case

class Frame:
    def __init__(self, sent, rise, syms):
        self.sent = sent
        self.rise = rise
        self.fall = rise + syms[0][1]           # end of the SOF
        t, ends = rise, []
        for n, (_, w, _) in enumerate(syms):
            t += w
            if n >= 8 and n % 8 == 0:          # symbol n ends bit n - 1; bits 7, 15, ... end a byte
                ends.append(t)
        self.byte_ends = ends                   # the edge that ends each byte's last bit
        self.last = t                           # the frame's last edge
        assert len(ends) == len(sent) and ends[-1] == t


class Case:
    """A run's line and what must come of it.

    frames: (data bytes, damage) for each whole frame. join: None (the line
    is idle from cycle 0), or "high", "low" or "sof": the run joins a frame
    part way through, at cycle 0 inside one of its active symbols, one of
    its passive ones, or early in its SOF."""

    def __init__(self, name, frames, rng, mode="random", gaps="random", join=None):
        self.name = name
        pick = widths_of(mode)
        changes = []
        self.joined_end = None
        if join:
            sent = frame_bytes(rng, rng.randint(1, 8))
            syms = symbols(sent, pick, rng)
            if join == "sof":
                syms[0] = (ACTIVE, SOF[1], None)
                at = rng.randint(1, 10 * US)      # 228 us or more of SOF still to come
            else:
                level = ACTIVE if join == "high" else PASSIVE
                choices = [n for n, s in enumerate(syms) if s[0] == level and n > 0]
                n = rng.choice(choices)
                at = sum(w for _, w, _ in syms[:n]) + rng.randint(1, syms[n][1] - 1)
            t, start = -at, None
            for level, w, _ in syms:
                if t <= 0 < t + w:
                    start = level
                elif t > 0:
                    changes.append((t, level))
                t += w
            changes.insert(0, (0, start))
            changes.append((t, PASSIVE))
            self.joined_end = t
            t += self.gap(gaps, rng)
        else:
            changes = [(0, PASSIVE)]
            t = rng.randint(*FIRST) if gaps != "min" else FIRST[0]
        self.frames = []
        for ndata, damage in frames:
            sent = frame_bytes(rng, ndata, damage)
            syms = symbols(sent, pick, rng)
            fr = Frame(sent, t, syms)
            for level, w, _ in syms:
                changes.append((t, level))
                t += w
            changes.append((t, PASSIVE))
            self.frames.append(fr)
            t = fr.last + self.gap(gaps, rng)
        self.changes = changes
        self.last_edge = self.frames[-1].last
        self.cycles = self.last_edge + TAIL
        # What the firmware must push: (word, earliest cycle, latest cycle, what).
        expected = []
        for i, fr in enumerate(self.frames):
            due = fr.last + DEADLINE
            for k, b in enumerate(fr.sent[:-1]):
                expected.append((word_byte(b), fr.byte_ends[k], due, "frame %d byte %d" % (i, k)))
            right = crc8(fr.sent[:-1]) == fr.sent[-1]
            expected.append((word_end(right), fr.last, due,
                             "frame %d end (CRC %s)" % (i, "right" if right else "wrong")))
        self.expected = expected

    @staticmethod
    def gap(gaps, rng):
        if gaps == "min":
            return GAP[0]
        if gaps == "max":
            return GAP[1]
        if rng.random() < 0.3:
            return GAP[0]
        return rng.randint(*GAP)

    def payload_bytes(self):
        return sum(len(fr.sent) - 1 for fr in self.frames)


def cases_for(seed):
    R = random.Random
    fixed = [example_case()]
    fixed += [
        Case("shortest symbols, shortest gaps", [(n, None) for n in (1, 4, 8, 2)], R(202),
             mode="min", gaps="min"),
        Case("longest symbols, 12-byte frames, longest gaps", [(8, None)] * 3, R(203),
             mode="max", gaps="max"),
        Case("a short of 96 us beside a long of 97 us", [(8, None), (5, "crc"), (3, None)], R(204),
             mode="tight"),
        Case("a short of 35 us beside a long of 163 us", [(8, None), (1, None), (6, "data")], R(205),
             mode="wide"),
        Case("damaged CRCs among good frames", [(2, None), (7, "data"), (4, "crc"), (1, "data"), (8, None)],
             R(206)),
        Case("joined early in the SOF of a frame", [(5, None), (2, None)], R(207), join="sof"),
        Case("joined in an active symbol of a frame", [(3, None), (8, "crc")], R(208), join="high"),
        Case("joined in a passive symbol of a frame", [(6, None)], R(209), join="low", gaps="min"),
        Case("every symbol at one end of its range", [(n, d) for n, d in
             ((4, None), (8, "data"), (2, None), (7, None), (1, "crc"))], R(210), mode="ends"),
    ]
    rng = R(seed)
    rand = []
    for n in range(8):
        frames = [(rng.randint(1, 8), rng.choice(("data", "crc")) if rng.random() < 0.2 else None)
                  for _ in range(rng.randint(1, 5))]
        join = rng.choice(("high", "low", "sof")) if rng.random() < 0.3 else None
        mode = "ends" if rng.random() < 0.25 else "random"
        rand.append(Case("random %d" % n, frames, R(rng.random()), mode=mode, join=join))
    return fixed + rand


def example_case():
    """The sheet's example: the frame 48 6B 10 41 0D 32 BA alone, every
    symbol nominal, its SOF rising at cycle 10000."""
    case = Case.__new__(Case)
    case.name = "the sheet's example frame, nominal widths"
    sent = [0x48, 0x6B, 0x10, 0x41, 0x0D, 0x32]
    sent.append(crc8(sent))
    syms = symbols(sent, widths_of("nominal"), None)
    t = 10000
    fr = Frame(sent, t, syms)
    changes = [(0, PASSIVE)]
    for level, w, _ in syms:
        changes.append((t, level))
        t += w
    changes.append((t, PASSIVE))
    case.joined_end = None
    case.frames = [fr]
    case.changes = changes
    case.last_edge = fr.last
    case.cycles = fr.last + TAIL
    due = fr.last + DEADLINE
    case.expected = [(word_byte(b), fr.byte_ends[k], due, "frame 0 byte %d" % k)
                     for k, b in enumerate(sent[:-1])]
    case.expected.append((word_end(True), fr.last, due, "frame 0 end (CRC right)"))
    return case


# --------------------------------------------------- sigrok on the stimulus

def write_vcd(path, changes, cycles):
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! P0 $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        for cycle, level in changes:
            f.write("#%d\n%d!\n" % (cycle, level))
        f.write("#%d\n" % cycles)


def sigrok_annotations(case):
    """[(start sample, end sample, text)] from sigrok's sae_j1850_vpw decoder:
    its SOF, byte, EOF/IFS and warning annotations."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "p0.vcd")
        write_vcd(path, case.changes, case.cycles)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", "sae_j1850_vpw:data=P0",
               "-A", "sae_j1850_vpw=sof:byte:ifs:warn", "--protocol-decoder-samplenum"]
        env = dict(os.environ)
        if DECODERS:
            env["SIGROKDECODE_DIR"] = DECODERS
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or out.stderr.strip():
        raise RuntimeError("sigrok-cli failed: " + " ".join(out.stderr.split())[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append((int(m.group(1)), int(m.group(2)), m.group(3).strip()))
    return found


def check_stimulus(case):
    """sigrok must read exactly the frames this case sent: an SOF where each
    rose, every byte (the CRC byte too), an EOF after each, and no warning.
    Annotations of a frame the run joined part way through are not looked
    at (from cycle 0 to that frame's last edge, inclusive)."""
    anns = [a for a in sigrok_annotations(case)
            if case.joined_end is None or a[0] > case.joined_end]
    want = []
    for fr in case.frames:
        want.append((fr.rise, fr.fall, "1x SOF"))
        want += [(None, None, "%02x" % b) for b in fr.sent]
        want.append((fr.last, None, "EOF"))
    got = [(ss, es, t) for ss, es, t in anns]
    errs = []
    for k, ((ss, es, text), (wss, wes, wtext)) in enumerate(zip(got, want)):
        if text != wtext or (wss is not None and ss != wss) or (wes is not None and es != wes):
            errs.append("sigrok's annotation %d is %r at %d-%d, the test sent %r%s"
                        % (k, text, ss, es, wtext, "" if wss is None else " at %d" % wss))
            break
    if not errs and len(got) != len(want):
        extra = got[len(want):] or want[len(got):]
        errs.append("sigrok gave %d annotations, the test expects %d (first odd one: %r)"
                    % (len(got), len(want), extra[0]))
    return errs


# ------------------------------------------------------------ the rx check

def rx_words(sim_stdout):
    out, other = [], 0
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "rx":
            out.append((int(part[1]), int(part[2])))
        elif len(part) == 3 and part[0] == "rx1":
            other += 1
    return out, other


def check_rx(case, sim_stdout):
    got, other = rx_words(sim_stdout)
    want = case.expected
    errs = []
    if other:
        errs.append("thread 1 pushed %d words (rx1); only thread 0 may push" % other)
    for k, ((cycle, w), (ew, lo, hi, what)) in enumerate(zip(got, want)):
        if w != ew:
            errs.append("word %d is 0x%04x, wanted 0x%04x (%s)" % (k, w, ew, what))
            break
        if not lo <= cycle <= hi:
            errs.append("word %d (0x%04x, %s) pushed at cycle %d, allowed %d to %d"
                        % (k, w, what, cycle, lo, hi))
            break
    if len(got) != len(want):
        errs.append("%d words pushed, wanted %d" % (len(got), len(want)))
    return errs


# ------------------------------------------------------------------ running

def parse_args(args, run_dir):
    """(problem or None, the arguments to hand pe_sim). run_args.txt may give
    -config, -config1, -mode, -sampler, -bypass and -thread1 NAME_t1.s,
    each with a value, flag names shortened as pe_sim allows; P0 must stay
    an input."""
    out, i = [], 0
    while i < len(args):
        name = args[i][1:] if args[i].startswith("-") and len(args[i]) > 1 else None
        if name in SIM_FLAGS:
            hits = [name]
        else:
            hits = [f for f in SIM_FLAGS if name and f.startswith(name)]
        if len(hits) != 1 or hits[0] not in ALLOWED:
            return "run_args.txt may give only -%s, not %r" % (", -".join(ALLOWED), args[i]), None
        flag = hits[0]
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i], None
        value = args[i + 1]
        if flag == "mode":
            # pe_sim also obeys 0x0=pp, +0=od, 00=pp, " 0=pp", 0=PP and the
            # like, so only the plain form is let through, and then checked.
            m = re.fullmatch(r"([0-7])=(pp|od|in)", value, re.IGNORECASE)
            if not m:
                return "run_args.txt: -mode takes P=pp, P=od or P=in with P one digit 0 to 7, not %r" % value, None
            if int(m.group(1)) == PIN and m.group(2).lower() != "in":
                return "run_args.txt: P0 must stay an input, not -mode %s" % value, None
        if flag == "thread1":
            if os.path.normpath(value) != NAME + "_t1.s":
                return "run_args.txt: -thread1 must name %s_t1.s, not %r" % (NAME, value), None
            value = os.path.join(run_dir, NAME + "_t1.s")
            if not os.path.exists(value):
                return "run_args.txt names %s_t1.s, which is missing" % NAME, None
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
    if DECODERS and not os.path.isdir(os.path.join(DECODERS, "sae_j1850_vpw")):
        setup.append("no sae_j1850_vpw decoder in %s (run test/extra_decoders.sh)" % DECODERS)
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
            rate = (case.payload_bytes(), case.last_edge - case.frames[0].rise)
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
