#!/usr/bin/env python3
"""Hidden acceptance test for the blind low-speed USB host firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (usb_ls.s, run_args.txt) and pe_sim, which may be
a wrapper script: it is always invoked as RUN_DIR/pe_sim.

The chip is a low-speed (1.5 Mbit/s) USB host behind a USB 1.1 transceiver
of the VPO/VMO kind. It drives VPO (P0, D+), VMO (P1, D-) and OE# (P2,
active low), all push-pull, and reads the bus on VP (P3, D+) and VM (P4,
D-). A scripted low-speed device answers each transaction at times the task
sheet fixes, given to the simulator as -stimulus. Core clock 12 MHz: 8
cycles a bit.

For each case (a list of transactions with the device's answers) the test
  1. builds the TX words the task sheet defines and the device's stimulus,
     and first requires an ideal host (this file's own) plus that stimulus
     to pass every check below, so the device is a real low-speed USB
     device to the decoders;
  2. runs RUN_DIR/pe_sim on RUN_DIR/usb_ls.s with those words and the
     stimulus;
  3. works out the bus in every cycle: while OE# is low, D+ and D- are VPO
     and VMO; while it is high, they are what the device drives, or the
     idle J of the pull-up;
  4. checks the waveform directly: one OE# low window per packet of the
     chip, never while the device drives, each packet's first transition
     at its place (+-2 cycles) or, for the chip's ACK, inside its window,
     then every transition of SYNC, PID, fields, CRC, stuff bits and EOP
     exactly on the 8-cycle grid from that first transition, the EOP's
     SE0 15 to 18 cycles long, OE# back high 8 to 12 cycles after it;
  5. turns D+ and D- into a capture at 12 MHz (a sigrok session file, one
     sample per cycle, unchanged) and has sigrok-cli's packaged decoders
     usb_signalling (low-speed), usb_packet and usb_request read it: the
     packets must be exactly the wanted ones in order, every request the
     wanted one, and no decoder may report an error;
  6. requires the "rx" words to be exactly the task sheet's, in order.

Prints one line per case, then for the last passing case
    RATE bytes=<payload bytes> cycles=<cycles from the first to the last change of P0 to P2>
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
import zipfile

sys.dont_write_bytecode = True

# The packaged decoders of sigrok-cli 0.7.2 judge this protocol, as they
# judge the repository's own test. USB_LS_DECODERS, if set, names another
# decoder folder (it becomes SIGROKDECODE_DIR); by default none is set.
DECODERS = os.environ.get("USB_LS_DECODERS")
PACKAGED = "/usr/share/libsigrokdecode/decoders"

CLOCK_HZ = 12_000_000      # core clock: one cycle = 83.33 ns
BIT = 8                    # cycles a bit at 1.5 Mbit/s
FIRST = 3000               # transaction 0's token belongs at this cycle
NEXT_GAP = 1500            # every later token: this long after the device's last SE0 of the
                           # transaction before ends on the bus
PLACE_TOL = 2              # cycles a scheduled packet's first transition may be off
OE_LEAD = (1, 16)          # OE# falls this many cycles before the first transition
SE0_LEN = (15, 18)         # the chip's EOP SE0, cycles (1.25 us to 1.50 us)
OE_TAIL = (8, 12)          # OE# rises this many cycles after the SE0 ends
DATA_GAP = 32              # a DATA packet belongs 32 cycles after its token's ideal SE0 end
DEV_DELAY = (20, 50)       # the device's first transition, after the ideal SE0 end
ACK_WINDOW = (16, 52)      # the chip's ACK, after the device's SE0 ends
DEV_RELEASE = 9            # the device drives its EOP's J until this long after its SE0 ends
DEV_RATE = 0.015           # the device's bit rate is within +-1.5% of 1.5 Mbit/s
MAX_DATA = 8               # bytes in a low-speed data packet

VPO, VMO, OE, VP, VM = 0, 1, 2, 3, 4
REQUIRED_MODES = {0: "pp", 1: "pp", 2: "pp", 3: "in", 4: "in"}
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")

J, K, SE0, SE1 = (0, 1), (1, 0), (0, 0), (1, 1)   # (D+, D-) at low speed
NAMES = {J: "J", K: "K", SE0: "SE0", SE1: "SE1"}

PID = {"OUT": 0xE1, "IN": 0x69, "SETUP": 0x2D, "DATA0": 0xC3, "DATA1": 0x4B,
       "ACK": 0xD2, "NAK": 0x5A, "STALL": 0x1E}
CMD = {"SETUP": 0x1000, "OUT": 0x2000, "IN": 0x3000}
DATA_FLAG = 0x100


# ---------------------------------------------------------------- the code

def lsb_bits(value, n):
    return [(value >> k) & 1 for k in range(n)]


def crc5(bits):
    """USB's CRC5 (x^5 + x^2 + 1, from all ones, sent inverted), as the
    5 bits to send, in order."""
    crc = 0x1F
    for b in bits:
        crc = (crc >> 1) ^ 0x14 if (crc ^ b) & 1 else crc >> 1
    return lsb_bits(crc ^ 0x1F, 5)


def crc16(bits):
    """USB's CRC16 (x^16 + x^15 + x^2 + 1, from all ones, sent inverted)."""
    crc = 0xFFFF
    for b in bits:
        crc = (crc >> 1) ^ 0xA001 if (crc ^ b) & 1 else crc >> 1
    return lsb_bits(crc ^ 0xFFFF, 16)


