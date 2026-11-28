#!/usr/bin/env python3
"""Hidden acceptance test for the blind I2C target firmware (sigrok's packaged `i2c` decoder).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (i2c_target.s, run_args.txt) and pe_sim, which may
be a wrapper script: it is always invoked as RUN_DIR/pe_sim.

The chip is an I2C target with the 7-bit address 0x53, at 400 kHz on a
10 MHz core clock. SDA is P0 (open-drain, required), SCL is P1 (open-drain
or input; the chip never pulls it low). A scripted Fast-mode controller,
given to the simulator as -stimulus, writes to and reads from the chip and
other addresses with the fixed timing of the task sheet.

For each case (a list of transfers) the test
  1. builds the TX words the task sheet defines (the bytes the chip sends
     in its reads) and the controller's stimulus, and first requires that an
     ideal target (this file's own) plus that stimulus passes the waveform
     check and that sigrok's i2c decoder decodes the whole bus to exactly
     the wanted transfers, so the input is a real instance of the protocol;
  2. runs RUN_DIR/pe_sim on RUN_DIR/i2c_target.s with the words and the
     stimulus and the flags of RUN_DIR/run_args.txt;
  3. checks the chip's outputs directly against the sheet's limits: every
     change of its SDA output 3 to 9 cycles after a fall of SCL, its SDA
     output in every clock the bit it must send (0 only for its ACKs and
     the 0 bits of the bytes it sends), released everywhere else, and its
     SCL output (if open-drain) never 0;
  4. works out both lines (wired AND of the chip's outputs and the
     controller's levels), writes them as a VCD at 10 MHz, one sample per
     cycle, and has sigrok-cli's i2c decoder read it: its annotations must
     be exactly the wanted STARTs, repeated STARTs, addresses, data bytes,
     ACKs, NACKs and STOPs, in order, nothing extra;
  5. requires the "rx" words to be the sheet's words for the run, in order,
     nothing extra.

Prints one line per case, then for the last passing case
    RATE bytes=<payload bytes> cycles=<cycles from first to last pin change>
and a last line ACCEPT PASS or ACCEPT FAIL. Exit status 0 only on a full
pass. Python standard library and sigrok-cli only. The decoder is sigrok-cli
0.7.2's packaged one; I2C_TARGET_DECODERS in the environment, if set, names
a decoder folder to use instead (SIGROKDECODE_DIR)."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

DECODERS = os.environ.get("I2C_TARGET_DECODERS")   # None: sigrok-cli's packaged decoders
DECODER = "i2c:scl=SCL:sda=SDA"
ANN = "i2c=start:repeat-start:stop:ack:nack:address-read:address-write:data-read:data-write:warnings"

CLOCK_HZ = 10_000_000       # core clock: one cycle = 100 ns
OWN = 0x53                  # the chip's 7-bit address
FIRST_START = 200           # cycle of the first START's SDA fall
HD_STA = 10                 # START's SDA fall to SCL's fall (1.0 us)
LOW = 15                    # SCL low, cycles (1.5 us)
PERIOD = 25                 # one clock (2.5 us, 400 kHz); high 10 (1.0 us)
CTL_SET = 5                 # the controller changes SDA this long after SCL falls
SU_STO = 7                  # SCL rise to SDA rise of a STOP (0.7 us)
SU_STA = 7                  # SCL rise to SDA fall of a repeated START (0.7 us)
BUF = 30                    # bus free after a STOP (3 us)
TAIL = 200                  # the run ends this long after the last STOP
WIN_FROM, WIN_TO = 3, 9     # the chip's SDA may change from f+3 to f+9
MAX_TRANSFERS = 10
MAX_WRITE, MAX_READ = 8, 8

SDA, SCL = 0, 1             # P0, P1
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")

RX_ADDR_W, RX_ADDR_R, RX_STOP = 0x0100, 0x0101, 0x0200


# ------------------------------------------------------------ the transfers
#
# A transfer is a dict: rw "w" or "r", addr (7 bits), data (the bytes: the
# controller's for a write, the chip's for a read; empty for another
# address, which is NACKed), end "P" (STOP) or "Sr" (repeated START).

def W(addr, data=(), end="P"):
    return {"rw": "w", "addr": addr, "data": list(data), "end": end}


def R(addr, data=(), end="P"):
    return {"rw": "r", "addr": addr, "data": list(data), "end": end}


def valid_case(transfers):
    assert 1 <= len(transfers) <= MAX_TRANSFERS
    assert transfers[-1]["end"] == "P"
    for t in transfers:
        assert 0x08 <= t["addr"] <= 0x77 and t["end"] in ("P", "Sr")
        if t["addr"] != OWN:
            assert not t["data"]
        elif t["rw"] == "w":
            assert len(t["data"]) <= MAX_WRITE
        else:
            assert 1 <= len(t["data"]) <= MAX_READ
        assert all(0 <= b <= 255 for b in t["data"])


def bits8(b):
    return [(b >> k) & 1 for k in range(7, -1, -1)]


def schedule(transfers):
    """The controller's script and what each clock means.

    Returns a dict:
      stim:   [(cycle, sda, scl)] the controller's levels, changes only,
              starting with (0, 1, 1)
      clocks: [dict(fall, rise, chip, ctl, transfer)] one per clock: chip is
              the chip's wanted SDA output in it (0 or 1), ctl the
              controller's level from fall + 5
      falls:  every cycle in which SCL falls, with for each the wanted chip
              output held from fall + 10 to the next fall + 2:
              [(fall, wanted)]
      stops:  cycles of the STOPs' SDA rise
      end:    the run's length in cycles"""
    valid_case(transfers)
    ev = {}          # cycle -> (sda or None, scl or None)

    def at(c, sda=None, scl=None):
        s0, c0 = ev.get(c, (None, None))
        ev[c] = (sda if sda is not None else s0, scl if scl is not None else c0)

    clocks, falls, stops = [], [], []
    S = FIRST_START
    for n, t in enumerate(transfers):
        at(S, sda=0)
        f = S + HD_STA
        own = t["addr"] == OWN
        slots = [(b, 1) for b in bits8((t["addr"] << 1) | (1 if t["rw"] == "r" else 0))]
        slots.append((1, 0 if own else 1))       # (controller, chip) in the address ACK
        if own and t["rw"] == "w":
            for b in t["data"]:
                slots += [(x, 1) for x in bits8(b)] + [(1, 0)]
        elif own:
            for k, b in enumerate(t["data"]):
                last = k == len(t["data"]) - 1
                slots += [(1, x) for x in bits8(b)] + [(1 if last else 0, 1)]
        for ctl, chip in slots:
            at(f, scl=0)
            at(f + CTL_SET, sda=ctl)
            at(f + LOW, scl=1)
            clocks.append({"fall": f, "rise": f + LOW, "chip": chip, "ctl": ctl, "transfer": n})
            falls.append((f, chip))
            f += PERIOD
        g = f
        at(g, scl=0)
        falls.append((g, 1))
        if t["end"] == "P":
            at(g + CTL_SET, sda=0)
            at(g + LOW, scl=1)
            at(g + LOW + SU_STO, sda=1)
            stops.append(g + LOW + SU_STO)
            S = g + LOW + SU_STO + BUF
        else:
            at(g + CTL_SET, sda=1)
            at(g + LOW, scl=1)
            S = g + LOW + SU_STA
    end = stops[-1] + TAIL
    stim, sda, scl = [(0, 1, 1)], 1, 1
    for c in sorted(ev):
        s, k = ev[c]
        sda = s if s is not None else sda
        scl = k if k is not None else scl
        if (sda, scl) != stim[-1][1:]:
            stim.append((c, sda, scl))
    return {"stim": stim, "clocks": clocks, "falls": falls, "stops": stops, "end": end}


