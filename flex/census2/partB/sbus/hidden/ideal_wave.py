#!/usr/bin/env python3
"""An ideal SBUS transmitter, as a waveform: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_wave.py [--fault NAME] run ANY.s -tx FILE -cycles N [ignored ...]

and prints P0's changes in the simulator's format ("pins CYCLE XX"),
starting high at cycle 0 as a push-pull pin does after reset. The words it
takes are the task sheet's: per frame 16 channel words and one flags word.
It reads them back into frames in its own way (frames_of below, written
apart from accept.py's tx_words) and exits with an error, which the judge
counts as a failure, if the stream is not what the sheet says: a word with
a bit set that the sheet says is 0, or a frame left incomplete.

It is written apart from accept.py on purpose, and works differently: it
packs the channels as one big integer and cuts bytes from it, counts parity
with bin().count, and walks the bits keeping the line level, recording a
toggle where the level must change, where accept.py lists the bits of a
field and compares neighbouring wire levels. If the two disagree, the
self-test fails.

--fault breaks the waveform in one named way (FAULTS below), to show that
the judge fails what it should. A few names are not faults but waveforms at
the very edge of what the task sheet allows, which must still pass."""
import sys

BIT = 100          # cycles a bit at 10 MHz and 100000 bit/s

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":        (True,  "ideal: P0 low at cycle 1, first frame at cycle 8000, frames every 100000 cycles"),
    "jitter2":     (True,  "every other transition 2 cycles late, the rest 2 early (the limit)"),
    "period70000": (True,  "frames every 70000 cycles (7 ms, the limit)"),
    "period140000": (True, "frames every 140000 cycles (14 ms, the limit)"),
    "uneven":      (True,  "frame periods alternating 70000 and 140000"),
    "start5000":   (True,  "first frame at cycle 5000 (the earliest allowed)"),
    "start70000":  (True,  "first frame at cycle 70000 (the limit)"),
    "low100":      (True,  "P0 driven low at cycle 100 (the limit)"),
    "flipbit":     (False, "one channel bit of the last frame inverted, parity made to match"),
    "badparity":   (False, "one parity bit of the last frame inverted"),
    "oddparity":   (False, "odd parity on every byte"),
    "noparity":    (False, "no parity bit (11-bit bytes)"),
    "onestop":     (False, "one stop bit (11-bit bytes)"),
    "msbfirst":    (False, "bytes sent most significant bit first"),
    "chanmsb":     (False, "each channel packed most significant bit first"),
    "flagswap":    (False, "frame lost and failsafe in each other's bits"),
    "header00":    (False, "header 0x00 instead of 0x0F"),
    "footer04":    (False, "footer 0x04 instead of 0x00"),
    "nofooter":    (False, "24 bytes, no footer"),
    "upright":     (False, "the line not inverted: idle high, start bit low"),
    "late3":       (False, "one transition 3 cycles late"),
    "early3":      (False, "one transition 3 cycles early"),
    "slow101":     (False, "bits of 101 cycles: the error adds up along a frame"),
    "fast98":      (False, "bits of 98 cycles"),
    "gap1bit":     (False, "one bit time of idle between bytes 11 and 12"),
    "gap13bits":   (False, "13 bit times of idle between bytes 11 and 12"),
    "period69999": (False, "frames every 69999 cycles"),
    "period140001": (False, "frames every 140001 cycles"),
    "start4999":   (False, "first frame at cycle 4999"),
    "start70001":  (False, "first frame at cycle 70001"),
    "low101":      (False, "P0 driven low at cycle 101"),
    "tail":        (False, "a 1-cycle pulse 20000 cycles after the last frame"),
    "glitch":      (False, "a 1-cycle pulse between the first frame and the next"),
    "dropframe":   (False, "the last frame is not sent"),
    "extraframe":  (False, "the last frame is sent twice"),
}