def token_bits(pid, addr, ep):
    fields = lsb_bits(addr, 7) + lsb_bits(ep, 4)
    return [0] * 7 + [1] + lsb_bits(PID[pid], 8) + fields + crc5(fields)


def data_bits(pid, data):
    body = [b for byte in data for b in lsb_bits(byte, 8)]
    return [0] * 7 + [1] + lsb_bits(PID[pid], 8) + body + crc16(body)


def handshake_bits(pid):
    return [0] * 7 + [1] + lsb_bits(PID[pid], 8)


def stuff(bits):
    """A 0 after every six 1s in a row, the SYNC's last 1 counted, even
    right before the EOP."""
    out, ones = [], 0
    for b in bits:
        out.append(b)
        ones = ones + 1 if b else 0
        if ones == 6:
            out.append(0)
            ones = 0
    return out


def nrzi(bits):
    """The bus state in each bit: a 0 changes it, a 1 keeps it; J before."""
    level, out = J, []
    for b in bits:
        if b == 0:
            level = K if level == J else J
        out.append(level)
    return out


# --------------------------------------------------------- what is sent

def packet_line_bits(p):
    """The stuffed bits of one packet description."""
    if p["kind"] == "token":
        raw = token_bits(p["pid"], p["addr"], p["ep"])
    elif p["kind"] == "data":
        raw = data_bits(p["pid"], p["data"])
    else:
        raw = handshake_bits(p["pid"])
    return stuff(raw)


def schedule(case):
    """Every packet on the bus, in order: dicts with who ('chip'/'device'),
    the packet (kind, pid, fields), its stuffed bits, and for the chip's the
    place or window of its first transition; for the device's, its exact
    edges. Device timings come from the case."""
    period = case["period"]
    out = []
    place = FIRST
    for k, t in enumerate(case["transactions"]):
        tok = {"who": "chip", "kind": "token", "pid": t["kind"], "addr": t["addr"], "ep": t["ep"],
               "place": place, "k": k}
        tok["bits"] = packet_line_bits(tok)
        out.append(tok)
        end = place + BIT * len(tok["bits"]) + 16        # its ideal SE0 end
        if t["kind"] in ("SETUP", "OUT"):
            pid = "DATA0" if t["kind"] == "SETUP" else t["toggle"]
            dat = {"who": "chip", "kind": "data", "pid": pid, "data": t["data"],
                   "place": end + DATA_GAP, "k": k}
            dat["bits"] = packet_line_bits(dat)
            out.append(dat)
            end = dat["place"] + BIT * len(dat["bits"]) + 16
        r = t["reply"]
        dev = {"who": "device", "kind": "data" if r["pid"].startswith("DATA") else "handshake",
               "pid": r["pid"], "data": r.get("data", []), "k": k}
        dev["bits"] = packet_line_bits(dev)
        d0 = end + r["delay"]
        n = len(dev["bits"])
        dev["edges"] = [d0 + round(m * period) for m in range(n + 4)]
        dev["start"] = d0
        dev["se0"] = dev["edges"][n]
        dev["se0_end"] = dev["edges"][n + 2]
        dev["release"] = dev["se0_end"] + DEV_RELEASE
        out.append(dev)
        if dev["kind"] == "data":
            ack = {"who": "chip", "kind": "handshake", "pid": "ACK", "k": k,
                   "window": (dev["se0_end"] + ACK_WINDOW[0], dev["se0_end"] + ACK_WINDOW[1]),
                   "not_before": dev["release"]}
            ack["bits"] = packet_line_bits(ack)
            out.append(ack)
        place = dev["se0_end"] + NEXT_GAP     # where the next token belongs
    return out


def run_cycles(case):
    """Until the place where another token would go."""
    last = [p for p in schedule(case) if p["who"] == "device"][-1]
    return last["se0_end"] + NEXT_GAP


