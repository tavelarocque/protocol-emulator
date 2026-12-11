#!/usr/bin/env python3
"""Hidden acceptance test for the blind SAE J1850 VPW transmitter firmware
(census round 3, Part A, decoder `sae_j1850_vpw` from sigrok's newer
decoder source, the folder test/extra_decoders that the repository's
test/extra_decoders.sh builds).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (j1850_vpw.s, run_args.txt, optionally
j1850_vpw_t1.s) and pe_sim, which may be a wrapper script: it is always
invoked as RUN_DIR/pe_sim. The task sheet fixes what the TX words mean, and
this test builds them itself.

For each case (a list of frames, each a list of the bytes the host gives:
the 3-byte header and 1 to 8 data bytes) the test
  1. builds the TX words the task sheet defines: one word per byte, bits
     7..0 the byte, bit 8 set on the last byte of a frame, the rest 0,
  2. runs RUN_DIR/pe_sim on RUN_DIR/j1850_vpw.s with those words and the
     arguments in run_args.txt, from RUN_DIR,
  3. turns the printed changes of P0 (push-pull: the register is the wire)
     into a logic capture, one sample per core clock cycle (10 MHz), exactly
     as printed, the start-up level included,
  4. has sigrok's sae_j1850_vpw decoder read it and requires, for every
     frame in order and nothing else: "1x SOF", every byte of the frame
     followed by its CRC-8 (computed here, SAE J1850's), "EOF"; and in the
     decoder's fields the header, mode, data and the CRC as the checksum;
     no warning and nothing on sigrok-cli's error output,
  5. checks, from the pin changes themselves, what the decoder does not:
     P0 driven low (passive) by cycle 100, every SOF 198 to 202 us, every
     short symbol 62 to 66 us, every long one 126 to 130 us (the J1850
     transmitter limits), exactly the right number of symbols, the first
     SOF between cycle 4000 and 20000, at least 300 us (IFS) and at most
     2 ms of passive bus between frames, silence after the last frame, and
     no word pushed to the host.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<host bytes> cycles=<cycles from P0's first change to its last>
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

NAME = "j1850_vpw"
HERE = os.path.dirname(os.path.abspath(__file__))
# The repository's extra decoders (test/extra_decoders.sh builds them). This
# folder is REPO/flex/census3/A/j1850_vpw/hidden; the environment variable
# overrides the default.
EXTRA_DIR = os.environ.get("SIGROK_EXTRA_DECODERS") or os.path.normpath(
    os.path.join(HERE, "..", "..", "..", "..", "..", "test", "extra_decoders"))

CLOCK_HZ = 10_000_000        # core clock: one cycle = 100 ns
US = CLOCK_HZ // 1_000_000   # 10 cycles a microsecond
SHORT = (62 * US, 64 * US, 66 * US)     # min, nominal, max: short symbol
LONG = (126 * US, 128 * US, 130 * US)   # long symbol
SOF = (198 * US, 200 * US, 202 * US)    # start of frame
IFS_MIN = 300 * US           # passive bus between frames, at least
GAP_MAX = 20_000             # and at most (2 ms): the test's bound
LOW_BY = 100                 # P0 driven low (passive) by this cycle
START_MIN = 4_000            # the first SOF's rise, not before this cycle
START_MAX = 20_000           # and not after this one
TAIL_MIN = IFS_MIN           # passive bus seen after the last frame
MIN_BYTES, MAX_BYTES = 4, 11  # host bytes in a frame: 3 header + 1..8 data
MAX_FRAMES = 6
LAST = 0x100                 # bit 8 of a TX word: the last byte of a frame
SPLIT = 2_500                # more than this between two edges ends a frame
                             # (inside one the most is an SOF, 2020)
PIN = 0                      # P0
DECODER = "sae_j1850_vpw:data=P0"
ROWS_BYTES = "sae_j1850_vpw=sof:byte:ifs:warn"
ROWS_FIELDS = "sae_j1850_vpw=prio:dest:src:mode:data:csum:warn"

# pe_sim run's flags; a hand-in may give the first group, the test gives
# the second, and nothing else is allowed.
HANDIN_FLAGS = ("config", "mode", "sampler", "bypass", "config1", "thread1")
TEST_FLAGS = ("tx", "tx1", "cycles", "inputs", "stimulus")
ALL_FLAGS = HANDIN_FLAGS + TEST_FLAGS + ("lines", "help")


# ---------------------------------------------------------------- the code

def crc8(data):
    """SAE J1850's CRC-8: polynomial x^8 + x^4 + x^3 + x^2 + 1, register
    from all ones, bytes most significant bit first, the complement sent."""
    reg = 0xFF
    for byte in data:
        for k in range(7, -1, -1):
            top = ((reg >> 7) ^ (byte >> k)) & 1
            reg = (reg << 1) & 0xFF
            if top:
                reg ^= 0x1D
    return reg ^ 0xFF


def frame_bits(frame):
    """The bits after the SOF: the frame's bytes, then its CRC, each most
    significant bit first."""
    return [(b >> k) & 1 for b in list(frame) + [crc8(frame)] for k in range(7, -1, -1)]


def symbol_limits(frame):
    """(min, nominal, max) of every pulse of a frame, the SOF first. Symbol
    k after the SOF is passive (low) when k is even and active (high) when
    k is odd; a 0 is passive short or active long, a 1 passive long or
    active short. So a symbol is short exactly when its bit equals k mod 2."""
    return [SOF] + [SHORT if b == k % 2 else LONG for k, b in enumerate(frame_bits(frame))]


def decoder_wants(frames):
    """What the decoder prints for the frames, on the two sets of rows."""
    rows, fields = [], []
    for f in frames:
        allb = list(f) + [crc8(f)]
        rows += ["1x SOF"] + ["%02x" % b for b in allb] + ["EOF"]
        fields += ["%02x" % b for b in f[:4]]
        if len(f) > 4:
            fields.append(" ".join("%02x" % b for b in f[4:]))
        fields.append("%02x" % crc8(f))
    return rows, fields


# ------------------------------------------------------- the host interface

def tx_words(frames):
    """The TX words of one run, as the task sheet defines them: one word per
    byte in order, the byte in bits 7..0, bit 8 set on the last byte of each
    frame, every other bit 0. Payload only: no CRC, nothing about the line."""
    words = []
    for frame in frames:
        for i, byte in enumerate(frame):
            words.append(byte | (LAST if i == len(frame) - 1 else 0))
    return words


def resolve_flag(arg):
    """pe_sim's flag for an argument (an exact name, or an unambiguous
    prefix), or None."""
    if not arg.startswith("-") or len(arg) < 2:
        return None
    name = arg[1:]
    if name in ALL_FLAGS:
        return name
    hits = [f for f in ALL_FLAGS if f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def args_problem(args, run_dir):
    """run_args.txt may hold -config, -mode, -sampler, -bypass, -config1 and
    -thread1 j1850_vpw_t1.s, each with a value, and nothing else; P0 must
    end up push-pull."""
    i, p0 = 0, "in"
    while i < len(args):
        flag = resolve_flag(args[i])
        if flag in TEST_FLAGS:
            return "run_args.txt must not give -%s: the test does" % flag
        if flag not in HANDIN_FLAGS:
            return "run_args.txt may not hold %r" % args[i]
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        value = args[i + 1]
        if flag == "thread1":
            if value not in (NAME + "_t1.s", "./" + NAME + "_t1.s"):
                return "run_args.txt: -thread1 must name %s_t1.s" % NAME
            if not os.path.exists(os.path.join(run_dir, NAME + "_t1.s")):
                return "%s_t1.s is missing" % NAME
        if flag == "mode":
            m = re.fullmatch(r"\s*(\d+)\s*=\s*(\w+)\s*", value)
            if m and int(m.group(1)) == PIN:
                p0 = m.group(2)
        i += 2
    if p0 != "pp":
        return "P0 must be push-pull (-mode 0=pp)"
    return None


# ------------------------------------------------- from pe_sim to a capture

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


def rx_lines(sim_stdout):
    return [l for l in sim_stdout.splitlines() if l.split()[:1] in (["rx"], ["rx1"])]


def write_vcd(path, changes, cycles):
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! P0 $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        for cycle, level in changes:
            if cycle < cycles:
                f.write("#%d\n%d!\n" % (cycle, level))
        f.write("#%d\n" % cycles)


def sigrok_texts(changes, cycles, rows):
    """(annotation texts in order, sigrok-cli's error output)."""
    env = dict(os.environ, SIGROKDECODE_DIR=EXTRA_DIR)
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "p0.vcd")
        write_vcd(path, changes, cycles)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER,
               "-A", rows, "--protocol-decoder-samplenum"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    err = " ".join(out.stderr.split())
    if out.returncode != 0:
        err = ("sigrok-cli exited with status %d: " % out.returncode) + err
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append(m.group(3).strip())
    return found, err


