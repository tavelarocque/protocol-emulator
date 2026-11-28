#!/usr/bin/env python3
"""Hidden acceptance test for the blind NXP LFAST with SIPI sender firmware
(decoders `lfast` and `sipi`, sigrok's own, from libsigrokdecode at 71f45144).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (lfast.s, run_args.txt) and pe_sim, which may be a
wrapper script: it is always invoked as RUN_DIR/pe_sim. The task sheet fixes
what the TX words mean, and this test builds them itself.

For each case (a list of SIPI frames) the test
  1. builds the TX words the task sheet defines: a command word (command
     code, tag, channel), then the address and data words the command has,
  2. runs RUN_DIR/pe_sim on RUN_DIR/lfast.s with those words, with the
     flags of RUN_DIR/run_args.txt (only -config and -mode; P0 must be made
     push-pull),
  3. checks, from P0's printed changes, every limit of the task sheet: P0
     driven low by cycle 100, the first frame's first rise between cycle 200
     and 5000, every change of every frame within +-1 cycle of its ideal
     place counted from the frame's first rise (so the sync pattern, the
     LFAST header, the SIPI header, address, data, CRC and the sleep bit are
     all exactly the ideal ones), the first bit of every frame exactly 10
     cycles, exactly the right number of changes, the gaps between frames
     200 to 2000 cycles, and nothing after the last frame,
  4. turns P0's changes into a logic capture (a VCD at 50 MHz, one sample
     per core clock cycle) and has sigrok-cli's `lfast` decoder, with
     `sipi` stacked on it, read it. In the copy handed to the decoder P0 is
     low from cycle 0 to its first change: the high level a push-pull pin
     has from reset until the firmware first writes it is not shown
     (README.md). Every annotation of both decoders, bits apart, must be
     exactly the wanted ones, frame by frame, in order, nothing extra: the
     sync pattern, the payload size, the channel type, CTS, every payload
     byte, the sleep bit, and from SIPI the tag, the command, the channel,
     the address and data bytes and "CRC OK". No warning of any kind.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<payload bytes> cycles=<cycles from P0's first change to its last>
(none if no case passed), and a last line, ACCEPT PASS or ACCEPT FAIL. The
payload bytes are those the host's words carry into the frames: each SIPI
header's 2 bytes and its address and data bytes, not the CRC. The exit
status is 0 only on a full pass. Python standard library and sigrok-cli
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

DECODERS = os.environ.get(
    "LFAST_DECODERS",
    "/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4/scratchpad/flexB/decoders_extra")

CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
BIT = 10                     # cycles a bit at 5 Mbit/s
TOL = 1                      # cycles a change may be from its ideal place
GAP_MIN = 200                # idle between frames, at least (4 us)
GAP_MAX = 2000               # and at most (40 us)
LOW_BY = 100                 # P0 must be driven low by this cycle
START_MIN = 200              # the first frame's first rise, not before this cycle
START_MAX = 5000             # and not after this one
MAX_FRAMES = 6               # frames in one run
SYNC = 0xA84B
CHANNEL_TYPE = 0b0100        # LFAST logical channel type: data channel A
PIN = 0                      # P0
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")  # pe_sim run's
DECODER = "lfast:data=P0,sipi"
ANNOTATIONS = "lfast=sync:header_pl_size:header_ch_type:header_cts:payload:ctrl_data:sleep:warning,sipi"

# code: (name the SIPI decoder gives it, address bytes, data bytes)
COMMANDS = {
    0x00: ("Read byte", 4, 0),
    0x01: ("Read 2 byte", 4, 0),
    0x02: ("Read 4 byte", 4, 0),
    0x04: ("Write byte with ACK", 4, 4),
    0x05: ("Write 2 byte with ACK", 4, 4),
    0x06: ("Write 4 byte with ACK", 4, 4),
    0x0C: ("Trigger with ACK", 0, 0),
    0x12: ("Read 4-byte JTAG ID", 0, 0),
    0x17: ("Stream 32 byte with ACK", 0, 32),
}
# SIPI frame length in bytes: (LFAST payload size code, the LFAST decoder's name for it)
SIZES = {4: (0b001, "32 bit / 4 byte"), 8: (0b010, "64 bit / 8 byte"),
         12: (0b011, "96 bit / 12 byte"), 36: (0b111, "288 bit / 36 byte")}


# ---------------------------------------------------------------- the frame
# A frame is (command, tag, channel, address or None, data bytes or None).

def make_frame(command, tag, channel, address=None, data=None):
    name, alen, dlen = COMMANDS[command]
    assert (address is not None) == (alen == 4) and len(data or []) == dlen
    return (command, tag, channel, address, list(data) if data is not None else None)


def crc16(data):
    """CRC-16/CCITT-FALSE, bit by bit: polynomial 0x1021, from 0xFFFF, MSB
    first, no reflection, no final inversion."""
    crc = 0xFFFF
    for byte in data:
        for k in range(7, -1, -1):
            top = (crc >> 15) & 1
            crc = (crc << 1) & 0xFFFF
            if top ^ ((byte >> k) & 1):
                crc ^= 0x1021
    return crc


def sipi_body(frame):
    """The SIPI bytes the host's words stand for: header, address, data."""
    command, tag, channel, address, data = frame
    out = [(tag << 5) | command, channel << 1]
    if address is not None:
        out += [(address >> s) & 0xFF for s in (24, 16, 8, 0)]
    if data is not None:
        out += data
    return out


