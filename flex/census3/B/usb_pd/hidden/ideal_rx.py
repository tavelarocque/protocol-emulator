#!/usr/bin/env python3
"""An ideal USB PD receiver, standing in for pe_sim in the judge's self-test.

Not chip firmware. Called as pe_sim would be,
    ideal_rx.py run PROGRAM.s -stimulus FILE -cycles N [other flags],
it reads the stimulus file, decodes P0 from its edges alone (it never sees
what the judge meant to send), and prints `pins 0 ff` and one
`rx CYCLE WORD` line for each word the task sheet asks for. It shares no
code with accept.py: its own BMC decoding, 4b5b table and bitwise CRC-32.

IDEAL_FAULT in the environment picks a fault (see FAULTS); empty is none."""
import os
import sys

FAULTS = {
    "": "none: each word 3 cycles after the edge that ends its field",
    "earliest": "each word at the first edge of its field",
    "latest": "every word of a packet just inside 195 us after its EOP",
    "thread1": "every word from thread 1 (rx1)",
    "late": "the CRC word 195 us and 10 cycles after the EOP",
    "flip": "one bit of the last packet's header inverted",
    "no_crc": "the CRC never checked: always 0x0000",
    "inverted_crc": "the CRC word's meaning inverted",
    "crc_words": "the CRC field pushed as two words before the CRC word",
    "kind": "SOP'' reported as SOP'",
    "fixed_grid": "no clock recovery: bits on a fixed 300 kbit/s grid from the first edge",
    "threshold": "a half bit is any interval under 2.0 us (not enough at 270 kbit/s)",
    "drop_last": "the last word not pushed",
    "extra": "one word 0x0000 too many after the first packet",
    "swap": "the two halves of the first data object swapped",
    "both_threads": "the first word from thread 1, the rest from thread 0",
}

CLOCK = 50_000_000
LINE = {  # 5 line bits in the order sent -> symbol
    (0, 1, 1, 1, 1): 0x0, (1, 0, 0, 1, 0): 0x1, (0, 0, 1, 0, 1): 0x2, (1, 0, 1, 0, 1): 0x3,
    (0, 1, 0, 1, 0): 0x4, (1, 1, 0, 1, 0): 0x5, (0, 1, 1, 1, 0): 0x6, (1, 1, 1, 1, 0): 0x7,
    (0, 1, 0, 0, 1): 0x8, (1, 1, 0, 0, 1): 0x9, (0, 1, 1, 0, 1): 0xA, (1, 1, 1, 0, 1): 0xB,
    (0, 1, 0, 1, 1): 0xC, (1, 1, 0, 1, 1): 0xD, (0, 0, 1, 1, 1): 0xE, (1, 0, 1, 1, 1): 0xF,
    (0, 0, 0, 1, 1): "S1", (1, 0, 0, 0, 1): "S2", (0, 1, 1, 0, 0): "S3",
    (1, 1, 1, 0, 0): "R1", (1, 0, 0, 1, 1): "R2", (1, 0, 1, 1, 0): "EOP",
}
SOP_KIND = {("S1", "S1", "S1", "S2"): 0, ("S1", "S1", "S3", "S3"): 1, ("S1", "S3", "S1", "S3"): 2,
            ("S1", "R2", "R2", "S3"): 3, ("S1", "R2", "S3", "S2"): 4}


def crc32_bits(bits):
    reg = 0xFFFFFFFF
    for b in bits:
        if (reg ^ b) & 1:
            reg = (reg >> 1) ^ 0xEDB88320
        else:
            reg >>= 1
    return reg ^ 0xFFFFFFFF


def bursts(edges):
    out, cur = [], []
    for t in edges:
        if cur and t - cur[-1] > 300:
            out.append(cur)
            cur = []
        cur.append(t)
    if cur:
        out.append(cur)
    return out


def bmc_bits(edges, fault):
    """[(bit, start cycle)] and the cycle of the edge after the last bit."""
    if fault == "fixed_grid":
        ui = CLOCK / 300_000
        t0, bits, k = edges[0], [], 0
        while t0 + (k + 1) * ui <= edges[-1] + ui / 4:
            lo, hi = t0 + (k + 0.25) * ui, t0 + (k + 0.75) * ui
            bits.append((int(any(lo < e < hi for e in edges)), int(t0 + k * ui)))
            k += 1
        return bits
    bits, ui = [], edges[1] - edges[0]        # the preamble starts with a 0: a whole bit
    i = 0
    while i + 1 < len(edges):
        d = edges[i + 1] - edges[i]
        half = d < 100 if fault == "threshold" else d < 0.75 * ui
        if half and i + 2 < len(edges):
            bits.append((1, edges[i]))
            ui = 0.9 * ui + 0.1 * (edges[i + 2] - edges[i])
            i += 2
        elif half:
            break                             # a lone half bit: the hold after EOP
        else:
            bits.append((0, edges[i]))
            ui = 0.9 * ui + 0.1 * d
            i += 1
    bits.append((None, edges[i] if i < len(edges) else edges[-1]))
    return bits


