#!/usr/bin/env python3
# Untested on hardware: no chip exists yet. Checked in simulation only.
# SPDX-License-Identifier: Apache-2.0
"""Capture one bring-up step or judge a saved sigrok session or VCD."""

import argparse
from pathlib import Path
import subprocess
import sys

# Sample rate, sample count, last D channel and trigger. Keep 1% before the
# edge so the decoder sees idle. The longer windows allow slow SPI writes.
SETTINGS = {
    "uart": (2_000_000, 500_000, 0, "D0=f"),
    "sbus": (2_000_000, 4_000_000, 0, "D0=r"),
    "can": (2_000_000, 2_000_000, 1, "D1=f"),
    "ws": (12_000_000, 12_000, 0, "D0=r"),
    "midi": (1_000_000, 250_000, 0, "D0=f"),
    "spi": (8_000_000, 2_000_000, 3, "D3=f"),
    "four": (8_000_000, 160_000, 6, "D0=f"),
}
UART = "uart=rx-data:rx-warnings:rx-break:rx-parity-err"
SPI = "spi:clk=D0:mosi=D1:miso=D2:cs=D3:cpol=0:cpha=0"
SBUS = bytes.fromhex("0fe0e32e2bc0377156800f7cb00419f8c0073ef0810f7c0000")


def acquire(demo, path, driver="fx2lafw"):
    rate, count, last, trigger = SETTINGS[demo]
    channels = ",".join(f"D{i}" for i in range(last + 1))
    subprocess.run(["sigrok-cli", "-d", driver, "-c", f"samplerate={rate}:captureratio=1",
                    "-C", channels, "-t", trigger, "--samples", str(count),
                    "-O", "srzip", "-o", str(path)], check=True)


def decode(path, decoder, annotations):
    cmd = ["sigrok-cli", "-i", str(path)]
    if Path(path).suffix.lower() == ".vcd":
        cmd += ["-I", "vcd"]
    out = subprocess.run(cmd + ["-P", decoder, "-A", annotations,
                                "--protocol-decoder-samplenum"],
                         text=True, stdout=subprocess.PIPE, check=True)
    rows = []
    for line in out.stdout.splitlines():
        prefix, text = line.split(": ", 1)
        span, source = prefix.split()
        start, end = map(int, span.split("-"))
        rows.append((start, end, source.split("-")[0], text.strip()))
    return rows


def _expect(label, got, want):
    if got != want:
        for i, (a, b) in enumerate(zip(got, want)):
            if a != b:
                raise ValueError(f"{label} annotation {i}: got {a!r}, expected {b!r}")
        raise ValueError(f"{label}: got {len(got)} annotations, expected {len(want)}")


def _texts(rows):
    return [r[3] for r in rows]


def _uart(path, data):
    rows = decode(path, "uart:rx=D0:baudrate=115200", UART)
    _expect("UART", _texts(rows), [f"{b:02X}" for b in data])
    return rows


def _midi(path, pin, both):
    rows = decode(path, f"uart:rx=D{pin}:baudrate=31250,midi", UART + ",midi")
    data = ["90", "3C", "64"]
    notes = ["Channel 1: note on (note = 60 'C4', velocity = 100)"]
    if both:
        data += ["80", "3C", "00"]
        notes.append("Channel 1: note off (note = 60 'C4', velocity = 0)")
    _expect("MIDI bytes", [t for _, _, src, t in rows if src == "uart"], data)
    _expect("MIDI", [t for _, _, src, t in rows if src == "midi"], notes)
    return rows


def _sbus(path):
    rows = decode(path, "uart:rx=D0:baudrate=100000:parity=even:stop_bits=2.0:invert_rx=yes",
                  UART)
    expected = [f"{b:02X}" for b in SBUS] * 3
    expected[31:32] = ["3F", "Parity error"]
    _expect("SBUS", _texts(rows), expected)
    # Locate the error independently in sample time. The annotation for a
    # data byte spans eight bit times and starts one bit after its start bit.
    data = rows[:32] + rows[33:]
    bit = (data[25][1] - data[25][0]) / 8
    if bit <= 0 or abs(rows[32][0] - data[25][0] - 80 * bit) > bit:
        raise ValueError("SBUS parity error outside wire bit 81")
    for i in range(1, 75):
        gap = data[i][0] - data[i - 1][0]
        if (i % 25 and abs(gap - 12 * bit) > bit / 2) or (not i % 25 and gap < 13 * bit):
            raise ValueError(f"SBUS unexpected spacing at byte {i}")
    return "SBUS clean, byte 6 37->3F parity error at bit 81, clean"