def sipi_bytes(frame):
    """The whole SIPI frame, CRC included: the LFAST payload."""
    body = sipi_body(frame)
    crc = crc16(body)
    return body + [crc >> 8, crc & 0xFF]


def bits_of(value, n):
    return [(value >> (n - 1 - i)) & 1 for i in range(n)]


def frame_bits(frame):
    """Sync, LFAST header, payload, sleep bit: the frame's bits in order."""
    payload = sipi_bytes(frame)
    header = (SIZES[len(payload)][0] << 5) | (CHANNEL_TYPE << 1) | 0   # CTS 0
    bits = bits_of(SYNC, 16) + bits_of(header, 8)
    for byte in payload:
        bits += bits_of(byte, 8)
    return bits + [0]                                                 # sleep bit


def ideal_offsets(bits):
    """Where P0 changes in a frame, in cycles after its first rise: the line
    low before and after the frame, a change wherever two neighbouring bit
    levels differ."""
    levels = [0] + bits + [0]
    at = [BIT * (i - 1) for i in range(1, len(levels)) if levels[i] != levels[i - 1]]
    return [a - at[0] for a in at]


def decoder_wants(frame):
    """What the two decoders must say about one frame, as two lists."""
    command, tag, channel, address, data = frame
    payload = sipi_bytes(frame)
    lfast = (["Sync OK", SIZES[len(payload)][1], "Data Channel A", "0"]
             + ["%02X" % b for b in payload] + ["No LVDS sleep mode request"])
    body = sipi_body(frame)
    sipi = ["%02X" % tag, COMMANDS[command][0], str(channel)]
    sipi += ["%02X" % b for b in body[2:]]                # address and data bytes
    sipi += ["CRC OK"]
    return lfast, sipi


# ------------------------------------------------------- the host interface

