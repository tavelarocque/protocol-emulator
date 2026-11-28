#!/usr/bin/env python3
"""An ideal ARINC 429 transmitter, as a waveform: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_wave.py [--fault NAME] run ANY.s -tx FILE -cycles N [ignored ...]

and prints the changes of P0 (HI) and P1 (LO) in the simulator's format
("pins CYCLE XX"), starting with every output bit high at cycle 0 as the
chip's output register does after reset. The words it takes are the task
sheet's: two per ARINC 429 word. It reads them back into words in its own
way (words_of below, written apart from accept.py's tx_words) and exits
with an error, which the judge counts as a failure, if the stream is not
what the sheet says (an odd number of words, or bit 15 of a second word
set).

It is written apart from accept.py on purpose, and works differently: it
packs each word into the standard's 32-bit layout (bit n of the word at
position n - 1, the label turned round so that its most significant bit is
at position 0) and sends positions 0 to 31, the parity computed with XOR
over the packed word, where accept.py lists the fields' bits and counts
ones. If the two disagree, the self-test fails.

--fault breaks the waveform in one named way (FAULTS below), to show that
the judge fails what it should. A few names are not faults but waveforms at
the very edge of what the task sheet allows, which must still pass."""
import sys

BIT = 100          # cycles a bit at 10 MHz and 100 kbit/s
HALF = 50

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":        (True,  "ideal: both pins low at cycle 1, first word at cycle 1000, gaps of 400 cycles"),
    "jitter2":     (True,  "every rise but the first of each word 2 cycles off, alternately late and early (the limit)"),
    "high48":      (True,  "every pulse high for 48 cycles (the limit)"),
    "high52":      (True,  "every pulse high for 52 cycles (the limit)"),
    "gap2000":     (True,  "gaps of exactly 2000 cycles (the limit)"),
    "start500":    (True,  "first word at cycle 500 (the earliest allowed)"),
    "start5000":   (True,  "first word at cycle 5000 (the limit)"),
    "low100":      (True,  "P0 low at cycle 3, P1 low only at cycle 100 (the limit)"),
    "flipbit":     (False, "one data bit of the last word inverted, parity left as it was"),
    "flipboth":    (False, "one data bit of the last word inverted and the parity made to match"),
    "labellsb":    (False, "the label sent least significant bit first"),
    "datamsb":     (False, "the data sent most significant bit first"),
    "sdiswap":     (False, "the SDI's two bits in the other order"),
    "evenparity":  (False, "even parity in place of odd"),
    "swapped":     (False, "HI and LO swapped: a 1 is a pulse on P1"),
    "nrz":         (False, "no return to NULL: each pulse held for the whole bit"),
    "high47":      (False, "every pulse high for 47 cycles"),
    "high53":      (False, "every pulse high for 53 cycles"),
    "late3":       (False, "one rise in the middle of the first word 3 cycles late"),
    "early3":      (False, "one rise in the middle of the first word 3 cycles early"),
    "slow101":     (False, "bits of 101 cycles: the error adds up along a word"),
    "gap399":      (False, "gaps of 399 cycles"),
    "gap2001":     (False, "gaps of 2001 cycles"),
    "start499":    (False, "first word at cycle 499"),
    "start5001":   (False, "first word at cycle 5001"),
    "low101":      (False, "P1 driven low only at cycle 101"),
    "bothhigh":    (False, "the other pin high for one cycle in the middle of the first pulse"),
    "glitch":      (False, "a pulse one cycle long on P0 in the NULL after the first word"),
    "tail":        (False, "a full pulse on P0 1000 cycles after the last word"),
    "bit31":       (False, "the last word's parity bit not sent (31 bits)"),
    "dropword":    (False, "the last word is not sent"),
    "extraword":   (False, "the last word is sent twice"),
    "endhigh":     (False, "P0 left high from 50 cycles after the last word to the end"),
    "rx":          (False, "a correct line, but a word pushed to the RX FIFO"),
}


def words_of(tx):
    """The ARINC 429 words a TX stream asks for, by the task sheet's rules."""
    if len(tx) % 2 or not tx:
        raise ValueError("%d TX words, not a positive even number" % len(tx))
    out = []
    for first, second in zip(tx[0::2], tx[1::2]):
        if first >> 16 or second >> 15:
            raise ValueError("bad word pair 0x%04x 0x%04x" % (first, second))
        label = first & 0xFF
        sdi = (first >> 8) & 3
        data = (first >> 10) | ((second & 0x1FFF) << 6)
        ssm = second >> 13
        out.append([label, sdi, data, ssm])
    return out


