# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# Drivers for the protocols added on v2.0: I2S, DMX512, Wiegand and NEC
# infrared (to send and to receive), RC-5 infrared, MDIO, DALI and LIN, and
# Modbus RTU framing for the UART. Each takes a Chip from
# protocol_emulator.py and a firmware image, as the drivers there do.
#
# They are a module of their own because of the Pico's memory: MicroPython
# compiles a module whole, and on an RP2040 one file holding every driver
# no longer fits. Copy both files to the board and import what you use.

import protocol_emulator as pe


class I2sTx:
    """I2S transmitter, 16-bit stereo (i2s_tx.hex): SCK on pin 0, WS on
    pin 1, SD on pin 2. SCK is core clock / (4 x clkdiv), at most [sck_hz]:
    2.5 MHz at 10 MHz, every cycle. [first]: up to two (left, right)
    frames queued before the clock starts."""

    START = 8  # Firmware.i2s_tx_start

    def __init__(self, chip, image, sck_hz=2_500_000, clock_hz=10_000_000, first=()):
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(start=self.START, sideset_base=0, sideset_count=2, out_base=2,
                       out_count=1, threshold=16, out_msb_first=True,
                       clkdiv=pe.clkdiv_for(clock_hz, sck_hz, 4))
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL, 2: pe.PUSH_PULL})
        for left, right in first:
            chip.write(pe.TX_FIFO, left & 0xFFFF)
            chip.write(pe.TX_FIFO, right & 0xFFFF)
        chip.run()

    def write(self, frames):
        for left, right in frames:
            self.chip.push(left & 0xFFFF)
            self.chip.push(right & 0xFFFF)


class DmxTx:
    """DMX512 transmitter on [pin] (dmx_tx.hex), 250 kbit/s."""

    def __init__(self, chip, image, clock_hz=10_000_000, pin=0):
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(out_base=pin, set_base=pin, threshold=9)
        chip.run()  # the firmware raises the line before the pin drives it
        chip.set_pin_modes({pin: pe.PUSH_PULL})
        chip.push(clock_hz // 250_000 - 4)

    def send(self, slots, start_code=0):
        """One packet: break, mark, the start code, then the slots."""
        self.chip.push(1 | (start_code << 1))
        for level in slots:
            self.chip.push(level << 1)


class WiegandTx:
    """Wiegand transmitter (wiegand_tx.hex): D0 on pin 0, D1 on pin 1; 50 us
    pulses, 1 ms apart."""

    def __init__(self, chip, image, clock_hz=10_000_000):
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(set_base=0, set_count=2, threshold=16, clkdiv=clock_hz // 40_000)
        chip.run()  # the firmware raises both lines before the pins drive them
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL})

    def send(self, bits):
        """A frame of bits (0 or 1), first bit first."""
        self.chip.push(len(bits) - 1)
        for k in range(0, len(bits), 16):
            self.chip.push(sum(b << i for i, b in enumerate(bits[k:k + 16])))

    def send26(self, facility, card):
        """The 26-bit format: even parity, 8-bit facility code, 16-bit card
        number, odd parity; each parity bit covers the 12 bits next to it."""
        data = [(facility >> (7 - k)) & 1 for k in range(8)]
        data += [(card >> (15 - k)) & 1 for k in range(16)]
        self.send([sum(data[:12]) & 1] + data + [1 ^ (sum(data[12:]) & 1)])


class NecTx:
    """NEC infrared transmitter with carrier (nec_tx.hex): an IR LED on pin
    0, lit when high."""

    def __init__(self, chip, image, clock_hz=10_000_000, carrier_hz=38_000):
        self.chip = chip
        clkdiv = (clock_hz + carrier_hz) // (2 * carrier_hz)  # half a carrier period
        self.leader = (9 * clock_hz + 1000 * clkdiv) // (2000 * clkdiv)  # 9 ms, in periods
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=1, threshold=16, clkdiv=clkdiv)
        chip.run()  # pins reset high: the firmware turns the LED off before the pin drives it
        chip.set_pin_modes({0: pe.PUSH_PULL})

    def send(self, address, command):
        self.chip.push(self.leader - 1)
        self.chip.push(address | ((address ^ 0xFF) << 8))
        self.chip.push(command | ((command ^ 0xFF) << 8))


class MdioError(Exception):
    pass


