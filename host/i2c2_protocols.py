# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# Drivers for Futaba SBUS, the serial bus of radio control receivers, for
# SVI2, the serial VID interface between a processor and its voltage
# regulator, and for the TM1637 LED display driver's two-wire bus. Each
# takes a Chip from protocol_emulator.py and firmware images, as the
# drivers there do.
#
# A module of its own for the same reason more_protocols.py and
# extra_protocols.py are: the Pico's memory. Copy the files you use to the
# board.

import protocol_emulator as pe

# The packet buffer's registers (as in more_protocols.py, which need not
# be on the board for this).
BUF_CTRL, BUF_PTR, BUF_END, BUF_DATA = 0x68, 0x69, 0x6A, 0x6B
CRC_INVERT = 4  # for configure(auto=...)


class SbusTx:
    """Futaba SBUS transmitter (sbus_tx.hex) on pin 0, as a radio control
    receiver sends its channels: 100 kbit/s, the line resting low. The
    firmware makes each character (start bit, the 8 bits inverted, even
    parity, two stop bits); this class packs the channels into the 25
    bytes of a message and hands them over through the packet buffer, so
    that the bytes follow one another with no rest however slow the host
    is. A message is 3 ms long."""

    def __init__(self, chip, image, clock_hz=10_000_000, baud=100_000):
        bit = clock_hz // baud
        if clock_hz % baud or not 6 <= bit <= 65541:
            raise ValueError("%d Hz is not a whole bit time of 6 to 65541 clocks" % baud)
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(threshold=8, auto=CRC_INVERT)
        # The CRC register as a parity bit: polynomial 1, from 0.
        chip.write(pe.CRC_POLY, 1)
        chip.write(pe.CRC_POLY + 1, 0)
        chip.write(pe.CRC_INIT, 0)
        chip.write(pe.CRC_INIT + 1, 0)
        chip.write(BUF_CTRL, 0)
        chip.run()
        while chip.status()["pc"] == 0:  # the program's first instruction puts the line low
            pass
        chip.set_pin_modes({0: pe.PUSH_PULL})
        chip.push(bit - 6)

    @staticmethod
    def message(channels, ch17=False, ch18=False, frame_lost=False, failsafe=False):
        """The 25 bytes of a message: 0x0F, the sixteen channels (0 to
        2047 each) packed least significant bit first, the flags, 0x00."""
        if len(channels) != 16:
            raise ValueError("a message has 16 channels")
        packed, held, bits = [], 0, 0
        for value in channels:
            if not 0 <= value <= 2047:
                raise ValueError("a channel is 0 to 2047")
            held |= value << bits
            bits += 11
            while bits >= 8:
                packed.append(held & 0xFF)
                held >>= 8
                bits -= 8
        flags = int(ch17) | (int(ch18) << 1) | (int(frame_lost) << 2) | (int(failsafe) << 3)
        return [0x0F] + packed + [flags, 0x00]

    def send_bytes(self, data):
        """Send [data] (1023 bytes at most), each as one character, back
        to back, and return when the firmware has taken the last: it is
        then on the line, for 12 bit times at most."""
        data = list(data)
        if not 0 < len(data) < 1024:
            raise ValueError("1 to 1023 bytes")
        self.chip.write(BUF_CTRL, 0)
        self.chip.write(BUF_PTR, 0)
        self.chip.write_many([(BUF_DATA, b) for b in data])
        self.chip.write(BUF_PTR, 0)
        self.chip.write(BUF_END, len(data))
        self.chip.write(BUF_CTRL, 1)  # play into thread 0's TX FIFO
        while self.chip.read(BUF_PTR) != len(data) or self.chip.status()["tx_level"]:
            pass
        self.chip.write(BUF_CTRL, 0)

    def send(self, channels, ch17=False, ch18=False, frame_lost=False, failsafe=False):
        """One message. A receiver sends one every 7 or 14 ms."""
        self.send_bytes(self.message(channels, ch17, ch18, frame_lost, failsafe))