# ------------------------------------------------------------ the two checks

def first_difference(got, want):
    n = min(len(got), len(want))
    i = next((i for i in range(n) if got[i] != want[i]), n)
    g = got[i] if i < len(got) else "nothing"
    w = want[i] if i < len(want) else "nothing"
    return "annotation %d is %r, wanted %r (%d annotations, wanted %d)" % (i, g, w, len(got), len(want))


def check_decoder(frames, changes, cycles):
    """The decoded frames must be the wanted ones and nothing else."""
    errs = []
    want_rows, want_fields = decoder_wants(frames)
    for rows, want in ((ROWS_BYTES, want_rows), (ROWS_FIELDS, want_fields)):
        got, err = sigrok_texts(changes, cycles, rows)
        if err:
            errs.append("sigrok-cli said: %s" % err[:200])
        if got != want:
            errs.append(first_difference(got, want))
        if errs:
            break
    return errs


def where(frame, i):
    """Pulse i of a frame (0 is the SOF), in words."""
    if i == 0:
        return "the SOF"
    k = i - 1
    nbytes = len(frame)
    byte = k // 8
    name = "the CRC" if byte == nbytes else "byte %d" % byte
    return "symbol %d (bit %d of %s, %s)" % (k, 7 - k % 8, name, "passive" if k % 2 == 0 else "active")


