# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# Drivers for automotive protocols: an SAE J2716 SENT sensor's
# transmitter, a node sending SAE J1850 VPW frames, the GM and Chrysler
# OBD-II bus, and IEBus, the car audio bus, as its master and as a unit
# on it. The firmware does the line coding, the timing and the CRC or
# parity of each; the host sends the payload. Each takes a Chip from
# protocol_emulator.py and a firmware image, as the drivers there do.
#
# A module of its own for the reason more_protocols.py is one: the Pico's
# memory. Copy the files you use to the board.

import protocol_emulator as pe


def _crc_register(chip, poly, init):
    """Thread 0's CRC register: its polynomial and the value it starts
    from, each the low half then the high half."""
    for k, (p, i) in enumerate(((poly, init), (0, 0))):
        chip.write(pe.CRC_POLY + k, p)
        chip.write(pe.CRC_INIT + k, i)


class SentTx:
    """SAE J2716 SENT, a sensor's side (sent_tx.hex), on pin 0, push-pull:
    frames of a calibration pulse, a status nibble, [nibbles] data nibbles
    and the CRC-4 nibble, which the chip computes, each frame followed by
    a pause pulse. A tick is [tick_us], 3 to 90; the chip counts half
    ticks, so a half tick must be a whole number of clock cycles."""

    CRC_POLY, CRC_INIT = 0b1011, 0b1100  # Firmware.sent_crc_poly, sent_crc_init

    def __init__(self, chip, image, nibbles=6, tick_us=3, clock_hz=10_000_000):
        clkdiv = clock_hz * tick_us // 2_000_000
        if not 1 <= nibbles <= 6:
            raise ValueError("1 to 6 data nibbles")
        if not 3 <= tick_us <= 90 or clkdiv * 2_000_000 != clock_hz * tick_us or clkdiv > 65535:
            raise ValueError("a tick of %d us is not a whole number of half ticks" % tick_us)
        self.chip = chip
        self.nibbles = nibbles
        chip.stop()
        chip.load(image)
        chip.configure(set_base=0, set_count=1, threshold=16, out_msb_first=True, clkdiv=clkdiv)
        _crc_register(chip, self.CRC_POLY, self.CRC_INIT)
        chip.run()
        while chip.status()["pc"] == 0:  # the first instruction puts the line high
            pass
        chip.set_pin_modes({0: pe.PUSH_PULL})
        chip.push(nibbles - 1)

    def words(self, status, data):
        """The TX words for one frame: the status nibble and the data
        nibbles, four to a word, the first in bits 15:12."""
        nibbles = [status] + list(data)
        if len(nibbles) != self.nibbles + 1 or not all(0 <= n <= 15 for n in nibbles):
            raise ValueError("a status nibble and %d data nibbles, each 0 to 15" % self.nibbles)
        words = []
        for i in range(0, len(nibbles), 4):
            w = 0
            for k, n in enumerate(nibbles[i:i + 4]):
                w |= n << (12 - 4 * k)
            words.append(w)
        return words

    def send(self, status, data):
        """Queue one frame. The line keeps the pause pulse after the last
        frame until the next one."""
        for w in self.words(status, data):
            self.chip.push(w)


class J1850Vpw:
    """SAE J1850 VPW at 10.4 kbit/s (j1850_tx.hex): pin 0, push-pull, to a
    bus transceiver's input, high for active. The chip makes the start of
    frame, the symbols, the CRC-8 and the end of data. It only sends: it
    neither waits for an idle bus nor gives way in arbitration."""

    CRC_POLY = 0xB8  # Firmware.j1850_crc_poly: 0x1D reversed

    def __init__(self, chip, image, clock_hz=10_000_000):
        clkdiv = clock_hz // 1_000_000  # a tick of 1 us
        if clkdiv * 1_000_000 != clock_hz:
            raise ValueError("the core clock must be a whole number of MHz")
        self.chip = chip
        chip.stop()
        chip.load(image)
        # The CRC register reads inverted (auto bit 4).
        chip.configure(set_base=0, set_count=1, threshold=8, out_msb_first=True,
                       auto=4, clkdiv=clkdiv)
        _crc_register(chip, self.CRC_POLY, 0xFF)
        chip.run()
        while chip.status()["pc"] == 0:  # the first instruction puts the bus passive
            pass
        chip.set_pin_modes({0: pe.PUSH_PULL})

    @staticmethod
    def words(data):
        """The TX words for a frame of [data], the bytes before the CRC:
        the header (priority, target, source), then the mode and its data,
        1 to 11 bytes in all."""
        if not 1 <= len(data) <= 11 or not all(0 <= b <= 255 for b in data):
            raise ValueError("1 to 11 bytes before the CRC")
        return [len(data)] + [b << 8 for b in data]

    def send(self, data):
        """Send one frame and return when its last symbol has ended."""
        for w in self.words(data):
            self.chip.push(w)
        self.chip.pop()


