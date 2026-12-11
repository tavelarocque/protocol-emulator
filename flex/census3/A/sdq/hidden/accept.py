#!/usr/bin/env python3
"""Hidden acceptance test for the blind TI SDQ controller firmware (decoder `sdq`).

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (sdq.s, run_args.txt, optionally sdq_t1.s) and
pe_sim, which may be a wrapper script: it is always invoked as RUN_DIR/pe_sim,
with RUN_DIR as the working directory.

The chip is the SDQ host (bus master) of a TI BQ2022A 1024-bit EPROM on one
open-drain wire, P0. It sends the reset pulse, reads the presence pulse,
writes command and address bits and issues read slots; the BQ2022A, scripted
in advance with -stimulus, answers with its presence pulse and, in read
slots, the bits of its ROM, memory and CRCs. The task sheet fixes when every
pulse of the chip's belongs, so the script lines up.

For each case (a list of transactions: READ ROM, or SKIP ROM + READ
MEMORY/Field CRC from an address to the end of memory) the test
  1. builds the TX words the task sheet defines and the device's stimulus,
     and first requires sigrok's SDQ decoder to read an ideal bus (an ideal
     host plus that stimulus) as exactly the wanted breaks and bytes, so the
     input is a real instance of the protocol;
  2. runs RUN_DIR/pe_sim on RUN_DIR/sdq.s with those words, the stimulus and
     the arguments of run_args.txt;
  3. checks the chip's P0 output directly against the schedule: every low
     pulse it makes (the reset, then one per bit slot) at its place within
     +-TOL cycles, each of the right length for its kind, the reset's rise
     at its place, and no other low anywhere;
  4. turns the wire (the chip's output AND the device's, a wired-AND with a
     pull-up) into a VCD at 10 MHz, one sample per cycle, and has sigrok-cli
     run `sdq:bitrate=13158` (the repository's own test's decoder and
     option) on it: its Break and Byte annotations must be exactly the
     wanted ones, in order, nothing extra, and it must report exactly 8 bits
     per byte. Nothing is adjusted in what the decoder is handed;
  5. requires the "rx" words to be exactly the sheet's (the bytes read, then
     the status word with the CRC and presence flags), nothing extra, and no
     "rx1" words at all.

Prints one line per case, then for the last passing case
    RATE bytes=<payload bytes> cycles=<cycles from first to last P0 change>
and a last line ACCEPT PASS or ACCEPT FAIL. Exit status 0 only on a full
pass. Python standard library and sigrok-cli only."""
import os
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
DECODERS = os.environ.get("SDQ_DECODERS", os.path.join(REPO, "test", "extra_decoders"))
DECODER_ARG = "sdq:bitrate=13158"   # as in the repository's test_sdq_bq2022a

CLOCK_HZ = 10_000_000      # one cycle = 100 ns
T0 = 2000                  # the first reset falls here
RESET_LOW = 5000           # the reset rises this long after it falls (500 us)
FIRST_SLOT = 10000         # slot 0 falls this long after the reset fell
SLOT = 760                 # bit slot, 76 us
IDLE = 2000                # after a transaction's last slot, before the next reset
TOL = 3                    # cycles a falling edge (or the reset's rise) may be off
DEV_DELAY = 5              # the device starts a read-0 this long after the slot's place
LOW = {"w1": (10, 150), "w0": (600, 700), "rd": (10, 130)}  # chip low time, cycles
PD_RANGE = (150, 600)      # presence pulse delay after the reset's rise (15 to 60 us)
PP_RANGE = (1000, 2400)    # presence pulse length (100 to 240 us)
HOLD_RANGE = (400, 600)    # a read-0 lasts until this long after the slot's place (40 to 60 us)
PIN = 0                    # SDQ on P0
MEM_SIZE = 128

FLAG_CRC1, FLAG_CRC2, FLAG_ABSENT = 1, 2, 4
STATUS = 0x8000

PE_FLAGS = ("bypass", "config", "config1", "cycles", "inputs", "lines", "mode",
            "sampler", "stimulus", "thread1", "tx", "tx1", "help")
ALLOWED = ("bypass", "config", "config1", "mode", "sampler", "thread1")
T1_NAME = "sdq_t1.s"


