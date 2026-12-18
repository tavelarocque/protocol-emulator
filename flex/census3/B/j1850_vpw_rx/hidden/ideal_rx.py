#!/usr/bin/env python3
"""An ideal SAE J1850 VPW receiver in Python, standing in for the chip.

Not chip firmware: it never runs on the chip and says nothing about how the
chip should do it. It takes the command line the judge gives pe_sim
(`run PROGRAM -stimulus FILE -cycles N ...`, with --fault NAME first),
reads the stimulus file, decodes P0 from its edges alone, as the task sheet
describes the line, and prints what pe_sim would: `pins 0 ff`, then one
`rx CYCLE WORD` line per word. It shares no code with accept.py and never
sees the bytes the judge put in.

It sees the line as a thread would, two cycles late (the input
synchroniser), and high in cycles 0 and 1. It holds each byte back until
the next byte's first symbol has ended, so that the CRC byte, the last of
the frame, is never pushed; when the line has been passive for 200 us after
a frame's last edge it checks the CRC and pushes the end word.

--fault NAME makes it wrong in one named way, or right in an unusual one
(FAULTS below), so the judge can be shown to fail the one and pass the
other."""
import sys

US = 10                      # cycles a microsecond, at 10 MHz
THRESHOLD = 965              # a symbol shorter than this is short
EOD = 2000                   # passive this long after the last edge: the frame is over
IDLE = 2400                  # passive at least this long before a rise: an SOF
SOF_MIN = 1635               # an SOF is at least this long

FAULTS = {
    # name: (the judge must pass it, what it is)
    "none": (True, "the ideal receiver: each byte when the next byte's first symbol ends, the end word 200 us after the last edge"),
    "earliest": (True, "every word at the earliest the sheet allows: a byte at the edge ending its last bit, the end word at the last edge"),
    "latest": (True, "every word as late as the sheet allows: the end word 280 us after the frame's last edge"),
    "bit": (False, "one bit wrong: bit 0 of the third word turned over"),
    "thr100": (False, "short and long told apart at 100 us, not between 96 and 97 us"),
    "thr90": (False, "short and long told apart at 90 us, not between 96 and 97 us"),
    "eod150": (False, "a frame taken to end after 150 us of passive line, not 163"),
    "late": (False, "the end word 2801 cycles (one past 280 us) after the frame's last edge"),
    "early": (False, "the first byte of each frame pushed one cycle before its last bit ends"),
    "crcbyte": (False, "the CRC byte pushed as a word too"),
    "nocheck": (False, "the CRC not checked: every end word 0x0100"),
    "partial": (False, "the first rise of the run taken as an SOF, also inside a frame the run joined"),
    "drop": (False, "the last word left out"),
    "extra": (False, "the last word pushed twice"),
    "swap": (False, "the first two words swapped"),
    "rx1": (False, "right words, but thread 1 also pushes one"),
}


def crc_j1850(data):
    reg = 0xFF
    for b in data:
        reg ^= b
        for _ in range(8):
            reg = ((reg << 1) ^ 0x1D) & 0xFF if reg & 0x80 else (reg << 1) & 0xFF
    return reg ^ 0xFF


def read_stimulus(path):
    levels = []
    with open(path) as f:
        for line in f:
            if line.strip():
                c, h = line.split()
                levels.append((int(c), int(h, 16) & 1))
    return levels


def seen_by_thread(levels):
    """[(cycle, level)] at each change, as a thread sees P0: two cycles late,
    and high before cycle 2."""
    out = [(0, 1)]
    for c, lvl in levels:
        c += 2
        if lvl != out[-1][1]:
            if out[-1][0] == c:
                out[-1] = (c, lvl)
            else:
                out.append((c, lvl))
    return out


