# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# Drivers for four codes whose frames the chip makes itself: RC-6
# infrared, EM4100 tags, Qi packets and Morse. The host sends only what
# the frame carries (an address and a command, a tag's number, a packet's
# bytes, a letter's dots and dashes); the firmware adds the leaders,
# parities, checksums and timing. The same codes can also be sent as
# levels the host works out, on the burst and level senders
# (more_protocols.IrTx, extra_protocols.Bitstream). ADAT audio is here
# too: the host gives the samples and the user bits, the firmware the
# sync, the 1s between nibbles and the NRZI line. Each takes a Chip from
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


def _thread_crc(chip, thread, poly, init):
    """Any thread's CRC register: polynomial, low power first, and start."""
    bank = chip.bank(thread)
    chip.write(pe.CRC_POLY + bank, poly & 0xFFFF)
    chip.write(pe.CRC_POLY + bank + 1, poly >> 16)
    chip.write(pe.CRC_INIT + bank, init & 0xFFFF)
    chip.write(pe.CRC_INIT + bank + 1, init >> 16)


class Fdxb:
    """FDX-B (ISO 11784/11785), the animal identification transponder
    (fdxb.hex), on three threads. The tag, on thread 2, sends its telegram
    on P0, the signal that switches its load: 128 bits at 4194 bit/s in
    differential bi-phase, the header, every control bit and the CRC made
    on the chip, from the code and trailer the host gives; telegrams follow
    each other with no gap while the host keeps up. The reader, on threads
    0 and 1 (chained), reads P0, checks every control bit and the CRC, and
    hands each good telegram over; its words are recorded in the packet
    buffer as they come. On one chip the reader reads the tag; with
    tag=False P0 is an input from a reader's demodulator, with
    reader=False only the tag runs. A tick is 1/38 of a bit, so the clock
    divider is the clock over 38 x 4193.75 Hz, rounded (251 at 40 MHz), and
    must give the bit rate within 1%."""

    TAG, LINE, LOST, FRAME = 0, 64, 71, 128  # Firmware.fdxb_tag, _line, _lost, _frame
    GOOD, BAD = 0xFFFF, 0xFFFE  # the reader's marks after a telegram, and after what was not one

    def __init__(self, chip, image, tag=True, reader=True, clock_hz=40_000_000):
        # 4193.75 bit/s is 16775 / 4: a tick is 4 / (38 * 16775) s
        clkdiv = (4 * clock_hz + 637_450 // 2) // 637_450
        if not 1 <= clkdiv <= 65535 or abs(4 * clock_hz - 637_450 * clkdiv) * 100 > 4 * clock_hz:
            raise ValueError("no clock divider gives 4194 bit/s within 1%% at %d Hz" % clock_hz)
        if not (tag or reader):
            raise ValueError("a tag, a reader, or both")
        self.chip, self.tag, self.reader = chip, tag, reader
        self.bad = 0  # what the reader found was not a telegram, since the start
        self._cur = []  # the bytes since the reader's last mark
        threads = ((0, 1) if reader else ()) + ((2,) if tag else ())
        chip.stop()
        chip.load(image, threads=threads)
        if reader:
            chip.configure(thread=0, start=self.LINE, timeout=38, timeout_vector=self.LOST,
                           clkdiv=clkdiv)
            chip.configure(thread=1, start=self.FRAME, threshold=8, auto=CRC_IN)
            _thread_crc(chip, 1, 0x8408, 0)  # CRC-CCITT, shifted least significant first
            self._record()
        if tag:
            chip.configure(thread=2, start=self.TAG, out_base=0, out_count=1, threshold=8,
                           clkdiv=clkdiv)
            _thread_crc(chip, 2, 0x8408, 0)
        chip.run(threads=threads, chain=reader)
        if tag:
            while chip.status(thread=2)["pc"] == self.TAG:
                pass
            chip.set_pin_modes({0: pe.PUSH_PULL})  # once the tag holds the line low

    def _record(self):
        """The reader's words go to the packet buffer as they come."""
        self.chip.write(pe.BUF_CTRL, 0)
        self.chip.write(pe.BUF_PTR, 0)
        self.chip.write(pe.BUF_END, pe.BUF_WORDS - 2)
        self.chip.write(pe.BUF_CTRL, 2 | (1 << 2))  # record thread 1's RX FIFO

    @staticmethod
    def words(country, national_id, animal=True, data_block=False, reserved=0, trailer=0):
        """A telegram's eleven TX words for the tag: the 64-bit code's
        bytes (the national code in bits 0-37, the country in 38-47, the
        data block flag, 14 reserved bits, the animal flag in bit 63), then
        the trailer's three, each least significant first."""
        if not 0 <= national_id < 1 << 38 or not 0 <= country < 1024:
            raise ValueError("a national code is 38 bits and a country 10")
        if not 0 <= reserved < 1 << 14 or not 0 <= trailer < 1 << 24:
            raise ValueError("the reserved bits are 14 and the trailer 24")
        code = (national_id | (country << 38) | (int(data_block) << 48) | (reserved << 49)
                | (int(animal) << 63))
        return [(code >> (8 * k)) & 0xFF for k in range(8)] + [(trailer >> (8 * k)) & 0xFF for k in range(3)]

    @staticmethod
    def decode(data):
        """A telegram's eleven bytes from the reader as (country, national
        code, animal, data block, reserved, trailer)."""
        code = 0
        for k in range(8):
            code |= data[k] << (8 * k)
        trailer = data[8] | (data[9] << 8) | (data[10] << 16)
        return ((code >> 38) & 0x3FF, code & ((1 << 38) - 1), bool(code >> 63),
                bool((code >> 48) & 1), (code >> 49) & 0x3FFF, trailer)

    def send(self, country, national_id, repeats=1, **flags):
        """The tag's telegram [repeats] times over, back to back."""
        if not self.tag:
            raise ValueError("no tag")
        words = self.words(country, national_id, **flags)
        for _ in range(repeats):
            for w in words:
                self.chip.push(w, thread=2)

    def flush(self):
        """Return once the tag has taken every word."""
        while self.chip.status(thread=2)["tx_level"]:
            pass

    def received(self):
        """The telegrams the reader read whole since the last call, oldest
        first, each as decode() gives it; self.bad counts what was not a
        telegram. Recording stops while the buffer is read, and the reader
        can wait meanwhile with four words at most: call it while no tag is
        in the field."""
        if not self.reader:
            raise ValueError("no reader")
        n = self.chip.read(pe.BUF_PTR)
        self.chip.write(pe.BUF_CTRL, 0)
        self.chip.write(pe.BUF_PTR, 0)
        raw = [self.chip.read(pe.BUF_DATA) for _ in range(n)]
        self._record()
        out = []
        for w in raw:
            if w < 0x100:
                self._cur.append(w)
                continue
            if w == self.GOOD and len(self._cur) == 11:
                out.append(self.decode(self._cur))
            else:
                self.bad += 1
            self._cur = []
        return out


class KeeLoq:
    """KeeLoq code hopping as the Microchip HCS300 and HCS301 encoders send
    it (data sheet DS21143), with the cipher computed on the chip, on four
    threads: keeloq_cipher.hex (thread 0) and keeloq_low.hex (thread 3)
    hold the cipher's state and keeloq_key.hex (thread 2) the 64-bit key,
    and keeloq_tx.hex (thread 1, chained to thread 0) sends each code word
    on pin 6 for an RF or IR transmitter: a preamble of 12 pulses, a header
    of 10 TE low, 66 bits bit 0 first (the 32-bit hopping code, the 28-bit
    serial number, the buttons S3 S0 S1 S2, VLOW and RPT; a 1 is 1 TE high
    and 2 low, a 0 2 high and 1 low) and a guard time of 39 TE. TE is
    [te_us] (400 us, the encoder's BSL 00; 200 and 100 are the others), a
    tick of TE / 16. The host gives the key once and, for each code word,
    the synchronisation counter and the buttons; the chip encrypts (528
    rounds in 0.48 ms at 40 MHz) and sends, code words following each
    other with exactly the guard time between while the host keeps up.
    Pins 0 to 5 carry the cipher's state between the threads, the key's
    bits on pin 0 among them: connect nothing to them, and treat the chip
    as an emulator of an encoder's signal, not a safe place for a key."""

    START, DONE, KEY_DONE = 64, 66, 25  # Firmware.keeloq_cipher_start, _cipher_done, keeloq_key_done
    NLF = 0x3A5C742E

    def __init__(self, chip, cipher_image, tx_image, key_image, low_image, key,
                 clock_hz=40_000_000, te_us=400):
        clkdiv = (clock_hz * te_us + 8_000_000) // 16_000_000
        if not 1 <= clkdiv <= 65535 or abs(clock_hz * te_us - 16_000_000 * clkdiv) * 100 > clock_hz * te_us:
            raise ValueError("no clock divider gives a TE of %d us within 1%% at %d Hz" % (te_us, clock_hz))
        if not 0 <= key < 1 << 64:
            raise ValueError("a key is 64 bits")
        self.chip = chip
        chip.stop()
        for thread, image in ((0, cipher_image), (1, tx_image), (2, key_image), (3, low_image)):
            chip.load(image, threads=(thread,))
        chip.configure(thread=0, start=self.START, out_base=5, out_count=1, set_base=5, in_base=1,
                       threshold=16, timeout_vector=self.DONE)
        _thread_crc(chip, 0, 1, 0)  # a parity bit
        chip.configure(thread=1, set_base=6, threshold=16, clkdiv=clkdiv)
        chip.configure(thread=2, threshold=16, timeout_vector=self.KEY_DONE)
        _thread_crc(chip, 2, 0x80000000, 0)  # it only shifts: 16 bits collected
        chip.configure(thread=3, out_base=1, out_count=2, set_base=3, set_count=2, in_base=5,
                       threshold=16)
        # The threads read each other's pins back: those must drive before
        # they start. RF drives once thread 1 has put it low.
        inner = {pin: pe.PUSH_PULL for pin in range(6)}
        chip.set_pin_modes(inner)
        chip.run(threads=(0, 1, 2, 3), chain=True)
        while chip.status(thread=1)["pc"] == 0:
            pass
        inner[6] = pe.PUSH_PULL
        chip.set_pin_modes(inner)
        for w in self.key_words(key):
            chip.push(w, thread=2)

    @classmethod
    def encrypt(cls, plaintext, key):
        """KeeLoq: 528 rounds of a 32-bit nonlinear feedback shift
        register, the key's bit n mod 64 added in round n."""
        x = plaintext
        for n in range(528):
            f = (cls.NLF >> (((x >> 1) & 1) | ((x >> 8) & 2) | ((x >> 18) & 4) | ((x >> 23) & 8)
                             | ((x >> 27) & 16))) & 1
            x = (x >> 1) | ((f ^ (x >> 16) ^ x ^ (key >> (n & 63))) & 1) << 31
        return x

    @classmethod
    def decrypt(cls, ciphertext, key):
        x = ciphertext
        for n in range(527, -1, -1):
            f = (cls.NLF >> ((x & 1) | ((x >> 7) & 2) | ((x >> 17) & 4) | ((x >> 22) & 8)
                             | ((x >> 26) & 16))) & 1
            x = ((x << 1) & 0xFFFFFFFF) | ((f ^ (x >> 31) ^ (x >> 15) ^ (key >> (n & 63))) & 1)
        return x

    @classmethod
    def normal_key(cls, serial, manufacturer_key):
        """An encoder's key by normal learning, as receivers work it out:
        the serial number with 0010 in its top four bits, then with 0110,
        decrypted with the manufacturer's key, give the low and high
        halves."""
        serial &= 0xFFFFFFF
        return (cls.decrypt(serial | 0x60000000, manufacturer_key) << 32
                | cls.decrypt(serial | 0x20000000, manufacturer_key))

    @staticmethod
    def key_words(key):
        """The key's four TX words for thread 2: bits 31-16, 47-32, 63-48,
        then 15-0."""
        return [(key >> (16 * k)) & 0xFFFF for k in (1, 2, 3, 0)]

    @staticmethod
    def plaintext(buttons, counter, disc, ovr=0):
        """The hopping code before encryption: S2 S1 S0 S3 in bits 31-28,
        the overflow bits, the 10-bit discrimination value and the 16-bit
        synchronisation counter. [buttons] has S0 in bit 0 to S3 in bit 3."""
        if not 0 <= buttons < 16 or not 0 <= counter < 0x10000 or not 0 <= disc < 1024 or not 0 <= ovr < 4:
            raise ValueError("buttons are 4 bits, the counter 16, the discrimination value 10, OVR 2")
        s = [(buttons >> k) & 1 for k in range(4)]
        return ((s[2] << 31) | (s[1] << 30) | (s[0] << 29) | (s[3] << 28) | (ovr << 26) | (disc << 16)
                | counter)

    @classmethod
    def words(cls, serial, buttons, counter, disc=None, ovr=0, vlow=False, rpt=False):
        """A code word's TX words: four for thread 0 (the plaintext's bits
        31-16, the serial number's bits 15-0, its bits 27-16 with S3 S0 S1
        S2 in bits 12-15, VLOW and RPT) and one for thread 3 (the
        plaintext's bits 15-0). The discrimination value is the serial
        number's low 10 bits unless given, as the data sheet suggests."""
        if not 0 <= serial < 1 << 28:
            raise ValueError("a serial number is 28 bits")
        p = cls.plaintext(buttons, counter, serial & 0x3FF if disc is None else disc, ovr)
        s = [(buttons >> k) & 1 for k in range(4)]
        fixed = (serial >> 16) | (s[3] << 12) | (s[0] << 13) | (s[1] << 14) | (s[2] << 15)
        return [p >> 16, serial & 0xFFFF, fixed, int(vlow) | (int(rpt) << 1)], [p & 0xFFFF]

    def send(self, serial, buttons, counter, disc=None, ovr=0, vlow=False, rpt=False):
        """One code word. Thread 0's four words go before thread 3's one,
        so the cipher thread has them all when the code word is ready."""
        first, last = self.words(serial, buttons, counter, disc, ovr, vlow, rpt)
        for w in first:
            self.chip.push(w)
        for w in last:
            self.chip.push(w, thread=3)

    def flush(self):
        """Return once the chip has taken every code word to send."""
        while self.chip.status(thread=0)["tx_level"] or self.chip.status(thread=3)["tx_level"]:
            pass


class AdatTx:
    """ADAT, the Alesis eight-channel digital audio interface (the
    lightpipe bit stream), as its transmitter, on two chained threads:
    adat_frame.hex on thread 0 builds each 256-bit frame (the sync, the
    1s before the user bits and every nibble), adat_line.hex on thread 1
    puts it on P0, NRZI coded, for an optical transmitter's input (a
    TOTX177, say). A frame is eight 24-bit samples and four user bits.

    A bit is 5 ticks, so the frame rate is the clock over 1280 x CLKDIV:
    at 40 MHz, 31,250 Hz (CLKDIV 1), 15,625 Hz (2) or 6,250 Hz (5). Not
    48 kHz: standard ADAT is 12.288 Mbit/s, which needs a clock of
    61.44 MHz here, more than the chip is designed for. [rate] must be
    one the clock gives exactly. A receiver that follows the stream's own
    rate reads it; one that locks only to 48 kHz does not.

    The host gives 49 nibbles a frame, four to a word: at 31,250 Hz
    faster than the host port can push them, so play() puts up to 83
    frames in the packet buffer. send() pushes them as they go, and the
    host must keep up (77,000 words a second at 6,250 Hz). If the words
    stop, the line stops inside a frame."""

    MAX_PLAY = 83  # frames of 49 nibbles in the buffer's 1024 words

    def __init__(self, chip, frame_image, line_image, rate=31_250, clock_hz=40_000_000):
        bit = 1280 * rate
        if rate <= 0 or clock_hz % bit or not 0 < clock_hz // bit < 65536:
            raise ValueError("the clock must be a whole number of times 1280 x the frame rate")
        clkdiv = clock_hz // bit
        self.chip = chip
        self.rate = rate
        self.left = []  # nibbles short of a word, sent with the next frames
        chip.stop()
        chip.load(frame_image, threads=(0,))
        chip.load(line_image, threads=(1,))
        chip.configure(thread=0, threshold=16, out_msb_first=True, in_msb_first=True, auto=3)
        chip.configure(thread=1, out_base=0, out_count=1, threshold=16, out_msb_first=True, auto=1,
                       clkdiv=0 if clkdiv == 1 else clkdiv)
        chip.run(threads=(0, 1), chain=True)
        chip.set_pin_modes({0: pe.PUSH_PULL})  # after the run: the line starts low

    @staticmethod
    def nibbles(user, samples):
        """A frame's 49 nibbles: the user bits (0 to 15), then each of the
        eight samples (0 to 0xFFFFFF, or -0x800000 to -1 for a negative
        two's complement sample), most significant nibble first."""
        if not 0 <= user <= 15 or len(samples) != 8:
            raise ValueError("a frame is four user bits and eight samples")
        out = [user]
        for s in samples:
            if not -0x800000 <= s <= 0xFFFFFF:
                raise ValueError("a sample is 24 bits")
            s &= 0xFFFFFF
            out += [(s >> (20 - 4 * k)) & 15 for k in range(6)]
        return out

    @staticmethod
    def pack(nibbles):
        """Nibbles four to a word, the first in bits 15-12."""
        words = []
        for i in range(0, len(nibbles), 4):
            q = (list(nibbles[i:i + 4]) + [0, 0, 0])[:4]
            words.append((q[0] << 12) | (q[1] << 8) | (q[2] << 4) | q[3])
        return words

    @classmethod
    def words(cls, frames):
        """The TX words for [frames], each (user bits, eight samples), the
        last word filled out with 0s."""
        return cls.pack([n for user, samples in frames for n in cls.nibbles(user, samples)])

    def send(self, frames):
        """Push [frames], each (user bits, eight samples), keeping any
        nibbles short of a word for the next call."""
        nib = self.left + [n for user, samples in frames for n in self.nibbles(user, samples)]
        whole = len(nib) - len(nib) % 4
        self.left = nib[whole:]
        for w in self.pack(nib[:whole]):
            self.chip.push(w)

    def play(self, frames):
        """Play up to 83 frames from the packet buffer into thread 0, so no
        host has to keep up; returns at once. A play under way is cut
        short."""
        if not 0 < len(frames) <= self.MAX_PLAY:
            raise ValueError("the buffer holds 1 to %d frames" % self.MAX_PLAY)
        words = self.words(frames)
        self.chip.write(pe.BUF_CTRL, 0)
        self.chip.write(pe.BUF_PTR, 0)
        self.chip.write_many([(pe.BUF_DATA, w) for w in words])
        self.chip.write(pe.BUF_PTR, 0)
        self.chip.write(pe.BUF_END, len(words) % pe.BUF_WORDS)
        self.chip.write(pe.BUF_CTRL, 1)  # play into thread 0
