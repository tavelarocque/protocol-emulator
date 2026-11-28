#!/usr/bin/env python3
"""Hidden acceptance test for the blind DShot600 transmitter firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (dshot.s, run_args.txt) and pe_sim, which may be a
wrapper script: it is always invoked as RUN_DIR/pe_sim. The task sheet fixes
what the TX words mean, and this test builds them itself.

For each case (a list of frames, each a value 0 to 2047 and a telemetry bit)
the test
  1. builds the TX words the task sheet defines: one word per frame, bits
     10..0 the value, bit 15 the telemetry bit, the rest 0,
  2. runs RUN_DIR/pe_sim on RUN_DIR/dshot.s with those words and the flags
     in run_args.txt (only -config and -mode; -mode 0=pp required),
  3. turns the printed changes of P0 into a logic capture, one sample per
     core clock cycle at 48 MHz, exactly as printed, the start-up level
     included. The capture is written as a sigrok session file (srzip)
     directly: the DShot decoder reads the sample rate in start(), which
     sigrok-cli 0.7.2 gives it only from a session file, and a VCD cannot
     say 48 MHz (its time unit is 1, 10 or 100 ns, ps and so on, and one
     cycle, 20.83 ns, is none of them),
  4. has the DShot decoder by hyp0dermik (DShot600, not bidirectional), from
     the extra decoders folder, read it, and requires its annotations to be
     exactly, frame after frame, the 16 bits, the value ("%04d") and
     "Calc CRC: c TXed CRC:c" with c the checksum the sheet defines, with
     nothing extra and no "CRC INVALID",
  5. checks, from the pin changes themselves, what the decoder does not: P0
     driven low by cycle 100, the first frame's rise between cycle 480 and
     4800, 32 transitions a frame each within +-2 cycles of its ideal place
     counted from the frame's first rise, the pause between frames 240 to
     4800 cycles, and silence and a low line after the last frame.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<payload bytes> cycles=<cycles from P0's first change to its last>
(none if no case passed; a frame's payload is counted as 1.5 bytes, its 12
bits, rounded down over the case), and a last line, ACCEPT PASS or ACCEPT
FAIL. The exit status is 0 only on a full pass. Python standard library and
sigrok-cli only. Written apart from the firmware and kept from its author."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import zipfile

sys.dont_write_bytecode = True

DECODERS = os.environ.get(
    "DSHOT_DECODERS",
    "/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4/scratchpad/flexB/decoders_extra")
CLOCK_HZ = 48_000_000        # core clock: one cycle = 1/48 us
BIT = 80                     # cycles a bit period (600 kbit/s)
HIGH = {0: 30, 1: 60}        # cycles high for a 0 (625 ns) and a 1 (1250 ns)
FRAME = 16 * BIT             # 1280 cycles a frame
TOL = 2                      # cycles an edge may be from its ideal place
GAP_MIN = 240                # pause after a frame's last bit period, at least
GAP_MAX = 4800               # and at most
LOW_BY = 100                 # P0 must be driven low by this cycle
START_MIN = 480              # the first frame's first rise, not before this cycle
START_MAX = 4800             # and not after this one
MAX_FRAMES = 8               # frames in one run
TELEMETRY = 1 << 15          # bit 15 of a TX word
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")  # pe_sim run's
SPLIT = 2 * BIT              # more silence than this between two edges ends a
                             # frame (inside one the most is 50 cycles)
PIN = 0                      # P0
DECODER = "dshot:din=P0:dshot_rate=600:bidir=False"
ANNOTATIONS = "dshot=bit:cmd:throttle:checksum:errors"


# ---------------------------------------------------------------- the code

def checksum(value, telemetry):
    """The exclusive or of the three nibbles of V = value x 2 + telemetry."""
    v = (value << 1) | telemetry
    return (v ^ (v >> 4) ^ (v >> 8)) & 0xF


def frame_bits(value, telemetry):
    """The 16 bits of a frame, first sent first."""
    word = (((value << 1) | telemetry) << 4) | checksum(value, telemetry)
    return [(word >> k) & 1 for k in range(15, -1, -1)]


def ideal_offsets(bits):
    """The frame's 32 edges, in cycles after its first rise: the rise of bit
    k at 80k, its fall 30 or 60 cycles later."""
    out = []
    for k, b in enumerate(bits):
        out += [BIT * k, BIT * k + HIGH[b]]
    return out


def decoder_wants(value, telemetry):
    """The DShot decoder's annotations for one correct frame, in order: each
    bit as it ends, then the value (as a command below 48, a throttle from 48,
    the same text either way), then the checksum it computed beside the one
    it read."""
    c = checksum(value, telemetry)
    return ([str(b) for b in frame_bits(value, telemetry)]
            + ["%04d" % value, "Calc CRC: %04d TXed CRC:%04d" % (c, c)])


# ------------------------------------------------------- the host interface

def tx_words(frames):
    """The TX words of one run, as the task sheet defines them: one word per
    frame, the value in bits 10..0, the telemetry bit in bit 15, the rest 0.
    Payload only: no checksum, nothing about the line."""
    return [value | (TELEMETRY if telemetry else 0) for value, telemetry in frames]


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else (pe_sim takes any unambiguous prefix of a flag's name). It
    must make P0 push-pull."""
    i, modes = 0, {}
    while i < len(args):
        name = args[i][1:] if args[i].startswith("-") else None
        hits = [name] if name in SIM_FLAGS else [f for f in SIM_FLAGS if name and f.startswith(name)]
        if hits == ["tx"] or hits == ["cycles"]:
            return "run_args.txt must not give -%s: the test does" % hits[0]
        if len(hits) != 1 or hits[0] not in ("config", "mode"):
            return "run_args.txt may hold only -config and -mode flags, not %r" % args[i]
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        if hits[0] == "mode":
            pin, _, mode = args[i + 1].partition("=")
            modes[pin.strip()] = mode.strip()
        i += 2
    if modes.get("0") != "pp":
        return "run_args.txt must make P0 push-pull (-mode 0=pp)"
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