def tx_words(case):
    """The TX words the task sheet defines. Payload only."""
    words = []
    for t in case["transactions"]:
        head = CMD[t["kind"]] | (t["ep"] << 7) | t["addr"]
        if t["kind"] == "SETUP":
            words += [head] + list(t["data"])
        elif t["kind"] == "OUT":
            words += [head | (0x800 if t["toggle"] == "DATA1" else 0), len(t["data"])] + list(t["data"])
        else:
            words.append(head)
    return words


def rx_words(case):
    """The RX words the firmware must push: for every packet the device
    sends, its PID's four type bits, and after a DATA PID one word per data
    byte, 0x100 plus the byte."""
    words = []
    for t in case["transactions"]:
        r = t["reply"]
        words.append(PID[r["pid"]] & 0x0F)
        if r["pid"].startswith("DATA"):
            words += [DATA_FLAG | b for b in r["data"]]
    return words


def payload_bytes(case):
    n = 0
    for t in case["transactions"]:
        n += len(t.get("data", [])) + len(t["reply"].get("data", []))
    return n


def stim_value(state):
    """P3 = VP (D+), P4 = VM (D-), every other pin reads 1."""
    return 0xE7 | (state[0] << 3) | (state[1] << 4)


def device_changes(sched):
    """[(cycle, state)] of what the device drives (J when it drives
    nothing: the pull-up), from cycle 0."""
    ch = [(0, J)]
    for p in sched:
        if p["who"] != "device":
            continue
        levels = nrzi(p["bits"])
        e = p["edges"]
        prev = J
        for m, lv in enumerate(levels):
            if lv != prev:
                ch.append((e[m], lv))
            prev = lv
        ch.append((p["se0"], SE0))
        ch.append((p["se0_end"], J))
    return ch


def stimulus(sched):
    return [(c, stim_value(s)) for c, s in device_changes(sched)]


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
    bad = ["P%d=%s" % (p, modes[p]) for p, m in REQUIRED_MODES.items() if modes[p] != m]
    if bad:
        return ("pin modes must be P0, P1, P2 pp (VPO, VMO, OE#) and P3, P4 inputs (VP, VM); got "
                + ", ".join(bad))
    return None


# ------------------------------------------------- from pe_sim to the bus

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


def bus_changes(outs, dev, cycles):
    """[(cycle, state)] of the bus, from cycle 0, changes only: the chip's
    VPO/VMO where OE# is low, the device's level where it is high."""
    times = sorted(set([c for c, _ in outs if c < cycles] + [c for c, _ in dev if c < cycles]))
    oi = di = 0
    o, d = outs[0][1], dev[0][1]
    res = []
    for t in times:
        while oi < len(outs) and outs[oi][0] <= t:
            o = outs[oi][1]
            oi += 1
        while di < len(dev) and dev[di][0] <= t:
            d = dev[di][1]
            di += 1
        s = ((o >> VPO) & 1, (o >> VMO) & 1) if not (o >> OE) & 1 else d
        if not res or res[-1][1] != s:
            res.append((t, s))
    return res


def oe_windows(outs, cycles):
    """[(first cycle OE# is low, first cycle it is high again or None)]."""
    wins, low = [], None
    prev = 1
    for c, v in outs:
        if c >= cycles:
            break
        lv = (v >> OE) & 1
        if lv == 0 and prev == 1:
            low = c
        elif lv == 1 and prev == 0:
            wins.append((low, c))
            low = None
        prev = lv
    if low is not None:
        wins.append((low, None))
    return wins


def describe(p):
    if p["kind"] == "token":
        return "transaction %d's %s token" % (p["k"], p["pid"])
    if p["kind"] == "data":
        return "transaction %d's %s packet" % (p["k"], p["pid"])
    return "transaction %d's %s" % (p["k"], p["pid"])