class Svi2:
    """SVI2, the serial VID interface 2.0 between an AMD processor and its
    voltage regulator, with the chip as either end or both: the processor
    (svi2_cpu.hex on thread 0, which makes SVC and sends commands, and
    svi2_cpu_svt.hex on thread 1, which reads telemetry) on pins 0 (SVC),
    1 (SVD, open-drain) and 2 (SVT), and the regulator (svi2_vr.hex on
    thread 2, which acknowledges and takes commands, and svi2_vr_svt.hex
    on thread 3, which sends telemetry) on pins 3 (SVC), 4 (SVD,
    open-drain) and 5 (SVT). On a board pins 0 and 3, 1 and 4, 5 and 2 are
    joined, through level shifters to the processor's I/O voltage. Leave
    out an end's images (None) to be only the other: the regulator to a
    real processor, or the processor to a real regulator. SVC is 16 ticks
    a period, [svc_hz] or the fastest below it the clock gives. What the
    threads give must be taken as it comes: command() takes each ACK
    word (while thread 0's RX FIFO is full SVC stops); call commands()
    and reports() often, as the regulator misses commands while thread
    2's RX FIFO is full (two commands fill it) and the processor misses
    reports while thread 1's is (two reports fill it)."""

    VOTF = 0x8000

    def __init__(self, chip, cpu_image=None, cpu_svt_image=None, vr_image=None,
                 vr_svt_image=None, clock_hz=10_000_000, svc_hz=500_000):
        if cpu_image is None and vr_image is None:
            raise ValueError("the processor, the regulator, or both")
        if cpu_svt_image is not None and cpu_image is None:
            raise ValueError("the telemetry reader needs the processor's clock")
        if vr_svt_image is not None and vr_image is None:
            raise ValueError("the telemetry sender comes with the regulator")
        div = pe.clkdiv_for(clock_hz, svc_hz, 16)
        self.chip = chip
        self.cpu = cpu_image is not None
        self.cpu_svt = cpu_svt_image is not None
        self.vr = vr_image is not None
        self.vr_svt = vr_svt_image is not None
        chip.stop()
        threads, modes = [], {}
        if self.cpu:
            chip.load(cpu_image, threads=(0,))
            chip.configure(thread=0, out_base=1, set_base=1, in_base=1, sideset_base=0,
                           sideset_count=1, threshold=16, out_msb_first=True,
                           in_msb_first=True, auto=1, clkdiv=div)  # autopull
            threads.append(0)
            modes[0], modes[1] = pe.PUSH_PULL, pe.OPEN_DRAIN
        if self.cpu_svt:
            chip.load(cpu_svt_image, threads=(1,))
            chip.configure(thread=1, in_base=2, threshold=16, in_msb_first=True, clkdiv=div)
            threads.append(1)
        if self.vr:
            chip.load(vr_image, threads=(2,))
            chip.configure(thread=2, set_base=4, in_base=4, threshold=16, in_msb_first=True,
                           clkdiv=div)
            threads.append(2)
            modes[4] = pe.OPEN_DRAIN
        if self.vr_svt:
            chip.load(vr_svt_image, threads=(3,))
            chip.configure(thread=3, out_base=5, set_base=5, threshold=16, out_msb_first=True,
                           clkdiv=div)
            threads.append(3)
            modes[5] = pe.PUSH_PULL
        # Push-pull pins are high from reset, SVC's and SVT's idle level.
        chip.set_pin_modes(modes)
        chip.run(threads=tuple(threads))

    @staticmethod
    def words(vid, vdd1=True, vdd2=False, psi0_l=True, psi1_l=True, tfn=False,
              load_line=3, offset=2):
        """A command's two TX words for the processor: the select bits,
        then bytes 2 and 3 (PSI0_L and VID 7-1; VID 0, PSI1_L, TFN, the
        load-line slope trim and the offset trim). The power state bits
        are active low; load_line 3 and offset 2 are no change."""
        if not 0 <= vid <= 255 or not 0 <= load_line <= 7 or not 0 <= offset <= 3:
            raise ValueError("a VID is 0 to 255, a load-line trim 0 to 7, an offset trim 0 to 3")
        if not (vdd1 or vdd2):
            raise ValueError("a command sets VDD1, VDD2 or both")
        b2 = (int(psi0_l) << 7) | (vid >> 1)
        b3 = ((vid & 1) << 7) | (int(psi1_l) << 6) | (int(tfn) << 5) | (load_line << 2) | offset
        return [(int(vdd1) << 1) | int(vdd2), (b2 << 8) | b3]

    @staticmethod
    def microvolts(vid):
        """The voltage a VID asks for, in microvolts; None for off (0xF8
        to 0xFF)."""
        if not 0 <= vid <= 255:
            raise ValueError("a VID is 0 to 255")
        return None if vid >= 0xF8 else 1_550_000 - 6_250 * vid

    def command(self, vid, vdd1=True, vdd2=False, psi0_l=True, psi1_l=True, tfn=False,
                load_line=3, offset=2):
        """One command from the processor. Returns the regulator's three
        ACKs, True where it took the byte."""
        if not self.cpu:
            raise ValueError("no processor")
        for w in self.words(vid, vdd1, vdd2, psi0_l, psi1_l, tfn, load_line, offset):
            self.chip.push(w)
        acks = self.chip.pop()
        return tuple(not (acks >> k) & 1 for k in (2, 1, 0))

    def commands(self):
        """The commands the regulator took since the last call, oldest
        first, each a dict of its fields."""
        if not self.vr:
            raise ValueError("no regulator")
        out = []
        while True:
            b1 = self.chip.try_pop(thread=2)
            if b1 is None:
                return out
            rest = self.chip.pop(thread=2)
            b2, b3 = rest >> 8, rest & 0xFF
            out.append({"vdd1": bool(b1 & 4), "vdd2": bool(b1 & 2),
                        "vid": ((b2 & 0x7F) << 1) | (b3 >> 7), "psi0_l": bool(b2 & 0x80),
                        "psi1_l": bool(b3 & 0x40), "tfn": bool(b3 & 0x20),
                        "load_line": (b3 >> 2) & 7, "offset": b3 & 3})

    @staticmethod
    def report_words(report):
        """A report's TX words for the regulator: its 20 bits as bits 19-4
        and bits 3-0."""
        if not 0 <= report < 1 << 20 or report >> 18 == 2:
            raise ValueError("a report is 20 bits, of type 0, 1 or 3")
        return [report >> 4, report & 0xF]

    def report(self, vdd2, voltage, current):
        """A voltage and current report for VDD1 (vdd2 False) or VDD2: a
        9-bit voltage code and an 8-bit current."""
        if not 0 <= voltage <= 511 or not 0 <= current <= 255:
            raise ValueError("a voltage code is 0 to 511 and a current 0 to 255")
        self._send(self.report_words((int(bool(vdd2)) << 18) | (voltage << 9) | current))

    def report_voltages(self, vdd1, vdd2):
        """A report of both voltage codes."""
        if not 0 <= vdd1 <= 511 or not 0 <= vdd2 <= 511:
            raise ValueError("a voltage code is 0 to 511")
        self._send(self.report_words((3 << 18) | (vdd1 << 9) | vdd2))

    def votf_complete(self):
        """VOTF complete: the voltage last asked for is reached."""
        self._send([self.VOTF])

    def _send(self, words):
        if not self.vr_svt:
            raise ValueError("no telemetry sender")
        for w in words:
            self.chip.push(w, thread=3)

    def reports(self):
        """The reports the processor read since the last call, oldest
        first: ("votf",), ("vdd1", voltage, current), ("vdd2", voltage,
        current) or ("voltages", vdd1, vdd2)."""
        if not self.cpu_svt:
            raise ValueError("no telemetry reader")
        out = []
        while True:
            w = self.chip.try_pop(thread=1)
            if w is None:
                return out
            if w == self.VOTF:
                out.append(("votf",))
                continue
            r = (w << 4) | self.chip.pop(thread=1)
            kind, high, low = r >> 18, (r >> 9) & 0x1FF, r & 0x1FF
            if kind == 3:
                out.append(("voltages", high, low))
            else:
                out.append(("vdd2" if kind else "vdd1", high, low & 0xFF))