def sbus_bytes(channels, flags, fault):
    """Header, 22 packed bytes, flags, footer: by one big integer."""
    big = 0
    for k, v in enumerate(channels):
        if fault == "chanmsb":
            v = int(format(v, "011b")[::-1], 2)
        big |= v << (11 * k)
    data = [(big >> (8 * i)) & 0xFF for i in range(22)]
    lost, safe = flags[2], flags[3]
    if fault == "flagswap":
        lost, safe = safe, lost
    flag_byte = flags[0] | flags[1] << 1 | lost << 2 | safe << 3
    header = 0x00 if fault == "header00" else 0x0F
    footer = [] if fault == "nofooter" else [0x04 if fault == "footer04" else 0x00]
    return [header] + data + [flag_byte] + footer


def wire_bits(bs, fault, last):
    """Wire levels, bit by bit, of a frame's bytes (1 = P0 high)."""
    out = []
    for n, b in enumerate(bs):
        if fault == "gap13bits" and n == 12:
            out += [None] * 13
        if fault == "gap1bit" and n == 12:
            out += [None]
        order = range(7, -1, -1) if fault == "msbfirst" else range(8)
        logical = [0] + [(b >> k) & 1 for k in order]
        par = bin(b).count("1") % 2
        if fault == "oddparity":
            par ^= 1
        if fault == "badparity" and last and n == 5:
            par ^= 1
        if fault != "noparity":
            logical.append(par)
        logical += [1] if fault == "onestop" else [1, 1]
        out += [(l if fault == "upright" else 1 - l) for l in logical]
    idle = 1 if fault == "upright" else 0
    return [idle if x is None else x for x in out]


def toggles(frames, fault="none"):
    """(level at cycle 0, the cycles at which P0 changes level)."""
    bit = {"slow101": 101, "fast98": 98}.get(fault, BIT)
    period = {"period70000": 70000, "period140000": 140000, "period69999": 69999,
              "period140001": 140001}.get(fault, 100000)
    t = {"start5000": 5000, "start70000": 70000, "start4999": 4999,
         "start70001": 70001}.get(fault, 8000)
    frames = [(list(c), list(f)) for c, f in frames]
    if fault == "flipbit":
        frames[-1][0][7] ^= 0x10
    if fault == "dropframe":
        frames = frames[:-1]
    if fault == "extraframe":
        frames = frames + [frames[-1]]
    idle = 1 if fault == "upright" else 0
    out = [] if fault == "upright" else [{"low100": 100, "low101": 101}.get(fault, 1)]
    for index, (channels, flags) in enumerate(frames):
        bits = wire_bits(sbus_bytes(channels, flags, fault), fault, index == len(frames) - 1)
        mine, level = [], idle
        for i, b in enumerate(bits):
            if b != level:
                mine.append(t + i * bit)
                level = b
        if level != idle:
            mine.append(t + len(bits) * bit)
        middle = len(mine) // 2
        if fault == "late3" and index == 0:
            mine[middle] += 3
        if fault == "early3" and index == 0:
            mine[middle] -= 3
        if fault == "jitter2":
            mine = mine[:1] + [c + (2 if n % 2 else -2) for n, c in enumerate(mine[1:])]
        out += mine
        if fault == "glitch" and index == 0:
            out += [t + 50000, t + 50001]
        if fault == "uneven":
            t += 70000 if index % 2 == 0 else 140000
        else:
            t += period
    if fault == "tail":
        out += [t - period + 50000, t - period + 50001]
    return out


def pins_text(frames, cycles, fault="none"):
    """What pe_sim would print: P0 high at cycle 0, then every change."""
    level = 1
    lines = ["pins 0 ff"]
    for c in toggles(frames, fault):
        level ^= 1
        if c < cycles:
            lines.append("pins %d %02x" % (c, 0xFE | level))
    return "\n".join(lines) + "\n"


def frames_of(words):
    """The frames a word stream asks for, by the task sheet's rules."""
    if not words or len(words) % 17:
        raise ValueError("%d words is not a whole number of 17-word frames" % len(words))
    out = []
    for i in range(0, len(words), 17):
        channels, fw = words[i:i + 16], words[i + 16]
        for w in channels:
            if w & ~0x7FF:
                raise ValueError("channel word 0x%04x has a bit above bit 10 set" % w)
        if fw & ~0xF:
            raise ValueError("flags word 0x%04x has a bit above bit 3 set" % fw)
        out.append((channels, [fw & 1, fw >> 1 & 1, fw >> 2 & 1, fw >> 3 & 1]))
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
