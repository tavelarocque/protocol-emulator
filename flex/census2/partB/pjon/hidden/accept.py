#!/usr/bin/env python3
"""Hidden acceptance test for the blind PJON over PJDL sender firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (pjon.s, run_args.txt) and pe_sim, which may be a
wrapper script: it is always invoked as RUN_DIR/pe_sim. The task sheet fixes
what the TX words mean, and this test builds them itself.

For each case (a list of packets, each a receiver ID, a sender ID and 1 to 9
payload bytes) the test
  1. builds the TX words the task sheet defines: per packet, a word with the
     receiver ID in bits 7..0 and the payload length n in bits 11..8, then a
     word with the sender ID, then one word per payload byte,
  2. runs RUN_DIR/pe_sim on RUN_DIR/pjon.s with those words, refusing any
     flag in run_args.txt but -config and -mode, and requiring -mode 0=pp,
  3. turns the printed changes of P0 into a logic capture (a VCD file, one
     sample per core clock cycle, 10 MHz), exactly as printed, the start-up
     level included,
  4. has sigrok-cli's PJDL decoder (mode 4) with its PJON decoder stacked on
     top read it, from the decoder folder DECODERS (the libsigrokdecode
     fetched by the repository's test/extra_decoders.sh), and requires:
     PJDL's frame annotations to be exactly the wanted frames' bytes, in
     order, nothing extra; and PJON's field annotations to be exactly the
     wanted fields of every packet, both CRCs right, with no warning,
  5. checks, from the pin changes themselves, what the decoders do not:
     P0 driven low by cycle 100, the first frame's first rise between cycle
     10000 and 50000, every transition of a frame within +-2 cycles of its
     ideal place counted from that frame's first rise, exactly the right
     number of them, the gaps between frames (10000 to 50000 cycles from the
     end of one frame to the next frame's first rise), and P0 low and silent
     after the last frame.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<payload bytes> cycles=<cycles from P0's first change to its last>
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

DECODERS = os.environ.get(
    "PJON_DECODERS",
    "/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4/scratchpad/flexB/decoders_extra")

NAME = "pjon"
CLOCK_HZ = 10_000_000        # core clock: one cycle = 100 ns
US = CLOCK_HZ // 1_000_000   # cycles per microsecond
DATA = 26 * US               # PJDL mode 4: a data bit lasts 26 us = 260 cycles
PAD = 60 * US                # and a padding bit 60 us = 600 cycles
TOL = 2                      # cycles a transition may be from its ideal place
LOW_BY = 100                 # P0 must be driven low by this cycle
START_MIN = 10_000           # the first frame's first rise, not before this cycle (1 ms)
START_MAX = 50_000           # and not after this one (5 ms)
GAP_MIN = 10_000             # end of a frame to the next first rise, at least 1 ms
GAP_MAX = 50_000             # and at most 5 ms
MAX_PAYLOAD = 9              # payload bytes in a packet, 1 to this
MAX_PACKETS = 4              # packets in one run
HEADER = 0x02                # header configuration: local, TX info, no ACK, CRC8, 8-bit length
OVERHEAD = 6                 # RX ID, header, length, meta CRC, TX ID, end CRC
SPLIT = 4_000                # more silence than this between two transitions
                             # ends a frame (inside one the most is 2680 cycles:
                             # a byte of ones, then the next padding bit)
PIN = 0                      # P0
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")  # pe_sim run's
DECODER = "pjdl:data=P0:mode=4,pjon"


# ---------------------------------------------------------------- the code

def crc8(data):
    """PJON's CRC8 (polynomial 0x97 reflected, from 0), from its specification:
    each byte into the low bits, then eight shifts right, adding 0x97 when a
    1 falls out."""
    crc = 0
    for b in data:
        crc ^= b
        for _ in range(8):
            crc = (crc >> 1) ^ (0x97 if crc & 1 else 0)
    return crc


def packet_bytes(packet):
    """The PJON packet: receiver ID, header, length, meta CRC, sender ID,
    payload, end CRC."""
    rx, tx, payload = packet
    head = [rx, HEADER, len(payload) + OVERHEAD]
    body = head + [crc8(head), tx] + list(payload)
    return body + [crc8(body)]


def frame_levels(packet):
    """The PJDL frame as (level, cycles) runs, from the first rise: three
    synchronization pads (the frame initializer), then for every byte a
    synchronization pad (padding bit high, one data bit low) and its 8 data
    bits, least significant first, high for 1; then the line low."""
    runs = [(1, PAD), (0, DATA)] * 3
    for b in packet_bytes(packet):
        runs += [(1, PAD), (0, DATA)]
        runs += [((b >> k) & 1, DATA) for k in range(8)]
    return runs


def frame_length(packet):
    return sum(d for _, d in frame_levels(packet))


def ideal_offsets(packet):
    """Where the transitions of a frame belong, in cycles after its first
    rise, the line low before it and low after it."""
    at, t, level = [], 0, 0
    for lv, d in frame_levels(packet) + [(0, 0)]:
        if lv != level:
            at.append(t)
            level = lv
        t += d
    return at


def id_text(rx):
    return "BC" if rx == 0 else "%d" % rx


def want_pjon(packet):
    """PJON's field annotations for one packet, as sigrok-cli prints them."""
    rx, tx, payload = packet
    p = packet_bytes(packet)
    data = " ".join("%02x" % b for b in payload)
    return ["RX_ID %s" % id_text(rx),
            "CFG - - - - - - tx_info -",
            "LENGTH %d (PAYLOAD %d)" % (p[2], len(payload)),
            "META_CRC %02x" % p[3],
            "TX_ID %d" % tx,
            "PAYLOAD %s" % data,
            "END_CRC %02x" % p[-1],
            "RX %s - TX %d - DATA %s" % (id_text(rx), tx, data)]


