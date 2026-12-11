#!/usr/bin/env python3
"""An ideal Sony SIRC transmitter, as the pin changes pe_sim would print for
it ("pins CYCLE XX"), with named faults. Not chip firmware: it computes the
waveform directly, from a row of 600 us units, each lit or dark, with no
code shared with accept.py.

    waveform(frames, fault=None, rng=None) -> pe_sim-style stdout text

frames: [(nbits, command, address, ext or None)]."""
import random

CYCLES_PER_US = 10
PERIOD = 25 * CYCLES_PER_US          # 40 kHz carrier, 25 us
UNIT_US = 600
PERIODS_PER_UNIT = UNIT_US * CYCLES_PER_US // PERIOD
FRAME_US = 45_000                    # start to start


def value_bits(nbits, command, address, ext):
    """The frame's bits, first sent first: the fields packed into one number
    (command lowest, then address, then extended), read from bit 0 up."""
    alen = 8 if nbits == 15 else 5
    v = command | (address << 7) | ((ext or 0) << (7 + alen))
    return [(v >> i) & 1 for i in range(nbits)]


def units(nbits, command, address, ext, start_units=4, msb_first=False, flip=None):
    """The frame as a string of units, 'L' lit and 'D' dark."""
    bits = value_bits(nbits, command, address, ext)
    if msb_first:
        bits = bits[::-1]
    if flip is not None:
        bits[flip] ^= 1
    s = "L" * start_units
    for b in bits:
        s += "D" + ("LL" if b else "L")
    return s


def waveform(frames, fault=None, rng=None):
    """pe_sim's output for an ideal transmitter, or one with a fault."""
    rng = rng or random.Random(0)
    duty = {"duty 63": 63, "duty 125": 125, "duty 62": 62, "duty 126": 126}.get(fault, 83)
    period = PERIOD + (1 if fault == "carrier 39.84 kHz" else 0)
    first = {"first rise at 1000": 1000, "first rise at 50000": 50_000,
             "first rise at 999": 999, "first rise at 50001": 50_001}.get(fault, 12_345)
    frame_cycles = FRAME_US * CYCLES_PER_US + {"frames 1000 cycles too close": -1000,
                                               "frames 3 cycles too far apart": 3}.get(fault, 0)
    low_at = {"P0 low at cycle 100": 100, "P0 low at cycle 101": 101}.get(fault, 1)
    plan = list(frames)
    if fault == "a frame missing" and len(plan) > 1:
        plan = plan[:1] + plan[2:]
    if fault == "a frame repeated":
        plan = plan[:1] + plan
    pulses = []  # (rise, fall)
    for k, fr in enumerate(plan):
        s = units(*fr, start_units={"start burst 3 units": 3, "start burst 5 units": 5}.get(fault, 4),
                  msb_first=fault == "most significant bit first",
                  flip=0 if (fault == "one bit flipped" and k == len(plan) - 1) else None)
        if fault == "address sent as 8 bits" and fr[0] != 15:
            s = units(15, fr[1], fr[2], None)
        base = first + k * frame_cycles
        for u, c in enumerate(s):
            if c != "L":
                continue
            for p in range(PERIODS_PER_UNIT):
                if fault == "one carrier period missing" and k == 0 and u == 0 and p == 10:
                    continue
                rise = base + (u * PERIODS_PER_UNIT + p) * period
                pulses.append([rise, rise + duty])
    if fault == "jitter 2":
        for p in pulses[1:]:
            p[0] += rng.randint(-2, 2)
            p[1] = p[0] + rng.randint(63, 125)
    if fault == "one rise 3 cycles late":
        pulses[len(pulses) // 2][0] += 3
        pulses[len(pulses) // 2][1] += 3
    if fault == "one rise 3 cycles early":
        pulses[len(pulses) // 3][0] -= 3
    if fault == "stray pulse after the last frame":
        end = pulses[-1][1] + 3000 * CYCLES_PER_US
        pulses.append([end, end + 83])
    if fault == "carrier held as a steady level":
        merged = []
        for r, f in pulses:
            if merged and r - merged[-1][1] <= PERIOD:
                merged[-1][1] = f
            else:
                merged.append([r, f])
        pulses = merged
    lines = ["pins 0 ff", "pins %d fe" % low_at]
    for i, (r, f) in enumerate(pulses):
        lines.append("pins %d ff" % r)
        if fault == "left high at the end" and i == len(pulses) - 1:
            break
        lines.append("pins %d fe" % f)
    if fault == "P0 never driven low":  # high from reset to the first pulse's fall
        lines = ["pins 0 ff"] + lines[3:]
    return "\n".join(lines) + "\n"


FAULTS_PASS = ["duty 63", "duty 125", "jitter 2", "first rise at 1000", "first rise at 50000",
               "P0 low at cycle 100"]
FAULTS_FAIL = ["one bit flipped", "most significant bit first", "address sent as 8 bits",
               "start burst 3 units", "start burst 5 units", "carrier 39.84 kHz",
               "one rise 3 cycles late", "one rise 3 cycles early", "duty 62", "duty 126",
               "frames 1000 cycles too close", "frames 3 cycles too far apart",
               "first rise at 999", "first rise at 50001", "P0 low at cycle 101",
               "P0 never driven low", "carrier held as a steady level", "a frame missing",
               "a frame repeated", "one carrier period missing",
               "stray pulse after the last frame", "left high at the end"]
