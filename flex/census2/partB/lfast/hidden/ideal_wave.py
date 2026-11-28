#!/usr/bin/env python3
"""An ideal LFAST sender of SIPI frames, as a waveform: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_wave.py [--fault NAME] run ANY.s -tx FILE -cycles N [ignored ...]

and prints P0's changes in the simulator's format ("pins CYCLE XX"),
starting high at cycle 0 as a push-pull pin does after reset. The words it
takes are the task sheet's: a command word, then the address and data words
the command has. It reads them back into frames in its own way (frames_of
below, written apart from accept.py's tx_words) and exits with an error,
which the judge counts as a failure, if the stream is not what the sheet
says: an unknown command, a bit set in bits 15..10 of a command word, or a
frame cut short.

It is written apart from accept.py on purpose, and works differently: its
CRC is Python's binascii.crc_hqx (accept.py's is a bit loop), it builds the
frame as one integer and walks it bit by bit, and it places a change
wherever the level of the next bit differs from the line's, where accept.py
lists levels and finds where neighbours differ. If the two disagree, the
self-test fails.

--fault breaks the waveform in one named way (FAULTS below), to show that
the judge fails what it should. A few names are not faults but waveforms at
the very edge of what the task sheet allows, which must still pass."""
import sys
from binascii import crc_hqx

BIT = 10            # cycles a bit at 50 MHz and 5 Mbit/s

# command code: (address words, data words)
WORDS_AFTER = {0x00: (2, 0), 0x01: (2, 0), 0x02: (2, 0),
               0x04: (2, 2), 0x05: (2, 2), 0x06: (2, 2),
               0x0C: (0, 0), 0x12: (0, 0), 0x17: (0, 16)}
SIZE_CODE = {4: 1, 8: 2, 12: 3, 36: 7}

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":        (True,  "ideal: P0 low at cycle 1, first frame at cycle 1000, gaps of 300 cycles"),
    "jitter1":     (True,  "every change after a frame's first bit 1 cycle early or late, in turn (the limit)"),
    "gap200":      (True,  "gaps of exactly 200 cycles (the limit)"),
    "gap2000":     (True,  "gaps of exactly 2000 cycles (the limit)"),
    "start200":    (True,  "first frame at cycle 200 (the earliest allowed)"),
    "start5000":   (True,  "first frame at cycle 5000 (the limit)"),
    "low100":      (True,  "P0 driven low at cycle 100 (the limit)"),
    "flipbit":     (False, "one data bit of the last frame inverted after its CRC was made"),
    "crcxmodem":   (False, "the CRC started from 0 instead of 0xFFFF"),
    "crcswap":     (False, "the CRC's two bytes sent low byte first"),
    "crcwide":     (False, "the CRC computed over the LFAST header too"),
    "lsbfirst":    (False, "every byte sent least significant bit first"),
    "inverted":    (False, "the whole line inverted: idle high"),
    "badsync":     (False, "sync pattern 0xA84A, not 0xA84B"),
    "hdrsize":     (False, "the LFAST header always says 12 bytes"),
    "chtype":      (False, "LFAST channel type 0101 (data channel B)"),
    "cts1":        (False, "CTS bit 1"),
    "sleep1":      (False, "sleep bit 1"),
    "chanpos":     (False, "the SIPI channel not shifted: in bits 1..0 of the header"),
    "late2":       (False, "one change 2 cycles late"),
    "early2":      (False, "one change 2 cycles early"),
    "firstbit11":  (False, "every frame's first bit 11 cycles long, the rest in place"),
    "slow11":      (False, "bits of 11 cycles: 4.55 Mbit/s"),
    "gap199":      (False, "gaps of 199 cycles"),
    "gap2001":     (False, "gaps of 2001 cycles"),
    "start199":    (False, "first frame at cycle 199"),
    "start5001":   (False, "first frame at cycle 5001"),
    "low101":      (False, "P0 driven low at cycle 101"),
    "neverlow":    (False, "P0 left high from reset until 50 cycles before the first frame"),
    "tail":        (False, "a 1-cycle pulse 1000 cycles after the last frame"),
    "glitch":      (False, "a 1-cycle pulse in the first frame's gap or tail"),
    "nocrc":       (False, "the last frame's CRC left out"),
    "dropmsg":     (False, "the last frame is not sent"),
    "extramsg":    (False, "the last frame is sent twice"),
}


