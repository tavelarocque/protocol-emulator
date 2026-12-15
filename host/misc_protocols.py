# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# Drivers for Sony SIRC, Kaseikyo and Denon/Sharp infrared remotes, SLE
# 4442 memory cards, TI's BQ2022A (an SDQ part, on the 1-Wire engine) and
# Onkyo RI. Each takes a Chip from protocol_emulator.py and a firmware
# image, as the drivers there do.
#
# A module of its own for the reason extra_protocols.py is one: the Pico's
# memory. Copy the files you use to the board.

import protocol_emulator as pe


class SircTx:
    """Sony SIRC infrared transmitter with carrier (sirc_tx.hex): an IR LED
    on pin 0, lit when high. The firmware makes the whole frame and starts
    frames 45 ms apart, as a remote repeats them."""

    def __init__(self, chip, image, clock_hz=10_000_000, carrier_hz=40_000):
        self.chip = chip
        clkdiv = (clock_hz + carrier_hz) // (2 * carrier_hz)  # half a carrier period
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=1, threshold=16, in_msb_first=True,
                       clkdiv=clkdiv)
        chip.run()  # pins reset high: the firmware turns the LED off before the pin drives it
        chip.set_pin_modes({0: pe.PUSH_PULL})

    @staticmethod
    def words(command, address, bits=12, extended=0):
        """The TX words for one frame of [bits] (12, 15 or 20): a 7-bit
        command, then a 5-bit address (8 bits in a 15-bit frame), then in
        a 20-bit frame 8 extended bits."""
        width = {12: 5, 15: 8, 20: 5}.get(bits)
        if width is None:
            raise ValueError("a SIRC frame is 12, 15 or 20 bits")
        if not (0 <= command < 128 and 0 <= address < 1 << width
                and 0 <= extended < (256 if bits == 20 else 1)):
            raise ValueError("a field does not fit its bits")
        frame = command | (address << 7) | (extended << 12)
        return [bits, frame & 0xFFFF] + ([frame >> 16] if bits == 20 else [])

    def send(self, command, address, bits=12, extended=0, repeat=1):
        """Send the frame [repeat] times, 45 ms apart, as a remote does
        while its key is held."""
        w = self.words(command, address, bits, extended)
        for _ in range(repeat):
            for v in w:
                self.chip.push(v)


class Sle4442Error(Exception):
    pass


class Sle4442:
    """SLE 4442 memory card reader (sle4442.hex): RST on pin 0 and CLK on
    pin 1, push-pull; I/O on pin 2, open-drain, with the card's pull-up. A
    tick is 5 us, so the core clock must be a multiple of 200 kHz; CLK runs
    at 40 kHz."""

    READ_MAIN, READ_SECURITY, READ_PROTECTION = 0x30, 0x31, 0x34

    def __init__(self, chip, image, clock_hz=10_000_000):
        if clock_hz <= 0 or clock_hz % 200_000:
            raise ValueError("the core clock must be a multiple of 200 kHz")
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=1, sideset_count=1, set_base=0, set_count=3,
                       out_base=2, out_count=1, in_base=2, threshold=16,
                       clkdiv=clock_hz // 200_000)
        chip.run()  # RST low and I/O released before the pins drive
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL, 2: pe.OPEN_DRAIN})

    @staticmethod
    def words(n, reset=False, command=None):
        """The TX words for an operation: a reset, or a command (control,
        address, data), then [n] bytes clocked in from the card."""
        if not 0 <= n <= 511 or (reset and command is not None):
            raise ValueError("0 to 511 bytes, after a reset or a command")
        w = [n | (int(reset) << 9) | (int(command is not None) << 10)]
        if command is not None:
            control, address, data = command
            w += [control | (address << 8), (data << 8) | 1]
        return w

    def _run(self, n, reset=False, command=None):
        for v in self.words(n, reset, command):
            self.chip.push(v)
        return bytes([self.chip.pop() & 0xFF for _ in range(n)])

    def reset(self):
        """Reset the card; returns its 4-byte answer to reset. A card that
        is not there answers FF FF FF FF."""
        atr = self._run(4, reset=True)
        if atr == b"\xff\xff\xff\xff":
            raise Sle4442Error("no card")
        return atr

    def read_main(self, address=0):
        """Main memory from [address] to its end (address 255), as the
        card sends it."""
        if not 0 <= address <= 255:
            raise ValueError("address out of range")
        return self._run(256 - address, command=(self.READ_MAIN, address, 0))

    def read_protection(self):
        """The 32 protection bits, as 4 bytes: a 0 bit locks that byte of
        the first 32."""
        return self._run(4, command=(self.READ_PROTECTION, 0, 0))

    def read_security(self):
        """The 4 bytes of security memory: the error counter first (the
        reference data reads as zeros until the card is unlocked)."""
        return self._run(4, command=(self.READ_SECURITY, 0, 0))


