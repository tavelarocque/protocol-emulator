#!/usr/bin/env python3
"""An ideal SIRC receiver, as a list of "rx" lines: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_rx.py [--fault NAME] run ANY.s -stimulus FILE -cycles N [ignored ...]

reads the stimulus (the levels of P0 over time, "CYCLE HEX" per line) and
prints what a correct receiver would push, in the simulator's format
("rx CYCLE WORD", the word in decimal), by the task sheet's rules. It works
from the waveform's edges alone, in its own way: it never sees the frames
the judge put in, so the ideal result passes only if the judge's stimulus,
the judge's expected words, this reading of the task sheet and sigrok agree.

--fault breaks the result in one named way (FAULTS below), to show that the
judge fails what it should. A few names are not faults but results at the
very edge of what the task sheet allows, which must still pass."""
import sys

# The receiver's own thresholds, in cycles (1 us), taken midway between the
# sheet's ranges: a start burst is 2060 to 2740, a 1 980 to 1420, a 0 and a
# space 440 to 760, and the silence after a frame at least 5800.
START_MIN = 1700
ONE_MIN = 870
END_SPACE = 1000         # high this long after a burst: the frame is over

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":       (True,  "ideal: both words 1000 cycles after the frame's last rise, when a receiver can know it ended"),
    "atfall":     (True,  "both words at the frame's first fall (the earliest allowed)"),
    "atrise":     (True,  "both words at the frame's last rise, the first moment a 20-bit frame is whole"),
    "deadline":   (True,  "both words 4000 cycles after the frame's last rise (the latest allowed)"),
    "early":      (False, "one frame's words 1 cycle before its first fall"),
    "late":       (False, "one word 4001 cycles after its frame's last rise"),
    "flipbit":    (False, "one bit of one frame inverted"),
    "one1000":    (False, "a burst read as a 1 only from 1000 cycles (1 bits of 980 to 999 read as 0)"),
    "one740":     (False, "a burst read as a 1 from 740 cycles (0 bits of 740 to 760 read as 1)"),
    "end700":     (False, "a frame taken as over after 700 cycles high (spaces of 700 to 760 end it)"),
    "start2100":  (False, "a start burst only from 2100 cycles (starts of 2060 to 2099 missed)"),
    "split15":    (False, "a 15-bit frame split like a 20-bit one: 5 address bits, the rest as extended"),
    "nocount":    (False, "the bit count left out of the first word"),
    "dedupe":     (False, "a repeat (the same content as the frame before) not reported"),
    "dropword":   (False, "the last word not pushed"),
    "extraword":  (False, "one word too many, after the last"),
    "swap":       (False, "the two words of one frame in the wrong order"),
    "thread1":    (False, "the words pushed by thread 1 (rx1) instead of thread 0"),
}


def edges(stimulus, cycles):
    """[(cycle, level)] of P0: each change, from cycle 0's level on."""
    out = []
    for line in stimulus:
        part = line.split()
        if len(part) != 2 or line.startswith("#"):
            continue
        c, level = int(part[0]), int(part[1], 16) & 1
        if c < cycles and (not out or out[-1][1] != level):
            out.append((c, level))
    return out


def bursts(changes):
    """[(fall, rise)] of every low pulse."""
    out, fall = [], None
    for c, level in changes:
        if level == 0:
            fall = c
        elif fall is not None:
            out.append((fall, c))
            fall = None
    return out


def frames(pulses, fault):
    """[(bits, last rise, first fall)] of every frame, from the bursts alone."""
    start = 2100 if fault == "start2100" else START_MIN
    one = {"one1000": 1000, "one740": 740}.get(fault, ONE_MIN)
    gap = 700 if fault == "end700" else END_SPACE
    out, bits, last, first = [], None, None, None
    for fall, rise in pulses:
        if bits is not None and fall - last > gap:
            out.append((bits, last, first))
            bits = None
        width = rise - fall
        if width >= start:
            bits, first = [], fall
        elif bits is not None:
            bits.append(1 if width >= one else 0)
        last = rise
    if bits is not None:
        out.append((bits, last, first))
    return out


def words(bits, fault):
    """The two words of one frame, or None if it is not 12, 15 or 20 bits."""
    n = len(bits)
    if n not in (12, 15, 20):
        return None
    val = sum(b << k for k, b in enumerate(bits))
    command = val & 0x7F
    if n == 15 and fault != "split15":
        address, extended = (val >> 7) & 0xFF, 0
    else:
        address, extended = (val >> 7) & 0x1F, val >> 12
    first = command if fault == "nocount" else (n << 8) | command
    return [first, (extended << 8) | address]


def receive(changes, fault):
    """[(cycle, word)] a correct receiver pushes, then the fault applied."""
    found = frames(bursts(changes), fault)
    if fault == "flipbit" and found:
        k = len(found) // 2
        bits = list(found[k][0])
        bits[len(bits) // 2] ^= 1
        found[k] = (bits,) + found[k][1:]
    out, before = [], None
    for k, (bits, rise, fall) in enumerate(found):
        w = words(bits, fault)
        if w is None:
            continue
        if fault == "dedupe" and w == before:
            continue
        before = w
        if fault == "swap" and k == len(found) - 1:
            w = w[::-1]
        at = {"atrise": 0, "deadline": 4000}.get(fault, END_SPACE)
        if fault == "atfall" or (fault == "early" and k == len(found) // 2):
            at = fall - rise - (fault == "early")
        second = at if fault in ("atrise", "deadline", "atfall", "early") else at + 1
        if fault == "late" and k == len(found) // 2:
            second = 4001
        out += [(rise + at, w[0]), (rise + second, w[1])]
    if fault == "dropword" and out:
        out = out[:-1]
    if fault == "extraword" and out:
        out.append((out[-1][0] + 1, 0))
    return sorted(out, key=lambda x: x[0])


def main(argv):
    fault = "none"
    if len(argv) > 2 and argv[1] == "--fault":
        fault = argv[2]
        argv = argv[:1] + argv[3:]
    if fault not in FAULTS:
        print("unknown fault %r" % fault, file=sys.stderr)
        return 2
    stimulus, cycles = None, 100_000
    for i, a in enumerate(argv):
        if a == "-stimulus":
            stimulus = argv[i + 1]
        elif a == "-cycles":
            cycles = int(argv[i + 1])
    if stimulus is None:
        print("ideal_rx: no -stimulus given", file=sys.stderr)
        return 2
    with open(stimulus) as f:
        changes = edges(f, cycles)
    print("pins 0 ff")
    tag = "rx1" if fault == "thread1" else "rx"
    for cycle, word in receive(changes, fault):
        if cycle < cycles:
            print("%s %d %d" % (tag, cycle, word))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
