#!/usr/bin/env python3
"""Hidden acceptance test for the blind UART receiver (8N1) firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (uart.s, run_args.txt, optionally uart_t1.s) and
pe_sim, which may be a wrapper script: it is always invoked as
RUN_DIR/pe_sim.

The task sheet's interface: the host pushes one TX word, D, the nominal bit
time in core clock cycles (32 to 10000, at 10 MHz). The sender on P0 sends
8N1 frames whose bit time T is anywhere from 0.97 D to 1.03 D (the same for
the whole run). The chip pushes one RX word per frame: bits 7..0 the data
byte, bit 8 set when the stop bit was read low (a framing error); a break
(the line low for 12 D to 40 D cycles) is one word, 0x0100.

For each case the test
  1. builds the line as such a sender would drive it, and writes it as a
     -stimulus file (bit 0 is P0; bits 1 to 7 are held at 1),
  2. has sigrok-cli's `uart` decoder, at the nominal rate, read that same
     line, and requires it to find exactly the bytes the case holds, with a
     frame error exactly on the frames with a low stop bit and on breaks,
     and a break condition exactly on breaks, and no other warning,
  3. runs RUN_DIR/pe_sim on RUN_DIR/uart.s with the TX word, the stimulus
     and the flags of run_args.txt,
  4. requires the "rx" words to be exactly the expected words, in order,
     with nothing extra, each pushed no earlier than the cycle its frame's
     stop bit begins and no later than 2 D cycles after the frame ends;
     and requires that thread 1, if there is one, pushes nothing.

Prints one line per case, then, for the last case that passed,
    RATE bytes=<words of payload> cycles=<cycles from the first to the last
    change of P0 in the stimulus>
(none if no case passed), and a last line, ACCEPT PASS or ACCEPT FAIL. The
exit status is 0 only on a full pass. Python standard library and
sigrok-cli only. Written apart from any firmware and kept from its author."""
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

NAME = "uart"
CLOCK_HZ = 10_000_000        # core clock: one cycle = 100 ns
D_MIN, D_MAX = 32, 10000     # the host's word: nominal bit time in cycles
TOL = 0.03                   # the sender's bit time is D * (1 +- TOL)
FIRST_MIN = 1000             # first start bit at or after this cycle ...
FIRST_SPAN = 3               # ... and at most this many D after FIRST_MIN
IDLE_MAX = 20                # idle between frames: 0 to 20 D cycles
BREAK_MIN, BREAK_MAX = 12, 40  # a break: the line low 12 D to 40 D cycles
FE = 0x100                   # bit 8 of an RX word: the stop bit was low
LATE = 2                     # a word is due within 2 D cycles of its frame's end
TAIL = 4                     # the run goes on 4 D + TAIL_CYCLES after the last end
TAIL_CYCLES = 2000
# Every flag of the kit's `pe_sim run` (which takes any unambiguous prefix).
SIM_FLAGS = ("bypass", "config", "config1", "cycles", "help", "inputs", "lines",
             "mode", "sampler", "stimulus", "thread1", "tx", "tx1")
HANDIN_FLAGS = ("config", "mode", "sampler", "bypass", "config1", "thread1")
TEST_FLAGS = ("tx", "tx1", "cycles", "inputs", "stimulus")
THREAD1_FILE = NAME + "_t1.s"
DECODER_ENV = "UART_DECODERS"  # overrides where sigrok-cli finds its decoders


# ------------------------------------------------------------ one test case

class Case:
    """A run: the host's word D, the sender's bit time T, and a list of
    events, each ("byte", value, stop_ok, idle_before) or
    ("break", length_in_D, idle_before). idle_before is in cycles (the
    first event's is the cycle its start bit begins at)."""

    def __init__(self, name, d, t, events):
        assert D_MIN <= d <= D_MAX and abs(t / d - 1) <= TOL + 1e-12
        self.name, self.d, self.t, self.events = name, d, t, events
        changes = [(0, 1)]
        frames = []      # (word, start, stop_start, end) in cycles
        at = 0.0
        for k, ev in enumerate(events):
            at = ev[-1] if k == 0 else at + ev[-1]
            start = round(at)
            if ev[0] == "byte":
                _, value, ok, _ = ev
                bits = [0] + [(value >> i) & 1 for i in range(8)] + [1 if ok else 0]
                for i, b in enumerate(bits):
                    edge = round(at + i * t)
                    if b != changes[-1][1]:
                        changes.append((edge, b))
                end_f = at + 10 * t
                end = round(end_f)
                if not ok:
                    changes.append((end, 1))
                frames.append((value | (0 if ok else FE), start, round(at + 9 * t), end))
            else:
                _, length, _ = ev
                end_f = at + length * d
                end = round(end_f)
                changes += [(start, 0), (end, 1)]
                frames.append((FE, start, round(at + 9 * t), end))
            at = end_f
        for (c0, _), (c1, _) in zip(changes, changes[1:]):
            assert c1 > c0, "edges out of order in case %s" % name
        self.changes = changes
        self.frames = frames
        self.expected = [w for w, _, _, _ in frames]
        self.cycles = frames[-1][3] + TAIL * d + TAIL_CYCLES