# ------------------------------------------------------------------ the CRC

def crc8(data):
    """CRC-8 of the BQ2022A, X^8 + X^5 + X^4 + 1, from 0, bits LSB first
    (the reflected polynomial 0x8C). crc8(b"123456789") is 0xA1."""
    crc = 0
    for byte in data:
        for k in range(8):
            mix = (crc ^ (byte >> k)) & 1
            crc >>= 1
            if mix:
                crc ^= 0x8C
    return crc


# ----------------------------------------------------- the transactions
#
# A transaction is a dict:
#   kind     "rom" (READ ROM) or "mem" (SKIP ROM, READ MEMORY/Field CRC)
#   addr     start address, 0..127 (mem)
#   present  whether the device answers the reset
#   rom      the 8 ROM bytes as the device sends them (rom)
#   mem      the 128 memory bytes (mem)
#   bad1     XOR mask on the first CRC the device sends (ROM CRC / command CRC)
#   bad2     XOR mask on the data CRC (mem)
#   pd, pp   presence delay and length, cycles
#   hold     function(k) -> cycles a read-0 in device bit k is held after its place

def lsb_bits(byte):
    return [(byte >> k) & 1 for k in range(8)]


def chip_bytes(tr):
    if tr["kind"] == "rom":
        return [0x33]
    return [0xCC, 0xF0, tr["addr"], 0x00]


def dev_bytes(tr):
    if tr["kind"] == "rom":
        rom = list(tr["rom"])
        rom[7] ^= tr["bad1"]
        return rom
    a = tr["addr"]
    data = list(tr["mem"][a:])
    return [crc8([0xF0, a, 0x00]) ^ tr["bad1"]] + data + [crc8(data) ^ tr["bad2"]]


def make_rom(family, serial):
    body = [family] + list(serial)
    return bytes(body + [crc8(body)])


def tx_words(case):
    return [0x0100 if tr["kind"] == "rom" else 0x0200 | tr["addr"] for tr in case]


def status_of(tr):
    if not tr["present"]:
        return STATUS | FLAG_ABSENT
    return STATUS | (FLAG_CRC1 if tr["bad1"] else 0) | (FLAG_CRC2 if tr["bad2"] else 0)


def rx_words(case):
    out = []
    for tr in case:
        if tr["present"]:
            out += list(tr["rom"][:7]) if tr["kind"] == "rom" else list(tr["mem"][tr["addr"]:])
        out.append(status_of(tr))
    return out


def payload_bytes(case):
    return sum((7 if tr["kind"] == "rom" else MEM_SIZE - tr["addr"]) for tr in case if tr["present"])


# ---------------------------------------------------------- the schedule

def schedule(case):
    """([(transaction, T, slots)], end): T is where its reset falls; slots is
    [(place, kind, bit, label)] with kind w0, w1 or rd; end is where another
    reset would fall after the last transaction."""
    out, t = [], T0
    for n, tr in enumerate(case):
        slots = []
        if tr["present"]:
            place = t + FIRST_SLOT
            for i, byte in enumerate(chip_bytes(tr)):
                for k, b in enumerate(lsb_bits(byte)):
                    slots.append((place, "w1" if b else "w0", b,
                                  "transaction %d, written byte %d bit %d" % (n, i, k)))
                    place += SLOT
            for i, byte in enumerate(dev_bytes(tr)):
                for k, b in enumerate(lsb_bits(byte)):
                    slots.append((place, "rd", b, "transaction %d, read byte %d bit %d" % (n, i, k)))
                    place += SLOT
        out.append((tr, t, slots))
        t = t + FIRST_SLOT + SLOT * len(slots) + IDLE
    return out, t


def run_cycles(case):
    return schedule(case)[1] + 2000


# ------------------------------------------------------------- the device

def device_lows(case):
    """[(first cycle low, first cycle released)] of the scripted BQ2022A:
    its presence pulse after each reset it answers, and every read-0."""
    lows = []
    sched, _ = schedule(case)
    for tr, t, slots in sched:
        if not tr["present"]:
            continue
        rise = t + RESET_LOW
        lows.append((rise + tr["pd"], rise + tr["pd"] + tr["pp"]))
        k = 0
        for place, kind, b, _ in slots:
            if kind != "rd":
                continue
            if b == 0:
                lows.append((place + DEV_DELAY, place + tr["hold"](k)))
            k += 1
    return lows