def want_pjdl(packet):
    """PJDL's frame annotation for one frame."""
    return "INIT " + " ".join("%02x" % b for b in packet_bytes(packet))


# ------------------------------------------------------- the host interface

def tx_words(packets):
    """The TX words of one run, as the task sheet defines them. Per packet:
    receiver ID in bits 7..0 and the payload length n (1 to 9) in bits
    11..8; then the sender ID in bits 7..0; then one word per payload byte,
    the byte in bits 7..0. Every other bit 0. Payload only: no header, no
    length field, no CRC, nothing about the line."""
    words = []
    for rx, tx, payload in packets:
        words.append(rx | (len(payload) << 8))
        words.append(tx)
        words += list(payload)
    return words


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else (pe_sim takes any unambiguous prefix of a flag's name).
    P0 must be made push-pull, as the sheet says."""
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
            m = re.match(r"^(\d)=(pp|od|in)$", args[i + 1])
            if not m:
                return "run_args.txt: bad -mode value %r" % args[i + 1]
            modes[int(m.group(1))] = m.group(2)
        i += 2
    if modes.get(PIN) != "pp":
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
    """The stacked decoders on the capture: (PJDL frame texts, PJON texts)."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "p0.vcd")
        write_vcd(path, changes, cycles)
        env = dict(os.environ, SIGROKDECODE_DIR=DECODERS, PYTHONDONTWRITEBYTECODE="1")
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER,
               "-A", "pjdl=frames,pjon"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=900, env=env)
    if out.returncode != 0 or "srd:" in out.stderr or "Traceback" in out.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(out.stderr.split())[:200])
    pjdl, pjon = [], []
    for line in out.stdout.splitlines():
        m = re.match(r"(pjdl|pjon)-\d+: (.*)$", line)
        if not m:
            continue
        (pjdl if m.group(1) == "pjdl" else pjon).append(m.group(2).strip())
    return pjdl, pjon


# ------------------------------------------------------------ the two checks