class Bq2022a:
    """TI's BQ2022A, a 1-kbit EPROM on a single-wire SDQ interface, as in
    battery packs that identify themselves. Its reset, presence and time
    slots have 1-Wire's standard-speed timing, so it runs on the 1-Wire
    engine (onewire.hex) with no firmware of its own: [ow] is a
    protocol_emulator.OneWire. It answers READ ROM and SKIP ROM only, so
    it is alone on its wire."""

    READ_MEMORY = 0xF0  # with a CRC at the end of the field
    SIZE = 128  # bytes

    def __init__(self, ow):
        self.ow = ow

    def read_rom(self):
        """Family code (09h unless TI gave the customer another), 48-bit
        serial number and CRC8, checked."""
        return self.ow.read_rom()

    def read_memory(self, address=0):
        """The bytes from [address] to the end of the field. The part
        answers the command and address with their CRC8, and the data with
        its CRC8; both are checked."""
        if not 0 <= address < self.SIZE:
            raise ValueError("address out of range")
        self.ow.select()
        command = [self.READ_MEMORY, address & 0xFF, address >> 8]
        self.ow.write(command)
        if self.ow.read(1)[0] != pe.onewire_crc8(command):
            raise pe.OneWireError("the command and address came back with a bad CRC")
        data = self.ow.read(self.SIZE - address)
        if self.ow.read(1)[0] != pe.onewire_crc8(data):
            raise pe.OneWireError("data CRC error")
        return data