class Mdio:
    """MDIO controller, IEEE 802.3 clause 22 (mdio.hex): MDC on pin 0, MDIO
    on pin 1, open-drain, so the bus needs its pull-up. MDC is core clock /
    (4 x clkdiv), at most [mdc_hz]: 1.25 MHz by default, clkdiv 2 at 10 MHz
    and 8 at 40 MHz. The standard's limit is 2.5 MHz, at which a PHY that
    takes its full 300 ns to answer is read with no margin; above it is
    refused."""

    def __init__(self, chip, image, mdc_hz=1_250_000, clock_hz=10_000_000):
        if mdc_hz > 2_500_000:
            raise ValueError("MDC is at most 2.5 MHz")
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=1, out_base=1, in_base=1, threshold=16,
                       out_msb_first=True, in_msb_first=True,
                       clkdiv=pe.clkdiv_for(clock_hz, mdc_hz, 4))
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.OPEN_DRAIN})
        chip.run()
        self._words([0xFFFF])  # release the data line

    def _words(self, words):
        """Shift 16-bit words out; return what was on the line meanwhile."""
        read = []
        for word in words:
            self.chip.push(word)
            read.append(self.chip.pop())
        return read

    @staticmethod
    def _header(read, phy, reg):
        return (0b01 << 14) | ((0b10 if read else 0b01) << 12) | (phy << 7) | (reg << 2) | \
            (0b11 if read else 0b10)

    def write(self, phy, reg, value):
        self._words([0xFFFF, 0xFFFF, self._header(False, phy, reg), value])

    def read(self, phy, reg):
        back = self._words([0xFFFF, 0xFFFF, self._header(True, phy, reg), 0xFFFF])
        if back[2] & 1:
            raise MdioError("no PHY drove the turnaround bit")
        return back[3]