def word(value, stop_ok=True):
    """The RX word for one frame, as the task sheet defines it."""
    return (value & 0xFF) | (0 if stop_ok else FE)


BREAK_WORD = FE


def byte_events(values, first, idle=0):
    return [("byte", v, True, first if k == 0 else idle) for k, v in enumerate(values)]


def cases_for(seed):
    fixed = [
        Case("115200 baud, exact sender, text", 87, 87.0,
             [("byte", v, True, 1500 if k == 0 else g)
              for k, (v, g) in enumerate(zip(b"Hello, UART!", [0, 0, 87, 300, 0, 10, 0, 0, 1000, 0, 5, 0]))]),
        Case("fastest rate, sender 3% fast, back to back", 32, 32 * 0.97,
             byte_events([0x00, 0xFF, 0x55, 0xAA, 0x01, 0x80, 0x7F, 0xFE, 0x0F, 0xF0, 0x00, 0x00], 1000)),
        Case("fastest rate, sender 3% slow, back to back", 32, 32 * 1.03,
             byte_events([0x00, 0xFF, 0x55, 0xAA, 0x01, 0x80, 0x7F, 0xFE, 0x0F, 0xF0, 0xFF, 0xFF], 1000)),
        Case("slowest rate, sender 3% fast", 10000, 10000 * 0.97,
             byte_events([0xA5, 0x00, 0x5A], 1000)),
        Case("slowest rate, sender 3% slow", 10000, 10000 * 1.03,
             byte_events([0xFF, 0x80, 0x01], 1000 + 3 * 10000)),
        Case("framing errors, sender 3% slow", 521, 521 * 1.03,
             [("byte", 0x41, True, 1000), ("byte", 0x80, False, 0), ("byte", 0x01, False, 521),
              ("byte", 0x42, True, 2000), ("byte", 0x43, True, 0), ("byte", 0xFF, False, 0),
              ("byte", 0x7F, False, 600), ("byte", 0x44, True, 521)]),
        Case("breaks, sender 3% fast", 1042, 1042 * 0.97,
             [("byte", 0x55, True, 1200), ("break", 12, 0), ("byte", 0xAA, True, 1042),
              ("break", 40, 0), ("break", 15, 1042), ("byte", 0x00, True, 1042),
              ("byte", 0xFF, True, 0)]),
        Case("odd divisor near the fastest, 3% fast, everything", 33, 33 * 0.97,
             [("byte", 0xC3, True, 1000), ("byte", 0x3C, True, 0), ("byte", 0x80, False, 0),
              ("byte", 0x00, True, 33), ("break", 12, 0), ("byte", 0xFF, True, 33),
              ("byte", 0x01, False, 0), ("byte", 0x96, True, 40)]),
        Case("odd divisor near the fastest, 3% slow, everything", 47, 47 * 1.03,
             [("byte", 0x69, True, 1100), ("byte", 0xFF, False, 0), ("byte", 0x00, True, 47),
              ("byte", 0x00, True, 0), ("break", 40, 0), ("byte", 0x80, True, 100),
              ("byte", 0x7E, False, 0), ("byte", 0xE7, True, 47)]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        d = round(math.exp(rng.uniform(math.log(D_MIN), math.log(D_MAX))))
        d = min(D_MAX, max(D_MIN, d))
        r = rng.random()
        e = TOL if r < 0.15 else -TOL if r < 0.3 else rng.uniform(-TOL, TOL)
        t = d * (1 + e)
        count = rng.randint(1, 5) if d > 2500 else rng.randint(1, 14)
        events, prev_bad = [], False
        for k in range(count):
            if k == 0:
                idle = rng.uniform(FIRST_MIN, FIRST_MIN + FIRST_SPAN * d)
            elif prev_bad:
                idle = rng.uniform(d, IDLE_MAX * d)
            else:
                idle = 0 if rng.random() < 0.4 else rng.uniform(0, IDLE_MAX * d)
            r = rng.random()
            if r < 0.1:
                events.append(("byte", rng.randint(1, 255), False, idle))
                prev_bad = True
            elif r < 0.16:
                events.append(("break", rng.uniform(BREAK_MIN, BREAK_MAX), idle))
                prev_bad = True
            else:
                events.append(("byte", rng.randint(0, 255), True, idle))
                prev_bad = False
        rand.append(Case("random %d: D=%d, T=%.4f D" % (n, d, 1 + e), d, t, events))
    return fixed + rand


# ---------------------------------------------------- sigrok on the stimulus

def write_vcd(path, changes, cycles):
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! P0 $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        for cycle, level in changes:
            f.write("#%d\n%d!\n" % (cycle, level))
        f.write("#%d\n" % cycles)


def sigrok_annotations(case):
    """[(start sample, end sample, text)] from sigrok's uart decoder, run at
    the nominal rate the host set (rounded to a whole baud, as the decoder's
    option is an integer)."""
    baud = round(CLOCK_HZ / case.d)
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "p0.vcd")
        write_vcd(path, case.changes, case.cycles)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P",
               "uart:rx=P0:baudrate=%d:data_bits=8:parity=none:stop_bits=1.0:bit_order=lsb-first:format=hex"
               % baud, "-A", "uart=rx-data:rx-warnings:rx-break", "--protocol-decoder-samplenum"]
        env = dict(os.environ)
        if DECODER_ENV in os.environ:
            if os.environ[DECODER_ENV]:
                env["SIGROKDECODE_DIR"] = os.environ[DECODER_ENV]
            else:
                env.pop("SIGROKDECODE_DIR", None)
        else:
            env.pop("SIGROKDECODE_DIR", None)   # the packaged decoders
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
    """sigrok must read every frame of the line as the case means it."""
    anns = sigrok_annotations(case)
    errs = []
    per = [{"data": [], "fe": 0, "brk": 0} for _ in case.frames]
    for ss, es, text in anns:
        mid = (ss + es) // 2
        owner = None
        for k, (_, start, _, end) in enumerate(case.frames):
            if start <= mid <= end + case.d // 2:
                owner = k
                break
        if re.fullmatch(r"[0-9A-F]{2}", text):
            kind = "data"
        elif text == "Frame error":
            kind = "fe"
        elif text == "Break condition":
            kind = "brk"
        elif text in ("Start bit", "Stop bit"):
            continue
        else:
            errs.append("sigrok says %r at sample %d" % (text, ss))
            continue
        if owner is None:
            errs.append("sigrok's %r at sample %d belongs to no frame" % (text, ss))
            continue
        if kind == "data":
            per[owner]["data"].append(int(text, 16))
        else:
            per[owner][kind] += 1
    for k, ((w, start, _, _), ev, p) in enumerate(zip(case.frames, case.events, per)):
        brk = ev[0] == "break"
        if p["data"] != [w & 0xFF]:
            errs.append("frame %d at %d: sigrok read %s, the case means 0x%02X"
                        % (k, start, ["0x%02X" % v for v in p["data"]], w & 0xFF))
        if p["fe"] != (1 if w & FE else 0):
            errs.append("frame %d at %d: sigrok gave %d frame errors, the case means %d"
                        % (k, start, p["fe"], 1 if w & FE else 0))
        if p["brk"] != (1 if brk else 0):
            errs.append("frame %d at %d: sigrok gave %d break conditions, the case means %d"
                        % (k, start, p["brk"], 1 if brk else 0))
        if len(errs) > 3:
            break
    return errs