class Pxx1Tx:
    """FrSky PXX1 transmitter across two chained threads (pxx1_crc.hex on
    thread 0, pxx1_tx.hex on thread 1). Thread 0 computes the table-driven
    CRC-16 on-chip using the hardware CRC register and the 1-cycle xor
    instruction; thread 1 emits the unstuffed 0x7E flags, bit-stuffed body,
    and pulse-position line code (8 us low, 16 us '0', 24 us '1'): its
    ticks are 0.5 us, so [clock_hz] must be a multiple of 2 MHz (clkdiv 5
    at 10 MHz, 20 at 40 MHz)."""

    def __init__(self, chip, crc_image, tx_image, pin=0, clock_hz=10_000_000):
        if clock_hz <= 0 or clock_hz % 2_000_000 or clock_hz // 2_000_000 > 65535:
            raise ValueError("PXX1 needs a clock that is a multiple of 2 MHz")
        clkdiv = clock_hz // 2_000_000
        self.chip = chip
        chip.stop()
        chip.load(crc_image, threads=(0,))
        chip.load(tx_image, threads=(1,))
        chip.configure(thread=0, out_msb_first=False, in_msb_first=True,
                       threshold=16, clkdiv=0)
        chip.write(pe.CRC_POLY, 0x8408)
        chip.write(pe.CRC_POLY + 1, 0)
        chip.write(pe.CRC_INIT, 0)
        chip.write(pe.CRC_INIT + 1, 0)
        chip.configure(thread=1, set_base=pin, set_count=1,
                       out_msb_first=True, threshold=16, clkdiv=clkdiv)
        chip.set_pin_modes({pin: pe.PUSH_PULL})
        chip.run(threads=(0, 1), chain=True)

    @staticmethod
    def pack_payload(rx, flag1, flag2, channels, extra=0):
        """Pack the 16 payload bytes of a PXX1 frame (rx, flags, 8 12-bit
        channels in 4 pairs, extra byte)."""
        if len(channels) != 8:
            raise ValueError("PXX1 takes 8 channels")
        out = [rx & 0xFF, flag1 & 0xFF, flag2 & 0xFF]
        for i in range(0, 8, 2):
            a = channels[i] & 0xFFF
            b = channels[i + 1] & 0xFFF
            out.append(a & 0xFF)
            out.append(((a >> 8) & 0x0F) | ((b & 0x0F) << 4))
            out.append((b >> 4) & 0xFF)
        out.append(extra & 0xFF)
        return out

    def send_raw(self, payload):
        """Send a raw 16-byte payload; the chip appends the CRC-16 and flags."""
        for b in payload:
            self.chip.push(b & 0xFF, thread=0)
        self.chip.push(0x100, thread=0)

    def send(self, rx, flag1, flag2, channels, extra=0):
        """Pack and transmit a complete PXX1 frame."""
        self.send_raw(self.pack_payload(rx, flag1, flag2, channels, extra))


class Ws2812Tx:
    """WS2812 LED strip on pin 0 (ws2812.hex, the program written blind in
    examples/ws2812, whose encode() makes the words). The program counts
    in ticks of 100 ns, so the clock divider is the clock over 10 MHz,
    rounded, and the tick must come within 10% of 100 ns: the strip
    allows 150 ns either way on a pulse of up to 9 ticks. [first]: words
    queued before the thread starts (up to four), so no bit of the first
    frame waits on the host."""

    START = 5

    def __init__(self, chip, image, clock_hz=10_000_000, first=()):
        clkdiv = (clock_hz + 5_000_000) // 10_000_000
        if not 1 <= clkdiv <= 65535 or abs(clock_hz - 10_000_000 * clkdiv) * 10 > clock_hz:
            raise ValueError("no clock divider gives 100 ns ticks within 10%% at %d Hz" % clock_hz)
        if len(first) > pe.FIFO_DEPTH:
            raise ValueError("at most %d words before the start" % pe.FIFO_DEPTH)
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(start=self.START, sideset_base=0, sideset_count=1, threshold=16,
                       out_msb_first=True, clkdiv=0 if clkdiv == 1 else clkdiv)
        for w in first:
            chip.push(w)
        chip.run()
        chip.set_pin_modes({0: pe.PUSH_PULL})  # an output once the thread holds it low

    def write(self, words):
        for w in words:
            self.chip.push(w)


