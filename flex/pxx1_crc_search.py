#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Can any setting of the chip's CRC register compute FrSky PXX1's CRC?

FrSky's CRC (flex/census2/pxx1/TASK.md) is computed a byte at a time:

    crc = ((crc << 8) & 0xFFFF) XOR T[((crc >> 8) XOR byte) & 0xFF]

where T is the table of the reflected CRC-16 with polynomial 0x8408, used
with a left shift. The chip's CRC register (docs/isa.md, "The CRC register")
takes one bit per OUT: if the bit differs from the register's bit 0, the
register shifts right and the polynomial is added; otherwise it only shifts.

Both are linear and start from 0, so they agree on every frame if they agree
on a handful of random ones. This tries every 16-bit polynomial, with each
byte fed most or least significant bit first, and the register's value
taken as it is or with its 16 bits reversed (the order a program could send
it in). It prints every setting that matches FrSky's CRC on all the random
frames; at the time of writing there is none, which is what flex/COVERAGE.md
reports. It takes a few seconds.
"""

import random


def frsky_table():
    table = []
    for v in range(256):
        c = v
        for _ in range(8):
            c = (c >> 1) ^ 0x8408 if c & 1 else c >> 1
        table.append(c)
    return table


T = frsky_table()


def frsky(frame):
    crc = 0
    for byte in frame:
        crc = ((crc << 8) & 0xFFFF) ^ T[((crc >> 8) ^ byte) & 0xFF]
    return crc


def register(frame, poly, msb_first):
    r = 0
    for byte in frame:
        for k in range(8):
            bit = (byte >> (7 - k)) & 1 if msb_first else (byte >> k) & 1
            r = (r >> 1) ^ poly if bit != (r & 1) else r >> 1
    return r


def reverse16(x):
    return int(f"{x:016b}"[::-1], 2)


def main():
    rng = random.Random(1)
    frames = [[rng.randrange(256) for _ in range(16)] for _ in range(6)]
    want = [frsky(f) for f in frames]
    # The task sheet's first worked example, as a check of frsky() itself.
    example = bytes.fromhex("03000000044000044000044000044000")
    assert frsky(example) == 0x21A3, hex(frsky(example))
    matches = []
    for poly in range(1, 1 << 16):
        for msb_first in (False, True):
            first = register(frames[0], poly, msb_first)
            for name, read in (("as is", lambda x: x), ("reversed", reverse16)):
                if read(first) != want[0]:
                    continue
                if all(read(register(f, poly, msb_first)) == w for f, w in zip(frames, want)):
                    matches.append((hex(poly), "MSB first" if msb_first else "LSB first", name))
    print(f"settings tried: {2 * 2 * ((1 << 16) - 1)}; matching FrSky's CRC: {len(matches)}")
    for m in matches:
        print(m)


if __name__ == "__main__":
    main()
