#!/usr/bin/env python3
"""An ideal RC-6 mode 0 receiver in Python, standing in for `pe_sim run`.
Not chip firmware: it reads the judge's stimulus file, decodes P0 from its
edges alone (it never sees what the judge put in), and prints what pe_sim
would print for a correct program: "pins 0 ff" and one "rx CYCLE WORD" line
per word, in pe_sim's format.

Usage (as the selftest's wrapper calls it):
    ideal_rx.py --fault NAME run PROGRAM.s -stimulus FILE -cycles N [more flags]

It shares no code with accept.py. It measures every low and high stretch of
P0 in units of 444.444 cycles, rounded to the nearest unit (the module's
distortion and the remote's +-1 % never move a stretch by half a unit),
finds the leader (low 6 units, high 2), lays the frame out unit by unit,
and reads each bit from its first half: low (carrier on) is a 1.

FAULTS lists the ways it can be told to go wrong, and the verdict each must
get from the judge."""
import sys

UNIT = 16e6 / 36000       # 444.444 cycles at 1 MHz
LAT = 3                   # cycles from an edge to the push: the 2-cycle synchroniser and one instruction

FAULTS = {
    "none": "pass",          # both words LAT cycles after the edge that completes them
    "at_edge": "pass",       # each word in the very cycle of that edge
    "first_half": "pass",    # each word 4 cycles after the start of the bit that ends it
                             # (units 16 and 50, the unit measured from the leader and start bit)
    "too_soon": "fail",      # the address and command word 10 cycles before the last bit starts
    "late": "fail",          # the address and command word 2700 cycles after the last bit's middle edge
    "early": "fail",         # the address and command word at the middle edge of the last bit but one
    "bit": "fail",           # command bit 0 inverted, in one frame
    "toggle": "fail",        # the toggle bit inverted, in every frame
    "order": "fail",         # the address and command word before the toggle word
    "swap": "fail",          # command in bits 15..8, address in bits 7..0
    "lsb": "fail",           # address and command taken least significant bit first
    "strict": "fail",        # stretches more than 100 us off a whole number of units: frame dropped
    "repeat": "fail",        # a frame equal to the one before (a key held) not reported again
    "extra": "fail",         # one word more at the end
    "drop": "fail",          # the last word missing
    "rx1": "fail",           # the words pushed by thread 1
}


def read_stimulus(path):
    """[(cycle, P0 level)] at every change of P0."""
    out, last = [], None
    with open(path) as f:
        for line in f:
            part = line.split()
            if len(part) != 2:
                continue
            cycle, level = int(part[0]), int(part[1], 16) & 1
            if level != last:
                out.append((cycle, level))
                last = level
    return out


def frames(changes, fault):
    """[(trailer middle edge, last bit middle edge, toggle, address, command)]"""
    # Stretches: (start cycle, length, level); the last one runs on for ever.
    st = []
    for (c, lv), (c2, _) in zip(changes, changes[1:]):
        st.append((c, c2 - c, lv))
    if changes:
        st.append((changes[-1][0], 10 ** 9, changes[-1][1]))
    found = []
    i = 0
    while i + 1 < len(st):
        c, n, lv = st[i]
        if not (lv == 0 and round(n / UNIT) == 6 and st[i + 1][2] == 1
                and round(st[i + 1][1] / UNIT) == 2):
            i += 1
            continue
        # Lay out units 0..51: level per unit, and the cycle of each stretch's start by unit.
        levels, edge_at, u, j, ok = [], {}, 0, i, True
        while u < 52 and j < len(st):
            c, n, lv = st[j]
            units = round(n / UNIT) if n < 10 ** 9 else 52 - u
            if fault == "strict" and u + units <= 52 and abs(n - units * UNIT) > 100:
                ok = False
            if units < 1:
                ok = False
                break
            edge_at[u] = c
            levels += [lv] * units
            u += units
            j += 1
        levels = levels[:52]
        if len(levels) < 52 or 18 not in edge_at or 51 not in edge_at:
            ok = False
        if ok:
            bit = lambda u: 1 - levels[u]          # first half low: a 1
            ok = bit(8) == 1 and [bit(10), bit(12), bit(14)] == [0, 0, 0]
        if ok:
            toggle = bit(16)
            data = [bit(20 + 2 * k) for k in range(16)]
            if fault == "lsb":
                address = sum(b << k for k, b in enumerate(data[:8]))
                command = sum(b << k for k, b in enumerate(data[8:]))
            else:
                address = sum(b << (7 - k) for k, b in enumerate(data[:8]))
                command = sum(b << (7 - k) for k, b in enumerate(data[8:]))
            found.append((edge_at[18], edge_at[51], edge_at.get(49), toggle, address, command,
                          edge_at[0], (edge_at[8] - edge_at[0]) / 8))
        i = max(j - 1, i + 1)
    return found


def main(argv):
    fault = "none"
    if argv[:1] == ["--fault"]:
        fault, argv = argv[1], argv[2:]
    stim, cycles = None, 100000
    for k, a in enumerate(argv):
        if a == "-stimulus":
            stim = argv[k + 1]
        if a == "-cycles":
            cycles = int(argv[k + 1])
    print("pins 0 ff")
    if stim is None:
        return 0
    words = []
    fr = frames(read_stimulus(stim), fault)
    prev = None
    for n, (mid_t, mid_last, mid_49, toggle, address, command, t0, unit) in enumerate(fr):
        key = (toggle, address, command)
        if fault == "repeat" and key == prev:
            continue
        prev = key
        lat = 0 if fault == "at_edge" else LAT
        if fault == "toggle":
            toggle ^= 1
        if fault == "bit" and n == min(1, len(fr) - 1):
            command ^= 1
        data = (command << 8) | address if fault == "swap" else (address << 8) | command
        t_data = mid_last + lat
        if fault == "late":
            t_data = mid_last + 2700
        if fault == "early":
            t_data = mid_49
        t_toggle = mid_t + lat
        if fault == "first_half":
            t_toggle, t_data = round(t0 + 16 * unit) + 4, round(t0 + 50 * unit) + 4
        if fault == "too_soon":
            t_data = round(t0 + 50 * unit) - 10
        w1, w2 = (t_toggle, toggle), (t_data, data)
        if fault == "order":
            w1, w2 = (t_data - 1, toggle), (t_data, data)
            w1, w2 = (w1[0], w2[1]), (w2[0], w1[1])
        words += [w1, w2]
    if fault == "extra" and words:
        words.append((words[-1][0] + 10, 0))
    if fault == "drop" and words:
        words.pop()
    tag = "rx1" if fault == "rx1" else "rx"
    for cycle, w in words:
        if cycle < cycles:
            print("%s %d %d" % (tag, cycle, w))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
