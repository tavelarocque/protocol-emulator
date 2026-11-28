#!/usr/bin/env python3
"""An ideal caliper data port, as a waveform: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_wave.py [--fault NAME] run ANY.s -tx FILE -cycles N [ignored ...]

and prints the changes of P0 (CLK) and P1 (DATA) in the simulator's format
("pins CYCLE XX", the other six bits left at 1 as after reset), starting
with both high at cycle 0 as push-pull pins are after reset. The words it
takes are the task sheet's: per reading, the magnitude, then a flags word
(bit 0 negative, bit 1 inches). It reads them back in its own way and exits
with an error, which the judge counts as a failure, if the stream is not
what the sheet says (an odd number of words, a flags word with other bits
set).

It is written apart from accept.py on purpose, and works differently: it
packs each reading into one 24-bit number (magnitude | sign << 20 | inch
<< 23) and shifts it out from the bottom, where accept.py lists the bits.

--fault breaks the waveform in one named way (FAULTS below), to show that
the judge fails what it should. A few names are not faults but waveforms at
the very edge of what the task sheet allows, which must still pass."""
import sys

BIT, LOW = 650, 325
START = 5000          # ideal first CLK fall
PERIOD = 1_000_000    # ideal first fall to first fall
DATA_AT = 100         # ideal DATA change, cycles after the CLK fall

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":        (True,  "ideal: first packet at cycle 5000, one every 1,000,000 cycles, DATA 100 cycles after each fall"),
    "jitter2":     (True,  "every CLK edge 2 cycles off its place, alternately late and early (the limit)"),
    "dataearly":   (True,  "DATA changes 25 cycles after the CLK fall (the earliest allowed)"),
    "datalate":    (True,  "DATA changes 100 cycles before the CLK rise (the latest allowed)"),
    "per990000":   (True,  "packets 990,000 cycles apart (the limit)"),
    "per1010000":  (True,  "packets 1,010,000 cycles apart (the limit)"),
    "first1":      (True,  "first packet's first fall at cycle 1"),
    "first1M":     (True,  "first packet's first fall at cycle 1,000,000 (the limit)"),
    "flipbit":     (False, "one magnitude bit of the last packet inverted"),
    "flipsign":    (False, "the sign bit of the last packet inverted"),
    "flipinch":    (False, "the inch bit of the last packet inverted"),
    "msbfirst":    (False, "the magnitude sent most significant bit first"),
    "reserved":    (False, "reserved bit 16 set to 1 in every packet (the decoder ignores it)"),
    "signbit21":   (False, "the sign sent in bit 21 instead of bit 20"),
    "datainvert":  (False, "DATA inverted"),
    "clkinvert":   (False, "CLK idles low and pulses high (DATA read at the end of each low half)"),
    "bits23":      (False, "the last packet has 23 bits"),
    "bits25":      (False, "the last packet has 25 bits"),
    "late3":       (False, "one CLK rise 3 cycles late"),
    "early3":      (False, "one CLK fall 3 cycles early"),
    "slow651":     (False, "bits of 651 cycles: the error adds up along a packet"),
    "fast600":     (False, "bits of 600 cycles"),
    "duty":        (False, "CLK low 300 cycles and high 350 in every bit"),
    "datafall":    (False, "DATA changes in the same cycle as the CLK fall"),
    "data24":      (False, "DATA changes 24 cycles after the CLK fall"),
    "data99":      (False, "DATA changes 99 cycles before the CLK rise"),
    "datahigh":    (False, "DATA changes while CLK is high, 100 cycles after the rise before its bit"),
    "glitch":      (False, "a DATA pulse of 20 cycles inside one low phase, level right at the rise"),
    "datagap":     (False, "DATA changes between two packets"),
    "datastart":   (False, "DATA driven low before the first packet"),
    "per989999":   (False, "packets 989,999 cycles apart"),
    "per1010001":  (False, "packets 1,010,001 cycles apart"),
    "first1M1":    (False, "first packet's first fall at cycle 1,000,001"),
    "missing":     (False, "the last reading never sent"),
    "repeat":      (False, "the first reading sent twice"),
    "stray":       (False, "a stray CLK pulse 500,000 cycles after the last packet"),
}


def readings_of(words):
    if len(words) % 2:
        sys.exit("ideal_wave: odd number of words")
    out = []
    for i in range(0, len(words), 2):
        mag, flags = words[i], words[i + 1]
        if not 0 <= mag <= 0xFFFF or flags & ~3:
            sys.exit("ideal_wave: bad words %r %r" % (mag, flags))
        out.append((mag, flags & 1, (flags >> 1) & 1))
    return out


