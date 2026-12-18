#!/usr/bin/env python3
"""Hidden acceptance test for the blind RC-6 (mode 0) infrared receiver.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (rc6.s, run_args.txt, notes.md, perhaps rc6_t1.s)
and pe_sim, which may be a wrapper script: it is always invoked as
RUN_DIR/pe_sim. The chip only receives: the host sends it no words.

For each case the test
  1. builds the signal a demodulating infrared receiver module gives on P0
     (active low: P0 is low while the module sees the 36 kHz carrier) for
     1 to 6 RC-6 mode 0 frames, with the remote's time unit anywhere in
     444.444 us +-1 % and every mark's end moved by the module by -138 to
     +166 us, and writes it as a -stimulus file,
  2. has sigrok-cli's packaged `ir_rc6` decoder (polarity active-low) read
     that same signal, and requires it to give exactly, for every frame and
     in order: Synchronisation, Startbit, Field: 0, Toggle: t, Address: AA,
     Data: CC, the values this test put in, and nothing else,
  3. runs RUN_DIR/pe_sim on RUN_DIR/rc6.s with that stimulus and the flags
     of run_args.txt,
  4. requires the "rx" words to be exactly the expected words, in order,
     with nothing extra, no "rx1" word, and each pushed inside its window.

The words, as the task sheet fixes them, two per frame:
  word 1: bit 0 the trailer (toggle) bit, bits 15..1 zero;
  word 2: the address (control field) in bits 15..8 and the command
          (information field) in bits 7..0.
Word 1 is due no earlier than the start of the trailer bit (16 units after
the frame's first edge), word 2 no earlier than the start of the last
command bit (50 units after it), each rounded to the nearest cycle, and
both no later than 2000 cycles after the frame's end (52 units after its
first edge). A bit's value shows in its first half, so a word can be
complete as soon as the bit that ends it begins.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<2 per frame: address and command> cycles=<cycles from the
    first to the last change of P0 in the stimulus>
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

NAME = "rc6"
CLOCK_HZ = 1_000_000          # core clock: one cycle = 1 us
UNIT_NOM = 16e6 / 36000       # one unit: 16 periods of 36 kHz, 444.444 cycles
UNIT_MIN = UNIT_NOM * 0.99    # the remote's unit, +-1 %: 440.00 cycles
UNIT_MAX = UNIT_NOM * 1.01    # 448.89 cycles
SHORT = 138                   # a mark may end this many cycles early (5 carrier periods)
LONG = 166                    # or this many late (6 carrier periods)
FRAME_UNITS = 52              # leader 8, start 2, mode 6, trailer 4, address 16, command 16
FREE_UNITS = 6                # RC-6's signal-free time after a frame
GAP_MIN = 20                  # the shortest gap here, in units (8.9 ms). sigrok's decoder
                              # loses the next frame's leader if it starts 0.5 to 3.5
                              # units after either of its two end-of-frame timeouts
                              # (6 and 12 units after the frame's last edge)
DEADLINE = 2000               # words are due within this many cycles of the frame's end
TAIL = 10000                  # the run goes on this long after the last frame's end
PIN = 0                       # P0
MODE = 0
DECODER = "ir_rc6:ir=P0:polarity=active-low"

# pe_sim run's flags, for resolving abbreviations as pe_sim does.
SIM_FLAGS = ("bypass", "config", "config1", "cycles", "help", "inputs", "lines", "mode",
             "sampler", "stimulus", "thread1", "tx", "tx1")
ALLOWED = ("config", "mode", "sampler", "bypass", "config1", "thread1")
SUPPLIED = ("tx", "tx1", "cycles", "inputs", "stimulus")


# ------------------------------------------------------------- one frame

def halves(toggle, address, command):
    """The frame as the remote sends it, in units: [(active, units)], active
    meaning the carrier is on (P0 low). Consecutive equal levels not merged."""
    seq = [(1, 6), (0, 2)]                       # leader
    seq += [(1, 1), (0, 1)]                      # start bit, always 1
    for k in (2, 1, 0):                          # mode bits mb2..mb0, MSB first
        b = (MODE >> k) & 1
        seq += [(b, 1), (1 - b, 1)]
    seq += [(toggle, 2), (1 - toggle, 2)]        # trailer bit, double width
    for byte in (address, command):              # MSB first
        for k in range(7, -1, -1):
            b = (byte >> k) & 1
            seq += [(b, 1), (1 - b, 1)]          # a 1 is mark then space
    assert sum(u for _, u in seq) == FRAME_UNITS
    return seq


def marks(toggle, address, command):
    """[(start unit, end unit)] of every mark of the frame (carrier on)."""
    out, t = [], 0
    for active, u in halves(toggle, address, command):
        if active and out and out[-1][1] == t:
            out[-1] = (out[-1][0], t + u)
        elif active:
            out.append((t, t + u))
        t += u
    return out


class Frame:
    def __init__(self, t0, unit, toggle, address, command, widths):
        """widths(i) gives the module's change to the end of mark i, in cycles."""
        self.t0, self.unit = t0, unit
        self.toggle, self.address, self.command = toggle, address, command
        self.marks = []
        for i, (a, b) in enumerate(marks(toggle, address, command)):
            fall = t0 + round(a * unit)
            rise = t0 + round(b * unit) + widths(i)
            self.marks.append((fall, rise, a, b))
        self.end = t0 + round(FRAME_UNITS * unit)

    def edge_at(self, u):
        """The cycle of the edge P0 shows at unit u of the frame."""
        for fall, rise, a, b in self.marks:
            if a == u:
                return fall
            if b == u:
                return rise
        raise ValueError("no edge at unit %d" % u)

    def words(self):
        """[(word, earliest cycle, latest cycle)] the firmware must push."""
        late = self.end + DEADLINE
        return [(word_toggle(self.toggle), self.t0 + round(16 * self.unit), late),
                (word_data(self.address, self.command), self.t0 + round(50 * self.unit), late)]


