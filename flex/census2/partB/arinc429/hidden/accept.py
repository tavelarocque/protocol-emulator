#!/usr/bin/env python3
"""Hidden acceptance test for the blind ARINC 429 transmitter firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (arinc429.s, run_args.txt) and pe_sim, which may
be a wrapper script: it is always invoked as RUN_DIR/pe_sim. The task sheet
fixes what the TX words mean, and this test builds them itself.

The chip drives the two logic inputs of an ARINC 429 line driver: HI on P0
and LO on P1, both push-pull, at 100 kbit/s on a 10 MHz core clock (a bit is
100 cycles, a pulse 50). For each case (a list of ARINC 429 words, each a
label, SDI, data and SSM) the test
  1. builds the TX words the task sheet defines: two per ARINC 429 word,
     payload only (the parity is the firmware's),
  2. runs RUN_DIR/pe_sim on RUN_DIR/arinc429.s with those words,
  3. checks, from the printed pin changes, every limit the task sheet
     states: both pins low by cycle 100, the first word between cycle 500
     and 5000, one pulse per bit on the right pin, every rise within +-2
     cycles of its place counted from its word's first rise, every pulse
     48 to 52 cycles high, never both pins high, the gaps between words
     400 to 2000 cycles, nothing after the last word, both pins low at the
     end, and no word pushed to the RX FIFO,
  4. turns P0 and P1 into a logic capture (a VCD at 10 MHz, one sample per
     cycle) that starts at the first cycle in which both pins are low, as
     the repository's own test does, and has both ARINC 429 decoders that
     judge the repository's test read it (from DECODERS_EXTRA, with
     SIGROKDECODE_DIR set to it): FrancescoTalotta's `ARINC429` must give
     exactly every word, in order, nothing extra, parity OK;
     Aleksandr-Kai's `arinc429` measures the bit rate from the first pulse
     and waits for a rest of three bit times before it decodes, so on that
     capture it must give exactly every word but the first; and on a copy
     of the capture with one ideal probe pulse put in front of it (README.md)
     it must give exactly every word.

Prints one line per case, then for the last passing case
    RATE bytes=<payload bytes> cycles=<cycles from first to last pin change>
(4 bytes for each ARINC 429 word) and a last line, ACCEPT PASS or ACCEPT
FAIL. Exit status 0 only on a full pass. Python standard library and
sigrok-cli only. Written apart from the firmware and kept from its author."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

DECODERS = os.environ.get(
    "ARINC429_DECODERS",
    "/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4/scratchpad/flexB/decoders_extra")

CLOCK_HZ = 10_000_000       # core clock: one cycle = 100 ns
BIT = 100                   # cycles a bit at 100 kbit/s
HALF = 50                   # cycles a pulse lasts, ideally
WORD_BITS = 32
TOL = 2                     # cycles a rise may be from its place
HIGH_MIN, HIGH_MAX = 48, 52 # cycles a pulse is high (5 us +-5 %)
GAP_MIN = 4 * BIT           # NULL between words, at least (4 bit times)
GAP_MAX = 20 * BIT          # and at most (the test's limit)
LOW_BY = 100                # both pins low by this cycle
START_MIN = 500             # the first word's time zero, not before this cycle
START_MAX = 5000            # and not after this one
MAX_WORDS = 8               # ARINC 429 words in one run
SPLIT = BIT + HALF          # more than this between two rises ends a word
HI, LO = 0, 1               # P0, P1
REQUIRED_MODES = {HI: "pp", LO: "pp"}
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")  # pe_sim run's
FRANCESCO = ("ARINC429:A=hi:B=lo", "ARINC429=label:sdi:data:ssm:parity")
ALEKSANDR = ("arinc429:pos=hi:neg=lo", "arinc429=ann_addr:ann_id:ann_data:ann_matrix:ann_parity")
PROBE_RISE, PROBE_FALL, PROBE_LEAD = 100, 150, 600   # the probe pulse put in front for Aleksandr-Kai's


# ---------------------------------------------------------------- the word

def rev(value, n):
    """The n low bits of value in the other order."""
    return int(format(value, "0%db" % n)[::-1], 2)


def word_bits(word):
    """The 32 bits of one ARINC 429 word in the order they are sent: the
    label most significant bit first, SDI, data and SSM least significant
    bit first, then odd parity."""
    label, sdi, data, ssm = word
    bits = ([(label >> (7 - k)) & 1 for k in range(8)]
            + [(sdi >> k) & 1 for k in range(2)]
            + [(data >> k) & 1 for k in range(19)]
            + [(ssm >> k) & 1 for k in range(2)])
    bits.append(1 - sum(bits) % 2)
    return bits


def francesco_wants(word):
    """FrancescoTalotta's decoder: label and SDI as the standard numbers
    them, DATA and SSM with the first bit sent as the most significant (its
    pd.py: 'data |= (1 << 19-counter)', 'ssm |= (1 << 2-counter)')."""
    label, sdi, data, ssm = word
    return ["LABEL: " + oct(label), "SDI: %d" % sdi, "DATA: " + hex(rev(data, 19)),
            "SSM: %d" % rev(ssm, 2), "PARITY OK"]


def aleksandr_wants(word):
    """Aleksandr-Kai's decoder: the label's octal digits, the rest as the
    standard numbers them."""
    label, sdi, data, ssm = word
    return ["Addr: %o" % label, "ID: %d" % sdi, "Data: 0x%X" % data, "M: %d" % ssm, "P: Ok"]


# ------------------------------------------------------- the host interface

def tx_words(words):
    """The TX words of one run, as the task sheet defines them. Payload only:
    nothing about the line, and no parity."""
    out = []
    for label, sdi, data, ssm in words:
        out.append(label | (sdi << 8) | ((data & 0x3F) << 10))
        out.append((data >> 6) | (ssm << 13))
    return out


def flag_name(arg):
    """The pe_sim flag an argument names (pe_sim takes any unambiguous
    prefix), or None."""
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
        if name in ("tx", "cycles", "stimulus", "inputs"):
            return "run_args.txt must not give -%s" % name
        if name not in ("config", "mode"):
            return "run_args.txt may hold only -config and -mode flags, not %r" % args[i]
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        i += 2
    return None


def modes_problem(args):
    """P0 and P1 must be push-pull, and no other pin may be an output."""
    modes = {p: "in" for p in range(8)}
    for i in range(0, len(args) - 1, 2):
        if flag_name(args[i]) == "mode":
            p, _, m = args[i + 1].partition("=")
            try:
                pin = int(p)
            except ValueError:
                return "run_args.txt: bad -mode %r" % args[i + 1]
            if m not in ("pp", "od", "in") or not 0 <= pin < 8:
                return "run_args.txt: bad -mode %r" % args[i + 1]
            modes[pin] = m
    bad = ["P%d must be %s, not %s" % (p, m, modes[p]) for p, m in REQUIRED_MODES.items() if modes[p] != m]
    bad += ["P%d is unused and must stay an input, not %s" % (p, modes[p])
            for p in range(8) if p not in REQUIRED_MODES and modes[p] != "in"]
    return "; ".join(bad) or None


# ------------------------------------------------- from pe_sim to a capture

def line_changes(sim_stdout):
    """[(cycle, hi, lo)] from pe_sim's "pins CYCLE XX" lines: the levels at
    the first line, then only the cycles at which P0 or P1 changed."""
    out = []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            v = int(part[2], 16)
            state = (int(part[1]), (v >> HI) & 1, (v >> LO) & 1)
            if not out or out[-1][1:] != state[1:]:
                out.append(state)
    return out


def rx_lines(sim_stdout):
    return [l for l in sim_stdout.splitlines() if l.startswith("rx ")]


def null_start(changes):
    """The first cycle in which both pins are low, or None."""
    for cycle, hi, lo in changes:
        if hi == 0 and lo == 0:
            return cycle
    return None


def write_vcd(path, changes, start, cycles, probe=False):
    """P0 as `hi`, P1 as `lo`, one sample per cycle, from cycle `start` of
    the run (which becomes time 0). With probe, one ideal pulse on hi
    (time 100 to 150) and NULL up to time 600, where the run's capture
    then begins."""
    lead = PROBE_LEAD if probe else 0
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! hi $end\n$var wire 1 \" lo $end\n"
                "$upscope $end\n$enddefinitions $end\n")
        f.write("#0\n0!\n0\"\n")
        if probe:
            f.write("#%d\n1!\n#%d\n0!\n" % (PROBE_RISE, PROBE_FALL))
        level = (0, 0)
        for cycle, hi, lo in changes:
            if cycle <= start or cycle >= cycles:
                continue
            t = cycle - start + lead
            f.write("#%d\n" % t)
            if hi != level[0]:
                f.write("%d!\n" % hi)
            if lo != level[1]:
                f.write("%d\"\n" % lo)
            level = (hi, lo)
        f.write("#%d\n" % (cycles - start + lead))


def sigrok_annotations(changes, start, cycles, decoder, probe=False):
    """One of the decoders on the capture: its annotations' texts, in order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "arinc.vcd")
        write_vcd(path, changes, start, cycles, probe)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", decoder[0],
               "-A", decoder[1], "--protocol-decoder-samplenum"]
        env = dict(os.environ, SIGROKDECODE_DIR=DECODERS, PYTHONDONTWRITEBYTECODE="1")
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or out.stderr.strip():
        raise RuntimeError("sigrok-cli failed: " + out.stderr.strip()[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append(m.group(3).strip())
    return found


# ------------------------------------------------------------ the checks

def pulses_of(changes):
    """([(rise, fall, pin)], objections) after the start of the run. A pulse
    is one pin high while the other is low; the line must come back to NULL
    between pulses and the two pins are never high together."""
    errs, pulses = [], []
    start = null_start(changes)
    if start is None:
        return None, ["P0 and P1 are never both low"]
    prev = (0, 0)
    for cycle, hi, lo in changes:
        if cycle <= start:
            continue
        if hi and lo:
            errs.append("P0 and P1 both high at cycle %d" % cycle)
            return pulses, errs
        if prev == (0, 0):
            pulses.append([cycle, None, HI if hi else LO])
        elif (hi, lo) == (0, 0):
            pulses[-1][1] = cycle
        else:
            errs.append("the line goes from one pulse straight into another at cycle %d" % cycle)
            return pulses, errs
        prev = (hi, lo)
    if prev != (0, 0):
        errs.append("a pin is high at the end of the run")
        pulses = [p for p in pulses if p[1] is not None]
    return pulses, errs


def check_waveform(words, changes, cycles):
    """Every limit of the task sheet, from the pin changes."""
    if not changes or changes[0][0] != 0:
        return ["no level for the pins at cycle 0 in the simulator's output"]
    start = null_start(changes)
    if start is None or start > LOW_BY:
        return ["P0 and P1 are not both low by cycle %d" % LOW_BY]
    pulses, errs = pulses_of(changes)
    if errs:
        return errs
    groups = []
    for p in pulses:
        if groups and p[0] - groups[-1][-1][0] <= SPLIT:
            groups[-1].append(p)
        else:
            groups.append([p])
    if len(groups) != len(words):
        errs.append("%d separate words of pulses on the line, wanted %d" % (len(groups), len(words)))
    prev_end = None
    for n, (g, word) in enumerate(zip(groups, words)):
        bits = word_bits(word)
        t0 = g[0][0]
        if len(g) != WORD_BITS:
            errs.append("word %d has %d pulses, wanted %d" % (n, len(g), WORD_BITS))
        for k, ((rise, fall, pin), bit) in enumerate(zip(g, bits)):
            if pin != (HI if bit else LO):
                errs.append("word %d, bit %d: a pulse on %s, wanted a %d (a pulse on %s)"
                            % (n, k + 1, "P0" if pin == HI else "P1", bit, "P0" if bit else "P1"))
                break
            if abs(rise - t0 - BIT * k) > TOL:
                errs.append("word %d, bit %d rises %d cycles after the word's first rise, ideal %d (limit +-%d)"
                            % (n, k + 1, rise - t0, BIT * k, TOL))
                break
            if not HIGH_MIN <= fall - rise <= HIGH_MAX:
                errs.append("word %d, bit %d is high for %d cycles, limit %d to %d"
                            % (n, k + 1, fall - rise, HIGH_MIN, HIGH_MAX))
                break
        if n == 0:
            if t0 < START_MIN:
                errs.append("the first word begins at cycle %d, not before %d allowed" % (t0, START_MIN))
            elif t0 > START_MAX:
                errs.append("the first word begins at cycle %d, limit %d" % (t0, START_MAX))
        else:
            gap = t0 - prev_end
            if gap < GAP_MIN:
                errs.append("gap before word %d is %d cycles, at least %d wanted" % (n, gap, GAP_MIN))
            elif gap > GAP_MAX:
                errs.append("gap before word %d is %d cycles, at most %d allowed" % (n, gap, GAP_MAX))
        prev_end = t0 + WORD_BITS * BIT
    if groups and len(groups) == len(words) and cycles - prev_end < GAP_MIN:
        errs.append("the run ended %d cycles after the last word, too soon to see the NULL"
                    % (cycles - prev_end))
    return errs


def compare(name, got, want):
    """Objections if the decoder's annotations are not exactly the wanted ones."""
    if got == want:
        return []
    if len(got) != len(want):
        msg = "%s gave %d annotations, wanted %d" % (name, len(got), len(want))
    else:
        msg = "%s differs" % name
    i = next((i for i in range(min(len(got), len(want))) if got[i] != want[i]), None)
    if i is not None:
        msg += " (word %d: %r, wanted %r)" % (i // 5, got[i], want[i])
    return [msg]


def check_decoders(words, changes, cycles):
    start = null_start(changes)
    if start is None:
        return ["no cycle with both pins low to start the capture"]
    errs = []
    want = [a for w in words for a in francesco_wants(w)]
    errs += compare("ARINC429 (FrancescoTalotta)", sigrok_annotations(changes, start, cycles, FRANCESCO), want)
    want = [a for w in words[1:] for a in aleksandr_wants(w)]
    errs += compare("arinc429 (Aleksandr-Kai)", sigrok_annotations(changes, start, cycles, ALEKSANDR), want)
    want = [a for w in words for a in aleksandr_wants(w)]
    errs += compare("arinc429 (Aleksandr-Kai) after a probe pulse",
                    sigrok_annotations(changes, start, cycles, ALEKSANDR, probe=True), want)
    return errs


def judge(words, sim_stdout, cycles):
    """Every objection to one run, each marked with the check that made it."""
    changes = line_changes(sim_stdout)
    errs = ["waveform: " + e for e in check_waveform(words, changes, cycles)]
    rx = rx_lines(sim_stdout)
    if rx:
        errs.append("waveform: the firmware pushed %d word(s) to the RX FIFO (%s)" % (len(rx), rx[0]))
    if changes and changes[0][0] == 0:
        errs += ["decoder: " + e for e in check_decoders(words, changes, cycles)]
    return errs


# ------------------------------------------------------------------ running

def run_cycles(words):
    """As the task sheet says: 5000 plus 5200 for each word."""
    return START_MAX + len(words) * (WORD_BITS * BIT + GAP_MAX)


def span(sim_stdout):
    moved = [c for c, _, _ in line_changes(sim_stdout)[1:]]
    return moved[-1] - moved[0] if moved else None


def run_case(run_dir, args, words):
    """(objections, cycles from the first pin change to the last, or None)."""
    cycles = run_cycles(words)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in tx_words(words)))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "arinc429.s"),
               "-tx", tx, "-cycles", str(cycles)] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])], None
    return judge(words, out.stdout, cycles), span(out.stdout)


