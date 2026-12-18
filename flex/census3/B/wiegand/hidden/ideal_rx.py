#!/usr/bin/env python3
"""An ideal Wiegand receiver, as a list of "rx" lines: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_rx.py [--fault NAME] run ANY.s -stimulus FILE -cycles N [ignored ...]

reads the stimulus (the levels of DATA0 on P0 and DATA1 on P1 over time,
"CYCLE HEX" per line) and prints what a correct receiver would push, in the
simulator's format ("rx CYCLE WORD", the word in decimal), by the task
sheet's rules. It works from the lines' edges alone, in its own way: it
never sees the frames the judge put in, so the ideal result passes only if
the judge's stimulus, the judge's expected words, this reading of the task
sheet and sigrok agree. It shares no code with accept.py.

--fault breaks the result in one named way (FAULTS below), to show that the
judge fails what it should. A few names are not faults but results at the
edge of what the task sheet allows, which must still pass."""
import sys

MS = 1000                # cycles a millisecond at 1 MHz

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":       (True,  "ideal: a frame ends after 30 ms without a pulse; its three words pushed then"),
    "early":      (True,  "each word pushed as soon as its bits are in (a 34-bit frame's at its 34th pulse)"),
    "deadline":   (True,  "every word pushed exactly 40 ms after its frame's last pulse begins (the latest allowed)"),
    "rx1too":     (True,  "the ideal words, plus words from thread 1 (rx1), which the host does not read"),
    "late":       (False, "one frame's words pushed 40.001 ms after its last pulse begins"),
    "flipbit":    (False, "one data bit inverted"),
    "noparity":   (False, "parity never checked: the status word's parity bits always 0"),
    "swapflags":  (False, "the leading and trailing parity flags swapped"),
    "halfat12":   (False, "both lengths' parity halves split after 12 data bits (right for 26 bits only)"),
    "noformat":   (False, "the status word's bit 0 (34-bit frame) never set"),
    "end15ms":    (False, "a frame ends after 15 ms without a pulse (intervals up to 20 ms split it)"),
    "min25us":    (False, "pulses shorter than 25 us not seen (a 20 us pulse is lost)"),
    "dwordswap":  (False, "the two data words pushed in the wrong order"),
    "parityin":   (False, "the parity bits left in the data words (the frame's first 16 bits, then the rest)"),
    "dropword":   (False, "the last word not pushed"),
    "extraword":  (False, "one word too many, after the last"),
    "rx1only":    (False, "the words pushed by thread 1 (rx1) instead of thread 0"),
}


def pulses(stimulus, cycles, shortest=1):
    """[(start, bit)] of every pulse: a line going low and back high."""
    level, low_since, out = (1, 1), [None, None], []
    for line in stimulus:
        part = line.split()
        if len(part) != 2 or line.startswith("#"):
            continue
        c, v = int(part[0]), int(part[1], 16)
        if c >= cycles:
            break
        now = (v & 1, (v >> 1) & 1)
        for k in (0, 1):
            if now[k] == 0 and level[k] == 1:
                low_since[k] = c
            elif now[k] == 1 and level[k] == 0:
                if c - low_since[k] >= shortest:
                    out.append((low_since[k], k))
        level = now
    return sorted(out)


def parity(bits):
    return sum(bits) & 1


def receive(found, fault):
    """[(cycle, word, thread)] a correct receiver pushes, then the fault."""
    end_after = 15 * MS if fault == "end15ms" else 30 * MS
    frames, cur = [], []
    for start, bit in found:
        if cur and start - cur[-1][0] > end_after:
            frames.append(cur)
            cur = []
        cur.append((start, bit))
    if cur:
        frames.append(cur)
    out = []
    for fr in frames:
        bits = [b for _, b in fr]
        n = len(bits)
        if n not in (26, 34):
            out.append([fr[-1][0] + end_after, 0xFFFF, 0])   # a length the sheet never sends
            continue
        data = bits[1:-1]
        half = 12 if fault == "halfat12" else len(data) // 2
        lead_bad = parity([bits[0]] + data[:half]) != 0
        trail_bad = parity(data[half:] + [bits[-1]]) != 1
        if fault == "noparity":
            lead_bad = trail_bad = False
        if fault == "swapflags":
            lead_bad, trail_bad = trail_bad, lead_bad
        src = bits if fault == "parityin" else data
        w1 = int("".join(map(str, src[:16])), 2)
        w2 = int("".join(map(str, src[16:])), 2)
        w3 = (n == 34 and fault != "noformat") | lead_bad << 1 | trail_bad << 2
        last = fr[-1][0]
        if fault == "early":
            t1 = fr[16][0] + 5
            t2 = fr[32][0] + 5 if n == 34 else last + end_after
            t3 = last + 5 if n == 34 else last + end_after
            when = [t1, t2, t3]
        elif fault == "deadline":
            when = [last + 40 * MS] * 3
        else:
            when = [last + end_after + k for k in range(3)]
        ws = [w2, w1, w3] if fault == "dwordswap" else [w1, w2, w3]
        for t, w in zip(when, ws):
            out.append([t, w, 0, last])
    if fault == "late":
        last = out[-1][3]
        for x in out[-3:]:
            x[0] = last + 40 * MS + 1
    if fault == "flipbit":
        out[len(out) // 2 // 3 * 3][1] ^= 0x0100
    if fault == "dropword":
        out = out[:-1]
    if fault == "extraword":
        out.append([out[-1][0] + 1, 0, 0, None])
    if fault == "rx1only":
        for x in out:
            x[2] = 1
    if fault == "rx1too":
        out += [[x[0] + 1, x[1] ^ 0x5555, 1, None] for x in out]
    return [(c, w, t) for c, w, t, *_ in out]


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
    found = pulses(stimulus, cycles, shortest=25 if fault == "min25us" else 1)
    lines = ["pins 0 ff"]
    lines += ["rx%s %d %d" % ("1" if t else "", c, w)
              for c, w, t in sorted(receive(found, fault), key=lambda x: (x[0], x[2])) if c < cycles]
    sys.stdout.write("\n".join(lines) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