# ------------------------------------------------------------ the rx check

def rx_lines(sim_stdout):
    """[(cycle, word)] of thread 0 and of thread 1."""
    t0, t1 = [], []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] in ("rx", "rx1"):
            (t0 if part[0] == "rx" else t1).append((int(part[1]), int(part[2])))
    return t0, t1


def check_rx(case, sim_stdout):
    got, got1 = rx_lines(sim_stdout)
    errs = []
    if got1:
        errs.append("thread 1 pushed %d words (0x%04x at cycle %d first); only thread 0 may push"
                    % (len(got1), got1[0][1], got1[0][0]))
    for k, ((cycle, w), (ew, start, stop_start, end)) in enumerate(zip(got, case.frames)):
        if w != ew:
            errs.append("word %d is 0x%04x, wanted 0x%04x (the frame starting at cycle %d)"
                        % (k, w, ew, start))
            break
        latest = end + LATE * case.d
        if not stop_start <= cycle <= latest:
            errs.append("word %d pushed at cycle %d, allowed %d (its stop bit begins) to %d (2 D after its end)"
                        % (k, cycle, stop_start, latest))
            break
    if len(got) != len(case.frames):
        errs.append("%d words pushed, wanted %d" % (len(got), len(case.frames)))
    return errs


# ------------------------------------------------------------------ running