class DaliTx:
    """DALI forward frames on pin 0 (dali_tx.hex): the bus level, high when
    idle, for a DALI line driver."""

    def __init__(self, chip, image, clock_hz=10_000_000):
        self.chip = chip
        chip.stop()
        chip.load(image)
        # A tick is 1/8 of a half bit: 1/19200 s.
        chip.configure(sideset_base=0, sideset_count=1, threshold=16, out_msb_first=True,
                       clkdiv=(clock_hz + 9600) // 19200)
        chip.run()  # the firmware raises the bus before the pin drives it
        chip.set_pin_modes({0: pe.PUSH_PULL})

    def send(self, address, command):
        self.chip.push((address << 8) | command)


class Rc5Tx:
    """RC-5 infrared transmitter with carrier (rc5_tx.hex): an IR LED on pin
    0, lit when high."""

    def __init__(self, chip, image, clock_hz=10_000_000, carrier_hz=36_000):
        self.chip = chip
        self.toggle = 0
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=1, threshold=14, out_msb_first=True,
                       clkdiv=(clock_hz + carrier_hz) // (2 * carrier_hz))
        chip.run()  # pins reset high: the firmware turns the LED off before the pin drives it
        chip.set_pin_modes({0: pe.PUSH_PULL})

    def send(self, address, command, new_press=True):
        """One frame. The toggle bit flips for each new key press and stays
        for the repeats of a held key."""
        if new_press:
            self.toggle ^= 1
        self.chip.push(((0b11 << 12) | (self.toggle << 11) | (address << 6) | command) << 2)


class LinMaster:
    """LIN frames from the master, header and response, on pin 0: needs no
    firmware of its own, only the DMX512 transmitter (dmx_tx.hex), which is
    a UART that can send a break."""

    def __init__(self, chip, image, baud=19_200, clock_hz=10_000_000, pin=0):
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(out_base=pin, set_base=pin, threshold=9)
        chip.run()
        chip.set_pin_modes({pin: pe.PUSH_PULL})
        chip.push((clock_hz + baud // 2) // baud - 4)

    @staticmethod
    def protected_id(frame_id):
        bit = lambda k: (frame_id >> k) & 1
        p0 = bit(0) ^ bit(1) ^ bit(2) ^ bit(4)
        p1 = 1 ^ bit(1) ^ bit(3) ^ bit(4) ^ bit(5)
        return frame_id | (p0 << 6) | (p1 << 7)

    def send(self, frame_id, data):
        """Break, sync, protected identifier, data and the LIN 2 checksum
        (over the identifier and the data)."""
        pid = self.protected_id(frame_id)
        total = pid
        for byte in data:
            total += byte
            total = (total & 0xFF) + (total >> 8)
        self.chip.push(1 | (0x55 << 1))
        for byte in [pid] + list(data) + [total ^ 0xFF]:
            self.chip.push(byte << 1)


class Pwm:
    """PWM on pin 0 (pwm.hex), and so RC servo pulses. Times are in ticks of
    [tick_us] microseconds."""

    def __init__(self, chip, image, tick_us=1, clock_hz=10_000_000):
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=1, clkdiv=clock_hz * tick_us // 1_000_000)
        chip.run()  # pins reset high: the firmware lowers the pin before it drives
        chip.set_pin_modes({0: pe.PUSH_PULL})
        chip.stop()

    def set(self, high, period):
        """High for [high] ticks in every [period]. The pin holds its level
        for the moment it takes to change over."""
        self.chip.stop()
        self.chip.push(high - 2)
        self.chip.push(period - high - 3)
        self.chip.run()

    def servo(self, microseconds):
        """A servo pulse of that width every 20 ms (with a 1 us tick)."""
        self.set(microseconds, 20_000)


class NesPad:
    """NES gamepad (nes_pad.hex): latch on pin 0, clock on pin 1, data on
    pin 2."""

    BUTTONS = ("A", "B", "Select", "Start", "Up", "Down", "Left", "Right")

    def __init__(self, chip, image, clock_hz=10_000_000):
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=0, sideset_count=2, in_base=2, threshold=8,
                       in_msb_first=True, clkdiv=3 * clock_hz // 1_000_000)
        chip.run()  # the firmware lowers the latch before the pins drive
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL, 2: pe.INPUT})

    def read(self):
        """The buttons held down, as a list of their names."""
        self.chip.push(0)
        word = self.chip.pop()
        return [name for k, name in enumerate(self.BUTTONS) if not (word >> (7 - k)) & 1]


def modbus_crc16(data):
    """Modbus RTU's CRC: polynomial 0xA001 (reflected), start 0xFFFF."""
    crc = 0xFFFF
    for byte in data:
        crc ^= byte
        for _ in range(8):
            crc = (crc >> 1) ^ 0xA001 if crc & 1 else crc >> 1
    return crc


def modbus_frame(server, function, payload):
    """A Modbus RTU frame: server address, function code, payload, and the
    CRC low byte first. Send it with UartTx, and leave 3.5 character times
    of silence before the next."""
    body = bytes([server, function]) + bytes(payload)
    crc = modbus_crc16(body)
    return body + bytes([crc & 0xFF, crc >> 8])


class WiegandError(Exception):
    pass


class WiegandRx:
    """Wiegand receiver (wiegand_rx.hex): D0 on pin 0 and D1 on pin 1, which
    the firmware requires. The bus supplies the pull-ups."""

    def __init__(self, chip, image):
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(in_base=0, threshold=16, in_msb_first=True)
        chip.set_pin_modes({0: pe.INPUT, 1: pe.INPUT})
        chip.run()

    def expect(self, bits):
        """Tell the chip how long the next frame is; it then waits for it."""
        self.bits = bits
        self.chip.push(bits - 1)

    def read(self, patience=20000):
        """The frame asked for with [expect], first bit first. [patience]:
        how many looks at the chip before giving up on a frame that stopped
        short, whose bits are then thrown away."""
        bits = self.bits
        words = []
        for _ in range(patience):
            word = self.chip.try_pop()
            if word is not None:
                words.append(word)
                if 16 * len(words) >= bits:
                    break
        else:
            self.chip.stop()  # a stopped thread forgets what it had shifted in
            self.chip.run()
            raise WiegandError("no complete frame of %d bits" % bits)
        frame = []
        for k, word in enumerate(words):
            width = min(16, bits - 16 * k)
            frame += [(word >> (width - 1 - i)) & 1 for i in range(width)]
        return frame

    def read26(self, patience=20000):
        """After expect(26): the frame as (facility code, card number), its
        two parity bits checked."""
        frame = self.read(patience)
        data = frame[1:25]
        if frame[0] != sum(data[:12]) & 1 or frame[25] != 1 ^ (sum(data[12:]) & 1):
            raise WiegandError("parity")
        number = lambda field: sum(b << (len(field) - 1 - i) for i, b in enumerate(field))
        return number(data[:8]), number(data[8:])


class NecError(Exception):
    pass


class NecRx:
    """NEC infrared receiver (nec_rx.hex): an IR receiver module's output,
    low while it sees carrier, on pin 0."""

    START = 4  # Firmware.nec_rx_start

    def __init__(self, chip, image, clock_hz=10_000_000):
        self.chip = chip
        chip.stop()
        chip.load(image)
        # A tick is 1/16 of 562.5 us.
        chip.configure(start=self.START, in_base=0, threshold=16, timeout=128,
                       timeout_vector=0, clkdiv=(9 * clock_hz + 128_000) // 256_000)
        chip.set_pin_modes({0: pe.INPUT})
        chip.run()

    def read(self, patience=200000):
        """Wait for a frame; return (address, command). The address is 8 bits
        when its second byte is the complement of its first, 16 otherwise
        (the extended form). Raises NecError for a frame cut short or a
        command that fails its complement."""
        words = []
        for _ in range(patience):
            word = self.chip.try_pop()
            if word is not None:
                words.append(word)
                if len(words) == 2:
                    break
        else:
            raise NecError("no frame")
        address, command = words
        if command == 0:
            raise NecError("frame cut short")
        if (command ^ (command >> 8)) & 0xFF != 0xFF:
            raise NecError("command 0x%04X fails its complement" % command)
        if (address ^ (address >> 8)) & 0xFF == 0xFF:
            address &= 0xFF
        return address, command & 0xFF


# --- v2.1: the packet buffer, the CRC register, Ethernet -----------------------

AUTOPULL, AUTOPUSH, CRC_INVERT, CRC_IN = 1, 2, 4, 8  # for configure(auto=...)
CRC_POLY = 0x61  # low half; the high half follows. Thread 1's are + pe.BANK
CRC_INIT = 0x63
BUF_CTRL, BUF_PTR, BUF_END, BUF_DATA = 0x68, 0x69, 0x6A, 0x6B
BUF_WORDS = 1024
SMP_CTRL, SMP_TIME, SMP_SYNC, SMP_STATUS = 0x6C, 0x6D, 0x6E, 0x6F
SMP_PRE = 0x67


def set_crc(chip, poly, init, thread=0):
    """The thread's CRC register: its polynomial, low power first, and
    what it starts from. Both are 32 bits."""
    bank = pe.BANK * thread
    chip.write(CRC_POLY + bank, poly & 0xFFFF)
    chip.write(CRC_POLY + 1 + bank, poly >> 16)
    chip.write(CRC_INIT + bank, init & 0xFFFF)
    chip.write(CRC_INIT + 1 + bank, init >> 16)


class Buffer:
    """The packet buffer: 1024 words that stand in for the host at one end
    of one thread's FIFOs."""

    def __init__(self, chip):
        self.chip = chip

    def load(self, words, at=0):
        """Store [words] from [at] on. The buffer stops playing or
        recording first."""
        self.chip.write(BUF_CTRL, 0)
        self.chip.write(BUF_PTR, at)
        self.chip.write_many([(BUF_DATA, w) for w in words])

    def play(self, count, thread=0, at=0):
        """Play [count] words from [at] into the thread's TX FIFO."""
        self._go(1, count, thread, at)

    def record(self, count, thread=0, at=0):
        """Record up to [count] words from the thread's RX FIFO, from [at]."""
        self._go(2, count, thread, at)

    def _go(self, mode, count, thread, at):
        self.chip.write(BUF_CTRL, 0)
        self.chip.write(BUF_PTR, at)
        self.chip.write(BUF_END, (at + count) % BUF_WORDS)
        self.chip.write(BUF_CTRL, mode | (thread << 2))

    def position(self):
        """Where the pointer is: how far a play or a recording has got."""
        return self.chip.read(BUF_PTR)

    def read(self, count, at=0):
        """Take [count] words back from [at]."""
        self.chip.write(BUF_CTRL, 0)
        self.chip.write(BUF_PTR, at)
        return [self.chip.read(BUF_DATA) for _ in range(count)]


class EthernetTx:
    """10BASE-T Ethernet transmit (eth_tx.hex): TD+ on pin 0 and TD- on pin
    1, to a transformer through series resistors. The chip's clock must be
    40 MHz: a bit is 4 clocks, and nothing else gives 10 Mbit/s within the
    standard's 0.01%. The chip makes the preamble, the Manchester code, the CRC-32
    and the idle signal, and between frames the link pulses that tell the
    other end someone is there; the host supplies the frame."""

    START = 51  # eth_tx_origin; an odd number of bytes starts two words on
    LINK = 113  # eth_tx_link: where the program sends link pulses between frames
    TICK = 115  # eth_tx_tick: its timeout vector, which counts the waits between pulses

    def __init__(self, chip, image, clock_hz=40_000_000, link_us=16_000,
                 keep_link=False):
        """[link_us] is the time between link pulses, 16 ms by default (the
        standard allows 8 to 24 ms; tests shorten it). With keep_link,
        pulses continue during upload. Use one owner of the chip, starting
        from reset, and a fast port for the final handoff."""
        if clock_hz != 40_000_000:
            raise ValueError("10BASE-T transmit needs a 40 MHz clock")
        link_ticks = clock_hz // 1_000_000 * link_us // 10  # a tenth of it, in clocks
        if not 1 <= link_ticks <= 65535:
            raise ValueError("link pulses %d us apart are out of range" % link_us)
        self.chip = chip
        self.link_ticks = link_ticks
        self.keep_link = keep_link
        self._end = None
        self._parking = False
        chip.stop()
        chip.load(image)
        if keep_link:
            chip.bank(0)  # set_crc writes the currently selected pair
        set_crc(chip, 0xEDB88320, 0xFFFFFFFF)
        self.buffer = Buffer(chip)
        # Pins reset high. Both high is no voltage across the pair, which is
        # idle, so they can drive from now on; the program idles both low.
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL})
        self._configure(self.LINK)
        chip.run()

    def _configure(self, start):
        self.chip.configure(start=start, threshold=16, sideset_base=0, sideset_count=2,
                            timeout_vector=self.TICK, timeout=self.link_ticks,
                            auto=AUTOPULL | CRC_INVERT)

    def send(self, frame):
        """Send one frame: destination address to the end of the data, no
        frame check sequence. Shorter than 60 bytes, it is padded with
        zeros. With keep_link, wait for [sent] before calling again.
        Returns after launch, while the frame is still going out."""
        frame = bytes(frame)
        if self.keep_link and len(frame) > 1514:
            raise ValueError("Ethernet frame exceeds 1514 bytes without FCS")
        frame += bytes(max(0, 60 - len(frame)))
        odd = len(frame) & 1
        if odd:
            frame = b"\x00" + frame  # the first word holds one byte, in its top half
        words = [frame[k] | (frame[k + 1] << 8) for k in range(0, len(frame), 2)]
        if self.keep_link:
            return self._send_link(words, self.START + 2 * odd)
        self.chip.stop()
        self._configure(self.START + 2 * odd)
        self.buffer.load(words)
        self.buffer.play(len(words))
        self.chip.run()

    def _send_link(self, words, start):
        chip = self.chip
        if self._parking:
            raise RuntimeError("Ethernet TX park incomplete, reset required")
        s = chip.status()
        if not s["enabled"] or not self.LINK <= s["pc"] <= self.LINK + 4:
            raise RuntimeError("Ethernet TX busy or disabled")
        if s["tx_level"]:
            raise RuntimeError("Ethernet TX FIFO not empty")
        if self._end is not None and self.buffer.position() != self._end:
            raise RuntimeError("Ethernet TX playback incomplete")

        self.buffer.load(words)
        chip.write(BUF_PTR, 0)
        chip.write(BUF_END, len(words))
        chip.write(pe.START, start)
        # Only the empty pull is a stable low acknowledgement. STOP reloads
        # PAGE from START before playback can feed that pull.
        launch = [(pe.CTRL, 0), (pe.TIMEOUT_VECTOR, self.TICK),
                  (BUF_CTRL, 1), (pe.CTRL, 1)]
        self._parking = True
        chip.write(pe.TIMEOUT_VECTOR, self.START)
        for _ in range(512):  # even at 5 MHz SCK this spans a full wait
            s = chip.status()
            if not s["enabled"] or s["tx_level"]:
                raise RuntimeError("unexpected Ethernet TX state during park")
            if s["pc"] == self.START:
                chip.write_many(launch)
                self._end = len(words)
                self._parking = False
                return
            if not self.LINK <= s["pc"] <= self.LINK + 4:
                raise RuntimeError("unexpected Ethernet TX PC during park")
        # Never stop blindly. Leave playback off and the low pull requested.
        # Even if the vector write was lost, using just the top side-set bit
        # makes all idle instructions drive TD+ low. TD- is already low.
        chip.write(pe.SIDESET, 0x10)
        raise RuntimeError("Ethernet TX park timed out, reset required")

    def sent(self):
        """True once the frame is out and the program is back to link pulses."""
        if self._parking:
            return False
        return self.LINK <= self.chip.status()["pc"] <= self.LINK + 4