def word_toggle(toggle):
    """RX word 1, as the task sheet defines it."""
    return toggle & 1


def word_data(address, command):
    """RX word 2, as the task sheet defines it."""
    return ((address & 0xFF) << 8) | (command & 0xFF)


# ------------------------------------------------------------ one test case

class Case:
    def __init__(self, name, unit, contents, gaps, widths, rng, first=None):
        """contents: [(toggle, address, command)]; gaps: [units from one
        frame's end to the next frame's first edge] (6 or more); widths:
        a function (rng, frame index, mark index) -> cycles."""
        self.name = name
        self.unit = unit
        t0 = first if first is not None else rng.randint(2000, 20000)
        self.frames = []
        for n, (tog, adr, cmd) in enumerate(contents):
            f = Frame(t0, unit, tog, adr, cmd, lambda i, n=n: widths(rng, n, i))
            self.frames.append(f)
            if n + 1 < len(contents):
                t0 = f.t0 + round((FRAME_UNITS + gaps[n]) * unit)
        self.cycles = self.frames[-1].end + TAIL
        self.changes = [(0, 1)]
        for f in self.frames:
            for fall, rise, _, _ in f.marks:
                assert fall > self.changes[-1][0] and rise > fall
                self.changes += [(fall, 0), (rise, 1)]
        assert self.changes[-1][0] < self.cycles
        self.expected = [w for f in self.frames for w in f.words()]

    def payload_bytes(self):
        return 2 * len(self.frames)


def uniform_widths(rng, n, i):
    return rng.randint(-SHORT, LONG)


def fixed_widths(e):
    return lambda rng, n, i: e


def alternate_widths(rng, n, i):
    return LONG if (n + i) % 2 else -SHORT


def random_content(rng, n):
    out, tog = [], rng.randrange(2)
    for _ in range(n):
        if out and rng.random() < 0.3:           # a key held: the same frame again
            out.append(out[-1])
            continue
        tog ^= 1                                 # a new key press flips the toggle
        out.append((tog, rng.randrange(256), rng.randrange(256)))
    return out