class Joybus:
    """Joybus, the N64 and GameCube controller bus, both ends on one wire:
    the console on thread 0 (joybus_console.hex, P0) and a wired GameCube
    controller on thread 1 (joybus_controller.hex, P1), both open-drain. On
    a board P0 and P1 are joined to the one line, which has a pull-up
    (1 kohm to 3.3 V on a GameCube); use only the end you need to talk to a
    real controller or a real console. A bit is 4 us: a 0 is 3 us low, a 1
    is 1 us low. The tick is 0.25 us, so the clock must be a multiple of
    4 MHz (CLKDIV 10 at 40 MHz).

    The console sends any command of 1 to 4 bytes and reads an answer of 1
    to 16 bytes, giving up after 50 us of quiet. The controller answers
    identify (0x00) and reset (0xFF) with 09 00 03, origin (0x41) with the
    next state and two bytes of 0, and poll (0x40 0x03 0x0r) with the next
    state; nothing else. A poll or an origin takes one state, and the
    controller listens only while it holds the next one: give() it a state
    before each."""

    CONSOLE_FAIL = 25  # Firmware.joybus_console_fail
    CONTROLLER_IDLE = 0  # Firmware.joybus_controller_idle
    AUTOPUSH = 2
    IDENTITY = [0x09, 0x00, 0x03]  # a standard wired GameCube controller

    def __init__(self, chip, console_image, controller_image, clock_hz=40_000_000):
        if clock_hz % 4_000_000 or not 0 < clock_hz // 4_000_000 < 65536:
            raise ValueError("Joybus needs a clock that is a multiple of 4 MHz")
        clkdiv = clock_hz // 4_000_000
        self.chip = chip
        chip.stop()
        chip.load(console_image, threads=(0,))
        chip.load(controller_image, threads=(1,))
        chip.configure(thread=0, set_base=0, out_base=0, in_base=0, threshold=16,
                       out_msb_first=True, in_msb_first=True, auto=self.AUTOPUSH,
                       timeout_vector=self.CONSOLE_FAIL, timeout=200, clkdiv=clkdiv)
        chip.configure(thread=1, set_base=1, out_base=1, in_base=1, threshold=16,
                       out_msb_first=True, in_msb_first=True,
                       timeout_vector=self.CONTROLLER_IDLE, timeout=24, clkdiv=clkdiv)
        chip.run(threads=(0, 1))
        chip.set_pin_modes({0: pe.OPEN_DRAIN, 1: pe.OPEN_DRAIN})

    @staticmethod
    def _pack(data):
        data = list(data)
        if len(data) % 2:
            data.append(0)
        return [(data[i] << 8) | data[i + 1] for i in range(0, len(data), 2)]

    @classmethod
    def words(cls, command, answer):
        """The console's TX words: a header (the command's bits less one in
        bits 15-11, the answer's less one in 10-4, the zeros that fill the
        answer's last word in 3-0), then the command two bytes a word."""
        command = list(command)
        if not 1 <= len(command) <= 4 or not 1 <= answer <= 16:
            raise ValueError("a command is 1 to 4 bytes, an answer 1 to 16")
        if not all(0 <= b <= 255 for b in command):
            raise ValueError("a byte is 0 to 255")
        a = 8 * answer
        return [((8 * len(command) - 1) << 11) | ((a - 1) << 4) | (-a % 16)] + cls._pack(command)

    def transfer(self, command, answer):
        """Send [command] and read an answer of [answer] bytes: the bytes,
        or None if the controller did not answer them all. The words go
        back to back, as the command's second word is needed 64 us after
        its first bit."""
        self.chip.write_many([(pe.TX_FIFO, w) for w in self.words(command, answer)])
        got = [self.chip.pop(thread=0) for _ in range((answer + 1) // 2)]
        if self.chip.pop(thread=0):
            return None
        return [b for w in got for b in (w >> 8, w & 0xFF)][:answer]

    def identify(self):
        return self.transfer([0x00], 3)

    def reset(self):
        return self.transfer([0xFF], 3)

    def origin(self):
        return self.transfer([0x41], 10)

    def poll(self, rumble=False):
        return self.transfer([0x40, 0x03, int(bool(rumble))], 8)

    @staticmethod
    def state(buttons=0x0080, stick=(0x80, 0x80), c_stick=(0x80, 0x80), triggers=(0, 0)):
        """A GameCube controller's 8 bytes: the buttons (16 bits, the
        first byte A, B, X, Y and Start in bits 0-4, the second D-pad, Z,
        R, L and bit 7 always set), the main stick's X and Y, the C stick's,
        and the analog triggers, L then R."""
        state = [buttons >> 8, buttons & 0xFF, stick[0], stick[1], c_stick[0], c_stick[1],
                 triggers[0], triggers[1]]
        if not 0 <= buttons <= 0xFFFF or not all(0 <= b <= 255 for b in state):
            raise ValueError("buttons are 16 bits, every axis and trigger 0 to 255")
        return state

    def give(self, state):
        """Queue the controller's next state (8 bytes): the answer to the
        next poll or origin."""
        state = list(state)
        if len(state) != 8 or not all(0 <= b <= 255 for b in state):
            raise ValueError("a state is 8 bytes")
        for w in self._pack(state):
            self.chip.push(w, thread=1)


class KaseikyoTx:
    """Kaseikyo infrared transmitter with carrier (kaseikyo_tx.hex), the
    48-bit Japanese format of Panasonic, Denon, JVC and others: an IR LED
    on pin 0, lit when high. The host gives the maker code, the device,
    the subdevice and the function; the chip makes the leader, the parity
    nibble, the check byte, every bit at 432 us a unit (16 carrier
    periods) and the 173 units of silence after the frame."""

    PANASONIC = 0x2002
    DENON = 0x3254

    def __init__(self, chip, image, clock_hz=10_000_000, carrier_hz=37_000):
        self.chip = chip
        clkdiv = (clock_hz + carrier_hz) // (2 * carrier_hz)  # half a carrier period
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=1, threshold=16, clkdiv=clkdiv)
        chip.run()  # pins reset high: the firmware turns the LED off before the pin drives it
        chip.set_pin_modes({0: pe.PUSH_PULL})

    @staticmethod
    def words(maker, device, subdevice, function):
        """The TX words for one frame: the 16-bit maker code, a 4-bit
        device, an 8-bit subdevice and an 8-bit function."""
        if not (0 <= maker <= 0xFFFF and 0 <= device < 16 and 0 <= subdevice < 256
                and 0 <= function < 256):
            raise ValueError("a field does not fit its bits")
        return [maker, (device << 4) | (subdevice << 8), function]

    def send(self, maker, device, subdevice, function, repeat=1):
        """Send the frame [repeat] times, as a remote does while its key
        is held; the three words of each go to the FIFO together."""
        w = self.words(maker, device, subdevice, function)
        for _ in range(repeat):
            for v in w:
                self.chip.push(v)


class DenonTx:
    """Denon and Sharp infrared transmitter with carrier (denon_tx.hex): an
    IR LED on pin 0, lit when high. A key press is two 15-bit frames, the
    second with the command and the extra bits inverted, each followed by
    165 units (43.6 ms) dark, a unit being 264 us (10 carrier periods);
    the host gives one word a press and the chip makes both frames."""

    DENON, SHARP = 0, 1  # the extra bits

    def __init__(self, chip, image, clock_hz=10_000_000, carrier_hz=38_000):
        self.chip = chip
        clkdiv = (clock_hz + carrier_hz) // (2 * carrier_hz)  # half a carrier period
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=1, threshold=15, clkdiv=clkdiv)
        chip.run()  # pins reset high: the firmware turns the LED off before the pin drives it
        chip.set_pin_modes({0: pe.PUSH_PULL})

    @staticmethod
    def words(address, command, extra=0):
        """The TX word for one key press: a 5-bit address, an 8-bit
        command, and the extra bits (DENON 0 or SHARP 1; the second bit,
        Sharp's check bit, must be 0: it marks the inverted frame)."""
        if not (0 <= address < 32 and 0 <= command < 256 and extra in (0, 1)):
            raise ValueError("a field does not fit its bits")
        return [address | (command << 5) | (extra << 13)]

    def send(self, address, command, extra=0, repeat=1):
        """Send the key press [repeat] times, as a remote does while the
        key is held."""
        w = self.words(address, command, extra)
        for _ in range(repeat):
            for v in w:
                self.chip.push(v)