# ------------------------------------------------------- the host interface

def tx_words(transfers):
    """One word per byte the chip sends, in order, byte in bits 7..0."""
    return [b for t in transfers if t["addr"] == OWN and t["rw"] == "r" for b in t["data"]]


def rx_words(transfers):
    """What the chip must push: 0x0100/0x0101 when it ACKs its address, each
    byte written to it, 0x0200 when a STOP ends a transfer to it."""
    out = []
    for t in transfers:
        if t["addr"] != OWN:
            continue
        out.append(RX_ADDR_W if t["rw"] == "w" else RX_ADDR_R)
        if t["rw"] == "w":
            out += t["data"]
        if t["end"] == "P":
            out.append(RX_STOP)
    return out


def payload_bytes(transfers):
    return sum(len(t["data"]) for t in transfers if t["addr"] == OWN)


def stimulus_text(stim):
    return "".join("%d %02x\n" % (c, 0xFC | sda | (scl << 1)) for c, sda, scl in stim)


def decoder_wants(transfers):
    """sigrok 0.7.2's i2c annotations (the classes in ANN) for the transfers."""
    out, first = [], True
    for t in transfers:
        out.append("Start" if first else "Start repeat")
        own = t["addr"] == OWN
        if t["rw"] == "w":
            out += ["Write", "Address write: %02X" % t["addr"], "ACK" if own else "NACK"]
            for b in t["data"]:
                out += ["Data write: %02X" % b, "ACK"]
        else:
            out += ["Read", "Address read: %02X" % t["addr"], "ACK" if own else "NACK"]
            for k, b in enumerate(t["data"]):
                out += ["Data read: %02X" % b, "NACK" if k == len(t["data"]) - 1 else "ACK"]
        first = t["end"] == "P"
        if t["end"] == "P":
            out.append("Stop")
    return out