def cases_for(seed):
    R = random.Random
    fixed = [
        Case("the sheet's example: nominal unit, no distortion", UNIT_NOM,
             [(0, 0x2A, 0x5C)], [], fixed_widths(0), R(201), first=5000),
        Case("nominal unit, edge bytes", UNIT_NOM,
             [(1, 0x00, 0x00), (0, 0xFF, 0xFF), (1, 0x55, 0xAA), (0, 0xAA, 0x55), (1, 0x80, 0x01)],
             [GAP_MIN, 30, GAP_MIN, 188], uniform_widths, R(202)),
        Case("fast remote (-1 %), every mark 138 us short", UNIT_MIN,
             [(0, 0x0F, 0xF0), (1, 0x01, 0x80), (1, 0x01, 0x80)], [GAP_MIN, GAP_MIN], fixed_widths(-SHORT), R(203)),
        Case("slow remote (+1 %), every mark 166 us long", UNIT_MAX,
             [(1, 0xF0, 0x0F), (0, 0xFE, 0x7F), (0, 0xFE, 0x7F)], [GAP_MIN, GAP_MIN], fixed_widths(LONG), R(204)),
        Case("fast remote (-1 %), every mark 166 us long", UNIT_MIN,
             [(1, 0x33, 0xCC), (0, 0x00, 0xFF), (1, 0xC3, 0x3C)], [GAP_MIN, 40], fixed_widths(LONG), R(205)),
        Case("slow remote (+1 %), every mark 138 us short", UNIT_MAX,
             [(0, 0xCC, 0x33), (1, 0xFF, 0x00), (0, 0x3C, 0xC3)], [GAP_MIN, 40], fixed_widths(-SHORT), R(206)),
        Case("marks alternately 138 us short and 166 us long", UNIT_NOM * 1.005,
             [(0, 0x96, 0x69), (1, 0x12, 0x34), (0, 0xED, 0xCB)], [GAP_MIN, GAP_MIN], alternate_widths, R(207)),
        Case("a key held: six frames every 106.667 ms", UNIT_NOM * 0.995,
             [(1, 0x0C, 0x21)] * 6, [188] * 5, uniform_widths, R(208)),
    ]
    rng = R(seed)
    rand = []
    for n in range(8):
        unit = rng.uniform(UNIT_MIN, UNIT_MAX)
        count = rng.randint(1, 6)
        gaps = [rng.choice([GAP_MIN, rng.randint(GAP_MIN, 270)]) for _ in range(count - 1)]
        sub = R(rng.random())
        rand.append(Case("random %d" % n, unit, random_content(sub, count), gaps, uniform_widths, sub))
    return fixed + rand


# ---------------------------------------------------- sigrok on the stimulus