def check_chip_packet(p, win, bus):
    """The chip's packet p, sent in OE# window win, against the bus."""
    a, b = win
    if b is None:
        return ["%s: OE# never goes high again" % describe(p)]
    inside = [(c, s) for c, s in bus if a <= c < b]
    before = [s for c, s in bus if c < a][-1:] or [J]
    if inside and inside[0][0] == a and inside[0][1] != before[0]:
        return ["%s: OE# falls with the chip driving %s, not J" % (describe(p), NAMES[inside[0][1]])]
    tr = [(c, s) for c, s in inside if c > a]
    if not tr:
        return ["%s: nothing sent while OE# is low (%d to %d)" % (describe(p), a, b)]
    s0 = tr[0][0]
    errs = []
    if tr[0][1] != K:
        return ["%s: the first change after OE# falls is to %s at %d, not J to K"
                % (describe(p), NAMES[tr[0][1]], s0)]
    if "place" in p:
        if abs(s0 - p["place"]) > PLACE_TOL:
            errs.append("%s begins at cycle %d, its place is %d (limit +-%d)"
                        % (describe(p), s0, p["place"], PLACE_TOL))
    else:
        lo, hi = p["window"]
        if not lo <= s0 <= hi:
            errs.append("%s begins at cycle %d, outside its window %d to %d"
                        % (describe(p), s0, lo, hi))
        if a < p["not_before"]:
            errs.append("%s: OE# falls at %d, while the device still drives (to %d)"
                        % (describe(p), a, p["not_before"]))
    if not OE_LEAD[0] <= s0 - a <= OE_LEAD[1]:
        errs.append("%s: OE# falls %d cycles before the first transition (allowed %d to %d)"
                    % (describe(p), s0 - a, OE_LEAD[0], OE_LEAD[1]))
    levels = nrzi(p["bits"])
    want, prev = [], J
    for m, lv in enumerate(levels):
        if lv != prev:
            want.append((s0 + BIT * m, lv))
        prev = lv
    n = len(levels)
    want.append((s0 + BIT * n, SE0))
    for i, (c, s) in enumerate(want):
        if i >= len(tr):
            errs.append("%s: transition %d (%s at %d) is missing" % (describe(p), i, NAMES[s], c))
            return errs
        if tr[i] != (c, s):
            errs.append("%s: transition %d is %s at %d, wanted %s at %d (bit %d of %d)"
                        % (describe(p), i, NAMES[tr[i][1]], tr[i][0], NAMES[s], c,
                           (c - s0) // BIT, n))
            return errs
    rest = tr[len(want):]
    if not rest:
        errs.append("%s: SE0 not ended before OE# rises" % describe(p))
        return errs
    e, s = rest[0]
    if s != J:
        errs.append("%s: the EOP's SE0 is followed by %s at %d, not J" % (describe(p), NAMES[s], e))
        return errs
    se0 = e - (s0 + BIT * n)
    if not SE0_LEN[0] <= se0 <= SE0_LEN[1]:
        errs.append("%s: the EOP's SE0 lasts %d cycles (allowed %d to %d)"
                    % (describe(p), se0, SE0_LEN[0], SE0_LEN[1]))
    if len(rest) > 1:
        errs.append("%s: a stray change to %s at %d after the EOP"
                    % (describe(p), NAMES[rest[1][1]], rest[1][0]))
    if not OE_TAIL[0] <= b - e <= OE_TAIL[1]:
        errs.append("%s: OE# rises %d cycles after the SE0 ends (allowed %d to %d)"
                    % (describe(p), b - e, OE_TAIL[0], OE_TAIL[1]))
    return errs


def check_waveform(case, sched, outs, cycles):
    """The task sheet's limits, from the chip's outputs and the stimulus."""
    if not outs or outs[0][0] != 0:
        return ["no outputs at cycle 0 in the simulator's output"]
    dev = device_changes(sched)
    bus = bus_changes(outs, dev, cycles)
    wins = oe_windows(outs, cycles)
    chip = [p for p in sched if p["who"] == "chip"]
    errs = []
    drives = [(p["start"], p["release"], p) for p in sched if p["who"] == "device"]
    for a, b in wins:
        for s, r, p in drives:
            if a < r and (b is None or b > s):
                errs.append("OE# is low from %s to %s while the device sends %s (%d to %d)"
                            % (a, b, describe(p), s, r))
                break
    if len(wins) != len(chip):
        errs.append("%d OE# low windows, wanted %d (one per packet of the chip)" % (len(wins), len(chip)))
    for p, w in zip(chip, wins):
        e = check_chip_packet(p, w, bus)
        if e:
            errs += e
            break
    # Outside the OE# windows the bus is the device's by construction; the
    # chip must leave OE# high at the end.
    if outs and ((([v for c, v in outs if c < cycles] or [0xFF])[-1] >> OE) & 1) == 0:
        errs.append("OE# is low at the end of the run")
    return errs


# ------------------------------------------------------------ the decoders

STACK = "usb_signalling:dp=dp:dm=dm:signalling=low-speed,usb_packet,usb_request"
PACKET_CLASSES = ("packet-out", "packet-in", "packet-sof", "packet-setup", "packet-data0",
                  "packet-data1", "packet-data2", "packet-mdata", "packet-ack", "packet-nak",
                  "packet-stall", "packet-nyet", "packet-pre", "packet-err", "packet-split",
                  "packet-ping", "packet-reserved", "packet-invalid")
BAD_SIGNALLING = ("sym-se1", "error", "keep-alive", "reset")
BAD_PACKET = ("sync-err", "crc5-err", "crc16-err")
REQUESTS = ("request-setup-read", "request-setup-write", "request-bulk-read", "request-bulk-write")


def write_session(path, bus, cycles):
    """A sigrok session file (srzip) at exactly 12 MHz, one sample per
    cycle, D+ in bit 0 and D- in bit 1."""
    data = bytearray(cycles)
    for i, (c, s) in enumerate(bus):
        end = bus[i + 1][0] if i + 1 < len(bus) else cycles
        data[c:end] = bytes([s[0] | (s[1] << 1)]) * (end - c)
    meta = ("[global]\nsigrok version=0.5.2\n\n[device 1]\ncapturefile=logic-1\n"
            "total probes=2\nsamplerate=12 MHz\ntotal analog=0\nprobe1=dp\nprobe2=dm\nunitsize=1\n")
    with zipfile.ZipFile(path, "w") as z:
        z.writestr("version", "2")
        z.writestr("metadata", meta)
        z.writestr("logic-1-1", bytes(data))


def sigrok(bus, cycles):
    """{decoder: [(start, end, text)]} for the annotation classes that
    matter: usb_signalling's SE1, error, keep-alive and reset (none may
    appear); usb_packet's SYNC and CRC errors and its whole packets;
    usb_request's errors and its requests."""
    ann = ("usb_signalling=" + ":".join(BAD_SIGNALLING)
           + ",usb_packet=" + ":".join(BAD_PACKET + PACKET_CLASSES)
           + ",usb_request=errors:" + ":".join(REQUESTS))
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "bus.sr")
        write_session(path, bus, cycles)
        env = dict(os.environ)
        if DECODERS:
            env["SIGROKDECODE_DIR"] = DECODERS
        cmd = ["sigrok-cli", "-i", path, "-P", STACK, "-A", ann, "--protocol-decoder-samplenum"]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    if out.returncode != 0 or "rror" in out.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(out.stderr.split())[:200])
    found = {"usb_signalling": [], "usb_packet": [], "usb_request": []}
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) (usb_signalling|usb_packet|usb_request)-\d+: (.*)", line)
        if m:
            found[m.group(3)].append((int(m.group(1)), int(m.group(2)), m.group(4).strip()))
        elif line.strip():
            raise RuntimeError("sigrok-cli printed %r" % line[:80])
    return found