def _crc15(ident, data):
    # Standard CAN data frame, SOF through payload, before bit stuffing.
    bits = f"0{ident:011b}000{len(data):04b}" + "".join(f"{b:08b}" for b in data)
    crc = 0
    for bit in bits:
        feedback = (crc >> 14) ^ int(bit)
        crc = (crc << 1) & 0x7FFF
        if feedback:
            crc ^= 0x4599
    return crc


def _can(path):
    fields = _texts(decode(path, "can:can_rx=D1:nominal_bitrate=62500", "can=fields:warnings"))
    # libsigrokdecode prints the received CRC without checking it.
    computed = []
    for i, middle in enumerate((2, 6, 2)):
        frame = fields[i * 14:(i + 1) * 14]
        _expect(f"CAN frame {i}", frame, [
            "Start of frame", "Identifier: 291 (0x123)",
            "Identifier extension bit: standard frame", "Reserved bit 0: 0",
            "Remote transmission request: data frame", "Data length code: 3",
            "Data byte 0: 0x01", f"Data byte 1: 0x{middle:02x}", "Data byte 2: 0x03",
            "CRC-15 sequence: 0x1cb9", "CRC delimiter: 1", "ACK slot: NACK",
            "ACK delimiter: 1", "End of frame"])
        computed.append(_crc15(0x123, [int(t.split()[-1], 16) for t in frame[6:9]]))
    _expect("CAN trailing fields", fields[42:], [])
    _expect("computed CRC", computed, [0x1CB9, 0x428A, 0x1CB9])
    return "CAN clean CRC, byte 1 02->06 CRC 1CB9 vs 428A, clean CRC. No ACK x3"


def _four(path):
    uart = _uart(path, b"UA")
    midi = _midi(path, 1, False)
    wiegand = decode(path, "wiegand:d0=D2:d1=D3:bitwidth_ms=1", "wiegand=state")
    _expect("Wiegand", _texts(wiegand), ["8 bits 10100101"])
    audio = decode(path, "i2s:sck=D4:ws=D5:sd=D6", "i2s")
    _expect("I2S", _texts(audio), ["Left channel: 00001234", "Right channel: 0000abcd",
                                   "Left channel: 00000000"])
    # The eight Wiegand pulses start later. Check that all three shorter
    # streams start together and that Wiegand overlaps the MIDI burst.
    if not (uart[0][0] < midi[0][0] < audio[-1][1] and
            audio[0][0] < uart[0][0] and uart[0][0] < wiegand[0][0] < midi[-1][1]):
        raise ValueError("four streams do not overlap as expected")
    return "UART 55 41, MIDI note 60, Wiegand A5, I2S 1234 ABCD"


def judge(demo, path, jedec=b"\xff\xff\xff"):
    """Return the verdict text. A mismatch raises ValueError."""
    if demo == "uart":
        _uart(path, b"hello")
        return "UART hello"
    if demo == "midi":
        _midi(path, 0, True)
        return "MIDI note 60 on 100 off 0"
    if demo == "ws":
        rows = decode(path, "rgb_led_ws281x:din=D0", "rgb_led_ws281x=rgb")
        _expect("WS2812", _texts(rows), ["#ff8000", "#0040ff"])
        return "WS2812 #FF8000 #0040FF"
    if demo == "spi":
        tx = decode(path, SPI, "spi=mosi-transfer:warnings")
        rx = decode(path, SPI, "spi=miso-transfer:warnings")
        _expect("MOSI", _texts(tx), ["9F 00 00 00"])
        # The byte clocked in during the command is unspecified.
        want = jedec.hex(" ").upper()
        _expect("MISO", [t[3:] for t in _texts(rx)], [want])
        return "SPI 9F reply " + want
    return {"sbus": _sbus, "can": _can, "four": _four}[demo](path)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("demo", choices=SETTINGS)
    parser.add_argument("--driver", default="fx2lafw")
    files = parser.add_mutually_exclusive_group()
    files.add_argument("--file", type=Path, help="read .sr or .vcd instead of capturing")
    files.add_argument("--out", type=Path, help="save live session (default DEMO.sr)")
    parser.add_argument("--jedec", type=bytes.fromhex, help="expected SPI ID, six hex digits")
    args = parser.parse_args()
    if args.jedec is not None and (args.demo != "spi" or len(args.jedec) != 3):
        parser.error("--jedec needs spi and a three-byte ID")
    path = args.file or args.out or Path(args.demo + ".sr")
    try:
        if not args.file:
            if path.exists():
                raise ValueError(f"{path} exists, choose a new --out")
            print(f"Waiting for {SETTINGS[args.demo][3]} into {path}", flush=True)
            acquire(args.demo, path, args.driver)
        print("PASS", judge(args.demo, path, args.jedec or b"\xff\xff\xff"))
    except (ValueError, OSError, subprocess.CalledProcessError) as exc:
        print("FAIL", args.demo, exc, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