def tx_words(frames):
    """The TX words of one run, as the task sheet defines them. Payload only:
    no line level, no sync, no LFAST header, no CRC, nothing about length."""
    words = []
    for command, tag, channel, address, data in frames:
        words.append(command | (tag << 5) | (channel << 8))
        if address is not None:
            words += [address >> 16, address & 0xFFFF]
        if data is not None:
            words += [(data[i] << 8) | data[i + 1] for i in range(0, len(data), 2)]
    return words


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else (pe_sim takes any unambiguous prefix of a flag's name), and
    must make P0 push-pull."""
    i, p0 = 0, []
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
            if pin.strip() in ("0", "P0", "p0"):
                p0.append(mode.strip())
        i += 2
    if p0 != ["pp"]:
        return "run_args.txt must make P0 push-pull with one -mode 0=pp (found %r)" % p0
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


def for_decoder(changes):
    """The capture handed to the decoder: P0 as printed, except that the
    reset level, from cycle 0 to P0's first change, is shown low. A push-pull
    pin is high from reset until the firmware first writes it (isa.md), and
    the decoder takes the first edge it sees for a frame's first bit; the
    waveform check holds that start-up level to 100 cycles."""
    if changes and changes[0] == (0, 1):
        return [(0, 0)] + changes[2:]
    return list(changes)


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
    """[(decoder, text)] of every annotation both decoders made, in order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "p0.vcd")
        write_vcd(path, for_decoder(changes), cycles)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER,
               "-A", ANNOTATIONS, "--protocol-decoder-samplenum"]
        env = dict(os.environ, SIGROKDECODE_DIR=DECODERS, PYTHONDONTWRITEBYTECODE="1")
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or "rror" in out.stderr:
        raise RuntimeError("sigrok-cli failed: " + out.stderr.strip()[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) ([a-z]+)-\d+: (.*)", line)
        if m:
            found.append((m.group(3), m.group(4).strip()))
        elif line.strip():
            found.append(("?", line.strip()))
    return found


# ------------------------------------------------------------ the two checks

def check_decoder(frames, changes, cycles):
    """Every annotation of both decoders must be the wanted ones, frame after
    frame, in order, and nothing else."""
    found = sigrok_annotations(changes, cycles)
    errs = []
    odd = [t for who, t in found if who not in ("lfast", "sipi")]
    if odd:
        errs.append("sigrok said %r" % odd[0][:80])
    for k, who in enumerate(("lfast", "sipi")):
        want, owner = [], []
        for n, f in enumerate(frames):
            w = decoder_wants(f)[k]
            want += w
            owner += [n] * len(w)
        got = [t for w, t in found if w == who]
        if got == want:
            continue
        i = next((i for i in range(min(len(got), len(want))) if got[i] != want[i]),
                 min(len(got), len(want)))
        if i < len(want):
            errs.append("%s: frame %d: said %r where %r was wanted"
                        % (who, owner[i], got[i][:60] if i < len(got) else "nothing", want[i]))
        else:
            errs.append("%s: %d annotations more than wanted, the first %r"
                        % (who, len(got) - len(want), got[i][:60]))
    return errs


def check_waveform(frames, changes, cycles):
    """Every limit of the task sheet, from the pin changes themselves."""
    errs = []
    if not changes or changes[0][0] != 0:
        return ["no level for P0 at cycle 0 in the simulator's output"]
    edges = changes[1:]
    if changes[0][1] == 1:
        if not edges or edges[0][0] > LOW_BY:
            return ["P0 is not driven low by cycle %d" % LOW_BY]
        edges = edges[1:]
    i, prev_end = 0, None
    for k, frame in enumerate(frames):
        bits = frame_bits(frame)
        want = ideal_offsets(bits)
        if i >= len(edges):
            errs.append("frame %d: no change of P0 where it should begin" % k)
            break
        first = edges[i][0]
        if edges[i][1] != 1:
            errs.append("frame %d: P0's first change is a fall at cycle %d, wanted a rise" % (k, first))
            break
        if k == 0:
            if first < START_MIN:
                errs.append("the first frame begins at cycle %d, not before %d allowed" % (first, START_MIN))
            elif first > START_MAX:
                errs.append("the first frame begins at cycle %d, limit %d" % (first, START_MAX))
        else:
            gap = first - prev_end
            if gap < GAP_MIN:
                errs.append("gap before frame %d is %d cycles, at least %d wanted" % (k, gap, GAP_MIN))
            elif gap > GAP_MAX:
                errs.append("gap before frame %d is %d cycles, at most %d allowed" % (k, gap, GAP_MAX))
        got = [c - first for c, _ in edges[i:i + len(want)]]
        if len(got) < len(want):
            errs.append("frame %d: %d changes of P0, wanted %d" % (k, len(got), len(want)))
            break
        if got[1] != BIT:
            errs.append("frame %d: its first bit lasts %d cycles, wanted exactly %d" % (k, got[1], BIT))
        bad = [(n, a, w) for n, (a, w) in enumerate(zip(got, want)) if abs(a - w) > TOL]
        if bad:
            n, a, w = bad[0]
            errs.append("frame %d: change %d is %d cycles after the first, ideal %d (limit +-%d)"
                        % (k, n, a, w, TOL))
        prev_end = first + len(bits) * BIT
        i += len(want)
        # Inside a frame no other change may come before its end; one that
        # does is caught as the next frame's start (gap check) or as stray.
    rest = edges[i:]
    if not errs and rest:
        errs.append("%d stray change%s of P0 after the last frame, the first at cycle %d"
                    % (len(rest), "" if len(rest) == 1 else "s", rest[0][0]))
    if changes[-1][1] != 0:
        errs.append("P0 is high at the end of the run")
    if prev_end is not None and not errs and cycles - prev_end < GAP_MIN:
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
    """Long enough for the latest start and the longest gaps allowed."""
    return START_MAX + sum(len(frame_bits(f)) * BIT + GAP_MAX for f in frames)


def run_case(run_dir, args, frames):
    """(objections, cycles from P0's first change to its last or None)."""
    words = tx_words(frames)
    cycles = run_cycles(frames)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in words))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "lfast.s"),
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


