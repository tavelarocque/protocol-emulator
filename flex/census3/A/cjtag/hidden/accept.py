#!/usr/bin/env python3
"""Hidden acceptance test for the blind Compact JTAG (IEEE 1149.7) probe
firmware, OScan1 format (decoder `cjtag`, sigrok's newer decoder).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (cjtag.s, run_args.txt, optionally cjtag_t1.s)
and pe_sim, which may be a wrapper script: it is always invoked as
RUN_DIR/pe_sim.

The chip is a cJTAG probe (a DTS in IEEE 1149.7's words). It drives TCKC
(P0, push-pull) and, in its own bits, TMSC (P1, open-drain with a
pull-up). It starts the target with a reset escape, a JTAG reset, a
selection escape and the online activation code for OScan1, then runs the
IR and DR scans the host asks for as OScan1 packets (nTDI, TMS, TDO), and
hands the host the TDO bits. A scripted target (a TS) drives TMSC in the
TDO bit of every packet the TAP spends in Shift-IR or Shift-DR, at fixed
times, given to the simulator as -stimulus. The task sheet fixes when every
TCKC edge belongs, so the script lines up.

For each case (a list of scans) the test
  1. builds the TX words the task sheet defines and the target's stimulus,
     and first requires an ideal probe plus that stimulus to pass every
     check below, the decoder's included, so the input is a real instance
     of the protocol (a failure there is the test's fault, never the
     hand-in's);
  2. runs RUN_DIR/pe_sim on RUN_DIR/cjtag.s with those words, the stimulus
     and the arguments in RUN_DIR/run_args.txt;
  3. works out both lines in every cycle (TCKC: the chip's output; TMSC:
     the chip's open-drain output AND the target's level);
  4. checks the waveform directly: every TCKC edge within +-2 cycles of its
     place and no other; the chip's TMSC output changing only while TCKC is
     low, apart from the escape edges, each at its place; the chip's bit at
     every rising edge of its own bits; TMSC released by the chip
     throughout every TDO bit, before the first falling edge and after the
     last packet;
  5. turns both lines into a logic capture (a VCD at 50 MHz, one sample per
     cycle, nothing adjusted) and has sigrok-cli's `cjtag` decoder read it:
     its mode annotations must go FOUR_WIRE, CJTAG_OAC, CJTAG_EC, CJTAG_CP,
     OSCAN1 and nothing else, and its IR/DR bitstring annotations must be
     exactly the wanted TDI and TDO of every scan, in order, nothing extra;
  6. requires the RX words to be the TDO bits the target sent, in the
     sheet's format, in order, nothing extra.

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
REPO = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
DECODERS = os.environ.get("CJTAG_DECODERS", os.path.join(REPO, "test", "extra_decoders"))
DECODER = "cjtag:tckc=TCKC:tmsc=TMSC"

NAME = "cjtag"
CLOCK_HZ = 50_000_000      # core clock: one cycle = 20 ns
SLOT = 50                  # cycles per TCKC period (1 MHz)
HALF = 25                  # TCKC falls at a slot's start and rises HALF later
BASE = 1000                # place of the first falling edge of TCKC
TOL = 2                    # cycles an edge may be from its place
RELEASE_BY = 10            # the chip releases TMSC this many cycles after a TDO bit's falling edge, at the latest
TS_START = 12              # the target drives a TDO bit from this long after the place of its falling edge
TS_END = 3                 # to this long after the place of the next falling edge
TAIL = 1000                # cycles the run goes on after the last packet
MAX_SCANS = 8
MAX_BITS = 32

TCKC = 0                   # P0
TMSC = 1                   # P1
REQUIRED_MODES = {0: "pp", 1: "od"}
SIM_FLAGS = ("bypass", "config", "config1", "cycles", "help", "inputs", "lines", "mode",
             "sampler", "stimulus", "thread1", "tx", "tx1")
ALLOWED = ("config", "mode", "sampler", "bypass", "config1", "thread1")

OAC = [0, 0, 1, 1]         # 1100b, least significant bit first: OScan1 on a 2-wire TAP.7
EC = [0, 0, 0, 1]          # 1000b: the short form
CP = [0, 0, 0, 0]          # the check packet
CMD = {"DR": 0x1000, "IR": 0x2000}


# ------------------------------------------------------------- the schedule
#
# A scan is (kind, n, tdi, tdo): kind "IR" or "DR", n bits (1 to 32), tdi
# the bits the chip shifts in and tdo the bits the target shifts out, both
# as integers whose bit 0 goes first.

def bits_of(value, n):
    return [(value >> k) & 1 for k in range(n)]


def scan_packets(scan):
    """[(tms, tdi, tdo or None, what)] for one scan, from Run-Test/Idle back
    to Run-Test/Idle, then one idle packet. tdo is the target's bit in a
    packet spent in Shift-xR, None where the target does not drive."""
    kind, n, tdi, tdo = scan
    pre = [1, 0, 0] if kind == "DR" else [1, 1, 0, 0]
    out = [(t, 0, None, "%s: to Shift-%s" % (kind, kind)) for t in pre]
    di, do = bits_of(tdi, n), bits_of(tdo, n)
    for k in range(n):
        out.append((1 if k == n - 1 else 0, di[k], do[k], "%s: shift bit %d" % (kind, k)))
    out += [(1, 0, None, "%s: to Update-%s" % (kind, kind)),
            (0, 0, None, "%s: to Run-Test/Idle" % kind),
            (0, 0, None, "idle in Run-Test/Idle")]
    return out


def slots(scans):
    """[(unit, kind, value, what)] for every TCKC period of the run, in
    order. unit says where it is: its TCKC falls at BASE + SLOT * unit and
    rises HALF later. kind is
      "chip": the chip's bit, value 0 or 1, read at the rising edge;
      "esc":  an escape: value (level, edges); the chip's TMSC is level at
              the rising edge, then while TCKC stays high it changes
              `edges` times, at BASE + SLOT * (unit + j), j = 1..edges, and
              TCKC falls next at the place of unit + edges + 1;
      "tdo":  the TDO bit of a packet: the chip releases TMSC; value is the
              target's bit, or None where the target does not drive.
    Also returns the unit after the last period."""
    out, u = [], 0

    def put(kind, value, what, length=1):
        nonlocal u
        out.append((u, kind, value, what))
        u += length

    put("esc", (1, 8), "reset escape (8 TMSC edges)", 9)
    for _ in range(5):
        put("chip", 1, "JScan0: TMS 1")
    put("chip", 0, "JScan0: TMS 0, to Run-Test/Idle")
    put("esc", (0, 6), "selection escape (6 TMSC edges)", 7)
    for name, bits in (("OAC", OAC), ("EC", EC), ("CP", CP)):
        for k, b in enumerate(bits):
            put("chip", b, "%s bit %d" % (name, k))
    packets = [(1, 0, None, "start: TMS 1")] * 5 + [(0, 0, None, "start: to Run-Test/Idle")]
    for scan in scans:
        packets += scan_packets(scan)
    for tms, tdi, tdo, what in packets:
        put("chip", 1 - tdi, what + ", nTDI")
        put("chip", tms, what + ", TMS")
        put("tdo", tdo, what + ", TDO")
    return out, u


def place(unit):
    return BASE + SLOT * unit


def run_cycles(scans):
    return place(slots(scans)[1]) + TAIL


def total_bits(scans):
    return sum(n for _, n, _, _ in scans)


def payload_bytes(scans):
    return (total_bits(scans) + 7) // 8


# ------------------------------------------------------- the host interface

def chunks(value, n):
    """The n bits of value in 16-bit words, bit 0 first."""
    return [(value >> (16 * k)) & 0xFFFF for k in range((n + 15) // 16)]


def tx_words(scans):
    """The task sheet's TX words: per scan, 0x1000 + n for a DR scan or
    0x2000 + n for an IR scan, then the n TDI bits in (n + 15) // 16 words,
    the first bit in bit 0 of the first word, unused bits 0. Payload only:
    nothing about the line."""
    words = []
    for kind, n, tdi, _ in scans:
        words.append(CMD[kind] | n)
        words += chunks(tdi, n)
    return words


def rx_words(scans):
    """Per scan, the n TDO bits in (n + 15) // 16 words, the first bit out
    of the target in bit 0 of the first word, unused bits 0."""
    out = []
    for _, n, _, tdo in scans:
        out += chunks(tdo, n)
    return out


# ------------------------------------------------------------- the target

def stimulus(scans):
    """[(cycle, levels)]: the target's side of the pins. In the TDO bit of
    each packet spent in Shift-xR it drives TMSC with its bit from TS_START
    cycles after the place of the falling edge that starts that bit to
    TS_END cycles after the place of the next falling edge; elsewhere it
    leaves TMSC to the pull-up (1). Other pins read 1."""
    level = {}
    for u, kind, value, _ in slots(scans)[0]:
        if kind == "tdo" and value == 0:
            for c in range(place(u) + TS_START, place(u + 1) + TS_END):
                level[c] = 0
    lines, cur = [(0, 0xFF)], 1
    for c in sorted(level):
        if cur != 0:
            lines.append((c, 0xFF & ~(1 << TMSC)))
            cur = 0
        if c + 1 not in level:
            lines.append((c + 1, 0xFF))
            cur = 1
    return lines


# -------------------------------------------------------- run_args.txt

def flag_name(arg):
    """The pe_sim flag an argument names (exact name, or an unambiguous
    prefix, as pe_sim takes them), or None."""
    if not arg.startswith("-") or arg == "-":
        return None
    name = arg[1:]
    if name == "?":
        return "help"
    if name in SIM_FLAGS:
        return name
    hits = [f for f in SIM_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def parse_args(args, run_dir):
    """(problem or None, the arguments to give pe_sim, uses thread 1). The
    hand-in may give -config, -mode, -sampler, -bypass, -config1 and
    -thread1 cjtag_t1.s, each with a value, and nothing else."""
    out, i, t1 = [], 0, False
    while i < len(args):
        name = flag_name(args[i])
        if name in ("tx", "tx1", "cycles", "inputs", "stimulus"):
            return "run_args.txt must not give -%s: the test does" % name, None, False
        if name not in ALLOWED:
            return ("run_args.txt may hold only -config, -mode, -sampler, -bypass, -config1 "
                    "and -thread1 flags, not %r" % args[i]), None, False
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i], None, False
        value = args[i + 1]
        if name == "thread1":
            path = os.path.normpath(os.path.join(run_dir, value))
            if path != os.path.join(run_dir, NAME + "_t1.s"):
                return "run_args.txt: -thread1 must name %s_t1.s, not %r" % (NAME, value), None, False
            if not os.path.isfile(path):
                return "run_args.txt names %s_t1.s, which is missing" % NAME, None, False
            value, t1 = path, True
        out += [args[i], value]
        i += 2
    return None, out, t1


def modes_of(args):
    """{pin: mode} from the -mode flags (pe_sim's default is input)."""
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
        return "pin modes must be P0 pp (TCKC) and P1 od (TMSC); got " + ", ".join(bad)
    return None


# ------------------------------------------------- from pe_sim to the wire

def parse_sim(stdout):
    """([(cycle, outputs)], [rx words], [rx1 words])."""
    outs, rx, rx1 = [], [], []
    for line in stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            outs.append((int(part[1]), int(part[2], 16)))
        elif len(part) == 3 and part[0] == "rx":
            rx.append(int(part[2]))
        elif len(part) == 3 and part[0] == "rx1":
            rx1.append(int(part[2]))
    return outs, rx, rx1


def per_cycle(changes, cycles, initial):
    """Expand [(cycle, value)] into one value per cycle."""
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


def lines_of(out, stim):
    """(TCKC, TMSC) levels per cycle: TCKC push-pull, TMSC a wired-AND of
    the chip's open-drain output and the target."""
    clk = [bit(o, TCKC) for o in out]
    tms = [bit(o, TMSC) & bit(s, TMSC) for o, s in zip(out, stim)]
    return clk, tms


# ------------------------------------------------------------- the checks

def ideal_edges(scans):
    """[(place, level, slot index)] of every TCKC edge the sheet asks for,
    and the place of the optional last falling edge."""
    sl, end = slots(scans)
    out = []
    for k, (u, _, _, _) in enumerate(sl):
        out.append((place(u), 0, k))
        out.append((place(u) + HALF, 1, k))
    return out, place(end)


def check_waveform(scans, out):
    """The limits of the task sheet, from the chip's outputs. Returns the
    objections."""
    cycles = len(out)
    clk = [bit(o, TCKC) for o in out]
    dat = [bit(o, TMSC) for o in out]
    sl, _ = slots(scans)
    if clk[0] != 1 or dat[0] != 1:
        return ["TCKC and TMSC are not both high at cycle 0"]

    # TCKC: exactly the edges of the schedule, each within +-TOL of its
    # place, and perhaps one more falling edge after the last packet.
    edges = [(c, clk[c]) for c in range(1, cycles) if clk[c] != clk[c - 1]]
    want, end = ideal_edges(scans)
    for i, (w, lvl, k) in enumerate(want):
        if i >= len(edges):
            return ["TCKC has %d edges, wanted %d (the first missing: %s at cycle %d, %s)"
                    % (len(edges), len(want), "fall" if lvl == 0 else "rise", w, sl[k][3])]
        c, got = edges[i]
        if got != lvl or abs(c - w) > TOL:
            return ["TCKC %s at cycle %d, wanted a %s at %d +-%d (%s)"
                    % ("falls" if got == 0 else "rises", c, "fall" if lvl == 0 else "rise",
                       w, TOL, sl[k][3])]
    extra = edges[len(want):]
    final_fall = None
    if extra:
        c, got = extra[0]
        if got != 0 or abs(c - end) > TOL:
            return ["TCKC %s at cycle %d after the last packet (allowed: nothing, or one fall "
                    "at %d +-%d, then low to the end)" % ("falls" if got == 0 else "rises", c, end, TOL)]
        if len(extra) > 1:
            return ["TCKC rises again at cycle %d after its last fall (cycle %d): it must stay low"
                    % (extra[1][0], c)]
        final_fall = c
    falls = [edges[2 * k][0] for k in range(len(sl))]
    rises = [edges[2 * k + 1][0] for k in range(len(sl))]

    # TMSC, the chip's open-drain output.
    errs = []
    allowed = [False] * cycles          # cycles in which it may change
    for k in range(len(sl)):
        for c in range(falls[k] + 1, rises[k]):
            allowed[c] = True
    if final_fall is not None:
        for c in range(final_fall + 1, cycles):
            allowed[c] = True
    esc_ok = set()
    for k, (u, kind, value, what) in enumerate(sl):
        if kind != "esc":
            continue
        level, n = value
        high_end = falls[k + 1]
        moved = [c for c in range(rises[k] + 1, high_end) if dat[c] != dat[c - 1]]
        places = [place(u + j) for j in range(1, n + 1)]
        if len(moved) != n:
            errs.append("%s: TMSC changes %d times while TCKC is high (cycles %d to %d), wanted %d"
                        % (what, len(moved), rises[k], high_end - 1, n))
            continue
        for c, p in zip(moved, places):
            if abs(c - p) > TOL:
                errs.append("%s: a TMSC edge at cycle %d, wanted at %d +-%d" % (what, c, p, TOL))
                break
        esc_ok.update(moved)
    if errs:
        return errs
    for c in range(1, cycles):
        if dat[c] != dat[c - 1] and not allowed[c] and c not in esc_ok:
            where = "before TCKC first falls"
            for k, (_, _, _, what) in enumerate(sl):
                if c == falls[k]:
                    where = "in the very cycle TCKC falls, for %s" % what
                elif c == rises[k]:
                    where = "in the very cycle TCKC rises, for %s" % what
                elif rises[k] < c < (falls[k + 1] if k + 1 < len(sl) else cycles):
                    where = "while TCKC is high, in the period of %s (rises %d)" % (what, rises[k])
            if final_fall is not None and c == final_fall:
                where = "in the very cycle TCKC falls after the last packet"
            return ["the chip's TMSC output changes at cycle %d, %s" % (c, where)]

    # Released before the first fall, the chip's bit at each rising edge,
    # released through every TDO bit and after the last packet.
    for c in range(0, falls[0]):
        if dat[c] != 1:
            return ["the chip pulls TMSC low at cycle %d, before TCKC first falls" % c]
    for k, (u, kind, value, what) in enumerate(sl):
        r = rises[k]
        if kind == "chip" and dat[r] != value:
            return ["%s: the chip's TMSC output is %d at the rising edge (cycle %d), wanted %d"
                    % (what, dat[r], r, value)]
        if kind == "esc" and dat[r] != value[0]:
            return ["%s: TMSC is %d when TCKC rises to begin it (cycle %d), wanted %d"
                    % (what, dat[r], r, value[0])]
        if kind == "tdo":
            stop = falls[k + 1] + 1 if k + 1 < len(sl) else cycles
            low = [c for c in range(falls[k] + RELEASE_BY, stop) if dat[c] == 0]
            if low:
                return ["%s: the chip's TMSC output is 0 at cycle %d; it must be released from %d cycles "
                        "after TCKC falls for the TDO bit (cycle %d) to the next fall (cycle %d)"
                        % (what, low[0], RELEASE_BY, falls[k] + RELEASE_BY, stop - 1)]
    return errs


def vcd_text(clk, tms):
    out = ["$timescale %d ns $end" % (1_000_000_000 // CLOCK_HZ),
           "$scope module cjtag $end",
           "$var wire 1 ! TCKC $end",
           "$var wire 1 \" TMSC $end",
           "$upscope $end",
           "$enddefinitions $end"]
    pa = pb = None
    for c, (a, b) in enumerate(zip(clk, tms)):
        if a != pa or b != pb:
            out.append("#%d" % c)
            if a != pa:
                out.append("%d!" % a)
            if b != pb:
                out.append("%d\"" % b)
            pa, pb = a, b
    out.append("#%d" % len(clk))
    return "\n".join(out) + "\n"


MODES = ("FOUR_WIRE", "CJTAG_EC", "CJTAG_SPARE", "CJTAG_TPDEL", "CJTAG_TPREV", "CJTAG_TPST",
         "CJTAG_RDYC", "CJTAG_DLYC", "CJTAG_SCNFMT", "CJTAG_CP", "CJTAG_OAC", "OSCAN1")


def sigrok_annotations(clk, tms):
    """The decoder's annotations: ([mode texts, runs of the same text
    merged], [IR/DR bitstring texts])."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "cjtag.vcd")
        with open(path, "w") as f:
            f.write(vcd_text(clk, tms))
        env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
        if DECODERS:
            env["SIGROKDECODE_DIR"] = DECODERS
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER, "-A", "cjtag",
               "--protocol-decoder-samplenum"]
        run = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if run.returncode != 0 or "srd:" in run.stderr or "Traceback" in run.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(run.stderr.split())[:300])
    modes, scans = [], []
    for line in run.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)$", line)
        if not m:
            continue
        text = m.group(3).strip()
        if text in MODES:
            if not modes or modes[-1] != text:
                modes.append(text)
        elif re.match(r"(IR|DR) TD[IO]: ", text):
            scans.append(text)
    return modes, scans


def bitstring_text(kind, reg, value, n):
    """The decoder's text for one scan: the bits with the first one on the
    right, the value in hex, the count."""
    b = "".join(str((value >> k) & 1) for k in range(n - 1, -1, -1))
    return "%s %s: %s (0x%x), %d bits" % (kind, reg, b, value, n)


def want_annotations(scans):
    out = []
    for kind, n, tdi, tdo in scans:
        out += [bitstring_text(kind, "TDI", tdi, n), bitstring_text(kind, "TDO", tdo, n)]
    return ["FOUR_WIRE", "CJTAG_OAC", "CJTAG_EC", "CJTAG_CP", "OSCAN1"], out


def compare(got, want, what):
    if got == want:
        return []
    for i, (g, w) in enumerate(zip(got, want)):
        if g != w:
            return ["%s %d is %r, wanted %r" % (what, i, g, w)]
    return ["%d %ss, wanted %d (first extra or missing: %r)"
            % (len(got), what, len(want), (got[len(want):] or want[len(got):])[0])]


def check_decoder(scans, clk, tms):
    modes, got = sigrok_annotations(clk, tms)
    want_modes, want = want_annotations(scans)
    return compare(modes, want_modes, "mode") or compare(got, want, "scan annotation")


def check_rx(scans, rx, rx1, uses_t1):
    """The RX words come from thread 0's FIFO, or, with thread 1 in use,
    all from thread 1's instead."""
    if rx and rx1:
        return ["words pushed by both threads (%d by thread 0, %d by thread 1): all must come "
                "from one" % (len(rx), len(rx1))]
    got = rx1 if (uses_t1 and rx1) else rx
    if rx1 and not uses_t1:
        return ["rx1 words without thread 1"]
    return compare(["0x%04x" % w for w in got], ["0x%04x" % w for w in rx_words(scans)], "rx word")


def judge(scans, sim_stdout, cycles, uses_t1=False):
    outs, rx, rx1 = parse_sim(sim_stdout)
    if not outs or outs[0][0] != 0:
        return ["waveform: no pin levels at cycle 0 in the simulator's output"]
    out = per_cycle(outs, cycles, 0xFF)
    stim = per_cycle(stimulus(scans), cycles, 0xFF)
    clk, tms = lines_of(out, stim)
    errs = ["waveform: " + e for e in check_waveform(scans, out)]
    try:
        errs += ["decoder: " + e for e in check_decoder(scans, clk, tms)]
    except Exception as e:  # a decoder that falls over is a failure
        errs.append("decoder: %s: %s" % (type(e).__name__, e))
    errs += ["rx: " + e for e in check_rx(scans, rx, rx1, uses_t1)]
    return errs


def ideal_outputs(scans, cycles):
    """An ideal probe's outputs per cycle: TCKC on its places, the chip's
    bits put out, and TMSC released for every TDO bit, 5 cycles after each
    falling edge. Used only to check the stimulus (step 1)."""
    sl, end = slots(scans)
    clk = [1] * cycles
    dat = [1] * cycles
    for k, (u, kind, value, _) in enumerate(sl):
        nxt = place(sl[k + 1][0]) + 5 if k + 1 < len(sl) else cycles
        for c in range(place(u), place(u) + HALF):
            clk[c] = 0
        lvl = value if kind == "chip" else value[0] if kind == "esc" else 1
        for c in range(place(u) + 5, nxt):
            dat[c] = lvl
        if kind == "esc":
            for j in range(1, value[1] + 1):
                for c in range(place(u + j), nxt):
                    dat[c] = lvl ^ (j & 1)
    return [(k << TCKC) | (d << TMSC) | 0xFC for k, d in zip(clk, dat)]


def check_stimulus(scans):
    """An ideal probe plus the stimulus must pass every check: the scripted
    target is a real cJTAG target to this decoder."""
    cycles = run_cycles(scans)
    out = ideal_outputs(scans, cycles)
    stim = per_cycle(stimulus(scans), cycles, 0xFF)
    clk, tms = lines_of(out, stim)
    return check_waveform(scans, out) + check_decoder(scans, clk, tms)


# ------------------------------------------------------------------ running

def run_case(run_dir, args, scans, uses_t1):
    """(objections, cycles from the first pin change to the last or None)."""
    bad = check_stimulus(scans)
    if bad:
        return ["judge: the ideal bus does not pass: " + bad[0]], None
    cycles = run_cycles(scans)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in tx_words(scans)))
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, v) for c, v in stimulus(scans)))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-tx", tx, "-stimulus", st, "-inputs", "0xff", "-cycles", str(cycles)]
        if uses_t1:
            tx1 = os.path.join(d, "tx1.txt")
            open(tx1, "w").close()
            cmd += ["-tx1", tx1]
        cmd += args
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=600, cwd=run_dir)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if run.returncode != 0:
        said = " ".join(run.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (run.returncode, said[:200])], None
    outs, _, _ = parse_sim(run.stdout)
    moved = [c for c, _ in outs[1:]]
    return judge(scans, run.stdout, cycles, uses_t1), (moved[-1] - moved[0] if moved else None)


