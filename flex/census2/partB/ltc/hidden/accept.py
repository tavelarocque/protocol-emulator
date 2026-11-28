#!/usr/bin/env python3
"""Hidden acceptance test for the blind SMPTE linear timecode (LTC) sender
firmware, 25 frames a second.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (ltc.s, run_args.txt) and pe_sim, which may be a
wrapper script: it is always invoked as RUN_DIR/pe_sim. The task sheet fixes
what the TX words mean, and this test builds them itself.

For each case (a list of frames, each a time HH:MM:SS:FF and eight user-bit
groups) the test
  1. builds the TX words the task sheet defines: four per frame, (seconds,
     frames) in BCD, user groups 1 to 4, (hours, minutes) in BCD, user
     groups 5 to 8,
  2. runs RUN_DIR/pe_sim on RUN_DIR/ltc.s with those words, after checking
     that run_args.txt holds only -config and -mode flags, makes P0
     push-pull and leaves P1 to P7 inputs,
  3. checks, from P0's printed changes, every limit of the task sheet: at
     most one change by cycle 100, then a steady line until the first
     frame, which begins between cycle 2000 and 20000; every transition of
     the run within +-2 cycles of its ideal place, counted from the first
     frame's first transition (biphase mark code, 250-cycle half bits,
     frames back to back, the closing transition at the end of the last
     bit), the right number of transitions, every frame beginning at the
     same level, and no transition after the closing one,
  4. hands the capture (one sample per cycle, 1 MHz) to the LTC decoder of
     sigrok pull request #136 (`ltc`, 25 fps, as fetched by
     test/extra_decoders.sh) twice:
       a. with a sync word written in front of the first frame (the
          adjustment described in README.md), so that the decoder, which
          locks on a sync word before it reads a frame, reads every frame:
          its Fields and Frame rows must be exactly those of the frames
          sent, every time, user group and flag, nothing more;
       b. as the chip drove it: the decoder must lock on the first frame's
          sync word and then read exactly the second frame onwards.

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<payload bytes> cycles=<cycles from P0's first change to its last>
(8 payload bytes a frame: its four words; none if no case passed), and a
last line, ACCEPT PASS or ACCEPT FAIL. The exit status is 0 only on a full
pass. Python standard library and sigrok-cli only. Written apart from the
firmware and kept from its author."""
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
    "LTC_DECODERS",
    "/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4/scratchpad/flexB/decoders_extra")
DECODER = "ltc:data=data"     # its defaults: fps 25, hfr Off

CLOCK_HZ = 1_000_000          # core clock: one cycle = 1 us
FPS = 25
BITS = 80                     # bits a frame
BIT = CLOCK_HZ // (FPS * BITS)  # 500 cycles a bit (2000 bit/s)
HALF = BIT // 2               # 250 cycles a half bit
FRAME = BITS * BIT            # 40000 cycles a frame (40 ms)
TOL = 2                       # cycles a transition may be from its ideal place
SETUP_BY = 100                # at most one change of P0 at or before this cycle
START_MIN = 2_000             # the first frame's first transition, not before
START_MAX = 20_000            # and not after
TAIL = 10_000                 # cycles the run goes on after the latest end
MAX_FRAMES = 6
PIN = 0                       # P0
SYNC = [0, 0] + [1] * 12 + [0, 1]   # bits 64 to 79, in the order sent
BMPC = 59                     # the biphase mark polarity correction bit at 25 fps
PRE = 10_000                  # adjustment a: samples added in front of the capture
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")


# ------------------------------------------------------------ the frame