def check_waveform(frames, changes, cycles):
    """The limits of the task sheet that the decoder does not hold to."""
    errs = []
    if not changes or changes[0][0] != 0:
        return ["no level for P0 at cycle 0 in the simulator's output"]
    edges = [c for c, _ in changes[1:]]
    if changes[0][1] == 1:
        if not edges or edges[0] > LOW_BY:
            return ["P0 is not driven low by cycle %d" % LOW_BY]
        edges = edges[1:]
    groups = []
    for e in edges:
        if groups and e - groups[-1][-1] <= SPLIT:
            groups[-1].append(e)
        else:
            groups.append([e])
    if len(groups) != len(frames):
        errs.append("%d separate bursts of edges on P0, wanted %d frames" % (len(groups), len(frames)))
    prev_end = None
    for k, (g, frame) in enumerate(zip(groups, frames)):
        limits = symbol_limits(frame)
        widths = [b - a for a, b in zip(g, g[1:])]
        for i, (w, (lo, nom, hi)) in enumerate(zip(widths, limits)):
            if not lo <= w <= hi:
                errs.append("frame %d: %s lasts %d cycles, wanted %d to %d"
                            % (k, where(frame, i), w, lo, hi))
                break
        else:
            if len(widths) != len(limits):
                errs.append("frame %d: %d pulses, wanted %d (the SOF and %d symbols)"
                            % (k, len(widths), len(limits), len(limits) - 1))
        if k == 0:
            if g[0] < START_MIN:
                errs.append("the first SOF begins at cycle %d, not before %d allowed" % (g[0], START_MIN))
            elif g[0] > START_MAX:
                errs.append("the first SOF begins at cycle %d, limit %d" % (g[0], START_MAX))
        else:
            gap = g[0] - prev_end
            if gap < IFS_MIN:
                errs.append("passive bus before frame %d is %d cycles, at least %d wanted" % (k, gap, IFS_MIN))
            elif gap > GAP_MAX:
                errs.append("passive bus before frame %d is %d cycles, at most %d allowed" % (k, gap, GAP_MAX))
        prev_end = g[-1]
    if changes[-1][1] != 0:
        errs.append("P0 is high (active) at the end of the run")
    if prev_end is not None and len(groups) == len(frames) and cycles - prev_end < TAIL_MIN:
        errs.append("the run ended %d cycles after the last frame, too soon to see the end"
                    % (cycles - prev_end))
    return errs