def stimulus_lines(case):
    """The -stimulus file's lines: (cycle, levels), bit 0 the device's P0."""
    lines = [(0, 0xFF)]
    for a, b in device_lows(case):
        lines.append((a, 0xFF & ~(1 << PIN)))
        lines.append((b, 0xFF))
    return lines


# -------------------------------------------------------- run_args.txt

def flag_name(arg):
    """The pe_sim flag an argument names (exact name, else unique prefix), or None."""
    if not arg.startswith("-") or arg.startswith("--"):
        return None
    name = arg[1:]
    if name in PE_FLAGS:
        return name
    hits = [f for f in PE_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def parse_args(args):
    """(problem or None, {flag: [values]}). run_args.txt may hold -config,
    -mode, -sampler, -bypass, -config1 and -thread1 sdq_t1.s, each with a
    value, and nothing else."""
    found = {}
    i = 0
    while i < len(args):
        name = flag_name(args[i])
        if name is None:
            return "run_args.txt: %r is not a pe_sim flag (or is an ambiguous prefix)" % args[i], found
        if name not in ALLOWED:
            return "run_args.txt must not give -%s" % name, found
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i], found
        found.setdefault(name, []).append(args[i + 1])
        i += 2
    if "thread1" in found and found["thread1"] != [T1_NAME]:
        return "run_args.txt: -thread1 must name %s" % T1_NAME, found
    return None, found


def modes_problem(found):
    modes = {p: "in" for p in range(8)}
    for v in found.get("mode", []):
        p, _, m = v.partition("=")
        if not p.isdigit() or not 0 <= int(p) < 8 or m not in ("pp", "od", "in"):
            return "run_args.txt: bad -mode value %r" % v
        modes[int(p)] = m
    if modes[PIN] != "od":
        return "P0 (SDQ) must be open-drain (-mode 0=od); got %s" % modes[PIN]
    return None


# ------------------------------------------------- from pe_sim to the wire

def parse_sim(stdout):
    """([(cycle, outputs)], [rx words], [rx1 words])."""
    outs, rx, rx1 = [], [], []
    for line in stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            outs.append((int(part[1]), int(part[2], 16)))
        elif len(part) == 3 and part[0] == "rx":
            rx.append(int(part[2]))
        elif len(part) == 3 and part[0] == "rx1":
            rx1.append(int(part[2]))
    return outs, rx, rx1


def chip_lows(outs, cycles):
    """[(first cycle low, first cycle high again or None)] of the chip's P0
    output (a 'pins c XX' line gives the register at the start of cycle c)."""
    lows, cur, fell = [], 1, None
    for c, v in outs:
        if c >= cycles:
            break
        b = (v >> PIN) & 1
        if b == cur:
            continue
        if b == 0:
            fell = c
        else:
            lows.append((fell, c))
        cur = b
    if cur == 0:
        lows.append((fell, None))
    return lows


def merge(intervals, cycles):
    """Union of low intervals, as sorted disjoint [(a, b)]; touching ones merge."""
    iv = sorted((a, cycles if b is None else b) for a, b in intervals)
    out = []
    for a, b in iv:
        if out and a <= out[-1][1]:
            out[-1] = (out[-1][0], max(out[-1][1], b))
        else:
            out.append((a, b))
    return out


# ------------------------------------------------------------- the checks