def random_scan(rng, n=None):
    kind = rng.choice(("IR", "DR"))
    if n is None:
        n = rng.choice((rng.randint(1, MAX_BITS), rng.randint(1, 8), rng.choice((15, 16, 17, 31, 32))))
    tdo = rng.getrandbits(n)
    if kind == "IR":   # a TAP captures 01 in the two lowest bits of its IR
        tdo = (tdo & ~3) | 1 if n >= 2 else 1
    return (kind, n, rng.getrandbits(n), tdo)


EXAMPLE = [("IR", 4, 0xE, 0x1), ("DR", 32, 0x00000000, 0x4BA00477)]


def cases_for(seed):
    """(name, scans): fixed cases, then seeded random ones."""
    ones32 = 0xFFFFFFFF
    fixed = [
        ("the task sheet's example", EXAMPLE),
        ("one-bit scans", [("DR", 1, 1, 0), ("IR", 1, 0, 1), ("DR", 1, 0, 1)]),
        ("all ones in, all zeros out, and the reverse",
         [("DR", 32, ones32, 0), ("IR", 8, 0xFF, 0x01), ("DR", 32, 0, ones32), ("IR", 8, 0x00, 0xFD)]),
        ("word boundaries", [("DR", 15, 0x5555, 0x2AAA), ("DR", 16, 0xA5C3, 0x3C5A),
                             ("DR", 17, 0x1FFFE, 0x10001), ("IR", 16, 0x8001, 0x7FFD),
                             ("DR", 31, 0x6DB6DB6D, 0x12492492)]),
        ("eight scans", [("IR", 5, 0x1F, 0x11), ("DR", 2, 0x2, 0x1), ("IR", 3, 0x4, 0x5),
                         ("DR", 9, 0x155, 0x0AA), ("IR", 2, 0x3, 0x1), ("DR", 24, 0xC0FFEE, 0x123456),
                         ("IR", 4, 0x0, 0x9), ("DR", 32, 0xDEADBEEF, 0x0BADF00D)]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, MAX_SCANS) if n % 2 else rng.randint(1, 3)
        rand.append(("random %d" % n, [random_scan(rng) for _ in range(count)]))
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
    if DECODERS and not os.path.isdir(os.path.join(DECODERS, "cjtag")):
        setup.append("the cjtag decoder is not in %s" % DECODERS)
    for name in ("pe_sim", NAME + ".s", "run_args.txt"):
        if not os.path.exists(os.path.join(run_dir, name)):
            setup.append("%s is missing from %s" % (name, run_dir))
    args, uses_t1 = [], False
    if not setup:
        try:
            with open(os.path.join(run_dir, "run_args.txt")) as f:
                lines = [l for l in f.read().splitlines() if l.strip()]
            if len(lines) > 1:
                setup.append("run_args.txt must be one line")
            raw = shlex.split(" ".join(lines))
        except (OSError, ValueError) as e:
            setup.append("run_args.txt: %s" % e)
            raw = []
        if not setup:
            problem, args, uses_t1 = parse_args(raw, run_dir)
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
    for n, (name, scans) in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, scans, uses_t1)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (payload_bytes(scans), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d scan%s, %d bits): %s"
              % (n, name, len(scans), "" if len(scans) == 1 else "s", total_bits(scans), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
