#!/usr/bin/env python3
"""Hidden acceptance test for the blind Wiegand firmware (transmitter and receiver).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (wiegand.s, run_args.txt) and pe_sim, which may be
a wrapper script: it is always invoked as RUN_DIR/pe_sim. The task sheet
fixes what the TX and RX words mean, and this test builds them itself.

The chip is both ends of a Wiegand link, one at a time. As a reader it sends
26-bit and 34-bit frames (H10301 and H10306 layout, both parity bits made by
the firmware) on its outputs P0 (D0) and P1 (D1). As a panel, after a listen
command, it receives the frames a scripted reader plays in on its inputs P2
(D0) and P3 (D1), and hands the host the facility code, the card number and
a parity verdict for each.

For each case (some frames to send, then perhaps a listen command and the
reader's frames) the test
  1. builds the TX words the task sheet defines and the reader's stimulus,
     and first has sigrok-cli's `wiegand` decoder read the stimulus: it must
     decode to exactly the reader's frames, and those frames, read back by
     this test's own parser, must give exactly the RX words the firmware is
     to push, so the input is a real instance of the protocol;
  2. runs RUN_DIR/pe_sim on RUN_DIR/wiegand.s with the words and stimulus;
  3. checks the chip's D0 and D1 outputs edge by edge against the sheet's
     schedule: every falling and rising edge within +-10 cycles of its place,
     nothing else on either line;
  4. turns both outputs into a logic capture (a VCD at 10 MHz, one sample
     per cycle, exactly as printed) and has the same decoder read it: its
     frames must be exactly the frames sent, in order, nothing extra, no
     "invalid";
  5. requires the "rx" words to be exactly the expected words, in order,
     nothing extra, each frame's words pushed between the fall of its first
     pulse and 10 ms after the fall of its last.

The decoder reads its captures through sigrok's own VCD input option
downsample=50 (200 kHz, a sample every 5 us), only to keep the run time down; every timing limit is
checked on the cycles themselves (README.md).

Prints one line per case, then for the last passing case
    RATE bytes=<payload bytes> cycles=<cycles from the first to the last change of P0 to P3>
and a last line, ACCEPT PASS or ACCEPT FAIL. Exit status 0 only on a full
pass. Python standard library and sigrok-cli only. Written apart from the
firmware and kept from its author."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

# The packaged decoders of sigrok-cli 0.7.2 judge this protocol, so by
# default SIGROKDECODE_DIR is left alone. WIEGAND_DECODERS, if set, names a
# decoder folder to use instead (for a machine whose packaged folder moved).
DECODERS = os.environ.get("WIEGAND_DECODERS", "")

CLOCK_HZ = 10_000_000        # core clock: one cycle = 100 ns
MS = CLOCK_HZ // 1000        # 10000 cycles a millisecond
US = CLOCK_HZ // 1_000_000   # 10 cycles a microsecond

# The chip as a reader (the sheet's schedule).
PULSE = 80 * US              # each pulse is low 80 us
PERIOD = 2 * MS              # pulses of a frame fall 2 ms apart
FIRST = 2 * MS               # the first frame's first pulse falls at cycle 20000
GAP = 30 * MS                # the next frame's first pulse falls 30 ms after the last pulse of the one before
TOL = 10                     # cycles any edge may be from its place (1 us)

# The scripted reader.
RX_WIDTH = (20 * US, 100 * US)      # pulse low time
RX_INTERVAL = (200 * US, 3 * MS)    # fall to fall inside a frame
RX_GAP = (20 * MS, 50 * MS)         # last fall of a frame to first fall of the next
DEADLINE = 10 * MS                  # a frame's words are due within this of its last fall
RX_TAIL = 20 * MS                   # the run goes on this long after the reader's last fall

D0_OUT, D1_OUT, D0_IN, D1_IN = 0, 1, 2, 3   # pins
SEND26, SEND34, LISTEN26, LISTEN34 = 1, 2, 3, 4   # the sheet's command words
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")  # pe_sim run's
DECODER = "wiegand:d0=D0:d1=D1:bitwidth_ms=4"
DOWNSAMPLE = 50


# ------------------------------------------------------------------ frames

def fc_width(fmt):
    return 8 if fmt == 26 else 16


def frame_bits(fmt, fc, cn, e_wrong=0, o_wrong=0):
    """The line bits of one frame, first sent first: the leading parity bit,
    the facility code and the card number most significant bit first, the
    trailing parity bit. The leading bit makes the first half of the data and
    itself even; the trailing bit makes the second half and itself odd.
    e_wrong / o_wrong invert a parity bit (a reader's frame that a panel
    must flag)."""
    w = fc_width(fmt)
    data = [(fc >> k) & 1 for k in range(w - 1, -1, -1)] + [(cn >> k) & 1 for k in range(15, -1, -1)]
    half = len(data) // 2
    e = sum(data[:half]) % 2
    o = 1 - sum(data[half:]) % 2
    bits = [e ^ e_wrong] + data + [o ^ o_wrong]
    assert len(bits) == fmt
    return bits


def parse_frame(text):
    """(fmt, fc, cn, status) from a frame's bits as a string, the way a panel
    reads it: written apart from frame_bits, counting ones in slices."""
    n = len(text)
    w = {26: 8, 34: 16}[n]
    fc = int(text[1:1 + w], 2)
    cn = int(text[1 + w:1 + w + 16], 2)
    h = (n - 2) // 2
    e_bad = text[:1 + h].count("1") % 2 != 0
    o_bad = text[1 + h:].count("1") % 2 != 1
    return n, fc, cn, int(e_bad) | (int(o_bad) << 1)


# ------------------------------------------------------------- one test case

class Case:
    """sends: [(fmt, fc, cn)] the chip sends, in order. listen: 26, 34 or
    None. reader: [(fc, cn, e_wrong, o_wrong)] the scripted reader plays in
    after the listen command. Times are worked out here: tx_pulses is
    [(line, ideal fall)], rx_frames [[(pin, fall, rise)]] per reader frame."""

    def __init__(self, name, sends, listen=None, reader=(), rng=None, extreme=False):
        self.name, self.sends, self.listen, self.reader = name, list(sends), listen, list(reader)
        assert self.sends or self.reader
        assert bool(listen) == bool(self.reader)
        rng = rng or random.Random(0)
        self.tx_pulses, self.tx_frames = [], []
        t = FIRST
        last = None
        for fmt, fc, cn in self.sends:
            bits = frame_bits(fmt, fc, cn)
            self.tx_frames.append(bits)
            for i, b in enumerate(bits):
                self.tx_pulses.append((D1_OUT if b else D0_OUT, t + i * PERIOD))
            last = t + (len(bits) - 1) * PERIOD
            t = last + GAP
        self.rx_frames, self.rx_texts, self.expected = [], [], []
        n = 0
        for k, (fc, cn, ew, ow) in enumerate(self.reader):
            bits = frame_bits(listen, fc, cn, ew, ow)
            self.rx_texts.append("".join(map(str, bits)))
            pulses = []
            for i, b in enumerate(bits):
                if extreme:
                    width = RX_WIDTH[n % 2]
                    interval = RX_INTERVAL[(n // 2) % 2]
                else:
                    width = rng.randint(*RX_WIDTH)
                    interval = rng.randint(*RX_INTERVAL)
                pulses.append((D1_IN if b else D0_IN, t, t + width))
                n += 1
                if i < len(bits) - 1:
                    t += interval
            self.rx_frames.append(pulses)
            first, last_fall = pulses[0][1], pulses[-1][1]
            status = ew | (ow << 1)
            for word in (fc, cn, status):
                self.expected.append((word, k, first, last_fall + DEADLINE))
            if extreme:
                t += RX_GAP[k % 2]
            else:
                t += rng.randint(*RX_GAP)
        if self.reader:
            self.cycles = self.rx_frames[-1][-1][1] + RX_TAIL
        else:
            self.cycles = last + GAP

    def tx_words(self):
        return tx_words(self.sends, self.listen)

    def stimulus(self):
        """[(cycle, input byte)]: P2 and P3 the reader's lines, every other
        input bit 1."""
        events = []
        for pulses in self.rx_frames:
            for pin, fall, rise in pulses:
                events += [(fall, pin, 0), (rise, pin, 1)]
        events.sort()
        level = 0xFF
        out = [(0, level)]
        for c, pin, v in events:
            level = (level & ~(1 << pin)) | (v << pin)
            if out[-1][0] == c:
                out[-1] = (c, level)
            else:
                out.append((c, level))
        return out

    def payload_bytes(self):
        return sum(1 + 2 if f == 26 else 2 + 2 for f, _, _ in self.sends) + \
            len(self.reader) * (3 if self.listen == 26 else 4)


# ------------------------------------------------------- the host interface

def tx_words(sends, listen=None):
    """The task sheet's TX words: per frame to send, a command word (1 for a
    26-bit frame, 2 for a 34-bit frame), the facility code word and the card
    number word; then, if the run listens, one word, 3 or 4. Payload only:
    no parity, no line levels, no timing."""
    words = []
    for fmt, fc, cn in sends:
        words += [SEND26 if fmt == 26 else SEND34, fc, cn]
    if listen:
        words.append(LISTEN26 if listen == 26 else LISTEN34)
    return words


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else (pe_sim takes any unambiguous prefix of a flag's name). P0
    and P1 must be made push-pull or open-drain; P2 and P3 must stay inputs."""
    i, modes = 0, {}
    while i < len(args):
        name = args[i][1:] if args[i].startswith("-") else None
        hits = [name] if name in SIM_FLAGS else [f for f in SIM_FLAGS if name and f.startswith(name)]
        if len(hits) == 1 and hits[0] in ("stimulus", "cycles", "tx", "inputs"):
            return "run_args.txt must not give -%s: the test does" % hits[0]
        if len(hits) != 1 or hits[0] not in ("config", "mode"):
            return "run_args.txt may hold only -config and -mode flags, not %r" % args[i]
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        if hits[0] == "mode":
            m = re.fullmatch(r"([0-7])=(pp|od|in)", args[i + 1])
            if not m:
                return "run_args.txt: -mode %r is not P=pp|od|in" % args[i + 1]
            modes[int(m.group(1))] = m.group(2)
        i += 2
    for pin in (D0_OUT, D1_OUT):
        if modes.get(pin, "in") not in ("pp", "od"):
            return "P%d must be push-pull or open-drain (it is %s)" % (pin, modes.get(pin, "in"))
    for pin in (D0_IN, D1_IN):
        if modes.get(pin, "in") != "in":
            return "P%d must stay an input (it is %s)" % (pin, modes[pin])
    return None