class LegoPfTx:
    """LEGO Power Functions IR (lego_pf.hex), the speed remote's protocol,
    with its 38 kHz carrier: an IR LED on pin 0, lit when high. For each
    key press the host gives the first three nibbles; the firmware adds the
    LRC (0xF xor the three) and sends the message five times at the times
    LEGO's document gives for the channel. The driver keeps the toggle bit
    and flips it for each new command, as a remote does."""

    TV = 19  # Firmware.lego_pf_tv: the timeout vector
    TIMEOUT = 1214  # a unit of 16 ms is this, a tick for the wait and one for the vector

    def __init__(self, chip, image, clock_hz=10_000_000, carrier_hz=38_000):
        self.chip = chip
        self.toggle = 0
        clkdiv = (clock_hz + carrier_hz) // (2 * carrier_hz)  # half a carrier period
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=1, threshold=16, out_msb_first=True,
                       in_msb_first=True, timeout_vector=self.TV, timeout=self.TIMEOUT,
                       clkdiv=clkdiv)
        chip.run()  # pins reset high: the firmware turns the LED off before the pin drives it
        chip.set_pin_modes({0: pe.PUSH_PULL})

    @staticmethod
    def word(nibble1, nibble2, nibble3):
        """The TX word for a key press: nibbles 1 to 3 in bits 15:4."""
        if not all(0 <= n < 16 for n in (nibble1, nibble2, nibble3)):
            raise ValueError("a nibble is 0 to 15")
        return (nibble1 << 12) | (nibble2 << 8) | (nibble3 << 4)

    def _send(self, first_bit, escape, channel, nibble2, nibble3):
        if not 1 <= channel <= 4:
            raise ValueError("the channel is 1 to 4")
        self.chip.push(self.word((first_bit << 3) | (escape << 2) | (channel - 1), nibble2, nibble3))

    def send(self, channel, mode, data, address=0):
        """One command with the escape bit 0: [mode] is the 3-bit mode
        (0 extended, 1 combo direct, 4 to 7 single output), [data] its 4
        bits. Flips the toggle bit first."""
        if not (0 <= mode < 8 and address in (0, 1)):
            raise ValueError("the mode is 3 bits, the address bit 0 or 1")
        self.toggle ^= 1
        self._send(self.toggle, 0, channel, (address << 3) | mode, data)

    def combo_pwm(self, channel, b, a, address=0):
        """Combo PWM mode (escape 1): output B's and output A's 4-bit
        speeds. The first bit is the address bit; there is no toggle bit."""
        if address not in (0, 1):
            raise ValueError("the address bit is 0 or 1")
        self._send(address, 1, channel, b, a)


