#!/usr/bin/env python3
"""An ideal TDM audio receiver, as a list of "rx" lines: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_rx.py [--fault NAME] run ANY.s -tx FILE -stimulus FILE -cycles N [ignored ...]

reads the host's one TX word (the slot count N) and the stimulus (P0 BCLK,
P1 FS, P2 DATA over time, "CYCLE HEX" per line) and prints what a correct
receiver would push, in the simulator's format ("rx CYCLE WORD", the word
in decimal), by the task sheet's rules. It works from the waveform alone,
in its own way: it never sees the values, the frame length or the timing
the judge chose, so the ideal result passes only if the judge's stimulus,
the judge's expected words, this reading of the task sheet and sigrok all
agree.

--fault breaks the result in one named way (FAULTS below), to show that the
judge fails what it should. A few names are not faults but results at the
edge of what the task sheet allows, which must still pass."""
import math
import sys

BITS = 16

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":        (True,  "ideal: each word pushed 3 cycles after the rising edge of its last bit"),
    "atedge":      (True,  "each word pushed at the rising edge of its last bit (the earliest allowed)"),
    "deadline":    (True,  "each word pushed 16 bit periods after that edge, less 1 cycle at most (the latest allowed)"),
    "late":        (False, "one word pushed 1 cycle past 16 bit periods after that edge"),
    "flipbit":     (False, "one bit of one word inverted"),
    "fallingedge": (False, "DATA read as BCLK falls instead of as it rises"),
    "nodelay":     (False, "slot 1 starting at the bit in which FS rises (no one-bit delay)"),
    "lsbfirst":    (False, "each slot's bits taken least significant first"),
    "fslevel":     (False, "a frame started by FS high, not by its rise, once N slots are in"),
    "allslots":    (False, "every slot of the frame reported, not only the first N"),
    "leadin":      (False, "the bits before FS's first rise reported as slots too"),
    "partial":     (False, "a slot the stream stops part way through reported with the bits it got"),
    "dropword":    (False, "the last word not pushed"),
    "extraword":   (False, "one word too many, after the last"),
    "dupword":     (False, "one word pushed twice"),
    "swap":        (False, "two neighbouring words pushed in the wrong order"),
}


def levels(stimulus, cycles):
    """[(cycle, byte)] of the stimulus, in order."""
    out = []
    for line in stimulus:
        part = line.split()
        if len(part) != 2 or line.startswith("#"):
            continue
        c, byte = int(part[0]), int(part[1], 16)
        if c < cycles:
            out.append((c, byte))
    return out


def receive(changes, n, fault):
    """[(cycle, word)] a correct receiver pushes, then the fault applied."""
    # The level of FS and DATA at each rising (or, for one fault, falling) edge of BCLK.
    edges, falls, last = [], [], None
    for c, byte in changes:
        clk = byte & 1
        if last is not None and clk != last:
            (edges if clk else falls).append((c, (byte >> 1) & 1, (byte >> 2) & 1))
        last = clk
    rises = [c for c, _, _ in edges]
    period = (rises[-1] - rises[0]) / (len(rises) - 1) if len(rises) > 1 else 0
    if fault == "fallingedge":
        # Read DATA at the falling edge that follows each rising edge.
        later, j = [], 0
        for c, fs, d in edges:
            while j < len(falls) and falls[j][0] <= c:
                j += 1
            later.append((c, fs, falls[j][2] if j < len(falls) else d))
        edges = later
    out = []                 # [cycle, word, edge]
    prev_fs = None
    in_frame = fault == "leadin"     # the fault: the run's start taken as a frame's
    slot = bits = word = 0
    for c, fs, d in edges:
        rose = prev_fs == 0 and fs == 1
        prev_fs = fs
        if fault == "nodelay" and rose:
            in_frame, slot, bits, word = True, 0, 0, 0
        if in_frame:
            word = (word << 1 | d) if fault != "lsbfirst" else (word | d << bits)
            bits += 1
            if bits == BITS:
                slot += 1
                if slot <= n or fault == "allslots":
                    out.append([c + 3, word, c])
                bits, word = 0, 0
        start = rose and fault != "nodelay"
        if fault == "fslevel" and fs == 1 and in_frame and slot >= n:
            start = True
        if start:
            in_frame, slot, bits, word = True, 0, 0, 0
    if fault == "partial" and in_frame and 0 < bits and slot < n:
        out.append([edges[-1][0] + 3, word << (BITS - bits), edges[-1][0]])
    if not out:
        return []
    k = len(out) // 2
    if fault == "atedge":
        for w in out:
            w[0] = w[2]
    if fault == "deadline":
        for w in out:
            w[0] = w[2] + int(math.floor(BITS * period - 0.1))
    if fault == "late":
        out[k][0] = out[k][2] + int(math.ceil(BITS * period + 0.1))
    if fault == "flipbit":
        out[k][1] ^= 1 << 9
    if fault == "dropword":
        out = out[:-1]
    if fault == "extraword":
        out.append([out[-1][0] + 1, 0x2468, None])
    if fault == "dupword":
        out.insert(k + 1, [out[k][0] + 1, out[k][1], out[k][2]])
    if fault == "swap":
        j = next((j for j in range(len(out) - 1) if out[j][1] != out[j + 1][1]), None)
        if j is not None:
            out[j][1], out[j + 1][1] = out[j + 1][1], out[j][1]
    return [(c, w) for c, w, _ in out]


def main(argv):
    fault = "none"
    if argv[:1] == ["--fault"]:
        fault, argv = argv[1], argv[2:]
    if (fault not in FAULTS or argv[:1] != ["run"] or "-stimulus" not in argv
            or "-cycles" not in argv or "-tx" not in argv):
        sys.stderr.write(__doc__)
        return 2
    with open(argv[argv.index("-stimulus") + 1]) as f:
        stimulus = f.read().splitlines()
    with open(argv[argv.index("-tx") + 1]) as f:
        n = int(f.read().split()[0], 0) & 0xF
    cycles = int(argv[argv.index("-cycles") + 1])
    lines = ["pins 0 ff"]
    lines += ["rx %d %d" % (c, w) for c, w in sorted(receive(levels(stimulus, cycles), n, fault),
                                                     key=lambda x: x[0]) if c < cycles]
    sys.stdout.write("\n".join(lines) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