def packed(reading, fault):
    mag, neg, inch = reading
    if fault == "msbfirst":
        mag = int("{:016b}".format(mag)[::-1], 2)
    word = mag | (neg << (21 if fault == "signbit21" else 20)) | (inch << 23)
    if fault == "reserved":
        word |= 1 << 16
    return word


def waveform(readings, fault):
    """[(cycle, clk, data)] at every cycle either line is set (repeats allowed)."""
    if fault == "missing":
        readings = readings[:-1]
    if fault == "repeat":
        readings = readings[:1] + readings
    period = {"per990000": 990_000, "per1010000": 1_010_000,
              "per989999": 989_999, "per1010001": 1_010_001}.get(fault, PERIOD)
    start = {"first1": 1, "first1M": 1_000_000, "first1M1": 1_000_001}.get(fault, START)
    bit = {"slow651": 651, "fast600": 600}.get(fault, BIT)
    low = 300 if fault == "duty" else LOW * bit // BIT
    data_at = {"dataearly": 25, "datalate": low - 100, "datafall": 0,
               "data24": 24, "data99": low - 99}.get(fault, DATA_AT)
    idle = 0 if fault == "clkinvert" else 1
    ev = [(0, 1, 1)]
    if idle == 0:
        ev.append((1, 0, None))
    data = 1
    moved = False
    if fault == "datastart":
        ev.append((start - 1000, None, 0))
        data = 0
    edge_no = 0
    for j, reading in enumerate(readings):
        word = packed(reading, fault)
        nbits = 24
        last = j == len(readings) - 1
        if last and fault == "bits23":
            nbits = 23
        if last and fault == "bits25":
            nbits = 25
        if last and fault in ("flipbit", "flipsign", "flipinch"):
            word ^= 1 << {"flipbit": 5, "flipsign": 20, "flipinch": 23}[fault]
        t0 = start + period * j
        for k in range(nbits):
            b = (word >> k) & 1
            if fault == "datainvert":
                b ^= 1
            f, r = t0 + bit * k, t0 + bit * k + low
            if fault == "jitter2":
                f += 2 if edge_no % 2 else -2
                r += -2 if edge_no % 2 else 2
                if k == 0:
                    f = t0
            edge_no += 1
            if fault == "late3" and last and k == 10:
                r += 3
            if fault == "early3" and last and k == 10:
                f -= 3
            ev.append((f, 1 - idle, None))
            if fault == "datahigh" and last and k >= 1 and b != data and not moved:
                ev.append((f - LOW + 100, None, b))
                moved = True
            elif b != data:
                ev.append((f + data_at, None, b))
            if fault == "glitch" and last and k == 3:
                ev.append((f + 150, None, 1 - b))
                ev.append((f + 170, None, b))
            data = b
            ev.append((r, idle, None))
        if fault == "datagap" and j == 0 and len(readings) > 1:
            ev.append((t0 + period // 2, None, 1 - data))
            data = 1 - data
    if fault == "stray":
        end = start + period * (len(readings) - 1) + 24 * bit + 500_000
        ev += [(end, 1 - idle, None), (end + LOW, idle, None)]
    return ev


def main(argv):
    fault = "none"
    if argv[:1] == ["--fault"]:
        fault, argv = argv[1], argv[2:]
    if fault not in FAULTS:
        sys.exit("ideal_wave: unknown fault %s" % fault)
    tx, cycles = None, 100_000
    for i, a in enumerate(argv):
        if a == "-tx":
            tx = argv[i + 1]
        if a == "-cycles":
            cycles = int(argv[i + 1])
    words = []
    if tx:
        with open(tx) as f:
            words = [int(l, 0) for l in f.read().split()]
    ev = waveform(readings_of(words), fault)
    clk, data = None, None
    state = {}
    for c, k, d in sorted(ev, key=lambda e: e[0]):
        cur = state.get(c, (None, None))
        state[c] = (k if k is not None else cur[0], d if d is not None else cur[1])
    for c in sorted(state):
        if c >= cycles:
            break
        k, d = state[c]
        clk = k if k is not None else clk
        data = d if d is not None else data
        v = 0xFC | clk | (data << 1)
        if c == 0 or v != last:
            print("pins %d %02x" % (c, v))
        last = v
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