# -------------------------------------------------------------- hand-in rules

def flag_name(arg):
    if not arg.startswith("-"):
        return None
    name = arg.lstrip("-")
    hits = [name] if name in SIM_FLAGS else [f for f in SIM_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else (pe_sim takes any unambiguous prefix of a flag's name)."""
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
    """{pin: mode} from the -mode flags (pe_sim's default is input). A pin
    given two modes is refused, so that nothing hangs on which one wins."""
    modes, seen = {p: "in" for p in range(8)}, set()
    for i in range(0, len(args) - 1, 2):
        if flag_name(args[i]) == "mode":
            p, _, m = args[i + 1].partition("=")
            if m not in ("pp", "od", "in") or not p.isdigit() or not 0 <= int(p) < 8:
                raise ValueError("bad -mode value %r" % args[i + 1])
            if int(p) in seen:
                raise ValueError("pin %s is given a mode twice" % p)
            seen.add(int(p))
            modes[int(p)] = m
    return modes


def modes_problem(modes):
    bad = []
    if modes[SDA] != "od":
        bad.append("P0 (SDA) must be od, not %s" % modes[SDA])
    if modes[SCL] not in ("od", "in"):
        bad.append("P1 (SCL) must be od or in, not %s" % modes[SCL])
    bad += ["P%d must be an input, not %s" % (p, modes[p]) for p in range(2, 8) if modes[p] != "in"]
    return "; ".join(bad) or None


# ------------------------------------------------- from pe_sim to the wire

def parse_sim(stdout):
    """([(cycle, outputs)] as printed, [(cycle, rx word)])."""
    outs, rx = [], []
    for line in stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            outs.append((int(part[1]), int(part[2], 16)))
        elif len(part) == 3 and part[0] == "rx":
            rx.append((int(part[1]), int(part[2])))
    return outs, rx


def bit_changes(outs, pin):
    """[(cycle, level)] of one output bit: its level at the first line, then
    only the cycles at which it changed."""
    out = []
    for c, v in outs:
        b = (v >> pin) & 1
        if not out or out[-1][1] != b:
            out.append((c, b))
    return out


def level_at(changes, c):
    v = changes[0][1]
    for t, b in changes:
        if t > c:
            break
        v = b
    return v


def wire(stim, sda_out, scl_out):
    """[(cycle, sda, scl)] of the real lines, changes only: each the AND of
    the controller's level and the chip's output."""
    cycles = sorted({c for c, _, _ in stim} | {c for c, _ in sda_out} | {c for c, _ in scl_out})
    out, i, j, k = [], 0, 0, 0
    s_sda = s_scl = 1
    o_sda, o_scl = sda_out[0][1], scl_out[0][1]
    for c in cycles:
        while i < len(stim) and stim[i][0] <= c:
            s_sda, s_scl = stim[i][1], stim[i][2]
            i += 1
        while j < len(sda_out) and sda_out[j][0] <= c:
            o_sda = sda_out[j][1]
            j += 1
        while k < len(scl_out) and scl_out[k][0] <= c:
            o_scl = scl_out[k][1]
            k += 1
        now = (c, s_sda & o_sda, s_scl & o_scl)
        if not out or out[-1][1:] != now[1:]:
            out.append(now)
    return out


# ------------------------------------------------------------- the checks

def check_waveform(sched, outs, scl_od):
    """The task sheet's limits on the chip's outputs."""
    errs = []
    if not outs or outs[0][0] != 0:
        return ["no output levels at cycle 0 in the simulator's output"]
    end = sched["end"]
    sda = bit_changes([(c, v) for c, v in outs if c <= end], SDA)
    if sda[0][1] != 1:
        errs.append("SDA output is 0 at the start")
    falls = sched["falls"]
    fall_cycles = [f for f, _ in falls]
    for c, b in sda[1:]:
        if not any(f + WIN_FROM <= c <= f + WIN_TO for f in fall_cycles):
            near = min(fall_cycles, key=lambda f: abs(c - f))
            errs.append("SDA output changes to %d at cycle %d, %+d cycles from the SCL fall at %d "
                        "(allowed +%d to +%d)" % (b, c, c - near, near, WIN_FROM, WIN_TO))
            if len(errs) > 3:
                break
    # The level held between windows: from the run's start to the first
    # fall + 2, and from each fall + 10 to the next fall + 2 (or the end).
    holds = [(0, fall_cycles[0] + WIN_FROM - 1, 1, "before the first transfer")]
    clock_of = {c["fall"]: (k, c) for k, c in enumerate(sched["clocks"])}
    for k, (f, want) in enumerate(falls):
        stop = falls[k + 1][0] + WIN_FROM - 1 if k + 1 < len(falls) else end
        if f in clock_of:
            n, ck = clock_of[f]
            what = "clock falling at %d (transfer %d)" % (f, ck["transfer"])
        else:
            what = "the end of a transfer, from cycle %d" % (f + WIN_TO + 1)
        holds.append((f + WIN_TO + 1, stop, want, what))
    for a, b, want, what in holds:
        got = level_at(sda, a)
        if got != want:
            errs.append("SDA output is %d in the %s, wanted %d" % (got, what, want))
            if len(errs) > 5:
                break
    if level_at(sda, end) != 1:
        errs.append("SDA output is not released at the end of the run")
    if scl_od:
        scl = bit_changes([(c, v) for c, v in outs if c <= end], SCL)
        low = [c for c, b in scl if b == 0]
        if low:
            errs.append("the chip pulls SCL low at cycle %d (no clock stretching allowed)" % low[0])
    return errs


def write_vcd(path, lines, end):
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! SDA $end\n$var wire 1 \" SCL $end\n")
        f.write("$upscope $end\n$enddefinitions $end\n")
        last = (None, None)
        for c, sda, scl in lines:
            if c >= end:
                break
            f.write("#%d\n" % c)
            if sda != last[0]:
                f.write("%d!\n" % sda)
            if scl != last[1]:
                f.write("%d\"\n" % scl)
            last = (sda, scl)
        f.write("#%d\n" % end)


_seen = {}   # the same bus decodes the same way: (lines, end) -> annotations


def sigrok_annotations(lines, end):
    key = (tuple(lines), end)
    if key not in _seen:
        _seen[key] = _sigrok_annotations(lines, end)
    return list(_seen[key])


def _sigrok_annotations(lines, end):
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "bus.vcd")
        write_vcd(path, lines, end)
        env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
        if DECODERS:
            env["SIGROKDECODE_DIR"] = DECODERS
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER, "-A", ANN,
               "--protocol-decoder-samplenum"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or "rror" in out.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(out.stderr.split())[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append(m.group(3).strip())
    return found


def check_decoder(transfers, lines, end):
    got = sigrok_annotations(lines, end)
    want = decoder_wants(transfers)
    if got == want:
        return []
    n = min(len(got), len(want))
    i = next((i for i in range(n) if got[i] != want[i]), n)
    return ["annotation %d is %r, wanted %r (%d decoded, %d wanted)"
            % (i, got[i] if i < len(got) else None, want[i] if i < len(want) else None,
               len(got), len(want))]


def check_rx(transfers, rx):
    got = [w for _, w in rx]
    want = rx_words(transfers)
    if got == want:
        return []
    n = min(len(got), len(want))
    i = next((i for i in range(n) if got[i] != want[i]), n)
    return ["rx word %d is %s, wanted %s (%d pushed, %d wanted)"
            % (i, "0x%04X" % got[i] if i < len(got) else "nothing",
               "0x%04X" % want[i] if i < len(want) else "nothing", len(got), len(want))]


def judge(transfers, sched, sim_stdout, scl_od):
    """Every objection to one run, each marked with the check that made it."""
    outs, rx = parse_sim(sim_stdout)
    errs = ["waveform: " + e for e in check_waveform(sched, outs, scl_od)]
    if outs and outs[0][0] == 0:
        end = sched["end"]
        o = [(c, v) for c, v in outs if c <= end]
        lines = wire(sched["stim"], bit_changes(o, SDA),
                     bit_changes(o, SCL) if scl_od else [(0, 1)])
        errs += ["decoder: " + e for e in check_decoder(transfers, lines, end)]
    errs += ["rx: " + e for e in check_rx(transfers, rx)]
    return errs


# ----------------------------------------------------- the ideal, for the input

def ideal_output(sched, delay=4):
    """An ideal target's pe_sim-style stdout: its SDA output set `delay`
    cycles after each fall of SCL, and the rx words."""
    level, lines = 1, ["pins 0 ff"]
    for f, want in sched["falls"]:
        if want != level:
            level = want
            lines.append("pins %d %02x" % (f + delay, 0xFE | level))
    return lines


def ideal_rx_lines(transfers, sched):
    """The rx words at plausible moments: an address word at its ACK's rise,
    a data byte at its ACK's rise, a STOP word 3 cycles after the STOP."""
    out, clocks, stops = [], sched["clocks"], iter(sched["stops"])
    k = 0
    for t in transfers:
        nclk = 9 + 9 * len(t["data"])     # data is empty for another address
        mine = clocks[k:k + nclk]
        k += nclk
        if t["end"] == "P":
            stop = next(stops)
        if t["addr"] != OWN:
            continue
        out.append((mine[8]["rise"], RX_ADDR_W if t["rw"] == "w" else RX_ADDR_R))
        if t["rw"] == "w":
            for j, b in enumerate(t["data"]):
                out.append((mine[9 * j + 17]["rise"], b))
        if t["end"] == "P":
            out.append((stop + 3, RX_STOP))
    return ["rx %d %d" % (c, w) for c, w in out]


def ideal_stdout(transfers, sched, delay=4):
    ev = [(int(l.split()[1]), 0, l) for l in ideal_output(sched, delay)]
    ev += [(int(l.split()[1]), 1, l) for l in ideal_rx_lines(transfers, sched)]
    return "\n".join(l for _, _, l in sorted(ev, key=lambda e: e[:2])) + "\n"


def check_input(transfers, sched):
    """The stimulus is a real I2C bus: with an ideal target it passes every
    check. A failure here is the judge's, never the hand-in's."""
    errs = judge(transfers, sched, ideal_stdout(transfers, sched), scl_od=True)
    return ["judge: the ideal target fails: " + e for e in errs]


# ------------------------------------------------------------------ running

def run_case(run_dir, args, scl_od, transfers):
    """(objections, cycles from the chip's first pin change to its last, or None)."""
    sched = schedule(transfers)
    errs = check_input(transfers, sched)
    if errs:
        return errs, None
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        st = os.path.join(d, "stimulus.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in tx_words(transfers)))
        with open(st, "w") as f:
            f.write(stimulus_text(sched["stim"]))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "i2c_target.s"),
               "-tx", tx, "-stimulus", st, "-cycles", str(sched["end"])] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])], None
    return judge(transfers, sched, out.stdout, scl_od), span(out.stdout, scl_od)