class IeBus:
    """IEBus mode 2, NEC's Inter Equipment Bus between car audio units
    (iebus_master.hex and iebus_slave.hex), with the chip at both ends of
    one bus if both images are given: the master on thread 0 and pin 0, a
    unit answering to the address [unit] on thread 1 and pin 1, both
    open-drain. On a board pins 0 and 1 are joined, and go to the bus
    through an IEBus driver and receiver. Either may be left out (None): a
    master alone talks to the units on a bus, a unit alone stands in for
    one on someone else's. The chip makes the start bit, every bit's timing
    and parity bit, and the ACK bits: it reads them as master and sends
    them as a unit. A tick is 1 us: the clock must be a whole number of
    MHz. The master writes only (the control codes below): in a read, the
    unit would send the data, which neither side here does. It does not
    wait for a quiet bus or arbitrate: it should be the only master."""

    MASTER_DONE, SLAVE_START = 50, 5  # Firmware.iebus_master_done, iebus_slave_start
    WRITE_COMMAND_LOCK, WRITE_DATA_LOCK, WRITE_COMMAND, WRITE_DATA = 0xA, 0xB, 0xE, 0xF

    def __init__(self, chip, master_image=None, slave_image=None, unit=None,
                 clock_hz=10_000_000):
        clkdiv = clock_hz // 1_000_000
        if clkdiv * 1_000_000 != clock_hz or not 0 < clkdiv < 65536:
            raise ValueError("the clock must be a whole number of MHz")
        if master_image is None and slave_image is None:
            raise ValueError("a master, a unit, or both")
        if slave_image is not None and (unit is None or not 0 <= unit <= 0xFFF):
            raise ValueError("a unit needs its address, 12 bits")
        self.chip = chip
        self.master = master_image is not None
        self.slave = slave_image is not None
        chip.stop()
        threads, modes = [], {}
        if self.master:
            chip.load(master_image, threads=(0,))
            chip.configure(thread=0, set_base=0, set_count=1, threshold=16, out_msb_first=True,
                           timeout_vector=self.MASTER_DONE, timeout=0, clkdiv=clkdiv)
            _thread_crc(chip, 0, 1, 0)  # polynomial 1: bit 0 is the parity
            threads.append(0)
            modes[0] = pe.OPEN_DRAIN
        if self.slave:
            chip.load(slave_image, threads=(1,))
            chip.configure(thread=1, set_base=1, set_count=1, in_base=1, threshold=12,
                           in_msb_first=True, timeout_vector=self.SLAVE_START, timeout=100,
                           clkdiv=clkdiv, auto=8)  # the CRC register follows IN
            _thread_crc(chip, 1, 1, 0)
            self._record()
            threads.append(1)
            modes[1] = pe.OPEN_DRAIN
        chip.set_pin_modes(modes)
        chip.run(threads=tuple(threads))
        if self.slave:
            chip.push(unit, thread=1)

    def _record(self):
        """The unit's words go to the packet buffer as they come."""
        self.chip.write(pe.BUF_CTRL, 0)
        self.chip.write(pe.BUF_PTR, 0)
        self.chip.write(pe.BUF_END, pe.BUF_WORDS - 2)
        self.chip.write(pe.BUF_CTRL, 2 | (1 << 2))  # record thread 1's RX FIFO

    @staticmethod
    def words(master, slave, control, data, broadcast=False):
        """A frame's TX words for the master: the master address and the
        broadcast bit, then the slave address, the control field, the
        message length and each data byte, each with its length less one
        in bits 15-12 and its bits from bit 11 down; the last marked."""
        if not (0 <= master <= 0xFFF and 0 <= slave <= 0xFFF):
            raise ValueError("addresses are 12 bits")
        if control not in (0xA, 0xB, 0xE, 0xF):
            raise ValueError("the master writes: control 0xA, 0xB, 0xE or 0xF")
        if not 1 <= len(data) <= 128 or not all(0 <= b <= 255 for b in data):
            raise ValueError("1 to 128 bytes (mode 2)")
        out = [0xC000 | ((0 if broadcast else 1) << 12) | master,
               (11 << 12) | slave, (3 << 12) | (control << 8), (7 << 12) | (len(data) << 4)]
        for i, b in enumerate(data):
            out.append((7 << 12) | (b << 4) | (int(i == len(data) - 1) << 3))
        return out

    def send(self, master, slave, control, data, broadcast=False):
        """One frame from the master. Returns how many fields went through
        from the slave address on: len(data) + 3 if the unit acknowledged
        every one (and for a broadcast); fewer if it did not, and the frame
        stopped at the next."""
        if not self.master:
            raise ValueError("no master")
        words = self.words(master, slave, control, data, broadcast)
        # A field's word is taken in its first bit; the host must keep up,
        # a data byte every 390 us. So the master is held while the first
        # words are queued, and let go with them all there.
        others = (1,) if self.slave else ()
        self.chip.write(pe.CTRL, pe.Chip.ctrl(threads=others))
        self.chip.write_many([(pe.TX_FIFO, w) for w in words[:pe.FIFO_DEPTH]])
        self.chip.run(threads=(0,) + others)
        for w in words[pe.FIFO_DEPTH:]:
            self.chip.push(w)
        return self.chip.pop()

    def received(self):
        """The frames the unit took whole since the last call, oldest
        first, as (master address, control, data). Call it with the bus
        quiet: recording stops while the buffer is read."""
        if not self.slave:
            raise ValueError("no unit")
        n = self.chip.read(pe.BUF_PTR)
        self.chip.write(pe.BUF_CTRL, 0)
        self.chip.write(pe.BUF_PTR, 0)
        raw = [self.chip.read(pe.BUF_DATA) for _ in range(n)]
        self._record()
        frames, cur = [], None
        for w in raw:
            if w & 0x1000:
                cur = [w & 0xFFF]
                frames.append(cur)
            elif cur is not None:
                cur.append(w)
        out = []
        for f in frames:
            if len(f) >= 3 and len(f) - 3 == (f[2] or 256):
                out.append((f[0], f[1], f[3:]))
        return out


def _thread_crc(chip, thread, poly, init):
    """A thread's CRC register (thread 0 or 1): polynomial, start value."""
    bank = pe.BANK * thread
    for k, (p, i) in enumerate(((poly, init), (0, 0))):
        chip.write(pe.CRC_POLY + bank + k, p)
        chip.write(pe.CRC_INIT + bank + k, i)
