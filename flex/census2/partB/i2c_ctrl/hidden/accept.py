#!/usr/bin/env python3
"""Hidden acceptance test for the blind I2C controller firmware (decoder `i2c`,
sigrok-cli 0.7.2's packaged decoders).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (i2c_ctrl.s, run_args.txt) and pe_sim, which may be
a wrapper script: it is always invoked as RUN_DIR/pe_sim.

The chip is an I2C controller at 10 MHz (one cycle = 100 ns), Standard-mode
timing on a fixed grid of 104 cycles a clock. P0 is SDA and P1 is SCL, both
open-drain. A scripted target (given to the simulator as -stimulus; it cannot
react) acknowledges or not, sends the bytes of reads, stretches SCL after
acknowledged bytes, and in some runs holds SCL low long enough for the
controller to time out. The task sheet fixes where every edge belongs, so the
script lines up.

For each case (a list of transactions, with what the target does in each) the
test
  1. builds the TX words the task sheet defines and the target's stimulus, and
     first requires an ideal controller's capture of the whole bus (its own,
     built from the same plan) to pass every check below and to decode, by
     sigrok's I2C decoder, to exactly the wanted conditions and bytes, so the
     input is a real instance of the protocol;
  2. runs RUN_DIR/pe_sim on RUN_DIR/i2c_ctrl.s with those words and stimulus;
  3. works out each line's level in every cycle: the wired-AND of the chip's
     open-drain output and the target's;
  4. checks the waveform directly: every edge of the chip's SCL and every
     START, repeated START and STOP edge of its SDA on its place (+-2 cycles,
     +-8 after a stretch), SCL low and high times, the START, STOP and bus-free
     times, SDA changing only where the sheet allows, the bit the chip drives in
     every clock it owns, SDA released in every clock the target owns, and,
     after a timeout, the time the controller gave up;
  5. writes both lines as a VCD at 10 MHz (one sample per cycle) and has
     sigrok-cli's I2C decoder read it: its annotations (all but single bits)
     must be exactly the wanted ones, in order, nothing extra;
  6. requires the "rx" words to be the read bytes and status words, in order,
     nothing extra.

Prints one line per case, then for the last passing case
    RATE bytes=<payload bytes> cycles=<cycles from first to last pin change>
and a last line ACCEPT PASS or ACCEPT FAIL. Exit status 0 only on a full pass.
Python standard library and sigrok-cli only."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

# The decoder is sigrok-cli 0.7.2's own packaged `i2c` (the repository's
# chip-level tests use the packaged decoders for I2C). I2C_CTRL_DECODERS, if
# set, names another decoder folder; otherwise SIGROKDECODE_DIR is left unset.
DECODERS = os.environ.get("I2C_CTRL_DECODERS")
PACKAGED = "/usr/share/libsigrokdecode/decoders"

NAME = "i2c_ctrl"
CLOCK_HZ = 10_000_000      # one cycle = 100 ns
PERIOD = 104               # cycles from one SCL fall to the next (96.15 kHz)
LOW = 56                   # SCL fall to SCL release
HIGH = 48                  # SCL rise to SCL fall
HD_STA = 48                # START's SDA fall to the first SCL fall
SU_STO = 48                # SCL rise to STOP's SDA rise
SU_STA = 56                # SCL rise to repeated START's SDA fall
BUF = 104                  # STOP's SDA rise to the next START's SDA fall
S0 = 1000                  # place of the first START's SDA fall
TOL = 2                    # edge window before any stretch in the run
TOL_ST = 8                 # edge window after a stretch
DAT_MIN, DAT_MAX = 3, 34   # SDA may change from 3 to 34 cycles after SCL falls
TGT = 10                   # the target changes SDA (and starts a stretch) this long after a fall's place
STRETCH_MIN = 20           # a stretch ends at least this long after the release's place
STRETCH_MAX = 240_000      # an ordinary stretch is at most 24 ms, well short of the timeout
TO_MIN, TO_MAX = 250_000, 350_000   # SMBus tTIMEOUT: 25 ms to 35 ms
TO_HOLD = 352_000          # a timed-out stretch ends at least this long after the release's place
END_MARGIN = 2000
# Standard-mode minimums (UM10204 table 10), in cycles, checked on the lines.
T_LOW, T_HIGH, T_HD_STA, T_SU_STA, T_SU_STO, T_BUF = 47, 40, 40, 47, 40, 47

SDA, SCL = 0, 1            # P0, P1
REQUIRED_MODES = {0: "od", 1: "od"}
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")

DONE, ADDR_NACK, DATA_NACK, TIMEOUT = 0x0100, 0x0200, 0x0300, 0x0400


# ------------------------------------------------------------ transactions
#
# A transaction is a dict:
#   addr     7-bit address (0x08 to 0x77)
#   read     True for a read
#   data     the bytes written, or the bytes the target returns (1 to 15)
#   restart  True: no STOP, a repeated START into the next transaction
#   nack     None, or the byte the target does not acknowledge: 0 the address
#            byte, k (1..n) the k-th data byte of a write
#   stretch  {boundary q: cycles}: the target holds SCL low after byte q's
#            acknowledge (q = 0 the address byte), the stretch ending that many
#            cycles after the controller's release's place
#   timeout  None, or a boundary q at which the target holds SCL until the
#            controller gives up (then [tlen] cycles after the release's place)

def T(addr, read, data, restart=False, nack=None, stretch=None, timeout=None, tlen=TO_HOLD + 500):
    return dict(addr=addr, read=read, data=list(data), restart=restart, nack=nack,
                stretch=dict(stretch or {}), timeout=timeout, tlen=tlen)


def ack_boundaries(t):
    """The boundaries q after which an acknowledged 9th clock is followed by
    another clock or the ending: where the target may stretch."""
    n = len(t["data"])
    if t["nack"] is not None:
        return list(range(0, t["nack"]))
    return list(range(0, n + 1)) if not t["read"] else list(range(0, n))


def valid(trans):
    for i, t in enumerate(trans):
        n = len(t["data"])
        assert 0x08 <= t["addr"] <= 0x77 and 1 <= n <= 15
        assert t["nack"] is None or (t["nack"] == 0 if t["read"] else 0 <= t["nack"] <= n)
        ok = ack_boundaries(t)
        assert all(q in ok for q in t["stretch"]) and all(STRETCH_MIN <= L <= STRETCH_MAX
                                                         for L in t["stretch"].values())
        assert t["timeout"] is None or (t["timeout"] in ok and t["tlen"] >= TO_HOLD)
    assert not trans[-1]["restart"]
    assert sum(t["timeout"] is not None for t in trans) <= 1


def clocks_of(t):
    """[(owner, bit)] for every clock the transaction makes, and how it ends:
    'stop', 'sr' or 'timeout' (a STOP after the timeout), and the boundary
    of the timeout. owner is 'c' (the controller drives SDA) or 't'."""
    n = len(t["data"])
    out = []
    wire = (t["addr"] << 1) | int(t["read"])
    out += [("c", (wire >> (7 - k)) & 1) for k in range(8)]
    out += [("t", 1 if t["nack"] == 0 else 0)]
    if t["nack"] == 0:
        return out, "stop", None
    if t["timeout"] == 0:
        return out, "timeout", 0
    for q in range(1, n + 1):
        b = t["data"][q - 1]
        if t["read"]:
            out += [("t", (b >> (7 - k)) & 1) for k in range(8)]
            out += [("c", 1 if q == n else 0)]
        else:
            out += [("c", (b >> (7 - k)) & 1) for k in range(8)]
            out += [("t", 1 if t["nack"] == q else 0)]
            if t["nack"] == q:
                return out, "stop", None
        if t["timeout"] == q:
            return out, "timeout", q
    return out, ("sr" if t["restart"] else "stop"), None


# ---------------------------------------------------------------- the plan

class Plan:
    """Where everything belongs, and the target's side of the pins."""

    def __init__(self, trans):
        valid(trans)
        self.trans = trans
        self.phases = []      # SCL low phases, see below
        self.sda_edges = []   # (kind 'START'|'Sr'|'STOP', direction 0 fall / 1 rise, place, window, tx index)
        self.tgt_sda = []     # (from, to, level) target SDA drive intervals (level 0 only matters)
        self.tgt_scl = []     # (from, to) target holds SCL low
        self.ends = []        # how each transaction ends: 'stop', 'sr', 'timeout'
        stretched = False
        S = S0
        for i, t in enumerate(trans):
            if i == 0 or self.ends[-1] != "sr":
                # (after an Sr, this transaction's START edge is that Sr, listed below)
                self.sda_edges.append(("START", 0, S, TOL_ST if stretched else TOL, i))
            clocks, end, tq = clocks_of(t)
            F = S + HD_STA
            m = len(clocks)
            mine = []
            for j in range(m + 1):
                w = TOL_ST if stretched else TOL
                r = F + LOW
                q = j // 9 - 1 if j % 9 == 0 and j > 0 else None
                ph = dict(tx=i, j=j, F=F, wF=w, r=r, wr=w, stretch=None, timeout=False,
                          need=None, owner=None, bit=None, end=None)
                if j < m:
                    owner, b = clocks[j]
                    ph["owner"], ph["bit"] = owner, b
                    ph["need"] = b if owner == "c" else 1
                else:
                    ph["need"] = {"stop": 0, "sr": 1, "timeout": None}[end]
                    ph["end"] = end
                L = 0
                if end == "timeout" and j == m:
                    L = t["tlen"]
                    ph["timeout"] = True
                elif q is not None and q in t["stretch"]:
                    L = t["stretch"][q]
                if L:
                    ph["stretch"] = r + L
                    self.tgt_scl.append((F + TGT, r + L))
                    stretched = True
                ph["rise"] = r + L
                self.phases.append(ph)
                mine.append(ph)
                F = ph["rise"] + HIGH
            # The target's SDA: in each clock it owns, from TGT after that
            # clock's fall's place to TGT after the next fall's place.
            for k, p in enumerate(mine[:-1]):
                if p["owner"] == "t" and p["bit"] == 0:
                    self.tgt_sda.append((p["F"] + TGT, mine[k + 1]["F"] + TGT))
            last = mine[-1]
            w = TOL_ST if stretched else TOL
            if end == "sr":
                S = last["rise"] + SU_STA
                self.sda_edges.append(("Sr", 0, S, w, i + 1))
            else:
                self.sda_edges.append(("STOP", 1, last["rise"] + SU_STO, w, i))
                S = last["rise"] + SU_STO + BUF
            self.ends.append(end)
        self.cycles = self.sda_edges[-1][2] + END_MARGIN

    def stimulus(self):
        """[(cycle, levels)]: bit 0 the target's SDA, bit 1 its SCL, 1 where it
        does not pull low; P2 to P7 read 1."""
        ev = []
        for a, b in self.tgt_sda:
            ev.append((a, SDA, -1))
            ev.append((b, SDA, +1))
        for a, b in self.tgt_scl:
            ev.append((a, SCL, -1))
            ev.append((b, SCL, +1))
        ev.sort()
        low = {SDA: 0, SCL: 0}
        out, cur = [(0, 0xFF)], 0xFF
        i = 0
        while i < len(ev):
            c = ev[i][0]
            while i < len(ev) and ev[i][0] == c:
                low[ev[i][1]] += ev[i][2] * -1
                i += 1
            v = 0xFF
            for p in (SDA, SCL):
                if low[p] > 0:
                    v &= ~(1 << p)
            if v != cur:
                out.append((c, v))
                cur = v
        return out


