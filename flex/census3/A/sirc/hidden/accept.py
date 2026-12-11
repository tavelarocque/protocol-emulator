#!/usr/bin/env python3
"""Hidden acceptance test for the blind Sony SIRC infrared transmitter firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (sirc.s, run_args.txt, optionally sirc_t1.s) and
pe_sim, which may be a wrapper script: it is always invoked as
RUN_DIR/pe_sim. The task sheet fixes what the TX words mean, and this test
builds them itself.

For each case (a list of SIRC frames) the test
  1. builds the TX words the task sheet defines: per frame, the number of
     bits (12, 15 or 20), the command, the address, and for a 20-bit frame
     the extended byte, one word each,
  2. runs RUN_DIR/pe_sim on RUN_DIR/sirc.s with those words and the
     arguments in run_args.txt,
  3. checks P0 itself against the sheet's limits: driven low by cycle 100;
     every carrier pulse high for 63 to 125 cycles; the rises of the carrier
     exactly where SIRC's units put them, each within +-2 cycles of its
     ideal place counted from the run's first rise, frames 45 ms apart from
     start to start, nothing else on the line, and the line low at the end,
  4. demodulates P0 as an infrared receiver module would (its output is
     active from a carrier rise until 2 carrier periods after the last
     one) and hands that line, as a VCD at 10 MHz, to two decoders:
     sigrok's ir_sirc and sigrok's ir_irmp (the IRMP library), both
     active-high, the two that judge the repository's own SIRC tests. Each
     must read exactly the frames sent, in order, nothing else.

Prints one line per case, then for the last case that passed
    RATE bytes=<payload bytes> cycles=<cycles from P0's first change to its last>
(payload bytes: 2 per 12- or 15-bit frame, the command and the address, and
3 per 20-bit frame, with the extended byte), and a last line, ACCEPT PASS or
ACCEPT FAIL. The exit status is 0 only on a full pass. Python standard
library and sigrok-cli only. Written apart from the firmware and kept from
its author.

Environment: SIRC_DECODERS overrides the folder of sigrok decoders
(default REPO/test/extra_decoders, built by test/extra_decoders.sh);
SIRC_IRMP_LIB overrides the folder holding the IRMP library (default: this
folder, which holds libirmp.dylib built by build_irmp.sh, then the decoder
folder, where extra_decoders.sh puts libirmp.so on Linux)."""
import os
import platform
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
DECODERS = os.environ.get("SIRC_DECODERS", os.path.join(REPO, "test", "extra_decoders"))

NAME = "sirc"
CLOCK_HZ = 10_000_000        # core clock: one cycle = 100 ns
CARRIER = 250                # cycles per carrier period: 40 kHz
UNIT_PERIODS = 24            # carrier periods per SIRC unit
UNIT = CARRIER * UNIT_PERIODS  # 6000 cycles = 600 us
FRAME_UNITS = 75             # start to start: 45 ms
FRAME = FRAME_UNITS * UNIT   # 450000 cycles
TOL = 2                      # cycles a rise may be from its ideal place
HIGH_MIN, HIGH_MAX = 63, 125  # cycles high in each carrier pulse
LOW_BY = 100                 # P0 driven low by this cycle
START_MIN, START_MAX = 1_000, 50_000  # the run's first carrier rise
HOLD = 500                   # the receiver model: 2 carrier periods
MAX_FRAMES = 6
FORMATS = (12, 15, 20)
SIM_FLAGS = ("bypass", "config", "config1", "cycles", "help", "inputs", "lines",
             "mode", "sampler", "stimulus", "thread1", "tx", "tx1")
ALLOWED = ("config", "mode", "sampler", "bypass", "config1", "thread1")
GIVEN_BY_TEST = ("tx", "tx1", "cycles", "inputs", "stimulus")
T1 = NAME + "_t1.s"
PIN = 0


# ---------------------------------------------------------------- the code

