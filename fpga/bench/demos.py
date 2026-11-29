# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""The bench's demos: each loads one firmware image into the chip and sends
one known payload over one protocol, taken from a chip-level test that
sigrok already judges (test/test.py). The same code runs on the Pico under
MicroPython (pico_main.py) and against the RTL under cocotb
(sim/test_bench_sim.py), with the host driver unchanged in both.

Each function takes a Chip and load(name), which returns the firmware image
test/<name>.hex. What the recording must decode to is in run_bench.py.

At a 10 MHz chip clock and a 24 MHz analyser, the shortest pulse of each:
  uart  114,943 baud, a bit of 8.7 us: 208 samples
  spi   909 kHz SCK, high 0.5 us: 12 samples
  i2c   98 kHz SCL, a tick of 1.7 us: 40 samples
  nec   37.9 kHz carrier, high 13.2 us: 316 samples
  dmx   250 kbit/s, a bit of 4 us: 96 samples
"""

import protocol_emulator as pe
import more_protocols as more
import extra_protocols as extra

# test_modbus_rtu: the request in the Modbus specification's example, read
# three holding registers from 0x006B of server 17.
MODBUS_REQUEST = (0x11, 0x03, (0x00, 0x6B, 0x00, 0x03))

# test_max7219: a MAX7219 display driver set up and given two digits.
MAX7219_WRITES = ((0x0C, 0x01), (0x09, 0xFF), (0x0A, 0x08), (0x0B, 0x07),
                  (0x01, 0x05), (0x08, 0x09))

# test_eeprom_24xx: a 24Cxx EEPROM at 0x50.
EEPROM_ADDRESS = 0x50

# test_nec_infrared.
NEC_ADDRESS, NEC_COMMAND = 0x04, 0x08

# test_dmx512.
DMX_PACKETS = ((0x00, 0xFF, 0x55, 0x81, 0x7E), (0x10, 0x20))

# test_midi, test_lin, test_dali, test_wiegand, test_tdm_audio,
# test_tlc5620_dac, test_stepper_motor, test_qi_packets, test_em4100_tag,
# test_morse.
MIDI_MESSAGE = (0x90, 60, 100, 0x80, 60, 0, 0xB0, 7, 127, 0xC0, 5)
LIN_FRAME = (0x23, (0x11, 0x22, 0x33, 0x44))
DALI_FRAMES = ((0xFF, 0x05), (0x02, 0xA5))
WIEGAND_CARD = (0x9C, 0xB1E5)
TDM_FRAMES = ((0x8001, 0x1234, 0xFFFF, 0x0000), (0xA5A5, 0x5A5A, 0x7FFE, 0xC003))
TLC5620_WRITES = ((0, 64, False, False), (1, 128, True, False), (2, 255, False, False),
                  (3, 1, True, True), (2, 0, False, True))
STEPPER_MOVES = ((3, 400), (6, 100), (3, 400), (-5, 250))


def uart(chip, load):
    """The Modbus RTU request on the UART transmitter, P0, 8N1."""
    server, function, payload = MODBUS_REQUEST
    frame = more.modbus_frame(server, function, payload)
    pe.UartTx(chip, load("uart_tx"), divisor=87).write(frame)
    return frame


def spi(chip, load):
    """The MAX7219 writes on the divider-timed SPI controller
    (spi_controller.hex), mode 0: P0 SCK, P1 MOSI, P2 MISO, P3 CS_N. The
    test sends them on spi_fast.hex, whose 5 MHz SCK is high for 100 ns,
    2.4 samples at 24 MHz; this controller with a half-period word of 1
    (as test_avr_isp sets it) takes 11 clocks a bit, SCK high for 5."""
    chip.stop()
    chip.load(load("spi_controller"))
    chip.configure(set_base=0, set_count=1, out_base=1, out_count=3, in_base=2)
    chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL, 3: pe.PUSH_PULL})
    chip.run()
    chip.push(1)
    read = []
    for register, value in MAX7219_WRITES:  # each its own selection
        chip.push(pe.rev8(register))
        chip.push(pe.rev8(value) | (1 << 8))  # bit 8: the last byte, CS_N rises
        read.append(chip.pop())
        read.append(chip.pop())
    return read


def i2c_write_word(byte, stop, restart=False):
    """A TX word of i2c.hex (Firmware.i2c_write_word)."""
    return pe.rev8(byte) | (1 << 8) | (int(stop) << 9) | (int(restart) << 10)


def i2c_read_word(last):
    """A TX word of i2c.hex that reads a byte (Firmware.i2c_read_word)."""
    return 0xFF | (int(last) << 8) | (int(last) << 9)


def i2c(chip, load):
    """test_eeprom_24xx's session on the divider-timed I2C controller
    (i2c.hex): P0 SDA, P1 SCL, open-drain, against an EEPROM at 0x50: a page
    write, a byte write, a read from the address they leave behind, and a
    read from an address of the host's choosing, which takes a repeated
    START. The test runs the bus at 555 kHz (CLKDIV 3); here it is
    standard mode, 98 kHz (CLKDIV 17), for the Pico's I2C target. Returns
    the controller's reports: bits 7:0 the byte as seen on the bus,
    bit-reversed; bit 8 the ACK slot, 0 = ACK."""
    chip.stop()
    chip.load(load("i2c"))
    chip.configure(out_base=0, out_count=1, set_base=0, set_count=1, in_base=0,
                   sideset_base=1, sideset_count=1, timeout_vector=pe.I2C_STUCK,
                   timeout=10000, clkdiv=17)
    chip.set_pin_modes({0: pe.OPEN_DRAIN, 1: pe.OPEN_DRAIN})
    chip.run()
    a = EEPROM_ADDRESS

    def transfer(words):
        reports = []
        for w in words:  # a report comes back for every word
            chip.push(w)
            reports.append(chip.pop())
        return reports

    def write_bytes(data):
        n = len(data)
        return [i2c_write_word(a << 1, False)] + [
            i2c_write_word(b, k == n - 1) for k, b in enumerate(data)]

    def read_bytes(pointer, n):
        return [i2c_write_word(a << 1, False),
                i2c_write_word(pointer, False, True),
                i2c_write_word((a << 1) | 1, False)] + [
                    i2c_read_word(k == n - 1) for k in range(n)]

    reports = transfer(write_bytes([0x10, 0xDE, 0xAD, 0xBE]))
    reports += transfer(write_bytes([0x0F, 0x55]))
    reports += transfer([i2c_write_word((a << 1) | 1, False)] +
                        [i2c_read_word(k == 2) for k in range(3)])
    reports += transfer(read_bytes(0x11, 2))
    return reports


def nec(chip, load):
    """NEC infrared with its 38 kHz carrier on P0, high = LED lit."""
    more.NecTx(chip, load("nec_tx")).send(NEC_ADDRESS, NEC_COMMAND)


def dmx(chip, load):
    """Two DMX512 packets on P0, each a break, a mark after break, the start
    code 0 and the slots, 8N2 at 250 kbit/s."""
    tx = more.DmxTx(chip, load("dmx_tx"))
    for slots in DMX_PACKETS:
        tx.send(list(slots))


def midi(chip, load):
    """MIDI at 31,250 baud 8N1 on P0 (uart_tx.hex, divisor 320)."""
    pe.UartTx(chip, load("uart_tx"), divisor=320).write(list(MIDI_MESSAGE))


def lin(chip, load):
    """LIN master frame at 19,200 baud on P0 (dmx_tx.hex)."""
    ident, data = LIN_FRAME
    more.LinMaster(chip, load("dmx_tx")).send(ident, list(data))


def dali(chip, load):
    """Two DALI forward frames at 1,200 baud Manchester on P0."""
    tx = more.DaliTx(chip, load("dali_tx"))
    for addr, cmd in DALI_FRAMES:
        tx.send(addr, cmd)


def wiegand(chip, load):
    """26-bit Wiegand card read on P0 (D0) and P1 (D1)."""
    facility, card = WIEGAND_CARD
    more.WiegandTx(chip, load("wiegand_tx")).send26(facility, card)


def tdm(chip, load):
    """4-channel 16-bit TDM audio on P0 (clock), P1 (frame), P2 (data)."""
    frames = [list(f) for f in TDM_FRAMES] + [[0, 0, 0, 0]]
    extra.TdmTx(chip, load("tdm_tx"), slots=4, clkdiv=4).write(frames)


def tlc5620(chip, load):
    """TLC5620 quad DAC writes on P0 (CLK), P1 (DATA), P2 (LOAD), P3 (LDAC)."""
    dac = extra.Tlc5620(chip, load("tlc5620"), clkdiv=2)
    for d, value, double, update in TLC5620_WRITES:
        dac.write(d, value, double=double, update=update)


def stepper(chip, load):
    """Step/direction ramp and reverse on P0 (STEP) and P1 (DIR)."""
    motor = extra.Stepper(chip, load("stepper"))
    motor.ramp(list(STEPPER_MOVES[:3]))
    motor.move(*STEPPER_MOVES[3])
    return motor.position


def qi(chip, load):
    """Qi wireless power packets on P0 (bitstream.hex)."""
    tx = extra.Qi(chip, load("bitstream"))
    tx.send(0x01, [0x80])
    tx.send(0x28, [0x12, 0x34])
    tx.flush()


def em4100(chip, load):
    """EM4100 RFID tag ID (repeated twice) on P0 (bitstream.hex)."""
    tag = extra.Em4100(chip, load("bitstream"))
    tag.send(0x06, 0x001259E3, repeats=2)
    tag.flush()


def morse(chip, load):
    """Morse code 'sos pe 73' at 0.5 ms dot on P0 (bitstream.hex)."""
    key = extra.Morse(chip, load("bitstream"), unit_ms=0.5)
    key.send("sos pe 73")
    key.flush()


PLAY = {
    "uart": uart, "spi": spi, "i2c": i2c, "nec": nec, "dmx": dmx,
    "midi": midi, "lin": lin, "dali": dali, "wiegand": wiegand,
    "tdm": tdm, "tlc5620": tlc5620, "stepper": stepper,
    "qi": qi, "em4100": em4100, "morse": morse,
}

# How long the protocol may still be on the wire after its function
# returns, in milliseconds.
TAIL_MS = {
    "uart": 20, "spi": 20, "i2c": 20, "nec": 150, "dmx": 20,
    "midi": 20, "lin": 20, "dali": 80, "wiegand": 60,
    "tdm": 20, "tlc5620": 20, "stepper": 20,
    "qi": 40, "em4100": 40, "morse": 40,
}

# The firmware each demo loads, to copy to the Pico.
IMAGES = {
    "uart": "uart_tx", "spi": "spi_controller", "i2c": "i2c",
    "nec": "nec_tx", "dmx": "dmx_tx",
    "midi": "uart_tx", "lin": "dmx_tx", "dali": "dali_tx",
    "wiegand": "wiegand_tx", "tdm": "tdm_tx", "tlc5620": "tlc5620",
    "stepper": "stepper", "qi": "bitstream", "em4100": "bitstream",
    "morse": "bitstream",
}
