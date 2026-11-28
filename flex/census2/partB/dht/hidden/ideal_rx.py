#!/usr/bin/env python3
"""An ideal AM2302 / DHT11 reader, as a stand-in for `pe_sim run`: NOT chip
firmware. It reads the same command line the judge gives the simulator
(-tx FILE -stimulus FILE -cycles N, and ignores -config and -mode), works
out from the task sheet alone what a correct chip would do, and prints
`pins CYCLE XX` and `rx CYCLE WORD` lines as pe_sim does.

It is written apart from accept.py and imports nothing from it: it finds
the sensor's answer from the stimulus edges alone, with its own timeouts,
and never sees the bits the judge put in.

DHT_FAULT in the environment picks a deliberate fault (see FAULTS)."""
import os
import sys

GAP = 2_010_000
FIRST_RELEASE = 30_000
QUIET = 100          # no edge for this long: the sensor has stopped
FLAG = 0x0100

FAULTS = {
    # should pass
    "none": "the ideal reader",
    "early10": "every release 10 cycles early",
    "late10": "every release 10 cycles late",
    "alt10": "releases 10 early and 10 late by turns",
    "short": "every start pulse 18000 cycles",
    "long": "every start pulse 20000 cycles",
    "latest": "every word 2000 cycles after the line's last rise",
    "nobytes": "a reading that ends in the flag pushes only the flag",
    "slowflag": "the flag 1999 cycles after the line's last rise",
    # should fail
    "flip": "one bit of the first completed reading inverted",
    "late11": "the second reading released 11 cycles late",
    "early11": "the first reading released 11 cycles early",
    "short1": "the first start pulse 17999 cycles",
    "long1": "the first start pulse 20001 cycles",
    "lsb": "bytes put together least significant bit first",
    "noflag": "nothing pushed for a reading the sensor did not complete",
    "flaggood": "the flag also after every completed reading",
    "anchor": "the next reading timed from this one's release, not from the line's last rise",
    "endfall": "the next reading timed from the last bit's fall instead of the end's rise",
    "fixcheck": "the checksum byte computed instead of passed on",
    "extra": "one reading more than the host asked for",
    "wordlate": "every byte 2001 cycles after the end",
    "flaglate": "the flag 2001 cycles after the line's last rise",
    "glitch": "P0 pulled low for one cycle in the middle of the first frame",
    "thresh": "a bit taken as 1 only if its high lasts 76 cycles or more",
    "zeros": "five zero bytes instead of the flag when the sensor never answers",
    "notail": "the 40th bit's byte pushed only after the end, which comes late",
}


def args_of(argv):
    out = {}
    i = 0
    while i < len(argv):
        if argv[i].startswith("-") and i + 1 < len(argv):
            out[argv[i].lstrip("-")[:2]] = argv[i + 1]
            i += 2
        else:
            i += 1
    return out


def main(argv):
    fault = os.environ.get("DHT_FAULT", "none")
    if fault not in FAULTS:
        print("unknown fault", fault, file=sys.stderr)
        return 2
    a = args_of(argv[2:] if len(argv) > 1 and argv[1] == "run" else argv[1:])
    words = [l for l in open(a["tx"]).read().split() if l]
    stim = []
    for line in open(a["st"]):
        part = line.split()
        if len(part) == 2:
            stim.append((int(part[0]), int(part[1], 16) & 1))
    cycles = int(a["cy"])
    edges = [(c, l) for (c, l), (_, prev) in zip(stim[1:], stim) if l != prev]

    pins = [(0, 1)]
    rx = []
    R = FIRST_RELEASE
    count = len(words) + (1 if fault == "extra" else 0)
    first_done = False
    for k in range(count):
        rel = R
        if fault == "early10" or (fault == "alt10" and k % 2 == 0):
            rel = R - 10
        if fault == "late10" or (fault == "alt10" and k % 2 == 1):
            rel = R + 10
        if fault == "late11" and k == 1:
            rel = R + 11
        if fault == "early11" and k == 0:
            rel = R - 11
        length = 19_000
        if fault == "short":
            length = 18_000
        if fault == "long":
            length = 20_000
        if fault == "short1" and k == 0:
            length = 17_999
        if fault == "long1" and k == 0:
            length = 20_001
        pins += [(rel - length, 0), (rel, 1)]
        # Follow the sensor from the release: fall, rise, fall, then 40 x
        # (rise, fall), then the final rise. Stop when no edge comes in time.
        after = [e for e in edges if e[0] > rel]
        last = R                    # no answer: the ideal release is the anchor
        expect = 0
        seq = []
        prev_t = rel
        for c, l in after:
            if c - prev_t > QUIET or l != expect:
                break
            seq.append((c, l))
            prev_t = c
            expect ^= 1
            if len(seq) == 3 + 80 + 1:
                break
        rises = [c for c, l in seq if l == 1]
        if rises:
            last = rises[-1]
        bits, bit_falls = [], []
        for j in range(40):
            i_rise, i_fall = 3 + 2 * j, 4 + 2 * j
            if i_fall >= len(seq):
                break
            high = seq[i_fall][0] - seq[i_rise][0]
            limit = 76 if fault == "thresh" else 48
            bits.append(1 if high >= limit else 0)
            bit_falls.append(seq[i_fall][0])
        if fault == "flip" and not first_done and len(seq) == 84:
            bits[9] ^= 1
        done = len(seq) == 84
        nbytes = len(bits) // 8
        data = []
        for j in range(nbytes):
            chunk = bits[8 * j:8 * j + 8]
            if fault == "lsb":
                chunk = chunk[::-1]
            data.append(sum(b << (7 - i) for i, b in enumerate(chunk)))
        if done and fault == "fixcheck":
            data[4] = sum(data[:4]) & 0xFF
        if done:
            first_done = True
            for j, b in enumerate(data):
                at = bit_falls[8 * j + 7] + 1
                if fault == "latest":
                    at = last + 2000
                if fault == "wordlate":
                    at = last + 2001
                if fault == "notail" and j == 4:
                    at = last + 2001
                rx.append((at, b))
            if fault == "flaggood":
                rx.append((last + 200, FLAG))
        else:
            when = last + QUIET + 5
            if fault == "flaglate":
                when = last + 2001
            if fault == "slowflag":
                when = last + 1999
            if fault != "nobytes":
                for j, b in enumerate(data):
                    rx.append((bit_falls[8 * j + 7] + 1, b))
            if fault == "zeros" and not seq:
                rx += [(when, 0)] * 5
            elif fault != "noflag":
                rx.append((when, FLAG))
        if fault == "glitch" and k == 0 and len(seq) > 40:
            g = seq[40][0] + 3
            pins += [(g, 0), (g + 1, 1)]
        if fault == "anchor":
            R = rel + 6_000 + GAP
        elif fault == "endfall" and done:
            R = bit_falls[-1] + GAP
        else:
            R = last + GAP
    events = [("pins", c, 0xFE | v) for c, v in pins]
    events += [("rx", c, w) for c, w in rx]
    events.sort(key=lambda e: (e[1], e[0] != "pins"))
    out = []
    cur = None
    for kind, c, v in events:
        if c >= cycles:
            continue
        if kind == "pins":
            if v != cur:
                out.append("pins %d %02x" % (c, v))
                cur = v
        else:
            out.append("rx %d %d" % (c, v))
    sys.stdout.write("\n".join(out) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
