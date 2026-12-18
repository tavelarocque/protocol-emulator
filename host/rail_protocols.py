# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# Drivers for building and railway buses and studio timecode: KNX TP1
# telegrams, MVB frames (IEC 61375-3-1) and SMPTE linear timecode. Each
# takes a Chip from protocol_emulator.py and a firmware image, as the
# drivers there do.
#
# A module of its own for the same reason more_protocols.py is a second:
# the Pico's memory. Copy the files you use to the board.

import protocol_emulator as pe

KNX_NOACK = 56  # Firmware.knx_noack


def knx_checksum(data):
    """KNX's checksum: the exclusive or of the bytes, inverted, as the
    chip's CRC register makes it."""
    x = 0
    for b in data:
        x ^= b
    return ~x & 0xFF


class KnxTp1:
    """KNX TP1 telegrams (knx_tx.hex): the bus on pin 0, open-drain, with a
    pull-up; a real bus needs a TP1 transceiver, as it is 30 V DC. 9615
    bit/s (a bit of 104 us, 0.16% fast), a 0 a 35 us pulse. The chip makes
    the characters, their parity bits and the checksum, then listens for
    the acknowledgement for [ack_timeout_us]; it does not listen before
    sending or repeat a telegram."""

    ACK, NAK, BUSY = 0xCC, 0x0C, 0xC0

    def __init__(self, chip, image, clock_hz=10_000_000, ack_timeout_us=2000):
        if clock_hz % 1_000_000 or not 0 < ack_timeout_us < 65536:
            raise ValueError("the clock must be a whole number of MHz")
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(out_base=0, out_count=1, set_base=0, set_count=1, in_base=0, threshold=8,
                       timeout_vector=KNX_NOACK, timeout=ack_timeout_us,
                       clkdiv=clock_hz // 1_000_000, auto=4)
        for addr, value in ((pe.CRC_POLY, 0x80), (pe.CRC_POLY + 1, 0),
                            (pe.CRC_INIT, 0), (pe.CRC_INIT + 1, 0)):
            chip.write(addr, value)
        chip.run()
        chip.set_pin_modes({0: pe.OPEN_DRAIN})

    @staticmethod
    def individual(area, line, device):
        """An individual address, area.line.device."""
        return (area << 12) | (line << 8) | device

    @staticmethod
    def group(main, middle, sub):
        """A group address in three levels, main/middle/sub."""
        return (main << 11) | (middle << 8) | sub

    @staticmethod
    def group_write(source, group, value, priority=3, hops=6):
        """The bytes of an A_GroupValue_Write of a value of 6 bits or less
        (a switch: 0 or 1) to a group address, the checksum left out."""
        if not 0 <= value < 64 or not 0 <= priority < 4:
            raise ValueError("a short group value is 0 to 63")
        return [0xB0 | (priority << 2), source >> 8, source & 0xFF, group >> 8, group & 0xFF,
                0x80 | (hops << 4) | 1, 0x00, 0x80 | value]

    @staticmethod
    def words(telegram):
        """The TX words: the bytes, the last with bit 8 set."""
        if not 7 <= len(telegram) <= 22 or not all(0 <= b <= 255 for b in telegram):
            raise ValueError("a telegram is 7 to 22 bytes before its checksum")
        return [b | (0x100 if i == len(telegram) - 1 else 0) for i, b in enumerate(telegram)]

    def send(self, telegram):
        """Send a telegram; return the acknowledgement's byte (ACK, NAK,
        BUSY or another), or None if none came or it was not a character."""
        for w in self.words(telegram):
            self.chip.push(w)
        r = self.chip.pop()
        byte, parity, stop = r & 0xFF, (r >> 8) & 1, (r >> 9) & 1
        if not stop or (bin(byte).count("1") + parity) % 2:
            return None
        return byte


class Mvb:
    """MVB master and slave frames (mvb.hex), IEC 61375-3-1, at 1.5 Mbit/s:
    pin 0 the line driver's data, pin 1 its enable, both push-pull, low
    while the bus is silent. A half bit is 16 ticks, so the core clock
    must be a multiple of 48 MHz (no whole number of clocks makes a bit at
    50 MHz). The chip makes the delimiters, the Manchester code, the check
    sequence after every 64 bits and the end delimiter; frames go through
    the packet buffer, as their words leave faster than the host port can
    push them. It sends; it does not read the bus."""

    BUF_CTRL, BUF_PTR, BUF_END, BUF_DATA = 0x68, 0x69, 0x6A, 0x6B
    F_CODES = {2: 0, 4: 1, 8: 2, 16: 3, 32: 4}  # process data bytes: function code

    def __init__(self, chip, image, clock_hz=48_000_000):
        if clock_hz % 48_000_000:
            raise ValueError("MVB needs a core clock that is a multiple of 48 MHz")
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(out_base=0, out_count=1, set_base=0, set_count=2, threshold=16,
                       out_msb_first=True, clkdiv=clock_hz // 48_000_000, auto=4)
        for addr, value in ((pe.CRC_POLY, 0xF4), (pe.CRC_POLY + 1, 0),
                            (pe.CRC_INIT, 0), (pe.CRC_INIT + 1, 0)):
            chip.write(addr, value)
        chip.run()  # the line is low from the program's first instruction
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL})

    @classmethod
    def master(cls, port, size):
        """A master frame asking for process data port [port] of [size]
        bytes: the function code and the address."""
        if size not in cls.F_CODES or not 0 <= port < 4096:
            raise ValueError("process data is 2, 4, 8, 16 or 32 bytes from a port below 4096")
        return ("master", [(cls.F_CODES[size] << 12) | port])

    @staticmethod
    def slave(words):
        """A slave frame of 1, 2, 4, 8 or 16 16-bit words."""
        if len(words) not in (1, 2, 4, 8, 16) or not all(0 <= w < 65536 for w in words):
            raise ValueError("a slave frame is 1, 2, 4, 8 or 16 words")
        return ("slave", list(words))

    @staticmethod
    def words(frame):
        kind, ws = frame
        return [(0x8000 if kind == "master" else 0) | (len(ws) - 1)] + ws

    def send(self, frames):
        """Send frames ([Mvb.master(...) or Mvb.slave(...), ...]) from the
        packet buffer, each after eight bit times of silence."""
        words = []
        for f in frames:
            words += self.words(f)
        self.chip.write(self.BUF_CTRL, 0)
        self.chip.write(self.BUF_PTR, 0)
        self.chip.write_many([(self.BUF_DATA, w) for w in words])
        self.chip.write(self.BUF_PTR, 0)
        self.chip.write(self.BUF_END, len(words))
        self.chip.write(self.BUF_CTRL, 1)  # play into thread 0's TX FIFO