class Frame:
    """One SIRC frame: nbits 12, 15 or 20; command 7 bits; address 5 bits
    (8 in a 15-bit frame); ext 8 bits in a 20-bit frame, else None."""

    def __init__(self, nbits, command, address, ext=None):
        self.nbits, self.command, self.address, self.ext = nbits, command, address, ext

    def __repr__(self):
        if self.nbits == 20:
            return "%d-bit cmd 0x%02X addr 0x%02X ext 0x%02X" % (self.nbits, self.command, self.address, self.ext)
        return "%d-bit cmd 0x%02X addr 0x%02X" % (self.nbits, self.command, self.address)

    def bits(self):
        """The bits in the order sent: each field least significant bit first,
        command, then address, then the extended byte."""
        alen = 8 if self.nbits == 15 else 5
        out = [(self.command >> k) & 1 for k in range(7)]
        out += [(self.address >> k) & 1 for k in range(alen)]
        if self.nbits == 20:
            out += [(self.ext >> k) & 1 for k in range(8)]
        return out

    def payload_bytes(self):
        return 3 if self.nbits == 20 else 2


def frame_marks(frame):
    """[(first unit, units)] of the carrier bursts of one frame, units counted
    from the frame's start: the 4-unit start burst, then for each bit one
    unit dark and a burst of 2 units for a 1 or 1 for a 0."""
    marks, u = [(0, 4)], 4
    for b in frame.bits():
        u += 1
        marks.append((u, 1 + b))
        u += 1 + b
    return marks


def ideal_rises(frames):
    """[(offset from the run's first rise, frame, mark index, period)] of
    every carrier rise of the run."""
    out = []
    for k, f in enumerate(frames):
        for m, (u, n) in enumerate(frame_marks(f)):
            for p in range(n * UNIT_PERIODS):
                out.append((k * FRAME + u * UNIT + p * CARRIER, k, m, p))
    return out


def where(frame, m):
    if m == 0:
        return "the start burst"
    i = m - 1
    if i < 7:
        return "command bit %d" % i
    alen = 8 if frame.nbits == 15 else 5
    if i < 7 + alen:
        return "address bit %d" % (i - 7)
    return "extended bit %d" % (i - 7 - alen)


# ------------------------------------------------------- the host interface

def tx_words(frames):
    """The TX words of one run, as the task sheet defines them: for each
    frame, its number of bits, its command, its address and, for a 20-bit
    frame, its extended byte. Payload only: nothing about the line."""
    words = []
    for f in frames:
        words += [f.nbits, f.command, f.address]
        if f.nbits == 20:
            words.append(f.ext)
    return words


