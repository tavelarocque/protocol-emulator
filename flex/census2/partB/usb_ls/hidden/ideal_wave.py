#!/usr/bin/env python3
"""An ideal low-speed USB host, as the simulator's output of a perfect chip:
'pins CYCLE XX' lines for VPO (P0), VMO (P1) and OE# (P2), and 'rx CYCLE
WORD' lines. Not chip firmware: a waveform written from the task sheet,
with its own encoder (CRCs computed most significant bit first, as the USB
specification writes them, not with accept.py's reflected loop), so the
judge is checked against code it does not share.

wave(case, fault=None, **knobs) -> the simulator's stdout for that case.
Knobs move what the sheet lets move: shift (cycles added to every
scheduled packet), ack_lag (cycles from the device's SE0 end to the ACK),
lead (OE# before the first transition), se0 (EOP SE0 length), tail (OE#
after the SE0), rx_at_end (push every rx word in the last cycle).
Faults break one rule each; FAULTS lists them."""

BIT, FIRST, NEXT_GAP, DATA_GAP = 8, 3000, 1500, 32
PIDS = {"OUT": 0xE1, "IN": 0x69, "SETUP": 0x2D, "DATA0": 0xC3, "DATA1": 0x4B,
        "ACK": 0xD2, "NAK": 0x5A, "STALL": 0x1E}
CMDS = {"SETUP": 0x1000, "OUT": 0x2000, "IN": 0x3000}

FAULTS = (
    "data bit flipped", "line bit flipped", "crc16 not inverted", "crc5 not inverted",
    "no bit stuffing", "stuffing after seven", "bytes msb first", "setup sent as data1",
    "wrong address", "sync of seven bits", "one transition late", "one transition early",
    "packet 3 late", "packet 3 early", "next token 3 late", "next token 3 early", "data 3 late", "bits of 9 cycles",
    "se0 of 14", "se0 of 19", "oe lead 17", "oe lead 0", "oe tail 13", "oe tail 7",
    "oe low through reply", "oe stays low to data", "ack 15 after", "ack 53 after",
    "no ack", "ack after nak", "lines change apart", "se1 driven", "oe low at end",
    "stray packet in a gap", "rx byte wrong", "rx crc pushed", "rx pid missing",
    "rx extra word", "rx bits read late", "rx flag missing", "token for in sent as out",
)


def lsb(v, n):
    return [(v >> k) & 1 for k in range(n)]


def crc_msb_first(bits, poly, width):
    """The textbook shift register: x^width + poly, from all ones, the
    result inverted and sent most significant coefficient first."""
    reg, top = (1 << width) - 1, 1 << (width - 1)
    for b in bits:
        fb = ((reg & top) != 0) ^ b
        reg = (reg << 1) & ((1 << width) - 1)
        if fb:
            reg ^= poly
    reg ^= (1 << width) - 1
    return [(reg >> (width - 1 - k)) & 1 for k in range(width)]


def raw_bits(kind, pid, fields, fault=None):
    sync = [0] * (6 if fault == "sync of seven bits" else 7) + [1]
    pidbits = lsb(PIDS[pid], 8)
    if kind == "token":
        addr, ep = fields
        f = lsb(addr, 7) + lsb(ep, 4)
        c = crc_msb_first(f, 0x05, 5)
        if fault == "crc5 not inverted":
            c = [1 - b for b in c]
        return sync + pidbits + f + c
    if kind == "data":
        if fault == "bytes msb first":
            body = [b for byte in fields for b in reversed(lsb(byte, 8))]
        else:
            body = [b for byte in fields for b in lsb(byte, 8)]
        c = crc_msb_first(body, 0x8005, 16)
        if fault == "crc16 not inverted":
            c = [1 - b for b in c]
        return sync + pidbits + body + c
    return sync + pidbits


def stuffed(bits, run=6):
    out, ones = [], 0
    for b in bits:
        out.append(b)
        ones = ones + 1 if b else 0
        if ones == run:
            out.append(0)
            ones = 0
    return out