def decodable(command, tag):
    """The decoder loses a Read byte or Read 2 bytes with tag 0: from the
    LFAST header's last 1 to the next 1 there are 10 or more equal bits, and
    the decoder ends its wait for the end of the LFAST header 9.4 bits after
    an edge (README.md). The task sheet says the test never sends them."""
    return not (command in (0x00, 0x01) and tag == 0)


def random_frame(rng, command=None):
    command = rng.choice(sorted(COMMANDS)) if command is None else command
    _, alen, dlen = COMMANDS[command]
    tag = rng.randrange(8)
    while not decodable(command, tag):
        tag = rng.randrange(8)
    return make_frame(command, tag, rng.randrange(4),
                      rng.randrange(1 << 32) if alen else None,
                      [rng.randrange(256) for _ in range(dlen)] if dlen else None)


def cases_for(seed):
    """(name, frames): fixed cases, then seeded random ones."""
    F = make_frame
    fixed = [
        ("the task sheet's example",
         [F(0x06, 5, 2, 0x00034A5C, [0x13, 0x57, 0x9B, 0xDF]), F(0x12, 0, 3)]),
        ("every field zero, a read of 4 bytes", [F(0x02, 0, 0, 0)]),
        ("every field ones, a write", [F(0x06, 7, 3, 0xFFFFFFFF, [0xFF] * 4)]),
        ("reads and writes of each width",
         [F(0x00, 1, 0, 0x00000001), F(0x01, 2, 1, 0x80000000), F(0x02, 3, 2, 0x55AA55AA),
          F(0x04, 4, 3, 0x0000FFFF, [0, 0, 0, 1]), F(0x05, 5, 0, 0xFFFF0000, [0x80, 0, 0, 0]),
          F(0x06, 6, 1, 0x12345678, [0xAA, 0x55, 0xAA, 0x55])]),
        ("trigger, JTAG ID and streaming writes",
         [F(0x0C, 7, 2), F(0x12, 6, 1), F(0x17, 0, 0, None, list(range(32))),
          F(0x17, 7, 3, None, [0xFF] * 16 + [0x00] * 16)]),
        ("six JTAG ID requests", [F(0x12, t, t % 4) for t in range(6)]),
    ]
    assert all(decodable(f[0], f[1]) for _, frames in fixed for f in frames)
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, MAX_FRAMES)
        rand.append(("random %d" % n, [random_frame(rng) for _ in range(count)]))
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
    for d in ("lfast", "sipi"):
        if not os.path.isdir(os.path.join(DECODERS, d)):
            setup.append("the %s decoder is not in %s" % (d, DECODERS))
    for name in ("pe_sim", "lfast.s", "run_args.txt"):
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
        size = sum(len(sipi_body(f)) for f in frames)
        if not errs:
            rate = (size, span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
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