# ------------------------------------------------- from pe_sim to captures

def out_changes(sim_stdout):
    """[(cycle, (D0, D1))] of P0 and P1 from pe_sim's "pins CYCLE XX" lines:
    the levels at the first line, then only the cycles at which one changed."""
    out = []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            v = int(part[2], 16)
            now = ((v >> D0_OUT) & 1, (v >> D1_OUT) & 1)
            if not out or out[-1][1] != now:
                out.append((int(part[1]), now))
    return out


def rx_words(sim_stdout):
    out = []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "rx":
            out.append((int(part[1]), int(part[2])))
    return out


def write_vcd(path, changes, cycles):
    """changes: [(cycle, (D0, D1))], the first at cycle 0."""
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! D0 $end\n$var wire 1 \" D1 $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        for cycle, (d0, d1) in changes:
            if cycle < cycles:
                f.write("#%d\n%d!\n%d\"\n" % (cycle, d0, d1))
        f.write("#%d\n" % cycles)


def sigrok_frames(changes, cycles):
    """The decoder's frame-level annotations, in order: "N bits ..." and
    "invalid"."""
    env = dict(os.environ)
    if DECODERS:
        env["SIGROKDECODE_DIR"] = DECODERS
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "lines.vcd")
        write_vcd(path, changes, cycles)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd:downsample=%d" % DOWNSAMPLE, "-P", DECODER,
               "-A", "wiegand=state", "--protocol-decoder-samplenum"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=900, env=env)
    if out.returncode != 0:
        raise RuntimeError("sigrok-cli failed: " + out.stderr.strip()[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append(m.group(3).strip())
    return found


def stimulus_changes(case):
    return [(c, ((v >> D0_IN) & 1, (v >> D1_IN) & 1)) for c, v in case.stimulus()]


# ------------------------------------------------------------- the checks

def check_stimulus(case):
    """The reader's lines must decode to exactly its frames, and those, read
    by parse_frame, must give exactly the words the firmware is to push."""
    if not case.reader:
        return []
    got = sigrok_frames(stimulus_changes(case), case.cycles)
    want = ["%d bits %s" % (len(t), t) for t in case.rx_texts]
    errs = []
    if got != want:
        errs.append("sigrok reads the reader's lines as %s, wanted %s" % (got[:3], want[:3]))
    words = []
    for t in case.rx_texts:
        fmt, fc, cn, status = parse_frame(t)
        if fmt != case.listen:
            errs.append("a reader frame of %d bits, the run listens for %d" % (fmt, case.listen))
        words += [fc, cn, status]
    if words != [w for w, _, _, _ in case.expected]:
        errs.append("the reader's frames read back as words %s, the test expects %s"
                    % (words, [w for w, _, _, _ in case.expected]))
    return errs


def check_waveform(case, changes):
    """Every edge of D0 and D1 where the schedule puts it, and no other."""
    if not changes or changes[0][0] != 0:
        return ["no level for P0 and P1 at cycle 0 in the simulator's output"]
    if changes[0][1] != (1, 1):
        return ["D0 and D1 are not high at cycle 0"]
    edges = []
    prev = changes[0][1]
    for c, now in changes[1:]:
        for line in (0, 1):
            if now[line] != prev[line]:
                edges.append((c, line, now[line]))
        prev = now
    want = []
    for line, fall in case.tx_pulses:
        want += [(fall, line, 0), (fall + PULSE, line, 1)]
    name = ("D0", "D1")
    errs = []
    for k, ((c, line, v), (wc, wline, wv)) in enumerate(zip(edges, want)):
        if line != wline or v != wv or abs(c - wc) > TOL:
            pulse = k // 2
            errs.append("edge %d (pulse %d): %s %s at cycle %d, wanted %s %s at %d (+-%d)"
                        % (k, pulse, name[line], "falls" if v == 0 else "rises", c,
                           name[wline], "falls" if wv == 0 else "rises", wc, TOL))
            break
    if not errs and len(edges) != len(want):
        if len(edges) > len(want):
            c, line, v = edges[len(want)]
            errs.append("%d edges on D0 and D1, wanted %d: an extra one, %s %s at cycle %d"
                        % (len(edges), len(want), name[line], "falls" if v == 0 else "rises", c))
        else:
            errs.append("%d edges on D0 and D1, wanted %d" % (len(edges), len(want)))
    if changes[-1][1] != (1, 1):
        errs.append("D0 and D1 are not both high at the end of the run")
    return errs


def check_decoder(case, changes):
    got = sigrok_frames(changes, case.cycles)
    want = ["%d bits %s" % (len(b), "".join(map(str, b))) for b in case.tx_frames]
    if got == want:
        return []
    if len(got) != len(want):
        return ["decoded %d frames on D0 and D1, wanted %d (got %s)" % (len(got), len(want), got[:3])]
    k = next(k for k in range(len(want)) if got[k] != want[k])
    return ["frame %d decoded as %r, wanted %r" % (k, got[k], want[k])]


def check_rx(case, sim_stdout):
    got = rx_words(sim_stdout)
    want = case.expected
    names = ("facility code", "card number", "status")
    errs = []
    for k, ((cycle, w), (ew, frame, lo, hi)) in enumerate(zip(got, want)):
        if w != ew:
            errs.append("word %d (frame %d, %s) is 0x%04x, wanted 0x%04x" % (k, frame, names[k % 3], w, ew))
            break
        if not lo <= cycle <= hi:
            errs.append("word %d (frame %d) pushed at cycle %d, allowed %d to %d" % (k, frame, cycle, lo, hi))
            break
    if len(got) != len(want):
        errs.append("%d words pushed, wanted %d" % (len(got), len(want)))
    return errs


def judge(case, sim_stdout):
    """Every objection to one run, each marked with the check that made it."""
    changes = out_changes(sim_stdout)
    errs = ["waveform: " + e for e in check_waveform(case, changes)]
    if changes and changes[0][0] == 0:
        errs += ["decoder: " + e for e in check_decoder(case, changes)]
    errs += ["rx: " + e for e in check_rx(case, sim_stdout)]
    return errs


# ------------------------------------------------------------------ running

def run_case(run_dir, args, case):
    """(objections, cycles from the first to the last change of P0 to P3)."""
    errs = ["judge: stimulus: " + e for e in check_stimulus(case)]
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("0x%04x\n" % w for w in case.tx_words()))
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, v) for c, v in case.stimulus()))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "wiegand.s"),
               "-tx", tx, "-stimulus", st, "-cycles", str(case.cycles)] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as e:
            return errs + ["simulator: %s" % e], None
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return errs + ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])], None
    errs += judge(case, out.stdout)
    moved = [c for c, _ in out_changes(out.stdout)[1:]] + [c for c, _ in case.stimulus()[1:]]
    return errs, (max(moved) - min(moved) if moved else None)


