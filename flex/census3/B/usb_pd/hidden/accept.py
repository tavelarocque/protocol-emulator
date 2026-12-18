#!/usr/bin/env python3
"""Hidden acceptance test for the blind USB Power Delivery receiver firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (usb_pd.s, run_args.txt, optionally usb_pd_t1.s)
and pe_sim, which may be a wrapper script: it is always invoked as
RUN_DIR/pe_sim. The chip only receives: the host sends no TX words.

For each case the test
  1. builds the logic-level CC line a BMC receiver's comparator would give on
     P0: one to six USB PD packets (preamble, SOP*, header, data objects,
     CRC-32, EOP), each at its own bit rate from 270 to 330 kbit/s, with
     every edge up to 150 ns from its ideal place, and some packets' content
     damaged after their CRC was made,
  2. has sigrok-cli's `usb_power_delivery` decoder read that same signal and
     requires it to find exactly those packets: the same SOP*, header, data
     objects and CRC field, an EOP, a "Bad CRC" warning on exactly the
     damaged packets and no other warning,
  3. runs RUN_DIR/pe_sim on RUN_DIR/usb_pd.s with that stimulus and the
     arguments of RUN_DIR/run_args.txt,
  4. requires the words the firmware pushes to the host to be exactly the
     expected words, in order, with nothing extra, each inside its time
     window.

The words, as the task sheet fixes them, for each packet: the SOP* kind
(0 SOP, 1 SOP', 2 SOP'', 3 SOP'_Debug, 4 SOP''_Debug); the header; each data
object as its bits 15..0 then its bits 31..16; then 0x0000 if the CRC field
matches the header and data received, 0x0001 if it does not.

Prints one line per case, then for the last case that passed
    RATE bytes=<header and data bytes of the case> cycles=<cycles from the
    first to the last edge of the stimulus>
(none if no case passed), and a last line, ACCEPT PASS or ACCEPT FAIL. The
exit status is 0 only on a full pass. Python standard library and
sigrok-cli only. Written apart from the firmware and kept from its author."""
import os
import random
import re
import shlex
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib

sys.dont_write_bytecode = True

NAME = "usb_pd"
CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
US = CLOCK_HZ // 1_000_000   # 50 cycles a microsecond
RATE_MIN, RATE_MAX = 270_000, 330_000   # fBitRate, bit/s
JITTER = 7                   # integer jitter added to a rounded ideal place:
                             # every edge is within 7.5 cycles (150 ns) of it
DRIFT = 0.0024               # largest change of the bit rate within a packet
GAP_MIN = 25 * US            # tInterFrameGap
DEADLINE = 195 * US          # tTransmit: every word of a packet by then
EARLY = 8                    # a word may come this many cycles before its field's ideal start
PREAMBLE = 64
SIGROK_TAIL = 60_000         # the decoder ends a packet on its 1 ms timer
PIN = 0                      # P0, the CC line

# 4b5b: the 5 line bits of each symbol, as a number whose bit 0 is sent first.
DATA5 = [0b11110, 0b01001, 0b10100, 0b10101, 0b01010, 0b01011, 0b01110, 0b01111,
         0b10010, 0b10011, 0b10110, 0b10111, 0b11010, 0b11011, 0b11100, 0b11101]
SYNC1, SYNC2, SYNC3, RST1, RST2, EOP = 0b11000, 0b10001, 0b00110, 0b00111, 0b11001, 0b01101
SOPS = [  # (kind word, sigrok's name, the four K-codes)
    (0, "SOP", (SYNC1, SYNC1, SYNC1, SYNC2)),
    (1, "SOP'", (SYNC1, SYNC1, SYNC3, SYNC3)),
    (2, 'SOP"', (SYNC1, SYNC3, SYNC1, SYNC3)),
    (3, "SOP' Debug", (SYNC1, RST2, RST2, SYNC3)),
    (4, 'SOP" Debug', (SYNC1, RST2, SYNC3, SYNC2)),
]
CRC_BAD = 0x0001
CRC_GOOD = 0x0000
SIM_FLAGS = ("bypass", "config", "config1", "cycles", "inputs", "lines", "mode",
             "sampler", "stimulus", "thread1", "tx", "tx1", "help")
ALLOWED = ("bypass", "config", "config1", "mode", "sampler", "thread1")
GIVEN_BY_TEST = ("cycles", "inputs", "stimulus", "tx", "tx1")


# ------------------------------------------------------------------ packets