def judge(frames, sim_stdout, cycles):
    """Every objection to one run, each marked with the check that made it."""
    changes = p0_changes(sim_stdout)
    errs = ["waveform: " + e for e in check_waveform(frames, changes, cycles)]
    rx = rx_lines(sim_stdout)
    if rx:
        errs.append("waveform: the firmware pushed %d word(s) to the host (%s), none wanted"
                    % (len(rx), rx[0]))
    if changes and changes[0][0] == 0:
        errs += ["decoder: " + e for e in check_decoder(frames, changes, cycles)]
    return errs


# ------------------------------------------------------------------ running

def frame_cycles(frame):
    """A frame's nominal length, from the SOF's rise to its last symbol's end."""
    return sum(nom for _, nom, _ in symbol_limits(frame))


def run_cycles(frames):
    """20000, plus, for each frame, 20000 and its nominal length."""
    return START_MAX + sum(frame_cycles(f) + GAP_MAX for f in frames)


def run_case(run_dir, args, frames):
    """(objections, cycles from P0's first change to its last or None)."""
    words = tx_words(frames)
    cycles = run_cycles(frames)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in words))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-tx", tx, "-cycles", str(cycles)] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, cwd=run_dir)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])], None
    moved = [c for c, _ in p0_changes(out.stdout)[1:]]
    return judge(frames, out.stdout, cycles), (moved[-1] - moved[0] if moved else None)


def random_frame(rng, longest):
    """A frame the sheet allows: a 3-byte header whose first byte has H = 0
    (bit 4, a 3-byte header) and K = 1 (bit 3, no in-frame response), a
    mode byte other than 0x01, then data."""
    n = rng.randint(MIN_BYTES, longest)
    f = [rng.randrange(256) for _ in range(n)]
    f[0] = (f[0] & ~0x10) | 0x08
    while f[3] == 0x01:
        f[3] = rng.randrange(256)
    return f


def cases_for(seed):
    """(name, frames): fixed cases, then seeded random ones."""
    fixed = [
        ("the task sheet's example", [[0x48, 0x6B, 0x10, 0x41, 0x00]]),
        ("the task sheet's words", [[0x48, 0x6B, 0x10, 0x41, 0x00],
                                    [0x6C, 0x10, 0xF1, 0x22, 0x11, 0x9A]]),
        ("shortest frames, mostly zeros and mostly ones", [[0x08, 0x00, 0x00, 0x00],
                                                           [0xEF, 0xFF, 0xFF, 0xFF]]),
        ("longest frame", [[0xC8, 0x33, 0xA7, 0x5E] + [(k * 53 + 7) & 0xFF for k in range(7)]]),
        ("alternating bits", [[0x4A, 0x55, 0xAA, 0x55, 0xAA, 0x55, 0xAA, 0x55, 0xAA, 0x55, 0xAA]]),
        ("six short frames", [[0x08 | (k << 5), k, 0xF0 + k, 0x02 + k] for k in range(6)]),
    ]
    for _, frames in fixed:
        for f in frames:
            assert MIN_BYTES <= len(f) <= MAX_BYTES and f[0] & 0x18 == 0x08 and f[3] != 0x01
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, MAX_FRAMES)
        longest = MAX_BYTES if n % 2 else 6
        rand.append(("random %d" % n, [random_frame(rng, longest) for _ in range(count)]))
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
    if not os.path.isdir(os.path.join(EXTRA_DIR, "sae_j1850_vpw")):
        setup.append("the decoder sae_j1850_vpw is not in %s (run test/extra_decoders.sh, "
                     "or set SIGROK_EXTRA_DECODERS)" % EXTRA_DIR)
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
        problem = args_problem(args, run_dir)
        if problem:
            setup.append(problem)
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    for n, (name, frames) in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, frames)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (sum(len(f) for f in frames), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        size = sum(len(f) for f in frames)
        print("case %d (%s: %d frame%s, %d byte%s): %s"
              % (n, name, len(frames), "" if len(frames) == 1 else "s",
                 size, "" if size == 1 else "s", status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