def set_sampler(chip, pin, blank, sample, wrap, sync=None, misses=0, invert=False,
                prescale=0, shift=0, stuff=0):
    """The bit sampler: clock recovery on [pin]. The threads then see the
    recovered bit on that pin and a one-cycle pulse for each bit on the
    next. [blank], [sample] and [wrap] count samples, two to a clock cycle:
    an edge is accepted once [blank] samples have passed since the last
    one, the bit is the level [sample] samples after it, and [wrap] samples
    with no edge are a bit time gone by, which is the end after [misses]
    of them in a row (7: never). With [sync], bits are passed on only once
    those 8 bits, first bit lowest, have gone by.

    For a slower line, [prescale] n (up to 1023) makes a sample n whole
    clock cycles, so a bit can last 32 n of them; the pulse then lasts n
    cycles too. With [shift] the bit and its pulse show [shift] pins on
    from [pin], and [pin] itself still shows the line. With [stuff] n the
    opposite bit after n equal bits in a row is a stuff bit and is taken
    out."""
    chip.write(SMP_CTRL, 0)
    chip.write(SMP_PRE, prescale | (shift << 10) | (stuff << 13))
    chip.write(SMP_TIME, blank | (sample << 5) | (wrap << 10))
    chip.write(SMP_SYNC, sync or 0)
    chip.write(SMP_CTRL, 1 | (pin << 1) | (int(invert) << 4) | (int(sync is not None) << 5)
               | (misses << 6))