def resolve(arg):
    """The pe_sim flag an argument names, None if it is not a flag, or a
    string starting with '?' if it is unknown or ambiguous."""
    if not arg.startswith("-") or len(arg) < 2:
        return None
    name = arg[1:]
    if name == "?":
        return "help"
    if name in SIM_FLAGS:
        return name
    hits = [f for f in SIM_FLAGS if f.startswith(name)]
    if len(hits) == 1:
        return hits[0]
    return "?" + ("ambiguous" if hits else "unknown")


def parse_args(args, run_dir):
    """(problem, args to pass, uses thread 1). run_args.txt may hold the
    flags -config, -mode, -sampler, -bypass, -config1 and -thread1 uart_t1.s,
    each with a value, and nothing else; P0 must stay an input."""
    out, thread1 = [], False
    i = 0
    while i < len(args):
        flag = resolve(args[i])
        if flag is None:
            return "run_args.txt: %r is not a flag" % args[i], None, False
        if flag.startswith("?"):
            return "run_args.txt: %s flag %r" % (flag[1:], args[i]), None, False
        if flag in TEST_FLAGS:
            return "run_args.txt must not give -%s: the test gives it" % flag, None, False
        if flag not in HANDIN_FLAGS:
            return "run_args.txt may not give -%s" % flag, None, False
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i], None, False
        value = args[i + 1]
        if flag == "mode":
            m = re.fullmatch(r"\s*(\d+)\s*=\s*(\w+)\s*", value)
            if not m:
                return "run_args.txt: -mode %r is not P=pp|od|in" % value, None, False
            if int(m.group(1)) == 0 and m.group(2).lower() != "in":
                return "run_args.txt: P0 is the UART line and must stay an input", None, False
        if flag == "thread1":
            if value != THREAD1_FILE:
                return "run_args.txt: -thread1 must name %s" % THREAD1_FILE, None, False
            path = os.path.join(run_dir, THREAD1_FILE)
            if not os.path.exists(path):
                return "%s is missing from %s" % (THREAD1_FILE, run_dir), None, False
            value = path
            thread1 = True
        out += [args[i], value]
        i += 2
    return None, out, thread1


def run_case(run_dir, args, thread1, case, check_decoder=True):
    """Every objection to one case, each marked with the check that made it."""
    errs = ["stimulus: " + e for e in check_stimulus(case)] if check_decoder else []
    with tempfile.TemporaryDirectory() as d:
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, 0xFE | level) for c, level in case.changes))
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("%d\n" % case.d)
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-tx", tx, "-stimulus", st, "-cycles", str(case.cycles)]
        if thread1:
            cmd += ["-tx1", tx]
        cmd += args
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
    args, thread1 = [], False
    if not setup:
        try:
            with open(os.path.join(run_dir, "run_args.txt")) as f:
                lines = [l for l in f.read().splitlines() if l.strip()]
            if len(lines) > 1:
                setup.append("run_args.txt must be one line")
            raw = shlex.split(" ".join(lines))
            problem, args, thread1 = parse_args(raw, run_dir)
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
            errs = run_case(run_dir, args, thread1, case)
        except Exception as e:
            errs = ["judge: %s: %s" % (type(e).__name__, e)]
        if not errs:
            moved = [c for c, _ in case.changes[1:]]
            rate = (len(case.expected), moved[-1] - moved[0])
        shown = []
        for kind in ("judge:", "stimulus:", "simulator:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: D=%d, %d frames): %s"
              % (n, case.name, case.d, len(case.frames), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