def flag_name(arg):
    """The pe_sim flag an argument names: pe_sim takes a single dash and any
    unambiguous prefix of a flag's name."""
    if not arg.startswith("-") or arg.startswith("--"):
        return None
    name = arg[1:]
    hits = [name] if name in SIM_FLAGS else [f for f in SIM_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def args_problem(args, run_dir):
    """(problem or None, P0's mode). run_args.txt may hold -config, -mode,
    -sampler, -bypass, -config1 and -thread1 sirc_t1.s, each with a value,
    and nothing else."""
    i, modes = 0, {}
    while i < len(args):
        name = flag_name(args[i])
        if name in GIVEN_BY_TEST:
            return "run_args.txt must not give -%s: the test does" % name, None
        if name not in ALLOWED:
            return "run_args.txt may hold only -%s flags, not %r" % (", -".join(ALLOWED), args[i]), None
        if i + 1 >= len(args) or args[i + 1].startswith("-"):
            return "run_args.txt: %s has no value" % args[i], None
        value = args[i + 1]
        if name == "mode":
            m = re.fullmatch(r"([0-7])=(pp|od|in)", value)
            if not m:
                return "run_args.txt: -mode %r is not P=pp|od|in" % value, None
            modes[int(m.group(1))] = m.group(2)
        if name == "thread1":
            if value != T1:
                return "run_args.txt: -thread1 must name %s, not %r" % (T1, value), None
            if not os.path.isfile(os.path.join(run_dir, T1)):
                return "run_args.txt names %s, which is missing" % T1, None
        i += 2
    return None, modes.get(PIN, "in")


# ------------------------------------------------------ from pe_sim to P0

def p0_changes(sim_stdout):
    """[(cycle, level)] of P0 from pe_sim's "pins CYCLE XX" lines: the level
    at the first line, then only the cycles at which it changed."""
    out = []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            cycle, level = int(part[1]), (int(part[2], 16) >> PIN) & 1
            if not out or out[-1][1] != level:
                out.append((cycle, level))
    return out


def pulses_of(changes):
    """(high pulses as [(rise, fall or None)], objections), after the start-up
    level: a push-pull pin is high at reset and must fall by LOW_BY."""
    errs = []
    if not changes or changes[0][0] != 0:
        return [], ["no level for P0 at cycle 0 in the simulator's output"]
    rest = changes[1:]
    if changes[0][1] == 1:
        if not rest or rest[0][0] > LOW_BY:
            return [], ["P0 is not driven low by cycle %d" % LOW_BY]
        rest = rest[1:]
    pulses = []
    for c, v in rest:
        if v == 1:
            pulses.append([c, None])
        else:
            pulses[-1][1] = c
    return [tuple(p) for p in pulses], errs


# ------------------------------------------------ the waveform check

def check_waveform(frames, changes, cycles):
    """The limits of the task sheet, from P0 itself."""
    pulses, errs = pulses_of(changes)
    if errs:
        return errs
    if not pulses:
        return ["P0 never rises: no carrier at all"]
    if pulses[-1][1] is None:
        errs.append("P0 is high at the end of the run (rose at cycle %d)" % pulses[-1][0])
    for r, f in pulses:
        if f is not None and not HIGH_MIN <= f - r <= HIGH_MAX:
            errs.append("a carrier pulse at cycle %d is high for %d cycles, allowed %d to %d"
                        % (r, f - r, HIGH_MIN, HIGH_MAX))
            break
    t0 = pulses[0][0]
    if not START_MIN <= t0 <= START_MAX:
        errs.append("the first carrier rise is at cycle %d, allowed %d to %d" % (t0, START_MIN, START_MAX))
    want = ideal_rises(frames)
    got = [r - t0 for r, _ in pulses]
    for (w, k, m, p), g in zip(want, got):
        if abs(g - w) > TOL:
            errs.append("frame %d, %s, carrier period %d: rise at %d cycles after the first rise, ideal %d (limit +-%d)"
                        % (k, where(frames[k], m), p, g, w, TOL))
            break
    else:
        if len(got) > len(want):
            errs.append("%d carrier pulses, wanted %d: an extra one at cycle %d"
                        % (len(got), len(want), pulses[len(want)][0]))
        elif len(got) < len(want):
            w, k, m, p = want[len(got)]
            errs.append("%d carrier pulses, wanted %d: frame %d, %s, carrier period %d is missing"
                        % (len(got), len(want), k, where(frames[k], m), p))
    return errs


# ------------------------------------------------ the receiver and decoders

def demodulate(changes, cycles):
    """[(cycle, level)] of an infrared receiver module's output, active high:
    1 from each rise of P0 until HOLD cycles after the last rise that
    follows it within HOLD. A level held without a carrier (the start-up
    level of a push-pull pin) is not light a receiver sees: only rises
    count."""
    rises = [c for (c, v), prev in zip(changes[1:], changes) if v == 1 and prev[1] == 0]
    out = [(0, 0)]
    i = 0
    while i < len(rises):
        start = last = rises[i]
        i += 1
        while i < len(rises) and rises[i] - last <= HOLD:
            last = rises[i]
            i += 1
        end = last + HOLD
        if start < cycles:
            out.append((start, 1))
            out.append((min(end, cycles), 0))
    return out


def write_vcd(path, demod, cycles):
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! ir $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        last = None
        for cycle, level in demod:
            if level != last and cycle < cycles:
                f.write("#%d\n%d!\n" % (cycle, level))
                last = level
        f.write("#%d\n" % cycles)


def irmp_lib_dir():
    lib = "libirmp.dylib" if platform.system() == "Darwin" else "libirmp.so"
    for d in ([os.environ["SIRC_IRMP_LIB"]] if os.environ.get("SIRC_IRMP_LIB") else [HERE, DECODERS]):
        if os.path.isfile(os.path.join(d, lib)):
            return d
    return None


def run_decoder(decoder, demod, cycles):
    """The texts of a decoder's annotations on the demodulated line, in order."""
    env = dict(os.environ, SIGROKDECODE_DIR=DECODERS)
    lib = irmp_lib_dir()
    if lib:
        for var in ("LD_LIBRARY_PATH", "DYLD_LIBRARY_PATH"):
            env[var] = os.pathsep.join(p for p in (lib, os.environ.get(var)) if p)
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "ir.vcd")
        write_vcd(path, demod, cycles)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", decoder,
               "-A", decoder.split(":")[0], "--protocol-decoder-samplenum"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or "rror" in out.stderr:
        raise RuntimeError("sigrok-cli failed on %s: %s" % (decoder, " ".join(out.stderr.split())[:300]))
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append(m.group(3).strip())
    return found


