# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# Drivers for link protocols: compact JTAG (IEEE 1149.7) as the debug
# probe, and PJON packets sent over PJDL. Each takes a Chip from
# protocol_emulator.py and a firmware image, as the drivers there do.
#
# A module of its own for the same reason more_protocols.py is a second:
# the Pico's memory. Copy the files you use to the board.

import protocol_emulator as pe


class CJtagController(pe.JtagController):
    """Compact JTAG probe (cjtag.hex), IEEE 1149.7 in the OScan1 format:
    TCKC on pin 0, TMSC on pin 1, open-drain, which needs a pull-up. Each
    JTAG clock is three TCKC clocks: nTDI and TMS from the chip, TDO from
    the target. A JTAG clock takes 13 core clocks x clkdiv, at most
    [tck_hz]: 769 kHz at 10 MHz, every cycle. reset, shift_ir and shift_dr
    are JTAG's, once activate has brought the target online."""

    ACTIVATE = 0x8000

    def __init__(self, chip, image, tck_hz=770_000, clock_hz=10_000_000):
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=1, set_base=1, set_count=1,
                       out_base=1, out_count=1, in_base=1, threshold=16,
                       clkdiv=pe.clkdiv_for(clock_hz, tck_hz, 13))
        chip.run()  # TCKC is low from the program's first instruction
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.OPEN_DRAIN})

    def activate(self):
        """The reset escape, three clocks, the selection escape and the
        activation code for OScan1: the target is then online, its TAP in
        Test-Logic-Reset."""
        self.chip.push(self.ACTIVATE)

    @staticmethod
    def words(tms, tdi):
        """The TX words for a scan of len(tms) clocks: N - 1, then (TDI,
        TMS) pairs, eight to a word, TDI in the even bit."""
        n = len(tms)
        if not 1 <= n <= 32768 or len(tdi) != n:
            raise ValueError("a scan is 1 to 32768 clocks")
        words = [n - 1]
        for start in range(0, n, 8):
            w = 0
            for k in range(min(8, n - start)):
                w |= (tdi[start + k] & 1) << (2 * k)
                w |= (tms[start + k] & 1) << (2 * k + 1)
            words.append(w)
        return words

    def scan(self, tms, tdi):
        """Clock len(tms) times with the given TMS and TDI bits; return the
        TDO bit the target sent in each."""
        words = self.words(tms, tdi)
        n, got = len(tms), []
        for w in words:
            self.chip.push(w)
            r = self.chip.try_pop()  # keep RX draining so neither FIFO jams
            if r is not None:
                got.append(r)
        while len(got) < len(words) - 1:
            got.append(self.chip.pop())
        tdo = []
        for i, w in enumerate(got):
            for k in range(min(8, n - 8 * i)):
                tdo.append((w >> k) & 1)
        return tdo


def pjon_crc8(data):
    """PJON's CRC8 (polynomial 0x97, reflected, from 0), as the chip's CRC
    register computes it."""
    crc = 0
    for b in data:
        crc ^= b
        for _ in range(8):
            odd = crc & 1
            crc >>= 1
            if odd:
                crc ^= 0x97
    return crc