def line_levels(bits):
    """D+ in each bit (1 is K at low speed), toggling on every 0."""
    dp, out = 0, []
    for b in bits:
        if not b:
            dp ^= 1
        out.append(dp)
    return out


def device_packet(kind, pid, data, d0, period):
    n = len(stuffed(raw_bits(kind, pid, data)))
    edge = [d0 + round(m * period) for m in range(n + 4)]
    return {"start": d0, "se0_end": edge[n + 2], "release": edge[n + 2] + 9}


def wave(case, fault=None, shift=0, ack_lag=24, lead=8, se0=16, tail=8, rx_at_end=False):
    period = case["period"]
    packets = []   # (first transition, stuffed bits) of the chip's packets
    rx = []
    flip_done = [False]

    def chip_packet(kind, pid, fields, start, tag):
        bits = raw_bits(kind, pid, fields, fault)
        st = stuffed(bits, 7 if fault == "stuffing after seven" else 6)
        if fault == "no bit stuffing":
            st = bits
        packets.append({"start": start, "bits": st, "tag": tag})
        return start + BIT * len(stuffed(raw_bits(kind, pid, fields))) + 16

    place = FIRST
    for k, t in enumerate(case["transactions"]):
        s = place + shift + (3 if fault == "packet 3 late" and k == 0 else 0) \
            - (3 if fault == "packet 3 early" and k == 0 else 0) \
            + (3 if fault == "next token 3 late" and k == 1 else 0) \
            - (3 if fault == "next token 3 early" and k == 1 else 0)
        pid = t["kind"]
        if fault == "token for in sent as out" and pid == "IN":
            pid = "OUT"
        addr = t["addr"] ^ (1 if fault == "wrong address" and k == 0 else 0)
        end = chip_packet("token", pid, (addr, t["ep"]), s, ("token", k))
        end = end - s + place     # ideal: from the place, not from where it went
        if t["kind"] in ("SETUP", "OUT"):
            dpid = "DATA0" if t["kind"] == "SETUP" else t["toggle"]
            if fault == "setup sent as data1" and t["kind"] == "SETUP":
                dpid = "DATA1"
            data = list(t["data"])
            if fault == "data bit flipped" and data and not flip_done[0]:
                data[0] ^= 0x10
                flip_done[0] = True
            dplace = end + DATA_GAP
            ds = dplace + shift + (3 if fault == "data 3 late" else 0)
            ideal_len = BIT * len(stuffed(raw_bits("data", dpid, t["data"])))
            chip_packet("data", dpid, data, ds, ("data", k))
            end = dplace + ideal_len + 16
        r = t["reply"]
        rkind = "data" if r["pid"].startswith("DATA") else "handshake"
        dev = device_packet(rkind, r["pid"], r.get("data", []), end + r["delay"], period)
        rx.append(PIDS[r["pid"]] & 0x0F)
        if rkind == "data":
            for b in r["data"]:
                rx.append(0x100 | b)
            if fault != "no ack":
                lag = {"ack 15 after": 15, "ack 53 after": 53}.get(fault, ack_lag)
                chip_packet("handshake", "ACK", None, dev["se0_end"] + lag, ("ack", k))
        elif fault == "ack after nak" and r["pid"] == "NAK":
            chip_packet("handshake", "ACK", None, dev["se0_end"] + ack_lag, ("ack", k))
        packets[-1]["release"] = dev["release"] if packets[-1]["tag"][1] == k else None
        place = dev["se0_end"] + NEXT_GAP     # the next token, from the device's SE0 end
    run_end = place

    if fault == "stray packet in a gap":
        packets.append({"start": run_end - 600,
                        "bits": stuffed(raw_bits("handshake", "ACK", None)), "tag": ("stray", -1)})
        packets.sort(key=lambda p: p["start"])

    # rx faults
    if fault == "rx byte wrong":
        i = next((i for i, w in enumerate(rx) if w & 0x100), None)
        if i is not None:
            rx[i] ^= 0x01
        else:
            rx[0] ^= 0x01
    elif fault == "rx crc pushed":
        rx.append(0x1AA)
    elif fault == "rx pid missing":
        rx.pop(0)
    elif fault == "rx extra word":
        rx.append(0x0002)
    elif fault == "rx flag missing":
        i = next((i for i, w in enumerate(rx) if w & 0x100), 0)
        rx[i] &= 0xFF
    elif fault == "rx bits read late":
        # every data byte as a receiver one bit late would see it: the
        # byte's bits 1..7 and the next byte's bit 0 (CRC's for the last)
        out = []
        for k, t in enumerate(case["transactions"]):
            r = t["reply"]
            out.append(PIDS[r["pid"]] & 0x0F)
            if r["pid"].startswith("DATA"):
                body = [b for byte in r["data"] for b in lsb(byte, 8)]
                body += crc_msb_first(body, 0x8005, 16)
                for i in range(len(r["data"])):
                    v = sum(body[8 * i + 1 + j] << j for j in range(8))
                    out.append(0x100 | v)
        rx = out

    # pin changes
    events = {}   # cycle -> (vpo, vmo, oe)

    def at(c, vpo, vmo, oe):
        events[c] = (vpo, vmo, oe)

    flipped = False
    through = [False]
    for idx, p in enumerate(packets):
        s0, bits = p["start"], p["bits"]
        a = s0 - {"oe lead 17": 17, "oe lead 0": 0}.get(fault, lead)
        at(a, 0, 1, 0)
        dp = line_levels(bits)
        prev = 0
        for m, d in enumerate(dp):
            c = s0 + BIT * m
            if fault == "bits of 9 cycles":
                c = s0 + 9 * m
            if fault == "one transition late" and idx == 0 and m == 9:
                c += 1
            if fault == "one transition early" and idx == 0 and m == 9:
                c -= 1
            if fault == "line bit flipped" and m == 30 and not flipped:
                d ^= 1
                flipped = True
            if d != prev:
                if fault == "lines change apart" and idx == 0 and m == 1:
                    at(c, d, 1 - prev, 0)
                    at(c + 1, d, 1 - d, 0)
                elif fault == "se1 driven" and idx == 0 and m == 1:
                    at(c, 1, 1, 0)
                    at(c + 1, d, 1 - d, 0)
                else:
                    at(c, d, 1 - d, 0)
            prev = d
        n = len(bits)
        e0 = s0 + (9 if fault == "bits of 9 cycles" else BIT) * n
        at(e0, 0, 0, 0)
        e = e0 + {"se0 of 14": 14, "se0 of 19": 19}.get(fault, se0)
        at(e, 0, 1, 0)
        tl = {"oe tail 13": 13, "oe tail 7": 7}.get(fault, tail)
        last = idx == len(packets) - 1
        if fault == "oe low through reply" and p.get("release") and not through[0]:
            at(max(p["release"] + 2, e + tl), 0, 1, 1)
            through[0] = True
        elif fault == "oe stays low to data" and p["tag"][0] == "token" and idx + 1 < len(packets) \
                and packets[idx + 1]["tag"] == ("data", p["tag"][1]):
            pass
        elif fault == "oe low at end" and last:
            pass
        else:
            at(e + tl, 0, 1, 1)

    lines = ["pins 0 ff"]
    reg = 0xFF
    for c in sorted(events):
        vpo, vmo, oe = events[c]
        new = (reg & 0xF8) | vpo | (vmo << 1) | (oe << 2)
        if new != reg:
            lines.append("pins %d %02x" % (c, new))
            reg = new
    end = run_end
    for i, w in enumerate(rx):
        lines.append("rx %d %d" % (end - 1 if rx_at_end else 100 + i, w))
    return "\n".join(lines) + "\n"


def span(stdout):
    """Cycles from the first change of P0 to P2 to the last."""
    moved, last = [], None
    for line in stdout.splitlines():
        part = line.split()
        if part and part[0] == "pins":
            v = int(part[2], 16)
            if last is not None and (v ^ last) & 7:
                moved.append(int(part[1]))
            last = v
    return moved[-1] - moved[0] if moved else None
