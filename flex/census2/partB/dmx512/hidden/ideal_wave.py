#!/usr/bin/env python3
"""An ideal DMX512 transmitter, as a waveform: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_wave.py [--fault NAME] run ANY.s -tx FILE -cycles N [ignored ...]

and prints P0's changes in the simulator's format ("pins CYCLE XX"),
starting high at cycle 0 as a push-pull pin does after reset. The words it
takes are the task sheet's: one word per byte, the start code first, bit 8
set on the last byte of a packet. It reads them back into packets in its
own way (packets_of below, written apart from accept.py's tx_words) and
exits with an error, which the judge counts as a failure, if the stream is
not what the sheet says.

It is written apart from accept.py on purpose, and works differently: it
walks the bits of each slot and toggles the line whenever the next bit's
level differs from the line's, where accept.py lists the bit levels and
finds where neighbours differ.

--fault breaks the waveform in one named way (FAULTS below), to show that
the judge fails what it should. Some names are not faults but waveforms at
the very edge of what the task sheet allows, which must still pass."""
import sys

BIT = 200          # cycles a bit at 50 MHz and 250 kbit/s
LAST = 1 << 8      # task sheet: this bit is 1 on the last byte of a packet

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":       (True,  "ideal: first BREAK at cycle 1000, BREAK 176 us, MAB 16 us, MTBF 10 cycles, "
                          "MBB 10 cycles or padded to BREAK to BREAK of exactly 1204 us"),
    "jitter4":    (True,  "every edge inside a slot 4 cycles late or early, alternately (the limit)"),
    "mtbf4":      (True,  "MTBF of exactly 4 cycles (the shortest allowed)"),
    "mtbf5000":   (True,  "MTBF of exactly 5000 cycles (the limit)"),
    "break4600":  (True,  "BREAK of exactly 4600 cycles (the shortest allowed)"),
    "break50000": (True,  "BREAK of exactly 50000 cycles (the limit)"),
    "mab600":     (True,  "MAB of exactly 600 cycles (the shortest allowed)"),
    "mab50000":   (True,  "MAB of exactly 50000 cycles (the limit)"),
    "mbb4":       (True,  "MBB of exactly 4 cycles, short packets padded in the MAB instead"),
    "mbb100000":  (True,  "MBB of exactly 100000 cycles (the limit)"),
    "start50000": (True,  "first BREAK at cycle 50000 (the limit)"),
    "flipbit":    (False, "one data bit of the last packet inverted"),
    "msbfirst":   (False, "bytes sent most significant bit first"),
    "inverted":   (False, "the whole line inverted: idle low, BREAK high"),
    "onestop":    (False, "one stop bit: the next slot starts 2000 cycles after the last"),
    "nostart":    (False, "the start code is not sent"),
    "late5":      (False, "one edge inside a slot 5 cycles late"),
    "early5":     (False, "one edge inside a slot 5 cycles early"),
    "slow201":    (False, "bits of 201 cycles: the error adds up along a slot"),
    "fast196":    (False, "bits of 196 cycles (2 percent fast)"),
    "mtbf3":      (False, "MTBF of 3 cycles"),
    "mtbf0":      (False, "MTBF of 0 (E1.11 allows it; this sheet does not, for the decoder)"),
    "mbb3":       (False, "MBB of 3 cycles, short packets padded in the MAB"),
    "mtbf5001":   (False, "MTBF of 5001 cycles"),
    "break4599":  (False, "BREAK of 4599 cycles"),
    "break50001": (False, "BREAK of 50001 cycles"),
    "break80us":  (False, "BREAK of 80 us (4000 cycles), shorter than the decoder's 88"),
    "mab599":     (False, "MAB of 599 cycles"),
    "mab50001":   (False, "MAB of 50001 cycles"),
    "mbb100001":  (False, "MBB of 100001 cycles"),
    "b2b60199":   (False, "BREAK to BREAK of 60199 cycles"),
    "start50001": (False, "first BREAK at cycle 50001"),
    "glitch":     (False, "a one-cycle low pulse in the MBB or after the last packet"),
    "tail":       (False, "a 1000-cycle low pulse 10000 cycles after the last packet"),
    "dropslot":   (False, "the last slot of the last packet is not sent"),
    "extraslot":  (False, "the last slot of the last packet is sent twice"),
    "droppkt":    (False, "the last packet is not sent"),
    "extrapkt":   (False, "the last packet is sent twice"),
}


def slot_levels(byte, fault):
    data = [(byte >> k) & 1 for k in (range(7, -1, -1) if fault == "msbfirst" else range(8))]
    return [0] + data + [1, 1]


