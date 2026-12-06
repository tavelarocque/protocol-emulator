# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# Drivers for four codes whose frames the chip makes itself: RC-6
# infrared, EM4100 tags, Qi packets and Morse. The host sends only what
# the frame carries (an address and a command, a tag's number, a packet's
# bytes, a letter's dots and dashes); the firmware adds the leaders,
# parities, checksums and timing. The same codes can also be sent as
# levels the host works out, on the burst and level senders
# (more_protocols.IrTx, extra_protocols.Bitstream). Each takes a Chip from
# protocol_emulator.py and a firmware image, as the drivers there do.
#
# A module of its own for the reason more_protocols.py is one: the Pico's
# memory. Copy the files you use to the board.

import protocol_emulator as pe

CRC_IN = 8  # configure(auto=...): the CRC register follows IN's bits


def _set_crc(chip, poly, init):
    """Thread 0's CRC register: polynomial, low power first, and start."""
    chip.write(pe.CRC_POLY, poly & 0xFFFF)
    chip.write(pe.CRC_POLY + 1, poly >> 16)
    chip.write(pe.CRC_INIT, init & 0xFFFF)
    chip.write(pe.CRC_INIT + 1, init >> 16)


def _start_low(chip, start):
    """Run the thread, wait for its first instruction to put the line low,
    then let the pin drive it."""
    chip.run()
    while chip.status()["pc"] == start:
        pass
    chip.set_pin_modes({0: pe.PUSH_PULL})


class Rc6:
    """RC-6 infrared (rc6_tx.hex), with its carrier, on pin 0: an IR LED,
    lit when high. The chip sends the leader, the start bit, the mode, the
    toggle bit at twice the width, the address and the command, and the
    silence after."""

    def __init__(self, chip, image, carrier_hz=36_000, clock_hz=10_000_000):
        self.chip = chip
        chip.stop()
        chip.load(image)
        # A tick is half a carrier period.
        chip.configure(sideset_base=0, sideset_count=1, threshold=16, out_msb_first=True,
                       clkdiv=(clock_hz + carrier_hz) // (2 * carrier_hz))
        chip.run()  # the LED is off (side-set) before the pin drives it
        chip.set_pin_modes({0: pe.PUSH_PULL})

    def send(self, address, command, toggle=0, mode=0):
        self.chip.push(((toggle & 1) << 3) | (mode & 7))
        self.chip.push(((address & 0xFF) << 8) | (command & 0xFF))


class Em4100Tag:
    """An EM4100 tag's answer (em4100_tx.hex) on pin 0, the signal that
    switches its load: the chip sends the header, each row with its parity,
    the column parities and the stop bit, 64 periods of the reader's field
    to a bit, and frames back to back for as long as the host asks."""

    START = 64  # the program's label start, in its second page

    def __init__(self, chip, image, field_hz=125_000, clock_hz=10_000_000):
        clkdiv = (clock_hz + field_hz // 2) // field_hz  # a half bit is 32 ticks
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(start=self.START, set_base=0, threshold=4, out_msb_first=True, clkdiv=clkdiv)
        _set_crc(chip, 0x8, 0)  # a 4-bit exclusive-or: the column parities
        _start_low(chip, self.START)

    def send(self, version, number, repeats=1):
        """The tag's 64 bits, [repeats] times over with no gap; the line
        rests low after the last."""
        nibbles = [(version >> 4) & 15, version & 15] + [(number >> k) & 15 for k in range(28, -1, -4)]
        for r in range(repeats):
            for i, n in enumerate(nibbles):
                more = i == 9 and r < repeats - 1
                self.chip.push((n << 12) | (1 << 11 if more else 0))

    def flush(self):
        """Return once the firmware has taken every word."""
        while self.chip.status()["tx_level"]:
            pass


class QiTx:
    """Qi packets (qi_tx.hex), as a power receiver sends them to its
    charger, on pin 0, the signal that switches its modulation load: the
    chip sends the preamble, each byte with its start, parity and stop
    bits, and the checksum, at 2 kbit/s."""

    START = 64  # the program's label start, in its second page

    def __init__(self, chip, image, clock_hz=10_000_000):
        self.chip = chip
        chip.stop()
        chip.load(image)
        # A bit is 200 ticks of 2.5 us.
        chip.configure(start=self.START, set_base=0, threshold=8, auto=CRC_IN,
                       clkdiv=(clock_hz + 200_000) // 400_000)
        _set_crc(chip, 0x400, 0)  # an 11-bit exclusive-or of the frames
        _start_low(chip, self.START)

    def send(self, header, message):
        packet = [header] + list(message)
        for i, b in enumerate(packet):
            self.chip.push((b & 0xFF) | (0x100 if i == len(packet) - 1 else 0))

    def flush(self):
        """Return once the firmware has taken every word."""
        while self.chip.status()["tx_level"]:
            pass


MORSE = {
    "a": ".-", "b": "-...", "c": "-.-.", "d": "-..", "e": ".", "f": "..-.", "g": "--.",
    "h": "....", "i": "..", "j": ".---", "k": "-.-", "l": ".-..", "m": "--", "n": "-.",
    "o": "---", "p": ".--.", "q": "--.-", "r": ".-.", "s": "...", "t": "-", "u": "..-",
    "v": "...-", "w": ".--", "x": "-..-", "y": "-.--", "z": "--..", "0": "-----",
    "1": ".----", "2": "..---", "3": "...--", "4": "....-", "5": ".....", "6": "-....",
    "7": "--...", "8": "---..", "9": "----.",
}


class MorseKey:
    """Morse code keyed by the chip (morse_tx.hex) on pin 0, high = key
    down: the host gives each letter's dots and dashes, and the chip times
    them, a dot being [unit_ms] (60 ms is 20 words a minute)."""

    def __init__(self, chip, image, unit_ms=60, clock_hz=10_000_000):
        cycles = clock_hz * int(unit_ms * 1000 + 0.5) // 1_000_000
        if cycles % 10 or not 10 <= cycles <= 655_350:
            raise ValueError("a unit of %d clock cycles is not 10 ticks" % cycles)
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(set_base=0, threshold=16, out_msb_first=True, clkdiv=cycles // 10)
        _start_low(chip, 0)

    @staticmethod
    def words(text):
        """One TX word a letter: its marks less one in bits 15:13, the marks
        from bit 12 down (1 for a dash), bit 0 on a word's last letter."""
        out = []
        for word in text.lower().split():
            for i, letter in enumerate(word):
                code = MORSE[letter]
                w = (len(code) - 1) << 13
                for k, mark in enumerate(code):
                    if mark == "-":
                        w |= 1 << (12 - k)
                out.append(w | (1 if i == len(word) - 1 else 0))
        return out

    def send(self, text):
        for w in self.words(text):
            self.chip.push(w)

    def flush(self):
        """Return once the firmware has taken every word."""
        while self.chip.status()["tx_level"]:
            pass
