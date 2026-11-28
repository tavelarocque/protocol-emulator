#!/usr/bin/env python3
"""An ideal CAN transmitting node as a waveform and rx-word generator, in
pe_sim's output format, with named faults. It is NOT chip firmware: it
stands in for `pe_sim run` so that the judge (accept.py) can be checked
before any firmware exists.

Usage, as pe_sim:  ideal_wave.py [--fault NAME] run PROGRAM.s -tx FILE
                       -stimulus FILE -cycles N [other flags, ignored]

It shares no code with accept.py. It reads the host's words back into
frames by the task sheet's rules, reads nodes B and C from the stimulus
file, and behaves as the node the sheet describes, bit by bit, deciding
for itself: it reads the line at each bit's sample point while it sends
the arbitration field, lets go when it reads dominant where it sent
recessive, and finds the next free point by counting recessive bits.

Faults (NAME):
  good          the ideal node
  wrong_bit     one data bit of the first frame with data is flipped (the
                CRC made over the flipped data, so the frame is a
                consistent one, just not the host's)
  bad_crc       the last bit of the first frame's CRC is flipped
  no_stuff      the first stuff bit of the first frame is left out
  late_edge     one edge, in the middle of the first frame, 3 cycles late
  early_edge    one edge, in the middle of the first frame, 3 cycles early
  drift         every bit lasts 161 cycles instead of 160
  no_backoff    after losing arbitration it goes on sending its frame
  late_backoff  after losing arbitration it sends one more bit of its frame
  early_free    after losing it starts its next frame one bit early
  retransmit    it sends a lost frame again (automatic retransmission)
  ack_drive     it pulls the ACK slot of its own frames low
  rx_wrong      it reports every frame as sent
  rx_late       it pushes the report of a lost frame after its window
  rx_extra      it pushes one word too many at the end
  stray_pulse   it pulls the line low for one bit long after the last frame
"""
import sys

BIT = 160
T0 = 2000
SAMPLE = 112          # 70 % of the bit
POLY = 0x4599


def parse(argv):
    fault, i, opts = "good", 0, {}
    while i < len(argv):
        a = argv[i]
        if a == "--fault":
            fault = argv[i + 1]
            i += 2
            continue
        if a.startswith("-") and i + 1 < len(argv):
            opts[a.lstrip("-")] = argv[i + 1]
            i += 2
            continue
        i += 1
    return fault, opts


def read_words(path):
    out = []
    with open(path) as f:
        for line in f:
            line = line.strip()
            if line:
                out.append(int(line, 0))
    return out