class EthernetRx:
    """10BASE-T Ethernet receive (eth_rx.hex): the pair, through a
    transformer and a line receiver, on pin 2. Pin 3 is taken too. The
    chip's clock must be 40 MHz: the bit sampler's timing below is set for
    it. The chip recovers
    the sender's clock, decodes the Manchester code, finds the start of
    the frame, runs the CRC-32 and records the frame; the host reads it
    back when it likes."""

    EOF = 7  # eth_rx_eof: where the program goes when a frame's bits stop
    WAITING = 3  # where it waits for a frame's first bit
    RESIDUE = 0xDEBB20E3  # what the CRC register holds after a good frame

    def __init__(self, chip, image, clock_hz=40_000_000):
        if clock_hz != 40_000_000:
            raise ValueError("10BASE-T receive needs a 40 MHz clock")
        self.chip = chip
        chip.stop()
        chip.load(image)
        set_crc(chip, 0xEDB88320, 0xFFFFFFFF)
        self.buffer = Buffer(chip)
        set_sampler(chip, pin=2, blank=5, sample=1, wrap=11, sync=0xD5)

    def listen(self):
        """Start recording frames from the start of the buffer. It holds one
        frame of the largest size, or several small ones."""
        self.chip.stop()
        self.chip.configure(start=0, in_base=2, threshold=16, timeout_vector=self.EOF,
                            timeout=8, auto=AUTOPUSH | CRC_IN)
        self.buffer.record(BUF_WORDS - 1)
        self.chip.run()

    def waiting(self):
        """True between frames: nothing is half received."""
        return self.chip.status()["pc"] == self.WAITING

    def frames(self):
        """Stop listening and return what was recorded, oldest first: for
        each frame its bytes, frame check sequence included, and whether
        the CRC was right. Call it while [waiting]."""
        count = self.buffer.position()
        self.chip.stop()
        words = self.buffer.read(count)
        found = []
        # Each frame ends with three words: 0x10000 minus its number of bits,
        # then the CRC register's two halves. From the last frame back.
        while len(words) >= 3:
            bits = (0x10000 - words[-3]) & 0xFFFF
            size = bits // 8
            used = (size + 1) // 2
            if bits % 8 or used > len(words) - 3:
                break
            data = words[len(words) - 3 - used:len(words) - 3]
            frame = bytearray()
            for w in data:
                frame.append(w & 0xFF)
                frame.append(w >> 8)
            ok = (words[-2] | (words[-1] << 16)) == self.RESIDUE
            found.append((bytes(frame[:size]), ok))
            words = words[:len(words) - 3 - used]
        found.reverse()
        return found