def sirc_names():
    """The ir_sirc decoder's own table of devices and keys (its lists.py),
    for the name it prints after each frame."""
    scope = {}
    with open(os.path.join(DECODERS, "ir_sirc", "lists.py")) as f:
        exec(compile(f.read(), "lists.py", "exec"), scope)
    return scope["ADDRESSES"]


def sirc_wants(frames):
    """What sigrok's ir_sirc decoder prints for ideal frames, in its order:
    AGC, Pause, Start, each bit, Command, Address, Extended (20-bit only),
    and the device and key from its table."""
    table = sirc_names()
    out = []
    for f in frames:
        out += ["AGC", "Pause", "Start"] + [str(b) for b in f.bits()]
        out += ["Command: 0x%02X" % f.command, "Address: 0x%02X" % f.address]
        if f.nbits == 20:
            out.append("Extended: 0x%02X" % f.ext)
        names, keys = table.get((f.address, f.ext), (["Unknown Device: "], {}))
        out.append(names[0] + keys.get(f.command, "Unknown"))
    return out


def irmp_wants(frames):
    """What IRMP (sigrok's ir_irmp) prints for ideal frames 45 ms apart.

    IRMP reads a SIRC frame as up to 20 bits, least significant first: its
    command is the first 15 bits received (the command, then the address,
    then the extended byte's low bits), its address the bits from the 16th
    on, with the number of bits beyond 12 in its top byte. A frame whose
    IRMP command equals the frame before it (within 80 ms, always so here)
    is a repetition: IRMP drops the second and third of a row, which a
    remote sends for every key press, and reports the fourth and later,
    with the flag 'repeat' when its address also equals that of the last
    frame it reported. IRMP compares only its command here, so a frame that
    differs from the one before only in the extended byte's top five bits
    is dropped as a repetition too: IRMP's reading, kept as it is.
    Checked against IRMP by selftest.py."""
    out, last, last_addr, rep = [], None, None, 0
    for f in frames:
        value = sum(b << i for i, b in enumerate(f.bits()))
        command = value & 0x7FFF
        address = (value >> 15) | ((f.nbits - 12) << 8)
        rep = rep + 1 if command == last else 0
        last = command
        if rep in (1, 2):
            continue
        flag = "repeat" if rep and address == last_addr else "-"
        last_addr = address
        out.append("Protocol: SIRCS (1), Address 0x%04x, Command: 0x%04x, Flags: %s"
                   % (address, command, flag))
    return out


def check_decoders(frames, changes, cycles):
    errs = []
    demod = demodulate(changes, cycles)
    got = run_decoder("ir_sirc:polarity=active-high", demod, cycles)
    want = sirc_wants(frames)
    if got != want:
        n = next((i for i in range(min(len(got), len(want))) if got[i] != want[i]), min(len(got), len(want)))
        errs.append("ir_sirc: annotation %d is %r, wanted %r"
                    % (n, got[n] if n < len(got) else None, want[n] if n < len(want) else None))
    got = run_decoder("ir_irmp:polarity=active-high", demod, cycles)
    want = irmp_wants(frames)
    if got != want:
        n = next((i for i in range(min(len(got), len(want))) if got[i] != want[i]), min(len(got), len(want)))
        errs.append("ir_irmp: report %d is %r, wanted %r"
                    % (n, got[n] if n < len(got) else None, want[n] if n < len(want) else None))
    return errs


def judge(frames, sim_stdout, cycles):
    """Every objection to one run, each marked with the check that made it."""
    changes = p0_changes(sim_stdout)
    errs = ["waveform: " + e for e in check_waveform(frames, changes, cycles)]
    if changes and changes[0][0] == 0:
        errs += ["decoder: " + e for e in check_decoders(frames, changes, cycles)]
    return errs


def span(sim_stdout):
    moved = [c for c, _ in p0_changes(sim_stdout)[1:]]
    return moved[-1] - moved[0] if moved else None