def hexes(data):
    return "".join(" %02X" % b for b in data)


def want_packets(sched):
    out = []
    for p in sched:
        if p["kind"] == "token":
            out.append("%s ADDR %d EP %d" % (p["pid"], p["addr"], p["ep"]))
        elif p["kind"] == "data":
            out.append("%s [%s ]" % (p["pid"], hexes(p["data"])))
        else:
            out.append(p["pid"])
    return out


def want_requests(case):
    """What usb_request reports, for the kinds of transfer this test makes:
    control transfers on endpoint 0, interrupt transfers on 1 to 15
    (which the decoder calls BULK)."""
    out, ctrl = [], None
    for t in case["transactions"]:
        r = t["reply"]["pid"]
        if t["kind"] == "SETUP":
            ctrl = {"setup": t["data"], "in": bool(t["data"][0] & 0x80), "data": []}
        elif t["ep"] == 0:
            if t["kind"] == "IN" and ctrl["in"]:
                ctrl["data"] += t["reply"].get("data", [])
            elif t["kind"] == "OUT" and not ctrl["in"]:
                if r == "ACK":
                    ctrl["data"] += t["data"]
            elif (t["kind"] == "OUT" and r == "ACK") or (t["kind"] == "IN" and r.startswith("DATA")):
                out.append("SETUP %s: [%s ][%s ] : ACK" % ("in" if ctrl["in"] else "out",
                                                         hexes(ctrl["setup"]), hexes(ctrl["data"])))
                ctrl = None
        elif t["kind"] == "IN":
            if r.startswith("DATA"):
                out.append("BULK in: [%s ] : ACK" % hexes(t["reply"]["data"]))
            elif r == "STALL":
                out.append("BULK in: [ ] : STALL")
        else:
            if r == "ACK":
                out.append("BULK out: [%s ] : ACK" % hexes(t["data"]))
            elif r == "STALL":
                out.append("BULK out: [ ] : STALL")
    return out


def compare(got, want, what):
    if got == want:
        return []
    for i, (g, w) in enumerate(zip(got, want)):
        if g != w:
            return ["%s %d is %r, wanted %r" % (what, i, g[:70], w[:70])]
    if len(got) > len(want):
        return ["%s: %d extra, the first %r" % (what, len(got) - len(want), got[len(want)][:70])]
    return ["%s: %d missing, the first %r" % (what, len(want) - len(got), want[len(got)][:70])]