def write_srzip(path, changes, cycles):
    """A sigrok session file of P0, one sample per cycle 0 to cycles - 1,
    sample c being the level printed for cycle c (held until the next line),
    laid out as sigrok-cli 0.7.2's own srzip output is."""
    samples = bytearray(cycles)
    for n, (cycle, level) in enumerate(changes):
        end = changes[n + 1][0] if n + 1 < len(changes) else cycles
        lo, hi = max(0, cycle), min(cycles, end)
        if level and hi > lo:
            samples[lo:hi] = b"\x01" * (hi - lo)
    metadata = ("[global]\nsigrok version=0.5.2\n\n[device 1]\ncapturefile=logic-1\n"
                "total probes=1\nsamplerate=%d MHz\ntotal analog=0\nprobe1=P0\nunitsize=1\n"
                % (CLOCK_HZ // 1_000_000))
    with zipfile.ZipFile(path, "w") as z:
        z.writestr("version", "2", compress_type=zipfile.ZIP_STORED)
        z.writestr("metadata", metadata, compress_type=zipfile.ZIP_DEFLATED)
        z.writestr("logic-1-1", bytes(samples), compress_type=zipfile.ZIP_DEFLATED)


def sigrok_annotations(changes, cycles):
    """The DShot decoder on the capture: its annotations' texts, in order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "p0.sr")
        write_srzip(path, changes, cycles)
        cmd = ["sigrok-cli", "-i", path, "-P", DECODER, "-A", ANNOTATIONS,
               "--protocol-decoder-samplenum"]
        env = dict(os.environ, SIGROKDECODE_DIR=DECODERS, PYTHONDONTWRITEBYTECODE="1")
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or out.stderr.strip():
        raise RuntimeError("sigrok-cli failed: " + (out.stderr.strip() or "status %d" % out.returncode)[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append(m.group(3).strip())
    return found


# ------------------------------------------------------------ the two checks

def check_decoder(frames, changes, cycles):
    """The decoder's annotations must be the wanted frames' and nothing else."""
    got = sigrok_annotations(changes, cycles)
    want = [a for value, telemetry in frames for a in decoder_wants(value, telemetry)]
    if got == want:
        return []
    errs = []
    if "CRC INVALID" in got:
        frame = sum(1 for a in got[:got.index("CRC INVALID")] if a.startswith("Calc CRC")) - 1
        errs.append("the decoder found a checksum it calls invalid (frame %d)" % frame)
    per = len(decoder_wants(0, 0))
    i = next((i for i in range(min(len(got), len(want))) if got[i] != want[i]), min(len(got), len(want)))
    frame, place = divmod(i, per)
    if i < len(want):
        what = ("bit %d" % place if place < 16 else "the value" if place == 16 else "the checksum")
        errs.append("frame %d: %s decoded as %r, wanted %r"
                    % (frame, what, got[i] if i < len(got) else "nothing", want[i]))
    else:
        errs.append("%d annotations more than the wanted frames give, from %r"
                    % (len(got) - len(want), got[i]))
    return errs


def check_waveform(frames, changes, cycles):
    """The limits of the task sheet that the decoder does not hold to."""
    errs = []
    if not changes or changes[0][0] != 0:
        return ["no level for P0 at cycle 0 in the simulator's output"]
    edges = changes[1:]
    if changes[0][1] == 1:
        if not edges or edges[0][0] > LOW_BY:
            return ["P0 is not driven low by cycle %d" % LOW_BY]
        edges = edges[1:]
    groups = []
    for c, level in edges:
        if groups and c - groups[-1][-1][0] <= SPLIT:
            groups[-1].append((c, level))
        else:
            groups.append([(c, level)])
    if len(groups) != len(frames):
        errs.append("%d separate bursts of transitions on P0, wanted %d frames"
                    % (len(groups), len(frames)))
    prev_end = None
    for k, (g, (value, telemetry)) in enumerate(zip(groups, frames)):
        want = ideal_offsets(frame_bits(value, telemetry))
        got = [c - g[0][0] for c, _ in g]
        # Edges alternate in level by construction (p0_changes keeps changes
        # only), so the first being a rise fixes every one.
        if g[0][1] != 1:
            errs.append("frame %d: begins with a fall, not a rise" % k)
        for i, (a, w) in enumerate(zip(got, want)):
            if abs(a - w) > TOL:
                errs.append("frame %d: %s of bit %d is %d cycles after the frame's first rise, "
                            "ideal %d (limit +-%d)" % (k, "rise" if i % 2 == 0 else "fall",
                                                      i // 2, a, w, TOL))
                break
        else:
            if len(got) != len(want):
                errs.append("frame %d: %d transitions, wanted %d" % (k, len(got), len(want)))
        start = g[0][0]
        if k == 0:
            if start < START_MIN:
                errs.append("the first frame begins at cycle %d, not before %d allowed" % (start, START_MIN))
            elif start > START_MAX:
                errs.append("the first frame begins at cycle %d, limit %d" % (start, START_MAX))
        else:
            gap = start - prev_end
            if gap < GAP_MIN:
                errs.append("pause before frame %d is %d cycles, at least %d wanted" % (k, gap, GAP_MIN))
            elif gap > GAP_MAX:
                errs.append("pause before frame %d is %d cycles, at most %d allowed" % (k, gap, GAP_MAX))
        prev_end = start + FRAME
    if changes[-1][1] != 0:
        errs.append("P0 is high at the end of the run")
    if groups and len(groups) == len(frames) and cycles - prev_end < GAP_MIN:
        errs.append("the run ended %d cycles after the last frame, too soon to see the silence"
                    % (cycles - prev_end))
    return errs


def judge(frames, sim_stdout, cycles):
    """Every objection to one run, each marked with the check that made it."""
    changes = p0_changes(sim_stdout)
    errs = ["waveform: " + e for e in check_waveform(frames, changes, cycles)]
    if changes and changes[0][0] == 0:
        errs += ["decoder: " + e for e in check_decoder(frames, changes, cycles)]
    return errs


# ------------------------------------------------------------------ running

def run_cycles(frames):
    """As the task sheet says: 4800, plus 6080 for each frame."""
    return START_MAX + len(frames) * (FRAME + GAP_MAX)


def run_case(run_dir, args, frames):
    """(objections, cycles from P0's first change to its last or None)."""
    words = tx_words(frames)
    cycles = run_cycles(frames)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in words))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "dshot.s"),
               "-tx", tx, "-cycles", str(cycles)] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])], None
    moved = [c for c, _ in p0_changes(out.stdout)[1:]]
    return judge(frames, out.stdout, cycles), (moved[-1] - moved[0] if moved else None)


def cases_for(seed):
    """(name, frames): fixed cases, then seeded random ones."""
    fixed = [
        ("disarm, value 0", [(0, 0)]),
        ("full throttle, every value bit 1", [(2047, 0)]),
        ("the task sheet's two examples", [(1500, 0), (10, 1)]),
        ("telemetry bit alone, and with every value bit", [(0, 1), (2047, 1)]),
        ("the last command and the first throttle", [(47, 0), (48, 1)]),
        ("alternating bits, both phases", [(0x555, 0), (0x2AA, 1), (0x555, 1), (0x2AA, 0)]),
        ("eight frames, one value bit each", [(1 << k, k % 2) for k in (10, 9, 7, 6, 4, 3, 1, 0)]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, MAX_FRAMES)
        rand.append(("random %d" % n,
                     [(rng.randrange(2048), rng.randrange(2)) for _ in range(count)]))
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
    if not os.path.isfile(os.path.join(DECODERS, "dshot", "pd.py")):
        setup.append("the DShot decoder is not in %s" % DECODERS)
    for name in ("pe_sim", "dshot.s", "run_args.txt"):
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
            rate = (len(frames) * 12 // 8, span)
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
