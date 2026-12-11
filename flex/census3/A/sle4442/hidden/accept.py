#!/usr/bin/env python3
"""Hidden acceptance test for the blind SLE 4442 card reader (decoder `sle44xx`).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (sle4442.s, run_args.txt, optionally sle4442_t1.s)
and pe_sim, which may be a wrapper script: it is always invoked as
RUN_DIR/pe_sim.

The chip is the interface device (reader) of an SLE 4442 memory card. It
drives RST (P0, push-pull) and CLK (P1, push-pull), and I/O (P2,
open-drain with a pull-up) while it sends a command. The card is scripted
(-stimulus): it puts the Answer-to-Reset and the outgoing data of the three
read commands on I/O at fixed times after the falling edges of CLK that the
task sheet fixes, so the script lines up.

For each case (a card and a list of operations) the test
  1. builds the TX words the task sheet defines and the card's stimulus,
     and first requires the decoder to decode an ideal capture of the
     whole bus (an ideal reader plus that stimulus) to exactly the wanted
     annotations, so the scripted card is a real instance of the protocol;
  2. runs RUN_DIR/pe_sim on RUN_DIR/sle4442.s with those words, the
     stimulus and the arguments in run_args.txt;
  3. checks the chip's outputs directly: RST and CLK driven low by cycle
     100, then exactly the scheduled edges of RST and CLK, each within
     +-5 cycles of its place, the data sheet's minimum times measured on
     the actual edges, and the chip's I/O output (start and stop
     conditions in their windows, every command bit held from 1 us before
     CLK rises to 1 us after it falls, I/O released everywhere else);
  4. turns RST, CLK and I/O (the chip's output AND the card's) into a logic
     capture (a VCD at 10 MHz, one sample per cycle) and has sigrok's
     sle44xx decoder (sigrok's source, test/extra_decoders) read it: its
     annotations, without the single-bit ones, must be exactly the wanted
     ones, in order, nothing extra. Nothing is adjusted in what it is
     handed;
  5. requires the words pushed to the host to be exactly the bytes the card
     sent (ATR bytes and outgoing data bytes), in order, nothing extra, all
     from one thread.

Prints one line per case, then for the last passing case
    RATE bytes=<payload bytes> cycles=<cycles from first to last pin change>
and a last line ACCEPT PASS or ACCEPT FAIL. Exit status 0 only on a full
pass. Python standard library and sigrok-cli only."""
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
_REPO_DECODERS = os.path.normpath(os.path.join(HERE, "..", "..", "..", "..", "..", "test", "extra_decoders"))
DECODERS = os.environ.get("SLE44XX_DECODERS", _REPO_DECODERS)
DECODER = "sle44xx:rst=rst:clk=clk:io=io"

CLOCK_HZ = 10_000_000      # core clock: one cycle = 100 ns
SLOT = 250                 # cycles per clock slot (25 us, CLK at 40 kHz)
HIGH = 125                 # CLK falls this long after it rises (12.5 us)
T0 = 2000                  # slot 0 starts at cycle 2000 (200 us)
TOL = 5                    # cycles an RST or CLK edge may be from its place
LOW_BY = 100               # RST and CLK must be driven low by this cycle
# the reset pulse, in cycles from the start of its first slot
RST_RISE, RCLK_RISE, RCLK_FALL, RST_FALL = 0, 60, 185, 250
RESET_SLOTS = 2            # the reset pulse takes two slots
ATR_CLOCKS = 32            # clock pulses after the reset pulse (pulses 2 to 33)
SETUP = 10                 # I/O setup before CLK rises and hold after it falls (1 us)
COND = 40                  # start/stop: I/O changes at least 4 us after CLK rises and before it falls
IO_HIGH_BEFORE_START = 100 # I/O high at least 10 us before the start condition
D_MIN, D_MAX = 10, 20      # the card changes I/O this long after an ideal falling edge
END_PAD = 1000             # cycles after the slot that would start another operation

RST, CLK, IO = 0, 1, 2     # P0, P1, P2
REQUIRED_MODES = {0: "pp", 1: "pp", 2: "od"}
SIM_FLAGS = ("bypass", "config", "config1", "cycles", "help", "inputs", "lines", "mode",
             "sampler", "stimulus", "thread1", "tx", "tx1")
HANDIN_FLAGS = ("config", "mode", "sampler", "bypass", "config1", "thread1")
T1_NAME = "sle4442_t1.s"

