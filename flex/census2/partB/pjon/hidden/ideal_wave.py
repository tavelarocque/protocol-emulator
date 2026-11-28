#!/usr/bin/env python3
"""An ideal PJON-over-PJDL sender, as a stand-in for pe_sim: NOT chip
firmware. It reads the TX words the way the task sheet defines them and
prints, in pe_sim's output format, the pin changes a correct sender would
make, or one with a named fault.

Usage, as pe_sim's: ideal_wave.py --fault NAME run FILE.s -tx WORDS -cycles N [...]

It is written apart from accept.py: the CRC is computed the way the chip's
CRC register would (one bit at a time, LSB first, register bit 0 compared),
the line is built as a list of edges by walking a time cursor, and the
words are taken apart by its own code."""
import sys

CLOCK = 10_000_000
D = 260      # data bit, cycles (26 us)
P = 600      # padding bit, cycles (60 us)
FIRST = 20_000
GAP = 15_000

FAULTS = {
    # name: must the judge pass it?
    "ideal": True,
    "jitter2": True,          # every transition 2 cycles early or late (the limit)
    "start_min": True,        # first rise at cycle 10000
    "start_max": True,        # first rise at cycle 50000
    "gap_min": True,          # gaps of exactly 10000
    "gap_max": True,          # gaps of exactly 50000
    "low_at_100": True,       # P0 driven low only at cycle 100
    "flip_bit": False,        # one payload bit flipped (the CRCs as for the right byte)
    "msb_first": False,       # bytes sent most significant bit first
    "bad_meta_crc": False,    # the meta CRC one off
    "bad_end_crc": False,     # the end CRC one off
    "end_crc_no_meta": False, # end CRC computed without the meta CRC byte
    "length_n": False,        # length field = payload length, not packet length
    "no_tx_info": False,      # header 0x00 and no sender ID
    "two_init_pads": False,   # a frame initializer of 2 pads
    "four_init_pads": False,  # a frame initializer of 4 pads
    "no_byte_pad": False,     # no synchronization pad before the first byte
    "late3": False,           # one transition 3 cycles late
    "early3": False,          # one transition 3 cycles early
    "data_27us": False,       # data bits of 270 cycles
    "data_25us": False,       # data bits of 250 cycles
    "pad_59us": False,        # padding bits of 590 cycles
    "pad_62us": False,        # padding bits of 620 cycles
    "start_early": False,     # first rise at cycle 9999
    "start_late": False,      # first rise at cycle 50001
    "gap_short": False,       # gaps of 9999
    "gap_long": False,        # gaps of 50001
    "low_at_101": False,      # P0 driven low only at cycle 101
    "never_low": False,       # P0 left high from reset until the first frame
    "glitch_after": False,    # a one-cycle pulse 2 ms after the last frame
    "glitch_gap": False,      # a one-cycle pulse in the middle of a gap
    "drop_frame": False,      # the last packet not sent
    "repeat_frame": False,    # the first packet sent twice
    "inverted": False,        # the whole line inverted
    "tail_high": False,       # the line left high after the last frame
}


def crc8_register(data):
    """As the chip's CRC register with polynomial 0x97 and init 0, bytes
    shifted least significant bit first."""
    reg = 0
    for b in data:
        for k in range(8):
            bit = (b >> k) & 1
            if bit != (reg & 1):
                reg = (reg >> 1) ^ 0x97
            else:
                reg >>= 1
    return reg


def parse(words):
    """The task sheet's words back into (rx, tx, payload) packets."""
    out, i = [], 0
    while i < len(words):
        w = words[i]
        assert w >> 12 == 0, "bits 15..12 of a first word must be 0"
        rx, n = w & 0xFF, (w >> 8) & 0xF
        assert 1 <= n <= 9 and rx <= 254, (rx, n)
        tx = words[i + 1]
        assert 1 <= tx <= 254
        payload = words[i + 2:i + 2 + n]
        assert len(payload) == n and all(0 <= b <= 255 for b in payload)
        out.append((rx, tx, payload))
        i += 2 + n
    return out