def decode(edges, fault):
    """[(word, cycle)] for one burst of edges."""
    bits = bmc_bits(edges, fault)
    if bits[-1][0] is not None:
        bits.append((None, bits[-1][1] + 1))
    starts = [t for _, t in bits]
    vals = [b for b, _ in bits[:-1]]
    sop_at = None
    for i in range(len(vals) - 20):
        syms = tuple(LINE.get(tuple(vals[i + 5 * k:i + 5 * k + 5])) for k in range(4))
        if syms in SOP_KIND:
            sop_at, kind = i, SOP_KIND[syms]
            break
    if sop_at is None:
        return []

    def symbol(at):
        return LINE.get(tuple(vals[at:at + 5]))

    out = []
    first_edge = lambda at: starts[at]        # noqa: E731
    end_edge = lambda at: starts[at + 1]      # the edge that ends line bit `at`
    if kind == 2 and fault == "kind":
        kind = 1
    out.append([kind, end_edge(sop_at + 19), first_edge(sop_at)])
    at = sop_at + 20
    nib = [symbol(at + 5 * k) for k in range(4)]
    header = sum(v << (4 * k) for k, v in enumerate(nib))
    out.append([header, end_edge(at + 19), first_edge(at)])
    data_bits = [(v >> j) & 1 for v in nib for j in range(4)]
    at += 20
    count = (header >> 12) & 7
    objects = []
    for n in range(count):
        nib = [symbol(at + 5 * k) for k in range(8)]
        o = sum(v << (4 * k) for k, v in enumerate(nib))
        data_bits += [(v >> j) & 1 for v in nib for j in range(4)]
        objects.append(o)
        out.append([o & 0xFFFF, end_edge(at + 19), first_edge(at)])
        out.append([o >> 16, end_edge(at + 39), first_edge(at + 20)])
        at += 40
    nib = [symbol(at + 5 * k) for k in range(8)]
    crc_field = sum(v << (4 * k) for k, v in enumerate(nib))
    ok = crc32_bits(data_bits) == crc_field
    if fault == "no_crc":
        ok = True
    if fault == "inverted_crc":
        ok = not ok
    if fault == "crc_words":
        out.append([crc_field & 0xFFFF, end_edge(at + 19), first_edge(at)])
        out.append([crc_field >> 16, end_edge(at + 39), first_edge(at + 20)])
    out.append([0 if ok else 1, end_edge(at + 39), first_edge(at)])
    eop_end = end_edge(at + 44)
    assert symbol(at + 40) == "EOP"
    for w in out:
        if fault == "earliest":
            w[1] = w[2]
        elif fault == "latest":
            w[1] = eop_end + 195 * 50 - 8
        else:
            w[1] += 3
    if fault == "late":
        out[-1][1] = eop_end + 195 * 50 + 10
    if fault == "swap" and count:
        out[2][0], out[3][0] = out[3][0], out[2][0]
    return [(w, t) for w, t, _ in out]


def main(argv):
    fault = os.environ.get("IDEAL_FAULT", "")
    assert fault in FAULTS, fault
    stim = argv[argv.index("-stimulus") + 1]
    cycles = int(argv[argv.index("-cycles") + 1])
    edges, last = [], None
    with open(stim) as f:
        for line in f:
            c, v = line.split()
            level = int(v, 16) & 1
            if last is not None and level != last:
                edges.append(int(c))
            last = level
    words = []
    for b in bursts(edges):
        try:
            words.append(decode(b, fault))
        except (TypeError, AssertionError, IndexError, ValueError):
            words.append([])                  # a broken receiver loses the packet
    if fault == "flip" and words[-1]:
        last_packet = words[-1]
        last_packet[1] = (last_packet[1][0] ^ 0x0100, last_packet[1][1])
    if fault == "extra" and words[0]:
        words[0].append((0, words[0][-1][1] + 1))
    flat = [wt for p in words for wt in p]
    if fault == "drop_last":
        flat = flat[:-1]
    print("pins 0 ff")
    for k, (w, t) in enumerate(flat):
        if t < cycles:
            tag = "rx1" if fault == "thread1" or (fault == "both_threads" and k == 0) else "rx"
            print("%s %d %d" % (tag, t, w))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
