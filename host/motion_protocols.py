# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# Drivers for things that move or measure movement: DShot to a motor's
# speed controller, XY2-100 to a laser galvanometer scanner, a digital
# caliper's data port, the chip playing the caliper, and BiSS-C, the
# position encoders' interface, as the master, as an encoder, or both. Each
# takes a Chip from protocol_emulator.py and firmware images, as the
# drivers there do.
#
# A fourth module for the reason more_protocols.py is a second: the Pico's
# memory. Copy the files you use to the board.

import protocol_emulator as pe

# The packet buffer's registers (hw/top.ml), as in more_protocols.py.
BUF_CTRL, BUF_PTR, BUF_END, BUF_DATA = 0x68, 0x69, 0x6A, 0x6B


def _set_crc(chip, poly, init, thread=0):
    """A thread's CRC register: polynomial, low power first, and start."""
    bank = pe.BANK * thread
    chip.write(pe.CRC_POLY + bank, poly & 0xFFFF)
    chip.write(pe.CRC_POLY + 1 + bank, poly >> 16)
    chip.write(pe.CRC_INIT + bank, init & 0xFFFF)
    chip.write(pe.CRC_INIT + 1 + bank, init >> 16)


class Dshot:
    """DShot to an ESC (dshot.hex) on pin 0, push-pull, low between frames.
    The chip makes each frame's checksum. A bit is 8 ticks, a 0 high for 3
    and a 1 for 6: [rate] (150, 300, 600 or 1200) sets the divider, rounded,
    and [bitrate] is what that gives: at 10 MHz 600 is 625 kbit/s, at
    50 MHz 600 is 625 kbit/s and 300 is 297.6 kbit/s. Bidirectional DShot
    is not supported."""

    RATES = (150, 300, 600, 1200)

    def __init__(self, chip, image, rate=600, clock_hz=10_000_000):
        if rate not in self.RATES:
            raise ValueError("DShot rate must be 150, 300, 600 or 1200")
        clkdiv = (clock_hz + 4000 * rate) // (8000 * rate)
        if clkdiv < 1:
            raise ValueError("core clock too slow for this rate")
        self.bitrate = clock_hz // (8 * clkdiv)
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=1, threshold=16, out_msb_first=True,
                       clkdiv=clkdiv)
        _set_crc(chip, 0x8, 0)  # x^4 + 1: the exclusive or of the nibbles
        chip.run()  # the line is low from the first instruction
        chip.set_pin_modes({0: pe.PUSH_PULL})

    @staticmethod
    def word(value, telemetry=False):
        """The TX word: 0 disarms, 1 to 47 are commands, 48 to 2047 throttle."""
        if not 0 <= value <= 2047:
            raise ValueError("DShot value out of range")
        return (value << 1) | int(bool(telemetry))

    def send(self, value, telemetry=False):
        self.chip.push(self.word(value, telemetry))

    def command(self, n):
        """A command (1 to 47); ESCs act on one only with the telemetry
        bit set, and most want it several times in a row."""
        if not 1 <= n <= 47:
            raise ValueError("DShot commands are 1 to 47")
        self.send(n, telemetry=True)