class RcMmTx:
    """RC-MM infrared transmitter (rc_mm.hex), with its 36 kHz carrier lit a
    quarter of each period: an IR LED on pin 0, lit when high. The firmware
    makes the header, each pair's mark and space, the last mark, and the
    frame period: frames of one length start 27.778 ms apart."""

    FILL = 6  # Firmware.rc_mm_fill: the timeout vector
    TIMEOUT = 131

    def __init__(self, chip, image, clock_hz=10_000_000, carrier_hz=36_000):
        self.chip = chip
        clkdiv = (clock_hz + 2 * carrier_hz) // (4 * carrier_hz)  # a quarter of a period
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=1, threshold=16, out_msb_first=True,
                       timeout_vector=self.FILL, timeout=self.TIMEOUT, clkdiv=clkdiv)
        chip.run()
        chip.set_pin_modes({0: pe.PUSH_PULL})

    @staticmethod
    def words(value, bits=12):
        """The TX words for one frame of [bits] (12, 24 or 32): the number of
        bits, then the bits from the top of a word down."""
        if bits not in (12, 24, 32):
            raise ValueError("an RC-MM frame is 12, 24 or 32 bits")
        if not 0 <= value < 1 << bits:
            raise ValueError("the value does not fit its bits")
        v = value << (32 - bits)
        return [bits, v >> 16] + ([v & 0xFFFF] if bits > 16 else [])

    def send(self, value, bits=12, repeat=1):
        """Send the frame [repeat] times, 27.778 ms apart."""
        w = self.words(value, bits)
        for _ in range(repeat):
            for v in w:
                self.chip.push(v)


