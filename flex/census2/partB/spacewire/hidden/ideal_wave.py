#!/usr/bin/env python3
"""An ideal SpaceWire sender as a waveform generator, with named faults.

Not chip firmware: it writes what pe_sim would print ("pins CYCLE XX" lines)
for a perfect sender of the task sheet's packets, Data on P0 and Strobe on
P1, so the judge can be tested before any firmware exists. Its encoding is
written apart from accept.py's: parity is kept as a running count of ones
since the last flag, and Data-Strobe by toggling Strobe whenever Data would
not change.

wave(packets, cycles, fault=None, **opt) -> pe_sim-like stdout."""
import random

BIT = 5

BODY = {"FCT": "00", "EOP": "01", "EEP": "10", "ESC": "11"}


def char_strings(packets, nulls_before, nulls_after, fault):
    """The characters as (flag, body) strings, in the order sent."""
    out = [("1", BODY[c]) for c in ["ESC", "FCT"] * nulls_before]
    for p, (data, end) in enumerate(packets):
        for k, b in enumerate(data):
            body = "".join(str((b >> i) & 1) for i in range(8))
            if fault == "msb_first":
                body = body[::-1]
            if fault == "bit_flip" and p == 0 and k == 0:
                body = body[:3] + ("1" if body[3] == "0" else "0") + body[4:]
            out.append(("0", body))
            if fault == "null_inside" and p == 0 and k == 0:
                out += [("1", "11"), ("1", "00")]
        if fault == "no_end" and p == len(packets) - 1:
            continue
        if fault == "wrong_end" and p == 0:
            end = "EEP" if end == "EOP" else "EOP"
        out.append(("1", BODY[end]))
        if fault == "fct_between" and p == 0:
            out.append(("1", BODY["FCT"]))
        if fault == "packet_twice" and p == 0:
            out += out[nulls_before * 2:]
    if fault == "packet_missing" and len(packets) > 1:
        cut = nulls_before * 2 + len(packets[0][0]) + 1
        out = out[:cut] + out[cut + len(packets[1][0]) + 1:]
    out += [("1", BODY[c]) for c in ["ESC", "FCT"] * nulls_after]
    return out


def bit_string(chars, fault, tail_at):
    bits, ones = [], 0       # ones: the 1s after the last flag sent
    first_data = next(n for n, (flag, _) in enumerate(chars) if flag == "0") if fault == "parity" else None
    for n, (flag, body) in enumerate(chars):
        p = "0" if (ones + int(flag)) % 2 else "1"
        if fault == "first_parity_1" and n == 0:
            p = "1"
        if (fault == "parity" and n == first_data) or (fault == "parity_tail" and n == tail_at):
            p = "1" if p == "0" else "0"
        bits += [p, flag] + list(body)
        ones = body.count("1")
    return [int(b) for b in bits]


def wave(packets, cycles, fault=None, nulls_before=2, start=1500, low_at=1,
         split_fall=0, jitter=0, period=BIT, seed=0):
    """pe_sim-like output for an ideal sender with one named fault (or none).

    nulls_before: NULLs before the first data character. start: the cycle
    of the first bit. low_at: the cycle both lines show low (split_fall:
    Strobe falls this many cycles after Data). jitter: move every other
    change this many cycles late. period: cycles a bit."""
    rng = random.Random(seed)
    nb = nulls_before
    if fault == "nulls_17":
        nb = 17
    if fault == "no_null":
        nb = 0
    room = (cycles - start) // period + 2
    chars = char_strings(packets, nb, room // 8 + 2, fault)
    tail_at = 2 * nb + sum(len(data) + 1 for data, _ in packets) + 3   # an FCT after the packets
    bits = bit_string(chars, fault, tail_at)
    lines = ["pins 0 ff"]
    level = 0xFF
    events = []                              # (cycle, d, s)

    def put(c, d, s):
        events.append((c, d, s))

    if fault == "low_late":
        low_at = 101
    if split_fall:
        put(low_at, 0, 1)
        put(low_at + split_fall, 0, 0)
    else:
        put(low_at, 0, 0)
    if fault == "glitch_start":
        put(low_at + 300, 0, 1)
        put(low_at + 301, 0, 0)
    if fault == "start_early":
        start = 1099
    if fault == "start_late":
        start = 3001
    d = s = 0
    stop = cycles if fault != "stops" else start + period * (len(bits) // 2)
    late = rng.randrange(40, 200)
    if fault == "both_change":
        late = next(k for k in range(late, len(bits)) if bits[k] != bits[k - 1])
    for k, b in enumerate(bits):
        c = start + period * k + (jitter if k % 2 else 0)
        if fault == "late_2" and k == late:
            c += 2
        if fault == "early_2" and k == late:
            c -= 2
        if c >= stop:
            break
        if b != d:
            d = b
            if fault == "both_change" and k == late:
                s ^= 1
        else:
            s ^= 1
        if fault == "swap":
            put(c, s, d)
        else:
            put(c, d, s)
    for c, dd, ss in events:
        if c >= cycles:
            break
        new = (level & ~0x3) | dd | (ss << 1)
        if new != level:
            lines.append("pins %d %02x" % (c, new))
            level = new
    return "\n".join(lines) + "\n"


GOOD = {
    "ideal": {},
    "one NULL first": {"nulls_before": 1},
    "sixteen NULLs first": {"nulls_before": 16},
    "first bit at cycle 1100": {"start": 1100},
    "first bit at cycle 3000": {"start": 3000},
    "both low at cycle 100": {"low_at": 100},
    "Strobe falls 50 cycles after Data": {"split_fall": 50},
    "every other change 1 cycle late": {"jitter": 1},
}

BAD = {
    "one data bit flipped": {"fault": "bit_flip"},
    "data most significant bit first": {"fault": "msb_first"},
    "one parity bit wrong": {"fault": "parity"},
    "a parity bit wrong in a NULL after the packets": {"fault": "parity_tail"},
    "first NULL's parity 1": {"fault": "first_parity_1"},
    "no NULL first": {"fault": "no_null"},
    "17 NULLs first": {"fault": "nulls_17"},
    "a NULL inside a packet": {"fault": "null_inside"},
    "an FCT after the first packet": {"fault": "fct_between"},
    "EOP and EEP swapped in the first packet": {"fault": "wrong_end"},
    "no end marker on the last packet": {"fault": "no_end"},
    "the second packet missing": {"fault": "packet_missing"},
    "the first packet twice": {"fault": "packet_twice"},
    "one change 2 cycles late": {"fault": "late_2"},
    "one change 2 cycles early": {"fault": "early_2"},
    "bits of 6 cycles": {"period": 6},
    "bits of 4 cycles": {"period": 4},
    "both lines change on one bit": {"fault": "both_change"},
    "Data and Strobe swapped": {"fault": "swap"},
    "first bit at cycle 1099": {"fault": "start_early"},
    "first bit at cycle 3001": {"fault": "start_late"},
    "both low only at cycle 101": {"fault": "low_late"},
    "a glitch on Strobe before the first bit": {"fault": "glitch_start"},
    "the line stops half way": {"fault": "stops"},
    "every other change 2 cycles late": {"jitter": 2},
}