def write_vcd(path, changes, cycles):
    with open(path, "w") as f:
        f.write("$timescale %d us $end\n" % (1_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! P0 $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        for cycle, level in changes:
            f.write("#%d\n%d!\n" % (cycle, level))
        f.write("#%d\n" % cycles)


def sigrok_fields(case):
    """[(start sample, end sample, text)] of the decoder's field annotations
    (every annotation but the single bits)."""
    env = dict(os.environ)
    env.pop("SIGROKDECODE_DIR", None)            # the packaged decoders
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "p0.vcd")
        write_vcd(path, case.changes, case.cycles)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER,
               "-A", "ir_rc6", "--protocol-decoder-samplenum"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or out.stderr.strip():
        raise RuntimeError("sigrok-cli failed: " + out.stderr.strip()[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)$", line)
        if m and m.group(3) not in ("0", "1"):
            ann = (int(m.group(1)), int(m.group(2)), m.group(3))
            # The decoder repeats its header annotations (Synchronisation to
            # Toggle) at the very same samples when the edge after the
            # trailer bit ends no bit; a repeat of an identical annotation
            # is dropped, nothing else.
            if ann not in found:
                found.append(ann)
    return found


def frame_texts(f):
    return ["Synchronisation", "Startbit", "Field: %d" % MODE, "Toggle: %d" % f.toggle,
            "Address: %02X" % f.address, "Data: %02X" % f.command]


# Lengths of marks and spaces inside a frame, in cycles, as TASK.md's table gives them.
MARK_LEN = {1: (301, 616), 2: (741, 1065), 3: (1181, 1514), 6: (2501, 2860)}
SPACE_LEN = {1: (273, 588), 2: (713, 1037), 3: (1153, 1486)}


def check_limits(case):
    """The signal itself keeps to the sheet: unit, stretch lengths, gaps."""
    errs = []
    if not UNIT_MIN - 1e-9 <= case.unit <= UNIT_MAX + 1e-9:
        errs.append("unit %.3f outside the sheet's range" % case.unit)
    if not 2000 <= case.frames[0].t0 <= 20000:
        errs.append("first frame at %d" % case.frames[0].t0)
    for f in case.frames:
        for fall, rise, a, b in f.marks:
            lo, hi = MARK_LEN[b - a]
            if not lo <= rise - fall <= hi:
                errs.append("a mark of %d units lasts %d cycles" % (b - a, rise - fall))
        for (_, rise, _, b), (fall, _, a, _) in zip(f.marks, f.marks[1:]):
            lo, hi = SPACE_LEN[a - b]
            if not lo <= fall - rise <= hi:
                errs.append("a space of %d units lasts %d cycles" % (a - b, fall - rise))
    for f, g in zip(case.frames, case.frames[1:]):
        if not GAP_MIN * case.unit - 1 <= g.t0 - f.end <= 125000:
            errs.append("gap of %d cycles between frames" % (g.t0 - f.end))
    return errs[:1]


def check_stimulus(case):
    """sigrok must read every frame as the content this test put in it, each
    field inside its own frame, and nothing else; and the signal must keep
    to the limits the sheet gives."""
    errs = check_limits(case)
    found = sigrok_fields(case)
    want = [(t, f) for f in case.frames for t in frame_texts(f)]
    if [t for _, _, t in found] != [t for t, _ in want]:
        errs.append("sigrok read %r, the test put in %r"
                    % ([t for _, _, t in found][:12], [t for t, _ in want][:12]))
        return errs
    for (ss, es, text), (_, f) in zip(found, want):
        if not (f.t0 <= ss < f.end and es <= f.end + 1000):
            errs.append("sigrok's %r at %d-%d is outside its frame (%d-%d)" % (text, ss, es, f.t0, f.end))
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
    for k, ((cycle, w), (ew, early, late)) in enumerate(zip(got, want)):
        what = "frame %d's %s" % (k // 2, "toggle word" if k % 2 == 0 else "address and command word")
        if w != ew:
            errs.append("word %d (%s) is 0x%04x, wanted 0x%04x" % (k, what, w, ew))
            break
        if not early <= cycle <= late:
            errs.append("word %d (%s) pushed at cycle %d, allowed %d to %d" % (k, what, cycle, early, late))
            break
    if len(got) != len(want):
        errs.append("%d words pushed, wanted %d" % (len(got), len(want)))
    extra = rx_words(sim_stdout, "rx1")
    if extra:
        errs.append("thread 1 pushed %d words to the host (first at cycle %d); only thread 0's count"
                    % (len(extra), extra[0][0]))
    return errs


# ------------------------------------------------------------------ running

def resolve(flag):
    name = flag[1:] if flag.startswith("-") and len(flag) > 1 else None
    if name is None:
        return None
    if name in SIM_FLAGS:
        return name
    hits = [f for f in SIM_FLAGS if f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def parse_args(args, run_dir):
    """(problem or None, arguments to hand pe_sim). run_args.txt may hold
    -config, -mode, -sampler, -bypass, -config1 and -thread1 rc6_t1.s, each
    with a value; no pin may be made push-pull or open-drain."""
    out, i = [], 0
    while i < len(args):
        name = resolve(args[i])
        if name in SUPPLIED:
            return "run_args.txt must not give -%s: the test supplies it" % name, None
        if name not in ALLOWED:
            return "run_args.txt may not hold %r" % args[i], None
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i], None
        value = args[i + 1]
        if name == "mode":
            m = re.match(r"^(\d+)=(\w+)$", value)
            if not m:
                return "run_args.txt: bad -mode %r" % value, None
            if m.group(2) != "in":
                return "run_args.txt: -mode %s: the chip drives no pin, every pin stays an input" % value, None
        if name == "thread1":
            if value not in (NAME + "_t1.s", "./" + NAME + "_t1.s"):
                return "run_args.txt: -thread1 must name %s_t1.s, not %r" % (NAME, value), None
            value = os.path.join(run_dir, NAME + "_t1.s")
            if not os.path.exists(value):
                return "run_args.txt names %s_t1.s, which is missing" % NAME, None
        out += ["-" + name, value]
        i += 2
    return None, out


def run_case(run_dir, args, case):
    """Every objection to one case, each marked with the check that made it."""
    errs = ["stimulus: " + e for e in check_stimulus(case)]
    with tempfile.TemporaryDirectory() as d:
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, 0xFF if level else 0xFF & ~(1 << PIN))
                            for c, level in case.changes))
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
            rate = (case.payload_bytes(), moved[-1] - moved[0])
        shown = []
        for kind in ("judge:", "stimulus:", "simulator:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d frames, unit %.2f us, %d words): %s"
              % (n, case.name, len(case.frames), case.unit, len(case.expected), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