def packet(rx, tx, payload, fault):
    header = 0x00 if fault == "no_tx_info" else 0x02
    over = 5 if fault == "no_tx_info" else 6
    length = len(payload) if fault == "length_n" else len(payload) + over
    meta = crc8_register([rx, header, length])
    if fault == "bad_meta_crc":
        meta ^= 1
    body = [rx, header, length, meta] + ([] if fault == "no_tx_info" else [tx])
    if fault == "flip_bit":
        sent = list(payload)
        sent[0] ^= 0x08
    else:
        sent = list(payload)
    end = crc8_register(([rx, header, length] + body[4:] if fault == "end_crc_no_meta" else body)
                        + list(payload))
    if fault == "bad_end_crc":
        end ^= 0x40
    return body + sent + [end]


def frame_edges(t0, data, fault):
    """[(cycle, level)] for one frame starting with a rise at t0."""
    d = {"data_27us": 270, "data_25us": 250}.get(fault, D)
    p = {"pad_59us": 590, "pad_62us": 620}.get(fault, P)
    pads = {"two_init_pads": 2, "four_init_pads": 4}.get(fault, 3)
    levels = []  # (level, duration)
    for _ in range(pads):
        levels += [(1, p), (0, d)]
    for i, b in enumerate(data):
        if not (fault == "no_byte_pad" and i == 0):
            levels += [(1, p), (0, d)]
        order = range(7, -1, -1) if fault == "msb_first" else range(8)
        levels += [((b >> k) & 1, d) for k in order]
    edges, t, cur = [], t0, 0
    for lv, dur in levels:
        if lv != cur:
            edges.append((t, lv))
            cur = lv
        t += dur
    if cur:
        edges.append((t, 0))
    if fault == "jitter2":
        # each frame's first rise on time, every later edge 2 cycles off it
        edges = edges[:1] + [(c + (2 if i % 2 else -2), lv) for i, (c, lv) in enumerate(edges[1:])]
    return edges, t


def waveform(words, fault):
    packets = parse(words)
    if fault == "drop_frame":
        packets = packets[:-1]
    if fault == "repeat_frame":
        packets = packets[:1] + packets
    first = {"start_min": 10_000, "start_max": 50_000, "start_early": 9_999,
             "start_late": 50_001}.get(fault, FIRST)
    gap = {"gap_min": 10_000, "gap_max": 50_000, "gap_short": 9_999,
           "gap_long": 50_001}.get(fault, GAP)
    low_at = {"low_at_100": 100, "low_at_101": 101}.get(fault, 3)
    edges = [] if fault == "never_low" else [(low_at, 0)]
    t = first
    ends = []
    for k, (rx, tx, payload) in enumerate(packets):
        if k:
            if fault == "glitch_gap":
                mid = t + gap // 2
                edges += [(mid, 1), (mid + 1, 0)]
            t += gap
        e, t = frame_edges(t, packet(rx, tx, payload, fault), fault)
        edges += e
        ends.append(t)
    if fault == "glitch_after":
        edges += [(t + 20_000, 1), (t + 20_001, 0)]
    if fault == "tail_high":
        edges.append((t + 1_000, 1))
    if fault in ("late3", "early3"):
        i = len(edges) // 2
        c, lv = edges[i]
        edges[i] = (c + (3 if fault == "late3" else -3), lv)
    return edges


def main(argv):
    fault = "ideal"
    if argv[:1] == ["--fault"]:
        fault, argv = argv[1], argv[2:]
    assert fault in FAULTS, fault
    assert argv[0] == "run"
    words, cycles = [], 100_000
    i = 2
    while i < len(argv):
        if argv[i] == "-tx":
            with open(argv[i + 1]) as f:
                words = [int(l, 0) for l in f.read().split()]
        elif argv[i] == "-cycles":
            cycles = int(argv[i + 1])
        i += 2
    edges = waveform(words, fault)
    level = 1  # the output register resets to all ones
    print("pins 0 ff")
    for c, lv in sorted(edges):
        if c >= cycles:
            break
        if fault == "inverted":
            lv ^= 1
        if lv != level:
            print("pins %d %s" % (c, "ff" if lv else "fe"))
            level = lv
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
