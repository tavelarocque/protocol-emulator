#!/usr/bin/env python3
"""An ideal DShot600 transmitter, as a waveform: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_wave.py [--fault NAME] run ANY.s -tx FILE -cycles N [ignored ...]

and prints P0's changes in the simulator's format ("pins CYCLE XX"),
starting high at cycle 0 as a push-pull pin does after reset. The words it
takes are the task sheet's: one word per frame, bits 10..0 the value, bit 15
the telemetry bit. It reads them back in its own way (frames_of below) and
exits with an error, which the judge counts as a failure, if a word has any
of bits 14..11 set.

It is written apart from accept.py on purpose and works differently: it
computes the checksum by folding the 12 bits a nibble at a time from the
bottom (accept.py shifts the whole number), and it walks a clock forward bit
by bit placing each rise and fall (accept.py lists offsets from the frame's
start). If the two disagree, the self-test fails.

--fault breaks the waveform in one named way (FAULTS below), to show that
the judge fails what it should. A few names are not faults but waveforms at
the very edge of what the task sheet allows, which must still pass."""
import sys

BIT = 80                 # cycles a bit at 48 MHz and 600 kbit/s
T0H, T1H = 30, 60        # cycles high for a 0 and for a 1

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":        (True,  "ideal: P0 low at cycle 1, first frame at cycle 1000, pauses of 1000 cycles"),
    "jitter2":     (True,  "edges alternately 2 cycles early and 2 late (the limit)"),
    "pause240":    (True,  "pauses of exactly 240 cycles (the shortest allowed)"),
    "pause4800":   (True,  "pauses of exactly 4800 cycles (the longest allowed)"),
    "start480":    (True,  "first frame at cycle 480 (the earliest allowed)"),
    "start4800":   (True,  "first frame at cycle 4800 (the latest allowed)"),
    "low100":      (True,  "P0 driven low at cycle 100 (the limit)"),
    "flipbit":     (False, "one value bit of the last frame inverted, checksum made for the true value"),
    "flipboth":    (False, "one value bit of the last frame inverted, checksum made to match it"),
    "telemetry":   (False, "the telemetry bit of the last frame inverted, checksum to match"),
    "badcrc":      (False, "the checksum's lowest bit inverted in the last frame"),
    "nocrc":       (False, "checksum sent as 0000 in every frame"),
    "lsbfirst":    (False, "the 16 bits sent least significant bit first"),
    "bidir":       (False, "levels inverted (bidirectional DShot's idle-high line)"),
    "bit15":       (False, "15 bits a frame: the checksum's last bit left out"),
    "bit17":       (False, "17 bits a frame: a 0 bit added at the end"),
    "late3":       (False, "one fall in the first frame 3 cycles late"),
    "early3":      (False, "one rise in the first frame 3 cycles early"),
    "slow81":      (False, "bit periods of 81 cycles: the error adds up along a frame"),
    "fast64":      (False, "bit periods of 64 cycles (750 kbit/s), widths scaled"),
    "wide1":       (False, "a 1 high for 63 cycles"),
    "narrow0":     (False, "a 0 high for 27 cycles"),
    "pause239":    (False, "pauses of 239 cycles"),
    "pause4801":   (False, "pauses of 4801 cycles"),
    "start479":    (False, "first frame at cycle 479"),
    "start4801":   (False, "first frame at cycle 4801"),
    "low101":      (False, "P0 driven low at cycle 101"),
    "neverlow":    (False, "P0 left high from reset until 100 cycles before the first frame"),
    "endhigh":     (False, "the line left high after the last frame's last bit"),
    "tail":        (False, "a 1-cycle pulse 3000 cycles after the last frame"),
    "glitch":      (False, "a 1-cycle pulse in the middle of the pause after the first frame"),
    "dropframe":   (False, "the last frame is not sent"),
    "extraframe":  (False, "the last frame is sent twice"),
}


def crc4(value, telemetry):
    """Fold the 12 bits a nibble at a time, lowest nibble first."""
    v, c = value * 2 + telemetry, 0
    for _ in range(3):
        c ^= v % 16
        v //= 16
    return c


