#!/usr/bin/env python3
"""Hidden acceptance test for the blind SpaceWire sender firmware (decoder
`spacewire`, sigrok pull request 82).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (spacewire.s, run_args.txt) and pe_sim, which may
be a wrapper script: it is always invoked as RUN_DIR/pe_sim. The task sheet
fixes what the TX words mean, and this test builds them itself.

The chip is a SpaceWire sender: Data on P0 and Strobe on P1, both push-pull,
core clock 50 MHz, 10 Mbit/s (5 cycles a bit). For each case (a list of
packets, each a list of bytes and its end marker, EOP or EEP) the test
  1. builds the TX words the task sheet defines: one word per byte, bits
     7..0 the byte, bit 8 set on the last byte of a packet ended by EOP,
     bit 9 set on the last byte of a packet ended by EEP, the rest 0;
  2. runs RUN_DIR/pe_sim on RUN_DIR/spacewire.s with those words;
  3. checks the waveform directly, from the printed changes of P0 and P1:
     both lines low by cycle 100 and still until the first bit, which
     comes between cycle 1100 and 3000; from then on every change moves
     exactly one of the two lines; every change within +-1 cycle of its
     place on a 5-cycle grid counted from the first one, and no two
     changes closer than 4 cycles; the bits so recovered (a bit is the
     level of Data after its change) are exactly 1 to 16 NULLs, then the
     packets' characters back to back, each with its odd parity, then
     NULLs that go on to the end of the run;
  4. turns both lines into a logic capture (a VCD at 50 MHz, one sample
     per cycle, exactly as printed, the start-up levels included) and has
     sigrok-cli's spacewire decoder read it: its character, control-code,
     time-code and warning annotations must be a NULL to start from, at
     most 15 more NULLs, then exactly the packets' characters, in order,
     then NULLs only, with no parity error and no time-code (README.md).

Prints one line per case, then one line for the last case that passed,
    RATE bytes=<payload bytes> cycles=<cycles from the first change of P0 or P1 to the last>
(none if no case passed), and a last line, ACCEPT PASS or ACCEPT FAIL. The
exit status is 0 only on a full pass. Python standard library and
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
    "SPACEWIRE_DECODERS",
    "/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4/scratchpad/flexB/decoders_extra")

CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
BIT = 5                      # cycles a bit: 100 ns, 10 Mbit/s
TOL = 1                      # cycles a change may be from its place
MIN_SEP = 4                  # cycles between two neighbouring changes, at least
LOW_BY = 100                 # both lines driven low by this cycle
START_MIN = 1100             # the first bit's change, not before this cycle
START_MAX = 3000             # and not after this one
NULLS_MIN, NULLS_MAX = 1, 16 # NULLs before the first data character
MAX_BYTES = 64               # bytes in a packet, 1 to this
MAX_PACKETS = 6              # packets in one run
TAIL = 2000                  # cycles the run goes on after the latest end allowed
END_NEAR = 2 * BIT           # the last change must be this close to the run's end
EOP_FLAG, EEP_FLAG = 0x100, 0x200
D, S = 0, 1                  # P0 Data, P1 Strobe
REQUIRED_MODES = {D: "pp", S: "pp"}
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")
DECODER = "spacewire:data=d:strobe=s"
ROWS = "spacewire=ctrl-char:data-char:code:time:warning"

# Control characters: the data-control flag is 1, then two bits, in the
# order sent (ECSS-E-ST-50-12C: FCT 00, EOP "type 10", EEP "type 01",
# ESC 11, the type's low bit sent first).
CONTROL = {"FCT": (0, 0), "EOP": (0, 1), "EEP": (1, 0), "ESC": (1, 1)}


# ---------------------------------------------------------------- the code

def char_body(ch):
    """(data-control flag, [the bits after it]) of one character. A data
    character is an int, the byte, sent least significant bit first."""
    if isinstance(ch, int):
        return 0, [(ch >> k) & 1 for k in range(8)]
    return 1, list(CONTROL[ch])


def encode(chars):
    """The bits of a row of characters, each with its parity bit: odd
    parity over the bits after the previous character's flag and this
    character's flag. The first character's parity has no earlier one to
    cover, which gives 0 for the first NULL, as the standard has it."""
    bits, prev = [], []
    for ch in chars:
        flag, body = char_body(ch)
        p = 1 ^ (sum(prev) + flag) % 2
        bits += [p, flag] + body
        prev = body
    return bits


def null_chars(n):
    return ["ESC", "FCT"] * n


def content_chars(packets):
    """The packets' characters: each packet's bytes, then its end marker."""
    out = []
    for data, end in packets:
        out += list(data) + [end]
    return out


def stream_chars(packets, nulls_before, nulls_after):
    return null_chars(nulls_before) + content_chars(packets) + null_chars(nulls_after)


# ------------------------------------------------------- the host interface

def tx_words(packets):
    """The TX words of one run, as the task sheet defines them: one word per
    byte in order, the byte in bits 7..0, bit 8 set on the last byte of a
    packet ended by EOP, bit 9 on the last byte of one ended by EEP, every
    other bit 0. Payload only: no parity, no flag, nothing about the line."""
    words = []
    for data, end in packets:
        for i, byte in enumerate(data):
            last = i == len(data) - 1
            words.append(byte | (EOP_FLAG if last and end == "EOP" else 0)
                         | (EEP_FLAG if last and end == "EEP" else 0))
    return words


def flag_name(arg):
    """The pe_sim flag an argument names, or None (prefixes allowed)."""
    if not arg.startswith("-"):
        return None
    name = arg.lstrip("-")
    hits = [name] if name in SIM_FLAGS else [f for f in SIM_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else (pe_sim takes any unambiguous prefix of a flag's name)."""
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