class MfmWriter:
    """MFM, a floppy disk as a PC's controller writes it (IBM System 34
    format), across two chained threads: mfm_encode.hex on thread 0 makes
    the MFM cells, the A1 sync marks with their clock left out and each
    field's CRC-16-CCITT; mfm_write.hex on thread 1 puts them on P0, the
    drive's write data line, a 250 ns pulse low for each flux transition
    at 500 kbit/s (through a non-inverting open-collector buffer such as a
    7407). Write gate, step, direction and side select are the host's to
    drive. The host gives every byte of the track: gaps, sync zeros,
    address marks, IDs and data, and says where the marks and the CRCs go.

    [data_rate] is 500 kbit/s (1.44 MB disks) or 250 kbit/s (720 KB). A
    half cell is 8 ticks, so the clock must be a multiple of 16 times the
    rate (CLKDIV 5 at 40 MHz for 500 kbit/s)."""

    MARKS = 1  # three A1 marks; the CRC starts over at them
    CRC = 2  # the CRC, two bytes
    ID_MARK = 0xFE
    DATA_MARK = 0xFB
    SIZES = {128: 0, 256: 1, 512: 2, 1024: 3}

    def __init__(self, chip, encode_image, write_image, data_rate=500_000, clock_hz=40_000_000):
        tick = 16 * data_rate
        if data_rate <= 0 or clock_hz % tick or not 0 < clock_hz // tick < 65536:
            raise ValueError("the clock must be a multiple of 16 times the data rate")
        self.chip = chip
        chip.stop()
        chip.load(encode_image, threads=(0,))
        chip.load(write_image, threads=(1,))
        chip.configure(thread=0, threshold=8, out_msb_first=True)
        chip.write(pe.CRC_POLY, 0x8408)  # 0x1021, low power first
        chip.write(pe.CRC_POLY + 1, 0)
        chip.write(pe.CRC_INIT, 0xFFFF)
        chip.write(pe.CRC_INIT + 1, 0)
        chip.configure(thread=1, out_base=0, set_base=0, set_count=1, threshold=16, auto=1,
                       clkdiv=clock_hz // tick)
        chip.run(threads=(0, 1), chain=True)
        chip.set_pin_modes({0: pe.PUSH_PULL})  # high, no pulse, until the first word

    @classmethod
    def field(cls, mark, data):
        """A field's words: 12 bytes of 0x00, the marks, the address mark,
        the bytes, the CRC."""
        if not 0 <= mark <= 255 or not all(0 <= b <= 255 for b in data):
            raise ValueError("a byte is 0 to 255")
        return [0] * 12 + [cls.MARKS, mark << 8] + [b << 8 for b in data] + [cls.CRC]

    @staticmethod
    def gap(n, byte=0x4E):
        return [byte << 8] * n

    @classmethod
    def sector(cls, cylinder, head, sector, data, gap=50, gap3=54):
        """A sector's words: [gap] bytes of 0x4E, the ID field, 22 bytes of
        gap, the data field (128, 256, 512 or 1024 bytes) and [gap3] bytes
        of gap after it."""
        size = cls.SIZES.get(len(data))
        if size is None:
            raise ValueError("a sector is 128, 256, 512 or 1024 bytes")
        return (cls.gap(gap) + cls.field(cls.ID_MARK, [cylinder, head, sector, size]) + cls.gap(22)
                + cls.field(cls.DATA_MARK, data) + cls.gap(gap3))

    def send(self, words):
        """Push [words]; the host must keep up, a word every 16 us at
        500 kbit/s, or the line pauses there."""
        for w in words:
            self.chip.push(w)

    def play(self, words):
        """Play up to 1024 words from the packet buffer into thread 0, so
        no host has to keep up; returns at once. A play under way is cut
        short."""
        if not 0 < len(words) <= pe.BUF_WORDS:
            raise ValueError("the buffer holds 1 to %d words" % pe.BUF_WORDS)
        self.chip.write(pe.BUF_CTRL, 0)
        self.chip.write(pe.BUF_PTR, 0)
        self.chip.write_many([(pe.BUF_DATA, w) for w in words])
        self.chip.write(pe.BUF_PTR, 0)
        self.chip.write(pe.BUF_END, len(words) % pe.BUF_WORDS)
        self.chip.write(pe.BUF_CTRL, 1)  # play into thread 0


ONKYO_RI_TMO = 24  # Firmware.onkyo_ri_rx_tmo: the receiver's timeout vector


class OnkyoRi:
    """Onkyo RI (Remote Interactive), the control link between Onkyo
    audio components on a 3.5 mm jack (tip the signal, sleeve ground; 5 V
    logic, low while idle): a 12-bit code a message, most significant bit
    first, after a header (3 ms high, 1 ms low), each bit a 1 ms pulse and
    then 1 ms low for a 0 or 2 ms for a 1, and a footer (a 1 ms pulse),
    then 20 ms low. The chip is a component that sends codes
    (onkyo_ri_tx.hex on thread 0, driving pin 0), one that takes them
    (onkyo_ri_rx.hex on thread 1, reading pin 1), or both; give None for
    the image of the end that is not wanted. The sender makes every edge
    and the 20 ms after each message; the receiver checks each message's
    times, its header and footer, and hands over only good codes. It holds
    four for the host; while they wait, it misses what comes. A tick is
    50 us: the clock must be a multiple of 20 kHz. What a code does
    depends on the component that takes it (0x02F, for one, turns on an
    amplifier)."""

    def __init__(self, chip, tx_image=None, rx_image=None, clock_hz=10_000_000):
        if clock_hz % 20_000 or not 0 < clock_hz // 20_000 < 65536:
            raise ValueError("the clock must be a multiple of 20 kHz")
        if tx_image is None and rx_image is None:
            raise ValueError("the sender, the receiver, or both")
        self.chip = chip
        self.tx = tx_image is not None
        self.rx = rx_image is not None
        div = clock_hz // 20_000
        chip.stop()
        threads = []
        if self.tx:
            chip.load(tx_image, threads=(0,))
            chip.configure(thread=0, set_base=0, set_count=1, threshold=16,
                           out_msb_first=True, clkdiv=div)
            threads.append(0)
        if self.rx:
            chip.load(rx_image, threads=(1,))
            chip.configure(thread=1, in_base=1, threshold=16, in_msb_first=True,
                           timeout_vector=ONKYO_RI_TMO, timeout=40, clkdiv=div)
            threads.append(1)
        chip.run(threads=tuple(threads))  # the sender drives its line low first
        if self.tx:
            chip.set_pin_modes({0: pe.PUSH_PULL})

    @staticmethod
    def words(code):
        """A code's TX words: the code, 0 to 0xFFF."""
        if not 0 <= code <= 0xFFF:
            raise ValueError("a code is 12 bits, 0 to 0xFFF")
        return [code]

    def send(self, *codes):
        """Queue codes to send, each a message of its own, 20 ms or more
        apart."""
        if not self.tx:
            raise ValueError("no sender")
        for c in codes:
            for w in self.words(c):
                self.chip.push(w)

    def receive(self):
        """The next code received. Waits for it."""
        if not self.rx:
            raise ValueError("no receiver")
        return self.chip.pop(thread=1) & 0xFFF

    def received(self):
        """The codes received since the last look, oldest first."""
        if not self.rx:
            raise ValueError("no receiver")
        out = []
        while True:
            w = self.chip.try_pop(thread=1)
            if w is None:
                return out
            out.append(w & 0xFFF)