def crc32(header, objects):
    """USB PD's CRC-32 (that of Ethernet) over the header and data objects,
    each least significant byte first, as the bits are sent."""
    return zlib.crc32(struct.pack("<H" + "I" * len(objects), header, *objects))


def nibbles(value, n):
    return [(value >> (4 * k)) & 0xF for k in range(n)]


def from_nibbles(ns):
    return sum(v << (4 * k) for k, v in enumerate(ns))


class Packet:
    """One packet: kind 0 to 4, a 16-bit header whose bits 14..12 give the
    number of data objects, the objects, and an optional damage (index of a
    nibble after the SOP*, value XORed into it) made after the CRC."""

    def __init__(self, kind, header, objects, damage=None):
        assert (header >> 12) & 7 == len(objects)
        self.kind = kind
        crc = crc32(header, objects)
        ns = nibbles(header, 4)
        for o in objects:
            ns += nibbles(o, 8)
        ns += nibbles(crc, 8)
        if damage is not None:
            at, mask = damage
            assert at != 3 and 0 < mask < 16   # never the nibble holding the count
            ns[at] ^= mask
        n = len(objects)
        self.header = from_nibbles(ns[0:4])
        self.objects = [from_nibbles(ns[4 + 8 * i:12 + 8 * i]) for i in range(n)]
        self.crc_field = from_nibbles(ns[4 + 8 * n:])
        self.good = self.crc_field == crc32(self.header, self.objects)
        assert self.good == (damage is None)
        symbols = list(SOPS[kind][2]) + [DATA5[v] for v in ns] + [EOP]
        bits = [k % 2 for k in range(PREAMBLE)]          # 0, 1, 0, 1, ..., 1
        for s in symbols:
            bits += [(s >> i) & 1 for i in range(5)]
        self.bits = bits
        # (word, index of the first line bit of the field it carries)
        words = [(kind, PREAMBLE), (self.header, PREAMBLE + 20)]
        for i, o in enumerate(self.objects):
            at = PREAMBLE + 40 + 40 * i
            words += [(o & 0xFFFF, at), (o >> 16, at + 20)]
        words.append((CRC_GOOD if self.good else CRC_BAD, PREAMBLE + 40 + 40 * n))
        self.words = words

    def payload_bytes(self):
        return 2 + 4 * len(self.objects)

    def describe(self):
        return "%s h=%04x n=%d%s" % (SOPS[self.kind][1], self.header, len(self.objects),
                                     "" if self.good else " BAD-CRC")


def words_of(kind, header, objects, crc_field):
    """The words the sheet asks for, from a packet as received."""
    w = [kind, header]
    for o in objects:
        w += [o & 0xFFFF, o >> 16]
    w.append(CRC_GOOD if crc_field == crc32(header, objects) else CRC_BAD)
    return w


# --------------------------------------------------------------- waveforms

class Case:
    """A run: packets, each with its rate, drift and place on the line.

    changes: [(cycle, level)] of P0, starting with (0, 0). expected:
    [(word, earliest cycle, latest cycle)]."""

    def __init__(self, name, packets, rng, rates=None, drifts=None, gaps=None,
                 extreme=False, start=None):
        self.name = name
        self.packets = packets
        changes = [(0, 0)]
        expected = []
        level = 0
        t = start if start is not None else rng.randint(2000, 20000)
        self.first_edge = t
        k_edge = 0
        for p_i, p in enumerate(packets):
            rate = rates[p_i] if rates else rng.uniform(RATE_MIN, RATE_MAX)
            drift = drifts[p_i] if drifts else 0.0
            ui0 = CLOCK_HZ / rate
            n = len(p.bits)

            def ui(k):
                if k < PREAMBLE:
                    return ui0
                return ui0 * (1 + drift * (k - PREAMBLE) / (n - PREAMBLE))

            starts = [float(t)]
            for k in range(n):
                starts.append(starts[-1] + ui(k))
            ideal = []                    # ideal places of every edge
            for k, b in enumerate(p.bits):
                ideal.append(starts[k])
                if b:
                    ideal.append(starts[k] + ui(k) / 2)
            ideal.append(starts[n])       # the edge that ends EOP's last bit
            if len(ideal) % 2 == 1:       # the line is high after it: 1 UI more, then low
                ideal.append(starts[n] + ui(n - 1))
            placed = []
            for j, x in enumerate(ideal):
                if j == 0:
                    c = int(round(x))
                elif extreme:
                    c = int(round(x)) + (JITTER if k_edge % 2 else -JITTER)
                else:
                    c = int(round(x)) + rng.randint(-JITTER, JITTER)
                k_edge += 1
                assert not placed or c > placed[-1]
                assert abs(c - x) <= JITTER + 0.5
                placed.append(c)
            for c in placed:
                level ^= 1
                changes.append((c, level))
            assert level == 0
            end = starts[n]
            for w, first_bit in p.words:
                expected.append((w, int(starts[first_bit]) - EARLY, int(end) + DEADLINE))
            p.rate = rate
            p.drift = drift
            p.end = end
            gap = gaps[p_i] if gaps else rng.randint(GAP_MIN, 500 * US)
            t = placed[-1] + gap
        self.changes = changes
        self.expected = expected
        self.cycles = int(packets[-1].end) + DEADLINE + 2000

    def payload_bytes(self):
        return sum(p.payload_bytes() for p in self.packets)

    def describe(self):
        return "%d packets, %s kbit/s" % (
            len(self.packets), ",".join("%.1f" % (p.rate / 1000) for p in self.packets))