# ------------------------------------------------------------------ running

def run_cycles(frames):
    """Long enough for the latest first frame and every frame 45 ms apart:
    the last frame then has at least 6.6 ms of silence after it."""
    return START_MAX + FRAME * len(frames)


def run_case(run_dir, args, frames):
    """(objections, span of P0's changes or None)."""
    words = tx_words(frames)
    cycles = run_cycles(frames)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in words))
        extra = []
        for i, a in enumerate(args):
            extra.append(os.path.join(run_dir, T1) if i and flag_name(args[i - 1]) == "thread1" else a)
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-tx", tx, "-cycles", str(cycles), "-inputs", "0xff"] + extra
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, cwd=run_dir)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])], None
    return judge(frames, out.stdout, cycles), span(out.stdout)


def random_frame(rng, nbits=None):
    nbits = nbits or rng.choice(FORMATS)
    return Frame(nbits, rng.randrange(128), rng.randrange(256 if nbits == 15 else 32),
                 rng.randrange(256) if nbits == 20 else None)


def cases_for(seed):
    """(name, frames): fixed cases, then seeded random ones."""
    fixed = [
        ("the task sheet's example", [Frame(12, 0x13, 0x04)]),
        ("all zeros, 12 bits: the shortest frame", [Frame(12, 0x00, 0x00)]),
        ("all ones, 20 bits: the longest frame", [Frame(20, 0x7F, 0x1F, 0xFF)]),
        ("all ones, 15 bits", [Frame(15, 0x7F, 0xFF)]),
        ("the task sheet's three formats", [Frame(12, 0x13, 0x04), Frame(15, 0x2A, 0x97),
                                            Frame(20, 0x39, 0x1A, 0xE2)]),
        ("alternating bits, each format", [Frame(12, 0x55, 0x0A), Frame(15, 0x2A, 0xAA),
                                           Frame(20, 0x55, 0x15, 0x55), Frame(12, 0x2A, 0x15)]),
        ("a key held: one frame four times", [Frame(12, 0x12, 0x04)] * 4),
        ("six frames, shortest and longest in turn",
         [Frame(12, 0, 0), Frame(20, 0x7F, 0x1F, 0xFF)] * 3),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, MAX_FRAMES) if n % 2 else rng.randint(1, 3)
        rand.append(("random %d" % n, [random_frame(rng) for _ in range(count)]))
    return fixed + rand


def setup_problems(run_dir):
    """(problems, run_args)."""
    setup, args = [], []
    if shutil.which("sigrok-cli") is None:
        setup.append("sigrok-cli is not installed")
    for d in ("ir_sirc", "ir_irmp"):
        if not os.path.isdir(os.path.join(DECODERS, d)):
            setup.append("decoder %s not in %s (run test/extra_decoders.sh)" % (d, DECODERS))
    if irmp_lib_dir() is None:
        setup.append("the IRMP library is missing (run build_irmp.sh, or set SIRC_IRMP_LIB)")
    for name in ("pe_sim", NAME + ".s", "run_args.txt"):
        if not os.path.exists(os.path.join(run_dir, name)):
            setup.append("%s is missing from %s" % (name, run_dir))
    if not setup:
        try:
            with open(os.path.join(run_dir, "run_args.txt")) as f:
                lines = [l for l in f.read().splitlines() if l.strip()]
            if len(lines) > 1:
                setup.append("run_args.txt must be one line")
            args = shlex.split(" ".join(lines))
        except (OSError, ValueError) as e:
            setup.append("run_args.txt: %s" % e)
        problem, mode = args_problem(args, run_dir)
        if problem:
            setup.append(problem)
        elif mode != "pp":
            setup.append("P0 must be push-pull (-mode 0=pp), not %s" % mode)
    return setup, args


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    run_dir = os.path.abspath(argv[1])
    seed = int(argv[2]) if len(argv) > 2 else 1
    setup, args = setup_problems(run_dir)
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    for n, (name, frames) in enumerate(cases_for(seed)):
        try:
            errs, sp = run_case(run_dir, args, frames)
        except Exception as e:  # never report a pass because the judge fell over
            errs, sp = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (sum(f.payload_bytes() for f in frames), sp)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d frame%s): %s"
              % (n, name, len(frames), "" if len(frames) == 1 else "s", status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