RD_MAIN, RD_SEC, RD_PROT = 0x30, 0x31, 0x34
RESET_WORD, CMD_WORD = 0x0100, 0x0200


def T(slot):
    return T0 + SLOT * slot


# ------------------------------------------------------------------ the card
#
# A card is {"mem": 256 bytes, "prot": 4 bytes (protection bits 0..31, bit k
# of the 32 being bit k%8 of byte k//8), "ec": error counter 0..7,
# "d": its output delay in cycles}. An operation is ("reset",) or
# ("cmd", control, address, data).

def out_bytes(card, op):
    """The bytes the card sends for an operation."""
    if op[0] == "reset":
        return list(card["mem"][0:4])
    ctrl, addr = op[1], op[2]
    if ctrl == RD_MAIN:
        return list(card["mem"][addr:256])
    if ctrl == RD_PROT:
        return list(card["prot"])
    if ctrl == RD_SEC:
        return [card["ec"], 0, 0, 0]     # reference bytes read as 0 without a PSC verification
    raise ValueError("not a read command: %r" % (op,))


def lsb_bits(byte):
    return [(byte >> k) & 1 for k in range(8)]


def schedule(card, ops):
    """Everything the sheet fixes for a run:
    {"pulses": [(rise place, fall place, kind, op index, bit)],
     "rst": [(rise place, fall place)],
     "card": [(from cycle, to cycle, bit)] where the card drives I/O,
     "rx": [bytes], "next": slot after the last operation's idle slot}.
    kind is reset, atr, start, bit, stop, out, extra."""
    pulses, rst, drive, rx = [], [], [], []
    d = card["d"]
    slot = 0
    for n, op in enumerate(ops):
        data = out_bytes(card, op)
        bits = [b for byte in data for b in lsb_bits(byte)]
        rx += data
        if op[0] == "reset":
            t = T(slot)
            rst.append((t + RST_RISE, t + RST_FALL))
            pulses.append((t + RCLK_RISE, t + RCLK_FALL, "reset", n, None))
            first = slot + RESET_SLOTS
            for k in range(ATR_CLOCKS):
                pulses.append((T(first + k), T(first + k) + HIGH, "atr", n, None))
            # bit 0 from the fall of RST, bit k from the fall of pulse k+1
            # (the reset pulse is pulse 1), to the fall of the next pulse;
            # the 33rd pulse's fall releases I/O.
            starts = [t + RST_FALL + d] + [T(first + k - 1) + HIGH + d for k in range(1, 32)]
            ends = [T(first + k) + HIGH + d for k in range(32)]
            drive += [(s, e, b) for s, e, b in zip(starts, ends, bits)]
            slot = first + ATR_CLOCKS + 1                 # one idle slot
        else:
            _, ctrl, addr, dat = op
            pulses.append((T(slot), T(slot) + HIGH, "start", n, None))
            cmd_bits = lsb_bits(ctrl) + lsb_bits(addr) + lsb_bits(dat)
            for k, b in enumerate(cmd_bits):
                s = slot + 1 + k
                pulses.append((T(s), T(s) + HIGH, "bit", n, b))
            stop = slot + 25
            pulses.append((T(stop), T(stop) + HIGH, "stop", n, None))
            for j in range(len(bits)):
                s = stop + 1 + j
                pulses.append((T(s), T(s) + HIGH, "out", n, None))
            extra = stop + 1 + len(bits)
            pulses.append((T(extra), T(extra) + HIGH, "extra", n, None))
            # bit j from the fall of pulse stop+j to the fall of pulse stop+j+1;
            # the extra pulse's fall releases I/O.
            drive += [(T(stop + j) + HIGH + d, T(stop + j + 1) + HIGH + d, b)
                      for j, b in enumerate(bits)]
            slot = extra + 2                              # one idle slot
    return {"pulses": pulses, "rst": rst, "card": drive, "rx": rx, "next": slot}


def run_cycles(card, ops):
    return T(schedule(card, ops)["next"]) + END_PAD


def payload_bytes(card, ops):
    """Bytes both ways: 3 per command sent, every byte the card sends."""
    return sum(3 for op in ops if op[0] == "cmd") + len(schedule(card, ops)["rx"])