class Tm1637:
    """The TM1637 LED display driver and the microcontroller that drives
    it, on its two-wire bus (CLK; DIO, open-drain), with the chip as either
    end or both: the TM1637 (tm1637_bus.hex on thread 0, its serial
    interface, and tm1637_regs.hex on thread 1, its command decoder, joined
    by CHAIN) on pins 0 (CLK in) and 1 (DIO), and the controller
    (tm1637_ctl.hex on thread 2) on pins 2 (CLK out) and 3 (DIO). On a board
    pins 2 and 0 are joined and 1 and 3 are one wire with a pull-up. Leave
    out an end's images (None) to be only the other: a TM1637 to a real
    controller, or the controller of a real TM1637 module. CLK is 8 ticks a
    period, [clk_hz] or the fastest below it the clock gives, at most the
    data sheet's 500 kHz; key reads want it under 250 kHz. With both ends
    on one chip a tick is at least 4 clocks (the TM1637 needs about 25
    clocks between the 8th and 9th clocks of a command), and a real
    controller's CLK must stay low and high at least 4 clocks each.

    The controller sends what it is given and reads DIO on every bit:
    transaction() returns, for each byte, what DIO carried and whether it
    was acknowledged. The TM1637 acknowledges every byte, answers a key
    read with the newest key image key() gave it (no key until then), and
    hands over each display register written and each display control:
    call updates() often, as it stops the bus while 8 are waiting."""

    DISPLAY = 0x800  # an update that is display control, not a register
    BUS_REST = 10  # tm1637_bus's [rest], its timeout vector
    NO_KEY = 0xFF
    # The pulse widths of display control's B2-B0, in sixteenths.
    PULSE = (1, 2, 4, 10, 11, 12, 13, 14)
    # Segments a to g in bits 0 to 6, the decimal point bit 7.
    FONT = {"0": 0x3F, "1": 0x06, "2": 0x5B, "3": 0x4F, "4": 0x66, "5": 0x6D,
            "6": 0x7D, "7": 0x07, "8": 0x7F, "9": 0x6F, "A": 0x77, "B": 0x7C,
            "C": 0x39, "D": 0x5E, "E": 0x79, "F": 0x71, "-": 0x40, " ": 0x00}

    def __init__(self, chip, bus_image=None, regs_image=None, ctl_image=None,
                 clock_hz=10_000_000, clk_hz=100_000):
        if bus_image is None and ctl_image is None:
            raise ValueError("the controller, the TM1637, or both")
        if (bus_image is None) != (regs_image is None):
            raise ValueError("the TM1637 is two images, its bus and its registers")
        if clk_hz > 500_000:
            raise ValueError("CLK is at most 500 kHz")
        self.chip = chip
        self.tm1637 = bus_image is not None
        self.ctl = ctl_image is not None
        self.registers = [0] * 6
        self.on, self.pulse = False, 0
        chip.stop()
        threads, modes = [], {}
        if self.tm1637:
            chip.load(bus_image, threads=(0,))
            chip.configure(thread=0, out_base=1, set_base=1, in_base=1, threshold=8,
                           timeout=0, timeout_vector=self.BUS_REST, auto=1)  # autopull
            chip.load(regs_image, threads=(1,))
            chip.configure(thread=1, threshold=16)
            threads += [0, 1]
            modes[1] = pe.OPEN_DRAIN
        if self.ctl:
            div = pe.clkdiv_for(clock_hz, clk_hz, 8, least=4)
            chip.load(ctl_image, threads=(2,))
            chip.configure(thread=2, out_base=3, set_base=3, in_base=3, sideset_base=2,
                           sideset_count=1, threshold=16, clkdiv=div)
            threads.append(2)
            modes[2], modes[3] = pe.PUSH_PULL, pe.OPEN_DRAIN
        # Push-pull pins are high from reset, CLK's idle level.
        chip.set_pin_modes(modes)
        chip.run(threads=tuple(threads), chain=self.tm1637)

    @staticmethod
    def words(data):
        """A transaction's TX words for the controller: each byte, 0xFF for
        one to read, and bit 8 on the last, for STOP after it."""
        if not data or any(not 0 <= b <= 255 for b in data):
            raise ValueError("a transaction is one or more bytes")
        return [b | (0x100 if i == len(data) - 1 else 0) for i, b in enumerate(data)]

    @classmethod
    def segments(cls, text):
        """The digits' bytes for [text]: 0-9, A-F, '-' and ' ', each
        followed by an optional '.' for its decimal point."""
        out = []
        for c in text.upper():
            if c == "." and out and not out[-1] & 0x80:
                out[-1] |= 0x80
            elif c in cls.FONT:
                out.append(cls.FONT[c])
            else:
                raise ValueError("no segments for %r" % c)
        return out

    @staticmethod
    def key_code(k2, sg):
        """The byte a key read gives while the key on line K1 (k2 False) or
        K2 and segment line SG1 to SG8 is down."""
        if not 1 <= sg <= 8:
            raise ValueError("SG1 to SG8")
        return 0xE0 | (0x08 if k2 else 0x10) | (8 - sg)

    def transaction(self, data):
        """START, [data], STOP from the controller. Returns, for each byte,
        (what DIO carried, True if acknowledged)."""
        if not self.ctl:
            raise ValueError("no controller")
        out = []
        for w in self.words(data):
            self.chip.push(w, thread=2)
            r = self.chip.pop(thread=2)
            out.append((r & 0xFF, not r & 0x100))
        return out

    def display(self, digits, address=0, pulse=None, fixed=False):
        """Write [digits] (bytes, as segments() gives) from register
        [address]: the data command (fixed: each byte to the same register),
        the address command and the digits, and display control on at
        [pulse] (0-7) unless None. Returns True if every byte was
        acknowledged."""
        if not 0 <= address <= 5 or not digits or address + len(digits) > 6 and not fixed:
            raise ValueError("the digits go in registers 0 to 5")
        acks = self.transaction([0x44 if fixed else 0x40])
        acks += self.transaction([0xC0 | address] + list(digits))
        if pulse is not None:
            acks += self.transaction([self._control(True, pulse)])
        return all(a for _, a in acks)

    def brightness(self, pulse, on=True):
        """Display control: on or off, at pulse width [pulse] (0-7, 1/16 to
        14/16). Returns True if acknowledged."""
        return self.transaction([self._control(on, pulse)])[0][1]

    @staticmethod
    def _control(on, pulse):
        if not 0 <= pulse <= 7:
            raise ValueError("a pulse width is 0 to 7")
        return 0x80 | (int(bool(on)) << 3) | pulse

    def read_keys(self):
        """A key read: the data command 0x42 and the byte the TM1637
        answers. Returns that byte (0xFF: no key), or None if the command
        was not acknowledged."""
        (_, ack), (key, _) = self.transaction([0x42, 0xFF])
        return key if ack else None

    def key(self, code):
        """The TM1637's key image, a byte as key_code() gives (NO_KEY when
        none is down): its next key reads answer with it."""
        if not self.tm1637:
            raise ValueError("no TM1637")
        if not 0 <= code <= 255:
            raise ValueError("a key image is a byte")
        self.chip.push(code, thread=0)

    def updates(self):
        """What the TM1637 took since the last call, oldest first:
        ("digit", register, byte) or ("display", on, pulse). registers, on
        and pulse keep the state they leave."""
        if not self.tm1637:
            raise ValueError("no TM1637")
        out = []
        while True:
            w = self.chip.try_pop(thread=1)
            if w is None:
                return out
            if w & self.DISPLAY:
                self.on, self.pulse = bool(w & 8), w & 7
                out.append(("display", self.on, self.pulse))
            else:
                self.registers[w >> 8] = w & 0xFF
                out.append(("digit", w >> 8, w & 0xFF))