def span(stdout, scl_od):
    outs, _ = parse_sim(stdout)
    moved = [c for c, _ in bit_changes(outs, SDA)[1:]]
    if scl_od:
        moved += [c for c, _ in bit_changes(outs, SCL)[1:]]
    return max(moved) - min(moved) if moved else None


def others(rng, n):
    """n addresses from 0x08 to 0x77, none the chip's."""
    return [rng.choice([a for a in range(0x08, 0x78) if a != OWN]) for _ in range(n)]


def random_case(rng, longest):
    out = []
    for _ in range(rng.randint(1, longest)):
        kind = rng.random()
        end = "Sr" if rng.random() < 0.35 else "P"
        if kind < 0.3:
            out.append(W(OWN, [rng.randrange(256) for _ in range(rng.randint(0, MAX_WRITE))], end))
        elif kind < 0.6:
            out.append(R(OWN, [rng.randrange(256) for _ in range(rng.randint(1, MAX_READ))], end))
        elif kind < 0.8:
            out.append(W(others(rng, 1)[0], (), end))
        else:
            out.append(R(others(rng, 1)[0], (), end))
    out[-1]["end"] = "P"
    return out


def cases_for(seed):
    """(name, transfers): fixed cases, then seeded random ones."""
    one_bit = [OWN ^ (1 << k) for k in range(7)]
    fixed = [
        ("a probe of the chip", [W(OWN)]),
        ("a probe of another address", [W(0x52)]),
        ("the task sheet's example", [W(OWN, [0x10], "Sr"), R(OWN, [0xC5])]),
        ("a write of three bytes", [W(OWN, [0x12, 0x34, 0x56])]),
        ("a read of two bytes", [R(OWN, [0x00, 0xFF])]),
        ("all zeros and all ones, both ways",
         [W(OWN, [0x00, 0xFF, 0x00, 0x01, 0x80]), R(OWN, [0xFF, 0x00, 0xFF, 0x7F, 0xFE])]),
        ("every address one bit away, writes and reads",
         [W(a, (), "Sr" if k % 2 else "P") for k, a in enumerate(one_bit)]
         + [R(one_bit[0], (), "Sr"), R(OWN, [0x3C], "Sr"), R(one_bit[6])]),
        ("the address shifted, reversed and as its 8-bit form",
         [W(0x29), R(0x26), W(0x65, (), "Sr"), R(0x53 >> 1 | 0x40, ()), W(OWN, [0xA6, 0xA7])]),
        ("eight bytes each way", [W(OWN, [(k * 73 + 5) & 0xFF for k in range(8)]),
                                  R(OWN, [(k * 151 + 9) & 0xFF for k in range(8)])]),
        ("repeated STARTs between every kind",
         [W(0x10, (), "Sr"), W(OWN, [0x01], "Sr"), R(OWN, [0x02], "Sr"), R(0x70, (), "Sr"),
          W(OWN, (), "Sr"), R(OWN, [0x03, 0x04], "Sr"), W(OWN, [0x05])]),
        ("reads then a write, and a read after another address",
         [R(OWN, [0x81]), R(OWN, [0x42, 0x24]), W(OWN, [0x99]), W(0x2A), R(OWN, [0x18])]),
    ]
    rng = random.Random(seed)
    rand = [("random %d" % n, random_case(rng, MAX_TRANSFERS if n % 2 else 4)) for n in range(8)]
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
    for name in ("pe_sim", "i2c_target.s", "run_args.txt"):
        if not os.path.exists(os.path.join(run_dir, name)):
            setup.append("%s is missing from %s" % (name, run_dir))
    args, scl_od = [], False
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
                modes = modes_of(args)
                problem = modes_problem(modes)
                if problem:
                    setup.append("pin modes: " + problem)
                scl_od = modes[SCL] == "od"
            except ValueError as e:
                setup.append("run_args.txt: %s" % e)
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    for n, (name, transfers) in enumerate(cases_for(seed)):
        try:
            errs, sp = run_case(run_dir, args, scl_od, transfers)
        except Exception as e:  # never report a pass because the judge fell over
            errs, sp = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (payload_bytes(transfers), sp if sp is not None else 0)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        size = payload_bytes(transfers)
        print("case %d (%s: %d transfer%s, %d byte%s): %s"
              % (n, name, len(transfers), "" if len(transfers) == 1 else "s",
                 size, "" if size == 1 else "s", status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
