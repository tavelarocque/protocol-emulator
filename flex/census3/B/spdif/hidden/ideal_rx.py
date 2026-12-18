#!/usr/bin/env python3
"""An ideal S/PDIF receiver, as a list of "rx" lines: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_rx.py [--fault NAME] run ANY.s -stimulus FILE -cycles N [ignored ...]

reads the stimulus (the levels of P0 over time, "CYCLE HEX" per line) and
prints what a correct receiver would push, in the simulator's format
("rx CYCLE WORD", the word in decimal), by the task sheet's rules. It works
from the waveform's edges alone, in its own way: it never sees the samples
or flags the judge put in, so the ideal result passes only if the judge's
stimulus, the judge's expected words, this reading of the task sheet and
sigrok agree.

--fault breaks the result in one named way (FAULTS below), to show that the
judge fails what it should. A few names are not faults but results at the
very edge of what the task sheet allows, which must still pass."""
import sys

UI = 50_000_000 / (48_000 * 128)     # cycles a time slot, nominal
DEADLINE = 600

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":       (True,  "ideal: both words 3 cycles after the edge that ends the subframe"),
    "earliest":   (True,  "word 1 at the subframe's first edge, word 2 at its end edge (earliest allowed)"),
    "deadline":   (True,  "both words 600 cycles after the subframe's end edge (the latest allowed)"),
    "late601":    (False, "the last word 601 cycles after its subframe's end edge"),
    "flipbit":    (False, "one bit of one sample inverted"),
    "msbfirst":   (False, "every sample's 24 bits taken in the opposite order"),
    "noparity":   (False, "the parity-error flag never set"),
    "rawparity":  (False, "bit 11 carries the parity bit as received, not whether it is wrong"),
    "noblock":    (False, "the B flag set only on the first B preamble"),
    "nosub2":     (False, "bit 12 never set"),
    "nou":        (False, "the U bit left out"),
    "prefix":     (False, "the subframes before the first B reported too"),
    "short10":    (False, "a pulse of 10 cycles or more counted as two slots"),
    "long25":     (False, "a pulse counted as three slots only from 25 cycles"),
    "nolast":     (False, "the last subframe not reported (waits for a preamble that never comes)"),
    "dropword":   (False, "the last word not pushed"),
    "extraword":  (False, "one word too many, after the last"),
    "dupword":    (False, "one word pushed twice"),
    "swap":       (False, "two neighbouring words pushed in the wrong order"),
    "thread1":    (False, "every word right, and one word pushed by thread 1 as well"),
}

PATTERNS = {(1, 1, 3): "B", (3, 1, 1): "M", (2, 1, 2): "W"}


def edges(stimulus, cycles):
    """[(cycle, level)] of P0: the level at cycle 0, then each change."""
    out = []
    for line in stimulus:
        part = line.split()
        if len(part) != 2 or line.startswith("#"):
            continue
        c, level = int(part[0]), int(part[1], 16) & 1
        if c < cycles and (not out or out[-1][1] != level):
            out.append((c, level))
    return out


def slots_of(width, fault):
    if fault == "short10":
        return 1 if width < 10 else (2 if width < 20 else 3)
    if fault == "long25":
        return 1 if width < 12 else (2 if width < 25 else 3)
    return max(1, min(3, int(width / UI + 0.5)))


def subframes(changes, fault):
    """[(preamble, 28 bits, first edge, end edge)] of every whole subframe."""
    times = [c for c, _ in changes[1:]]           # the first pulse is cut by the run's start
    pulses = [(times[i], times[i + 1], slots_of(times[i + 1] - times[i], fault))
              for i in range(len(times) - 1)]
    out, i = [], 0
    while i < len(pulses):
        if pulses[i][2] != 3 or i + 3 >= len(pulses):
            i += 1
            continue
        kind = PATTERNS.get(tuple(p[2] for p in pulses[i + 1:i + 4]))
        if kind is None:
            i += 1
            continue
        j, bits = i + 4, []
        while len(bits) < 28 and j < len(pulses):
            n = pulses[j][2]
            if n == 2:
                bits.append(0)
                j += 1
            elif n == 1 and j + 1 < len(pulses) and pulses[j + 1][2] == 1:
                bits.append(1)
                j += 2
            else:
                break
        if len(bits) == 28:
            out.append((kind, bits, pulses[i][0], pulses[j - 1][1]))
            i = j
        else:
            i += 1
    return out


def receive(changes, fault):
    """[(cycle, word, thread)] a correct receiver pushes, then the fault applied."""
    subs = subframes(changes, fault)
    if fault != "prefix":
        first_b = next((k for k, s in enumerate(subs) if s[0] == "B"), len(subs))
        subs = subs[first_b:]
    if fault == "nolast":
        subs = subs[:-1]
    out, seen_b = [], False
    for kind, bits, first, end in subs:
        data = bits[:24][::-1] if fault == "msbfirst" else bits[:24]
        sample = sum(b << k for k, b in enumerate(data))
        v, u, c, p = bits[24:28]
        bad = sum(bits) % 2
        if fault == "nou":
            u = 0
        flag = bad
        if fault == "noparity":
            flag = 0
        if fault == "rawparity":
            flag = p
        block = kind == "B" and not (fault == "noblock" and seen_b)
        seen_b = seen_b or kind == "B"
        w1 = sample & 0xFFFF
        w2 = (sample >> 16) | v << 8 | u << 9 | c << 10 | flag << 11
        w2 |= (0x1000 if kind == "W" and fault != "nosub2" else 0) | (0x2000 if block else 0)
        if fault == "earliest":
            t1, t2 = first, end
        elif fault == "deadline":
            t1 = t2 = end + DEADLINE
        else:
            t1 = t2 = end + 3
        out += [[t1, w1, end, 0], [t2, w2, end, 0]]
    if not out:
        return []
    if fault == "late601":
        out[-1][0] = out[-1][2] + DEADLINE + 1
    if fault == "flipbit":
        out[-4][1] ^= 0x0040
    if fault == "dropword":
        out = out[:-1]
    if fault == "extraword":
        out.append([out[-1][0] + 100, 0, None, 0])
    if fault == "dupword":
        k = len(out) // 2
        out.insert(k + 1, [out[k][0], out[k][1], out[k][2], 0])
    if fault == "swap":
        k = next((k for k in range(len(out) - 1) if out[k][1] != out[k + 1][1]), None)
        if k is not None:
            out[k][1], out[k + 1][1] = out[k + 1][1], out[k][1]
    if fault == "thread1":
        out.append([out[0][0], out[0][1], None, 1])
    return [(c, w, t) for c, w, _, t in out]


def main(argv):
    fault = "none"
    if argv[:1] == ["--fault"]:
        fault, argv = argv[1], argv[2:]
    if fault not in FAULTS or argv[:1] != ["run"] or "-stimulus" not in argv or "-cycles" not in argv:
        sys.stderr.write(__doc__)
        return 2
    with open(argv[argv.index("-stimulus") + 1]) as f:
        stimulus = f.read().splitlines()
    cycles = int(argv[argv.index("-cycles") + 1])
    lines = ["pins 0 ff"]
    lines += ["%s %d %d" % ("rx1" if t else "rx", c, w)
              for c, w, t in sorted(receive(edges(stimulus, cycles), fault), key=lambda x: x[0])
              if c < cycles]
    sys.stdout.write("\n".join(lines) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