def toggles(packets, fault="none"):
    """The cycles at which P0 changes level (starting high)."""
    bit = {"slow201": 201, "fast196": 196}.get(fault, BIT)
    step = {"onestop": 2000}.get(fault, 11 * bit)
    mtbf = {"mtbf5000": 5000, "mtbf5001": 5001, "mtbf4": 4, "mtbf3": 3, "mtbf0": 0}.get(fault, 10)
    mbb = {"mbb4": 4, "mbb3": 3}.get(fault, 10)
    brk = {"break4600": 4600, "break50000": 50000, "break4599": 4599, "break50001": 50001,
           "break80us": 4000}.get(fault, 8800)
    mab = {"mab600": 600, "mab50000": 50000, "mab599": 599, "mab50001": 50001}.get(fault, 800)
    first = {"start50000": 50000, "start50001": 50001}.get(fault, 1000)
    packets = [list(p) for p in packets]
    if fault == "flipbit":
        packets[-1][-1] ^= 0x10
    if fault == "nostart":
        packets = [p[1:] for p in packets]
    if fault == "dropslot":
        packets[-1] = packets[-1][:-1]
    if fault == "extraslot":
        packets[-1] = packets[-1] + packets[-1][-1:]
    if fault == "droppkt":
        packets = packets[:-1]
    if fault == "extrapkt":
        packets = packets + [packets[-1]]
    out = []
    t = first
    marked = False
    for index, packet in enumerate(packets):
        b = t
        this_mab = mab
        if fault in ("mbb4", "mbb3"):
            # pad in the MAB so that the BREAK just after the stop bits is
            # still 60200 cycles after this one
            length = brk + mab + len(packet) * (step + mtbf) - mtbf + mbb
            if length < 60200:
                this_mab += 60200 - length
        out += [b, b + brk]
        s = b + brk + this_mab
        for j, byte in enumerate(packet):
            high = True
            mine = []
            for k, lv in enumerate(slot_levels(byte, fault)):
                if lv != high:
                    mine.append(s + k * bit)
                    high = lv
            if fault == "jitter4":
                mine = mine[:1] + [c + (4 if n % 2 else -4) for n, c in enumerate(mine[1:])]
            if fault in ("late5", "early5") and not marked and len(mine) > 2:
                marked = True
                mine[2] += 5 if fault == "late5" else -5
            out += mine
            last = s
            s += step + mtbf
        end = last + step
        if fault in ("mbb4", "mbb3"):
            nxt = end + mbb
        elif fault == "mbb100000":
            nxt = max(end + 100000, b + 60200)
        elif fault == "mbb100001":
            nxt = max(end + 100001, b + 60200)
        elif fault == "b2b60199":
            nxt = max(end + mbb, b + 60199)
        else:
            nxt = max(end + mbb, b + 60200)
        if fault == "glitch" and index == 0:
            g = end + (nxt - end) // 2 if nxt - end > 10 else end + 1000
            out += [g, g + 1]
        t = nxt
    if fault == "tail":
        out += [t + 10000, t + 11000]
    return sorted(out)


def pins_text(packets, cycles, fault="none"):
    """What pe_sim would print: P0 high at cycle 0, then every change."""
    lines = ["pins 0 ff"]
    if fault == "inverted":
        cs = [1] + [c + 1 for c in toggles(packets)]   # idle low from cycle 1
    else:
        cs = toggles(packets, fault)
    level = 1
    for c in cs:
        level ^= 1
        if c < cycles:
            lines.append("pins %d %02x" % (c, 0xFE | level))
    return "\n".join(lines) + "\n"


def packets_of(words):
    """The packets a word stream asks for, by the task sheet's rules."""
    out, cur = [], []
    for w in words:
        if w >> 9:
            raise ValueError("word 0x%04x has a bit above bit 8 set" % w)
        cur.append(w % 256)
        if w & LAST:
            out.append(cur)
            cur = []
    if cur:
        raise ValueError("the last word does not end a packet")
    if not out:
        raise ValueError("no words")
    return out


def main(argv):
    fault = "none"
    if argv[:1] == ["--fault"]:
        fault, argv = argv[1], argv[2:]
    if fault not in FAULTS or argv[:1] != ["run"] or "-tx" not in argv or "-cycles" not in argv:
        sys.stderr.write(__doc__)
        return 2
    with open(argv[argv.index("-tx") + 1]) as f:
        words = [int(line, 0) for line in f if line.strip()]
    cycles = int(argv[argv.index("-cycles") + 1])
    try:
        packets = packets_of(words)
    except ValueError as e:
        sys.stderr.write("ideal_wave: the TX words are not the task sheet's: %s\n" % e)
        return 3
    sys.stdout.write(pins_text(packets, cycles, fault))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