def bcd(v):
    return (v // 10) << 4 | v % 10


def frame_bits(frame):
    """The 80 bits of one frame, in the order sent (bit 0 first).

    SMPTE ST 12-1: bits 0-3 frame units, 4-7 user group 1, 8-9 frame tens,
    10 drop frame, 11 colour frame, 12-15 group 2, 16-19 seconds units,
    20-23 group 3, 24-26 seconds tens, 27 BGF0 (at 25 fps), 28-31 group 4,
    32-35 minutes units, 36-39 group 5, 40-42 minutes tens, 43 BGF2, 44-47
    group 6, 48-51 hours units, 52-55 group 7, 56-57 hours tens, 58 BGF1,
    59 polarity correction (at 25 fps), 60-63 group 8, 64-79 the sync word
    0011111111111101. Every field least significant bit first. The flags
    are 0 (the task sheet fixes them); the polarity bit makes the number of
    1s in the 80 bits even, so every frame begins at the same level."""
    hh, mm, ss, ff, user = frame
    digits = {0: ff % 10, 8: ff // 10, 16: ss % 10, 24: ss // 10,
              32: mm % 10, 40: mm // 10, 48: hh % 10, 56: hh // 10}
    width = {0: 4, 8: 2, 16: 4, 24: 3, 32: 4, 40: 3, 48: 4, 56: 2}
    bits = [0] * BITS
    for at, d in digits.items():
        for k in range(width[at]):
            bits[at + k] = (d >> k) & 1
    for g in range(8):
        for k in range(4):
            bits[8 * g + 4 + k] = (user[g] >> k) & 1
    bits[64:80] = SYNC
    bits[BMPC] = sum(bits) % 2
    return bits


def run_bits(frames):
    return [b for f in frames for b in frame_bits(f)]


def ideal_offsets(frames):
    """Where every transition of the run belongs, in cycles after the first:
    one at the start of every bit, one more in the middle of every 1, and
    the closing one at the end of the last bit."""
    at = []
    for k, b in enumerate(run_bits(frames)):
        at.append(k * BIT)
        if b:
            at.append(k * BIT + HALF)
    at.append(len(frames) * FRAME)
    return at


def time_text(frame):
    hh, mm, ss, ff, _ = frame
    return "%02d:%02d:%02d:%02d" % (hh, mm, ss, ff)


def decoder_wants(frame):
    """The decoder's Fields and Frame rows for one frame it has locked on,
    in its order: for each 16-bit word of bits 0-63, its fields from the
    frame layout (time digit, user group, time tens, the drop frame flag in
    word 0 and BGF1 in word 3, the flag in the word's bit 11, user group),
    then the sync word and the time."""
    bits = frame_bits(frame)
    out = []
    for w in range(4):
        v = sum(bits[16 * w + k] << k for k in range(16))
        out += [": %X" % (v & 15), ": %X" % (v >> 4 & 15),
                ": %X" % (v >> 8 & (7 if w in (1, 2) else 3))]
        if w in (0, 3):
            out.append(": %X" % (v >> 10 & 1))
        out += [": %X" % (v >> 11 & 1), ": %X" % (v >> 12 & 15)]
    return out + [": Sync", time_text(frame)]


# ------------------------------------------------------- the host interface

def tx_words(frames):
    """The TX words of one run, as the task sheet defines them: four per
    frame, (seconds << 8 | frames) in BCD, user groups 1-4 (group 1 in bits
    3..0), (hours << 8 | minutes) in BCD, user groups 5-8 (group 5 in bits
    3..0). Payload only: nothing about the line."""
    words = []
    for hh, mm, ss, ff, u in frames:
        words += [bcd(ss) << 8 | bcd(ff),
                  u[0] | u[1] << 4 | u[2] << 8 | u[3] << 12,
                  bcd(hh) << 8 | bcd(mm),
                  u[4] | u[5] << 4 | u[6] << 8 | u[7] << 12]
    return words


def flag_name(arg):
    if not arg.startswith("-"):
        return None
    name = arg.lstrip("-")
    hits = [name] if name in SIM_FLAGS else [f for f in SIM_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else (pe_sim takes any unambiguous prefix of a flag's name).
    P0 must be push-pull and every other pin left an input."""
    i = 0
    modes = {p: "in" for p in range(8)}
    while i < len(args):
        name = flag_name(args[i])
        if name in ("tx", "cycles", "stimulus", "inputs"):
            return "run_args.txt must not give -%s: the test does" % name
        if name not in ("config", "mode"):
            return "run_args.txt may hold only -config and -mode flags, not %r" % args[i]
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        if name == "mode":
            p, _, m = args[i + 1].partition("=")
            if not p.isdigit() or not 0 <= int(p) < 8 or m not in ("pp", "od", "in"):
                return "run_args.txt: bad -mode value %r" % args[i + 1]
            modes[int(p)] = m
        i += 2
    if modes[PIN] != "pp":
        return "P0 must be push-pull (-mode 0=pp), got %s" % modes[PIN]
    other = ["P%d=%s" % (p, m) for p, m in modes.items() if p != PIN and m != "in"]
    if other:
        return "only P0 may be an output; got " + ", ".join(other)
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


def adjusted(changes, t0):
    """Adjustment a: the capture shifted PRE samples later, and everything
    before the first frame replaced by the line at the level opposite to the
    one before the first frame, then one sync word whose last half bit ends
    at the first frame's first transition, at the level the chip held there.
    The chip's own changes from t0 on are kept exactly."""
    before = [v for c, v in changes if c < t0][-1]
    edges, at = [], t0 + PRE - len(SYNC) * BIT
    for k, b in enumerate(SYNC):
        edges.append(at + k * BIT)
        if b:
            edges.append(at + k * BIT + HALF)
    # An odd number of transitions (29) ends at `before` if it starts at its opposite.
    level = before ^ (len(edges) % 2)
    out = [(0, level)]
    for e in edges:
        level ^= 1
        out.append((e, level))
    assert level == before
    out += [(c + PRE, v) for c, v in changes if c >= t0]
    return out


def write_vcd(path, changes, end):
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n$var wire 1 ! data $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        for cycle, level in changes:
            if cycle < end:
                f.write("#%d\n%d!\n" % (cycle, level))
        f.write("#%d\n" % end)


def sigrok_rows(changes, end):
    """sigrok's ltc decoder on the capture: the texts of its Fields and
    Frame rows, in its order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "p0.vcd")
        write_vcd(path, changes, end)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER,
               "-A", "ltc=fields:tag", "--protocol-decoder-samplenum"]
        env = dict(os.environ, SIGROKDECODE_DIR=DECODERS, PYTHONDONTWRITEBYTECODE="1")
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or "rror" in out.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(out.stderr.split())[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append(m.group(3).strip())
    return found


def frames_in(rows):
    """The time texts among the decoder's rows (for messages)."""
    return [r for r in rows if re.fullmatch(r"\d\d:\d\d:\d\d[:;]\d\d", r)]


# ------------------------------------------------------------ the checks

def where(k):
    """Bit k of the run, in words."""
    f, b = divmod(k, BITS)
    return "frame %d bit %d" % (f, b)


def first_edge(changes):
    """(t0, objections): the first frame's first transition."""
    edges = [c for c, _ in changes[1:]]
    early = [e for e in edges if e <= SETUP_BY]
    if len(early) > 1:
        return None, ["P0 changes %d times by cycle %d, at most once allowed" % (len(early), SETUP_BY)]
    rest = edges[len(early):]
    if not rest:
        return None, ["P0 never begins a frame"]
    t0 = rest[0]
    if t0 < START_MIN:
        return t0, ["the first frame begins at cycle %d, not before %d allowed" % (t0, START_MIN)]
    if t0 > START_MAX:
        return t0, ["the first frame begins at cycle %d, limit %d" % (t0, START_MAX)]
    return t0, []


def check_waveform(frames, changes, cycles):
    """The limits of the task sheet, from the pins."""
    if not changes or changes[0][0] != 0:
        return None, ["no level for P0 at cycle 0 in the simulator's output"]
    t0, errs = first_edge(changes)
    if errs:
        return t0, errs
    got = [c - t0 for c, _ in changes if c >= t0]
    want = ideal_offsets(frames)
    edge_of = []  # for messages: which bit each ideal transition belongs to
    for k, b in enumerate(run_bits(frames)):
        edge_of.append("the start of %s" % where(k))
        if b:
            edge_of.append("the middle of %s (a 1)" % where(k))
    edge_of.append("the end of the last bit (the closing transition)")
    for i, (a, w) in enumerate(zip(got, want)):
        if abs(a - w) > TOL:
            errs.append("transition %d is %d cycles after the first, ideal %d for %s (limit +-%d)"
                        % (i, a, w, edge_of[i], TOL))
            break
    else:
        if len(got) < len(want):
            errs.append("%d transitions, wanted %d: none at %s (ideal %d)"
                        % (len(got), len(want), edge_of[len(got)], want[len(got)]))
        elif len(got) > len(want):
            errs.append("%d transitions, wanted %d: a stray one %d cycles after the first"
                        % (len(got), len(want), got[len(want)]))
    # Every frame begins at the same level (what the polarity bit is for).
    def level_at(c):
        return [v for t, v in changes if t <= c][-1]
    starts = [level_at(t0 + k * FRAME + TOL + 1) for k in range(len(frames))]
    if len(set(starts)) > 1:
        errs.append("the frames do not all begin at the same level: %s" % starts)
    if t0 + len(frames) * FRAME + TOL >= cycles:
        errs.append("the run ended before the last frame did")
    return t0, errs


def check_decoder(frames, changes, cycles, t0):
    errs = []
    # a: every frame, after a sync word written in front.
    rows = sigrok_rows(adjusted(changes, t0), cycles + PRE)
    want = ["NoSync"] + [r for f in frames for r in decoder_wants(f)]
    if rows != want:
        got_t = frames_in(rows)
        want_t = [time_text(f) for f in frames]
        if got_t != want_t:
            errs.append("with a sync word in front, the decoder read the frames %s, wanted %s"
                        % (got_t, want_t))
        else:
            i = next((i for i in range(min(len(rows), len(want))) if rows[i] != want[i]),
                     min(len(rows), len(want)))
            errs.append("with a sync word in front, the decoder's field %d is %r, wanted %r"
                        % (i, rows[i] if i < len(rows) else None, want[i] if i < len(want) else None))
    # b: as the chip drove it, locking on the first frame's sync word.
    rows = sigrok_rows(changes, cycles)
    want = ["NoSync"] + [r for f in frames[1:] for r in decoder_wants(f)]
    if rows != want:
        errs.append("as driven, the decoder read the frames %s, wanted %s (the first frame is "
                    "where it locks)" % (frames_in(rows), [time_text(f) for f in frames[1:]]))
    return errs


def judge(frames, sim_stdout, cycles):
    """Every objection to one run, each marked with the check that made it."""
    changes = p0_changes(sim_stdout)
    t0, errs = check_waveform(frames, changes, cycles)
    errs = ["waveform: " + e for e in errs]
    if t0 is not None:
        errs += ["decoder: " + e for e in check_decoder(frames, changes, cycles, t0)]
    return errs


# ------------------------------------------------------------------ running

def run_cycles(frames):
    """N in the task sheet: 20000 + 40000 a frame + 10000."""
    return START_MAX + len(frames) * FRAME + TAIL


def run_case(run_dir, args, frames):
    """(objections, cycles from P0's first change to its last or None)."""
    words = tx_words(frames)
    cycles = run_cycles(frames)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("0x%04X\n" % w for w in words))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "ltc.s"),
               "-tx", tx, "-cycles", str(cycles)] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])], None
    moved = [c for c, _ in p0_changes(out.stdout)[1:]]
    return judge(frames, out.stdout, cycles), (moved[-1] - moved[0] if moved else None)