def bits_of(value, telemetry, fault="none", last=False):
    crc = crc4(value, telemetry)
    if last and fault == "flipbit":
        value ^= 0x020
    if last and fault == "flipboth":
        value ^= 0x020
        crc = crc4(value, telemetry)
    if last and fault == "telemetry":
        telemetry ^= 1
        crc = crc4(value, telemetry)
    if last and fault == "badcrc":
        crc ^= 1
    if fault == "nocrc":
        crc = 0
    bits = [(value >> (10 - i)) & 1 for i in range(11)] + [telemetry] + \
           [(crc >> (3 - i)) & 1 for i in range(4)]
    if fault == "lsbfirst":
        bits = bits[::-1]
    if fault == "bit15":
        bits = bits[:15]
    if fault == "bit17":
        bits = bits + [0]
    return bits


def toggles(frames, fault="none"):
    """The cycles at which P0 changes level, the reset fall included."""
    bit = {"slow81": 81, "fast64": 64}.get(fault, BIT)
    t0, t1 = (24, 48) if fault == "fast64" else (T0H, T1H)
    pause = {"pause240": 240, "pause4800": 4800, "pause239": 239, "pause4801": 4801}.get(fault, 1000)
    t = {"start480": 480, "start4800": 4800, "start479": 479, "start4801": 4801}.get(fault, 1000)
    frames = list(frames)
    if fault == "dropframe":
        frames = frames[:-1]
    if fault == "extraframe":
        frames = frames + [frames[-1]]
    out = [{"low100": 100, "low101": 101, "neverlow": t - 100}.get(fault, 1)]
    for index, (value, telemetry) in enumerate(frames):
        bits = bits_of(value, telemetry, fault, last=index == len(frames) - 1)
        mine = []
        start = t
        for b in bits:
            high = t1 if b else t0
            if fault == "wide1" and index == 0 and b == 1:
                high = 63
            if fault == "narrow0" and index == 0 and b == 0:
                high = 27
            mine += [t, t + high]
            t += bit
        if fault == "late3" and index == 0:
            mine[13] += 3                       # a fall (odd index)
        if fault == "early3" and index == 0:
            mine[14] -= 3                       # a rise (even index)
        if fault == "jitter2":
            mine = mine[:1] + [c + (2 if n % 2 else -2) for n, c in enumerate(mine[1:])]
        if fault == "endhigh" and index == len(frames) - 1:
            mine = mine[:-1]
        out += mine
        t = start + len(bits) * bit
        if fault == "glitch" and index == 0:
            out += [t + pause // 2, t + pause // 2 + 1]
        t += pause
    if fault == "tail":
        out += [t + 2000, t + 2001]
    return out


def pins_text(frames, cycles, fault="none"):
    """What pe_sim would print: P0 high at cycle 0, then every change."""
    lines = ["pins 0 ff"]
    level = 1
    if fault == "bidir":
        # idle high: no reset fall, and each frame's levels inverted
        for c in toggles(frames)[1:]:
            level ^= 1
            if c < cycles:
                lines.append("pins %d %02x" % (c, 0xFE | level))
        return "\n".join(lines) + "\n"
    for c in sorted(toggles(frames, fault)):
        level ^= 1
        if c < cycles:
            lines.append("pins %d %02x" % (c, 0xFE | level))
    return "\n".join(lines) + "\n"


def frames_of(words):
    """The frames a word stream asks for, by the task sheet's rules."""
    out = []
    for w in words:
        if w & 0x7800 or w >> 16:
            raise ValueError("word 0x%04x has a bit set outside bits 15 and 10..0" % w)
        out.append((w & 0x7FF, w >> 15))
    if not out:
        raise ValueError("no words")
    return out


def main(argv):
    fault = "none"
    if argv[:1] == ["--fault"]:
        fault, argv = argv[1], argv[2:]
    if fault not in FAULTS or argv[:1] != ["run"] or "-tx" not in argv or "-cycles" not in argv:
        sys.stderr.write(__doc__)
        return 2
    with open(argv[argv.index("-tx") + 1]) as f:
        words = [int(line, 0) for line in f if line.strip()]
    cycles = int(argv[argv.index("-cycles") + 1])
    try:
        frames = frames_of(words)
    except ValueError as e:
        sys.stderr.write("ideal_wave: the TX words are not the task sheet's: %s\n" % e)
        return 3
    sys.stdout.write(pins_text(frames, cycles, fault))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
