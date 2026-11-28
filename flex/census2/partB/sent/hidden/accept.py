#!/usr/bin/env python3
"""Hidden acceptance test for the blind SAE J2716 SENT transmitter firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (sent.s, run_args.txt) and pe_sim, which may be a
wrapper script: it is always invoked as RUN_DIR/pe_sim. The task sheet fixes
what the TX words mean, and this test builds them itself.

For each case (a list of frames, each a status nibble and six data nibbles)
the test
  1. builds the TX words the task sheet defines: two words a frame, word A
     = status, D1, D2, D3 from the top nibble down, word B = 0, D4, D5, D6,
  2. runs RUN_DIR/pe_sim on RUN_DIR/sent.s with those words and the flags
     of run_args.txt (only -config and -mode; P0 must be push-pull),
  3. checks, from P0's printed changes, every limit of the task sheet: P0
     high until the first frame, which starts by cycle 20000; 10 pulses a
     frame of 56, 12 + S, 12 + D1..D6, 12 + CRC and P ticks (30 cycles a
     tick), every edge within +-2 cycles of its ideal place counted from
     the frame's first fall, every low time 5 ticks, P a whole number of
     ticks from 110 to 768, and nothing after the last pause pulse rises,
  4. hands the same capture to the SENT decoder by enp6s0 (sigrok-cli
     0.7.2, SIGROKDECODE_DIR set to the extra decoders) and requires one
     good frame per frame sent, in order, with the right status, data and
     CRC nibbles, and nothing else. Two adjustments, as the repository's
     own test makes them: the decoder is shown the line at 1 MHz (every
     tenth cycle), because it sets its end-of-frame threshold of 100 ticks
     assuming a 1 MHz sample rate; and one falling edge is added after the
     end of the run, because the decoder closes a frame only at the falling
     edge that ends its pause pulse, and the last frame has none.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<payload bytes> cycles=<cycles from P0's first change to its last>
(payload bytes: 7 nibbles a frame, half a byte each, rounded down; none if
no case passed), and a last line, ACCEPT PASS or ACCEPT FAIL. The exit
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
    "SENT_DECODERS",
    "/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4/scratchpad/flexB/decoders_extra")
DECODER = "sae_j2716_sent:sent=P0"
CLOCK_HZ = 10_000_000        # core clock: one cycle = 100 ns
TICK = 30                    # cycles a tick (3 us)
LOW = 5 * TICK               # every pulse is low for 5 ticks
TOL = 2                      # cycles an edge may be from its ideal place
CAL = 56                     # ticks of the calibration pulse
NIB = 12                     # ticks of a nibble of value 0
PAUSE_MIN, PAUSE_MAX = 110, 768
START_MAX = 20_000           # the first frame's first fall, at the latest
MAX_FRAMES = 8
DECIM = 10                   # the decoder sees every tenth cycle: 1 MHz
PIN = 0
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")  # pe_sim run's


# ---------------------------------------------------------------- the code

def crc4(data):
    """SAE J2716's recommended CRC-4: x^4 + x^3 + x^2 + 1, seed 0101, over
    the data nibbles most significant bit first and then a nibble of 0000;
    the remainder of the division of that bit string by 11101."""
    r = 5
    for n in list(data) + [0]:
        for k in (3, 2, 1, 0):
            top = (r >> 3) & 1
            r = ((r << 1) | ((n >> k) & 1)) & 0xF
            if top:
                r ^= 0xD
    return r


def nibble_ticks(status, data):
    """The first nine pulses of a frame, in ticks (the pause is the sender's)."""
    return [CAL, NIB + status] + [NIB + d for d in data] + [NIB + crc4(data)]


# ------------------------------------------------------- the host interface

def tx_words(frames):
    """The TX words of one run, as the task sheet defines them. Payload only:
    nothing about the line, and no CRC."""
    words = []
    for status, d in frames:
        words.append((status << 12) | (d[0] << 8) | (d[1] << 4) | d[2])
        words.append((d[3] << 8) | (d[4] << 4) | d[5])
    return words


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else (pe_sim takes any unambiguous prefix of a flag's name); one
    -mode must make P0 push-pull, and none may give P0 another mode."""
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
            m = re.fullmatch(r"(\d+)=(\w+)", args[i + 1])
            if m and int(m.group(1)) == PIN:
                p0.append(m.group(2))
        i += 2
    if p0 != ["pp"]:
        return "run_args.txt must make P0 push-pull with -mode 0=pp (P0 modes given: %s)" % (p0 or "none")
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


def decoder_view(changes, cycles):
    """The capture at 1 MHz: P0's level at every tenth cycle, as changes
    [(sample, level)], and the number of samples."""
    n = cycles // DECIM
    out, j, level = [], 0, changes[0][1]
    for s in range(n):
        c = s * DECIM
        while j < len(changes) and changes[j][0] <= c:
            level = changes[j][1]
            j += 1
        if not out or out[-1][1] != level:
            out.append((s, level))
    return out, n


def write_vcd(path, samples, n):
    """A VCD at 1 MHz; if the line is high at the end, one falling edge is
    added after it (see the module's docstring)."""
    with open(path, "w") as f:
        f.write("$timescale 1 us $end\n")
        f.write("$scope module pins $end\n$var wire 1 ! P0 $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        for s, level in samples:
            f.write("#%d\n%d!\n" % (s, level))
        f.write("#%d\n" % n)
        if samples[-1][1] == 1:
            f.write("0!\n#%d\n" % (n + 10))


def sigrok_annotations(changes, cycles):
    """The SENT decoder on the capture: its annotations' texts, in order."""
    samples, n = decoder_view(changes, cycles)
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "p0.vcd")
        write_vcd(path, samples, n)
        env = dict(os.environ, SIGROKDECODE_DIR=DECODERS, PYTHONDONTWRITEBYTECODE="1")
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER,
               "-A", "sae_j2716_sent", "--protocol-decoder-samplenum"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or "rror" in out.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(out.stderr.split())[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append(m.group(3).strip())
    return found


def decoder_wants(frames):
    """What the decoder must print for these frames, the calibration line
    apart (its tick figure is a measurement, checked to within 0.05)."""
    nib = lambda v: "0X%X" % v
    want = []
    for status, data in frames:
        want.append([("Status: " + nib(status))] + ["Data: " + nib(d) for d in data]
                    + ["CRC: " + nib(crc4(data)), "SENT frame of length 9"])
    return want


def check_decoder(frames, changes, cycles):
    ann = sigrok_annotations(changes, cycles)
    got, cur, errs = [], None, []
    for a in ann:
        m = re.fullmatch(r"Calibration \(tick: ([0-9.]+) samples\)", a)
        if m:
            if cur is not None:
                errs.append("a calibration pulse inside frame %d" % len(got))
            if abs(float(m.group(1)) - 3.0) > 0.05:
                errs.append("frame %d: the decoder measured a tick of %s us" % (len(got), m.group(1)))
            cur = []
            continue
        if cur is None:
            errs.append("decoder said %r outside a frame" % a[:80])
            continue
        cur.append(a)
        if "frame of length" in a or "packet" in a:
            got.append(cur)
            cur = None
    if cur is not None:
        got.append(cur)
    want = decoder_wants(frames)
    if len(got) != len(want):
        errs.append("decoded %d frames, wanted %d" % (len(got), len(want)))
    for k, (g, w) in enumerate(zip(got, want)):
        if g != w:
            i = next((i for i in range(min(len(g), len(w))) if g[i] != w[i]), min(len(g), len(w)))
            errs.append("frame %d: decoder said %r where %r was wanted"
                        % (k, g[i] if i < len(g) else "nothing", w[i] if i < len(w) else "nothing"))
            break
    return errs


# ------------------------------------------------------------ the waveform

def check_waveform(frames, changes, cycles):
    """The limits of the task sheet, from P0's changes."""
    errs = []
    if not changes or changes[0][0] != 0:
        return ["no level for P0 at cycle 0 in the simulator's output"]
    if changes[0][1] != 1:
        return ["P0 is low at the start of the run"]
    edges = changes[1:]
    falls = [c for c, v in edges if v == 0]
    rises = [c for c, v in edges if v == 1]
    if not falls:
        return ["P0 never falls: no frame was sent"]
    if falls[0] > START_MAX:
        errs.append("the first frame begins at cycle %d, limit %d" % (falls[0], START_MAX))
    if len(falls) != len(rises):
        errs.append("P0 is low at the end of the run (a falling edge after the last pulse)")
    want_pulses = 10 * len(frames)
    if len(falls) != want_pulses:
        errs.append("%d pulses on P0, wanted %d (10 a frame for %d frames)"
                    % (len(falls), want_pulses, len(frames)))
    for k, (status, data) in enumerate(frames):
        if 10 * k + 10 > min(len(falls), len(rises)):
            break
        base = falls[10 * k]
        ticks = nibble_ticks(status, data)
        at = 0
        bad = None
        for i in range(10):
            f, r = falls[10 * k + i], rises[10 * k + i]
            if abs(f - (base + at)) > TOL:
                bad = "frame %d, pulse %d: falls %d cycles after the frame's first fall, ideal %d (limit +-%d)" \
                    % (k, i, f - base, at, TOL)
            elif abs(r - (base + at + LOW)) > TOL:
                bad = "frame %d, pulse %d: rises %d cycles after the frame's first fall, ideal %d (limit +-%d)" \
                    % (k, i, r - base, at + LOW, TOL)
            if bad:
                break
            if i < 9:
                at += TICK * ticks[i]
        if bad:
            errs.append(bad)
            continue
        if k + 1 < len(frames) and 10 * k + 10 < len(falls):
            total = falls[10 * k + 10] - base
            whole = round(total / TICK)
            pause = whole - sum(ticks)
            if abs(total - TICK * whole) > TOL:
                errs.append("frame %d is %d cycles long, not a whole number of ticks (+-%d)"
                            % (k, total, TOL))
            elif not PAUSE_MIN <= pause <= PAUSE_MAX:
                errs.append("frame %d: pause pulse of %d ticks, allowed %d to %d"
                            % (k, pause, PAUSE_MIN, PAUSE_MAX))
    if len(falls) == want_pulses and len(rises) == want_pulses:
        if cycles - falls[-1] < TICK * PAUSE_MIN:
            errs.append("the run ended %d cycles after the last pause pulse began, too soon to judge"
                        % (cycles - falls[-1]))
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
    """N as the task sheet gives it."""
    return 30_000 + 32_000 * len(frames)


def run_case(run_dir, args, frames):
    """(objections, cycles from P0's first change to its last or None)."""
    words = tx_words(frames)
    cycles = run_cycles(frames)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in words))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "sent.s"),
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


def crc_cover():
    """Sixteen fixed frames, one for each CRC value, found by a fixed walk."""
    found, n = {}, 0
    while len(found) < 16:
        data = [(n >> (4 * j)) % 16 for j in range(6)]   # n's nibbles, low first
        found.setdefault(crc4(data), (n % 16, data))
        n = n * 5 + 0x9E3   # a fixed walk through 24-bit values
        n %= 1 << 24
    return [found[c] for c in range(16)]


def cases_for(seed):
    """(name, frames): fixed cases, then seeded random ones."""
    cover = crc_cover()
    fixed = [
        ("all zeros", [(0x0, [0x0] * 6)]),
        ("all fifteens", [(0xF, [0xF] * 6)]),
        ("the task sheet's example", [(0x6, [0x1, 0x2, 0x3, 0xA, 0xB, 0xC])]),
        ("the task sheet's words", [(0x6, [0x1, 0x2, 0x3, 0xA, 0xB, 0xC]),
                                    (0x9, [0x4, 0x0, 0xD, 0x2, 0x7, 0xF])]),
        ("status 0 to 7", [(s, [(s + j) % 16 for j in range(6)]) for s in range(8)]),
        ("status 8 to 15", [(s, [(s * 3 + j * 5) % 16 for j in range(6)]) for s in range(8, 16)]),
        ("CRC values 0 to 7", cover[:8]),
        ("CRC values 8 to 15", cover[8:]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, MAX_FRAMES) if n % 2 else rng.randint(1, 3)
        rand.append(("random %d" % n,
                     [(rng.randrange(16), [rng.randrange(16) for _ in range(6)])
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
    if not os.path.isfile(os.path.join(DECODERS, "sae_j2716_sent", "pd.py")):
        setup.append("the SENT decoder is not in %s (set SENT_DECODERS)" % DECODERS)
    for name in ("pe_sim", "sent.s", "run_args.txt"):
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
            rate = (7 * len(frames) // 2, span)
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
