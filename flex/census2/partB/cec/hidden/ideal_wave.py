#!/usr/bin/env python3
"""An ideal CEC initiator, as a waveform and a list of rx words: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_wave.py [--fault NAME] run ANY.s -tx FILE -stimulus FILE -cycles N [ignored ...]

and prints, in the simulator's format, the chip's outputs ("pins CYCLE XX",
the CEC line on P0, the other bits 1) and the words it pushes ("rx CYCLE
WORD", decimal). It reads the task sheet's TX words in its own way (a block
count, then that many blocks) and does not see the test's messages: it
learns each block's acknowledgement from the stimulus file, by reading the
line's level 1.05 ms after its own fall of the ACK bit, as the chip would
read P0, and decides from that and the header whether to go on.

It is written apart from accept.py and builds the waveform differently:
accept.py works from a schedule of places; this walks the words with a
time cursor, sending bit after bit, and appends edges as it goes.

--fault changes the waveform in one named way (FAULTS below), to show that
the judge fails what it should. Some names are not faults but waveforms at
the very edge of what the task sheet allows, which must still pass."""
import sys

MS = 10_000

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":       (True,  "ideal: every edge on its place, rx word pushed 1.05 ms into each ACK bit"),
    "late200":    (True,  "every edge 200 cycles late (the limit)"),
    "early200":   (True,  "every edge 200 cycles early (the limit)"),
    "jitter200":  (True,  "falls 200 cycles late and rises 200 early, alternately the other way round"),
    "pushlate":   (True,  "every rx word pushed at the very end of the run"),
    "flipbit":    (False, "the last information bit of the first block inverted"),
    "lsbfirst":   (False, "blocks sent least significant bit first"),
    "late201":    (False, "the third bit of the first block (fall and rise) 201 cycles late"),
    "drift":      (False, "bit period 24,001 cycles: the error adds up"),
    "startshort": (False, "start bit low 3.6 ms (inside the decoder's 3.5 to 3.9 ms, outside the sheet's +-20 us)"),
    "zero14":     (False, "a logical 0 low 1.4 ms (inside the decoder's window, outside the sheet's)"),
    "noeom":      (False, "EOM never set"),
    "eomall":     (False, "EOM set in every block"),
    "ackzero":    (False, "the initiator sends its ACK bits as 0 (low 1.5 ms itself)"),
    "nostop":     (False, "goes on sending after a block that failed"),
    "directbc":   (False, "reads a broadcast's acknowledgement as a directed one's (line low = accepted)"),
    "rxraw":      (False, "pushes the line's level in the ACK bit instead of accepted/failed"),
    "rxmissing":  (False, "the last rx word is not pushed"),
    "rxextra":    (False, "one extra rx word, 1, after the last"),
    "gap6":       (False, "signal free time of 6 bit periods between messages, not 7"),
    "firstearly": (False, "the first start bit falls at 14 ms, not 15"),
    "glitch":     (False, "a pulse of 1 cycle on P0 just after the last message"),
    "nodiscard":  (False, "after a failed block, reads the message's remaining blocks as the next message"),
    "pp_high":    (False, "drives P0 high for 1 cycle in the middle of each ACK bit (seen as an extra pair of edges)"),
}


def read_words(path):
    with open(path) as f:
        return [int(t, 0) for t in f.read().split()]


def read_stimulus(path):
    """[(cycle, levels)] sorted."""
    out = []
    with open(path) as f:
        for line in f:
            p = line.split()
            if len(p) == 2:
                out.append((int(p[0]), int(p[1], 16)))
    return out


def level_at(stim, c):
    v = 0xFF
    for t, lv in stim:
        if t > c:
            break
        v = lv
    return v & 1