def decoder_view(sched, bus, cycles):
    """The capture handed to the decoders. sigrok 0.7.2's usb_signalling
    follows a sender's clock only a little at each transition, and loses a
    low-speed device whose clock is off by more than about 1%, which USB
    allows up to 1.5% (README.md). So in this copy, and only here, each of
    the device's packets is shown at exactly 8 cycles a bit, the same bits
    from the same first transition, and everything after it moves by the
    difference in length, so every gap before and after it stays as it was
    on the real bus. The chip's packets are passed as they are."""
    devs = [p for p in sched if p["who"] == "device"]
    res, shift, i = [], 0, 0
    for p in devs:
        while i < len(bus) and bus[i][0] < p["start"]:
            res.append((bus[i][0] + shift, bus[i][1]))
            i += 1
        while i < len(bus) and bus[i][0] <= p["se0_end"]:
            i += 1
        s, prev = p["start"] + shift, J
        for m, lv in enumerate(nrzi(p["bits"])):
            if lv != prev:
                res.append((s + BIT * m, lv))
            prev = lv
        n = len(p["bits"])
        res.append((s + BIT * n, SE0))
        res.append((s + BIT * (n + 2), J))
        shift += BIT * (n + 2) - (p["se0_end"] - p["start"])
    res += [(c + shift, st) for c, st in bus[i:]]
    view = []
    for c, st in res:
        if view and view[-1][0] == c:
            view.pop()
        if not view or view[-1][1] != st:
            view.append((c, st))
    return view, cycles + shift


def check_decoder(case, sched, bus, cycles):
    bus, cycles = decoder_view(sched, bus, cycles)
    found = sigrok(bus, cycles)
    errs = []
    for a, b, t in found["usb_signalling"]:
        errs.append("usb_signalling says %r at sample %d" % (t[:60], a))
        break
    packets = []
    for a, b, t in found["usb_packet"]:
        if t.startswith(("SYNC ERROR", "CRC5 ERROR", "CRC16 ERROR")):
            errs.append("usb_packet says %r at sample %d" % (t[:60], a))
        else:
            packets.append(t)
    errs += compare(packets, want_packets(sched), "usb_packet: packet")
    requests = []
    for a, b, t in found["usb_request"]:
        if t.startswith("ERR"):
            errs.append("usb_request says %r at sample %d" % (t[:60], a))
        else:
            requests.append(t)
    errs += compare(requests, want_requests(case), "usb_request: request")
    return errs


def check_rx(case, rx):
    return compare(["0x%04X" % w for w in rx], ["0x%04X" % w for w in rx_words(case)], "rx word")


# ------------------------------------------------------------------ judging

def ideal_outputs(sched, ack_lag=24, lead=8, se0=16, tail=8):
    """An ideal host's 'pins' lines as (cycle, outputs): every packet on its
    place, the ACK ack_lag cycles after the device's SE0 ends. Not chip
    firmware: a waveform written from the task sheet."""
    outs = [(0, 0xFF)]
    for p in sched:
        if p["who"] != "chip":
            continue
        s0 = p["place"] if "place" in p else p["window"][0] - ACK_WINDOW[0] + ack_lag
        ch = [(s0 - lead, J, 0)]
        prev = J
        for m, lv in enumerate(nrzi(p["bits"])):
            if lv != prev:
                ch.append((s0 + BIT * m, lv, 0))
            prev = lv
        n = len(p["bits"])
        ch.append((s0 + BIT * n, SE0, 0))
        ch.append((s0 + BIT * n + se0, J, 0))
        ch.append((s0 + BIT * n + se0 + tail, J, 1))
        for c, s, oe in ch:
            v = 0xF8 | s[0] << VPO | s[1] << VMO | oe << OE
            outs.append((c, v))
    return outs


def judge_outputs(case, sched, outs, rx, cycles):
    errs = ["waveform: " + e for e in check_waveform(case, sched, outs, cycles)]
    if outs and outs[0][0] == 0:
        bus = bus_changes(outs, device_changes(sched), cycles)
        errs += ["decoder: " + e for e in check_decoder(case, sched, bus, cycles)]
    errs += ["rx: " + e for e in check_rx(case, rx)]
    return errs


def judge(case, sim_stdout, cycles):
    outs, rx = parse_sim(sim_stdout)
    return judge_outputs(case, schedule(case), outs, rx, cycles)


def check_stimulus(case):
    """The ideal host plus the scripted device must pass everything: the
    device is then a real low-speed USB device to the decoders."""
    sched = schedule(case)
    return judge_outputs(case, sched, ideal_outputs(sched), rx_words(case), run_cycles(case))


def run_case(run_dir, args, case):
    """(objections, cycles from the first change of P0 to P2 to the last, or None)."""
    bad = check_stimulus(case)
    if bad:
        return ["judge: the ideal bus fails: " + bad[0]], None
    sched = schedule(case)
    cycles = run_cycles(case)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in tx_words(case)))
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, v) for c, v in stimulus(sched)))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "usb_ls.s"),
               "-tx", tx, "-stimulus", st, "-cycles", str(cycles)] + args
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if run.returncode != 0:
        said = " ".join(run.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (run.returncode, said[:200])], None
    outs, _ = parse_sim(run.stdout)
    return judge(case, run.stdout, cycles), span(outs)


