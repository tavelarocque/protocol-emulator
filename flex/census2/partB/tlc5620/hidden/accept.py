#!/usr/bin/env python3
"""Hidden acceptance test for the blind TLC5620 DAC interface firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (tlc5620.s, run_args.txt) and pe_sim, which may be
a wrapper script: it is always invoked as RUN_DIR/pe_sim. The task sheet
fixes what the TX words mean, and this test builds them itself.

For each case (a list of DAC writes, each (dac, double, code, update)) the
test
  1. builds the TX words the task sheet defines: bits 7..0 the code, bit 8
     the range (1 = x2), bits 10..9 the DAC (0 = A to 3 = D), bit 11 set when
     LDAC is to be pulsed after this write, bits 15..12 zero,
  2. runs RUN_DIR/pe_sim on RUN_DIR/tlc5620.s with those words and the flags
     in RUN_DIR/run_args.txt (only -config and -mode, P0 to P3 push-pull),
  3. turns the printed changes of P0 (CLK), P1 (DATA), P2 (LOAD) and P3
     (LDAC) into a logic capture (a VCD file, one sample per core clock
     cycle, 10 MHz), exactly as printed, the start-up levels included,
  4. has sigrok-cli's packaged `tlc5620` decoder read it and requires its
     annotations to be exactly the wanted ones, in order, nothing extra:
     for each write its DAC, gain, value, eleven bits, the LOAD fall and the
     register write with its voltage; for each LDAC pulse the LDAC fall and
     the update of all four outputs with the values the writes left,
  5. checks, from the pin changes themselves, what the decoder does not:
     CLK driven low by cycle 100, exactly 11 CLK falls a write, DATA set up
     and held around every fall, CLK at most 1 MHz (falls 10 or more
     cycles apart, and rises),
     cycles, LOAD after the 11th fall and with CLK low, LOAD and LDAC pulses
     of at least 3 cycles and never low together, one LDAC pulse after each
     write that asks for one and none elsewhere, the time limits on writes
     and the gaps between them, and nothing moving after the last write.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<DAC codes written> cycles=<cycles from the first change of
    P0 to P3 to the last>
(none if no case passed), and a last line, ACCEPT PASS or ACCEPT FAIL. The
exit status is 0 only on a full pass. Python standard library and sigrok-cli
only. Written apart from the firmware and kept from its author.

The decoder is the one packaged with sigrok-cli 0.7.2, as for the
repository's own test. TLC5620_DECODERS, if set and not empty, is used as
SIGROKDECODE_DIR instead (for a run on a machine whose packaged decoders
live elsewhere); by default SIGROKDECODE_DIR is removed from the
environment so the packaged decoders are used."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

DECODERS = os.environ.get("TLC5620_DECODERS", "")

CLOCK_HZ = 10_000_000        # core clock: one cycle = 100 ns
CLK, DATA, LOAD, LDAC = 0, 1, 2, 3
NAMES = {CLK: "CLK", DATA: "DATA", LOAD: "LOAD", LDAC: "LDAC"}
REQUIRED_MODES = {CLK: "pp", DATA: "pp", LOAD: "pp", LDAC: "pp"}

CLK_LOW_BY = 100             # CLK driven low (from the reset level) by this cycle
PERIOD_MIN = 10              # two CLK falls, or two CLK rises, at least this far apart (1 MHz)
SETUP = 1                    # DATA at its bit's level this many cycles before the CLK fall (>= 50 ns)
HOLD = 1                     # and from the fall's own cycle for this many (>= 50 ns)
CLK_TO_LOAD = 1              # 11th CLK fall to LOAD fall, at least (>= 50 ns)
PULSE_MIN = 3                # LOAD and LDAC low, at least (>= 250 ns)
FIRST_BY = 1000              # first write's first CLK rise, at the latest
WRITE_MAX = 1000             # a write's first CLK rise to its end, at most
GAP_MAX = 1000               # one write's end to the next one's first CLK rise, at most
BITS = 11                    # A1 A0 RNG D7..D0
MAX_WRITES = 16
UPDATE = 0x800               # bit 11 of a TX word: pulse LDAC after this write
VREF = 3.3                   # the decoder's default reference voltage, all four DACs
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")  # pe_sim run's
DECODER = "tlc5620:clk=clk:data=data:load=load:ldac=ldac"


# ------------------------------------------------------- the host interface

def tx_word(write):
    dac, double, code, update = write
    return code | (int(double) << 8) | (dac << 9) | (UPDATE if update else 0)


def tx_words(writes):
    """One word per write, in order. Payload only: nothing about the line."""
    return [tx_word(w) for w in writes]


def write_bits(write):
    """The 11 bits the DAC must be shifted, first bit first: A1, A0, RNG,
    then D7 to D0."""
    dac, double, code, _ = write
    return [(dac >> 1) & 1, dac & 1, int(double)] + [(code >> k) & 1 for k in range(7, -1, -1)]


def flag_name(arg):
    """pe_sim takes any unambiguous prefix of a flag's name."""
    if not arg.startswith("-"):
        return None
    name = arg[1:]
    if name in SIM_FLAGS:
        return name
    hits = [f for f in SIM_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else."""
    i = 0
    while i < len(args):
        name = flag_name(args[i])
        if name in ("tx", "cycles"):
            return "run_args.txt must not give -%s: the test does" % name
        if name not in ("config", "mode"):
            return "run_args.txt may hold only -config and -mode flags, not %r" % args[i]
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        i += 2
    return None


def modes_of(args):
    """{pin: mode} from the -mode flags (pe_sim's default is input)."""
    modes = {p: "in" for p in range(8)}
    for i in range(0, len(args) - 1, 2):
        if flag_name(args[i]) == "mode":
            p, _, m = args[i + 1].partition("=")
            if not p.isdigit() or not 0 <= int(p) < 8 or m not in ("pp", "od", "in"):
                raise ValueError("bad -mode value %r" % args[i + 1])
            modes[int(p)] = m
    return modes


def modes_problem(modes):
    bad = ["P%d=%s" % (p, modes[p]) for p, m in REQUIRED_MODES.items() if modes[p] != m]
    if bad:
        return "pin modes must be P0 to P3 push-pull (pp); got " + ", ".join(bad)
    return None


# ------------------------------------------------- from pe_sim to a capture

def parse_pins(sim_stdout):
    """[(cycle, register)] from pe_sim's "pins CYCLE XX" lines."""
    out = []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            out.append((int(part[1]), int(part[2], 16)))
    return out


def pin_changes(regs, pin):
    """[(cycle, level)] of one pin: its level at the first line, then only
    the cycles at which it changed."""
    out = []
    for cycle, value in regs:
        level = (value >> pin) & 1
        if not out or out[-1][1] != level:
            out.append((cycle, level))
    return out


class Line:
    """One pin's level at any cycle, from its changes."""
    def __init__(self, changes):
        self.changes = changes
        self.cycles = [c for c, _ in changes]

    def at(self, cycle):
        lo, hi = 0, len(self.cycles)
        while lo < hi:
            mid = (lo + hi) // 2
            if self.cycles[mid] <= cycle:
                lo = mid + 1
            else:
                hi = mid
        return self.changes[lo - 1][1] if lo else None

    def edges(self):
        """[(cycle, new level)] after the first line."""
        return self.changes[1:]


def write_vcd(path, regs, cycles):
    ids = {CLK: "!", DATA: '"', LOAD: "#", LDAC: "$"}
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n")
        for p in (CLK, DATA, LOAD, LDAC):
            f.write("$var wire 1 %s %s $end\n" % (ids[p], NAMES[p].lower()))
        f.write("$upscope $end\n$enddefinitions $end\n")
        last = None
        for cycle, value in regs:
            if cycle >= cycles:
                break
            now = [(value >> p) & 1 for p in (CLK, DATA, LOAD, LDAC)]
            if now == last:
                continue
            f.write("#%d\n" % cycle)
            for k, p in enumerate((CLK, DATA, LOAD, LDAC)):
                if last is None or now[k] != last[k]:
                    f.write("%d%s\n" % (now[k], ids[p]))
            last = now
        f.write("#%d\n" % cycles)


def sigrok_annotations(regs, cycles):
    """sigrok's tlc5620 decoder on the capture: its annotations' texts, in
    order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "dac.vcd")
        write_vcd(path, regs, cycles)
        env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
        env.pop("SIGROKDECODE_DIR", None)
        if DECODERS:
            env["SIGROKDECODE_DIR"] = DECODERS
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER,
               "-A", "tlc5620", "--protocol-decoder-samplenum"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or "rror" in out.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(out.stderr.split())[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append(m.group(3).strip())
        elif line.strip():
            found.append("?? " + line.strip())
    return found


# ------------------------------------------------------------ the two checks

def volts(code, double):
    return "%.2fV" % (VREF * (code / 256) * (2 if double else 1))


def decoder_wants(writes):
    """What sigrok's tlc5620 decoder prints for the writes, in order: for a
    write, its three fields, its eleven bits, the LOAD fall and the register
    write (LDAC is high at the LOAD fall); for an LDAC pulse, the LDAC fall
    and all four outputs as the writes so far left them ('?' for a DAC not
    yet written). Checked against the decoder on ideal waveforms by
    selftest.py."""
    want, now = [], {}
    for w in writes:
        dac, double, code, update = w
        name = "DAC" + "ABCD"[dac]
        want += ["DAC select: %s" % name, "Gain: x%d" % (2 if double else 1),
                 "DAC value: %d" % code]
        want += [str(b) for b in write_bits(w)]
        want += ["Falling edge on LOAD",
                 "Setting %s register value to %s" % (name, volts(code, double))]
        now[dac] = volts(code, double)
        if update:
            want += ["Falling edge on LDAC",
                     "Updating voltages: " + " ".join(
                         "DAC%s=%s" % ("ABCD"[d], now.get(d, "?")) for d in range(4))]
    return want


def check_decoder(writes, regs, cycles):
    got = sigrok_annotations(regs, cycles)
    want = decoder_wants(writes)
    if got == want:
        return []
    n = min(len(got), len(want))
    i = next((i for i in range(n) if got[i] != want[i]), n)
    if i < n:
        return ["annotation %d is %r, wanted %r" % (i, got[i][:80], want[i][:80])]
    if len(got) > len(want):
        return ["%d annotations more than wanted, the first %r" % (len(got) - len(want), got[n][:80])]
    return ["%d annotations fewer than wanted, the first missing %r" % (len(want) - len(got), want[n][:80])]


def pulses(edges, pin, errs, end_cycle):
    """[(fall, rise)] of an idle-high line from its edges (the line high
    before the first)."""
    out, fall = [], None
    for c, level in edges:
        if level == 0:
            fall = c
        else:
            out.append((fall, c))
            fall = None
    if fall is not None:
        errs.append("%s is low at the end of the run (since cycle %d)" % (NAMES[pin], fall))
    return out


def check_waveform(writes, regs, cycles):
    """The limits of the task sheet that the decoder does not hold to."""
    errs = []
    if not regs or regs[0][0] != 0:
        return ["no pin levels at cycle 0 in the simulator's output"]
    line = {p: Line(pin_changes(regs, p)) for p in (CLK, DATA, LOAD, LDAC)}
    for p in (CLK, LOAD, LDAC):
        if line[p].changes[0][1] != 1:
            errs.append("%s is not high at cycle 0" % NAMES[p])
    if errs:
        return errs

    # CLK: the start-up fall, then pulses; at most 1 MHz, so falls (the
    # start-up fall included) and rises are each PERIOD_MIN apart or more.
    # The datasheet gives no high or low time of its own.
    ce = line[CLK].edges()
    if not ce or ce[0][1] != 0 or ce[0][0] > CLK_LOW_BY:
        return ["CLK is not driven low by cycle %d" % CLK_LOW_BY]
    startup = ce[0][0]
    ce = ce[1:]
    clk = []  # (rise, fall)
    for k in range(0, len(ce), 2):
        rise = ce[k][0]
        if k + 1 >= len(ce):
            errs.append("CLK is high at the end of the run (since cycle %d)" % rise)
            break
        clk.append((rise, ce[k + 1][0]))
    prev_fall, prev_rise = startup, None
    for i, (r, f) in enumerate(clk):
        if f - prev_fall < PERIOD_MIN:
            errs.append("CLK falls at cycles %d and %d, %d apart, at least %d wanted (1 MHz)"
                        % (prev_fall, f, f - prev_fall, PERIOD_MIN))
            break
        if prev_rise is not None and r - prev_rise < PERIOD_MIN:
            errs.append("CLK rises at cycles %d and %d, %d apart, at least %d wanted (1 MHz)"
                        % (prev_rise, r, r - prev_rise, PERIOD_MIN))
            break
        prev_fall, prev_rise = f, r

    load = pulses(line[LOAD].edges(), LOAD, errs, cycles)
    ldac = pulses(line[LDAC].edges(), LDAC, errs, cycles)
    for name, ps in (("LOAD", load), ("LDAC", ldac)):
        for f, r in ps:
            if r - f < PULSE_MIN:
                errs.append("%s low for %d cycles from cycle %d, at least %d wanted"
                            % (name, r - f, f, PULSE_MIN))
                break
    for f, r in load:
        for g, s in ldac:
            if g < r and f < s:
                errs.append("LOAD and LDAC are low together (LOAD %d to %d, LDAC %d to %d)" % (f, r, g, s))
                break

    if len(load) != len(writes):
        errs.append("%d LOAD pulses, wanted %d writes" % (len(load), len(writes)))
    # Each write: the CLK pulses whose falls come after the previous LOAD
    # fall, up to its own (a fall in LOAD's own cycle is caught below).
    groups, k = [], 0
    for f, r in load:
        g = []
        while k < len(clk) and clk[k][1] <= f:
            g.append(clk[k])
            k += 1
        groups.append(g)
    if k < len(clk):
        errs.append("%d CLK pulses after the last LOAD pulse (the first rises at cycle %d)"
                    % (len(clk) - k, clk[k][0]))
    # Each LDAC pulse belongs to the latest write whose LOAD fell before it.
    owned = [[] for _ in load]
    for g, s in ldac:
        mine = [i for i, (f, r) in enumerate(load) if f <= g]
        if not mine:
            errs.append("an LDAC pulse at cycle %d before any write" % g)
        else:
            owned[mine[-1]].append((g, s))

    prev_end = None
    for i, (w, g, (lf, lr)) in enumerate(zip(writes, groups, load)):
        here = "write %d" % i
        if len(g) != BITS:
            errs.append("%s has %d CLK falls, wanted %d" % (here, len(g), BITS))
            break
        for b, ((r, f), want) in enumerate(zip(g, write_bits(w))):
            # The cycles before and after the edge at the start of cycle f.
            window = range(f - SETUP, f + HOLD)
            seen = {line[DATA].at(c) for c in window}
            if seen != {want}:
                lv = [line[DATA].at(c) for c in window]
                errs.append("%s, bit %d (CLK falls at cycle %d): DATA is %s in cycles %d to %d, "
                            "wanted %d held" % (here, b, f, lv, f - SETUP, f + HOLD - 1, want))
                break
        last_fall = g[-1][1]
        if lf - last_fall < CLK_TO_LOAD:
            errs.append("%s: LOAD falls %d cycles after the 11th CLK fall, at least %d wanted"
                        % (here, lf - last_fall, CLK_TO_LOAD))
        start = g[0][0]
        nxt = groups[i + 1][0][0] if i + 1 < len(groups) and groups[i + 1] else None
        if nxt is not None and nxt < lr:
            errs.append("%s: CLK rises at cycle %d, before LOAD rises at cycle %d" % (here, nxt, lr))
        want_ldac = 1 if w[3] else 0
        mine = owned[i] if i < len(owned) else []
        end = lr
        if len(mine) != want_ldac:
            errs.append("%s: %d LDAC pulses after it, wanted %d" % (here, len(mine), want_ldac))
        elif mine:
            g0, s0 = mine[0]
            if g0 < lr:
                errs.append("%s: LDAC falls at cycle %d, before LOAD rises at cycle %d" % (here, g0, lr))
            if nxt is not None and s0 > nxt:
                errs.append("%s: LDAC rises at cycle %d, after the next write's first CLK rise at %d"
                            % (here, s0, nxt))
            end = max(end, s0)
        if i == 0 and start > FIRST_BY:
            errs.append("the first write's first CLK rise is at cycle %d, limit %d" % (start, FIRST_BY))
        if end - start > WRITE_MAX:
            errs.append("%s takes %d cycles from its first CLK rise to its end, at most %d"
                        % (here, end - start, WRITE_MAX))
        if prev_end is not None and start - prev_end > GAP_MAX:
            errs.append("%s begins %d cycles after the previous write ended, at most %d"
                        % (here, start - prev_end, GAP_MAX))
        prev_end = end
    return errs


def judge(writes, sim_stdout, cycles):
    """Every objection to one run, each marked with the check that made it."""
    regs = parse_pins(sim_stdout)
    errs = ["waveform: " + e for e in check_waveform(writes, regs, cycles)]
    if regs and regs[0][0] == 0:
        errs += ["decoder: " + e for e in check_decoder(writes, regs, cycles)]
    return errs


def span(sim_stdout):
    """Cycles from the first change of P0 to P3 to the last."""
    regs = parse_pins(sim_stdout)
    moved, last = [], None
    for c, v in regs:
        v &= 0x0F
        if last is not None and v != last:
            moved.append(c)
        last = v
    return moved[-1] - moved[0] if moved else None


# ------------------------------------------------------------------ running

def run_cycles(writes):
    """Long enough for the latest start, the longest writes and gaps, and
    1000 cycles of stillness after."""
    return 2000 + 2000 * len(writes)


def run_case(run_dir, args, writes):
    """(objections, span or None)."""
    words = tx_words(writes)
    cycles = run_cycles(writes)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in words))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "tlc5620.s"),
               "-tx", tx, "-cycles", str(cycles)] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])], None
    return judge(writes, out.stdout, cycles), span(out.stdout)


def cases_for(seed):
    """(name, writes): fixed cases, then seeded random ones. A write is
    (dac 0..3, double, code 0..255, update)."""
    fixed = [
        ("one write, all zeros, no update", [(0, False, 0x00, False)]),
        ("one write, all ones, update", [(3, True, 0xFF, True)]),
        ("the task sheet's example", [(1, True, 0xA5, False), (2, False, 0x3C, True)]),
        ("all four, then one update", [(0, True, 0x9C, False), (1, False, 0x27, False),
                                       (2, True, 0xE3, False), (3, False, 0x6A, True)]),
        ("an update after every write", [(d, bool(d & 1), 0x11 * (d + 1), True) for d in range(4)]),
        ("alternating bits", [(1, False, 0x55, True), (2, True, 0xAA, False),
                              (0, True, 0x55, False), (3, False, 0xAA, True)]),
        ("one DAC written again and again", [(2, k % 2 == 1, (k * 73) & 0xFF, k % 3 == 2)
                                            for k in range(8)]),
        ("16 writes", [(k % 4, k % 5 == 0, (k * 37 + 11) & 0xFF, k % 4 == 3)
                       for k in range(MAX_WRITES)]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, MAX_WRITES if n % 2 else 4)
        rand.append(("random %d" % n,
                     [(rng.randrange(4), rng.random() < 0.5, rng.randrange(256), rng.random() < 0.4)
                      for _ in range(count)]))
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
    for name in ("pe_sim", "tlc5620.s", "run_args.txt"):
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
            except ValueError as e:
                problem = str(e)
            if problem:
                setup.append(problem)
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    for n, (name, writes) in enumerate(cases_for(seed)):
        try:
            errs, sp = run_case(run_dir, args, writes)
        except Exception as e:  # never report a pass because the judge fell over
            errs, sp = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (len(writes), sp)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        ups = sum(1 for w in writes if w[3])
        print("case %d (%s: %d write%s, %d update%s): %s"
              % (n, name, len(writes), "" if len(writes) == 1 else "s",
                 ups, "" if ups == 1 else "s", status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