def frames_from_words(words):
    """The task sheet's host interface, read back: control word (DLC in bits
    3..0, bit 7 = extended), identifier word(s), data words."""
    frames, i = [], 0
    while i < len(words):
        ctl = words[i]
        i += 1
        ext, dlc = bool(ctl & 0x80), ctl & 0xF
        if ext:
            ident = ((words[i] & 0x1FFF) << 16) | words[i + 1]
            i += 2
        else:
            ident = words[i] & 0x7FF
            i += 1
        data = []
        for _ in range((dlc + 1) // 2):
            w = words[i]
            i += 1
            data += [w >> 8, w & 0xFF]
        frames.append((ext, ident, data[:dlc]))
    return frames


def read_stimulus(path, cycles):
    pts = []
    with open(path) as f:
        for line in f:
            p = line.split()
            if len(p) == 2:
                pts.append((int(p[0]), int(p[1], 16)))
    lv, cur, k = [], 0xFF, 0
    for c in range(cycles):
        while k < len(pts) and pts[k][0] <= c:
            cur = pts[k][1]
            k += 1
        lv.append(cur & 1)
    return lv


def bits_of(v, n):
    return [int(ch) for ch in format(v, "0%db" % n)]


def crc_of(bits):
    # a 16-bit-wide formulation: shift the bit in at the top of a 15-bit
    # remainder held in bits 15..1
    r = 0
    for b in bits:
        r ^= b << 15
        r <<= 1
        if r & 0x10000:
            r ^= POLY << 1
        r &= 0xFFFF
    return r >> 1


def encode(frame, fault, first):
    """(bits to send SOF..EOF with the ACK slot recessive, arbitration
    length in sent bits, index of the ACK slot)."""
    ext, ident, data = frame
    data = list(data)
    if fault == "wrong_bit" and first and data:
        data[0] ^= 0x10
    if ext:
        arb = [0] + bits_of(ident >> 18, 11) + [1, 1] + bits_of(ident & 0x3FFFF, 18) + [0]
        ctl = [0, 0]
    else:
        arb = [0] + bits_of(ident, 11) + [0]
        ctl = [0, 0]
    body = arb + ctl + bits_of(len(data), 4)
    for b in data:
        body += bits_of(b, 8)
    crc = bits_of(crc_of(body), 15)
    if fault == "bad_crc" and first:
        crc[-1] ^= 1
    stream = body + crc
    out, last, same, arb_sent, skipped = [], -1, 0, None, False
    for n, b in enumerate(stream):
        if n == len(arb):
            arb_sent = len(out)
        out.append(b)
        same = same + 1 if b == last else 1
        last = b
        if same == 5:
            if fault == "no_stuff" and first and not skipped:
                skipped = True
                same = 0
                continue
            out.append(1 - b)
            last, same = 1 - b, 1
    ack = len(out) + 1
    return out + [1] * 10, arb_sent, ack


def main(argv):
    fault, opts = parse(argv[1:])
    cycles = int(opts.get("cycles", "100000"))
    frames = frames_from_words(read_words(opts["tx"])) if "tx" in opts else []
    stim = read_stimulus(opts["stimulus"], cycles) if "stimulus" in opts else [1] * cycles
    bit = 161 if fault == "drift" else BIT
    out = [1] * cycles
    rx = []

    def t(slot):
        return T0 + bit * slot

    def drive(slot, level):
        for c in range(t(slot), min(t(slot + 1), cycles)):
            out[c] = level

    slot, queue, first = 0, list(frames), True
    while queue:
        frame = queue.pop(0)
        sent, arb, ack = encode(frame, fault, first)
        first = False
        lost_at = None
        for k, b in enumerate(sent):
            level = b
            if fault == "ack_drive" and k == ack:
                level = 0
            drive(slot + k, level)
            if k < arb and b == 1:
                c = t(slot + k) + SAMPLE
                if c < cycles and stim[c] == 0:
                    lost_at = k
                    break
        if lost_at is None:
            rx.append((t(slot + ack), 1))
            slot += len(sent) + 3
            continue
        # lost: let go (or not, for the faults), report, find the free point
        k = lost_at
        if fault == "no_backoff":
            for m in range(k + 1, len(sent)):
                drive(slot + m, sent[m])
        elif fault == "late_backoff" and k + 1 < len(sent):
            drive(slot + k + 1, sent[k + 1])
        word_at = t(slot + k) + SAMPLE + 1
        rx.append((word_at, 1 if fault == "rx_wrong" else 0))
        s, run = slot + k + 1, 0
        need = 10 if fault == "early_free" else 11
        while run < need:
            c = t(s) + SAMPLE
            if c >= cycles:
                break
            run = run + 1 if stim[c] and out[c] else 0
            s += 1
        if fault == "rx_late":
            rx[-1] = (t(s) + 5, rx[-1][1])
        slot = s
        if fault == "retransmit":
            queue.insert(0, frame)
    if fault == "rx_extra":
        rx.append((cycles - 10, 0))
    if fault == "stray_pulse":
        drive((cycles - T0) // bit - 5, 0)
    # the edge faults: move one edge of the first frame by 3 cycles
    if fault in ("late_edge", "early_edge"):
        ch = [c for c in range(1, cycles) if out[c] != out[c - 1]]
        c = ch[len(ch) // 4]
        lv = out[c]
        if fault == "late_edge":
            for x in range(c, c + 3):
                out[x] = out[c - 1]
        else:
            for x in range(c - 3, c):
                out[x] = lv
    lines = ["pins 0 ff"]
    for c in range(1, cycles):
        if out[c] != out[c - 1]:
            lines.append("pins %d %s" % (c, "ff" if out[c] else "fe"))
    for c, w in rx:
        lines.append("rx %d %d" % (c, w))
    lines.sort(key=lambda l: int(l.split()[1]))
    sys.stdout.write("\n".join(lines) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