def rand_word(rng):
    return (rng.randrange(256), rng.randrange(4), rng.randrange(1 << 19), rng.randrange(4))


def cases_for(seed):
    """(name, words): fixed cases, then seeded random ones."""
    fixed = [
        ("the task sheet's example", [(0o203, 2, 0x5A3C1, 1)]),
        ("all zeros, then all ones", [(0, 0, 0, 0), (0o377, 3, 0x7FFFF, 3)]),
        ("all ones, then all zeros", [(0o377, 3, 0x7FFFF, 3), (0, 0, 0, 0)]),
        ("one bit set in each field, both ends",
         [(0o200, 1, 0x00001, 1), (0o001, 2, 0x40000, 2), (0o100, 0, 0x00040, 0), (0o002, 0, 0x00020, 0)]),
        ("alternating bits", [(0o252, 2, 0x55555, 2), (0o125, 1, 0x2AAAA, 1)]),
        ("eight words", [((37 * k + 5) & 0xFF, k & 3, (0x1F3D7 * (k + 1)) & 0x7FFFF, (k >> 1) & 3)
                         for k in range(MAX_WORDS)]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, 3) if n % 2 == 0 else rng.randint(4, MAX_WORDS)
        rand.append(("random %d" % n, [rand_word(rng) for _ in range(count)]))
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
    for name in ("ARINC429", "arinc429"):
        if not os.path.isfile(os.path.join(DECODERS, name, "pd.py")):
            setup.append("decoder %s is missing from %s" % (name, DECODERS))
    for name in ("pe_sim", "arinc429.s", "run_args.txt"):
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
        problem = args_problem(args) or modes_problem(args)
        if problem:
            setup.append(problem)
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    for n, (name, words) in enumerate(cases_for(seed)):
        try:
            errs, cyc = run_case(run_dir, args, words)
        except Exception as e:  # never report a pass because the judge fell over
            errs, cyc = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (4 * len(words), cyc)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d word%s): %s"
              % (n, name, len(words), "" if len(words) == 1 else "s", status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