def check_waveform(case, lows):
    """The sheet's limits on the chip's own P0 output."""
    sched, _ = schedule(case)
    want = []
    for n, (tr, t, slots) in enumerate(sched):
        want.append((t, "reset", None, "transaction %d, reset" % n))
        want += slots
    for k, (fall, rise) in enumerate(lows):
        if k >= len(want):
            return ["the chip pulls P0 low at cycle %d, where no pulse belongs (after %s)"
                    % (fall, want[-1][3] if want else "nothing")]
        place, kind, _, label = want[k]
        if abs(fall - place) > TOL:
            if fall < place - TOL:
                return ["the chip pulls P0 low at cycle %d; the next pulse (%s) belongs at %d (+-%d)"
                        % (fall, label, place, TOL)]
            return ["%s: P0 falls at cycle %d, its place is %d (limit +-%d)" % (label, fall, place, TOL)]
        if rise is None:
            return ["%s: P0 falls at cycle %d and is still low when the run ends" % (label, fall)]
        if kind == "reset":
            if abs(rise - (place + RESET_LOW)) > TOL:
                return ["%s: P0 rises at cycle %d, its place is %d (limit +-%d)"
                        % (label, rise, place + RESET_LOW, TOL)]
        else:
            lo, hi = LOW[kind]
            if not lo <= rise - fall <= hi:
                return ["%s (%s): P0 low for %d cycles, %d to %d allowed"
                        % (label, {"w0": "write 0", "w1": "write 1", "rd": "read"}[kind],
                           rise - fall, lo, hi)]
    if len(lows) < len(want):
        return ["the chip makes %d low pulses on P0, %d wanted; the first missing is %s (at %d)"
                % (len(lows), len(want), want[len(lows)][3], want[len(lows)][0])]
    return []