def span(outs):
    """Cycles from the first change of P0, P1 or P2 to the last, or None."""
    moved, last = [], None
    for c, v in outs:
        if last is not None and (v ^ last) & 0x07:
            moved.append(c)
        last = v
    return moved[-1] - moved[0] if moved else None


# ------------------------------------------------------------------- cases

def setup_bytes(req_type, req, value, index, length):
    return [req_type, req, value & 0xFF, value >> 8, index & 0xFF, index >> 8,
            length & 0xFF, length >> 8]


def T(kind, addr, ep, reply, data=None, toggle=None, delay=35, rdata=None):
    t = {"kind": kind, "addr": addr, "ep": ep,
         "reply": {"pid": reply, "delay": delay, "data": list(rdata or [])}}
    if kind == "SETUP":
        t["data"] = list(data)
    elif kind == "OUT":
        t["data"] = list(data or [])
        t["toggle"] = toggle
    return t


def control_read(addr, setup, chunks, naks=(), delays=None):
    """SETUP, IN data stages (DATA1, DATA0, ...), an IN NAKed before each
    stage in naks, then the status stage: OUT DATA1 of no bytes, ACKed."""
    ts = [T("SETUP", addr, 0, "ACK", data=setup)]
    tog = "DATA1"
    for i, ch in enumerate(chunks):
        if i in naks:
            ts.append(T("IN", addr, 0, "NAK"))
        ts.append(T("IN", addr, 0, tog, rdata=ch))
        tog = "DATA0" if tog == "DATA1" else "DATA1"
    ts.append(T("OUT", addr, 0, "ACK", data=[], toggle="DATA1"))
    return ts


def control_write(addr, setup, chunks, naks=()):
    """SETUP, OUT data stages, then the status stage: IN, DATA1 of no
    bytes, ACKed by the host."""
    ts = [T("SETUP", addr, 0, "ACK", data=setup)]
    tog = "DATA1"
    for i, ch in enumerate(chunks):
        if i in naks:
            ts.append(T("OUT", addr, 0, "NAK", data=ch, toggle=tog))
        ts.append(T("OUT", addr, 0, "ACK", data=ch, toggle=tog))
        tog = "DATA0" if tog == "DATA1" else "DATA1"
    ts.append(T("IN", addr, 0, "DATA1", rdata=[]))
    return ts


def spread(ts, rng):
    for t in ts:
        t["reply"]["delay"] = rng.randint(*DEV_DELAY)
    return ts


def random_case(rng, count):
    ts = []
    while len(ts) < count:
        addr = rng.randrange(128)
        pick = rng.randrange(4)
        if pick == 0:
            n = rng.randint(0, 20)
            chunks = [[rng.randrange(256) for _ in range(min(8, n - i))] for i in range(0, n, 8)] or [[]]
            setup = setup_bytes(0x80 | rng.randrange(0, 0x7F) & 0x60, rng.randrange(256),
                                rng.randrange(65536), rng.randrange(65536), n)
            ts += control_read(addr, setup, chunks, naks={i for i in range(len(chunks)) if rng.random() < 0.3})
        elif pick == 1:
            n = rng.randint(0, 12)
            chunks = [[rng.randrange(256) for _ in range(min(8, n - i))] for i in range(0, n, 8)]
            setup = setup_bytes(rng.randrange(0, 0x7F) & 0x63, rng.randrange(256),
                                rng.randrange(65536), rng.randrange(65536), n)
            ts += control_write(addr, setup, chunks, naks={i for i in range(len(chunks)) if rng.random() < 0.3})
        elif pick == 2:
            ep = rng.randint(1, 15)
            reply = rng.choice(("DATA0", "DATA1", "NAK", "NAK", "STALL"))
            ts.append(T("IN", addr, ep, reply,
                        rdata=[rng.randrange(256) for _ in range(rng.randint(0, MAX_DATA))]
                        if reply.startswith("DATA") else []))
        else:
            ep = rng.randint(1, 15)
            ts.append(T("OUT", addr, ep, rng.choice(("ACK", "ACK", "NAK", "STALL")),
                        data=[rng.randrange(256) for _ in range(rng.randint(0, MAX_DATA))],
                        toggle=rng.choice(("DATA0", "DATA1"))))
    return {"period": BIT * (1 + rng.uniform(-DEV_RATE, DEV_RATE)), "transactions": spread(ts, rng)}


