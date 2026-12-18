#!/usr/bin/env python3
"""An ideal PS/2 host receiver, in Python, standing in for pe_sim in the
judge's self-test. Not chip firmware.

Called as pe_sim would be:
    ideal_rx.py [--fault NAME] run ps2.s -stimulus FILE -cycles N [other flags]
It ignores the program and every flag but -stimulus and -cycles, reads the
two lines (bit 0 CLOCK, bit 1 DATA) from the stimulus file, and decodes
them from the edges alone, as the task sheet describes the protocol: a
frame starts at a falling edge of CLOCK that finds DATA low after the lines
were idle; each of 11 falling edges takes a bit; bits 1 to 8 are the byte,
least significant first; bit 9 is odd parity. It prints `pins 0 ff` and one
`rx CYCLE WORD` per frame (the byte, plus 0x100 when the parity is wrong),
as pe_sim prints a pushed word. It shares no code with accept.py and never
sees the bytes the judge put in.

A fault name makes it a deliberately broken receiver (see FAULTS)."""
import sys

US = 10
FAULTS = {
    # name: (the judge must pass it, what it is)
    "none": (True, "ideal: each word pushed 2 cycles after the stop bit's falling edge"),
    "atparity": (True, "each word pushed at the parity bit's falling edge (the earliest allowed)"),
    "deadline": (True, "each word pushed 100 us after the stop bit's falling edge (the latest allowed)"),
    "onrise": (True, "takes each bit at CLOCK's rising edge instead of its fall (DATA is still stable)"),
    "late": (False, "one word pushed 100.1 us after the stop bit's falling edge"),
    "early": (False, "one word pushed 1 cycle before the parity bit's falling edge"),
    "flipbit": (False, "one data bit of one word inverted"),
    "msbfirst": (False, "the byte assembled most significant bit first"),
    "noparity": (False, "never reports a wrong parity (bit 8 always 0)"),
    "evenparity": (False, "checks even parity instead of odd"),
    "fixedrate": (False, "ignores CLOCK: samples DATA every 80 us from the start bit (12.5 kHz assumed)"),
    "latesample": (False, "takes each bit 6 us after CLOCK rises (DATA may already have changed)"),
    "longidle": (False, "ignores CLOCK for 100 us after a frame (needs twice the minimum idle)"),
    "droplast": (False, "the last word never pushed"),
    "extra": (False, "one word too many after the last frame"),
    "thread1": (False, "every word also pushed by thread 1 (rx1)"),
}


def read_stimulus(path):
    out = []
    with open(path) as f:
        for line in f:
            p = line.split()
            if len(p) == 2:
                out.append((int(p[0]), int(p[1], 16)))
    return out


def level_at(stim, t):
    """(clock, data) at cycle t."""
    v = 0xFF
    for c, x in stim:
        if c > t:
            break
        v = x
    return v & 1, (v >> 1) & 1


def decode(stim, fault):
    """[(push cycle, word)] from the edges."""
    edges = []   # (cycle, 'fall' or 'rise', data level at that cycle)
    clk = 1
    for c, v in stim:
        k, d = v & 1, (v >> 1) & 1
        if k != clk:
            edges.append((c, "fall" if k == 0 else "rise", d))
            clk = k
    words = []
    if fault == "fixedrate":
        prev_d, busy_until = 1, -1
        for c, v in stim:
            d = (v >> 1) & 1
            if prev_d == 1 and d == 0 and c > busy_until:
                bits = [level_at(stim, c + 15 * US + 20 * US + 80 * US * k)[1] for k in range(11)]
                end = c + 15 * US + 20 * US + 800 * US
                words.append((end, bits, end - 100 * US))
                busy_until = end + 40 * US
            prev_d = d
        return finish(words, fault)
    cur, last_fall, last_end, ending = [], None, -10 ** 9, False
    for c, kind, d in edges:
        if kind == "fall":
            last_fall = c
        elif ending:
            last_end, ending = c, False
        if fault == "onrise":
            take = kind == "rise"
        elif fault == "latesample":
            take = kind == "rise"
            if take:
                d = level_at(stim, c + 6 * US)[1]
        else:
            take = kind == "fall"
        if not take:
            continue
        if not cur:
            if d != 0:
                continue              # not a start bit
            if fault == "longidle" and c - last_end < 100 * US:
                continue
        cur.append((d, last_fall))
        if len(cur) == 11:
            words.append((cur[10][1], [b for b, _ in cur], cur[9][1]))
            cur, ending = [], True
    return finish(words, fault)


def finish(frames, fault):
    out = []
    for n, (f10, bits, f9) in enumerate(frames):
        data = bits[1:9]
        if fault == "msbfirst":
            data = data[::-1]
        byte = sum(b << k for k, b in enumerate(data))
        ones = sum(bits[1:10])
        bad = ones % 2 == 0
        if fault == "evenparity":
            bad = not bad
        if fault == "noparity":
            bad = False
        w = byte | (0x100 if bad else 0)
        when = f10 + 2
        if fault == "atparity":
            when = f9
        elif fault == "deadline" or (fault == "late" and n == len(frames) // 2):
            when = f10 + 100 * US + (1 if fault == "late" else 0)
        elif fault == "early" and n == len(frames) // 2:
            when = f9 - 1
        if fault == "flipbit" and n == len(frames) // 2:
            w ^= 1 << 3
        out.append((when, w))
    if fault == "droplast" and out:
        out = out[:-1]
    if fault == "extra" and out:
        out.append((out[-1][0] + 5, out[-1][1]))
    return out


def main(argv):
    fault = "none"
    if len(argv) > 2 and argv[1] == "--fault":
        fault = argv[2]
        argv = argv[:1] + argv[3:]
    if fault not in FAULTS:
        sys.stderr.write("unknown fault %s\n" % fault)
        return 2
    stim_path, cycles = None, 100000
    for i, a in enumerate(argv):
        if a == "-stimulus":
            stim_path = argv[i + 1]
        elif a == "-cycles":
            cycles = int(argv[i + 1])
    if argv[1:2] != ["run"] or stim_path is None:
        sys.stderr.write("usage: ideal_rx.py [--fault NAME] run PROGRAM -stimulus FILE -cycles N\n")
        return 2
    stim = read_stimulus(stim_path)
    out = ["pins 0 ff"]
    for when, w in sorted(decode(stim, fault)):
        if when < cycles:
            out.append("rx %d %d" % (when, w))
            if fault == "thread1":
                out.append("rx1 %d %d" % (when, w))
    print("\n".join(out))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