class Xy2100:
    """XY2-100 to a galvanometer scanner (xy2_x.hex on thread 0, xy2_y.hex
    on thread 1, with CHAIN): CLK on pin 0, SYNC on pin 1, X on pin 2, Y on
    pin 3, all push-pull; each needs an RS-422 line driver for a real
    scanner. The clock is the core clock over 5 x clkdiv, the standard
    2 MHz or the fastest rate below it that [clock_hz] gives: 2 MHz exactly
    at any multiple of 10 MHz. Positions are signed 16-bit. [first]: up to
    two points queued before the clock starts."""

    def __init__(self, chip, x_image, y_image, clock_hz=10_000_000, first=()):
        clkdiv = pe.clkdiv_for(clock_hz, 2_000_000, 5) or 1
        self.chip = chip
        self._end = None
        chip.stop()
        chip.write(BUF_CTRL, 0)
        chip.load(x_image, threads=(0,))
        chip.load(y_image, threads=(1,))
        chip.configure(thread=0, sideset_base=0, sideset_count=2, out_base=2, set_base=2,
                       threshold=16, out_msb_first=True, clkdiv=clkdiv)
        chip.configure(thread=1, out_base=3, set_base=3, threshold=16, out_msb_first=True,
                       clkdiv=clkdiv)
        for t in (0, 1):
            _set_crc(chip, 1, 1, thread=t)  # x + 1, from the control bits' one 1
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL, 2: pe.PUSH_PULL, 3: pe.PUSH_PULL})
        if len(first) > 2:
            raise ValueError("at most two points before the start")
        for w in self.words(first):
            chip.write(pe.TX_FIFO, w)
        chip.run(threads=(0, 1), chain=True)  # one write: the threads keep step

    @staticmethod
    def words(points):
        out = []
        for x, y in points:
            if not (-32768 <= x <= 32767 and -32768 <= y <= 32767):
                raise ValueError("positions are signed 16-bit")
            out += [x & 0xFFFF, y & 0xFFFF]
        return out

    def write(self, points):
        """Send [(x, y), ...] through the FIFO. The clock waits, low with
        SYNC low, whenever the next point is not there in time."""
        self.wait()
        for w in self.words(points):
            self.chip.push(w)

    def play(self, points):
        """Up to 511 points from the packet buffer, frame after frame with
        no gap: 100,000 a second at 2 MHz."""
        words = self.words(points)
        if not 0 < len(words) <= 1022:
            raise ValueError("1 to 511 points")
        self.wait()
        self.chip.write(BUF_CTRL, 0)
        self.chip.write(BUF_PTR, 0)
        self.chip.write_many([(BUF_DATA, w) for w in words])
        self.chip.write(BUF_PTR, 0)
        self.chip.write(BUF_END, len(words))
        self._end = len(words)
        self.chip.write(BUF_CTRL, 1)  # play into thread 0

    def wait(self):
        """Until the buffer has handed the chip every point played."""
        if self._end is None:
            return
        while self.chip.read(BUF_PTR) != self._end:
            pass
        self.chip.write(BUF_CTRL, 0)
        self._end = None


class Caliper:
    """The chip as a digital caliper's data port (caliper.hex): CLK on pin 0
    and DATA on pin 1, push-pull; a real caliper's lines are 1.5 V, so a
    reader built for one may need a level shifter. A bit is about 13 us
    (8 ticks); CLK rests high for 64 bit times or more after each packet."""

    def __init__(self, chip, image, clock_hz=10_000_000):
        clkdiv = (clock_hz * 13 // 1_000_000 + 4) // 8
        if not 1 <= clkdiv <= 65535:
            raise ValueError("core clock out of range")
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=1, out_base=1, threshold=16, clkdiv=clkdiv)
        chip.run()  # CLK high from the first instruction, as at rest
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL})

    @staticmethod
    def words(counts, negative=False, inches=False):
        """A reading in counts: hundredths of a millimetre, or with
        [inches] halves of a thousandth of an inch."""
        if not 0 <= counts <= 0xFFFF:
            raise ValueError("reading out of range")
        return [counts, int(bool(negative)) | (int(bool(inches)) << 1)]

    def send_counts(self, counts, negative=False, inches=False):
        for w in self.words(counts, negative, inches):
            self.chip.push(w)

    def send(self, value, inches=False):
        """A reading in millimetres, or in inches with [inches]."""
        counts = int(round(abs(value) * (2000 if inches else 100)))
        self.send_counts(counts, value < 0, inches)


class BissError(Exception):
    pass