def stimulus(card, ops):
    """[(cycle, levels)]: the card's side of the pins (bit 2 is I/O, 1 where
    the card does not pull it low; every other input 1)."""
    level = {}
    for s, e, b in schedule(card, ops)["card"]:
        for c in range(s, e):
            level[c] = b
    lines, cur = [(0, 0xFF)], 1
    for c in sorted(level):
        if level[c] != cur:
            lines.append((c, 0xFF & ~((1 - level[c]) << IO)))
            cur = level[c]
        if c + 1 not in level and cur != 1:
            lines.append((c + 1, 0xFF))
            cur = 1
    return lines


# ------------------------------------------------------- the host interface

def tx_words(ops):
    """The sheet's TX words: 0x0100 for a reset; for a command, 0x0200 plus
    the control byte, then a word with the address byte in bits 7..0 and
    the data byte in bits 15..8."""
    words = []
    for op in ops:
        if op[0] == "reset":
            words.append(RESET_WORD)
        else:
            _, ctrl, addr, dat = op
            words += [CMD_WORD | ctrl, (dat << 8) | addr]
    return words


def rx_words(card, ops):
    return schedule(card, ops)["rx"]


# -------------------------------------------------------------- run_args.txt

def flag_name(arg):
    """The pe_sim flag an argument names, or None. An exact name wins;
    otherwise an unambiguous prefix, as pe_sim takes them."""
    if not arg.startswith("-"):
        return None
    name = arg.lstrip("-")
    if name in SIM_FLAGS:
        return name
    hits = [f for f in SIM_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def args_problem(args, run_dir):
    i = 0
    while i < len(args):
        name = flag_name(args[i])
        if name is None:
            return "run_args.txt: %r is not a flag pe_sim takes unambiguously" % args[i]
        if name not in HANDIN_FLAGS:
            return "run_args.txt may not give -%s (the test gives -tx, -cycles and -stimulus)" % name
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        if name == "thread1":
            value = args[i + 1]
            if os.path.normpath(value) != T1_NAME:
                return "run_args.txt: -thread1 must name %s" % T1_NAME
            if not os.path.exists(os.path.join(run_dir, T1_NAME)):
                return "run_args.txt names %s, which is missing" % T1_NAME
        i += 2
    return None


def modes_of(args):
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
        return "pin modes must be P0 pp (RST), P1 pp (CLK) and P2 od (I/O); got " + ", ".join(bad)
    return None


def absolute_args(args, run_dir):
    """The thread-1 program as an absolute path; everything else as it is."""
    out = list(args)
    for i in range(0, len(out) - 1, 2):
        if flag_name(out[i]) == "thread1":
            out[i + 1] = os.path.join(run_dir, T1_NAME)
    return out


# ------------------------------------------------------ from pe_sim to wires

def parse_sim(stdout):
    """([(cycle, outputs)], [rx words of thread 0], [rx words of thread 1])."""
    outs, rx0, rx1 = [], [], []
    for line in stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            outs.append((int(part[1]), int(part[2], 16)))
        elif len(part) == 3 and part[0] == "rx":
            rx0.append(int(part[2]))
        elif len(part) == 3 and part[0] == "rx1":
            rx1.append(int(part[2]))
    return outs, rx0, rx1


def per_cycle(changes, cycles, initial):
    vals, cur, i = [], initial, 0
    changes = sorted(changes)
    for c in range(cycles):
        while i < len(changes) and changes[i][0] <= c:
            cur = changes[i][1]
            i += 1
        vals.append(cur)
    return vals


def bit(v, p):
    return (v >> p) & 1


def edges(levels):
    """[(cycle, new level)]: the first cycle of each new level."""
    return [(c, levels[c]) for c in range(1, len(levels)) if levels[c] != levels[c - 1]]


# ---------------------------------------------------------------- the checks

def sched_edges(sched):
    clk = []
    for r, f, _, _, _ in sched["pulses"]:
        clk += [(r, 1), (f, 0)]
    rst = []
    for r, f in sched["rst"]:
        rst += [(r, 1), (f, 0)]
    return clk, rst


def describe_pulse(sched, k):
    r, f, kind, n, _ = sched["pulses"][k]
    return "CLK pulse %d (operation %d, %s, placed %d to %d)" % (k, n, kind, r, f)


def check_waveform(card, ops, out):
    """The sheet's limits, from the chip's outputs. Returns the objections."""
    errs = []
    cycles = len(out)
    rst = [bit(o, RST) for o in out]
    clk = [bit(o, CLK) for o in out]
    io = [bit(o, IO) for o in out]
    sched = schedule(card, ops)
    want_clk, want_rst = sched_edges(sched)

    # The start: both lines driven low by cycle LOW_BY, I/O released.
    got = {}
    for name, lv, want in (("RST", rst, want_rst), ("CLK", clk, want_clk)):
        e = edges(lv)
        if not e or e[0][1] != 0 or e[0][0] > LOW_BY:
            errs.append("%s is not driven low by cycle %d" % (name, LOW_BY))
            return errs
        got[name] = e[1:]
    for name, want in (("RST", want_rst), ("CLK", want_clk)):
        e = got[name]
        for k in range(min(len(e), len(want))):
            (c, v), (p, w) = e[k], want[k]
            if v != w or abs(c - p) > TOL:
                where = ""
                if name == "CLK":
                    where = " (" + describe_pulse(sched, k // 2) + ")"
                errs.append("%s edge %d is a %s at cycle %d, wanted a %s at %d +-%d%s"
                            % (name, k, "rise" if v else "fall", c, "rise" if w else "fall", p, TOL, where))
                return errs
        if len(e) != len(want):
            k = min(len(e), len(want))
            extra = e[k] if len(e) > k else None
            errs.append("%s has %d edges after it is first driven low, wanted %d (%s)"
                        % (name, len(e), len(want),
                           "first extra at cycle %d" % extra[0] if extra else
                           "first missing at %d" % want[k][0]))
            return errs

    rises = [c for c, v in got["CLK"] if v == 1]
    falls = [c for c, v in got["CLK"] if v == 0]
    rrise = [c for c, v in got["RST"] if v == 1]
    rfall = [c for c, v in got["RST"] if v == 0]

    # The data sheet's minimum times, measured on the actual edges (they
    # follow from the places and the tolerance; checked anyway).
    for k in range(len(rises)):
        if falls[k] - rises[k] < 90:
            errs.append("CLK high %d cycles in %s (t15: at least 9 us)" % (falls[k] - rises[k], describe_pulse(sched, k)))
        if k + 1 < len(rises) and rises[k + 1] - falls[k] < 90:
            errs.append("CLK low %d cycles after %s (t16: at least 9 us)" % (rises[k + 1] - falls[k], describe_pulse(sched, k)))
        if k + 1 < len(rises) and rises[k + 1] - rises[k] < 200:
            errs.append("CLK rises %d cycles apart after %s (above 50 kHz)" % (rises[k + 1] - rises[k], describe_pulse(sched, k)))
    for j in range(len(rrise)):
        k = [i for i, p in enumerate(sched["pulses"]) if p[2] == "reset"][j]
        if rises[k] - rrise[j] < 40:
            errs.append("reset %d: CLK rises %d cycles after RST (t10: at least 4 us)" % (j, rises[k] - rrise[j]))
        if rfall[j] - falls[k] < 40:
            errs.append("reset %d: RST falls %d cycles after CLK (t11: at least 4 us)" % (j, rfall[j] - falls[k]))
        if rfall[j] - rrise[j] < 200:
            errs.append("reset %d: RST high %d cycles (t12: at least 20 us)" % (j, rfall[j] - rrise[j]))
        if rises[k + 1] - rfall[j] < 40:
            errs.append("reset %d: CLK rises %d cycles after RST falls (t14: at least 4 us)" % (j, rises[k + 1] - rfall[j]))
    if errs:
        return errs[:2]

    # The chip's I/O output: what it must be in every cycle (None: free),
    # and the windows in which a start or stop condition changes it once.
    req = [1] * cycles
    windows = []
    pulses = sched["pulses"]
    for k, (_, _, kind, n, b) in enumerate(pulses):
        a, f = rises[k], falls[k]
        if kind == "start":
            for c in range(a - SETUP, a + COND):
                req[c] = 1
            for c in range(a + COND, f - COND):
                req[c] = None
            for c in range(f - COND, f + SETUP + 1):
                req[c] = 0
            windows.append((k, a + COND, f - COND, 0))
        elif kind == "bit":
            for c in range(a - SETUP, f + SETUP + 1):
                req[c] = b
        elif kind == "stop":
            for c in range(a - SETUP, a + COND):
                req[c] = 0
            for c in range(a + COND, f - COND):
                req[c] = None
            for c in range(f - COND, f + SETUP + 1):
                req[c] = 1
            windows.append((k, a + COND, f - COND, 1))
        # the low phase after a start or bit pulse, up to SETUP before the
        # next rise, is free: the next bit (or the stop's 0) goes out there
        if kind in ("start", "bit"):
            for c in range(f + SETUP + 1, rises[k + 1] - SETUP):
                req[c] = None
    for c in range(cycles):
        if req[c] is not None and io[c] != req[c]:
            where = "outside a command, where I/O must be released"
            for k, (_, _, kind, n, b) in enumerate(pulses):
                if rises[k] - SETUP <= c <= falls[k] + SETUP:
                    where = "in %s (CLK actually %d to %d)" % (describe_pulse(sched, k), rises[k], falls[k])
                    if kind == "bit":
                        where += ", whose bit is %d and must hold from %d to %d" % (
                            b, rises[k] - SETUP, falls[k] + SETUP)
            errs.append("the chip's I/O output is %d at cycle %d, %s" % (io[c], c, where))
            return errs
    line = None
    for k, lo, hi, new in windows:
        changes = [c for c in range(lo, hi + 1) if io[c] != io[c - 1]]
        if len(changes) != 1:
            errs.append("%s: the chip's I/O output changes %d times from cycle %d to %d, wanted once"
                        % (describe_pulse(sched, k), len(changes), lo, hi))
            return errs
        if new == 0:
            if line is None:
                card_io = per_cycle(stimulus(card, ops), cycles, 0xFF)
                line = [x & bit(s, IO) for x, s in zip(io, card_io)]
            c0 = changes[0]
            if not all(line[c] == 1 for c in range(c0 - IO_HIGH_BEFORE_START, c0)):
                errs.append("I/O is not high for %d cycles before the start condition at cycle %d (t1)"
                            % (IO_HIGH_BEFORE_START, c0))
                return errs
    return errs


def vcd_text(rst, clk, io):
    out = ["$timescale %d ns $end" % (1_000_000_000 // CLOCK_HZ),
           "$scope module sle $end",
           "$var wire 1 ! rst $end",
           "$var wire 1 \" clk $end",
           "$var wire 1 # io $end",
           "$upscope $end",
           "$enddefinitions $end"]
    prev = (None, None, None)
    ids = ("!", "\"", "#")
    for c, now in enumerate(zip(rst, clk, io)):
        if now != prev:
            out.append("#%d" % c)
            for k in range(3):
                if now[k] != prev[k]:
                    out.append("%d%s" % (now[k], ids[k]))
            prev = now
    out.append("#%d" % len(rst))
    return "\n".join(out) + "\n"


def sigrok_annotations(rst, clk, io):
    """The decoder's annotation texts, in order, without the single-bit ones."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "sle.vcd")
        with open(path, "w") as f:
            f.write(vcd_text(rst, clk, io))
        env = dict(os.environ, SIGROKDECODE_DIR=DECODERS, PYTHONDONTWRITEBYTECODE="1")
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER, "-A", "sle44xx"]
        run = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if run.returncode != 0 or "srd:" in run.stderr or "Traceback" in run.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(run.stderr.split())[:200])
    texts = []
    for line in run.stdout.splitlines():
        m = re.match(r"sle44xx-1: (.*)$", line)
        if m and m.group(1).strip() not in ("0", "1"):
            texts.append(m.group(1).strip())
    return texts


def command_text(ctrl, addr):
    if ctrl == RD_MAIN:
        return "read main memory, addr %02x" % addr
    if ctrl == RD_SEC:
        return "read security memory"
    return "read protection memory, addr %02x" % addr


def want_annotations(card, ops):
    """The decoder's annotations, bits left out. The run starts with RST
    high (the outputs reset to 1): its fall, with no clock pulse, is an
    Interrupt."""
    out = ["Interrupt"]
    for op in ops:
        data = out_bytes(card, op)
        hexes = " ".join("%02x" % b for b in data)
        if op[0] == "reset":
            out += ["Reset"] + ["Answer To Reset: %02x" % b for b in data] + ["Answer To Reset: " + hexes]
        else:
            _, ctrl, addr, dat = op
            out += ["Start", "Command: %02x" % ctrl, "Command: %02x" % addr, "Command: %02x" % dat,
                    command_text(ctrl, addr), "Stop"]
            out += ["Outgoing data: %02x" % b for b in data] + ["Outgoing: " + hexes]
    return out


def compare(got, want, what):
    if got == want:
        return []
    for i, (g, w) in enumerate(zip(got, want)):
        if g != w:
            return ["%s %d is %r, wanted %r" % (what, i, g, w)]
    return ["%d %ss, wanted %d (first extra or missing: %r)"
            % (len(got), what, len(want), (got[len(want):] or want[len(got):])[0])]


def lines_of(out, card_levels):
    rst = [bit(o, RST) for o in out]
    clk = [bit(o, CLK) for o in out]
    io = [bit(o, IO) & bit(s, IO) for o, s in zip(out, card_levels)]
    return rst, clk, io


def check_decoder(card, ops, out, card_levels):
    rst, clk, io = lines_of(out, card_levels)
    return compare(sigrok_annotations(rst, clk, io), want_annotations(card, ops), "annotation")


def check_rx(card, ops, rx0, rx1):
    if rx0 and rx1:
        return ["words pushed by both threads (%d by thread 0, %d by thread 1); all must come from one"
                % (len(rx0), len(rx1))]
    rx = rx0 or rx1
    return compare(["0x%04x" % w for w in rx], ["0x%04x" % w for w in rx_words(card, ops)], "rx word")


def ideal_outputs(card, ops, cycles):
    """An ideal reader's outputs per cycle, used only to check the stimulus
    (step 1): RST and CLK low from cycle 1, every edge on its place, each
    command bit put out 30 cycles after the fall before it, start and stop
    62 cycles after their rise."""
    sched = schedule(card, ops)
    rst, clk, io = [1] * cycles, [1] * cycles, [1] * cycles
    for c in range(1, cycles):
        rst[c] = clk[c] = 0
    for r, f in sched["rst"]:
        for c in range(r, f):
            rst[c] = 1
    prev_fall = None
    marks = []
    for r, f, kind, n, b in sched["pulses"]:
        for c in range(r, f):
            clk[c] = 1
        if kind == "start":
            marks.append((r + 62, 0))
        elif kind == "bit":
            marks.append((prev_fall + 30, b))
        elif kind == "stop":
            marks.append((prev_fall + 30, 0))
            marks.append((r + 62, 1))
        prev_fall = f
    marks.append((cycles, 1))
    for (c0, v), (c1, _) in zip(marks, marks[1:]):
        for c in range(c0, c1):
            io[c] = v
    return [(a << RST) | (b << CLK) | (x << IO) | 0xF8 for a, b, x in zip(rst, clk, io)]


def check_stimulus(card, ops):
    cycles = run_cycles(card, ops)
    out = ideal_outputs(card, ops, cycles)
    levels = per_cycle(stimulus(card, ops), cycles, 0xFF)
    return check_waveform(card, ops, out) + check_decoder(card, ops, out, levels)


def judge(card, ops, sim_stdout, cycles):
    outs, rx0, rx1 = parse_sim(sim_stdout)
    if not outs or outs[0][0] != 0:
        return ["waveform: no pin levels at cycle 0 in the simulator's output"]
    out = per_cycle(outs, cycles, 0xFF)
    levels = per_cycle(stimulus(card, ops), cycles, 0xFF)
    errs = ["waveform: " + e for e in check_waveform(card, ops, out)]
    try:
        errs += ["decoder: " + e for e in check_decoder(card, ops, out, levels)]
    except Exception as e:  # a decoder that falls over is a failure
        errs.append("decoder: %s: %s" % (type(e).__name__, e))
    errs += ["rx: " + e for e in check_rx(card, ops, rx0, rx1)]
    return errs


# ------------------------------------------------------------------ running

def run_case(run_dir, args, card, ops):
    """(objections, cycles from the first pin change to the last or None)."""
    bad = check_stimulus(card, ops)
    if bad:
        return ["judge: the ideal bus does not decode as wanted: " + bad[0]], None
    cycles = run_cycles(card, ops)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in tx_words(ops)))
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, v) for c, v in stimulus(card, ops)))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "sle4442.s"),
               "-tx", tx, "-stimulus", st, "-cycles", str(cycles)] + absolute_args(args, run_dir)
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=900, cwd=run_dir)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if run.returncode != 0:
        said = " ".join(run.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (run.returncode, said[:200])], None
    outs, _, _ = parse_sim(run.stdout)
    moved = [c for c, _ in outs[1:]]
    return judge(card, ops, run.stdout, cycles), (moved[-1] - moved[0] if moved else None)


def make_card(rng, d, atr=None):
    mem = [rng.randrange(256) for _ in range(256)]
    if atr is not None:
        mem[0:4] = atr
    return {"mem": mem, "prot": [rng.randrange(256) for _ in range(4)],
            "ec": rng.randrange(8), "d": d}


def random_op(rng):
    r = rng.random()
    if r < 0.25:
        return ("reset",)
    if r < 0.40:
        return ("cmd", RD_PROT, rng.randrange(256), rng.randrange(256))
    if r < 0.55:
        return ("cmd", RD_SEC, rng.randrange(256), rng.randrange(256))
    u = rng.random()
    addr = rng.randrange(0xE0, 0x100) if u < 0.75 else rng.randrange(0x80, 0xE0) if u < 0.95 else rng.randrange(0x80)
    return ("cmd", RD_MAIN, addr, rng.randrange(256))


EXAMPLE_ATR = [0xA2, 0x13, 0x10, 0x91]


def example_card():
    mem = [(73 * a + 29) & 0xFF for a in range(256)]
    mem[0:4] = EXAMPLE_ATR
    mem[0xFC:0x100] = [0x5A, 0x0F, 0xC3, 0x81]
    return {"mem": mem, "prot": [0xFF, 0xFF, 0xFF, 0xFF], "ec": 7, "d": 20}


def cases_for(seed):
    """(name, card, ops): fixed cases, then seeded random ones."""
    fx = random.Random(12345)
    zeros_card = {"mem": [0x00] * 4 + [0xFF] * 252, "prot": [0, 0, 0, 0], "ec": 0, "d": 10}
    ones_card = {"mem": [0xFF] * 4 + [0x00] * 252, "prot": [0xFF] * 4, "ec": 7, "d": 20}
    fixed = [
        ("the task sheet's example", example_card(), [("reset",), ("cmd", RD_MAIN, 0xFC, 0x00)]),
        ("a read before any reset", make_card(fx, 10, EXAMPLE_ATR),
         [("cmd", RD_PROT, 0x00, 0x00), ("reset",)]),
        ("every read, card output delay 1.0 us", make_card(fx, 10, EXAMPLE_ATR),
         [("reset",), ("cmd", RD_SEC, 0x00, 0x00), ("cmd", RD_MAIN, 0xFF, 0x00),
          ("cmd", RD_PROT, 0xFF, 0xFF), ("reset",), ("reset",)]),
        ("zeros and ones", zeros_card,
         [("reset",), ("cmd", RD_MAIN, 0xF0, 0xFF), ("cmd", RD_PROT, 0xA5, 0x5A), ("cmd", RD_SEC, 0xFF, 0x00)]),
        ("ones and zeros", ones_card,
         [("reset",), ("cmd", RD_MAIN, 0xF6, 0x00), ("cmd", RD_PROT, 0x00, 0xFF), ("cmd", RD_SEC, 0x55, 0xAA)]),
        ("the whole main memory, card output delay 2.0 us", make_card(fx, 20, EXAMPLE_ATR),
         [("reset",), ("cmd", RD_MAIN, 0x00, 0x00)]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        d = rng.randint(D_MIN, D_MAX)
        card = make_card(rng, d, EXAMPLE_ATR if rng.random() < 0.5 else None)
        count = rng.randint(1, 6) if n % 2 else rng.randint(1, 3)
        rand.append(("random %d, card delay %d" % (n, d), card, [random_op(rng) for _ in range(count)]))
    return fixed + rand


def describe_ops(ops):
    parts = []
    for op in ops:
        if op[0] == "reset":
            parts.append("reset")
        else:
            parts.append({RD_MAIN: "main@%02x" % op[2], RD_PROT: "prot", RD_SEC: "sec"}[op[1]])
    return " ".join(parts)


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    run_dir = os.path.abspath(argv[1])
    seed = int(argv[2]) if len(argv) > 2 else 1
    setup = []
    if shutil.which("sigrok-cli") is None:
        setup.append("sigrok-cli is not installed")
    if not os.path.isdir(os.path.join(DECODERS, "sle44xx")):
        setup.append("the sle44xx decoder is not in %s (set SLE44XX_DECODERS)" % DECODERS)
    for name in ("pe_sim", "sle4442.s", "run_args.txt"):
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
    for n, (name, card, ops) in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, card, ops)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (payload_bytes(card, ops), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %s; %d bytes): %s"
              % (n, name, describe_ops(ops), payload_bytes(card, ops), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