def packed(label, sdi, data, ssm, fault="none"):
    """The word in the standard's layout: bit n of the word at position n-1."""
    lab = label if fault == "labellsb" else int("{:08b}".format(label)[::-1], 2)
    if fault == "datamsb":
        data = int("{:019b}".format(data)[::-1], 2)
    if fault == "sdiswap":
        sdi = ((sdi & 1) << 1) | (sdi >> 1)
    w = lab | (sdi << 8) | (data << 10) | (ssm << 29)
    p, v = 0, w
    while v:
        p ^= v & 1
        v >>= 1
    parity = p if fault == "evenparity" else p ^ 1
    return w | (parity << 31)


def toggles(words, fault="none"):
    """[(cycle, hi, lo)]: the levels of P0 and P1 from each cycle listed on."""
    bit = 101 if fault == "slow101" else BIT
    high = {"high48": 48, "high52": 52, "high47": 47, "high53": 53, "nrz": bit}.get(fault, HALF)
    gap = {"gap2000": 2000, "gap399": 399, "gap2001": 2001}.get(fault, 400)
    t = {"start500": 500, "start5000": 5000, "start499": 499, "start5001": 5001}.get(fault, 1000)
    words = [list(w) for w in words]
    if fault in ("flipbit", "flipboth"):
        words[-1][2] ^= 1 << 9
    if fault == "dropword":
        words = words[:-1]
    if fault == "extraword":
        words = words + [words[-1]]
    events = []                                  # (cycle, pin, level)
    events.append((3 if fault == "low100" else 1, 0, 0))                    # P0 low
    events.append(({"low100": 100, "low101": 101}.get(fault, 1), 1, 0))      # P1 low
    for n, w in enumerate(words):
        word = packed(*w, fault=fault)
        if fault == "flipbit":
            # the parity of the word before the bit was flipped
            orig = list(w)
            orig[2] ^= 1 << 9
            word = (word & 0x7FFFFFFF) | (packed(*orig) & 0x80000000)
        nbits = 31 if (fault == "bit31" and n == len(words) - 1) else 32
        for k in range(nbits):
            b = (word >> k) & 1
            pin = b if fault == "swapped" else 1 - b       # a 1 on P0 (pin 0), a 0 on P1
            rise = t + bit * k
            if fault == "jitter2" and k:
                rise += 2 if k % 2 else -2
            if n == 0 and k == 16:
                rise += {"late3": 3, "early3": -3}.get(fault, 0)
            fall = rise + high
            if fault == "nrz" and k + 1 < nbits and ((word >> (k + 1)) & 1) == b:
                fall -= 1                         # merge would hide the edge; keep one cycle low
            events.append((rise, pin, 1))
            events.append((fall, pin, 0))
            if fault == "bothhigh" and n == 0 and k == 0:
                events.append((rise + 20, 1 - pin, 1))
                events.append((rise + 21, 1 - pin, 0))
        end = t + bit * 32
        if fault == "glitch" and n == 0:
            events += [(end + 200, 0, 1), (end + 201, 0, 0)]
        t = end + gap
    if fault == "tail":
        events += [(t - gap + 1000, 0, 1), (t - gap + 1050, 0, 0)]
    if fault == "endhigh":
        events.append((t - gap + 50, 0, 1))
    events.sort()
    level = [1, 1]
    out = [(0, 1, 1)]
    for cycle, pin, v in events:
        level[pin] = v
        if out[-1][0] == cycle:
            out[-1] = (cycle, level[0], level[1])
        else:
            out.append((cycle, level[0], level[1]))
    return out


def pins_text(words, cycles, fault="none"):
    """What pe_sim would print: every output bit high at cycle 0, then every
    change (the unused pins' bits stay 1, as the output register holds)."""
    lines = []
    last = None
    for cycle, hi, lo in toggles(words, fault):
        v = 0xFC | hi | (lo << 1)
        if cycle < cycles and v != last:
            lines.append("pins %d %02x" % (cycle, v))
            last = v
    if fault == "rx":
        lines.append("rx 700 5")
    return "\n".join(lines) + "\n"


def main(argv):
    fault = "none"
    if argv[:1] == ["--fault"]:
        fault, argv = argv[1], argv[2:]
    if fault not in FAULTS or argv[:1] != ["run"] or "-tx" not in argv or "-cycles" not in argv:
        sys.stderr.write(__doc__)
        return 2
    with open(argv[argv.index("-tx") + 1]) as f:
        tx = [int(line, 0) for line in f if line.strip()]
    cycles = int(argv[argv.index("-cycles") + 1])
    try:
        words = words_of(tx)
    except ValueError as e:
        sys.stderr.write("ideal_wave: the TX words are not the task sheet's: %s\n" % e)
        return 3
    sys.stdout.write(pins_text(words, cycles, fault))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