def check_decoder(packets, changes, cycles):
    """Both decoders must read exactly the wanted packets, nothing else."""
    pjdl, pjon = sigrok_annotations(changes, cycles)
    errs = []
    want_l = [want_pjdl(p) for p in packets]
    if pjdl != want_l:
        if len(pjdl) != len(want_l):
            errs.append("PJDL read %d frames, wanted %d" % (len(pjdl), len(want_l)))
        for k, (g, w) in enumerate(zip(pjdl, want_l)):
            if g != w:
                errs.append("PJDL frame %d read as %r, wanted %r" % (k, g[:80], w[:80]))
                break
        if not errs:
            errs.append("PJDL frames differ from the wanted ones")
    want_j = [t for p in packets for t in want_pjon(p)]
    warn = [t for t in pjon if t not in want_j]
    for t in warn[:2]:
        errs.append("PJON said %r" % t[:80])
    if pjon != want_j:
        for k, (g, w) in enumerate(zip(pjon, want_j)):
            if g != w:
                errs.append("PJON field %d (packet %d) read %r, wanted %r"
                            % (k, k // 8, g[:60], w[:60]))
                break
        else:
            errs.append("PJON gave %d field annotations, wanted %d" % (len(pjon), len(want_j)))
    return errs


def check_waveform(packets, changes, cycles):
    """The limits of the task sheet that the decoders do not hold to."""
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
    if len(groups) != len(packets):
        errs.append("%d separate bursts of transitions on P0, wanted %d frames"
                    % (len(groups), len(packets)))
    prev_end = None
    for k, (g, packet) in enumerate(zip(groups, packets)):
        want = ideal_offsets(packet)
        got = [e - g[0] for e in g]
        for i, (a, w) in enumerate(zip(got, want)):
            if abs(a - w) > TOL:
                errs.append("frame %d: transition %d is %d cycles after the first, ideal %d (limit +-%d)"
                            % (k, i, a, w, TOL))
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
            gap = g[0] - prev_end
            if gap < GAP_MIN:
                errs.append("gap before frame %d is %d cycles, at least %d wanted" % (k, gap, GAP_MIN))
            elif gap > GAP_MAX:
                errs.append("gap before frame %d is %d cycles, at most %d allowed" % (k, gap, GAP_MAX))
        prev_end = g[0] + frame_length(packet)
    if changes[-1][1] != 0:
        errs.append("P0 is high at the end of the run")
    if groups and len(groups) == len(packets) and cycles - prev_end < GAP_MIN:
        errs.append("the run ended %d cycles after the last frame, too soon to see the silence"
                    % (cycles - prev_end))
    return errs


def judge(packets, sim_stdout, cycles):
    """Every objection to one run, each marked with the check that made it."""
    changes = p0_changes(sim_stdout)
    errs = ["waveform: " + e for e in check_waveform(packets, changes, cycles)]
    if changes and changes[0][0] == 0:
        errs += ["decoder: " + e for e in check_decoder(packets, changes, cycles)]
    return errs


# ------------------------------------------------------------------ running

def run_cycles(packets):
    """Long enough for the latest start and the longest gaps allowed."""
    return START_MAX + sum(frame_length(p) + GAP_MAX for p in packets)


def run_case(run_dir, args, packets):
    """(objections, cycles from P0's first change to its last or None)."""
    words = tx_words(packets)
    cycles = run_cycles(packets)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in words))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-tx", tx, "-cycles", str(cycles)] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])], None
    moved = [c for c, _ in p0_changes(out.stdout)[1:]]
    return judge(packets, out.stdout, cycles), (moved[-1] - moved[0] if moved else None)


def cases_for(seed):
    """(name, packets): fixed cases, then seeded random ones. A packet is
    (receiver ID 0..254, sender ID 1..254, payload of 1..9 bytes)."""
    fixed = [
        ("the task sheet's example", [(35, 7, [0xA5, 0x3C])]),
        ("payload all zeros", [(1, 2, [0x00])]),
        ("payload all ones, nine bytes", [(254, 254, [0xFF] * 9)]),
        ("broadcast", [(0, 17, [0x01, 0x80])]),
        ("every length 1 to 4", [(10 + n, 20 + n, [(0x37 * k + n) & 0xFF for k in range(n)])
                                 for n in range(1, 5)]),
        ("every length 5 to 8", [(30 + n, 40 + n, [(0x59 * k + 3 * n) & 0xFF for k in range(n)])
                                 for n in range(5, 9)]),
        ("alternating bits", [(0x55, 0xAA, [0x55, 0xAA, 0x55]), (0xAA, 0x55, [0xAA])]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, MAX_PACKETS)
        rand.append(("random %d" % n,
                     [(rng.randrange(255), rng.randint(1, 254),
                       [rng.randrange(256) for _ in range(rng.randint(1, MAX_PAYLOAD))])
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
    for sub in ("pjdl", "pjon"):
        if not os.path.exists(os.path.join(DECODERS, sub, "pd.py")):
            setup.append("decoder %s is missing from %s (set PJON_DECODERS)" % (sub, DECODERS))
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
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    for n, (name, packets) in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, packets)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (sum(len(p[2]) for p in packets), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        size = sum(len(p[2]) for p in packets)
        print("case %d (%s: %d packet%s, %d payload byte%s): %s"
              % (n, name, len(packets), "" if len(packets) == 1 else "s",
                 size, "" if size == 1 else "s", status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