def vcd_text(line_lows, cycles):
    out = ["$timescale %d ns $end" % (1_000_000_000 // CLOCK_HZ),
           "$scope module pins $end",
           "$var wire 1 ! sdq $end",
           "$upscope $end",
           "$enddefinitions $end",
           "#0", "1!"]
    for a, b in line_lows:
        out += ["#%d" % a, "0!"]
        if b < cycles:
            out += ["#%d" % b, "1!"]
    out.append("#%d" % cycles)
    return "\n".join(out) + "\n"


def sigrok_texts(line_lows, cycles):
    """The decoder's annotation texts, in order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "sdq.vcd")
        with open(path, "w") as f:
            f.write(vcd_text(line_lows, cycles))
        env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
        if DECODERS:
            env["SIGROKDECODE_DIR"] = DECODERS
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER_ARG]
        run = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if run.returncode != 0 or "srd:" in run.stderr or "Traceback" in run.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(run.stderr.split())[:300])
    texts = []
    for line in run.stdout.splitlines():
        m = re.match(r"sdq-1: (.*)$", line)
        if m:
            texts.append(m.group(1).strip())
    return texts


def want_texts(case):
    out = []
    for tr in case:
        out.append("Break")
        if tr["present"]:
            out.append("Break")
            out += ["Byte: 0x%02x" % b for b in chip_bytes(tr) + dev_bytes(tr)]
    return out


def compare(got, want, what):
    if got == want:
        return []
    for i, (g, w) in enumerate(zip(got, want)):
        if g != w:
            return ["%s %d is %r, wanted %r" % (what, i, g, w)]
    return ["%d %ss, wanted %d (first extra or missing: %r)"
            % (len(got), what, len(want), (got[len(want):] or want[len(got):])[0])]


def check_decoder(case, line_lows, cycles):
    texts = sigrok_texts(line_lows, cycles)
    fields = [t for t in texts if not t.startswith("Bit")]
    bits = [t for t in texts if t.startswith("Bit")]
    want = want_texts(case)
    errs = compare(fields, want, "annotation")
    nbytes = sum(1 for t in want if t.startswith("Byte"))
    if not errs and len(bits) != 8 * nbytes:
        errs.append("the decoder reads %d bits, wanted %d (8 per byte)" % (len(bits), 8 * nbytes))
    return errs


def check_rx(case, rx, rx1):
    errs = compare(["0x%04x" % w for w in rx], ["0x%04x" % w for w in rx_words(case)], "rx word")
    if rx1:
        errs.append("thread 1 pushed %d word(s); the host reads thread 0 only" % len(rx1))
    return errs


def ideal_lows(case):
    """An ideal host's P0 lows: the reset at its place, 5000 cycles long;
    a write 1 low for 60 cycles, a write 0 for 650, a read strobe for 30.
    Used only to check the stimulus (step 1)."""
    lows = []
    sched, _ = schedule(case)
    for tr, t, slots in sched:
        lows.append((t, t + RESET_LOW))
        for place, kind, _, _ in slots:
            lows.append((place, place + {"w1": 60, "w0": 650, "rd": 30}[kind]))
    return lows


def check_stimulus(case):
    """The decoder must read the ideal bus as the wanted bytes: the scripted
    device is a real SDQ device."""
    cycles = run_cycles(case)
    lows = ideal_lows(case)
    line = merge(lows + device_lows(case), cycles)
    return check_waveform(case, lows) + check_decoder(case, line, cycles)


def judge(case, sim_stdout, cycles):
    outs, rx, rx1 = parse_sim(sim_stdout)
    if not outs or outs[0][0] != 0:
        return ["waveform: no pin levels at cycle 0 in the simulator's output"]
    lows = chip_lows(outs, cycles)
    errs = ["waveform: " + e for e in check_waveform(case, lows)]
    line = merge(lows + device_lows(case), cycles)
    try:
        errs += ["decoder: " + e for e in check_decoder(case, line, cycles)]
    except Exception as e:  # a decoder that falls over is a failure
        errs.append("decoder: %s: %s" % (type(e).__name__, e))
    errs += ["rx: " + e for e in check_rx(case, rx, rx1)]
    return errs


# ------------------------------------------------------------------ the cases

def hold_const(h):
    return lambda k: h


def hold_random(rng):
    """Each read-0's end drawn from HOLD_RANGE, by the transaction's own
    generator, once per bit, so every call gives the same value."""
    table = {}

    def f(k):
        if k not in table:
            table[k] = rng.randint(*HOLD_RANGE)
        return table[k]
    return f


def tr_rom(rom, present=True, bad1=0, pd=300, pp=1500, hold=hold_const(500)):
    return {"kind": "rom", "addr": 0, "present": present, "rom": bytes(rom), "mem": None,
            "bad1": bad1, "bad2": 0, "pd": pd, "pp": pp, "hold": hold}


def tr_mem(mem, addr, present=True, bad1=0, bad2=0, pd=300, pp=1500, hold=hold_const(500)):
    return {"kind": "mem", "addr": addr, "present": present, "rom": None, "mem": bytes(mem),
            "bad1": bad1, "bad2": bad2, "pd": pd, "pp": pp, "hold": hold}


EXAMPLE_ROM = make_rom(0x09, [0x3B, 0xA4, 0x17, 0x60, 0x00, 0x00])
EXAMPLE_MEM = bytes((0x5A ^ (11 * a)) & 0xFF for a in range(MEM_SIZE))


def random_case(rng, count):
    case = []
    mem = bytes(rng.randrange(256) for _ in range(MEM_SIZE))
    family = 0x09 if rng.random() < 0.7 else rng.randrange(256)
    rom = make_rom(family, [rng.randrange(256) for _ in range(6)])
    for _ in range(count):
        timing = dict(pd=rng.randint(*PD_RANGE), pp=rng.randint(*PP_RANGE),
                      hold=hold_random(random.Random(rng.randrange(1 << 32))))
        present = rng.random() > 0.1
        if rng.random() < 0.4:
            bad1 = rng.randrange(1, 256) if rng.random() < 0.2 else 0
            case.append(tr_rom(rom, present, bad1, **timing))
        else:
            addr = rng.choice([rng.randrange(MEM_SIZE), rng.randrange(96, MEM_SIZE)])
            bad1 = rng.randrange(1, 256) if rng.random() < 0.15 else 0
            bad2 = rng.randrange(1, 256) if rng.random() < 0.2 else 0
            case.append(tr_mem(mem, addr, present, bad1, bad2, **timing))
    return case


def cases_for(seed):
    """(name, case): fixed cases, then seeded random ones."""
    lo = dict(pd=PD_RANGE[0], pp=PP_RANGE[0], hold=hold_const(HOLD_RANGE[0]))
    hi = dict(pd=PD_RANGE[1], pp=PP_RANGE[1], hold=hold_const(HOLD_RANGE[1]))
    zeros, ones = bytes(MEM_SIZE), bytes([0xFF] * MEM_SIZE)
    fixed = [
        ("the task sheet's example", [tr_rom(EXAMPLE_ROM), tr_mem(EXAMPLE_MEM, 0x7C)]),
        ("one read of the last byte", [tr_mem(EXAMPLE_MEM, 0x7F)]),
        ("the whole memory, the device at its fastest",
         [tr_rom(make_rom(0x09, [0, 0, 0, 0, 0, 0]), **lo), tr_mem(EXAMPLE_MEM, 0x00, **lo)]),
        ("ones and zeros, the device at its slowest",
         [tr_rom(make_rom(0xFF, [0xFF] * 6), **hi), tr_mem(zeros, 0x70, **hi),
          tr_mem(ones, 0x60, **hi)]),
        ("every CRC damaged",
         [tr_rom(EXAMPLE_ROM, bad1=0x01), tr_mem(EXAMPLE_MEM, 0x78, bad1=0x80),
          tr_mem(EXAMPLE_MEM, 0x7A, bad2=0x10), tr_mem(EXAMPLE_MEM, 0x75, bad1=0xFF, bad2=0xFF),
          tr_rom(EXAMPLE_ROM)]),
        ("no device, then a device",
         [tr_rom(EXAMPLE_ROM, present=False), tr_mem(EXAMPLE_MEM, 0x7D, present=False),
          tr_rom(EXAMPLE_ROM), tr_mem(EXAMPLE_MEM, 0x7B)]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        rand.append(("random %d" % n, random_case(rng, rng.randint(1, 4) if n % 2 else rng.randint(1, 2))))
    return fixed + rand


# ------------------------------------------------------------------ running

def run_case(run_dir, args, found, case):
    """(objections, cycles from the first P0 change to the last, or None)."""
    bad = check_stimulus(case)
    if bad:
        return ["judge: the ideal bus does not decode: " + bad[0]], None
    cycles = run_cycles(case)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in tx_words(case)))
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, v) for c, v in stimulus_lines(case)))
        extra = []
        if "thread1" in found:
            tx1 = os.path.join(d, "tx1.txt")
            open(tx1, "w").close()
            extra = ["-tx1", tx1]
        cmd = [os.path.join(run_dir, "pe_sim"), "run", "sdq.s",
               "-tx", tx, "-stimulus", st, "-cycles", str(cycles)] + extra + args
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=900, cwd=run_dir)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if run.returncode != 0:
        said = " ".join(run.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (run.returncode, said[:200])], None
    outs, _, _ = parse_sim(run.stdout)
    p0 = [c for (c, v), (_, u) in zip(outs[1:], outs) if c < cycles and (v ^ u) & 1]
    return judge(case, run.stdout, cycles), (p0[-1] - p0[0] if p0 else None)


def describe(case):
    parts = []
    for tr in case:
        s = "ROM" if tr["kind"] == "rom" else "mem@%02X" % tr["addr"]
        if not tr["present"]:
            s += "(absent)"
        elif tr["bad1"] or tr["bad2"]:
            s += "(bad CRC)"
        parts.append(s)
    return " ".join(parts)


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    run_dir = os.path.abspath(argv[1])
    seed = int(argv[2]) if len(argv) > 2 else 1
    setup = []
    if shutil.which("sigrok-cli") is None:
        setup.append("sigrok-cli is not installed")
    if DECODERS and not os.path.isdir(os.path.join(DECODERS, "sdq")):
        setup.append("the sdq decoder is not in %s (set SDQ_DECODERS)" % DECODERS)
    for name in ("pe_sim", "sdq.s", "run_args.txt"):
        if not os.path.exists(os.path.join(run_dir, name)):
            setup.append("%s is missing from %s" % (name, run_dir))
    args, found = [], {}
    if not setup:
        try:
            with open(os.path.join(run_dir, "run_args.txt")) as f:
                lines = [l for l in f.read().splitlines() if l.strip()]
            if len(lines) > 1:
                setup.append("run_args.txt must be one line")
            args = shlex.split(" ".join(lines))
        except (OSError, ValueError) as e:
            setup.append("run_args.txt: %s" % e)
        problem, found = parse_args(args)
        if problem:
            setup.append(problem)
        else:
            problem = modes_problem(found)
            if problem:
                setup.append(problem)
            if "thread1" in found and not os.path.exists(os.path.join(run_dir, T1_NAME)):
                setup.append("run_args.txt names %s, which is missing" % T1_NAME)
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    for n, (name, case) in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, found, case)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (payload_bytes(case), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %s; %d bytes read): %s"
              % (n, name, describe(case), payload_bytes(case), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