def next_time(t):
    hh, mm, ss, ff = t
    ff += 1
    if ff == FPS:
        ff, ss = 0, ss + 1
    if ss == 60:
        ss, mm = 0, mm + 1
    if mm == 60:
        mm, hh = 0, hh + 1
    if hh == 24:
        hh = 0
    return hh, mm, ss, ff


def running(start, n, users):
    """n frames counting up from start, the user groups of each from users(k)."""
    out, t = [], start
    for k in range(n):
        out.append(t + (users(k),))
        t = next_time(t)
    return out


EXAMPLE = [(1, 23, 45, 12, [0xE, 0x1, 0x5, 0x0, 0xC, 0x7, 0x3, 0xA])]


def cases_for(seed):
    """(name, frames): fixed cases, then seeded random ones."""
    fixed = [
        ("the task sheet's example", EXAMPLE),
        ("midnight, all user bits 0", [(0, 0, 0, 0, [0] * 8)]),
        ("the largest digits, all user bits 1", [(23, 58, 57, 24, [0xF] * 8)]),
        ("counting over an hour, polarity bit both ways",
         running((9, 59, 59, 22), 4, lambda k: [(k * 3 + g) & 15 for g in range(8)])),
        ("six frames, alternating user bits",
         running((17, 30, 0, 0), 6, lambda k: [0x5 if (g + k) % 2 else 0xA for g in range(8)])),
        ("times out of order",
         [(12, 0, 0, 0, [1, 2, 4, 8, 8, 4, 2, 1]), (0, 0, 0, 24, [0] * 8),
          (20, 40, 50, 10, [9, 9, 9, 9, 0, 0, 0, 0])]),
    ]
    rng = random.Random(seed)
    rand = []

    def rtime():
        return (rng.randrange(24), rng.randrange(60), rng.randrange(60), rng.randrange(FPS))

    def ruser():
        return [rng.randrange(16) for _ in range(8)]

    for n in range(8):
        count = rng.randint(1, MAX_FRAMES)
        if n % 2:
            frames = [rtime() + (ruser(),) for _ in range(count)]
        else:
            fixed_user = ruser()
            frames = running(rtime(), count, lambda k, u=fixed_user: u if k % 2 else ruser())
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
    if not os.path.isfile(os.path.join(DECODERS, "ltc", "pd.py")):
        setup.append("the ltc decoder is not in %s" % DECODERS)
    for name in ("pe_sim", "ltc.s", "run_args.txt"):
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
            rate = (8 * len(frames), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d frame%s, %s to %s): %s"
              % (n, name, len(frames), "" if len(frames) == 1 else "s",
                 time_text(frames[0]), time_text(frames[-1]), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