# ------------------------------------------------------- the host interface

def header(t):
    """bits 6..0 address, bit 7 read, bits 11..8 n, bit 12 repeated START follows."""
    return t["addr"] | (int(t["read"]) << 7) | (len(t["data"]) << 8) | (int(t["restart"]) << 12)


def tx_words(trans):
    words = []
    for t in trans:
        words.append(header(t))
        if not t["read"]:
            words += list(t["data"])
    return words


def rx_words(trans):
    out = []
    for t in trans:
        clocks, end, tq = clocks_of(t)
        if t["read"] and t["nack"] is None:
            k = len(t["data"]) if end != "timeout" else tq
            out += list(t["data"][:k])
        if end == "timeout":
            out.append(TIMEOUT)
        elif t["nack"] == 0:
            out.append(ADDR_NACK)
        elif t["nack"] is not None:
            out.append(DATA_NACK)
        else:
            out.append(DONE)
    return out


def payload_bytes(trans):
    """Bytes that crossed the bus: each address byte and each data byte clocked."""
    return sum(len(clocks_of(t)[0]) // 9 for t in trans)


def want_annotations(trans):
    plan_ends = Plan(trans).ends
    out = []
    for i, t in enumerate(trans):
        clocks, end, tq = clocks_of(t)
        out.append("Start repeat" if i and plan_ends[i - 1] == "sr" else "Start")
        out.append("Read" if t["read"] else "Write")
        out.append("Address %s: %02X" % ("read" if t["read"] else "write", t["addr"]))
        out.append("NACK" if t["nack"] == 0 else "ACK")
        nbytes = len(clocks) // 9 - 1
        for q in range(1, nbytes + 1):
            b = t["data"][q - 1]
            out.append("Data %s: %02X" % ("read" if t["read"] else "write", b))
            ack = clocks[9 * q + 8][1]
            out.append("NACK" if ack else "ACK")
        if end != "sr":
            out.append("Stop")
    return out


# -------------------------------------------------------- run_args.txt

def flag_name(arg):
    if not arg.startswith("-"):
        return None
    name = arg.lstrip("-")
    hits = [name] if name in SIM_FLAGS else [f for f in SIM_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def args_problem(args):
    i = 0
    while i < len(args):
        name = flag_name(args[i])
        if name in ("tx", "cycles", "stimulus", "inputs"):
            return "run_args.txt must not give -%s: the test does" % name
        if name not in ("config", "mode"):
            return "run_args.txt may hold only -config and -mode flags, not %r" % args[i]
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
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
        return "pin modes must be P0 od (SDA) and P1 od (SCL); got " + ", ".join(bad)
    return None


# ------------------------------------------------- from pe_sim to the wire

def parse_sim(stdout):
    outs, rx = [], []
    for line in stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            outs.append((int(part[1]), int(part[2], 16)))
        elif len(part) == 3 and part[0] == "rx":
            rx.append((int(part[1]), int(part[2])))
    return outs, rx


def per_cycle(changes, cycles, initial, pin):
    vals = bytearray(cycles)
    cur, i = (initial >> pin) & 1, 0
    changes = sorted(changes)
    for c in range(cycles):
        while i < len(changes) and changes[i][0] <= c:
            cur = (changes[i][1] >> pin) & 1
            i += 1
        vals[c] = cur
    return vals


def edges(v):
    """[(cycle, new level)] where v changes."""
    return [(c, v[c]) for c in range(1, len(v)) if v[c] != v[c - 1]]


# ------------------------------------------------------------- the checks

def check_waveform(plan, osda, oscl, tsda, tscl, rx):
    """The task sheet's limits. osda/oscl: the chip's outputs per cycle;
    tsda/tscl: the target's. Returns the objections (the first few)."""
    errs = []
    n = len(osda)
    sda = bytes(a & b for a, b in zip(osda, tsda))
    scl = bytes(a & b for a, b in zip(oscl, tscl))
    if osda[0] != 1 or oscl[0] != 1:
        return ["the chip's outputs are not released at cycle 0"]

    # 1. The chip's SCL output: exactly one fall and one release per phase.
    ce = edges(oscl)
    want = []
    for p in plan.phases:
        want.append((0, p["F"], p["wF"], p))
        want.append((1, p["r"], p["wr"], p))
    if len(ce) != len(want):
        errs.append("the chip's SCL output has %d edges, wanted %d" % (len(ce), len(want)))
    for (c, lv), (d, place, w, p) in zip(ce, want):
        if lv != d or abs(c - place) > w:
            errs.append("SCL %s of transaction %d, clock %d is at cycle %d, place %d (+-%d)"
                        % ("release" if d else "fall", p["tx"], p["j"], c, place, w))
            return errs
    if errs:
        return errs
    for k, p in enumerate(plan.phases):
        p["Fa"] = ce[2 * k][0]
        p["ra"] = ce[2 * k + 1][0]
        # the line rises when both have let go
        p["Ra"] = max(p["ra"], p["stretch"] or 0)
        if scl[p["Ra"]] != 1 or scl[p["Ra"] - 1] != 0:
            errs.append("SCL line does not rise at cycle %d (transaction %d, clock %d)"
                        % (p["Ra"], p["tx"], p["j"]))
            return errs
    # every line fall of SCL is the chip's (the target only holds it after a fall)
    lf = [c for c, lv in edges(scl) if lv == 0]
    if lf != [p["Fa"] for p in plan.phases]:
        errs.append("SCL line falls where the chip's SCL output does not")
        return errs

    # 2. SCL low and high times.
    for k, p in enumerate(plan.phases):
        if p["Ra"] - p["Fa"] < T_LOW:
            errs.append("SCL low for %d cycles at cycle %d (at least %d)" % (p["Ra"] - p["Fa"], p["Fa"], T_LOW))
            return errs
        if k + 1 < len(plan.phases) and plan.phases[k + 1]["tx"] == p["tx"]:
            hi = plan.phases[k + 1]["Fa"] - p["Ra"]
            if hi < T_HIGH:
                errs.append("SCL high for %d cycles at cycle %d (at least %d)" % (hi, p["Ra"], T_HIGH))
                return errs

    # 3. The chip's SDA output: every change is a START, Sr or STOP edge on its
    #    place while SCL is high, or inside a low phase's window, or the one
    #    fall a timed-out phase allows.
    sde = edges(osda)
    queue = list(plan.sda_edges)
    found = {}
    phase_at = sorted(plan.phases, key=lambda p: p["Fa"])
    timeout_fall = {}
    pi = 0
    for c, lv in sde:
        while pi + 1 < len(phase_at) and phase_at[pi + 1]["Fa"] <= c:
            pi += 1
        p = phase_at[pi] if phase_at[pi]["Fa"] <= c else None
        in_low = p is not None and p["Fa"] < c <= p["Ra"]
        if in_low and p["Fa"] + DAT_MIN <= c <= p["Fa"] + DAT_MAX:
            continue
        if in_low and p["timeout"] and lv == 0 and id(p) not in timeout_fall and \
                p["ra"] + TO_MIN <= c <= p["ra"] + TO_MAX:
            timeout_fall[id(p)] = c
            continue
        if queue and not in_low:
            kind, d, place, w, i = queue[0]
            if lv == d and abs(c - place) <= w and scl[c] == 1 and scl[c - 1] == 1:
                found[(kind, i)] = c
                queue.pop(0)
                continue
        if in_low:
            errs.append("the chip's SDA output changes at cycle %d, %d cycles after SCL fell at %d "
                        "(transaction %d, clock %d; allowed %d to %d)"
                        % (c, c - p["Fa"], p["Fa"], p["tx"], p["j"], DAT_MIN, DAT_MAX))
        elif queue:
            kind, d, place, w, i = queue[0]
            errs.append("the chip's SDA output %s at cycle %d while SCL is high; next wanted: the %s "
                        "%s at %d (+-%d)" % ("rises" if lv else "falls", c, kind,
                                             "rise" if d else "fall", place, w))
        else:
            errs.append("the chip's SDA output changes at cycle %d, after the last STOP" % c)
        return errs
    if queue:
        kind, d, place, w, i = queue[0]
        errs.append("no %s %s of SDA near cycle %d" % (kind, "rise" if d else "fall", place))
        return errs

    # 4. What SDA holds in each low phase, at the rising edge.
    for p in plan.phases:
        if p["timeout"]:
            if id(p) not in timeout_fall and osda[p["ra"] + TO_MIN - 1] != 0:
                errs.append("after the timeout (transaction %d) the chip does not pull SDA low "
                            "between %d and %d cycles after its SCL release" % (p["tx"], TO_MIN, TO_MAX))
                return errs
            if osda[p["Ra"]] != 0:
                errs.append("SDA not held low when SCL rises after the timeout (cycle %d)" % p["Ra"])
                return errs
            continue
        got = osda[p["Ra"]]
        if got != p["need"]:
            what = ("clock %d (%s)" % (p["j"], "the chip's bit" if p["owner"] == "c" else
                                       "the target's: SDA must be released")) if p["owner"] else \
                "the ending (%s)" % p["end"]
            errs.append("transaction %d, %s: the chip's SDA output is %d when SCL rises at cycle %d, wanted %d"
                        % (p["tx"], what, got, p["Ra"], p["need"]))
            return errs

    # 5. START, repeated START, STOP and bus-free times, on the lines.
    stops = []
    for (kind, i), c in sorted(found.items(), key=lambda kv: kv[1]):
        if kind in ("START", "Sr"):
            first = next(p for p in plan.phases if p["tx"] == i and p["j"] == 0)
            if first["Fa"] - c < T_HD_STA:
                errs.append("%s at cycle %d: SCL falls %d cycles later (at least %d)"
                            % (kind, c, first["Fa"] - c, T_HD_STA))
            if kind == "Sr":
                last = [p for p in plan.phases if p["tx"] == i - 1][-1]
                if c - last["Ra"] < T_SU_STA:
                    errs.append("repeated START at cycle %d: %d cycles after SCL rose (at least %d)"
                                % (c, c - last["Ra"], T_SU_STA))
            if kind == "START" and stops and c - stops[-1] < T_BUF:
                errs.append("START at cycle %d: bus free for %d cycles (at least %d)"
                            % (c, c - stops[-1], T_BUF))
        else:
            last = [p for p in plan.phases if p["tx"] == i][-1]
            if c - last["Ra"] < T_SU_STO:
                errs.append("STOP at cycle %d: %d cycles after SCL rose (at least %d)"
                            % (c, c - last["Ra"], T_SU_STO))
            stops.append(c)
        if errs:
            return errs

    # 6. Released at the end.
    if osda[-1] != 1 or oscl[-1] != 1:
        errs.append("the chip does not leave both lines released at the end of the run")
        return errs

    # 7. The timeout: the word pushed between TO_MIN and TO_MAX after the
    #    chip let SCL go.
    for p in plan.phases:
        if p["timeout"]:
            pushed = [c for c, w in rx if w == TIMEOUT]
            if not pushed or not p["ra"] + TO_MIN <= pushed[0] <= p["ra"] + TO_MAX:
                errs.append("the timeout word is not pushed between %d and %d cycles after the chip "
                            "released SCL at cycle %d (pushed: %s)"
                            % (TO_MIN, TO_MAX, p["ra"], pushed[0] if pushed else "never"))
                return errs
    return errs


def vcd_text(scl, sda):
    out = ["$timescale %d ns $end" % (1_000_000_000 // CLOCK_HZ),
           "$scope module i2c $end",
           "$var wire 1 ! SCL $end",
           "$var wire 1 \" SDA $end",
           "$upscope $end",
           "$enddefinitions $end"]
    pc = pd = None
    for c in range(len(scl)):
        a, b = scl[c], sda[c]
        if a != pc or b != pd:
            out.append("#%d" % c)
            if a != pc:
                out.append("%d!" % a)
            if b != pd:
                out.append("%d\"" % b)
            pc, pd = a, b
    out.append("#%d" % len(scl))
    return "\n".join(out) + "\n"


def sigrok_annotations(scl, sda):
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "i2c.vcd")
        with open(path, "w") as f:
            f.write(vcd_text(scl, sda))
        env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
        env.pop("SIGROKDECODE_DIR", None)
        if DECODERS:
            env["SIGROKDECODE_DIR"] = DECODERS
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", "i2c:scl=SCL:sda=SDA", "-A", "i2c"]
        run = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if run.returncode != 0 or "srd:" in run.stderr or "Traceback" in run.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(run.stderr.split())[:200])
    out = []
    for line in run.stdout.splitlines():
        m = re.match(r"i2c-1: (.*)$", line)
        if m and m.group(1).strip() not in ("0", "1"):
            out.append(m.group(1).strip())
    return out


def compare(got, want, what):
    if got == want:
        return []
    for i, (g, w) in enumerate(zip(got, want)):
        if g != w:
            return ["%s %d is %r, wanted %r" % (what, i, g, w)]
    return ["%d %ss, wanted %d (first extra or missing: %r)"
            % (len(got), what, len(want), (got[len(want):] or want[len(got):])[0])]


def check_decoder(trans, scl, sda):
    return compare(sigrok_annotations(scl, sda), want_annotations(trans), "annotation")


def check_rx(trans, rx):
    return compare(["0x%04x" % w for _, w in rx], ["0x%04x" % w for w in rx_words(trans)], "rx word")


def target_lines(plan, cycles):
    stim = plan.stimulus()
    return per_cycle(stim, cycles, 0xFF, SDA), per_cycle(stim, cycles, 0xFF, SCL)


def judge(trans, plan, outs, rx):
    cycles = plan.cycles
    if not outs or outs[0][0] != 0:
        return ["waveform: no pin levels at cycle 0 in the simulator's output"]
    osda = per_cycle(outs, cycles, 0xFF, SDA)
    oscl = per_cycle(outs, cycles, 0xFF, SCL)
    tsda, tscl = target_lines(plan, cycles)
    errs = ["waveform: " + e for e in check_waveform(plan, osda, oscl, tsda, tscl, rx)]
    sda = bytes(a & b for a, b in zip(osda, tsda))
    scl = bytes(a & b for a, b in zip(oscl, tscl))
    try:
        errs += ["decoder: " + e for e in check_decoder(trans, scl, sda)]
    except Exception as e:
        errs.append("decoder: %s: %s" % (type(e).__name__, e))
    errs += ["rx: " + e for e in check_rx(trans, rx)]
    return errs


def ideal_outputs(plan):
    """An ideal controller's outputs as pin-change lists: every SCL edge on its
    place, SDA set TGT cycles after each fall's place, START/Sr/STOP on their
    places, the timeout fall and word 300000 cycles after the release. Used
    only to check the plan and the stimulus (step 1)."""
    ch = {}
    osda = bytearray([1]) * plan.cycles
    oscl = bytearray([1]) * plan.cycles
    for p in plan.phases:
        for c in range(p["F"], p["r"]):
            oscl[c] = 0
    level = 1
    marks = []
    for p in plan.phases:
        if p["need"] is not None:
            marks.append((p["F"] + TGT, p["need"]))
        if p["timeout"]:
            marks.append((p["r"] + 300_000, 0))
    for kind, d, place, w, i in plan.sda_edges:
        marks.append((place, d))
    marks.sort()
    cur, k = 1, 0
    for c in range(plan.cycles):
        while k < len(marks) and marks[k][0] <= c:
            cur = marks[k][1]
            k += 1
        osda[c] = cur
    outs = []
    last = None
    for c in range(plan.cycles):
        v = 0xFC | osda[c] | (oscl[c] << 1)
        if v != last:
            outs.append((c, v))
            last = v
    rx, n = [], 0
    words = rx_words(plan.trans)
    for p in plan.phases:
        if p["timeout"]:
            idx = words.index(TIMEOUT)
            rx = [(1, w) for w in words[:idx]] + [(p["r"] + 300_000, TIMEOUT)] + \
                 [(plan.cycles - 1, w) for w in words[idx + 1:]]
    if not rx:
        rx = [(1, w) for w in words]
    return outs, rx


def check_plan(trans, plan):
    outs, rx = ideal_outputs(plan)
    return judge(trans, plan, outs, rx)


# ------------------------------------------------------------------ running

def run_case(run_dir, args, trans):
    plan = Plan(trans)
    bad = check_plan(trans, plan)
    if bad:
        return ["judge: the ideal bus does not pass: " + bad[0]], None
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in tx_words(trans)))
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, v) for c, v in plan.stimulus()))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-tx", tx, "-stimulus", st, "-cycles", str(plan.cycles)] + args
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if run.returncode != 0:
        said = " ".join(run.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (run.returncode, said[:200])], None
    outs, rx = parse_sim(run.stdout)
    moved = [c for c, _ in outs[1:]]
    plan = Plan(trans)
    return judge(trans, plan, outs, rx), (moved[-1] - moved[0] if moved else None)