# --- v2.3: slow codes through the bit sampler's prescaler -----------------------


class DaliError(Exception):
    pass


class DaliRx:
    """DALI receiver (dali_rx.hex): the bus as received, high when idle, on
    pin 1. Pin 2 is taken too, by the bit sampler, which recovers the
    sender's clock: a sender 15% fast or slow is read. It reads a gear's
    8-bit answers and frames of 16 and 24 bits alike."""

    EOF = 6  # dali_rx_eof: where the program goes when a frame's half bits stop

    def __init__(self, chip, image, clock_hz=10_000_000, thread=0, start=True):
        self.chip = chip
        self.thread = thread
        self._words = []
        if start:
            chip.stop()
        chip.load(image, threads=(thread,))
        # A sample, and a tick, is a tenth of a half bit: 1/24000 s.
        n = (clock_hz + 12_000) // 24_000
        chip.configure(thread=thread, in_base=1, threshold=16, in_msb_first=True,
                       auto=AUTOPUSH, timeout=24, timeout_vector=self.EOF, clkdiv=n)
        set_sampler(chip, pin=1, blank=0, sample=5, wrap=9, misses=2, prescale=n)
        if start:
            chip.set_pin_modes({1: pe.INPUT, 2: pe.INPUT})
            chip.run((thread,))

    @staticmethod
    def frame(words):
        """The bits of one frame from the receiver's words for it, start bit
        left out; None for a report with no start bit, which is an idle
        bus. Raises DaliError for anything else that is not a frame."""
        n = (0x10000 - words[-1]) & 0xFFFF
        data = words[:-1]
        if len(data) != n // 16 + 1:
            raise DaliError("%d half bits counted but %d words" % (n, len(data)))
        halves = []
        for k, word in enumerate(data):
            width = min(16, n - 16 * k)
            halves += [(word >> (width - 1 - i)) & 1 for i in range(width)]
        while halves and halves[0]:
            halves.pop(0)  # the bus idle before the frame: a frame begins low
        bits = []
        for k in range(0, len(halves) - 1, 2):
            pair = (halves[k], halves[k + 1])
            if pair == (1, 1):
                break  # the bus idle again
            if pair == (0, 0):
                raise DaliError("low for a whole bit")
            bits.append(pair[1])
        if not bits or bits[0] != 1:
            if bits:
                raise DaliError("no start bit")
            return None
        return bits[1:]

    def read(self, patience=200000):
        """Wait for a frame; return (value, number of bits), the first bit
        received highest. Raises DaliError for a bus that broke DALI's code
        or stayed silent."""
        for _ in range(patience):
            word = self.chip.try_pop(self.thread)
            if word is None:
                continue
            self._words.append(word)
            if word >= 0xFF00:  # a count: no data word can be one
                words, self._words = self._words, []
                bits = self.frame(words)
                if bits is not None:
                    value = 0
                    for b in bits:
                        value = (value << 1) | b
                    return value, len(bits)
        raise DaliError("no frame")