def rand_card(rng, fmt):
    return (fmt, rng.randrange(1 << fc_width(fmt)), rng.randrange(1 << 16))


def cases_for(seed):
    """Fixed cases, then seeded random ones."""
    r = random.Random
    fixed = [
        Case("the task sheet's example", [(26, 0x7A, 0x3039)]),
        Case("a 34-bit frame", [(34, 0xA5C3, 0x0F1E)]),
        Case("all zeros and all ones, both formats",
             [(26, 0, 0), (26, 0xFF, 0xFFFF), (34, 0, 0), (34, 0xFFFF, 0xFFFF)]),
        Case("receive 26-bit frames, parity right and wrong", [], 26,
             [(0x7A, 0x3039, 0, 0), (0x7A, 0x3039, 1, 0), (0x01, 0x8000, 0, 1), (0xFF, 0x0001, 1, 1)],
             r(201)),
        Case("receive 34-bit frames", [], 34,
             [(0xA5C3, 0x0F1E, 0, 0), (0xFFFF, 0x0000, 0, 1), (0x0000, 0xFFFF, 0, 0)], r(202)),
        Case("shortest and longest reader pulses and gaps", [], 26,
             [(0x00, 0x0000, 0, 0), (0xFF, 0xFFFF, 0, 0), (0x5A, 0xC3A5, 1, 0)], r(203), extreme=True),
        Case("send, then listen", [(26, 0x12, 0x3456), (34, 0xBEEF, 0x0042)], 34,
             [(0x1234, 0xABCD, 0, 0), (0x8001, 0x7FFE, 1, 1)], r(204)),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        kind = ("send", "listen", "both")[n % 3]
        sends = [rand_card(rng, rng.choice((26, 34))) for _ in range(rng.randint(1, 4))] \
            if kind != "listen" else []
        listen, reader = None, []
        if kind != "send":
            listen = rng.choice((26, 34))
            for _ in range(rng.randint(1, 4)):
                _, fc, cn = rand_card(rng, listen)
                reader.append((fc, cn, int(rng.random() < 0.25), int(rng.random() < 0.25)))
        rand.append(Case("random %d, %s" % (n, kind), sends, listen, reader, random.Random(rng.random())))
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
    for name in ("pe_sim", "wiegand.s", "run_args.txt"):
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
    try:
        cases = cases_for(seed)
    except Exception as e:  # never report a pass because the judge fell over
        print("judge: FAIL: %s: %s" % (type(e).__name__, e))
        print("ACCEPT FAIL")
        return 1
    for n, case in enumerate(cases):
        try:
            errs, span = run_case(run_dir, args, case)
        except Exception as e:
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (case.payload_bytes(), span)
        shown = []
        for kind in ("judge:", "simulator:", "waveform:", "decoder:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d sent, %s%d received): %s"
              % (n, case.name, len(case.sends),
                 "listen %d, " % case.listen if case.listen else "", len(case.reader), status))
        sys.stdout.flush()
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