class PjonPjdl:
    """A PJON node sending over PJDL (pjdl.hex): the line on pin 0,
    push-pull, low when idle. The image is built for one of PJDL's modes
    (test/pjdl.hex: mode 4, 26 us data bits and 60 us pads); give the same
    [mode] here. The chip sends the frame initializer, the pads, the bytes
    and both CRC8s; packets are up to 15 bytes, as PJON allows with CRC8.
    It sends without asking for an acknowledgement and does not receive."""

    TICK_US = {1: 4, 2: 4, 3: 4, 4: 2}

    def __init__(self, chip, image, mode=4, clock_hz=10_000_000):
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(set_base=0, set_count=1, out_base=0, out_count=1, threshold=8,
                       clkdiv=clock_hz // 1_000_000 * self.TICK_US[mode])
        for addr, value in ((pe.CRC_POLY, 0x97), (pe.CRC_POLY + 1, 0),
                            (pe.CRC_INIT, 0), (pe.CRC_INIT + 1, 0)):
            chip.write(addr, value)
        chip.run()  # the line is low from the program's first instruction
        chip.set_pin_modes({0: pe.PUSH_PULL})

    @staticmethod
    def words(receiver, payload, sender=None):
        """The TX words for a packet to [receiver] (0: everyone) with
        [payload], from [sender] if given: receiver ID, header
        configuration (sender info or nothing), length, sender ID,
        payload."""
        info = [] if sender is None else [sender]
        length = 5 + len(info) + len(payload)
        if length > 15 or not all(0 <= b <= 255 for b in [receiver] + info + list(payload)):
            raise ValueError("a PJON packet with CRC8 is at most 15 bytes of 0 to 255")
        return [receiver, 0x02 if info else 0x00, length] + info + list(payload)

    def send(self, receiver, payload, sender=None):
        """Send a packet; return its end CRC once it has gone out."""
        for w in self.words(receiver, payload, sender):
            self.chip.push(w)
        return self.chip.pop()


class LfastSipi:
    """SIPI (Zipwire) frames over NXP's LFAST (lfast.hex): TXP's level on
    pin 0, push-pull, for an LVDS driver; low when idle. A bit is 5 ticks,
    so the clock must be a multiple of 5 x [bit_rate]: 5 Mbit/s, LFAST's
    low speed, at 25 MHz every cycle (40 MHz gives no whole number of
    clocks a bit). The chip makes
    the sync pattern, the SIPI CRC-16 and the sleep bit; the words of a
    frame go through the packet buffer, as they leave faster than the host
    port can push them. It sends; the answers come back on the other pair,
    which it does not read."""

    BUF_CTRL, BUF_PTR, BUF_END, BUF_DATA = 0x68, 0x69, 0x6A, 0x6B
    SIZE_CODES = {4: 1, 8: 2, 12: 3, 16: 4, 32: 5, 64: 6, 36: 7}  # payload bytes: code
    DATA_A = 0b0100  # LFAST's logical channel types: data channels A to H are 4 to 11

    def __init__(self, chip, image, clock_hz=25_000_000, bit_rate=5_000_000):
        if clock_hz % (5 * bit_rate):
            raise ValueError("the bit rate must be the clock / (5 x clkdiv)")
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(out_base=0, out_count=1, set_base=0, set_count=1, threshold=16,
                       out_msb_first=True, clkdiv=clock_hz // (5 * bit_rate))
        for addr, value in ((pe.CRC_POLY, 0x8408), (pe.CRC_POLY + 1, 0),
                            (pe.CRC_INIT, 0xFFFF), (pe.CRC_INIT + 1, 0)):
            chip.write(addr, value)
        chip.run()  # the line is low from the program's first instruction
        chip.set_pin_modes({0: pe.PUSH_PULL})

    @classmethod
    def words(cls, sipi, channel=DATA_A):
        """The TX words for an LFAST frame on [channel] carrying the SIPI
        frame [sipi] (16-bit words, its CRC left out)."""
        size = cls.SIZE_CODES.get(2 * len(sipi) + 2)
        if size is None:
            raise ValueError("no LFAST payload size fits %d words" % len(sipi))
        return [(((size << 5) | (channel << 1)) << 8) | (len(sipi) - 1)] + list(sipi)

    @staticmethod
    def header(command, tag=0, channel=0):
        """SIPI's header word: transaction tag, command code, channel."""
        return (tag << 13) | (command << 8) | (channel << 1)

    def send(self, frames):
        """Send SIPI frames ([[word, ...], ...]), one LFAST frame each, back
        to back from the packet buffer."""
        words = []
        for f in frames:
            words += self.words(f)
        self.chip.write(self.BUF_CTRL, 0)
        self.chip.write(self.BUF_PTR, 0)
        self.chip.write_many([(self.BUF_DATA, w) for w in words])
        self.chip.write(self.BUF_PTR, 0)
        self.chip.write(self.BUF_END, len(words))
        self.chip.write(self.BUF_CTRL, 1)  # play into thread 0's TX FIFO

    @classmethod
    def write_frame(cls, address, value, tag=0, channel=0):
        """Write 4 bytes with ACK."""
        return [cls.header(0b00110, tag, channel), address >> 16, address & 0xFFFF,
                value >> 16, value & 0xFFFF]

    @classmethod
    def read_frame(cls, address, tag=0, channel=0):
        """Read 4 bytes: the answer comes on the other pair."""
        return [cls.header(0b00010, tag, channel), address >> 16, address & 0xFFFF]

    @classmethod
    def id_frame(cls, tag=0):
        """Read the 4-byte JTAG ID."""
        return [cls.header(0b10010, tag)]


class AdbError(Exception):
    pass


class Adb:
    """Apple Desktop Bus: the chip as the host (adb_host.hex, thread 0, pin
    0) and as a keyboard (adb_keyboard.hex, threads 1 and 2, pin 1), or
    either alone. Both pins are open-drain, on a bus pulled up; joined, the
    chip's host talks to its own keyboard. Pin 2 (push-pull) is high while
    the keyboard holds a reply. The keyboard image is built for address 2,
    a keyboard's own; it answers Talk register 0 there with the keys it was
    given (or does not answer, having nothing new) and takes Listen
    register 2 (its lights). A tick is 5 us, so the clock must be a
    multiple of 200 kHz."""

    HOST_TMO = 42           # Firmware.adb_host_tmo
    KEYBOARD_START = 5      # Firmware.adb_keyboard_start
    KEYBOARD_ATTN = 8       # Firmware.adb_keyboard_attn

    def __init__(self, chip, host_image=None, keyboard_image=None, clock_hz=10_000_000):
        if clock_hz % 200_000 or not 0 < clock_hz // 200_000 < 65536:
            raise ValueError("the clock must be a multiple of 200 kHz")
        if host_image is None and keyboard_image is None:
            raise ValueError("the host, the keyboard, or both")
        div = clock_hz // 200_000
        self.chip = chip
        chip.stop()
        threads, modes = [], {}
        if host_image is not None:
            chip.load(host_image, threads=(0,))
            chip.configure(thread=0, set_base=0, in_base=0, threshold=8, out_msb_first=True,
                           in_msb_first=True, auto=3, timeout=60, timeout_vector=self.HOST_TMO,
                           clkdiv=div)
            threads.append(0)
            modes[0] = pe.OPEN_DRAIN
        if keyboard_image is not None:
            chip.load(keyboard_image, threads=(1, 2))
            chip.configure(thread=1, start=self.KEYBOARD_START, set_base=1, out_base=2, out_count=1,
                           in_base=1, threshold=16, out_msb_first=True, in_msb_first=True,
                           timeout=100, timeout_vector=self.KEYBOARD_ATTN, clkdiv=div)
            chip.configure(thread=2, set_base=2, clkdiv=div)
            threads += [1, 2]
            modes[1] = pe.OPEN_DRAIN
            modes[2] = pe.PUSH_PULL
        chip.run(threads=tuple(threads))
        chip.set_pin_modes(modes)

    @staticmethod
    def command(address, kind, register=0):
        """The command byte: kind is "talk", "listen", "flush" or "reset"
        (SendReset, to every device; address and register are then 0)."""
        if not 0 <= address <= 15 or not 0 <= register <= 3:
            raise ValueError("an address is 0 to 15 and a register 0 to 3")
        code = {"talk": 0xC | register, "listen": 0x8 | register, "flush": 0x1, "reset": 0x0}
        if kind not in code:
            raise ValueError("talk, listen, flush or reset")
        return (address << 4) | code[kind]

    @staticmethod
    def words(command, data=()):
        """The host's TX words for a command: the command byte, the control
        byte (0x80 for a Talk, a Listen's data bits, 0 otherwise) and a
        Listen's 2 to 8 bytes, each in bits 15-8."""
        if not 0 <= command <= 255 or not all(0 <= b <= 255 for b in data):
            raise ValueError("bytes are 0 to 255")
        listen, talk = command & 0x0C == 0x08, command & 0x0C == 0x0C
        if (listen and not 2 <= len(data) <= 8) or (not listen and data):
            raise ValueError("a Listen carries 2 to 8 bytes, and nothing else carries any")
        control = 0x80 if talk else 8 * len(data)
        return [b << 8 for b in [command, control] + list(data)]

    def talk(self, address, register=0):
        """Talk: the reply's bytes, or None if nothing answered."""
        for w in self.words(self.command(address, "talk", register)):
            self.chip.push(w)
        got = []
        while True:
            w = self.chip.pop()
            if w <= 0xFF:
                got.append(w)
            elif w == 0xFFFF and not got:
                return None
            elif w == 0xFFFD - 8 * len(got) and 2 <= len(got) <= 8:
                return got
            else:
                raise AdbError("a reply of %d bytes and %d cells" % (len(got), 0xFFFF - w))

    def listen(self, address, register, data):
        """Listen: 2 to 8 bytes to a device's register."""
        for w in self.words(self.command(address, "listen", register), data):
            self.chip.push(w)

    def flush(self, address):
        for w in self.words(self.command(address, "flush")):
            self.chip.push(w)

    def keys(self, first, second=0xFF):
        """A reply for the keyboard's next Talk register 0: two key
        transitions, each a key code (bits 6-0) and bit 7 set when the key
        goes up; 0xFF for no second key."""
        if not 0 <= first <= 255 or not 0 <= second <= 255:
            raise ValueError("bytes are 0 to 255")
        self.chip.push((first << 8) | second, thread=1)
        self.chip.push(0, thread=2)

    def lights(self):
        """The last Listen register 2 the keyboard took, as its two bytes,
        or None if none has come: the lights are bits 0 to 2 of the second
        (Num Lock, Caps Lock, Scroll Lock), 0 for lit."""
        last = None
        while True:
            w = self.chip.try_pop(thread=1)
            if w is None:
                return last
            last = (w >> 8, w & 0xFF)


class Hdq:
    """TI's HDQ, the single wire of battery fuel gauges such as the
    bq27000: the chip as the host (hdq_host.hex, thread 0, pin 0) and as a
    gauge (hdq_gauge.hex, thread 1, pin 1), or either alone. Both pins are
    open-drain, on a wire pulled up; joined, the chip's host talks to its
    own gauge. The host sends a break before every command, then the
    command byte and a write's data; it reads a read's answer, or gives up
    if none comes. The gauge's 128 registers are kept here, in
    [registers] (all 0 unless given): the gauge gives each command's
    address as soon as it has it, and the reply must be back within about
    300 us, for the gauge answers a read 300 us after its R/W bit with
    whatever reply came by 250 us, and otherwise not at all. So serve()
    must be called often: read() and write() call it while they wait, and
    a gauge alone, on someone else's wire, needs a loop that does nothing
    else. A tick is 5 us: the clock must be a multiple of 200 kHz."""

    HOST_NONE = 31          # Firmware.hdq_host_none
    GAUGE_BREAK = 0         # Firmware.hdq_gauge_brk
    NO_ANSWER = 0xFFFF

    def __init__(self, chip, host_image=None, gauge_image=None, registers=None,
                 clock_hz=10_000_000):
        if clock_hz % 200_000 or not 0 < clock_hz // 200_000 < 65536:
            raise ValueError("the clock must be a multiple of 200 kHz")
        if host_image is None and gauge_image is None:
            raise ValueError("the host, the gauge, or both")
        registers = [0] * 128 if registers is None else list(registers)
        if len(registers) != 128 or not all(0 <= v <= 255 for v in registers):
            raise ValueError("128 registers of a byte each")
        div = clock_hz // 200_000
        self.chip = chip
        self.host = host_image is not None
        self.gauge = gauge_image is not None
        self.registers = registers
        self.writes = []  # (address, value) for every write the gauge took
        chip.stop()
        threads, modes = [], {}
        if self.host:
            chip.load(host_image, threads=(0,))
            chip.configure(thread=0, out_base=0, set_base=0, in_base=0, threshold=16, timeout=50,
                           timeout_vector=self.HOST_NONE, clkdiv=div)
            threads.append(0)
            modes[0] = pe.OPEN_DRAIN
        if self.gauge:
            chip.load(gauge_image, threads=(1,))
            chip.configure(thread=1, out_base=1, set_base=1, in_base=1, threshold=16, auto=1,
                           timeout=15, timeout_vector=self.GAUGE_BREAK, clkdiv=div)  # autopull
            threads.append(1)
            modes[1] = pe.OPEN_DRAIN
        chip.run(threads=tuple(threads))
        chip.set_pin_modes(modes)

    @staticmethod
    def command(address, value=None):
        """The host's TX word: a read of [address] (0 to 0x7F), or a write
        of [value] there: the command byte in bits 7-0 (bit 7 set for a
        write), the value in bits 15-8."""
        if not 0 <= address <= 0x7F:
            raise ValueError("an address is 0 to 0x7F")
        if value is None:
            return address
        if not 0 <= value <= 255:
            raise ValueError("a register holds a byte")
        return (value << 8) | 0x80 | address

    def _send(self, word):
        if not self.host:
            raise ValueError("no host on this chip")
        while self.gauge and self.chip.status(0)["tx_level"] >= pe.FIFO_DEPTH:
            self.serve()
        self.chip.push(word)

    def read(self, address):
        """A register's byte, or None if no gauge answered."""
        self._send(self.command(address))
        while True:
            self.serve()
            w = self.chip.try_pop(thread=0)
            if w is not None:
                return None if w == self.NO_ANSWER else w

    def write(self, address, value):
        self._send(self.command(address, value))

    def read_word(self, address):
        """A 16-bit register (its low byte at [address]) read as TI's data
        sheet says, so that it cannot change between its two bytes: the
        high byte, the low byte, the high byte again, and the low byte
        again if the high one changed. None if any read went unanswered."""
        high = self.read(address + 1)
        low = self.read(address)
        again = self.read(address + 1)
        if again is not None and again != high:
            high, low = again, self.read(address)
        if None in (high, low, again):
            return None
        return (high << 8) | low

    def serve(self):
        """The gauge's driver: replies to each address it gave with that
        register, and stores each write. Returns at once when it has
        nothing to do."""
        if not self.gauge:
            return
        while True:
            w = self.chip.try_pop(thread=1)
            if w is None:
                return
            address = w & 0x7F
            if w & 0x80:
                self.registers[address] = w >> 8
                self.writes.append((address, w >> 8))
            else:
                self.chip.push((self.registers[address] << 8) | address, thread=1)