class Dali:
    """A DALI controller: forward frames out on pin 0 (dali_tx.hex, on
    thread 0) and the bus read back on pin 1 (dali_rx.hex, on thread 1), so
    a query's answer is read. Pin 2 is taken by the bit sampler. The
    receiver hears the chip's own frames as well, and each is checked
    against what was sent: a dead bus, a short or another sender shows
    there."""

    def __init__(self, chip, tx_image, rx_image, clock_hz=10_000_000):
        self.chip = chip
        chip.stop()
        chip.load(tx_image, threads=(0,))
        # A tick of the transmitter is 1/8 of a half bit: 1/19200 s.
        chip.configure(thread=0, sideset_base=0, sideset_count=1, threshold=16,
                       out_msb_first=True, clkdiv=(clock_hz + 9600) // 19200)
        self.rx = DaliRx(chip, rx_image, clock_hz=clock_hz, thread=1, start=False)
        chip.run((0, 1))  # the transmitter raises the bus before the pin drives it
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.INPUT, 2: pe.INPUT})

    def send(self, address, command, patience=200000):
        """Send a forward frame and check that the bus carried it."""
        frame = (address << 8) | command
        self.chip.push(frame)
        if self.rx.read(patience) != (frame, 16):
            raise DaliError("the bus did not carry the frame")

    def query(self, address, command, patience=200000, wait=2000):
        """Send a forward frame and return the answer, a byte, or None if
        nothing answers within [wait] looks at the receiver (an answer
        begins at most 9.2 ms after the frame and lasts 9.2 ms)."""
        self.send(address, command, patience)
        try:
            value, bits = self.rx.read(wait)
        except DaliError as e:
            if str(e) == "no frame":
                return None
            raise
        if bits != 8:
            raise DaliError("an answer of %d bits" % bits)
        return value


class Rc5Error(Exception):
    pass


class Rc5Rx:
    """RC-5 infrared receiver (rc5_rx.hex): an IR receiver module's output,
    low while it sees carrier, on pin 0. Pin 1 is taken too, by the bit
    sampler, which recovers the remote's clock: one 20% fast or slow is
    read."""

    def __init__(self, chip, image, clock_hz=10_000_000):
        self.chip = chip
        chip.stop()
        chip.load(image)
        # A sample, and a tick, is 1/20 of a bit, which is 64 periods of 36 kHz.
        n = (clock_hz + 5_625) // 11_250
        chip.configure(in_base=0, threshold=14, in_msb_first=True, timeout=40,
                       timeout_vector=0, clkdiv=n)
        chip.set_pin_modes({0: pe.INPUT, 1: pe.INPUT})
        set_sampler(chip, pin=0, blank=15, sample=5, wrap=28, invert=True, prescale=n)
        chip.run()

    def read(self, patience=200000):
        """Wait for a frame; return (toggle, address, command). The command
        has 7 bits: the top one is the second start bit inverted, as
        extended RC-5 has it, so plain RC-5's commands are 0 to 63."""
        for _ in range(patience):
            word = self.chip.try_pop()
            if word is not None:
                if not word & 0x2000:
                    raise Rc5Error("no start bit in 0x%04X" % word)
                extended = 0 if word & 0x1000 else 0x40
                return (word >> 11) & 1, (word >> 6) & 0x1F, (word & 0x3F) | extended
        raise Rc5Error("no frame")


# --- More engines ------------------------------------------------------------------


class MicrowireError(Exception):
    pass


class Microwire:
    """Microwire controller (microwire.hex): CS on pin 0, high for a
    transfer; SK on pin 1; DI, to the device, on pin 2; DO, from it, on pin
    3. SK is the core clock / (5 x clkdiv), at most [sk_hz], with clkdiv
    at least 3 so that DO passes the input synchroniser: 667 kHz at 10 MHz
    (clkdiv 3) and 1 MHz at 40 MHz (clkdiv 8) by default. A 93C46 takes
    up to 2 MHz at 5 V, 1 MHz at lower supplies."""

    def __init__(self, chip, image, sk_hz=1_000_000, clock_hz=10_000_000):
        clkdiv = pe.clkdiv_for(clock_hz, sk_hz, 5, least=3)
        self.chip = chip
        chip.stop()
        chip.load(image)
        chip.configure(sideset_base=1, sideset_count=1, set_base=0, set_count=1,
                       out_base=2, out_count=1, in_base=3, threshold=16,
                       out_msb_first=True, in_msb_first=True,
                       auto=AUTOPULL | AUTOPUSH, clkdiv=clkdiv)
        chip.run()  # the firmware lowers CS before the pin drives it
        chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL, 2: pe.PUSH_PULL})

    def transfer(self, bits):
        """Clock [bits] (0 or 1 each) to the device with CS high; return the
        bit read on each clock."""
        chip, n = self.chip, len(bits)
        got = []
        chip.push(n - 1)
        for start in range(0, n, 16):
            word = 0
            for k, b in enumerate(bits[start:start + 16]):
                word |= (b & 1) << (15 - k)
            chip.push(word)
            r = chip.try_pop()  # keep RX draining so neither FIFO jams
            if r is not None:
                got.append(r)
        while len(got) < n // 16 + 1:
            got.append(chip.pop())
        read = []
        for k, word in enumerate(got):
            width = max(0, min(16, n - 16 * k))
            read += [(word >> (width - 1 - i)) & 1 for i in range(width)]
        return read