def main(argv):
    fault = "none"
    if len(argv) > 2 and argv[1] == "--fault":
        fault = argv[2]
        argv = [argv[0]] + argv[3:]
    if fault not in FAULTS:
        sys.exit("unknown fault " + fault)
    opts = {}
    i = 3
    while i < len(argv):
        if argv[i].startswith("-") and i + 1 < len(argv):
            opts[argv[i].lstrip("-")] = argv[i + 1]
            i += 2
        else:
            i += 1
    words = read_words(opts["tx"])
    stim = read_stimulus(opts["stimulus"])
    cycles = int(opts["cycles"])

    bit = 24_001 if fault == "drift" else 24_000
    zero = 14_000 if fault == "zero14" else 15_000
    start_low = 36_000 if fault == "startshort" else 37_000
    gap = (6 if fault == "gap6" else 7) * 24_000

    edges = []   # (cycle, level) of P0, before offsets
    rx = []      # (cycle, word)
    t = 140_000 if fault == "firstearly" else 150_000
    nbit = [0]   # count of bits sent, for faults on a given bit

    def send_bit(v, tag):
        lo = zero if v == 0 else 6_000
        edges.append([t0[0], 0, tag])
        edges.append([t0[0] + lo, 1, tag])
        if fault == "pp_high" and tag == "ack":
            edges.insert(-1, [t0[0] + 3_000, 1, tag])
            edges.insert(-1, [t0[0] + 3_001, 0, tag])
        t0[0] += bit
        nbit[0] += 1

    t0 = [t]
    w = 0
    first_block = True
    while w < len(words):
        n = words[w]
        w += 1
        blocks = words[w:w + n]
        w += n
        if len(blocks) != n or not 1 <= n <= 16 or any(not 0 <= b <= 255 for b in blocks):
            sys.exit("the TX words are not what the task sheet says")
        edges.append([t0[0], 0, "start"])
        edges.append([t0[0] + start_low, 1, "start"])
        t0[0] += 45_000
        broadcast = (blocks[0] & 0x0F) == 0x0F
        b = 0
        while b < n:
            byte = blocks[b]
            order = range(8) if fault == "lsbfirst" else range(7, -1, -1)
            for k, i in enumerate(order):
                v = (byte >> i) & 1
                if fault == "flipbit" and first_block and k == 7:
                    v ^= 1
                tag = "late" if (fault == "late201" and first_block and k == 2) else "data"
                send_bit(v, tag)
            eom = int(b == n - 1)
            if fault == "noeom":
                eom = 0
            if fault == "eomall":
                eom = 1
            send_bit(eom, "eom")
            ack_fall = t0[0]
            send_bit(0 if fault == "ackzero" else 1, "ack")
            line = level_at(stim, ack_fall + 10_500)
            if fault == "ackzero":
                line = 0 if line == 0 else 1
            ok = (line == 1) if (broadcast and fault != "directbc") else (line == 0)
            word = line if fault == "rxraw" else int(ok)
            rx.append((ack_fall + 10_500, word))
            first_block = False
            b += 1
            if not ok and fault != "nostop":
                break
        if b < n and fault == "nodiscard":
            # the rest of the message is taken as a new message's words
            w -= n - b
        t0[0] += gap
    if fault == "glitch" and edges:
        g = edges[-1][0] + 1_000
        edges += [[g, 0, "glitch"], [g + 1, 1, "glitch"]]

    # timing offsets
    out = []
    for k, (c, v, tag) in enumerate(edges):
        if fault == "late200":
            c += 200
        elif fault == "early200":
            c -= 200
        elif fault == "jitter200":
            c += 200 if (v == 0) == (k % 4 < 2) else -200
        elif tag == "late":
            c += 201
        out.append((c, v))
    if fault == "rxmissing" and rx:
        rx.pop()
    if fault == "rxextra":
        rx.append((cycles - 1, 1))
    if fault == "pushlate":
        rx = [(cycles - 1, v) for _, v in rx]

    lines = ["pins 0 ff"]
    # sorted by cycle, keeping the order of words pushed in the same cycle
    events = [(c, 0, k, "pins %d %02x" % (c, 0xFE | v)) for k, (c, v) in enumerate(out) if c < cycles]
    events += [(c, 1, k, "rx %d %d" % (c, v)) for k, (c, v) in enumerate(rx) if c < cycles]
    for _, _, _, text in sorted(events):
        lines.append(text)
    print("\n".join(lines))


if __name__ == "__main__":
    main(sys.argv)
