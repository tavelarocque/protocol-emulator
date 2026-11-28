#!/usr/bin/env python3
"""Hidden acceptance test for the blind SBUS transmitter firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (sbus.s, run_args.txt) and pe_sim, which may be a
wrapper script: it is always invoked as RUN_DIR/pe_sim. The task sheet fixes
what the TX words mean, and this test builds them itself.

For each case (a list of SBUS frames, each 16 channels of 11 bits and four
flags) the test
  1. builds the TX words the task sheet defines: per frame 16 channel words
     (bits 10..0) and one flags word (bit 0 ch17, bit 1 ch18, bit 2 frame
     lost, bit 3 failsafe), nothing else,
  2. runs RUN_DIR/pe_sim on RUN_DIR/sbus.s with those words, after checking
     run_args.txt (only -config and -mode; P0 push-pull; no other pin made
     an output),
  3. turns the printed changes of P0 into a logic capture (a VCD file, one
     sample per core clock cycle, 10 MHz), exactly as printed, the start-up
     level included,
  4. has sigrok-cli's `uart` decoder (100000 baud, even parity, 2 stop
     bits, RX inverted) with `sbus_futaba` stacked on it read it, from the
     decoders named by SBUS_DECODERS (default: the copy that
     test/extra_decoders.sh fetches), and requires the SBUS annotations to
     be exactly the wanted frames' fields, in order, nothing extra, no
     warning; the UART data bytes to be exactly the frames' 25 bytes each;
     and no UART warning, parity error or break,
  5. checks, from the pin changes themselves, what the decoders do not: P0
     driven low by cycle 100, the first frame between cycle 5000 and 70000,
     every transition within +-2 cycles of its ideal place counted from its
     frame's first rise (so the bytes are back to back), the exact number
     of transitions per frame, 70000 to 140000 cycles from one frame's
     first rise to the next, and silence after the last frame.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<payload bytes> cycles=<cycles from P0's first change to its last>
(none if no case passed), and a last line, ACCEPT PASS or ACCEPT FAIL. The
payload bytes of a frame are its 23 bytes of channels and flags (bytes 1 to
23). The exit status is 0 only on a full pass. Python standard library and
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
    "SBUS_DECODERS",
    "/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4/scratchpad/flexB/decoders_extra")

CLOCK_HZ = 10_000_000        # core clock: one cycle = 100 ns
BAUD = 100_000               # SBUS bit rate
BIT = CLOCK_HZ // BAUD       # 100 cycles a bit
BYTE_BITS = 12               # start, 8 data, even parity, 2 stop
FRAME_BYTES = 25
FRAME_BITS = FRAME_BYTES * BYTE_BITS   # 300 bits, 30000 cycles
TOL = 2                      # cycles a transition may be from its ideal place
PERIOD_MIN = 70_000          # first rise to next first rise, at least (7 ms)
PERIOD_MAX = 140_000         # and at most (14 ms)
LOW_BY = 100                 # P0 must be driven low by this cycle
START_MIN = 5_000            # the first frame's first rise, not before this cycle
START_MAX = 70_000           # and not after this one
MAX_FRAMES = 5               # frames in one run
HEADER, FOOTER = 0x0F, 0x00
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")  # pe_sim run's
SPLIT = 2_000                # more silence than this between two transitions
                             # ends a frame (inside one the most is 10 bits)
PIN = 0                      # P0
UART = "uart:rx=P0:baudrate=100000:parity=even:stop_bits=2.0:invert_rx=yes"
ANNOTATIONS = "sbus_futaba,uart=rx-data:rx-warnings:rx-breaks:rx-parity-err"


# ---------------------------------------------------------------- the frame
#
# A frame is (channels, flags): 16 values 0..2047, and the four flags
# (ch17, ch18, frame lost, failsafe) as 0 or 1 each.

def frame_bytes(frame):
    """The 25 bytes of an SBUS frame: header, the channels packed least
    significant bit first, the flags byte, the footer."""
    channels, flags = frame
    field = [(v >> j) & 1 for v in channels for j in range(11)]
    packed = [sum(field[8 * i + k] << k for k in range(8)) for i in range(22)]
    flag_byte = sum(f << k for k, f in enumerate(flags))
    return [HEADER] + packed + [flag_byte, FOOTER]


def logical_bits(frame):
    """The frame's 300 bits as a UART sends them (before the inversion)."""
    out = []
    for b in frame_bytes(frame):
        data = [(b >> k) & 1 for k in range(8)]
        out += [0] + data + [sum(data) & 1] + [1, 1]
    return out