def random_header(rng, n):
    return (rng.randrange(0x10000) & ~0x7000) | (n << 12)


def random_packet(rng, damaged=False, n=None, kind=None):
    if n is None:
        n = rng.randint(0, 7)
    if kind is None:
        kind = rng.choice([0, 0, 0, 1, 2, 3, 4])
    header = random_header(rng, n)
    objects = [rng.randrange(1 << 32) for _ in range(n)]
    damage = None
    if damaged:
        at = rng.choice([i for i in range(4 + 8 * n + 8) if i != 3])
        damage = (at, rng.randint(1, 15))
    return Packet(kind, header, objects, damage)


def cases_for(seed):
    r = random.Random
    fixed = []
    # The sheet's example: a GoodCRC and a Request, at the nominal rate.
    fixed.append(Case("the sheet's example", [
        Packet(0, 0x0161, []),
        Packet(0, 0x1082, [0x1304B12C]),
    ], r(201), rates=[300_000, 300_000], start=5000, gaps=[50 * US, 0]))
    # Every kind of SOP*, with zero to seven objects.
    rng = r(202)
    fixed.append(Case("each SOP* kind", [random_packet(rng, n=n, kind=k) for k, n in
                                          ((0, 7), (1, 0), (2, 3), (3, 1), (4, 5))], rng))
    # 270 kbit/s, the slowest, edges spread to the limit, shortest gaps.
    rng = r(203)
    fixed.append(Case("270 kbit/s, edges 150 ns off, 25 us gaps",
                      [random_packet(rng, n=n) for n in (7, 0, 2)], rng,
                      rates=[RATE_MIN] * 3, gaps=[GAP_MIN] * 3, extreme=True))
    # 330 kbit/s, the fastest, edges spread to the limit.
    rng = r(204)
    fixed.append(Case("330 kbit/s, edges 150 ns off, 25 us gaps",
                      [random_packet(rng, n=n) for n in (7, 1, 0)], rng,
                      rates=[RATE_MAX] * 3, gaps=[GAP_MIN] * 3, extreme=True))
    # The rate drifting by 0.24 % within a packet, from each extreme inwards
    # (a drift of d multiplies the last bit's length by 1 + d).
    rng = r(205)
    fixed.append(Case("the rate drifting 0.24 % within a packet",
                      [random_packet(rng, n=7), random_packet(rng, n=6)], rng,
                      rates=[RATE_MIN, RATE_MAX], drifts=[-DRIFT, DRIFT]))
    # Damaged packets: in the header, in an object, in the CRC field.
    rng = r(206)
    fixed.append(Case("damaged packets between good ones", [
        Packet(0, 0x1082, [0x1304B12C], damage=(9, 0x4)),
        random_packet(rng, n=2),
        Packet(1, 0x0241, [], damage=(0, 0x8)),
        Packet(2, 0x2ab3, [0x01234567, 0x89abcdef], damage=(4 + 16 + 7, 0x1)),
        random_packet(rng, n=0),
    ], rng))
    # Mixed rates from packet to packet, one of them damaged.
    rng = r(207)
    fixed.append(Case("rates changing from packet to packet", [
        random_packet(rng, n=3), random_packet(rng, n=5, damaged=True),
        random_packet(rng, n=1), random_packet(rng, n=0)], rng,
        rates=[RATE_MAX, RATE_MIN, 300_000, RATE_MAX]))
    rng = r(seed)
    rand = []
    for i in range(8):
        count = rng.randint(1, 6)
        sub = r(rng.random())
        pk = [random_packet(sub, damaged=sub.random() < 0.25) for _ in range(count)]
        drifts = [sub.uniform(-DRIFT, DRIFT) if sub.random() < 0.5 else 0.0 for _ in pk]
        rates = [sub.uniform(RATE_MIN * (1 + DRIFT), RATE_MAX * (1 - DRIFT)) for _ in pk]
        rand.append(Case("random %d" % i, pk, sub, rates=rates, drifts=drifts,
                         extreme=sub.random() < 0.2))
    return fixed + rand