def modes_of(args):
    """{pin: mode} from the -mode flags (pe_sim's default is input)."""
    modes = {p: "in" for p in range(8)}
    for i in range(0, len(args) - 1, 2):
        if flag_name(args[i]) == "mode":
            p, _, m = args[i + 1].partition("=")
            if m not in ("pp", "od", "in") or not 0 <= int(p) < 8:
                raise ValueError(args[i + 1])
            modes[int(p)] = m
    return modes


def modes_problem(modes):
    bad = ["P%d=%s" % (p, modes[p]) for p, m in REQUIRED_MODES.items() if modes[p] != m]
    if bad:
        return "pin modes must be P0 pp (Data) and P1 pp (Strobe); got " + ", ".join(bad)
    return None


# ------------------------------------------------- from pe_sim to the wire

def ds_changes(sim_stdout):
    """[(cycle, d, s)] from pe_sim's "pins CYCLE XX" lines: the levels at
    the first line, then only the cycles at which P0 or P1 changed."""
    out = []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            v = int(part[2], 16)
            now = (int(part[1]), (v >> D) & 1, (v >> S) & 1)
            if not out or out[-1][1:] != now[1:]:
                out.append(now)
    return out


def write_vcd(path, changes, cycles):
    with open(path, "w") as f:
        f.write("$timescale %d ns $end\n" % (1_000_000_000 // CLOCK_HZ))
        f.write("$scope module pins $end\n")
        f.write("$var wire 1 ! d $end\n$var wire 1 \" s $end\n")
        f.write("$upscope $end\n$enddefinitions $end\n")
        last = (None, None)
        for cycle, d, s in changes:
            if cycle >= cycles:
                break
            f.write("#%d\n" % cycle)
            if d != last[0]:
                f.write("%d!\n" % d)
            if s != last[1]:
                f.write("%d\"\n" % s)
            last = (d, s)
        f.write("#%d\n" % cycles)


def sigrok_annotations(changes, cycles):
    """The spacewire decoder on the capture: its annotations' texts, in order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "ds.vcd")
        write_vcd(path, changes, cycles)
        env = dict(os.environ, SIGROKDECODE_DIR=DECODERS, PYTHONDONTWRITEBYTECODE="1")
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER, "-A", ROWS,
               "--protocol-decoder-samplenum"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or "srd:" in out.stderr or "Traceback" in out.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(out.stderr.split())[:200])
    found = []
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            found.append(m.group(3).strip())
    return found


# ------------------------------------------------------------ the two checks

def recover(changes, cycles):
    """(t0, bits, objections): the bits on the wire, read from the changes
    alone, with every waveform limit of the task sheet checked on the way."""
    errs = []
    if not changes or changes[0][0] != 0:
        return None, [], ["no levels for P0 and P1 at cycle 0 in the simulator's output"]
    # Start: each line that starts high falls once, both low by LOW_BY.
    k, lev = 1, changes[0][1:]
    while lev != (0, 0) and k < len(changes):
        c, d, s = changes[k]
        if d > lev[0] or s > lev[1]:
            return None, [], ["a line rises at cycle %d before both are low" % c]
        lev, k = (d, s), k + 1
        low_at = c
    if lev != (0, 0):
        return None, [], ["P0 and P1 are never both low"]
    if changes[0][1:] != (0, 0) and low_at > LOW_BY:
        return None, [], ["P0 and P1 are both low only at cycle %d, limit %d" % (low_at, LOW_BY)]
    edges = changes[k:]
    if not edges:
        return None, [], ["no bit is ever sent"]
    t0 = edges[0][0]
    if t0 < START_MIN:
        errs.append("the first bit starts at cycle %d, not before %d allowed" % (t0, START_MIN))
    elif t0 > START_MAX:
        errs.append("the first bit starts at cycle %d, limit %d" % (t0, START_MAX))
    bits, prev = [], (0, 0, 0)
    for i, (c, d, s) in enumerate(edges):
        if (d != prev[1]) and (s != prev[2]):
            errs.append("bit %d (cycle %d): Data and Strobe both change" % (i, c))
            break
        if abs(c - (t0 + BIT * i)) > TOL:
            errs.append("bit %d starts at cycle %d, %+d from its place %d (limit +-%d)"
                        % (i, c, c - (t0 + BIT * i), t0 + BIT * i, TOL))
            break
        if i and c - prev[0] < MIN_SEP:
            errs.append("bit %d starts %d cycles after the one before, at least %d wanted"
                        % (i, c - prev[0], MIN_SEP))
            break
        bits.append(d)
        prev = (c, d, s)
    if not errs and cycles - edges[-1][0] > END_NEAR:
        errs.append("the line stops at cycle %d, %d cycles before the run ends: NULLs must go on"
                    % (edges[-1][0], cycles - edges[-1][0]))
    return t0, bits, errs


def describe(chars, i):
    """Where bit i of a row of characters falls, in words."""
    n = 0
    for k, ch in enumerate(chars):
        size = 10 if isinstance(ch, int) else 4
        if i < n + size:
            what = "0x%02X" % ch if isinstance(ch, int) else ch
            part = ["parity", "flag"][i - n] if i - n < 2 else "bit %d" % (i - n - 2)
            return "the %s of character %d (%s)" % (part, k, what)
        n += size
    return "bit %d" % i


def match_stream(packets, bits):
    """(nulls before, objections): the bits must be NULLs, the packets' own
    characters, then NULLs to the end, and long enough to hold the content
    and at least one NULL after it."""
    best = None
    for a in range(NULLS_MIN, NULLS_MAX + 1):
        head = stream_chars(packets, a, 0)
        tail = len(bits) // 8 + 2
        chars = stream_chars(packets, a, tail)
        want = encode(chars)
        n = min(len(bits), len(want))
        i = next((i for i in range(n) if bits[i] != want[i]), n)
        if i == n:
            if len(bits) < len(encode(head)) + 9:
                return a, ["only %d bits are sent, the packets and a NULL after them need %d"
                           % (len(bits), len(encode(head)) + 9)]
            return a, []
        if best is None or i > best[0]:
            best = (i, chars, a)
    i, chars, a = best
    if i < 8 * NULLS_MIN:
        return None, ["the line does not begin with a NULL (%s is wrong)" % describe(chars, i)]
    return None, ["the bits differ from what the words ask for at %s" % describe(chars, i)]


def content_annotations(packets):
    """The decoder's texts for the packets' characters."""
    return ["0x%02x" % ch if isinstance(ch, int) else ch for ch in content_chars(packets)]


def check_decoder(packets, changes, cycles):
    """The decoder's view, on its own: it finds a NULL to start from and
    reports it as "NULL" alone; after that it reports every character once
    the first bit of the next has arrived (an ESC and an FCT after it as
    "ESC", "FCT", "NULL"). So it must print "NULL", then 0 to 15 more NULLs,
    then exactly the packets' characters, then at least the ESC of a NULL
    and nothing but NULLs to the end (the last one maybe cut short), and no
    warning and no time-code at all."""
    got = sigrok_annotations(changes, cycles)
    errs = []
    if any(g in ("PE", "Parity Error") for g in got):
        errs.append("the decoder reports a parity error")
    null = ["ESC", "FCT", "NULL"]
    if not got or got[0] != "NULL":
        return errs + ["the decoder's first annotation is %r, wanted NULL" % (got[0] if got else None)]
    i, nulls = 1, 1
    while got[i:i + 3] == null:
        i, nulls = i + 3, nulls + 1
    if nulls > NULLS_MAX:
        errs.append("the decoder reads %d NULLs before the first data character, at most %d allowed"
                    % (nulls, NULLS_MAX))
    want = content_annotations(packets)
    body = got[i:i + len(want)]
    if body != want:
        k = next((k for k, (g, w) in enumerate(zip(body, want)) if g != w), len(body))
        return errs + ["the decoder's character %d of the packets is %r, wanted %r"
                       % (k, body[k] if k < len(body) else None, want[k])]
    rest = got[i + len(want):]
    if not rest:
        errs.append("the decoder shows nothing after the last end marker: NULLs must follow")
    elif rest != (null * (len(rest) // 3 + 1))[:len(rest)]:
        k = next(k for k, g in enumerate(rest) if g != null[k % 3])
        errs.append("after the packets the decoder reads %r, where only NULLs may follow" % rest[k])
    return errs


def judge(packets, sim_stdout, cycles):
    """Every objection to one run, each marked with the check that made it."""
    changes = ds_changes(sim_stdout)
    t0, bits, errs = recover(changes, cycles)
    errs = ["waveform: " + e for e in errs]
    if bits:
        _, more = match_stream(packets, bits)
        errs += ["waveform: " + e for e in more]
    if changes and changes[0][0] == 0:
        errs += ["decoder: " + e for e in check_decoder(packets, changes, cycles)]
    return errs


# ------------------------------------------------------------------ running

def run_cycles(packets):
    """Long enough for the latest start, the most NULLs, the content, and
    TAIL cycles of NULLs after it."""
    bits = len(encode(stream_chars(packets, NULLS_MAX, 0)))
    return START_MAX + BIT * bits + TAIL


def run_case(run_dir, args, packets):
    """(objections, cycles from the first change of P0 or P1 to the last, or None)."""
    words = tx_words(packets)
    cycles = run_cycles(packets)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in words))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "spacewire.s"),
               "-tx", tx, "-cycles", str(cycles)] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])], None
    moved = [c for c, _, _ in ds_changes(out.stdout)[1:]]
    return judge(packets, out.stdout, cycles), (moved[-1] - moved[0] if moved else None)


def payload_bytes(packets):
    return sum(len(data) for data, _ in packets)


def cases_for(seed):
    """(name, packets): fixed cases, then seeded random ones."""
    fixed = [
        ("the task sheet's example", [([0xA5], "EOP")]),
        ("one zero byte, EEP", [([0x00], "EEP")]),
        ("ones, a single one at each end", [([0xFF, 0x01, 0x80], "EOP")]),
        ("the task sheet's words", [([0x12, 0x34], "EOP"), ([0x56], "EEP")]),
        ("every parity", [([(1 << k) - 1 for k in range(9)] + [0x55, 0xAA], "EOP")]),
        ("64 bytes", [([(k * 73 + 29) & 0xFF for k in range(MAX_BYTES)], "EOP")]),
        ("six one-byte packets", [([b], e) for b, e in
                                  ((0x00, "EOP"), (0xFF, "EEP"), (0x7F, "EEP"),
                                   (0xFE, "EOP"), (0x33, "EOP"), (0xCC, "EEP"))]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, MAX_PACKETS)
        longest = MAX_BYTES if n % 2 else 4
        rand.append(("random %d" % n,
                     [([rng.randrange(256) for _ in range(rng.randint(1, longest))],
                       rng.choice(("EOP", "EOP", "EEP"))) for _ in range(count)]))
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
    if not os.path.isfile(os.path.join(DECODERS, "spacewire", "pd.py")):
        setup.append("the spacewire decoder is not in %s" % DECODERS)
    for name in ("pe_sim", "spacewire.s", "run_args.txt"):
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
                if problem:
                    setup.append(problem)
            except (ValueError, KeyError) as e:
                setup.append("run_args.txt: bad -mode value (%s)" % e)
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
            rate = (payload_bytes(packets), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        size = payload_bytes(packets)
        print("case %d (%s: %d packet%s, %d byte%s): %s"
              % (n, name, len(packets), "" if len(packets) == 1 else "s",
                 size, "" if size == 1 else "s", status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