def ideal_offsets(frame):
    """Where the transitions of a frame belong, in cycles after its first:
    the wire level of every bit (inverted), low before and after the frame,
    a transition wherever two neighbouring bits differ."""
    wire = [0] + [1 - b for b in logical_bits(frame)] + [0]
    at = [i * BIT for i in range(len(wire) - 1) if wire[i] != wire[i + 1]]
    return [a - at[0] for a in at]


def decoder_wants(frame):
    """sbus_futaba's annotations for one frame: the header, the 16
    proportional values, digital 17 and 18, frame lost, failsafe, the
    footer."""
    channels, flags = frame
    return (["0x%02x" % HEADER] + ["%d" % v for v in channels]
            + ["%d" % f for f in flags] + ["0x%02x" % FOOTER])


def uart_wants(frame):
    return ["%02X" % b for b in frame_bytes(frame)]


# ------------------------------------------------------- the host interface

def tx_words(frames):
    """The TX words of one run, as the task sheet defines them: per frame 16
    channel words (bits 10..0) and one flags word (bit 0 ch17, bit 1 ch18,
    bit 2 frame lost, bit 3 failsafe). Payload only: nothing about the line."""
    words = []
    for channels, flags in frames:
        assert len(channels) == 16 and all(0 <= v < 2048 for v in channels)
        assert len(flags) == 4 and all(f in (0, 1) for f in flags)
        words += list(channels)
        words.append(sum(f << k for k, f in enumerate(flags)))
    return words


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else (pe_sim takes any unambiguous prefix of a flag's name). P0
    must be push-pull and no other pin an output."""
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
            m = re.fullmatch(r"([0-7])=(pp|od|in)", args[i + 1])
            if not m:
                return "run_args.txt: -mode %r is not P=pp|od|in" % args[i + 1]
            modes[int(m.group(1))] = m.group(2)
        i += 2
    if modes.get(PIN) != "pp":
        return "run_args.txt must make P0 push-pull (-mode 0=pp)"
    others = [p for p, m in modes.items() if p != PIN and m != "in"]
    if others:
        return "run_args.txt makes P%d an output; only P0 may be one" % others[0]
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


def write_vcd(path, changes, cycles):
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! P0 $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        for cycle, level in changes:
            if cycle < cycles:
                f.write("#%d\n%d!\n" % (cycle, level))
        f.write("#%d\n" % cycles)


def sigrok_annotations(changes, cycles):
    """The two stacked decoders on the capture: [(decoder, text)] in order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "p0.vcd")
        write_vcd(path, changes, cycles)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", UART + ",sbus_futaba",
               "-A", ANNOTATIONS, "--protocol-decoder-samplenum"]
        env = dict(os.environ, SIGROKDECODE_DIR=DECODERS, PYTHONDONTWRITEBYTECODE="1")
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or "rror" in out.stderr:
        raise RuntimeError("sigrok-cli failed: " + out.stderr.strip()[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) ([a-z_]+)-\d+: (.*)", line)
        if m:
            found.append((m.group(3), m.group(4).strip()))
    return found


# ------------------------------------------------------------ the two checks

def first_difference(got, want):
    n = min(len(got), len(want))
    return next((i for i in range(n) if got[i] != want[i]), n)


FIELD_NAMES = (["header"] + ["channel %d" % k for k in range(1, 17)]
               + ["channel 17", "channel 18", "frame lost", "failsafe", "footer"])


def check_decoder(frames, changes, cycles):
    """The decoded SBUS fields and UART bytes must be the wanted ones and
    nothing else; no UART warning, parity error or break."""
    found = sigrok_annotations(changes, cycles)
    errs = []
    sbus = [t for dec, t in found if dec == "sbus_futaba"]
    uart = [t for dec, t in found if dec == "uart"]
    want = [t for f in frames for t in decoder_wants(f)]
    if sbus != want:
        i = first_difference(sbus, want)
        per = len(FIELD_NAMES)
        if i < len(want):
            errs.append("sbus_futaba: frame %d %s decoded as %r, wanted %r"
                        % (i // per, FIELD_NAMES[i % per], sbus[i] if i < len(sbus) else None, want[i]))
        else:
            errs.append("sbus_futaba: %d annotations more than wanted, first %r" % (len(sbus) - len(want), sbus[i]))
    bad = [t for t in uart if not re.fullmatch(r"[0-9A-F]{2}", t)]
    if bad:
        errs.append("uart: %r" % bad[0][:60])
    data = [t for t in uart if re.fullmatch(r"[0-9A-F]{2}", t)]
    want_bytes = [t for f in frames for t in uart_wants(f)]
    if data != want_bytes:
        i = first_difference(data, want_bytes)
        errs.append("uart: byte %d of frame %d is %r, wanted %r"
                    % (i % FRAME_BYTES, i // FRAME_BYTES, data[i] if i < len(data) else None,
                       want_bytes[i] if i < len(want_bytes) else None))
    return errs


def check_waveform(frames, changes, cycles):
    """The limits of the task sheet that the decoders do not hold to."""
    errs = []
    if not changes or changes[0][0] != 0:
        return ["no level for P0 at cycle 0 in the simulator's output"]
    edges = [c for c, _ in changes[1:]]
    if changes[0][1] == 1:
        if not edges or edges[0] > LOW_BY:
            errs.append("P0 is not driven low by cycle %d" % LOW_BY)
            return errs
        edges = edges[1:]
    groups = []
    for e in edges:
        if groups and e - groups[-1][-1] <= SPLIT:
            groups[-1].append(e)
        else:
            groups.append([e])
    if len(groups) != len(frames):
        errs.append("%d separate bursts of transitions on P0, wanted %d frames"
                    % (len(groups), len(frames)))
    prev_start = None
    for k, (g, frame) in enumerate(zip(groups, frames)):
        want = ideal_offsets(frame)
        got = [e - g[0] for e in g]
        for i, (a, w) in enumerate(zip(got, want)):
            if abs(a - w) > TOL:
                errs.append("frame %d: transition %d (byte %d) is %d cycles after the first, ideal %d (limit +-%d)"
                            % (k, i, w // (BYTE_BITS * BIT), a, w, TOL))
                break
        else:
            if len(got) != len(want):
                errs.append("frame %d: %d transitions, wanted %d" % (k, len(got), len(want)))
        if k == 0:
            if g[0] < START_MIN:
                errs.append("the first frame begins at cycle %d, not before %d allowed" % (g[0], START_MIN))
            elif g[0] > START_MAX:
                errs.append("the first frame begins at cycle %d, limit %d" % (g[0], START_MAX))
        else:
            period = g[0] - prev_start
            if period < PERIOD_MIN:
                errs.append("frame %d begins %d cycles after frame %d, at least %d wanted"
                            % (k, period, k - 1, PERIOD_MIN))
            elif period > PERIOD_MAX:
                errs.append("frame %d begins %d cycles after frame %d, at most %d allowed"
                            % (k, period, k - 1, PERIOD_MAX))
        prev_start = g[0]
    if changes[-1][1] != 0:
        errs.append("P0 is high at the end of the run")
    if groups and len(groups) == len(frames) and cycles - (prev_start + FRAME_BITS * BIT) < 10 * BYTE_BITS * BIT:
        errs.append("the run ended %d cycles after the last frame, too soon to see the silence"
                    % (cycles - prev_start - FRAME_BITS * BIT))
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
    """The task sheet's N: 70000 plus 140000 for each frame."""
    return START_MAX + PERIOD_MAX * len(frames)


def run_case(run_dir, args, frames):
    """(objections, cycles from P0's first change to its last or None)."""
    words = tx_words(frames)
    cycles = run_cycles(frames)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in words))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "sbus.s"),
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
    zero, full = [0] * 16, [2047] * 16
    example = ([172, 992, 1811, 1000] + [1024] * 12, [1, 0, 0, 1])
    fixed = [
        ("all zero", [(zero, [0, 0, 0, 0])]),
        ("all ones", [(full, [1, 1, 1, 1])]),
        ("the task sheet's example", [example]),
        ("alternating bits, two frames", [([0x555] * 16, [1, 0, 1, 0]), ([0x2AA] * 16, [0, 1, 0, 1])]),
        ("each flag alone, typical values", [([172 + 109 * k for k in range(16)], [int(i == j) for i in range(4)])
                                             for j in range(4)]),
        ("walking one, five frames", [([1 << ((k + s) % 11) for k in range(16)], [s & 1, s >> 1 & 1, 0, 0])
                                      for s in range(5)]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, MAX_FRAMES)
        frames = []
        for _ in range(count):
            if n % 2:
                channels = [rng.randrange(2048) for _ in range(16)]
            else:   # the range real receivers send, 172 to 1811
                channels = [rng.randint(172, 1811) for _ in range(16)]
            frames.append((channels, [rng.randrange(2) for _ in range(4)]))
        rand.append(("random %d" % n, frames))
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
    for dec in ("uart", "sbus_futaba"):
        if not os.path.isdir(os.path.join(DECODERS, dec)):
            setup.append("the %s decoder is not in %s" % (dec, DECODERS))
    for name in ("pe_sim", "sbus.s", "run_args.txt"):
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
            rate = (23 * len(frames), span)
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