# ---------------------------------------------------- sigrok on the stimulus

def write_vcd(path, changes, end):
    with open(path, "w") as f:
        f.write("$timescale 20 ns $end\n")             # one sample per cycle
        f.write("$scope module pins $end\n$var wire 1 ! CC1 $end\n$upscope $end\n")
        f.write("$enddefinitions $end\n")
        for cycle, level in changes:
            f.write("#%d\n%d!\n" % (cycle, level))
        f.write("#%d\n" % end)


def sigrok_packets(case):
    """The packets sigrok's usb_power_delivery decoder finds on the line:
    [dict(sop, header, objects, crc, bad_crc, eop, warnings)]."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "cc.vcd")
        write_vcd(path, case.changes, case.changes[-1][0] + SIGROK_TAIL)
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", "usb_power_delivery:cc1=CC1",
               "-A", "usb_power_delivery", "--protocol-decoder-samplenum"]
        env = {k: v for k, v in os.environ.items() if k != "SIGROKDECODE_DIR"}  # the packaged decoder
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or out.stderr.strip():
        raise RuntimeError("sigrok-cli failed: " + out.stderr.strip()[:200])
    packets = []
    names = {s[1]: s[0] for s in SOPS}
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)$", line)
        if not m:
            continue
        text = m.group(3)
        if text in ("Preamble", "Junk???"):
            packets.append(dict(sop=None, header=None, objects=[], crc=None,
                                bad_crc=False, eop=False, warnings=[]))
            if text == "Junk???":
                packets[-1]["warnings"].append(text)
            continue
        if not packets:
            packets.append(dict(sop=None, header=None, objects=[], crc=None,
                                bad_crc=False, eop=False, warnings=["text before a preamble: " + text]))
            continue
        p = packets[-1]
        if text in names:
            p["sop"] = names[text]
        elif re.match(r"H:[0-9a-f]{4}$", text):
            p["header"] = int(text[2:], 16)
        elif re.match(r"\[\d+\][0-9a-f]{8}$", text):
            p["objects"].append(int(text.split("]")[1], 16))
        elif re.match(r"CRC:[0-9a-f]{8}$", text):
            p["crc"] = int(text[4:], 16)
        elif text.startswith("Bad CRC"):
            p["bad_crc"] = True
        elif text == "EOP":
            p["eop"] = True
        elif text in ("Truncated", "No EOP", "No start of packet found") or text.startswith("HRST") \
                or text.startswith("CRST"):
            p["warnings"].append(text)
    return packets


def check_stimulus(case):
    """sigrok must find exactly the packets this test means to send."""
    found = sigrok_packets(case)
    errs = []
    if len(found) != len(case.packets):
        errs.append("sigrok found %d packets, the test sent %d" % (len(found), len(case.packets)))
    for i, (f, p) in enumerate(zip(found, case.packets)):
        want = dict(sop=p.kind, header=p.header, objects=p.objects, crc=p.crc_field,
                    bad_crc=not p.good, eop=True, warnings=[])
        for key in ("sop", "header", "objects", "crc", "bad_crc", "eop", "warnings"):
            if f[key] != want[key]:
                errs.append("packet %d: sigrok reads %s %r, the test sent %r" % (i, key, f[key], want[key]))
                break
    return errs


# ------------------------------------------------------------ the rx check

def rx_words(sim_stdout):
    """[(cycle, word)] from thread 0 ("rx") and from thread 1 ("rx1")."""
    t0, t1 = [], []
    for line in sim_stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] in ("rx", "rx1"):
            (t0 if part[0] == "rx" else t1).append((int(part[1]), int(part[2])))
    return t0, t1


def check_rx(case, sim_stdout):
    t0, t1 = rx_words(sim_stdout)
    if t0 and t1:
        return ["words came from both threads (%d from thread 0, %d from thread 1): "
                "they must all come from one" % (len(t0), len(t1))]
    got = t0 or t1
    want = case.expected
    errs = []
    for k, ((cycle, w), (ew, lo, hi)) in enumerate(zip(got, want)):
        if w != ew:
            errs.append("word %d is 0x%04x, wanted 0x%04x" % (k, w, ew))
            break
        if not lo <= cycle <= hi:
            errs.append("word %d (0x%04x) pushed at cycle %d, allowed %d to %d"
                        % (k, w, cycle, lo, hi))
            break
    if len(got) != len(want):
        errs.append("%d words pushed, wanted %d" % (len(got), len(want)))
    return errs


# ------------------------------------------------------------------ running

def flag_name(arg):
    """The pe_sim flag an argument names (exact, or an unambiguous prefix),
    or None."""
    if not arg.startswith("-") or arg.startswith("--"):
        return None
    name = arg[1:]
    if name == "?":
        return "help"
    if name in SIM_FLAGS:
        return name
    hits = [f for f in SIM_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def parse_args(args, run_dir):
    """(problem or None, arguments for pe_sim). run_args.txt may hold
    -config, -config1, -mode (once per pin), -sampler, -bypass and
    -thread1 usb_pd_t1.s, each with a value, and nothing else. P0, the CC
    line, must stay an input."""
    out, seen, i = [], set(), 0
    while i < len(args):
        name = flag_name(args[i])
        if name in GIVEN_BY_TEST:
            return "run_args.txt must not give -%s: the test does" % name, None
        if name not in ALLOWED:
            return "run_args.txt may not hold %r" % args[i], None
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i], None
        value = args[i + 1]
        if name != "mode":
            if name in seen:
                return "run_args.txt gives -%s twice" % name, None
            seen.add(name)
        if name == "mode":
            p, _, m = value.partition("=")
            if m not in ("pp", "od", "in") or not p.isdigit() or not 0 <= int(p) < 8:
                return "run_args.txt: bad -mode value %r" % value, None
            if int(p) == PIN and m != "in":
                return "P0 is the CC line and must stay an input (got -mode %s)" % value, None
        if name == "thread1":
            if os.path.normpath(value) != NAME + "_t1.s":
                return "-thread1 must name %s_t1.s, not %r" % (NAME, value), None
            value = os.path.join(run_dir, NAME + "_t1.s")
            if not os.path.exists(value):
                return "-thread1 names %s_t1.s, which is missing" % NAME, None
        out += ["-" + name, value]
        i += 2
    return None, out


def run_case(run_dir, args, case):
    """Every objection to one case, each marked with the check that made it."""
    errs = ["stimulus: " + e for e in check_stimulus(case)]
    with tempfile.TemporaryDirectory() as d:
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, level << PIN) for c, level in case.changes))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, NAME + ".s"),
               "-stimulus", st, "-cycles", str(case.cycles)] + args
        try:
            out = subprocess.run(cmd, capture_output=True, text=True, timeout=900, cwd=run_dir)
        except (OSError, subprocess.TimeoutExpired) as e:
            return errs + ["simulator: %s" % e]
    if out.returncode != 0:
        said = " ".join(out.stderr.split())
        return errs + ["simulator: pe_sim exited with status %d: %s" % (out.returncode, said[:200])]
    return errs + ["rx: " + e for e in check_rx(case, out.stdout)]


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    run_dir = os.path.abspath(argv[1])
    seed = int(argv[2]) if len(argv) > 2 else 1
    setup = []
    if shutil.which("sigrok-cli") is None:
        setup.append("sigrok-cli is not installed")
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
            problem, args = parse_args(shlex.split(" ".join(lines)), run_dir)
            if problem:
                setup.append(problem)
        except (OSError, ValueError) as e:
            setup.append("run_args.txt: %s" % e)
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    try:
        cases = cases_for(seed)
    except Exception as e:  # never report a pass because the judge fell over
        print("judge: FAIL: %s: %s" % (type(e).__name__, e))
        print("ACCEPT FAIL")
        return 1
    for n, case in enumerate(cases):
        try:
            errs = run_case(run_dir, args, case)
        except Exception as e:
            errs = ["judge: %s: %s" % (type(e).__name__, e)]
        if not errs:
            moved = [c for c, _ in case.changes[1:]]
            rate = (case.payload_bytes(), moved[-1] - moved[0])
        shown = []
        for kind in ("judge:", "stimulus:", "simulator:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %s, %d words): %s"
              % (n, case.name, case.describe(), len(case.expected), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
