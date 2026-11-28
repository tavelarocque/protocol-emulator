#!/usr/bin/env python3
"""Hidden acceptance test for the blind HDMI-CEC initiator firmware (decoder `cec`, sigrok-cli 0.7.2's own).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (cec.s, run_args.txt) and pe_sim, which may be a
wrapper script: it is always invoked as RUN_DIR/pe_sim.

The chip is a CEC initiator on one open-drain line, P0, at a 10 MHz core
clock (one cycle = 100 ns). It sends the messages the host asks for and
reads the acknowledgement of every block from the line. A scripted
follower pulls the line low in the ACK bits it acknowledges (or, in a
broadcast, rejects), at fixed times given to the simulator as -stimulus.
The task sheet fixes when every bit falls, so the script lines up.

For each case (a list of messages, each with the block at which the
follower makes it fail, if any) the test
  1. builds the TX words the task sheet defines and the follower's
     stimulus, and first requires sigrok's CEC decoder to decode an ideal
     capture of the line (an ideal initiator plus that stimulus) to exactly
     the wanted blocks, bits and acknowledgements, so the input is a real
     instance of the protocol;
  2. runs RUN_DIR/pe_sim on RUN_DIR/cec.s with those words and the stimulus;
  3. checks the chip's P0 output directly: released at the start, exactly
     the edges of the schedule (the start bit, every bit of every block
     sent, nothing after a block that failed, nothing between messages or
     after the last), each within +-TOL cycles of its place, counted from
     cycle 0 of the run, so an error cannot add up;
  4. turns the line (the chip's output AND the follower's) into a logic
     capture (a VCD at 10 MHz, one sample per cycle) and has sigrok-cli's
     `cec` decoder read it: its annotations must be exactly the wanted
     start bits, bits, bytes, EOM bits, ACK/NACK, frames and results, in
     order, with no warning and nothing extra;
  5. requires the "rx" words to be one word per block sent, 1 if the block
     was accepted and 0 if it failed, in order, nothing extra.

Prints one line per case, then for the last passing case
    RATE bytes=<blocks sent> cycles=<cycles from first to last pin change>
and a last line ACCEPT PASS or ACCEPT FAIL. Exit status 0 only on a full
pass. Python standard library and sigrok-cli only.

The decoder is sigrok-cli 0.7.2's packaged one, as in the repository's own
chip-level test: SIGROKDECODE_DIR is left as it is unless CEC_DECODERS is
set in the environment, which names another decoder folder."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

DECODERS = os.environ.get("CEC_DECODERS", "")   # "" = sigrok-cli's packaged decoders

CLOCK_HZ = 10_000_000      # core clock: one cycle = 100 ns
MS = 10_000                # cycles per millisecond
FIRST = 150_000            # place of the first message's start-bit fall (15 ms)
START_LOW = 37_000         # start bit: low 3.7 ms
START_PERIOD = 45_000      # start bit: 4.5 ms from its fall to the next fall
BIT = 24_000               # data bit period, 2.4 ms
ZERO_LOW = 15_000          # a logical 0 is low 1.5 ms
ONE_LOW = 6_000            # a logical 1 is low 0.6 ms
FREE = 7 * BIT             # signal free time before the next message: 7 bit periods
TOL = 200                  # cycles an edge may be from its place (20 us)
ACK_FROM = 1_000           # the follower pulls the ACK bit low from 0.1 ms after its place
ACK_TO = ZERO_LOW          # to 1.5 ms after it
MAX_BLOCKS = 16

CEC = 0                    # P0
REQUIRED_MODES = {0: "od"}
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")


# ---------------------------------------------------------------- messages
#
# A message is (blocks, fail): blocks is the list of 1 to 16 bytes (the
# header block first), fail is None if the follower accepts every block,
# or the index of the block it makes fail. The initiator sends blocks up to
# and including that one, and no more.

def is_broadcast(blocks):
    return blocks[0] & 0x0F == 0x0F


def sent(msg):
    blocks, fail = msg
    return len(blocks) if fail is None else fail + 1


def accepted(msg):
    """One bool per block sent: did the block pass its acknowledgement?"""
    _, fail = msg
    return [fail is None or b != fail for b in range(sent(msg))]


def block_bits(msg, b):
    """The 10 bits of block b as the initiator sends them: 8 information
    bits MSB first, EOM (1 only in the message's last block), ACK sent as 1."""
    blocks, _ = msg
    byte = blocks[b]
    return [(byte >> (7 - i)) & 1 for i in range(8)] + [int(b == len(blocks) - 1), 1]


def schedule(msgs):
    """The chip's P0 edges as [(place, level, what)], the follower's low
    pulses as [(from, to)], and the place the next message would start."""
    edges, pulls, s = [], [], FIRST
    for m, msg in enumerate(msgs):
        edges.append((s, 0, "message %d start bit fall" % m))
        edges.append((s + START_LOW, 1, "message %d start bit rise" % m))
        k = sent(msg)
        ok = accepted(msg)
        for b in range(k):
            for i, v in enumerate(block_bits(msg, b)):
                fall = s + START_PERIOD + BIT * (10 * b + i)
                name = "message %d block %d %s" % (m, b, "bit %d" % (7 - i) if i < 8 else ("EOM", "ACK")[i - 8])
                edges.append((fall, 0, name + " fall"))
                edges.append((fall + (ONE_LOW if v else ZERO_LOW), 1, name + " rise"))
                if i == 9:
                    # directed: the follower pulls low to acknowledge;
                    # broadcast: a follower pulls low to reject.
                    if ok[b] != is_broadcast(msg[0]):
                        pulls.append((fall + ACK_FROM, fall + ACK_TO))
        s = s + START_PERIOD + BIT * 10 * k + FREE
    return edges, pulls, s


def run_cycles(msgs):
    return schedule(msgs)[2]


def blocks_sent(msgs):
    return sum(sent(m) for m in msgs)


# ------------------------------------------------------- the host interface

def tx_words(msgs):
    """The task sheet's TX words: per message the number of blocks n, then
    n words, one block each (bits 7..0), the header block first."""
    words = []
    for blocks, _ in msgs:
        words.append(len(blocks))
        words += list(blocks)
    return words


def rx_words(msgs):
    """One word per block sent: 1 if it was accepted, 0 if it failed."""
    return [int(a) for m in msgs for a in accepted(m)]


# ------------------------------------------------------------- the follower

def stimulus(msgs):
    """[(cycle, levels)] for -stimulus: the follower's side of the pins."""
    lines = [(0, 0xFF)]
    for a, b in schedule(msgs)[1]:
        lines.append((a, 0xFF & ~(1 << CEC)))
        lines.append((b, 0xFF))
    return lines


# -------------------------------------------------------- run_args.txt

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
            return "run_args.txt must not give -%s: the test does" % name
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
    if modes[CEC] != "od":
        return "P0 (the CEC line) must be open-drain (-mode 0=od); got %s" % modes[CEC]
    return None


# ------------------------------------------------- from pe_sim to the wire

def parse_sim(stdout):
    """([(cycle, outputs)], [rx words])."""
    outs, rx = [], []
    for line in stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            outs.append((int(part[1]), int(part[2], 16)))
        elif len(part) == 3 and part[0] == "rx":
            rx.append(int(part[2]))
    return outs, rx


def p0_edges(outs):
    """[(cycle, level)] of every change of the chip's P0 output after cycle 0."""
    edges, cur = [], 1
    for c, v in outs:
        lvl = v & 1
        if c == 0:
            cur = lvl
            continue
        if lvl != cur:
            edges.append((c, lvl))
            cur = lvl
    return edges


def lows_of(edges, cycles):
    """Low intervals [a, b) from alternating edges of a line that starts high."""
    out, fell = [], None
    for c, v in edges:
        if v == 0 and fell is None:
            fell = c
        elif v == 1 and fell is not None:
            out.append((fell, c))
            fell = None
    if fell is not None:
        out.append((fell, cycles))
    return out


def line_edges(chip_edges, pulls, cycles):
    """The line's edges: low whenever the chip or the follower pulls it low."""
    ivs = sorted(lows_of(chip_edges, cycles) + [(a, min(b, cycles)) for a, b in pulls if a < cycles])
    merged = []
    for a, b in ivs:
        if merged and a <= merged[-1][1]:
            merged[-1][1] = max(merged[-1][1], b)
        else:
            merged.append([a, b])
    edges = []
    for a, b in merged:
        edges.append((a, 0))
        if b < cycles:
            edges.append((b, 1))
    return edges


# ------------------------------------------------------------- the checks

def check_waveform(msgs, outs, cycles):
    """The task sheet's limits, from the chip's P0 output. Returns objections."""
    if not outs or outs[0][0] != 0:
        return ["no pin levels at cycle 0 in the simulator's output"]
    if outs[0][1] & 1 != 1:
        return ["P0 is not released at cycle 0"]
    got = p0_edges(outs)
    want = schedule(msgs)[0]
    for k, (place, level, what) in enumerate(want):
        if k >= len(got):
            return ["P0 has only %d edges, %d wanted: missing the %s (place %d)"
                    % (len(got), len(want), what, place)]
        c, v = got[k]
        if v != level or abs(c - place) > TOL:
            return ["P0 edge %d is a %s at cycle %d; wanted the %s at %d +-%d"
                    % (k, ("fall", "rise")[v], c, what, place, TOL)]
    if len(got) > len(want):
        c, v = got[len(want)]
        return ["P0 has %d edges, %d wanted: an extra %s at cycle %d"
                % (len(got), len(want), ("fall", "rise")[v], c)]
    return []


def vcd_text(edges, cycles):
    out = ["$timescale %d ns $end" % (1_000_000_000 // CLOCK_HZ),
           "$scope module cec $end",
           "$var wire 1 ! cec $end",
           "$upscope $end",
           "$enddefinitions $end",
           "#0", "1!"]
    for c, v in edges:
        out.append("#%d" % c)
        out.append("%d!" % v)
    out.append("#%d" % cycles)
    return "\n".join(out) + "\n"


def sigrok_annotations(edges, cycles):
    """The decoder's annotation texts, in its order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "cec.vcd")
        with open(path, "w") as f:
            f.write(vcd_text(edges, cycles))
        env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
        if DECODERS:
            env["SIGROKDECODE_DIR"] = DECODERS
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", "cec:cec=cec", "-A", "cec"]
        run = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if run.returncode != 0 or "srd:" in run.stderr or "Traceback" in run.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(run.stderr.split())[:200])
    out = []
    for line in run.stdout.splitlines():
        m = re.match(r"cec-1: (.*)$", line)
        if m:
            out.append(m.group(1).strip())
    return out


# The decoder's warning row. Its result texts ("HDR: ...") may say
# "OPC: Invalid" for an opcode missing from its table, which is no warning.
WARNING = re.compile(r"Invalid|Expected|ERROR|exceeds|below")


def want_annotations(msgs):
    """What the decoder must print, in its order: per message ST; per block
    sent its 8 bits, the byte, EOM=N or EOM=Y, ACK or NACK; then the frame's
    bytes and its result. The result text's "HDR: ... | OPC: ..." middle
    names addresses and opcodes from the decoder's own tables and is
    checked only for its "HDR: " start and its "| R: " end."""
    out = []
    for msg in msgs:
        blocks, _ = msg
        ok = accepted(msg)
        out.append("ST")
        for b in range(sent(msg)):
            bits = block_bits(msg, b)
            out += [str(x) for x in bits[:8]]
            out.append("0x%02x" % blocks[b])
            out.append("EOM=Y" if bits[8] else "EOM=N")
            out.append("ACK" if ok[b] else "NACK")
        out.append(":".join("%02x" % x for x in blocks[:sent(msg)]))
        out.append("HDR: * | R: " + ("ACK" if all(ok) else "NACK"))
    return out


def compare(got, want, what):
    def same(g, w):
        if w.startswith("HDR: * | R: "):
            return g.startswith("HDR: ") and g.endswith(w[len("HDR: *"):])
        return g == w
    for i, (g, w) in enumerate(zip(got, want)):
        if not same(g, w):
            return ["%s %d is %r, wanted %r" % (what, i, g, w)]
    if len(got) != len(want):
        return ["%d %ss, wanted %d (first extra or missing: %r)"
                % (len(got), what, len(want), (got[len(want):] or want[len(got):])[0])]
    return []


def check_decoder(msgs, edges, cycles):
    got = sigrok_annotations(edges, cycles)
    warn = [t for t in got if not t.startswith("HDR: ") and WARNING.search(t)]
    if warn:
        return ["the decoder warns: %r" % warn[0]]
    return compare(got, want_annotations(msgs), "annotation")


def ideal_edges(msgs):
    """An ideal initiator's P0 edges: every edge on its place. Used only to
    check the stimulus (step 1)."""
    return [(p, v) for p, v, _ in schedule(msgs)[0]]


def check_stimulus(msgs):
    """The decoder must read the ideal line (an ideal initiator plus the
    follower) as the wanted messages: the scripted follower is a real CEC
    follower to this decoder."""
    cycles = run_cycles(msgs)
    _, pulls, _ = schedule(msgs)
    return check_decoder(msgs, line_edges(ideal_edges(msgs), pulls, cycles), cycles)


def check_rx(msgs, rx):
    return compare(["0x%04x" % w for w in rx], ["0x%04x" % w for w in rx_words(msgs)], "rx word")


def judge(msgs, sim_stdout, cycles):
    outs, rx = parse_sim(sim_stdout)
    errs = ["waveform: " + e for e in check_waveform(msgs, outs, cycles)]
    if outs and outs[0][0] == 0:
        _, pulls, _ = schedule(msgs)
        try:
            errs += ["decoder: " + e for e in
                     check_decoder(msgs, line_edges(p0_edges(outs), pulls, cycles), cycles)]
        except Exception as e:  # a decoder that falls over is a failure
            errs.append("decoder: %s: %s" % (type(e).__name__, e))
    errs += ["rx: " + e for e in check_rx(msgs, rx)]
    return errs


# ------------------------------------------------------------------ running

def run_case(run_dir, args, msgs):
    """(objections, cycles from the first pin change to the last or None)."""
    bad = check_stimulus(msgs)
    if bad:
        return ["judge: the ideal line does not decode: " + bad[0]], None
    cycles = run_cycles(msgs)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in tx_words(msgs)))
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, v) for c, v in stimulus(msgs)))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "cec.s"),
               "-tx", tx, "-stimulus", st, "-cycles", str(cycles)] + args
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if run.returncode != 0:
        said = " ".join(run.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (run.returncode, said[:200])], None
    outs, _ = parse_sim(run.stdout)
    moved = [c for c, _ in outs[1:]]
    return judge(msgs, run.stdout, cycles), (moved[-1] - moved[0] if moved else None)


def random_message(rng):
    n = rng.choice((1, 2, 2, 3, 3, 4, 5, rng.randint(1, MAX_BLOCKS)))
    src = rng.randrange(16)
    dst = 15 if rng.random() < 0.3 else rng.randrange(16)
    blocks = [(src << 4) | dst] + [rng.randrange(256) for _ in range(n - 1)]
    fail = rng.randrange(n) if rng.random() < 0.4 else None
    return (blocks, fail)


def cases_for(seed):
    """(name, messages): fixed cases, then seeded random ones."""
    fixed = [
        ("the task sheet's example", [([0x40, 0x36], None)]),
        ("polls: one answered, one not", [([0x33], None), ([0x3B], 0)]),
        ("broadcasts: accepted, rejected at block 2",
         [([0x4F, 0x87, 0x00, 0x0C, 0x03], None), ([0x0F, 0x80, 0x10, 0x00, 0x20, 0x00], 2)]),
        ("directed: fails at the header, in the middle, at the last block",
         [([0x1E, 0x90, 0x00], 0), ([0x50, 0x7A, 0x55, 0xAA, 0x01], 2), ([0x05, 0x7E, 0x00], 2),
          ([0xE0, 0x00], None)]),
        ("sixteen blocks, all ones then all zeros",
         [([0xFF] * 16, None), ([0x00] * 16, None)]),
        ("sixteen blocks, the last one fails, then a broadcast rejected at its header",
         [([0x80 + (i * 37) % 128 for i in range(16)], 15), ([0xFF, 0x36], 0)]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, 4) if n % 2 else rng.randint(1, 2)
        rand.append(("random %d" % n, [random_message(rng) for _ in range(count)]))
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
    if DECODERS and not os.path.isdir(os.path.join(DECODERS, "cec")):
        setup.append("the cec decoder is not in %s" % DECODERS)
    for name in ("pe_sim", "cec.s", "run_args.txt"):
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
    for n, (name, msgs) in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, msgs)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (blocks_sent(msgs), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %d message%s, %d block%s sent): %s"
              % (n, name, len(msgs), "" if len(msgs) == 1 else "s",
                 blocks_sent(msgs), "" if blocks_sent(msgs) == 1 else "s", status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
