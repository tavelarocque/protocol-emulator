#!/usr/bin/env python3
"""An ideal XY2-100 controller as a waveform generator, with named faults.
NOT chip firmware: it writes what pe_sim would print ("pins CYCLE XX") for a
controller that meets the task sheet, or breaks it in one named way, so the
judge's checking code can be run on it.

It computes the frame bits its own way (the parity as the population count
of the position word plus the one control bit that is set), not with
accept.frame_bits."""
import sys

BIT = 25
FRAME_BITS = 20


def bits_of(word, lsb_first=False, control=(0, 0, 1), parity_flip=False):
    pos = [(word >> k) & 1 for k in (range(16) if lsb_first else range(15, -1, -1))]
    par = (bin(word & 0xFFFF).count("1") + sum(control)) % 2
    return list(control) + pos + [par ^ (1 if parity_flip else 0)]


def wave(pairs, cycles, fault=None, t0=500, high=12, d=0, low_by=2, jitter=False, tail="next"):
    """pe_sim's stdout for an ideal controller sending pairs, one frame each,
    then one more rising edge of CLK that closes the last frame, after which
    CLK stays high. With tail "next", SYNC, X and Y move at that edge (after
    d cycles) to bit 0 of a next frame, as a controller that waits for its
    next word there would leave them; with "hold" they stay as they were.

    t0: cycle of the first rising edge of CLK; high: CLK high time; d: when
    SYNC, X and Y change, in cycles after the rising edge of their bit
    (negative: before it, in the low half of the bit before); low_by: the
    cycle at which every line is driven low from its reset level; jitter:
    move each rising edge after the first by -1, 0 or +1 cycle (and its
    fall with it)."""
    period = 26 if fault == "period 26" else BIT
    if fault == "high 9":
        high = 9
    if fault == "high 16":
        high = 16
    if fault == "setup 4":
        d = high - 4
    if fault == "hold 4":
        d = -(BIT - high) + 4
    if fault == "CLK low only at cycle 101":
        low_by = 101
    if fault == "first rise at 1001":
        t0 = 1001
    if fault == "CLK low 9 cycles before the first rise":
        t0, low_by = 60, 51
    seq = list(pairs)
    if fault == "a pair missing":
        seq = seq[1:]
    if fault == "a pair sent twice":
        seq = seq[:1] + seq
    if fault == "X and Y swapped":
        seq = [(y, x) for x, y in seq]

    events = []  # (cycle, line, level)
    for k in range(4):
        events.append((low_by, k, 0))
    if fault == "a CLK pulse before the first frame":
        events += [(t0 - 60, 0, 1), (t0 - 48, 0, 0)]

    b = 0
    j = 0
    gap = 0
    extra = {"a frame of zeros after the last pair": 1, "the last pair sent again": 1}.get(fault, 0)
    while True:
        if j >= len(seq) + extra:
            break
        if j < len(seq):
            x, y = seq[j]
        elif fault == "a frame of zeros after the last pair":
            x, y = 0, 0
        else:
            x, y = seq[-1]
        xb = bits_of(x, lsb_first=(fault == "X least significant bit first"),
                     control=(0, 0, 0) if fault == "control bits 000" else (0, 0, 1),
                     parity_flip=(fault == "Y parity wrong" and False))
        yb = bits_of(y, control=(0, 0, 0) if fault == "control bits 000" else (0, 0, 1),
                     parity_flip=(fault == "Y parity wrong" and j == min(1, len(seq) - 1)))
        if fault == "one X bit flipped" and j == 0:
            xb[3 + 5] ^= 1
        if fault == "a gap of one bit between frames 0 and 1" and j == 1:
            gap = BIT
        for i in range(FRAME_BITS):
            jit = (0, 1, -1)[b % 3] if jitter else 0
            r = t0 + period * b + jit + gap
            if fault == "one rising edge 2 cycles late" and b == 30:
                r += 2
            if r >= cycles:
                return render(events, cycles)
            events.append((r, 0, 1))
            events.append((r + high, 0, 0))
            s = 1 if i < FRAME_BITS - 1 else 0
            if fault == "SYNC low for 2 bits" and i == FRAME_BITS - 2:
                s = 0
            if fault == "SYNC high through the parity bit":
                s = 1
            c = r + d
            events += [(c, 1, s), (c, 2, xb[i]), (c, 3, yb[i])]
            if fault == "a glitch on X" and b == 25:
                events += [(r + 2, 2, 1 - xb[i]), (r + 4, 2, xb[i])]
            b += 1
        j += 1
    if fault == "no closing rising edge":
        return render(events, cycles)
    jit = (0, 1, -1)[b % 3] if jitter else 0
    r = t0 + period * b + jit + gap
    events.append((r, 0, 1))
    if fault == "CLK falls after the closing rising edge":
        events.append((r + high, 0, 0))
    if tail == "next":
        c = r + d
        events += [(c, 1, 1), (c, 2, 0), (c, 3, 0)]
    if fault == "SYNC changes 11 cycles after the closing rising edge":
        events.append((r + 11, 1, 0))
    return render(events, cycles)


def render(events, cycles):
    lines = ["pins 0 ff"]
    reg = 0xFF
    events.sort(key=lambda e: e[0])
    by_cycle = {}
    for c, k, v in events:
        by_cycle.setdefault(c, []).append((k, v))
    for c in sorted(by_cycle):
        if c > cycles:
            break
        new = reg
        for k, v in by_cycle[c]:
            new = (new & ~(1 << k)) | (v << k)
        if new != reg:
            reg = new
            lines.append("pins %d %02x" % (c, reg))
    return "\n".join(lines) + "\n"


GOOD = {
    # name: keyword arguments for wave()
    "ideal": {},
    "data changes 8 cycles before its rising edge (hold 5, the limit)": {"d": -8},
    "data changes 7 cycles after its rising edge (setup 5, the limit)": {"d": 7},
    "CLK high 10 cycles": {"high": 10},
    "CLK high 15 cycles": {"high": 15},
    "every rising edge up to 1 cycle off": {"jitter": True},
    "first rise at cycle 1000": {"t0": 1000},
    "CLK low at cycle 100, first rise at 110": {"low_by": 100, "t0": 110},
    "lines held after the closing rising edge": {"tail": "hold"},
    "lines moved 7 cycles after the closing rising edge": {"d": 7},
}

BAD = [
    "one X bit flipped",
    "Y parity wrong",
    "X least significant bit first",
    "control bits 000",
    "SYNC low for 2 bits",
    "SYNC high through the parity bit",
    "X and Y swapped",
    "a pair missing",
    "a pair sent twice",
    "no closing rising edge",
    "the last pair sent again",
    "a frame of zeros after the last pair",
    "CLK falls after the closing rising edge",
    "SYNC changes 11 cycles after the closing rising edge",
    "one rising edge 2 cycles late",
    "period 26",
    "high 9",
    "high 16",
    "setup 4",
    "hold 4",
    "a gap of one bit between frames 0 and 1",
    "CLK low only at cycle 101",
    "first rise at 1001",
    "CLK low 9 cycles before the first rise",
    "a CLK pulse before the first frame",
    "a glitch on X",
]


if __name__ == "__main__":
    pairs = [(0x2A3C, 0xC0DE), (0x0001, 0xFFFF)]
    sys.stdout.write(wave(pairs, 1550 + 500 * len(pairs), sys.argv[1] if len(sys.argv) > 1 else None))