def cases_for(seed):
    """(name, case): fixed cases, then seeded random ones."""
    desc = [0x12, 0x01, 0x10, 0x01, 0x00, 0x00, 0x00, 0x08, 0x34, 0x12, 0x78, 0x56,
            0x00, 0x01, 0x01, 0x02, 0x00, 0x01]
    fixed = [
        ("the task sheet's example",
         {"period": 8.0, "transactions": [
             T("SETUP", 0, 0, "ACK", data=setup_bytes(0x00, 0x05, 0x2A, 0, 0), delay=30),
             T("IN", 0, 0, "DATA1", rdata=[], delay=40)]}),
        ("GET_DESCRIPTOR, 18 bytes, a NAK on the way",
         {"period": 8.0, "transactions":
          control_read(0, setup_bytes(0x80, 0x06, 0x0100, 0, 18),
                       [desc[:8], desc[8:16], desc[16:]], naks={1})}),
        ("a control write of 3 bytes, NAKed once",
         {"period": 8.0, "transactions":
          control_write(42, setup_bytes(0x21, 0x09, 0x0200, 0, 3), [[0x01, 0xFF, 0x00]], naks={0})}),
        ("interrupt IN: NAK, DATA0, DATA1, STALL",
         {"period": 8.0, "transactions": [
             T("IN", 5, 1, "NAK", delay=20), T("IN", 5, 1, "DATA0", rdata=[0x00, 0x01, 0x80, 0x7F, 0xFE, 0x55, 0xAA, 0xFF], delay=50),
             T("IN", 5, 1, "DATA1", rdata=[0x3C], delay=27), T("IN", 5, 1, "STALL", delay=44)]}),
        ("interrupt OUT: ACK, NAK, ACK, STALL, no bytes",
         {"period": 8.0, "transactions": [
             T("OUT", 5, 2, "ACK", data=[0xA5], toggle="DATA0", delay=20),
             T("OUT", 5, 2, "NAK", data=[0x00] * 8, toggle="DATA1", delay=50),
             T("OUT", 5, 2, "ACK", data=[0x00] * 8, toggle="DATA1", delay=33),
             T("OUT", 5, 2, "STALL", data=[], toggle="DATA0", delay=21)]}),
        ("bit stuffing everywhere: address 127, endpoint 15, bytes 0xFF",
         {"period": 8.0, "transactions": [
             T("OUT", 127, 15, "ACK", data=[0xFF] * 8, toggle="DATA1", delay=25),
             T("IN", 127, 15, "DATA0", rdata=[0xFF] * 8, delay=45),
             T("SETUP", 127, 0, "ACK", data=[0xFF] * 8, delay=20),
             T("IN", 127, 0, "DATA1", rdata=[0xFF, 0xFE, 0xFF, 0x7F, 0xFF, 0x3F, 0xFF, 0x1F], delay=50),
             T("OUT", 127, 0, "ACK", data=[], toggle="DATA1", delay=20)]}),
        ("a device 1.5% slow",
         {"period": BIT * (1 + DEV_RATE), "transactions": [
             T("IN", 1, 3, "DATA1", rdata=[0xFF] * 8, delay=50),
             T("IN", 1, 3, "DATA0", rdata=[0x00] * 8, delay=20),
             T("OUT", 1, 4, "ACK", data=[0x80] * 8, toggle="DATA0", delay=50)]}),
        ("a device 1.5% fast",
         {"period": BIT * (1 - DEV_RATE), "transactions": [
             T("IN", 1, 3, "DATA1", rdata=[0xFF] * 8, delay=20),
             T("IN", 1, 3, "DATA0", rdata=[0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80], delay=50),
             T("OUT", 1, 4, "NAK", data=[0x7E], toggle="DATA0", delay=20)]}),
    ]
    rng = random.Random(seed)
    rand = [("random %d" % n, random_case(rng, rng.randint(1, 4) if n % 2 == 0 else rng.randint(5, 12)))
            for n in range(8)]
    return fixed + rand


def describe_case(case):
    ts = case["transactions"]
    return "%d transaction%s, %d byte%s, device bit %.3f cycles" % (
        len(ts), "" if len(ts) == 1 else "s", payload_bytes(case),
        "" if payload_bytes(case) == 1 else "s", case["period"])


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    run_dir = os.path.abspath(argv[1])
    seed = int(argv[2]) if len(argv) > 2 else 1
    setup = []
    if shutil.which("sigrok-cli") is None:
        setup.append("sigrok-cli is not installed")
    folder = DECODERS or PACKAGED
    for pd in ("usb_signalling", "usb_packet", "usb_request"):
        if not os.path.isdir(os.path.join(folder, pd)):
            setup.append("the %s decoder is not in %s" % (pd, folder))
    for name in ("pe_sim", "usb_ls.s", "run_args.txt"):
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
    for n, (name, case) in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, case)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (payload_bytes(case), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        print("case %d (%s: %s): %s" % (n, name, describe_case(case), status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