class Ltc:
    """SMPTE linear timecode at 25 frames a second (ltc.hex): the line on
    pin 0, push-pull, for a level shifter to an audio input. The chip
    sends the frames back to back in biphase mark code, makes the sync
    word and the polarity correction bit (59); the host sends each frame's
    time and user bits, and has a frame's time (40 ms) to send the next.
    A half bit is 100 ticks: the clock must be a multiple of 400 kHz."""

    def __init__(self, chip, image, clock_hz=10_000_000):
        if clock_hz % 400_000:
            raise ValueError("the clock must be a multiple of 400 kHz")
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(out_base=0, out_count=1, set_base=0, set_count=1, threshold=16,
                       clkdiv=clock_hz // 400_000, auto=4)
        for addr, value in ((pe.CRC_POLY, 1), (pe.CRC_POLY + 1, 0),
                            (pe.CRC_INIT, 0), (pe.CRC_INIT + 1, 0)):
            chip.write(addr, value)
        chip.run()
        chip.set_pin_modes({0: pe.PUSH_PULL})

    @staticmethod
    def words(hours, minutes, seconds, frames, user=(0,) * 8, colour=False):
        """A frame's four words: the time in BCD, the eight user-bit
        nibbles (the first in bits 4-7) and the colour frame flag; bit 59
        is the chip's."""
        if not (0 <= hours < 24 and 0 <= minutes < 60 and 0 <= seconds < 60 and 0 <= frames < 25
                and len(user) == 8 and all(0 <= u < 16 for u in user)):
            raise ValueError("a time of day at 25 frames a second, and 8 nibbles")
        def word(value, u0, u1, flags=0):
            return (value % 10) | (u0 << 4) | ((value // 10) << 8) | (flags << 10) | (u1 << 12)
        return [word(frames, user[0], user[1], int(colour) << 1), word(seconds, user[2], user[3]),
                word(minutes, user[4], user[5]), word(hours, user[6], user[7])]

    def send(self, frames):
        """Send frames: [(hours, minutes, seconds, frames), ...] or
        [(time, user), ...]."""
        for f in frames:
            time, user = (f[0], f[1]) if len(f) == 2 else (f, (0,) * 8)
            for w in self.words(*time, user=user):
                self.chip.push(w)


class Dcc:
    """DCC (NMRA S-9.2), the track signal of a model railway (dcc.hex): the
    chip as the command station's signal generator. P0 and P1 are the two
    rails' signals, always opposite, for an H bridge's two inputs. A 1 is
    two halves of 58 us, a 0 two of 100 us; the chip makes the preamble,
    the start bits, the error detection byte and the end bit, and the host
    gives each packet's bytes. A station must keep the track fed: send()
    puts idle packets between the host's, and the host should call idle()
    whenever it has nothing else to send. The clock must be a whole number
    of MHz (a tick is 1 us)."""

    IDLE = [0xFF, 0x00]

    def __init__(self, chip, image, clock_hz=10_000_000):
        if clock_hz % 1_000_000 or not 0 < clock_hz // 1_000_000 < 65536:
            raise ValueError("the clock must be a whole number of MHz")
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(set_base=0, set_count=2, threshold=16, out_msb_first=True,
                       clkdiv=clock_hz // 1_000_000)
        chip.run()
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL})

    @staticmethod
    def speed28(address, speed, forward=True):
        """A baseline packet: a locomotive at a short address (1 to 127)
        to speed step 0 to 28 (0 stop), in the 28-step code of S-9.2."""
        if not 1 <= address <= 127 or not 0 <= speed <= 28:
            raise ValueError("a short address is 1 to 127, and a speed 0 to 28")
        code = 0 if speed == 0 else speed + 3  # steps 1 to 28 are codes 4 to 31
        return [address, 0x40 | (int(forward) << 5) | ((code & 1) << 4) | (code >> 1)]

    @staticmethod
    def functions(address, f0=False, f1=False, f2=False, f3=False, f4=False):
        """Function group one (F0 to F4) for a locomotive at a short address."""
        if not 1 <= address <= 127:
            raise ValueError("a short address is 1 to 127")
        bits = (int(f0) << 4) | int(f1) | (int(f2) << 1) | (int(f3) << 2) | (int(f4) << 3)
        return [address, 0x80 | bits]

    @staticmethod
    def speed128(address, speed, forward=True):
        """A locomotive at a long address (128 to 10239) to speed step 0 to
        126 in the 128-step code of S-9.2.1."""
        if not 128 <= address <= 10239 or not 0 <= speed <= 126:
            raise ValueError("a long address is 128 to 10239, and a speed 0 to 126")
        return [0xC0 | (address >> 8), address & 0xFF, 0x3F,
                (int(forward) << 7) | (speed + 1 if speed else 0)]

    @staticmethod
    def words(packet):
        """A packet's TX words: each byte in bits 15-8, bit 0 set on the
        last; the error detection byte is the chip's."""
        if not 2 <= len(packet) <= 5 or not all(0 <= b <= 255 for b in packet):
            raise ValueError("a packet is 2 to 5 bytes before its error detection byte")
        return [(b << 8) | (i == len(packet) - 1) for i, b in enumerate(packet)]

    def send(self, packets):
        """Send packets, each a list of bytes."""
        for p in packets:
            for w in self.words(p):
                self.chip.push(w)

    def idle(self, n=1):
        """n idle packets, to keep the track fed."""
        self.send([self.IDLE] * n)


OPENTHERM_SLAVE, OPENTHERM_LATE, OPENTHERM_HUNT = 128, 113, 129  # Firmware.opentherm_slave, _late, _hunt


class OpenTherm:
    """OpenTherm v2.2 (opentherm.hex), between a room thermostat (the
    master) and a boiler (the slave): either end, or both at once on two
    threads, the master on thread 0 driving pin 0 and reading pin 1, the
    slave on thread 1 driving pin 1 and reading pin 0. Each pin needs an
    OpenTherm interface (the line is 24 V); high is the line's active
    state. The chip makes the parity bit, the Manchester code at 1000
    bit/s and the start and stop bits, and checks the frames it receives;
    the master waits up to 800 ms for each answer and 100 ms after it, and
    the slave answers a request 21 ms after it at the soonest and ignores
    one that is not a good frame. A tick is 50 us: the clock must be a
    multiple of 20 kHz. Frames are (message type, data-id, data-value)."""

    READ_DATA, WRITE_DATA, INVALID_DATA = 0, 1, 2
    READ_ACK, WRITE_ACK, DATA_INVALID, UNKNOWN_DATAID = 4, 5, 6, 7

    def __init__(self, chip, image, master=True, slave=True, clock_hz=10_000_000):
        if clock_hz % 20_000 or not 0 < clock_hz // 20_000 < 65536 or not (master or slave):
            raise ValueError("the clock must be a multiple of 20 kHz, and one end at least")
        self.chip = chip
        chip.stop()
        chip.load(image)
        threads = []
        for t, on in ((0, master), (1, slave)):
            if not on:
                continue
            chip.configure(thread=t, start=OPENTHERM_SLAVE if t else 0, out_base=t, out_count=1,
                           in_base=1 - t, threshold=16, timeout_vector=OPENTHERM_HUNT if t else OPENTHERM_LATE,
                           timeout=500, clkdiv=clock_hz // 20_000, out_msb_first=True,
                           in_msb_first=True, auto=8)
            for addr, value in ((pe.CRC_POLY, 1), (pe.CRC_POLY + 1, 0),
                                (pe.CRC_INIT, 0), (pe.CRC_INIT + 1, 0)):
                chip.write(addr + t * pe.BANK, value)
            threads.append(t)
        chip.run(threads=tuple(threads))  # the program drives its line low first
        chip.set_pin_modes({t: pe.PUSH_PULL for t in threads})

    @staticmethod
    def words(msg_type, data_id, value):
        """A frame's TX words; the parity bit is the chip's."""
        if not (0 <= msg_type < 8 and 0 <= data_id < 256 and 0 <= value < 65536):
            raise ValueError("a message type is 0 to 7, a data-id 0 to 255, a value 16 bits")
        return [(msg_type << 12) | data_id, value]

    @staticmethod
    def frame(hi, lo):
        """A received frame from its two RX words, or None where the master
        had no good answer (0xFFFF 0xFFFF)."""
        if hi & 0x8000:
            return None
        return ((hi >> 12) & 7, hi & 0xFF, lo)

    @staticmethod
    def f88(x):
        """A temperature or a percentage as OpenTherm's f8.8: 55.0 is 0x3700."""
        if not -128 <= x < 128:
            raise ValueError("f8.8 holds -128 to 127.996")
        return int(round(x * 256)) & 0xFFFF

    @staticmethod
    def from_f88(v):
        return (v - 65536 if v & 0x8000 else v) / 256

    def send(self, msg_type, data_id, value=0, slave=False):
        """Queue a frame: a request from the master, or the slave's answer."""
        for w in self.words(msg_type, data_id, value):
            self.chip.push(w, thread=int(slave))

    def waiting(self, slave=False):
        """Whether a received frame is waiting to be taken."""
        return self.chip.status(int(slave))["rx_level"] > 0

    def receive(self, slave=False):
        """The next frame received: the answer to the master's request, or a
        request to the slave. Waits for it."""
        t = int(slave)
        hi = self.chip.pop(thread=t)
        return self.frame(hi, self.chip.pop(thread=t))

    def read(self, data_id, value=0):
        """The master asks for a data-id; returns the answer, or None."""
        self.send(self.READ_DATA, data_id, value)
        return self.receive()

    def write(self, data_id, value):
        """The master writes a data-id; returns the answer, or None."""
        self.send(self.WRITE_DATA, data_id, value)
        return self.receive()


# Firmware.railcom_decoder_start, railcom_decoder_vector, railcom_sender_idle
# and railcom_detector_vector; sim/test_railcom.ml checks them.
RAILCOM_DECODER_START, RAILCOM_DECODER_VECTOR, RAILCOM_SENDER_IDLE, RAILCOM_DETECTOR_VECTOR = 16, 4, 6, 73

# RCN-217 table 2: the 4-of-8 code of each 6-bit value.
RAILCOM_CODE = (
    0xAC, 0xAA, 0xA9, 0xA5, 0xA3, 0xA6, 0x9C, 0x9A, 0x99, 0x95, 0x93, 0x96, 0x8E, 0x8D, 0x8B, 0xB1,
    0xB2, 0xB4, 0xB8, 0x74, 0x72, 0x6C, 0x6A, 0x69, 0x65, 0x63, 0x66, 0x5C, 0x5A, 0x59, 0x55, 0x53,
    0x56, 0x4E, 0x4D, 0x4B, 0x47, 0x71, 0xE8, 0xE4, 0xE2, 0xD1, 0xC9, 0xC5, 0xD8, 0xD4, 0xD2, 0xCA,
    0xC6, 0xCC, 0x78, 0x17, 0x1B, 0x1D, 0x1E, 0x2E, 0x36, 0x3A, 0x27, 0x2B, 0x2D, 0x35, 0x39, 0x33)


class RailCom:
    """RailCom (RCN-217), DCC's way back, on all four threads: a command
    station that makes the cutout after every packet (railcom_station.hex,
    thread 0, P0 and P1 as Dcc's), a locomotive decoder at [address] that
    answers in it (railcom_decoder.hex reading P0 on thread 1,
    railcom_sender.hex driving the RailCom line P2 on thread 2, P3 and P4
    between them), and a detector reading P2 (railcom_detector.hex,
    thread 3). Any image may be None, to leave its part to a device
    outside: without the station, P0 and P1 come from a track interface;
    without the sender, P2 from a RailCom detector's comparator.

    The decoder sends its address in channel 1 after every good packet to
    a locomotive (ADR1 and ADR2 by turns) and, after one to its own
    address, the next answer given with answer() in channel 2, or an ACK.
    The coding is the host's: answers are codes (code(), datagram()), and
    the detector gives the codes it read (cutout(); decode() and
    datagrams() read them). Take each cutout's words before the next. A
    tick is 1 us, the detector's 0.25 us: the clock must be a multiple of
    4 MHz."""

    ACK, NAK = 0x0F, 0x3C

    def __init__(self, chip, station, decoder, sender, detector, address=3, clock_hz=40_000_000):
        if clock_hz % 4_000_000 or not 0 < clock_hz // 1_000_000 < 65536:
            raise ValueError("the clock must be a multiple of 4 MHz")
        if not 1 <= address <= 10239:
            raise ValueError("a locomotive address is 1 to 10239")
        us = clock_hz // 1_000_000
        self.chip = chip
        chip.stop()
        threads, modes = [], {}
        if station is not None:
            chip.load(station, threads=(0,))
            chip.configure(thread=0, set_base=0, set_count=2, threshold=16, out_msb_first=True, clkdiv=us)
            threads.append(0)
            modes.update({0: pe.PUSH_PULL, 1: pe.PUSH_PULL})
        if decoder is not None:
            chip.load(decoder, threads=(1,))
            chip.configure(thread=1, start=RAILCOM_DECODER_START, set_base=3, set_count=2, threshold=8,
                           in_msb_first=True, timeout_vector=RAILCOM_DECODER_VECTOR, timeout=77,
                           clkdiv=us, auto=8)  # the CRC register follows IN
            for k, (p, i) in enumerate(((0x80, 0), (0, 0))):  # an 8-bit rotation: the exclusive or
                chip.write(pe.CRC_POLY + pe.BANK + k, p)  # thread 1's bank, its pair just selected
                chip.write(pe.CRC_INIT + pe.BANK + k, i)
            threads.append(1)
            modes.update({3: pe.PUSH_PULL, 4: pe.PUSH_PULL})
        if sender is not None:
            chip.load(sender, threads=(2,))
            chip.configure(thread=2, out_base=2, out_count=1, set_base=2, set_count=1, threshold=16,
                           timeout_vector=RAILCOM_SENDER_IDLE, timeout=0, clkdiv=us, auto=1)
            threads.append(2)
            modes[2] = pe.PUSH_PULL
        if detector is not None:
            chip.load(detector, threads=(3,))
            chip.configure(thread=3, in_base=2, threshold=16, timeout_vector=RAILCOM_DETECTOR_VECTOR,
                           timeout=38, clkdiv=us // 4, auto=2)
            threads.append(3)
        if not threads:
            raise ValueError("one thread at least")
        chip.run(threads=tuple(threads))
        chip.set_pin_modes(modes)
        if decoder is not None:
            chip.push(self.decoder_word(address), thread=1)
        if sender is not None:
            for w in self.address_words(address):
                chip.push(w, thread=2)

    @staticmethod
    def code(value):
        """The 4-of-8 code of a 6-bit value."""
        if not 0 <= value < 64:
            raise ValueError("a code carries 6 bits")
        return RAILCOM_CODE[value]

    @staticmethod
    def decode(byte):
        """A received code's 6-bit value, "ACK", "NAK", or None if it is
        not a code (0: not sent)."""
        if byte in (0x0F, 0xF0):
            return "ACK"
        if byte == 0x3C:
            return "NAK"
        return RAILCOM_CODE.index(byte) if byte in RAILCOM_CODE else None

    @classmethod
    def datagram(cls, ident, data):
        """A 12-bit datagram: a 4-bit ID and 8 bits of data, two codes."""
        if not 0 <= ident < 16 or not 0 <= data < 256:
            raise ValueError("an ID is 4 bits and the data 8")
        return [cls.code((ident << 2) | (data >> 6)), cls.code(data & 0x3F)]

    @classmethod
    def datagrams(cls, codes):
        """Codes read as 12-bit datagrams (ID, data), and "ACK" or "NAK";
        None for a code that is not one, or a datagram cut short."""
        out, values = [], [cls.decode(b) for b in codes]
        k = 0
        while k < len(values):
            v = values[k]
            if isinstance(v, str):
                out.append(v)
                k += 1
            elif v is None or k + 1 >= len(values) or not isinstance(values[k + 1], int):
                out.append(None)
                k += 1
            else:
                out.append((v >> 2, ((v & 3) << 6) | values[k + 1]))
                k += 2
        return out

    @staticmethod
    def _pack(codes):
        return [codes[k] | (codes[k + 1] << 8) for k in range(0, len(codes), 2)]

    @staticmethod
    def decoder_word(address):
        """The decoder's address as a packet starts with it: a short address
        (1 to 127), or 0xC0 or its high bits, then its low byte."""
        if not 1 <= address <= 10239:
            raise ValueError("a locomotive address is 1 to 10239")
        return address if address < 128 else ((0xC0 | (address >> 8)) << 8) | (address & 0xFF)

    @classmethod
    def address_words(cls, address):
        """Channel 1's two datagrams, ADR1 and ADR2 (RCN-217 table 11)."""
        if not 1 <= address <= 10239:
            raise ValueError("a locomotive address is 1 to 10239")
        high, low = (0, address) if address < 128 else (0x80 | (address >> 8), address & 0xFF)
        return cls._pack(cls.datagram(1, high) + cls.datagram(2, low))

    @classmethod
    def answer_words(cls, codes):
        """An answer's three words: up to six codes, filled up with ACK."""
        if not 1 <= len(codes) <= 6 or not all(0 <= c <= 255 for c in codes):
            raise ValueError("an answer is 1 to 6 codes")
        return cls._pack(list(codes) + [cls.ACK] * (6 - len(codes)))

    def answer(self, codes):
        """The answer to the next packet to the decoder's own address."""
        for w in self.answer_words(codes):
            self.chip.push(w, thread=2)

    @staticmethod
    def pom_read(address, cv):
        """A POM (operations mode) read of a CV (1 to 1024) for a
        locomotive: RCN-214's verify byte, which the decoder answers in
        channel 2 with ID 0 and the CV's value."""
        if not 1 <= cv <= 1024 or not 1 <= address <= 10239:
            raise ValueError("a CV is 1 to 1024, an address 1 to 10239")
        head = [address] if address < 128 else [0xC0 | (address >> 8), address & 0xFF]
        return head + [0xE4 | ((cv - 1) >> 8), (cv - 1) & 0xFF, 0]

    def send(self, packets):
        """Send DCC packets, each a list of bytes (see Dcc)."""
        for p in packets:
            for w in Dcc.words(p):
                self.chip.push(w)

    def waiting(self):
        """Whether a cutout's words are waiting."""
        return self.chip.status(3)["rx_level"] >= 4

    def cutout(self):
        """The next cutout as the detector read it: channel 1's codes and
        channel 2's, those not sent left out. Waits for it."""
        words = [self.chip.pop(thread=3) for _ in range(4)]
        codes = [(w >> s) & 0xFF for w in words for s in (0, 8)]
        return [c for c in codes[:2] if c], [c for c in codes[2:] if c]