class Eeprom93c46:
    """A 93C46 serial EEPROM, 64 words of 16 bits, on a Microwire bus."""

    def __init__(self, bus):
        self.bus = bus

    @staticmethod
    def _field(value, width):
        return [(value >> (width - 1 - i)) & 1 for i in range(width)]

    def _command(self, opcode, address, more=()):
        # A start bit, two opcode bits, six address bits.
        return self.bus.transfer([1] + self._field(opcode, 2) + self._field(address, 6)
                                 + list(more))

    def read(self, address):
        got = self._command(0b10, address, [0] * 16)
        if got[8]:
            raise MicrowireError("no device: the bit before a read's data is not 0")
        value = 0
        for b in got[9:]:
            value = (value << 1) | b
        return value

    def write_enable(self):
        self._command(0b00, 0b110000)

    def write_disable(self):
        self._command(0b00, 0b000000)

    def write(self, address, value):
        """Write a word. The part then takes a few milliseconds, and ignores
        commands until [ready] says it has finished."""
        self._command(0b01, address, self._field(value, 16))

    def ready(self):
        """CS high with no start bit: the part shows busy (0) or ready (1)."""
        return bool(self.bus.transfer([0])[0])


class Cec:
    """HDMI-CEC initiator (cec.hex): the CEC line on pin 0, open-drain,
    with the bus's pull-up. It sends messages as the device at [address]
    and reads each block's acknowledgement, ending a message at a block
    that fails. It does not listen before sending, give way to another
    initiator, or receive messages."""

    def __init__(self, chip, image, address, clock_hz=10_000_000):
        self.chip = chip
        self.address = address
        chip.stop()
        chip.load(image)
        # A tick is 0.1 ms.
        chip.configure(set_base=0, set_count=1, in_base=0, out_msb_first=True,
                       clkdiv=(clock_hz + 5_000) // 10_000)
        chip.set_pin_modes({0: pe.OPEN_DRAIN})
        chip.run()

    def send(self, destination, data=()):
        """Send a message of [data] to [destination] (15: everyone). True
        if every block was acknowledged; for a message to everyone, if no
        follower objected. A block that fails ends the message there."""
        blocks = [(self.address << 4) | destination] + list(data)
        everyone = destination == 15
        good = 1 if everyone else 0  # the line in the ACK bit when all is well
        reports = []

        def take(word):
            if word is not None and (not reports or reports[-1] == good):
                reports.append(word)

        for i, b in enumerate(blocks):
            self.chip.push((b << 8) | (0x80 if i == len(blocks) - 1 else 0)
                           | (0x40 if everyone else 0))
            take(self.chip.try_pop())  # keep RX draining: a long message is more than the FIFO
        while len(reports) < len(blocks) and (not reports or reports[-1] == good):
            take(self.chip.pop())
        return len(reports) == len(blocks) and reports[-1] == good


class IrTx:
    """Infrared burst sender (ir_tx.hex): an IR LED on pin 0, lit when
    high. It sends bursts of carrier with silences between them, each a
    whole number of carrier periods; a remote control code is a list of
    those."""

    def __init__(self, chip, image, carrier_hz=36_000, clock_hz=10_000_000):
        self.chip = chip
        chip.stop()
        chip.load(image)
        # A tick is half a carrier period.
        chip.configure(sideset_base=0, sideset_count=1, out_msb_first=True,
                       clkdiv=(clock_hz + carrier_hz) // (2 * carrier_hz))
        chip.run()  # the firmware turns the LED off before the pin drives it
        chip.set_pin_modes({0: pe.PUSH_PULL})

    def send_runs(self, runs):
        """[(carrier periods, periods of silence after), ...]: bursts of 1
        to 256 periods, silences of 3 to 258."""
        for mark, space in runs:
            self.chip.push(((mark - 1) << 8) | (space - 3))


class Rc6Tx(IrTx):
    """RC-6 infrared, mode 0, with its 36 kHz carrier, on the burst
    sender."""

    @staticmethod
    def runs(address, command, toggle=0):
        """A frame as bursts and silences. In units of 16 carrier periods:
        a leader lit for 6 and dark for 2; a start bit, 1; three mode bits,
        0; the toggle bit, twice as long as the rest; 8 address and 8
        command bits. A 1 is lit then dark, a 0 dark then lit. 6 units
        dark end it."""
        bits = [1, 0, 0, 0, toggle & 1]
        bits += [(address >> k) & 1 for k in range(7, -1, -1)]
        bits += [(command >> k) & 1 for k in range(7, -1, -1)]
        levels = [1] * 6 + [0] * 2
        for i, b in enumerate(bits):
            width = 2 if i == 4 else 1
            levels += ([1] * width + [0] * width) if b else ([0] * width + [1] * width)
        levels += [0] * 6
        runs, i = [], 0
        while i < len(levels):
            mark = 0
            while i < len(levels) and levels[i]:
                mark, i = mark + 1, i + 1
            space = 0
            while i < len(levels) and not levels[i]:
                space, i = space + 1, i + 1
            runs.append((16 * mark, 16 * space))
        return runs

    def send(self, address, command, toggle=0):
        self.send_runs(self.runs(address, command, toggle))