def receive(trans, cycles, fault):
    thr = {"thr100": 1000, "thr90": 900}.get(fault, THRESHOLD)
    eod = 1500 if fault == "eod150" else EOD
    words = []                     # (cycle, word)
    frame = None
    started_any = False
    low_for = 0                    # how long the line was passive before the current symbol
    spans = list(zip(trans, [t for t, _ in trans[1:]] + [cycles + 10 ** 9]))
    for (t0, lvl), t1 in spans:
        dur = t1 - t0
        if frame is None:
            sof = lvl == 1 and low_for >= IDLE and dur >= SOF_MIN and t1 <= cycles
            if fault == "partial" and not started_any and lvl == 1 and dur > 2:
                sof = True
            if sof:
                started_any = True
                frame = {"bits": [], "bytes": [], "held": None, "ends": []}
            low_for = dur if lvl == 0 else 0
            continue
        if lvl == 0 and dur > eod:
            finish(frame, t0, words, fault)
            frame = None
            low_for = dur
            continue
        if t1 > cycles:
            break
        if lvl == 0:
            bit = 1 if dur >= thr else 0
        else:
            bit = 0 if dur >= thr else 1
        frame["bits"].append(bit)
        n = len(frame["bits"])
        if n % 8 == 1 and frame["held"] is not None:
            b = frame["held"]
            frame["bytes"].append(b)
            when = t1 + 3
            if fault == "earliest":
                when = frame["ends"][len(frame["bytes"]) - 1]
            if fault == "early" and len(frame["bytes"]) == 1:
                when = frame["ends"][0] - 1
            words.append((when, b))
            frame["held"] = None
        if n % 8 == 0:
            v = 0
            for x in frame["bits"][-8:]:
                v = (v << 1) | x
            frame["held"] = v
            frame["ends"].append(t1 - 2)       # the edge on P0 itself
        low_for = 0
    return words


def finish(frame, last_seen, words, fault):
    """The line has been passive long enough: the frame is over."""
    if len(frame["bits"]) % 8 or frame["held"] is None or not frame["bytes"]:
        return
    last = last_seen - 2                       # the frame's last edge on P0
    right = crc_j1850(frame["bytes"]) == frame["held"]
    if fault == "nocheck":
        right = True
    when = last_seen + EOD + 3
    if fault == "earliest":
        when = last
    if fault == "late":
        when = last + 280 * US + 1
    if fault == "crcbyte":
        words.append((when - 1, frame["held"]))
    if fault == "latest":
        n = len(frame["bytes"])
        start = len(words) - n
        for k in range(n):
            words[start + k] = (last + 280 * US - (n - k), words[start + k][1])
        when = last + 280 * US
    words.append((when, 0x0100 if right else 0x0101))


def main(argv):
    fault = "none"
    if argv[:1] == ["--fault"]:
        fault, argv = argv[1], argv[2:]
    if fault not in FAULTS:
        sys.exit("ideal_rx: no fault %r" % fault)
    stim, cycles = None, 100_000
    i = 0
    while i < len(argv):
        if argv[i] == "-stimulus":
            stim = argv[i + 1]
            i += 2
        elif argv[i] == "-cycles":
            cycles = int(argv[i + 1])
            i += 2
        else:
            i += 1
    trans = seen_by_thread(read_stimulus(stim))
    words = receive(trans, cycles, fault)
    if fault == "bit" and len(words) > 2:
        words[2] = (words[2][0], words[2][1] ^ 1)
    if fault == "drop" and words:
        words.pop()
    if fault == "extra" and words:
        words.append((words[-1][0] + 1, words[-1][1]))
    if fault == "swap" and len(words) > 1:
        words[0], words[1] = (words[0][0], words[1][1]), (words[1][0], words[0][1])
    print("pins 0 ff")
    for c, w in words:
        if c < cycles:
            print("rx %d %d" % (c, w))
    if fault == "rx1":
        print("rx1 %d 0" % (cycles // 2))


if __name__ == "__main__":
    main(sys.argv[1:])