def frames_of(words):
    """[(command, tag, channel, address bytes, data bytes)] by the sheet."""
    out, i = [], 0
    while i < len(words):
        w = words[i]
        if w >> 10:
            raise ValueError("command word 0x%04x has a bit above bit 9 set" % w)
        command, tag, channel = w & 0x1F, (w >> 5) & 7, (w >> 8) & 3
        if command not in WORDS_AFTER:
            raise ValueError("unknown command 0x%02x" % command)
        na, nd = WORDS_AFTER[command]
        rest = words[i + 1:i + 1 + na + nd]
        if len(rest) != na + nd:
            raise ValueError("the last frame is cut short")
        as_bytes = [b for x in rest for b in (x >> 8, x & 0xFF)]
        out.append((command, tag, channel, as_bytes[:2 * na], as_bytes[2 * na:]))
        i += 1 + na + nd
    if not out:
        raise ValueError("no words")
    return out


def frame_value(frame, fault, last):
    """(the frame's bits as one integer, number of bits), first bit on top."""
    command, tag, channel, addr, data = frame
    hdr = [(tag << 5) | command, channel if fault == "chanpos" else channel << 1]
    body = hdr + addr + data
    size = {"hdrsize": 3}.get(fault, SIZE_CODE[len(body) + 2])
    lfast_hdr = (size << 5) | ((5 if fault == "chtype" else 4) << 1) | (fault == "cts1")
    crc = crc_hqx(bytes(([lfast_hdr] if fault == "crcwide" else []) + body),
                  0 if fault == "crcxmodem" else 0xFFFF)
    if fault == "flipbit" and last:
        body[-1] ^= 0x10
    tail = [] if fault == "nocrc" and last else \
        ([crc & 0xFF, crc >> 8] if fault == "crcswap" else [crc >> 8, crc & 0xFF])
    payload = body + tail
    if fault == "lsbfirst":
        payload = [int("{:08b}".format(b)[::-1], 2) for b in payload]
    value, n = (0xA84A if fault == "badsync" else 0xA84B), 16
    for byte in [lfast_hdr] + payload:
        value, n = (value << 8) | byte, n + 8
    value, n = (value << 1) | (fault == "sleep1"), n + 1
    return value, n


def toggles(frames, fault="none"):
    """The cycles at which P0 changes level, the reset fall included."""
    bit = 11 if fault == "slow11" else BIT
    gap = {"gap200": 200, "gap2000": 2000, "gap199": 199, "gap2001": 2001}.get(fault, 300)
    t = {"start200": 200, "start5000": 5000, "start199": 199, "start5001": 5001}.get(fault, 1000)
    frames = list(frames)
    if fault == "dropmsg":
        frames = frames[:-1]
    if fault == "extramsg":
        frames = frames + [frames[-1]]
    low_at = {"low100": 100, "low101": 101, "neverlow": t - 50}.get(fault, 1)
    out = [low_at]
    for index, frame in enumerate(frames):
        value, n = frame_value(frame, fault, index == len(frames) - 1)
        mine, high = [], False
        for k in range(n):
            b = (value >> (n - 1 - k)) & 1
            if b != high:
                mine.append(t + k * bit)
                high = b
        if high:
            mine.append(t + n * bit)          # back to idle low after the frame
        if fault == "firstbit11":
            mine[1] += 1
        if fault == "jitter1":
            mine = mine[:2] + [c + (1 if j % 2 else -1) for j, c in enumerate(mine[2:])]
        middle = len(mine) // 2
        if fault == "late2" and index == 0:
            mine[middle] += 2
        if fault == "early2" and index == 0:
            mine[middle] -= 2
        out += mine
        t += n * bit
        if fault == "glitch" and index == 0:
            out += [t + 100, t + 101]
        t += gap
    if fault == "tail":
        out += [t + 1000, t + 1001]
    return out


def pins_text(frames, cycles, fault="none"):
    """What pe_sim would print: P0 high at cycle 0, then every change."""
    lines, level = ["pins 0 ff"], 1
    changes = toggles(frames, fault)
    if fault == "inverted":
        changes = changes[1:]           # idle high: never the reset fall
        level = 0                       # the uninverted level before the first frame
    for c in changes:
        level ^= 1
        if c < cycles:
            lines.append("pins %d %02x" % (c, 0xFE | (level ^ (fault == "inverted"))))
    return "\n".join(lines) + "\n"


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