def random_trans(rng, allow_timeout):
    read = rng.random() < 0.5
    n = rng.choice([1, 1, 2, 2, 3, 4, rng.randint(1, 15)])
    t = T(rng.randint(0x08, 0x77), read, [rng.randrange(256) for _ in range(n)],
          restart=rng.random() < 0.35)
    r = rng.random()
    if r < 0.08:
        t["nack"] = 0
    elif r < 0.16 and not read:
        t["nack"] = rng.randint(1, n)
    for q in ack_boundaries(t):
        if rng.random() < 0.2:
            t["stretch"][q] = rng.choice([rng.randint(STRETCH_MIN, 200), rng.randint(200, 5000),
                                          rng.randint(STRETCH_MIN, 3000),
                                          rng.randint(100_000, 240_000) if rng.random() < 0.15 else 600])
    if allow_timeout and ack_boundaries(t):
        q = rng.choice(ack_boundaries(t))
        t["timeout"] = q
        t["tlen"] = rng.randint(TO_HOLD, TO_HOLD + 3000)
        t["stretch"] = {k: v for k, v in t["stretch"].items() if k < q}
    return t


def cases_for(seed):
    fixed = [
        ("the task sheet's example",
         [T(0x6B, True, [0x9E], restart=True), T(0x6B, False, [0x17, 0xC4], stretch={1: 30})]),
        ("a plain write", [T(0x2C, False, [0x61, 0xF3, 0x08])]),
        ("all zeros and all ones", [T(0x08, False, [0x00, 0xFF]), T(0x77, True, [0xFF, 0x00]),
                                    T(0x55, False, [0x80, 0x01], restart=True), T(0x2A, True, [0x7F])]),
        ("not acknowledged", [T(0x21, False, [1, 2, 3]), T(0x22, True, [9], nack=0),
                              T(0x23, False, [0x11, 0x22, 0x33, 0x44], nack=2),
                              T(0x24, False, [0x99], nack=1, restart=True), T(0x25, False, [0x5A], restart=True),
                              T(0x25, True, [0xC3])]),
        ("stretches everywhere", [T(0x46, False, [0x10, 0x20], restart=True, stretch={0: 20, 1: 777, 2: 3000}),
                                  T(0x46, True, [0x31, 0x32, 0x33], stretch={0: 150_000, 1: 21, 2: 4999}),
                                  T(0x51, False, [0xEE], stretch={1: 240_000})]),
        ("fifteen bytes each way", [T(0x68, False, list(range(0xF0, 0xFF)), restart=True),
                                    T(0x68, True, [(37 * k + 5) & 0xFF for k in range(15)])]),
        ("a timeout in a write", [T(0x40, False, [1, 2, 3, 4], stretch={0: 50}, timeout=2, tlen=TO_HOLD),
                                  T(0x41, True, [0x42, 0x43])]),
        ("a timeout in a read, a repeated START pending",
         [T(0x1F, False, [0x07], restart=True),
          T(0x1F, True, [0x5C, 0x91, 0x0E], restart=True, timeout=1, tlen=TO_HOLD + 2500),
          T(0x1F, False, [0xEF])]),
    ]
    rng = random.Random(seed)
    rand = []
    for k in range(8):
        count = rng.randint(1, 6) if k % 2 else rng.randint(1, 3)
        to_at = rng.randrange(count) if k in (2, 5) else None
        trans = [random_trans(rng, j == to_at) for j in range(count)]
        trans[-1]["restart"] = False
        rand.append(("random %d" % k, trans))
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
    if not os.path.isdir(os.path.join(DECODERS or PACKAGED, "i2c")):
        setup.append("the i2c decoder is not in %s" % (DECODERS or PACKAGED))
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
        problem = args_problem(args)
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
    for n, (name, trans) in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, trans)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (payload_bytes(trans), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d transaction%s, %d byte%s): %s"
              % (n, name, len(trans), "" if len(trans) == 1 else "s",
                 payload_bytes(trans), "" if payload_bytes(trans) == 1 else "s", status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