class BissC:
    """BiSS-C (the open interface of position encoders, iC-Haus), point to
    point, with the chip as the master (bissc_master.hex, thread 0), as an
    encoder (bissc_slave.hex, thread 1), or both if both images are given.
    The master clocks MA on pin 0 and reads SL on pin 1; the encoder reads
    MA on pin 2 and answers on SLO, pin 3. Both on one chip: join pin 0 to
    pin 2 and pin 3 to pin 1. To a real encoder or drive the lines go
    through RS-422 transceivers. [bits] is the position's length,
    multi-turn and single-turn bits together (1 to 52); the error and
    warning bits follow it, and the CRC-6 after them, which the encoder
    makes and the master checks, both on the chip. MA's rate is [rate_hz]
    or the fastest below it that the core clock gives, 8 ticks a period;
    with the encoder on the same chip, at most the core clock over 16, so
    that its answer is on SL before the master samples it. The master
    clocks until the ACK and the start bit come, for up to 80 us, so a
    slave that answers whole clocks late (a long cable) is still read. The
    encoder's timeout is [timeout_us], 12.5 to 40. No register
    communication: CDM is always 0 and the encoder's CDS 0."""

    MASTER_NOT_READY, SLAVE_FRAME = 46, 3  # Firmware.bissc_master_notready, bissc_slave_frame
    STATUS = ("read", "CRC wrong", "no ACK or no start bit", "the encoder not ready")

    def __init__(self, chip, master_image=None, slave_image=None, bits=26, rate_hz=1_000_000,
                 timeout_us=20, clock_hz=10_000_000):
        if master_image is None and slave_image is None:
            raise ValueError("a master, an encoder, or both")
        if not 1 <= bits <= 52:
            raise ValueError("a position of 1 to 52 bits")
        if slave_image is not None and not 12.5 <= timeout_us <= 40:
            raise ValueError("the BiSS timeout is 12.5 to 40 us")
        self.chip = chip
        self.bits = bits
        self.master = master_image is not None
        self.slave = slave_image is not None
        chip.stop()
        threads, modes = [], {}
        if self.master:
            clkdiv = pe.clkdiv_for(clock_hz, rate_hz, 8, 2 if self.slave else 1)
            div = clkdiv or 1
            self.rate_hz = clock_hz // (8 * div)
            if not 80_000 <= self.rate_hz <= 10_000_000:
                raise ValueError("BiSS clocks MA at 80 kHz to 10 MHz")
            ready = 100 * clock_hz // (1_000_000 * div)  # 100 us for the encoder's timeout
            if ready > 65535:
                raise ValueError("the clock is too fast for this rate")
            self.limit = min(1023, 80 * self.rate_hz // 1_000_000 + 4)
            chip.load(master_image, threads=(0,))
            chip.configure(thread=0, set_base=0, set_count=1, in_base=1, threshold=16,
                           in_msb_first=True, timeout_vector=self.MASTER_NOT_READY,
                           timeout=ready, clkdiv=clkdiv, auto=2 | 8)  # autopush, CRC on IN
            _set_crc(chip, 0x30, 0, thread=0)  # x^6 + x + 1, low power first
            threads.append(0)
            modes[0] = pe.PUSH_PULL
        if self.slave:
            ticks = int(timeout_us * clock_hz) // 1_000_000
            if ticks > 65535:
                raise ValueError("the clock is too fast for this timeout")
            chip.load(slave_image, threads=(1,))
            chip.configure(thread=1, out_base=3, set_base=3, set_count=1, threshold=16,
                           out_msb_first=True, timeout_vector=self.SLAVE_FRAME, timeout=ticks,
                           auto=4)  # the CRC read inverted
            _set_crc(chip, 0x30, 0, thread=1)
            threads.append(1)
            modes[3] = pe.PUSH_PULL
        chip.run(threads=tuple(threads))  # the encoder's SLO low (not ready) first
        chip.set_pin_modes(modes)
        if self.slave:
            chip.push(bits + 1, thread=1)

    @staticmethod
    def answer_words(bits, position, error=False, warning=False):
        """The encoder's TX words for one frame: the position, then the
        error and warning bits (active low on the line), 16 to a word from
        bit 15."""
        if not 1 <= bits <= 52:
            raise ValueError("a position of 1 to 52 bits")
        if not 0 <= position < (1 << bits):
            raise ValueError("the position does not fit in %d bits" % bits)
        n = bits + 2
        v = (position << 2) | (int(not error) << 1) | int(not warning)
        out = []
        for i in range((n + 15) // 16):
            shift = n - 16 * (i + 1)
            out.append(((v >> shift) if shift >= 0 else (v << -shift)) & 0xFFFF)
        return out

    def answer(self, position, error=False, warning=False):
        """What the encoder sends in the next frame. Until it has it, it
        holds SLO low, and a master waits."""
        if not self.slave:
            raise ValueError("no encoder")
        for w in self.answer_words(self.bits, position, error, warning):
            self.chip.push(w, thread=1)

    @staticmethod
    def parse(bits, words):
        """The master's words for one frame as (status, CDS, position,
        error, warning, CRC as received): status 0 read, 1 a wrong CRC, 2
        no ACK or no start bit, 3 the encoder not ready."""
        total = bits + 11
        v = 0
        for i, w in enumerate(words):
            k = 16 if i < len(words) - 1 else total % 16
            v = (v << k) | (w & ((1 << k) - 1))
        return (v & 3, (v >> (bits + 10)) & 1, (v >> 10) & ((1 << bits) - 1),
                not (v >> 9) & 1, not (v >> 8) & 1, (v >> 2) & 0x3F)

    def read(self):
        """One frame: (position, error, warning), the flags True when the
        encoder reports them. BissError if the CRC is wrong or no encoder
        answered."""
        if not self.master:
            raise ValueError("no master")
        self.chip.push(((self.bits + 1) << 10) | self.limit)
        words = [self.chip.pop() for _ in range((self.bits + 11) // 16 + 1)]
        status, _, position, error, warning, _ = self.parse(self.bits, words)
        if status:
            raise BissError(self.STATUS[status])
        return position, error, warning
