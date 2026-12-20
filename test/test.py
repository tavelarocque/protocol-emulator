# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# Tiny Tapeout testbench, run against the RTL and against the post-layout
# gate-level netlist. It drives the chip only through its pins, the way the
# demo board's RP2040 will: an SPI host loads firmware (assembled from
# model/firmware.ml into *.hex by dune), configures the core, and moves data
# through the FIFOs. The protocol pins are judged by an independent UART
# receiver written here in Python.

import os
import random
import re
import zlib

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge, ValueChange

HALF = 6  # core clocks per SCK phase (must be >= 4)

CTRL, PIN_MODES, TX_FIFO, RX_FIFO, STATUS = 0x40, 0x47, 0x48, 0x49, 0x4A
FIFO_DEPTH = 4

HERE = os.path.dirname(os.path.abspath(__file__))


def firmware(name):
    with open(os.path.join(HERE, name + ".hex")) as f:
        return [int(line, 16) for line in f if line.strip()]


def drive(dut, sck, cs_n, mosi):
    dut.ui_in.value = sck | (cs_n << 1) | (mosi << 2)


async def reset(dut, period_ps=100_000):
    """Starts the clock and resets the chip; returns the clock."""
    clock = Clock(dut.clk, period_ps, unit="ps")
    clock.start()  # 10 MHz by default
    dut.ena.value = 1
    dut.dev_mode.value = 0
    drive(dut, 0, 1, 0)
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 4)
    return clock


async def transfer(dut, write, addr, data=0, *, half=HALF):
    """One SPI mode-0 transaction, MSB first. Returns the 16 bits on MISO,
    or 0 for a write: MISO then shows what was there before, which is X in a
    memory nobody has written yet."""
    word = (int(write) << 23) | (addr << 16) | (data & 0xFFFF)
    drive(dut, 0, 0, 0)
    await ClockCycles(dut.clk, half)
    read = 0
    for b in range(23, -1, -1):
        mosi = (word >> b) & 1
        drive(dut, 0, 0, mosi)
        await ClockCycles(dut.clk, half)
        if b < 16 and not write:
            read = (read << 1) | (int(dut.uo_out.value) & 1)
        drive(dut, 1, 0, mosi)
        await ClockCycles(dut.clk, half)
    drive(dut, 0, 0, 0)
    await ClockCycles(dut.clk, half)
    drive(dut, 0, 1, 0)
    await ClockCycles(dut.clk, 2 * half)
    return read


async def write(dut, addr, data):
    await transfer(dut, True, addr, data)


async def read(dut, addr):
    return await transfer(dut, False, addr)


async def load(dut, words):
    await write(dut, CTRL, 0)
    for addr, w in enumerate(words):
        await write(dut, addr, w)


BANK1 = 0x10  # thread 1's registers are thread 0's plus this


async def push(dut, v, bank=0):
    while (await read(dut, STATUS + bank)) & 0x7 >= FIFO_DEPTH:
        pass
    await write(dut, TX_FIFO + bank, v)


async def pop(dut, bank=0):
    while ((await read(dut, STATUS + bank)) >> 4) & 0x7 == 0:
        pass
    return await read(dut, RX_FIFO + bank)


def uart_decode(samples, divisor):
    out, t = [], 1
    while t < len(samples):
        if samples[t - 1] == 1 and samples[t] == 0:
            mids = [t + k * divisor + divisor // 2 for k in range(10)]
            assert mids[-1] < len(samples), "truncated frame"
            bits = [samples[m] for m in mids]
            assert bits[0] == 0, "bad start bit"
            assert bits[9] == 1, "bad stop bit"
            out.append(sum(bits[1 + k] << k for k in range(8)))
            t = mids[-1] + 1
        else:
            t += 1
    return out


@cocotb.test()
async def test_registers(dut):
    await reset(dut)
    assert await read(dut, 0x42) == 0x10  # OUT config reset value
    assert await read(dut, 0x45) == 8  # THRESHOLD reset value
    await write(dut, PIN_MODES, 0xA5C3)
    assert await read(dut, PIN_MODES) == 0xA5C3


@cocotb.test()
async def test_echo(dut):
    """Words round-trip through SPI, both FIFOs and the core."""
    await reset(dut)
    await load(dut, firmware("echo"))
    await write(dut, CTRL, 1)
    values = [0x0000, 0xFFFF, 0x1234, 0xBEEF, 0x8001]
    got = []
    for v in values:
        await push(dut, v)
        got.append(await pop(dut))
    assert got == values, f"sent {values}, got {got}"


@cocotb.test()
async def test_uart_tx(dut):
    """UART firmware loaded over SPI; bytes on uio[0] decode correctly."""
    await reset(dut)
    divisor = 16
    data = [0x55, 0x00, 0xFF, 0x4D]
    await load(dut, firmware("uart_tx"))
    await write(dut, PIN_MODES, 0b01)  # uio[0] push-pull, rest inputs
    await write(dut, CTRL, 1)

    samples = []

    async def record():
        while True:
            await RisingEdge(dut.clk)
            assert int(dut.uio_oe.value) & 1 == 1, "uio[0] not driven"
            samples.append(int(dut.uio_out.value) & 1)

    recorder = cocotb.start_soon(record())
    await push(dut, divisor - 4)
    for b in data:
        await push(dut, b)
    await ClockCycles(dut.clk, (FIFO_DEPTH + 1) * (10 * divisor + 4))
    recorder.cancel()
    got = uart_decode(samples, divisor)
    assert got == data, f"sent {data}, decoded {got}"


# --- I2C --------------------------------------------------------------------
#
# A Python I2C target and bus monitor, written separately from the OCaml
# ones in model/i2c_model.ml so the two cannot share a misreading of the
# spec. The open-drain bus is resolved every clock: a line is low if the
# chip drives it (uio_oe set on an open-drain pin) or the target pulls it.

SET_CFG, TIMEOUT_VECTOR, TIMEOUT = 0x43, 0x46, 0x4B
I2C_TIMEOUT_VECTOR = 42  # Firmware.i2c_timeout_vector; checked by the OCaml tests


def i2c_words(address, data):
    """Host words for one write transaction (see model/firmware.ml)."""
    raw = [address << 1] + list(data)
    out = []
    for i, b in enumerate(raw):
        rev = int(f"{b:08b}"[::-1], 2)
        out.append(rev | (1 << 8) | ((i == len(raw) - 1) << 9))
    return out


class I2cTarget:
    """Writes: ACKs and collects bytes. Reads: sends to_send MSB first,
    changing SDA only while SCL is low, until the controller NACKs."""

    def __init__(self, address, stretch, to_send=()):
        self.address, self.stretch = address, stretch
        self.state, self.bits, self.shift = "idle", 0, 0
        self.first, self.reading = True, False
        self.stretch_left = 0
        self.prev = (1, 1)
        self.received, self.to_send, self.sent = [], list(to_send), []
        self.out, self.acked = 0xFF, False

    def _load(self):
        self.out = self.to_send.pop(0) if self.to_send else 0xFF
        self.sent.append(self.out)

    def drive(self):
        """(pull SDA low, pull SCL low) for this cycle."""
        sending_zero = self.state == "tx" and not (self.out >> (7 - self.bits)) & 1
        return self.state == "ack" or sending_zero, self.stretch_left > 0

    def step(self, sda, scl):
        psda, pscl = self.prev
        if self.stretch_left:
            self.stretch_left -= 1
        rise, fall = (not pscl and scl), (pscl and not scl)
        if pscl and scl and sda != psda:
            if sda == 0:
                self.state, self.bits, self.shift, self.first = "rx", 0, 0, True
                self.reading = False
            else:
                self.state = "idle"
        elif self.state == "rx" and not pscl and scl:
            self.shift = ((self.shift << 1) | sda) & 0xFF
            self.bits += 1
        elif self.state == "rx" and self.bits == 8 and pscl and not scl:
            if self.first:
                self.reading = bool(self.shift & 1)
                self.state = "ack" if (self.shift >> 1) == self.address else "ignore"
            else:
                self.received.append(self.shift)
                self.state = "ack"
        elif self.state == "ack" and fall:
            self.bits, self.shift, self.first = 0, 0, False
            self.stretch_left = self.stretch
            if self.reading:
                self._load()
                self.state = "tx"
            else:
                self.state = "rx"
        elif self.state == "tx" and fall:
            self.bits += 1
            if self.bits == 8:
                self.state = "cack"
        elif self.state == "cack" and rise:
            self.acked = sda == 0
        elif self.state == "cack" and fall:
            if self.acked:
                self._load()
                self.state, self.bits = "tx", 0
                self.stretch_left = self.stretch
            else:
                self.state = "ignore"
        self.prev = (sda, scl)


class I2cMonitor:
    def __init__(self):
        self.events, self.errors = [], []
        self.prev, self.bits, self.active = (1, 1), [], False

    def step(self, sda, scl):
        psda, pscl = self.prev
        if pscl and scl and sda != psda:
            if 2 <= len(self.bits) <= 8:
                self.errors.append(f"START/STOP after {len(self.bits)} bits")
            self.events.append("START" if sda == 0 else "STOP")
            self.active, self.bits = sda == 0, []
        elif self.active and not pscl and scl:
            self.bits.append(sda)
            if len(self.bits) == 9:
                value = int("".join(map(str, self.bits[:8])), 2)
                self.events.append((value, "ACK" if self.bits[8] == 0 else "NACK"))
                self.bits = []
        self.prev = (sda, scl)


async def i2c_bus(dut, target, monitor):
    while True:
        await FallingEdge(dut.clk)  # mid-cycle: chip outputs have settled
        oe = int(dut.uio_oe.value)
        t_sda, t_scl = target.drive()
        sda = 0 if (oe & 1 or t_sda) else 1
        scl = 0 if (oe & 2 or t_scl) else 1
        dut.uio_in.value = 0xFC | sda | (scl << 1)
        target.step(sda, scl)
        monitor.step(sda, scl)


@cocotb.test()
async def test_i2c(dut):
    """I2C firmware loaded over SPI writes to a target that stretches SCL."""
    await reset(dut)
    address, data = 0x3C, [0xAE, 0x5A, 0x00]
    target, monitor = I2cTarget(address, stretch=40), I2cMonitor()
    await load(dut, firmware("i2c_controller"))
    await write(dut, SET_CFG, 0x11)  # SET drives SCL: base 1, count 1
    await write(dut, TIMEOUT_VECTOR, I2C_TIMEOUT_VECTOR)
    await write(dut, TIMEOUT, 10000)
    await write(dut, PIN_MODES, 0b1010)  # P0 SDA, P1 SCL open-drain
    bus = cocotb.start_soon(i2c_bus(dut, target, monitor))
    await write(dut, CTRL, 1)
    for w in [4] + i2c_words(address, data):
        await push(dut, w)
    reports = [await pop(dut) for _ in range(len(data) + 1)]
    await ClockCycles(dut.clk, 400)
    bus.cancel()
    assert monitor.errors == [], monitor.errors
    expected = ["START", (address << 1, "ACK")] + [(b, "ACK") for b in data] + ["STOP"]
    assert monitor.events == expected, f"bus: {monitor.events}"
    assert target.received == data, f"target got {target.received}"
    assert reports == [0] * (len(data) + 1), f"ACK reports {reports}"


# --- SPI --------------------------------------------------------------------
#
# A Python SPI mode-0 slave and monitor, separate from model/spi_model.ml.
# P0 SCK, P1 MOSI, P3 CS_N are driven by the chip; P2 MISO by the slave.
# Undriven pins read as the board pulls them: SCK low, CS_N high.

OUT_CFG, IN_BASE, SIDESET = 0x42, 0x44, 0x4C
SYNC_BYPASS = 0x4E  # pins read without the 2-flop input synchroniser


def rev8(b):
    return int(f"{b:08b}"[::-1], 2)


class SpiSlave:
    def __init__(self, responses):
        self.responses = list(responses)
        self.received = []
        self.selected, self.shift, self.bits = False, 0, 0
        self.out, self.fresh, self.miso, self.prev_sck = 0xFF, False, 1, 0

    def _load(self):
        self.out = self.responses.pop(0) if self.responses else 0xFF
        self.fresh, self.miso = True, (self.out >> 7) & 1

    def step(self, sck, mosi, cs_n):
        rise, fall = (not self.prev_sck and sck), (self.prev_sck and not sck)
        if cs_n:
            self.selected, self.miso = False, 1
        elif not self.selected:
            self.selected, self.shift, self.bits = True, 0, 0
            if self.fresh:
                self.miso = (self.out >> 7) & 1
            else:
                self._load()
        elif rise:
            self.shift = ((self.shift << 1) | mosi) & 0xFF
            self.bits += 1
            self.fresh = False
        elif fall:
            if self.bits == 8:
                self.received.append(self.shift)
                self.shift, self.bits = 0, 0
                self._load()
            else:
                self.miso = (self.out >> (7 - self.bits)) & 1
        self.prev_sck = sck


class SpiMonitor:
    def __init__(self):
        self.prev = (0, 0, 1)
        self.mosi_bits, self.miso_bits = [], []
        self.events, self.errors = [], []

    def step(self, sck, mosi, miso, cs_n):
        psck, pmosi, pcs = self.prev
        if cs_n != pcs:
            if sck or psck:
                self.errors.append("CS_N changed while SCK high")
            if cs_n and self.mosi_bits:
                self.errors.append(f"deselected after {len(self.mosi_bits)} bits")
            self.events.append("DESELECT" if cs_n else "SELECT")
            self.mosi_bits, self.miso_bits = [], []
        elif not cs_n:
            if psck and sck and mosi != pmosi:
                self.errors.append("MOSI changed while SCK high")
            if not psck and sck:
                self.mosi_bits.append(mosi)
                self.miso_bits.append(miso)
                if len(self.mosi_bits) == 8:
                    to = lambda bits: int("".join(map(str, bits)), 2)
                    self.events.append((to(self.mosi_bits), to(self.miso_bits)))
                    self.mosi_bits, self.miso_bits = [], []
        self.prev = (sck, mosi, cs_n)


async def spi_bus(dut, slave, monitor):
    while True:
        await FallingEdge(dut.clk)
        out, oe = int(dut.uio_out.value), int(dut.uio_oe.value)
        sck = (out & 1) if oe & 1 else 0
        mosi = ((out >> 1) & 1) if oe & 2 else 0
        cs_n = ((out >> 3) & 1) if oe & 8 else 1
        monitor.step(sck, mosi, slave.miso, cs_n)
        slave.step(sck, mosi, cs_n)
        # Respond before the chip's next sample (well under one clock, as
        # real SPI devices do); the side-set firmware relies on it.
        dut.uio_in.value = slave.miso << 2


async def spi_transfer(dut, fast):
    sent, responses = [0x9F, 0x00, 0xA5], [0x11, 0xEF, 0x5A]
    slave, monitor = SpiSlave(responses), SpiMonitor()
    if fast:
        await load(dut, firmware("spi_fast"))
        await write(dut, SIDESET, 0x10)  # side-set drives SCK: base 0, count 1
        await write(dut, SYNC_BYPASS, 0b100)  # MISO is sampled one clock after SCK falls
    else:
        await load(dut, firmware("spi_controller"))
        await write(dut, SET_CFG, 0x10)  # SET drives SCK: base 0, count 1
    await write(dut, OUT_CFG, 0x31)  # OUT/MOV: base 1 (MOSI), count 3 (.., CS_N)
    await write(dut, IN_BASE, 2)  # MISO
    await write(dut, PIN_MODES, 0b01_00_01_01)  # P0, P1, P3 push-pull; P2 input
    bus = cocotb.start_soon(spi_bus(dut, slave, monitor))
    await write(dut, CTRL, 1)
    words = ([] if fast else [1]) + [rev8(b) | ((i == len(sent) - 1) << 8) for i, b in enumerate(sent)]
    for w in words:
        await push(dut, w)
    got = [rev8((await pop(dut)) & 0xFF) for _ in sent]
    await ClockCycles(dut.clk, 200)
    bus.cancel()
    assert monitor.errors == [], monitor.errors
    assert monitor.events == ["SELECT"] + list(zip(sent, responses)) + ["DESELECT"], monitor.events
    assert slave.received == sent, f"slave got {slave.received}"
    assert got == responses, f"host got {got}"


@cocotb.test()
async def test_spi(dut):
    """SPI controller firmware loaded over SPI, full duplex with a slave."""
    await reset(dut)
    await spi_transfer(dut, fast=False)


@cocotb.test()
async def test_spi_fast(dut):
    """Side-set SPI firmware: 2 core clocks per bit."""
    await reset(dut)
    await spi_transfer(dut, fast=True)


SHIFT = 0x4F  # bit 0: OUT MSB first, bit 1: IN MSB first


@cocotb.test()
async def test_spi_msb_first(dut):
    """Side-set SPI with the thread shifting MSB first: the host pushes and
    pops plain bytes, no bit reversal."""
    await reset(dut)
    sent, responses = [0x9F, 0x01, 0x80], [0x12, 0xFE, 0x7F]
    slave, monitor = SpiSlave(responses), SpiMonitor()
    await load(dut, firmware("spi_fast"))
    await write(dut, SIDESET, 0x10)
    await write(dut, OUT_CFG, 0x31)
    await write(dut, IN_BASE, 2)
    await write(dut, SHIFT, 0b11)
    await write(dut, SYNC_BYPASS, 0b100)
    await write(dut, PIN_MODES, 0b01_00_01_01)
    bus = cocotb.start_soon(spi_bus(dut, slave, monitor))
    await write(dut, CTRL, 1)
    for i, b in enumerate(sent):
        await push(dut, (b << 8) | ((i == len(sent) - 1) << 7))
    got = [await pop(dut) for _ in sent]
    await ClockCycles(dut.clk, 200)
    bus.cancel()
    assert monitor.errors == [], monitor.errors
    assert monitor.events == ["SELECT"] + list(zip(sent, responses)) + ["DESELECT"], monitor.events
    assert slave.received == sent, f"slave got {slave.received}"
    assert got == responses, f"host got {got}"


# --- Two threads ------------------------------------------------------------

START = 0x41
UART_ORIGIN = 26  # Firmware.Two_protocols.uart_origin; checked by the OCaml tests


@cocotb.test()
async def test_two_protocols(dut):
    """Side-set SPI on thread 0 and UART on thread 1, running together from
    one memory image, each checked by its own Python oracle."""
    await reset(dut)
    sent, responses = [0x3C, 0xC3, 0x01], [0x81, 0x7E, 0xF0]
    divisor, data = 12, [0xA5, 0x0F, 0x80]
    slave, monitor = SpiSlave(responses), SpiMonitor()
    await load(dut, firmware("two_protocols"))
    # Thread 0: SPI on P0..P3, SCK by side-set.
    await write(dut, SIDESET, 0x10)
    await write(dut, OUT_CFG, 0x31)
    await write(dut, IN_BASE, 2)
    # Thread 1: UART on P4, running from where the image put it.
    await write(dut, START + BANK1, UART_ORIGIN)
    await write(dut, OUT_CFG + BANK1, 0x14)
    await write(dut, SET_CFG + BANK1, 0x14)
    await write(dut, PIN_MODES, 0b01_01_00_01_01)  # P0, P1, P3, P4 push-pull
    await write(dut, SYNC_BYPASS, 0b100)  # MISO (P2) read directly
    bus = cocotb.start_soon(spi_bus(dut, slave, monitor))
    samples = []

    async def record():
        while True:
            await RisingEdge(dut.clk)
            samples.append((int(dut.uio_out.value) >> 4) & 1)

    recorder = cocotb.start_soon(record())
    await write(dut, CTRL, 0b11)  # both threads start in the same cycle
    for w in [divisor - 4] + data:
        await push(dut, w, bank=BANK1)
    for i, b in enumerate(sent):
        await push(dut, rev8(b) | ((i == len(sent) - 1) << 8))
    got = [rev8((await pop(dut)) & 0xFF) for _ in sent]
    await ClockCycles(dut.clk, (FIFO_DEPTH + 1) * (10 * divisor + 4))
    bus.cancel()
    recorder.cancel()
    assert monitor.errors == [], monitor.errors
    assert monitor.events == ["SELECT"] + list(zip(sent, responses)) + ["DESELECT"], monitor.events
    assert slave.received == sent, f"slave got {slave.received}"
    assert got == responses, f"host got {got}"
    uart = uart_decode(samples, divisor)
    assert uart == data, f"UART sent {data}, decoded {uart}"
    assert int(dut.uo_out.value) & 0b10010 == 0b10010, "both threads reported running"


# --- I2C controller v2 (clock divider; reads and writes) ---------------------

CLKDIV = 0x4D
I2C_STUCK = 23  # Firmware.i2c_stuck; checked by the OCaml tests


async def configure_i2c(dut, bank=0, clkdiv=3):
    await write(dut, OUT_CFG + bank, 0x10)  # OUT: SDA (P0), 1 pin
    await write(dut, SET_CFG + bank, 0x10)  # SET: SDA (P0), 1 pin
    await write(dut, IN_BASE + bank, 0)
    await write(dut, SIDESET + bank, 0x11)  # side-set: SCL (P1), 1 bit
    await write(dut, TIMEOUT_VECTOR + bank, I2C_STUCK)
    await write(dut, TIMEOUT + bank, 10000)
    await write(dut, CLKDIV + bank, clkdiv)


def i2c_write_word(b, stop, restart=False):
    """[restart]: a repeated START after this byte, in place of a STOP."""
    return rev8(b) | (1 << 8) | (int(stop) << 9) | (int(restart) << 10)


def i2c_read_word(last):
    return 0xFF | (int(last) << 8) | (int(last) << 9)


@cocotb.test()
async def test_i2c_register_read(dut):
    """Divider-timed I2C: write a register pointer, then read three bytes."""
    await reset(dut)
    address, register, data = 0x48, 0x0F, [0xC3, 0x00, 0x7E]
    target, monitor = I2cTarget(address, stretch=30, to_send=data), I2cMonitor()
    await load(dut, firmware("i2c"))
    await configure_i2c(dut)
    await write(dut, PIN_MODES, 0b1010)  # P0 SDA, P1 SCL open-drain
    bus = cocotb.start_soon(i2c_bus(dut, target, monitor))
    await write(dut, CTRL, 1)
    words = [i2c_write_word(address << 1, False), i2c_write_word(register, True),
             i2c_write_word((address << 1) | 1, False)]
    words += [i2c_read_word(i == len(data) - 1) for i in range(len(data))]
    for w in words:
        await push(dut, w)
    reports = [await pop(dut) for _ in words]
    await ClockCycles(dut.clk, 400)
    bus.cancel()
    assert monitor.errors == [], monitor.errors
    expected = ["START", (address << 1, "ACK"), (register, "ACK"), "STOP",
                "START", ((address << 1) | 1, "ACK")]
    expected += [(b, "ACK" if i < len(data) - 1 else "NACK") for i, b in enumerate(data)]
    assert monitor.events == expected + ["STOP"], f"bus: {monitor.events}"
    assert target.received == [register], f"target got {target.received}"
    assert [rev8(r & 0xFF) for r in reports[3:]] == data, f"reports {reports}"
    assert reports[-1] & 0x100, "last byte reported as NACKed"


# --- The bridge: I2C read in, SPI out, chained, no host in the data path -----

BRIDGE_SPI_ORIGIN = 30  # Firmware.Bridge.spi_origin; checked by the OCaml tests


@cocotb.test()
async def test_bridge(dut):
    """Thread 0 reads an I2C device; CHAIN feeds each byte to thread 1, which
    sends it over SPI. The host only queues the read and drains SPI replies."""
    await reset(dut)
    address, data = 0x29, [0x12, 0xF0, 0x81]
    sent = [(address << 1) | 1] + data
    responses = [0x5A, 0x00, 0xFF, 0x3C]
    target, i2c_mon = I2cTarget(address, stretch=20, to_send=data), I2cMonitor()
    slave, spi_mon = SpiSlave(responses), SpiMonitor()
    await load(dut, firmware("bridge"))
    await configure_i2c(dut)
    await write(dut, START + BANK1, BRIDGE_SPI_ORIGIN)
    await write(dut, SIDESET + BANK1, 0x12)  # SCK = P2 by side-set
    await write(dut, OUT_CFG + BANK1, 0x33)  # MOSI P3, (MISO P4), CS_N P5
    await write(dut, IN_BASE + BANK1, 4)  # MISO
    await write(dut, PIN_MODES, 0b01_00_01_01_10_10)
    await write(dut, SYNC_BYPASS, 0b1_0000)  # MISO (P4) read directly

    async def buses():
        while True:
            await FallingEdge(dut.clk)
            out, oe = int(dut.uio_out.value), int(dut.uio_oe.value)
            t_sda, t_scl = target.drive()
            sda = 0 if (oe & 1 or t_sda) else 1
            scl = 0 if (oe & 2 or t_scl) else 1
            sck = (out >> 2) & 1 if oe & 4 else 0
            mosi = (out >> 3) & 1 if oe & 8 else 0
            cs_n = (out >> 5) & 1 if oe & 32 else 1
            target.step(sda, scl)
            i2c_mon.step(sda, scl)
            spi_mon.step(sck, mosi, slave.miso, cs_n)
            slave.step(sck, mosi, cs_n)
            dut.uio_in.value = 0xEC | sda | (scl << 1) | (slave.miso << 4)

    bus = cocotb.start_soon(buses())
    await write(dut, CTRL, 0b111)  # both threads, CHAIN
    words = [i2c_write_word((address << 1) | 1, False)]
    words += [i2c_read_word(i == len(data) - 1) for i in range(len(data))]
    for w in words:
        await push(dut, w)
    replies = [rev8((await pop(dut, bank=BANK1)) & 0xFF) for _ in sent]
    await ClockCycles(dut.clk, 400)
    bus.cancel()
    assert i2c_mon.errors == [], i2c_mon.errors
    assert spi_mon.errors == [], spi_mon.errors
    expected_i2c = ["START", ((address << 1) | 1, "ACK")]
    expected_i2c += [(b, "ACK" if i < len(data) - 1 else "NACK") for i, b in enumerate(data)]
    assert i2c_mon.events == expected_i2c + ["STOP"], f"I2C: {i2c_mon.events}"
    assert spi_mon.events == ["SELECT"] + list(zip(sent, responses)) + ["DESELECT"], f"SPI: {spi_mon.events}"
    assert slave.received == sent, f"SPI device got {slave.received}"
    assert replies == responses, f"host got {replies}"


# --- Full-duplex UART: TX on thread 0 (P0), RX on thread 1 (P1) --------------

UART_RX_ORIGIN = 15  # Firmware.Uart_duplex.rx_origin; checked by the OCaml tests


@cocotb.test()
async def test_uart_duplex(dut):
    """UART TX looped back into the UART RX firmware on the other thread, and
    frames from an independent Python sender, off-rate by 2%."""
    await reset(dut)
    divisor = 16
    await load(dut, firmware("uart_duplex"))
    await write(dut, OUT_CFG, 0x10)  # TX: OUT/SET on P0
    await write(dut, SET_CFG, 0x10)
    await write(dut, START + BANK1, UART_RX_ORIGIN)
    await write(dut, IN_BASE + BANK1, 1)  # RX on P1
    await write(dut, 0x45 + BANK1, 9)  # THRESHOLD: 8 data bits + stop bit
    await write(dut, TIMEOUT + BANK1, 0)  # stop-bit check: low jumps at once
    await write(dut, TIMEOUT_VECTOR + BANK1, UART_RX_ORIGIN + 13)  # Firmware.uart_rx_bad
    await write(dut, PIN_MODES, 0b00_01)  # P0 push-pull, P1 input
    external = []  # when non-empty, P1 is driven from here instead of P0

    async def wire():
        while True:
            await FallingEdge(dut.clk)
            tx = int(dut.uio_out.value) & 1
            rx = external.pop(0) if external else tx
            dut.uio_in.value = 0xFD | (rx << 1)

    w = cocotb.start_soon(wire())
    await write(dut, CTRL, 0b11)
    for v in [divisor - 4, divisor // 2 - 1]:
        await push(dut, v, bank=BANK1)
    await push(dut, divisor - 4)
    data = [0x00, 0xFF, 0x5A, 0x81]
    got = []
    for b in data:
        await push(dut, b)
        got.append(await pop(dut, bank=BANK1))
    assert got == [b | 0x100 for b in data], f"loopback: sent {data}, got {got}"
    # Now an independent sender, 2% slow: bit time 16.32 cycles.
    bit_time = divisor * 1.02
    for b in [0xC3, 0x0F]:
        bits = [1] * 3 + [0] + [(b >> k) & 1 for k in range(8)] + [1] * 3
        external.extend(bits[int(c / bit_time)] for c in range(int(len(bits) * bit_time)))
        got = await pop(dut, bank=BANK1)
        assert got == b | 0x100, f"off-rate sender: sent {b:#x}, got {got:#x}"
    w.cancel()


# --- Third-party devices -----------------------------------------------------
#
# Every device above was written for this project. These tests connect the
# chip to device models written by other people, from real datasheets, via
# bus wires in tb.v (dev_mode): picosoc's Verilog SPI flash (YosysHQ, ISC),
# and the I2C EEPROM and UART models from cocotbext-i2c and cocotbext-uart
# (Alex Forencich, MIT). The chip's firmware has to speak the real protocol
# well enough for someone else's device to understand it.

from cocotbext.i2c import I2cDevice, I2cMaster, I2cMemory
from cocotbext.uart import UartSink, UartSource


@cocotb.test(timeout_time=20, timeout_unit="ms")
async def test_thirdparty_spi_flash(dut):
    """Read a SPI flash the way a real driver does: release from power-down
    (0xAB), then a 0x03 read at a 24-bit address. Plain bytes both ways
    (SHIFT = MSB first)."""
    await reset(dut)
    address, data = 0x012345, [0xC0, 0xFF, 0xEE, 0x42]
    for k, b in enumerate(data):
        dut.flash.memory[address + k].value = b
    dut.dev_mode.value = 2
    await load(dut, firmware("spi_fast"))
    await write(dut, SIDESET, 0x10)  # SCK = P0 by side-set
    await write(dut, OUT_CFG, 0x31)  # MOSI P1, (MISO P2), CS_N P3
    await write(dut, IN_BASE, 2)
    await write(dut, SHIFT, 0b11)
    await write(dut, SYNC_BYPASS, 0b100)
    await write(dut, PIN_MODES, 0b01_00_01_01)
    await write(dut, CTRL, 1)

    async def transaction(tx):
        for i, b in enumerate(tx):
            await push(dut, (b << 8) | ((i == len(tx) - 1) << 7))
        return [await pop(dut) for _ in tx]

    await transaction([0xAB])  # the model starts powered down, as real parts can
    command = [0x03, address >> 16, (address >> 8) & 0xFF, address & 0xFF]
    got = await transaction(command + [0] * len(data))
    assert got[len(command):] == data, f"flash returned {got[len(command):]}"


@cocotb.test(timeout_time=40, timeout_unit="ms")
async def test_thirdparty_i2c_eeprom(dut):
    """Write three bytes into an I2C EEPROM, set its address pointer, and
    read them back, with the divider-timed I2C controller."""
    await reset(dut)
    dut.dev_mode.value = 1
    eeprom = I2cMemory(
        sda=dut.i2c_sda, sda_o=dut.i2c_sda_dev, scl=dut.i2c_scl, scl_o=dut.i2c_scl_dev,
        addr=0x50, size=256)
    await load(dut, firmware("i2c"))
    await configure_i2c(dut)
    await write(dut, PIN_MODES, 0b1010)  # P0 SDA, P1 SCL open-drain
    await write(dut, CTRL, 1)
    pointer, data = 0x10, [0xDE, 0xAD, 0xBE]
    # Write: address + W, memory pointer, data, STOP.
    words = [i2c_write_word(0x50 << 1, False), i2c_write_word(pointer, False)]
    words += [i2c_write_word(b, i == len(data) - 1) for i, b in enumerate(data)]
    for w in words:
        await push(dut, w)
    reports = [await pop(dut) for _ in words]
    assert all(r & 0x100 == 0 for r in reports), f"NACKed: {[hex(r) for r in reports]}"
    assert eeprom.read_mem(pointer, len(data)) == bytes(data), "EEPROM contents"
    # Read back: set the pointer, then address + R and three reads.
    words = [i2c_write_word(0x50 << 1, False), i2c_write_word(pointer, True),
             i2c_write_word((0x50 << 1) | 1, False)]
    words += [i2c_read_word(i == len(data) - 1) for i in range(len(data))]
    for w in words:
        await push(dut, w)
    reports = [await pop(dut) for _ in words]
    got = [rev8(r & 0xFF) for r in reports[3:]]
    assert got == data, f"read back {got}"
    # And as devices expect a register read: a repeated START where that
    # STOP was. The bus is never free between the pointer and the read.
    words = [i2c_write_word(0x50 << 1, False), i2c_write_word(pointer + 1, False, restart=True),
             i2c_write_word((0x50 << 1) | 1, False)]
    words += [i2c_read_word(i == 1) for i in range(2)]
    for w in words:
        await push(dut, w)
    reports = [await pop(dut) for _ in words]
    assert all(r & 0x100 == 0 for r in reports[:3]), f"NACKed: {[hex(r) for r in reports]}"
    got = [rev8(r & 0xFF) for r in reports[3:]]
    assert got == data[1:], f"read back after a repeated START: {got}"


@cocotb.test(timeout_time=40, timeout_unit="ms")
async def test_thirdparty_uart(dut):
    """The chip's UART transmitter into an outside UART receiver, and an
    outside UART transmitter into the chip's receiver, at 625 kbaud."""
    await reset(dut)
    divisor = 16
    baud = 10_000_000 // divisor
    dut.dev_mode.value = 3
    sink = UartSink(dut.uart_tx, baud=baud, bits=8)
    source = UartSource(dut.uart_rx, baud=baud, bits=8)
    await load(dut, firmware("uart_duplex"))
    await write(dut, OUT_CFG, 0x10)
    await write(dut, SET_CFG, 0x10)
    await write(dut, START + BANK1, UART_RX_ORIGIN)
    await write(dut, IN_BASE + BANK1, 1)
    await write(dut, 0x45 + BANK1, 9)
    await write(dut, TIMEOUT + BANK1, 0)
    await write(dut, TIMEOUT_VECTOR + BANK1, UART_RX_ORIGIN + 13)
    await write(dut, PIN_MODES, 0b00_01)
    await write(dut, CTRL, 0b11)
    for v in [divisor - 4, divisor // 2 - 1]:
        await push(dut, v, bank=BANK1)
    await push(dut, divisor - 4)
    sent = b"Hi, JS!"
    for b in sent:
        await push(dut, b)
    received = bytearray()
    while len(received) < len(sent):  # read() returns whatever has arrived
        received += await sink.read()
    assert bytes(received) == sent, f"outside receiver got {bytes(received)!r}"
    incoming = b"\x00\xffOK"
    await source.write(incoming)
    words = [await pop(dut, bank=BANK1) for _ in incoming]
    assert all(w & 0x100 for w in words), "stop bits"
    got = bytes(w & 0xFF for w in words)
    assert got == incoming, f"chip received {got!r}"


# --- Device mode: the chip as an I2C device, driven by an outside controller -

I2C_TARGET_REST = 57  # Firmware.i2c_target_rest; checked by the OCaml tests
THRESHOLD = 0x45


def marker(address, read):
    """The RX word Firmware.i2c_target pushes for a START addressed to it."""
    return ((address << 1) | int(read)) << 8


LOAD = 0x50  # where program writes go: page [1:0], thread 0 [4], thread 1 [5]


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_separate_programs(dut):
    """Each thread has its own program memory. Thread 0 runs the I2C target
    (63 words) for cocotbext-i2c's controller while thread 1 runs the UART
    transmitter (15 words) into cocotbext-uart's receiver: 78 words, both
    starting at address 0 of their own memory. Then thread 1 is stopped and
    reloaded with the echo program while thread 0 goes on answering."""
    await reset(dut)
    dut.dev_mode.value = 1
    master = I2cMaster(
        sda=dut.i2c_sda, sda_o=dut.i2c_sda_dev, scl=dut.i2c_scl, scl_o=dut.i2c_scl_dev,
        speed=400e3)
    divisor = 16
    target, uart = firmware("i2c_target"), firmware("uart_tx")
    assert len(target) + len(uart) > 64, "the point: these do not fit one 64-word memory"
    await write(dut, CTRL, 0)
    await write(dut, LOAD, 0x10)  # thread 0's memory only
    for a, w in enumerate(target):
        await write(dut, a, w)
    await write(dut, LOAD, 0x20)  # thread 1's memory only
    for a, w in enumerate(uart):
        await write(dut, a, w)
    address = 0x3C
    await write(dut, OUT_CFG, 0x10)
    await write(dut, SET_CFG, 0x10)
    await write(dut, IN_BASE, 0)
    await write(dut, SIDESET, 0x11)
    await write(dut, THRESHOLD, 8)
    await write(dut, TIMEOUT, 0)
    await write(dut, TIMEOUT_VECTOR, I2C_TARGET_REST)
    await write(dut, SHIFT, 0b10)
    await write(dut, OUT_CFG + BANK1, 0x14)  # the UART on P4
    await write(dut, SET_CFG + BANK1, 0x14)
    await write(dut, PIN_MODES, 0b01_00_00_10_10)  # P0, P1 open-drain; P4 push-pull
    await write(dut, CTRL, 0b11)
    await push(dut, address)
    await push(dut, divisor - 4, bank=BANK1)
    sink = UartSink(dut.uart_tx_p4, baud=10_000_000 // divisor, bits=8)

    # Both at once: a write over I2C while the UART sends.
    sent = b"v2"
    register, data = 0x10, [0xDE, 0xAD]
    async def i2c_write():
        await master.write(address, [register] + data)
        await master.send_stop()

    writer = cocotb.start_soon(i2c_write())
    for b in sent:
        await push(dut, b, bank=BANK1)
    got = [await pop(dut) for _ in range(4)]
    await writer
    assert got == [marker(address, False), register] + data, f"I2C RX {[hex(w) for w in got]}"
    received = bytearray()
    while len(received) < len(sent):
        received += await sink.read()
    assert bytes(received) == sent, f"UART got {bytes(received)!r}"

    # Stop thread 1 and give it another program. Thread 0 keeps its own, and
    # a write aimed at its memory while it runs changes nothing.
    await write(dut, CTRL, 0b01)
    await write(dut, LOAD, 0x30)  # both: thread 0 is running, so only thread 1's lands
    for a, w in enumerate(firmware("echo")):
        await write(dut, a, w)
    await write(dut, CTRL, 0b11)
    for v in [0x1234, 0xBEEF]:
        await push(dut, v, bank=BANK1)
        assert await pop(dut, bank=BANK1) == v, "thread 1 is not running the echo program"
    writer = cocotb.start_soon(i2c_write())
    got = [await pop(dut) for _ in range(4)]
    await writer
    assert got == [marker(address, False), register] + data, "thread 0's program was overwritten"


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_thirdparty_i2c_controller(dut):
    """The roles reversed: cocotbext-i2c's I2cMaster is the controller and the
    chip is the device, at 400 kHz. A probe of its address and of another
    one, a write that fills the RX FIFO (the chip stretches the clock until
    the host drains it), and a register read with a repeated START."""
    await reset(dut)
    dut.dev_mode.value = 1
    master = I2cMaster(
        sda=dut.i2c_sda, sda_o=dut.i2c_sda_dev, scl=dut.i2c_scl, scl_o=dut.i2c_scl_dev,
        speed=400e3)
    address = 0x3C
    await load(dut, firmware("i2c_target"))
    await write(dut, OUT_CFG, 0x10)  # OUT: SDA (P0), 1 pin
    await write(dut, SET_CFG, 0x10)  # SET: SDA (P0), 1 pin
    await write(dut, IN_BASE, 0)
    await write(dut, SIDESET, 0x11)  # side-set: SCL (P1), 1 bit, for stretching
    await write(dut, THRESHOLD, 8)
    await write(dut, TIMEOUT, 0)  # timed waits become branches on a pin
    await write(dut, TIMEOUT_VECTOR, I2C_TARGET_REST)
    await write(dut, SHIFT, 0b10)  # IN MSB first: bytes arrive as they are
    await write(dut, PIN_MODES, 0b1010)  # P0 SDA, P1 SCL open-drain
    await write(dut, CTRL, 1)
    await push(dut, address)  # the device's 7-bit address

    # Probe, as i2cdetect does: START, address + W, STOP.
    async def probe(a):
        await master.send_start()
        nack = await master.send_byte(a << 1)
        await master.send_stop()
        return nack

    assert not await probe(address), "the chip's address was NACKed"
    assert await probe(address + 1), "another address was ACKed"
    assert await pop(dut) == marker(address, False)

    # A write of five RX words (marker, register, three bytes) into a 4-deep
    # FIFO nobody is draining: the chip must hold SCL low after the last
    # byte's ACK, so the STOP waits, rather than lose a byte.
    register, data = 0x10, [0xDE, 0xAD, 0xBE]
    async def write_and_stop():
        await master.write(address, [register] + data)
        await master.send_stop()

    writer = cocotb.start_soon(write_and_stop())
    await ClockCycles(dut.clk, 3000)  # 300 us: the write itself takes ~120
    assert not writer.done(), "the controller finished while the RX FIFO was full"
    got = [await pop(dut) for _ in range(5)]
    await writer
    assert got == [marker(address, False), register] + data, f"RX {[hex(w) for w in got]}"

    # Register read: write the pointer, then a repeated START and three reads.
    # The host queues the reply first: cocotbext's I2cMaster samples SDA just
    # before it raises SCL, so it would not see a bit the chip drives after
    # a stretch at the start of a byte (a controller that samples on the
    # rising edge, as the I2C spec has it, would).
    reply = [0x5A, 0x00, 0xC3]
    for b in reply:
        await push(dut, rev8(b))
    await master.write(address, [register])
    back = await master.read(address, len(reply))
    await master.send_stop()
    assert list(back) == reply, f"controller read {list(back)}"
    got = [await pop(dut) for _ in range(3)]
    assert got == [marker(address, False), register, marker(address, True)], \
        f"RX {[hex(w) for w in got]}"


# --- Device mode: the chip as an SPI device, driven by an outside controller -

# cocotbext-spi 0.5.0 predates cocotb 2.0, which removed two things it
# uses: cocotb.clock.BaseClock (only a base class holding the signal) and
# the .integer of a one-bit value (it reads MISO as bool(v.integer)). Both
# are put back, with the same meaning; the package itself is unchanged.
import cocotb.clock  # noqa: E402
import cocotb.types  # noqa: E402

if not hasattr(cocotb.clock, "BaseClock"):
    class _BaseClock:
        def __init__(self, signal):
            self.signal = signal

    cocotb.clock.BaseClock = _BaseClock
if not hasattr(cocotb.types.Logic, "integer"):
    cocotb.types.Logic.integer = property(lambda v: int(v))

from cocotbext.spi import SpiBus, SpiConfig, SpiMaster  # noqa: E402

SPI_TARGET_DESEL = 16  # Firmware.spi_target_desel; checked by the OCaml tests
SPI_END = 0x100  # Firmware.spi_target_end_marker


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_thirdparty_spi_controller(dut):
    """The roles reversed for SPI: cocotbext-spi's SpiMaster is the controller
    (mode 0, 500 kHz) and the chip is the device. Two transfers, a JEDEC ID
    read and a 3-byte command, with the host keeping the replies queued."""
    await reset(dut)
    dut.dev_mode.value = 4
    master = SpiMaster(SpiBus.from_prefix(dut, "spi"), SpiConfig(
        word_width=8, sclk_freq=500e3, cpol=False, cpha=False, msb_first=True,
        cs_active_low=True, frame_spacing_ns=2000))
    await load(dut, firmware("spi_target"))
    await write(dut, OUT_CFG, 0x12)  # OUT: MISO (P2), 1 pin
    await write(dut, IN_BASE, 1)  # MOSI
    await write(dut, THRESHOLD, 8)
    await write(dut, TIMEOUT, 0)  # timed waits become branches on a pin
    await write(dut, TIMEOUT_VECTOR, SPI_TARGET_DESEL)
    await write(dut, SHIFT, 0b10)  # IN MSB first: bytes arrive as they are
    await write(dut, PIN_MODES, 0b00_01_00_00)  # P2 MISO push-pull, the rest inputs
    await write(dut, CTRL, 1)

    async def transfer(mosi, replies, more):
        """Queue [replies] (plus [more], the start of the next transfer's,
        to keep one ahead), run one transfer, return what the controller read
        and what the chip received."""
        for b in replies + more:
            await push(dut, rev8(b))
        master.write_nowait(mosi, burst=True)
        await master.wait()
        miso = list(master.read_nowait())
        rx = [await pop(dut) for _ in range(len(mosi) + 1)]
        return miso, rx

    jedec = [0xEF, 0x40, 0x18]
    command = [0x03, 0x12, 0x34]
    status = [0x00, 0x5A, 0xA5]
    # The firmware takes the first reply at start and one more after every
    # byte, so the first transfer's 4 replies plus 1 for the next.
    miso, rx = await transfer([0x9F, 0, 0, 0], [0x00] + jedec, [status[0]])
    assert miso == [0x00] + jedec, f"controller read {[hex(b) for b in miso]}"
    assert rx == [0x9F, 0, 0, 0, SPI_END], f"chip RX {[hex(w) for w in rx]}"
    miso, rx = await transfer(command, status[1:], [0xFF])
    assert miso == status, f"controller read {[hex(b) for b in miso]}"
    assert rx == command + [SPI_END], f"chip RX {[hex(w) for w in rx]}"


# --- The host driver: the board's MicroPython code, run against the chip ------
#
# host/protocol_emulator.py is the driver the demo board's RP2040 runs. These
# tests run that same file, unchanged, against the chip: the driver is
# blocking code, so it runs in a thread (cocotb's bridge), and each pin change
# it makes is handed back to the simulator, which waits HALF core clocks
# before the next one, as a slow microcontroller would.

import sys  # noqa: E402

sys.path.insert(0, os.path.join(HERE, "..", "host"))
sys.path.insert(0, os.path.join(HERE, "..", "examples", "glitch"))
sys.path.insert(0, os.path.join(HERE, "..", "flex", "can_check"))
import can_check
import glitch
import protocol_emulator as pe
import more_protocols as more
import extra_protocols as extra
import i2c2_protocols as i2c2
import motion_protocols as motion
import i3c_protocols
import auto_protocols as auto
import misc_protocols as misc
import link_protocols as link
import aero_protocols as aero
import card_protocols as card_proto
import rail_protocols as rail
import sigrok  # noqa: E402

try:
    from cocotb import bridge, resume  # noqa: E402
except ImportError:  # cocotb 2.0 exposes them only inside a running simulation
    from cocotb._bridge import bridge, resume  # noqa: E402


def sim_port(dut):
    # Whether the transaction under way is a write: its first bit, taken
    # here as the host sends it.
    state = {"bits": 0, "write": False}

    @resume
    async def set_pins(sck, cs_n, mosi):
        if cs_n:
            state["bits"] = 0
        elif sck:
            if state["bits"] == 0:
                state["write"] = bool(mosi)
            state["bits"] += 1
        drive(dut, sck, cs_n, mosi)
        await ClockCycles(dut.clk, HALF)

    @resume
    async def read_miso():
        miso = dut.uo_out.value[0]
        # During a write, MISO carries whatever the address would read, and
        # nobody uses it. For the packet buffer's data register that is a
        # word of memory never written, which a simulator shows as unknown.
        # A read must resolve.
        if state["write"] and not miso.is_resolvable:
            return 0
        return int(miso)

    return pe.BitBangPort(set_pins, read_miso)


def test_driver_constants():
    assert (pe.I2C_STUCK, pe.I2C_TARGET_REST, pe.SPI_TARGET_DESEL) == (
        I2C_STUCK, I2C_TARGET_REST, SPI_TARGET_DESEL)
    assert (pe.CTRL, pe.PIN_MODES, pe.TX_FIFO, pe.RX_FIFO, pe.STATUS, pe.SHIFT) == (
        CTRL, PIN_MODES, TX_FIFO, RX_FIFO, STATUS, SHIFT)


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_host_driver_uart_and_spi(dut):
    """The board driver sends UART to cocotbext-uart's receiver, then reads
    picosoc's SPI flash, from the same driver code the RP2040 runs."""
    test_driver_constants()
    await reset(dut)
    dut.dev_mode.value = 3
    divisor = 16
    sink = UartSink(dut.uart_tx, baud=10_000_000 // divisor, bits=8)
    chip = pe.Chip(sim_port(dut))
    message = b"pins to pins"

    @bridge
    def send():
        pe.UartTx(chip, firmware("uart_tx"), baud=10_000_000 // divisor).write(message)

    await send()
    received = bytearray()
    while len(received) < len(message):
        received += await sink.read()
    assert bytes(received) == message, f"UART receiver got {bytes(received)!r}"

    address, data = 0x000100, [0x12, 0x34, 0x56]
    for k, b in enumerate(data):
        dut.flash.memory[address + k].value = b
    dut.dev_mode.value = 2

    @bridge
    def read_flash():
        spi = pe.SpiController(chip, firmware("spi_fast"))
        spi.transfer([0xAB])  # wake from power-down
        return spi.transfer([0x03, 0x00, 0x01, 0x00, 0, 0, 0])[4:]

    got = await read_flash()
    assert got == data, f"flash returned {got}"


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_host_driver_devices(dut):
    """The board driver runs the chip as an I2C device (cocotbext-i2c's
    controller reads a register through a repeated START) and then as an SPI
    device (cocotbext-spi's controller)."""
    await reset(dut)
    chip = pe.Chip(sim_port(dut))
    dut.dev_mode.value = 1
    master = I2cMaster(
        sda=dut.i2c_sda, sda_o=dut.i2c_sda_dev, scl=dut.i2c_scl, scl_o=dut.i2c_scl_dev,
        speed=400e3)

    @bridge
    def start_i2c():
        device = pe.I2cDevice(chip, firmware("i2c_target"), address=0x2A)
        device.reply([0xBE, 0xEF])
        return device

    device = await start_i2c()
    await master.write(0x2A, [0x07])
    back = await master.read(0x2A, 2)
    await master.send_stop()
    assert list(back) == [0xBE, 0xEF], f"controller read {list(back)}"
    events = await bridge(device.events)()
    assert events == [("start", False), 0x07, ("start", True)], events

    dut.dev_mode.value = 4
    spi_master = SpiMaster(SpiBus.from_prefix(dut, "spi"), SpiConfig(
        word_width=8, sclk_freq=500e3, cpol=False, cpha=False, msb_first=True,
        cs_active_low=True, frame_spacing_ns=2000))

    @bridge
    def start_spi():
        spi_device = pe.SpiDevice(chip, firmware("spi_target"))
        spi_device.reply([0xA1, 0xB2, 0xC3, 0x00])  # 3 bytes, plus 1 held ahead
        return spi_device

    spi_device = await start_spi()
    spi_master.write_nowait([0x9F, 0x01, 0x02], burst=True)
    await spi_master.wait()
    assert list(spi_master.read_nowait()) == [0xA1, 0xB2, 0xC3]
    transfers = await bridge(spi_device.transfers)()
    assert transfers == [[0x9F, 0x01, 0x02]], transfers



# --- JTAG: the chip as a JTAG controller, judged by cocotbext-jtag's monitor --

from cocotbext.jtag import JTAGBus, JTAGMonitor  # noqa: E402

JTAG_IDCODE = 0x1BADC0DE  # jtag_tap.v's IDCODE parameter


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_thirdparty_jtag(dut):
    """The JTAG firmware, driven through the board driver, against a TAP
    written from IEEE 1149.1 (test/jtag_tap.v): reset, read the IDCODE, select
    a user register, write it, read it back, then BYPASS. cocotbext-jtag's
    passive monitor decodes every scan on the wires, separately from the
    driver's own reading of TDO."""
    await reset(dut)
    dut.dev_mode.value = 5
    monitor = JTAGMonitor(JTAGBus.from_prefix(dut, "jtag"))
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        j = pe.JtagController(chip, firmware("jtag"))
        j.reset()
        idcode = j.shift_dr(0, 32)  # IDCODE is selected after reset
        captured = j.shift_ir(0b1000, 4)  # USER
        before = j.shift_dr(0xCAFEF00D, 32)
        after = j.shift_dr(0x12345678, 32)
        j.shift_ir(0b1111, 4)  # BYPASS
        bypass = j.shift_dr(0b1011, 4)
        return idcode, captured, before, after, bypass

    idcode, captured, before, after, bypass = await session()
    assert idcode == JTAG_IDCODE, f"IDCODE {idcode:#x}"
    assert captured == 0b0101, f"IR capture {captured:#x}"  # 1149.1: low bits 01
    assert (before, after) == (0, 0xCAFEF00D), f"USER {before:#x} {after:#x}"
    assert bypass == 0b0110, f"BYPASS {bypass:#b}"  # one clock of delay
    seen = [(t.ir_val, t.dr_cnt, t.tdi, t.tdo) for t in monitor.queue_txn]
    assert seen == [
        (0x0, 32, 0, JTAG_IDCODE),
        (0x8, 32, 0xCAFEF00D, 0),
        (0x8, 32, 0x12345678, 0xCAFEF00D),
        (0xF, 4, 0b1011, 0b0110),
    ], f"monitor saw {seen}"


# --- Devices on the JTAG controller: no new firmware -----------------------------
#
# The same firmware and driver against other parts' TAPs: only the
# instructions and data the host shifts change. The TAPs are written here
# from IEEE 1149.1 and each part's documents, in Python, on the pins
# directly (dev_mode 0), and sigrok's decoder for the part, stacked on its
# JTAG decoder, must read what the driver meant.

JTAG_NEXT = {  # IEEE 1149.1's state diagram: state -> (next with TMS 0, with TMS 1)
    "TEST-LOGIC-RESET": ("RUN-TEST/IDLE", "TEST-LOGIC-RESET"),
    "RUN-TEST/IDLE": ("RUN-TEST/IDLE", "SELECT-DR-SCAN"),
    "SELECT-DR-SCAN": ("CAPTURE-DR", "SELECT-IR-SCAN"),
    "CAPTURE-DR": ("SHIFT-DR", "EXIT1-DR"),
    "SHIFT-DR": ("SHIFT-DR", "EXIT1-DR"),
    "EXIT1-DR": ("PAUSE-DR", "UPDATE-DR"),
    "PAUSE-DR": ("PAUSE-DR", "EXIT2-DR"),
    "EXIT2-DR": ("SHIFT-DR", "UPDATE-DR"),
    "UPDATE-DR": ("RUN-TEST/IDLE", "SELECT-DR-SCAN"),
    "SELECT-IR-SCAN": ("CAPTURE-IR", "TEST-LOGIC-RESET"),
    "CAPTURE-IR": ("SHIFT-IR", "EXIT1-IR"),
    "SHIFT-IR": ("SHIFT-IR", "EXIT1-IR"),
    "EXIT1-IR": ("PAUSE-IR", "UPDATE-IR"),
    "PAUSE-IR": ("PAUSE-IR", "EXIT2-IR"),
    "EXIT2-IR": ("SHIFT-IR", "UPDATE-IR"),
    "UPDATE-IR": ("RUN-TEST/IDLE", "SELECT-DR-SCAN"),
}


class JtagTap:
    """A TAP controller written from IEEE 1149.1, timed as test/jtag_tap.v
    is: the state changes and registers capture and shift as TCK rises; TDO
    changes, and the instruction and data registers update, as it falls.
    [registers] maps an instruction to (length, capture, update): capture()
    is what Capture-DR loads, update(value) is given what Update-DR leaves
    (or is None). Every other instruction selects the 1-bit BYPASS, which
    captures 0. Test-Logic-Reset selects [reset_ir]."""

    def __init__(self, ir_length, ir_capture, reset_ir, registers):
        self.ir_length, self.ir_capture, self.reset_ir = ir_length, ir_capture, reset_ir
        self.registers = registers
        self.state, self.ir, self.shift, self.length, self.tdo = "TEST-LOGIC-RESET", reset_ir, 0, 1, 1

    def selected(self):
        return self.registers.get(self.ir, (1, lambda: 0, None))

    def rise(self, tms, tdi):
        if self.state == "CAPTURE-IR":
            self.shift, self.length = self.ir_capture, self.ir_length
        elif self.state == "CAPTURE-DR":
            self.length, capture, _ = self.selected()
            self.shift = capture()
        elif self.state in ("SHIFT-IR", "SHIFT-DR"):
            self.shift = (self.shift >> 1) | (tdi << (self.length - 1))
        self.state = JTAG_NEXT[self.state][tms]

    def fall(self):
        self.tdo = self.shift & 1 if self.state in ("SHIFT-IR", "SHIFT-DR") else 1
        if self.state == "UPDATE-IR":
            self.ir = self.shift
        elif self.state == "UPDATE-DR" and self.selected()[2]:
            self.selected()[2](self.shift)
        elif self.state == "TEST-LOGIC-RESET":
            self.ir = self.reset_ir


async def jtag_chain(dut, taps):
    """[taps] in a chain, TDI to TDO, on the JTAG controller's pins: TCK
    (pin 0), TMS (1) and TDI (2) from the chip into the first, each TAP's
    TDO into the next one's TDI, and the last one's TDO into pin 3."""
    was = 0
    dut.uio_in.value = 0b1000
    while True:
        await FallingEdge(dut.clk)  # mid-cycle: chip outputs have settled
        out, oe = int(dut.uio_out.value), int(dut.uio_oe.value)
        tck = out & oe & 1
        if tck and not was:
            tms, bit = (out >> 1) & 1, (out >> 2) & 1
            for tap in taps:  # each takes the TDO its neighbour had before this edge
                tdo = tap.tdo
                tap.rise(tms, bit)
                bit = tdo
        elif was and not tck:
            for tap in taps:
                tap.fall()
            dut.uio_in.value = (int(dut.uio_in.value) & ~8) | (taps[-1].tdo << 3)
        was = tck


async def jtag_session(dut, taps, play):
    """Runs [play](driver) on the JTAG controller against [taps]; returns
    its result and the recorded pins."""
    await reset(dut)
    dut.dev_mode.value = 0
    pins = lambda: int(dut.uio_out.value) & int(dut.uio_oe.value)
    trace = sigrok.Trace(dut, {"tck": lambda: pins() & 1, "tms": lambda: (pins() >> 1) & 1,
                               "tdi": lambda: (pins() >> 2) & 1,
                               "tdo": lambda: (int(dut.uio_in.value) >> 3) & 1})
    device = cocotb.start_soon(jtag_chain(dut, taps))
    chip = pe.Chip(sim_port(dut))

    @bridge
    def run():
        return play(pe.JtagController(chip, firmware("jtag")))

    result = await run()
    await ClockCycles(dut.clk, 20)
    trace.stop()
    device.cancel()
    return result, trace


JTAG_BUS = "jtag:tdi=tdi:tdo=tdo:tck=tck:tms=tms"


def jtag_tdo_bit(trace, a, b, k, level):
    """The recording with TDO held at [level] through bit k (counted from
    the first out) of the scan between samples a and b, as sigrok's JTAG
    decoder times the bits."""
    bits = [(s, e) for s, e, _ in trace.decode(JTAG_BUS, "jtag=bit-tdo") if a <= s < b]
    s, e = bits[k]
    return trace.forced("tdo", s, e, level)


STM32_CPU_IDCODE = 0x3BA00477  # Arm's JTAG-DP, as in an STM32F1's Cortex-M3
STM32_BS_IDCODE = 0x16410041  # an STM32F1 medium-density, revision B


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_jtag_stm32(dut):
    """An STM32F1's two TAPs on the JTAG controller, as RM0008 chains them:
    TDI into the boundary scan TAP (5-bit instructions), then the
    Cortex-M3's JTAG-DP (4-bit, from Arm's ADIv5) to TDO. The driver does
    what a debugger does: reads both IDCODEs after reset, selects the
    Cortex-M3's IDCODE with the other TAP in BYPASS and reads it, then
    through DPACC writes CTRL/STAT's two power-up requests, reads CTRL/STAT
    and gets the result, both requests acknowledged, from RDBUFF. sigrok's
    STM32 JTAG decoder must name each instruction and read the IDCODE and
    every DPACC transaction both ways."""
    dp = {"ctrl": 0, "result": 0}

    def ctrl_stat():  # each power-up request acknowledged at once
        return dp["ctrl"] | ((dp["ctrl"] & 0x50000000) << 1)

    def dpacc(value):  # DATA[34:3], A[3:2] at [2:1], RnW at [0]
        rnw, a, data = value & 1, (value >> 1) & 3, value >> 3
        if rnw:
            dp["result"] = ctrl_stat() if a == 1 else 0  # RDBUFF reads 0 on a JTAG-DP
        elif a == 1:
            dp["ctrl"] = data & 0x50000000  # CSYSPWRUPREQ, CDBGPWRUPREQ

    cpu = JtagTap(4, 0b0001, 0b1110, {
        0b1110: (32, lambda: STM32_CPU_IDCODE, None),
        0b1010: (35, lambda: (dp["result"] << 3) | 0b010, dpacc)})  # ACK OK/FAULT
    boundary = JtagTap(5, 0b00001, 0b00001, {0b00001: (32, lambda: STM32_BS_IDCODE, None)})

    def play(j):
        j.reset()
        both = j.shift_dr(0, 64)  # each TAP's IDCODE, the Cortex-M3's first out
        captured = j.shift_ir(0b11111_1110, 9)  # boundary scan BYPASS, Cortex-M3 IDCODE
        idcode = j.shift_dr(0, 33)

        def access(a, rnw, data=0):
            # The decoder reads one DR scan after each IR scan, so DPACC is
            # selected again each time; the TAPs do not mind.
            j.shift_ir(0b11111_1010, 9)
            return j.shift_dr((data << 3) | (a << 1) | rnw, 36) & ((1 << 35) - 1)

        access(1, 0, 0x50000000)  # write CTRL/STAT
        access(1, 1)  # read CTRL/STAT
        return both, captured, idcode, access(3, 1)  # read RDBUFF: CTRL/STAT comes out

    (both, captured, idcode, ctrl), trace = await jtag_session(dut, [boundary, cpu], play)
    assert both == (STM32_BS_IDCODE << 32) | STM32_CPU_IDCODE, f"{both:#x}"
    assert captured == 0b00001_0001, f"IR capture {captured:#b}"
    assert idcode == STM32_CPU_IDCODE, f"IDCODE {idcode:#x}"
    assert ctrl == (0xF0000000 << 3) | 0b010, f"CTRL/STAT {ctrl >> 3:#x}, ACK {ctrl & 7:#b}"
    if sigrok.available():
        stack = JTAG_BUS + ",jtag_stm32"
        found = trace.decode(stack, "jtag_stm32")

        def dpacc_texts(new, previous):
            return ["IR (BS TAP): BYPASS", "IR (M3 TAP): DPACC", "IR: DPACC",
                    "New transaction: " + new, "Previous transaction result: " + previous]

        want = ["IR (BS TAP): BYPASS", "IR (M3 TAP): IDCODE", "IR: IDCODE", "Reserved",
                "Continuation code: 0x4", "Identity code: 0x3b", "Manufacturer: ARM Ltd.",
                "Part: JTAG-DP", "Version: JTAG-DP", "BYPASS (BS TAP)",
                "IDCODE: 0x3ba00477 (ARM Ltd.: JTAG-DP/JTAG-DP)"]
        want += dpacc_texts("DATA: 0x50000000, A: DP CTRL/STAT, RnW: Write request", "DATA: 0x0, ACK: OK/FAULT")
        want += dpacc_texts("DATA: 0x0, A: DP CTRL/STAT, RnW: Read request", "DATA: 0x0, ACK: OK/FAULT")
        want += dpacc_texts("DATA: 0x0, A: DP RDBUFF, RnW: Read request", "DATA: 0xf0000000, ACK: OK/FAULT")
        assert texts(found) == want, texts(found)
        # CSYSPWRUPACK, bit 31 of the data, read as 0 in the last scan.
        a, b = found[-1][:2]
        wrong = texts(jtag_tdo_bit(trace, a, b, 3 + 31, 0).decode(stack, "jtag_stm32"))
        assert wrong == want[:-1] + ["Previous transaction result: DATA: 0x70000000, ACK: OK/FAULT"], wrong


class MipsDebug:
    """The processor's side of a MIPS EJTAG port, from the EJTAG
    specification: the EJTAG Control register's fields, and a core that,
    when the probe requests a debug interrupt (EjtagBrk) with ProbEn and
    ProbTrap set, enters debug mode (DM) and fetches from the debug vector
    in the probe's memory, 0xFF200200, as a processor access (PrAcc, PRnW 0
    for a fetch, Psz a word) the probe serves: ADDRESS holds the address,
    DATA the word the probe puts there, and writing PrAcc 0 finishes it.
    DERET, fetched that way, leaves debug mode; anything else is followed
    by a fetch from the next word."""

    ROCC, PRACC, PROBEN, PROBTRAP, EJTAGBRK, DM = 1 << 31, 1 << 18, 1 << 15, 1 << 14, 1 << 12, 1 << 3
    DERET = 0x4200001F

    def __init__(self):
        self.rocc, self.proben, self.probtrap, self.dm, self.pracc = 1, 0, 0, 0, 0
        self.address, self.data, self.fetched = 0, 0, []

    def control(self):
        return ((self.rocc << 31) | ((2 << 29) if self.pracc else 0) | (self.pracc << 18)
                | (self.proben << 15) | (self.probtrap << 14) | (self.dm << 3))

    def set_control(self, v):
        if not v & self.ROCC:
            self.rocc = 0  # the probe has seen the reset
        self.proben, self.probtrap = int(bool(v & self.PROBEN)), int(bool(v & self.PROBTRAP))
        if self.pracc and not v & self.PRACC:
            self.fetched.append((self.address, self.data))
            if self.data == self.DERET:
                self.dm, self.pracc = 0, 0
            else:
                self.address += 4
        if v & self.EJTAGBRK and not self.dm and self.proben and self.probtrap:
            self.dm, self.pracc, self.address = 1, 1, 0xFF200200

    def set_data(self, v):
        self.data = v


EJTAG_IMPCODE = 0x41404000  # EJTAG 2.6, DINTsup, 8-bit ASIDs, NoDMA, MIPS32


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_jtag_ejtag(dut):
    """A MIPS core's EJTAG TAP on the JTAG controller (5-bit instructions),
    halted and let go as a probe does it: IMPCODE read; CONTROL written with
    ProbEn, ProbTrap and a debug interrupt request, then polled until the
    core is in debug mode with a fetch pending; the fetch's address read
    from ADDRESS; DERET put in DATA; CONTROL written with PrAcc 0 to finish
    the fetch, then polled again: the core has left debug mode. sigrok's
    EJTAG decoder must name each instruction and read the processor access:
    a fetch, its address and the word served."""
    core = MipsDebug()
    ejtag = JtagTap(5, 0b00001, 0x01, {
        0x01: (32, lambda: 0x00000001, None),  # IDCODE: only the low bit 1149.1 requires
        0x03: (32, lambda: EJTAG_IMPCODE, None),
        0x08: (32, lambda: core.address, None),
        0x09: (32, lambda: core.data, core.set_data),
        0x0A: (32, core.control, core.set_control)})
    m = MipsDebug

    def play(j):
        j.reset()
        captured = j.shift_ir(0x03, 5)  # IMPCODE
        impcode = j.shift_dr(0, 32)
        j.shift_ir(0x0A, 5)  # CONTROL
        first = j.shift_dr(m.PRACC | m.PROBEN | m.PROBTRAP | m.EJTAGBRK, 32)  # Rocc 0: seen
        halted = j.shift_dr(m.PRACC | m.PROBEN | m.PROBTRAP, 32)
        j.shift_ir(0x08, 5)  # ADDRESS
        address = j.shift_dr(0, 32)
        j.shift_ir(0x09, 5)  # DATA
        j.shift_dr(m.DERET, 32)
        j.shift_ir(0x0A, 5)  # CONTROL
        j.shift_dr(m.PROBEN | m.PROBTRAP, 32)  # PrAcc 0: the fetch is served
        after = j.shift_dr(m.PRACC | m.PROBEN | m.PROBTRAP, 32)
        return captured, impcode, first, halted, address, after

    (captured, impcode, first, halted, address, after), trace = await jtag_session(dut, [ejtag], play)
    assert captured == 0b00001, f"IR capture {captured:#b}"
    assert impcode == EJTAG_IMPCODE, f"IMPCODE {impcode:#x}"
    assert first == m.ROCC, f"CONTROL {first:#x}"
    assert halted == 0x4004C008, f"CONTROL {halted:#x}"  # Psz word, PrAcc, ProbEn, ProbTrap, DM
    assert address == 0xFF200200, f"ADDRESS {address:#x}"
    assert after == m.PROBEN | m.PROBTRAP, f"CONTROL {after:#x}"
    assert core.fetched == [(0xFF200200, m.DERET)], core.fetched
    if sigrok.available():
        # The instructions and the processor access, served. The decoder's
        # register and CONTROL field rows are not asserted: the JTAG decoder
        # reports Update-DR before that scan's bits, and jtag_ejtag labels
        # the scan before it (its last_data) with the register now
        # selected, so after each instruction change it names the previous
        # register's bits wrongly (IMPCODE's word shown as CONTROL fields).
        stack, rows = JTAG_BUS + ",jtag_ejtag", "jtag_ejtag=instruction:pracc"
        found = trace.decode(stack, rows)
        want = ["IMPCODE: Select Implementation register (0x03)",
                "CONTROL: Select EJTAG Control register (0x0A)", "ADDRESS: Select Address register (0x08)",
                "DATA: Select Data register (0x09)", "CONTROL: Select EJTAG Control register (0x0A)",
                "PrAcc: Load/Fetch, A: 0xFF200200, D: 0x4200001F"]
        assert texts(found) == want, texts(found)
        # Bit 9 of the address the core put in ADDRESS read as 0.
        a, b = next((a, b) for a, b, text in trace.decode(JTAG_BUS, "jtag=bitstring-tdo")
                    if text.startswith("DR TDO") and "(0xff200200)" in text)
        wrong = texts(jtag_tdo_bit(trace, a, b, 9, 0).decode(stack, rows))
        assert wrong == want[:-1] + ["PrAcc: Load/Fetch, A: 0xFF200000, D: 0x4200001F"], wrong


# --- Compact JTAG: the chip as an IEEE 1149.7 probe, two pins -------------------

CJTAG_IDCODE = 0x15A0E83D  # made up for this test; bit 0 is 1, as 1149.1 requires


class Tap7:
    """A TAP.7 on two pins, written from IEEE 1149.7's rules for escapes,
    online activation and the OScan1 format, with [tap] (a JtagTap, from
    1149.1) behind it. TMSC edges are counted while TCKC is high and acted
    on when it falls: eight or more reset the TAP.7 (and its TAP), six or
    seven select it, four or five deselect it. After a selection the next
    twelve bits on rising edges are the activation code, extension code and
    check packet; 0011 0001 0000 (first bit first) brings it online in
    OScan1. Online, each JTAG clock is three TCKC clocks: nTDI and TMS are
    taken as TCKC rises, and the target drives TDO from the falling edge
    that starts the third to the one that ends it. Any TMSC change in the
    sample TCKC rises, and one to three edges while it is high (no escape
    this target has), are errors."""

    def __init__(self, tap):
        self.tap = tap
        self.mode, self.code = "offline", []
        self.tckc, self.tmsc, self.edges = 0, 1, 0
        self.slot, self.ntdi, self.tms, self.drive, self.clocked = 0, 0, 0, None, False
        self.events, self.errors = [], []

    def _rise(self):
        if self.mode == "activating":
            self.code.append(self.tmsc)
            if len(self.code) == 12:
                if self.code == [0, 0, 1, 1, 0, 0, 0, 1, 0, 0, 0, 0]:
                    self.mode, self.slot = "online", 0
                    self.events.append("online in OScan1")
                else:
                    self.mode = "offline"
                    self.events.append(f"activation code {self.code} refused")
        elif self.mode == "online":
            if self.slot == 0:
                self.ntdi, self.slot = self.tmsc, 1
            elif self.slot == 1:
                self.tms, self.slot = self.tmsc, 2
            else:  # the probe has taken TDO: the JTAG clock rises
                self.tap.rise(self.tms, 1 - self.ntdi)
                self.clocked, self.slot = True, 0

    def _fall(self):
        e = self.edges
        if 1 <= e <= 3:
            self.errors.append(f"{e} TMSC edges while TCKC was high")
        elif e in (4, 5):
            self.mode = "offline"
            self.events.append("deselection escape")
        elif e in (6, 7):
            self.mode, self.code = "activating", []
            self.events.append("selection escape")
        elif e >= 8:
            self.mode = "offline"
            for _ in range(5):
                self.tap.rise(1, 0)
                self.tap.fall()
            self.events.append("reset escape")
        if e:
            self.slot = 0
        self.edges = 0
        self.drive = self.tap.tdo if self.mode == "online" and self.slot == 2 else None
        if self.clocked:
            self.tap.fall()
            self.clocked = False

    def step(self, tckc, tmsc):
        if tckc and not self.tckc:
            if tmsc != self.tmsc:
                self.errors.append("TMSC changed as TCKC rose")
            self.tmsc = tmsc
            self._rise()
        elif self.tckc and not tckc:
            self._fall()
        elif tckc and tmsc != self.tmsc:
            self.edges += 1
        self.tckc, self.tmsc = tckc, tmsc


async def tap7_wires(dut, tap7):
    """[tap7] on the cJTAG probe's pins: TCKC from pin 0; TMSC on pin 1,
    pulled up, low when the chip or the target drives it low. Looked at
    mid-cycle; the target answers a falling edge of TCKC at once, half a
    core clock after it."""
    while True:
        await FallingEdge(dut.clk)
        out, oe = int(dut.uio_out.value), int(dut.uio_oe.value)
        chip_low = (oe >> 1) & 1 and not (out >> 1) & 1
        tap7.step(out & oe & 1, 0 if chip_low or tap7.drive == 0 else 1)
        drive_pin(dut, 1, 0 if chip_low or tap7.drive == 0 else 1)


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_cjtag(dut):
    """Compact JTAG: the chip brings a TAP.7 online in OScan1 with escape
    sequences and the activation code, then reads its IDCODE, selects
    BYPASS and shifts through it, every JTAG clock three TCKC clocks on
    one data line. TCKC at about 2.3 MHz (13 ticks a JTAG clock at 10 MHz,
    CLKDIV 1). The TAP.7 is written here from IEEE 1149.7 with an 1149.1
    TAP behind it; sigrok's cJTAG decoder reads TCKC and TMSC and must
    follow the activation into OScan1 and read the same scans."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    tap7 = Tap7(JtagTap(4, 0b0101, 0b0001, {0b0001: (32, lambda: CJTAG_IDCODE, None)}))
    wires = cocotb.start_soon(tap7_wires(dut, tap7))
    trace = sigrok.Trace(dut, {"tckc": lambda: int(dut.uio_out.value) & int(dut.uio_oe.value) & 1,
                               "tmsc": lambda: (int(dut.uio_in.value) >> 1) & 1})
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        probe = link.CJtagController(chip, firmware("cjtag"))
        probe.activate()
        probe.reset()
        return (probe.shift_dr(0, 32), probe.shift_ir(0b1111, 4), probe.shift_dr(0b1011, 4))

    idcode, ir, bypass = await session()
    await ClockCycles(dut.clk, 20)
    trace.stop()
    wires.cancel()
    assert tap7.events == ["reset escape", "selection escape", "online in OScan1"], tap7.events
    assert tap7.errors == [], tap7.errors
    assert (idcode, ir, bypass) == (CJTAG_IDCODE, 0b0101, 0b0110), (hex(idcode), ir, bypass)
    if sigrok.extra_available():
        decoder = "cjtag:tckc=tckc:tmsc=tmsc"
        modes = ("FOUR_WIRE", "CJTAG_OAC", "CJTAG_EC", "CJTAG_CP", "OSCAN1")
        steps = lambda found: [t for i, t in enumerate(texts(found)) if t in modes
                               and t not in texts(found)[:i]]
        scans = lambda found: [t for t in texts(found) if re.match(r"(IR|DR) TD[IO]: ", t)]
        found = trace.decode(decoder, extra=True)
        assert steps(found) == list(modes), steps(found)
        want = ["DR TDI: %s (0x0), 32 bits" % ("0" * 32),
                "DR TDO: {0:032b} (0x{0:x}), 32 bits".format(CJTAG_IDCODE),
                "IR TDI: 1111 (0xf), 4 bits", "IR TDO: 0101 (0x5), 4 bits",
                "DR TDI: 1011 (0xb), 4 bits", "DR TDO: 0110 (0x6), 4 bits"]
        assert scans(found) == want, scans(found)
        # TMSC held high as the target sends IDCODE bit 1, a 0: the decoder
        # must read a different IDCODE.
        a, b = next((a, b) for a, b, text in found if text.startswith("DR TDO: 0001"))
        bits = [s for s, e, _ in trace.decode(decoder, "cjtag=bit-tdo", extra=True) if a <= s < b]
        wrong = scans(trace.forced("tmsc", bits[1] - 1, bits[1] + 1, 1).decode(decoder, extra=True))
        assert wrong[1] == "DR TDO: {0:032b} (0x{0:x}), 32 bits".format(CJTAG_IDCODE | 2), wrong


# --- SWD: the chip as an Arm Serial Wire Debug host ---------------------------

SWD_DPIDR = 0x2BA01477  # swd_dp.v's DPIDR
SWD_AP_IDR = 0x24770011


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_swd(dut):
    """The SWD clock engine with the board driver's framing, against an SWD
    target written from Arm's ADIv5 (test/swd_dp.v): no answer before the
    JTAG-to-SWD switch, then DPIDR, a power-up request acknowledged in
    CTRL/STAT, an AP's IDR through a posted read and RDBUFF, and an AP
    register written and read back."""
    await reset(dut)
    dut.dev_mode.value = 6
    trace = sigrok.Trace(dut, {"swclk": lambda: dut.swd_clk.value,
                               "swdio": lambda: dut.swdio.value})
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        swd = pe.SwdController(chip, firmware("swd"))
        try:
            swd.read_dp(swd.DPIDR)
            silent = False
        except pe.SwdError:
            silent = True  # still in JTAG mode: nobody answers
        dpidr = swd.connect()
        swd.write_dp(swd.CTRL_STAT, 0x50000000)  # CSYSPWRUPREQ, CDBGPWRUPREQ
        ctrl = swd.read_dp(swd.CTRL_STAT)
        swd.write_dp(swd.SELECT, 0x000000F0)  # AP 0, bank 0xF
        idr = swd.read_ap_now(0xC)
        swd.write_dp(swd.SELECT, 0x00000000)
        swd.write_ap(0x4, 0xDEADBEEF)
        posted = swd.read_ap(0x4)  # returns the previous AP read: the IDR
        tar = swd.read_dp(swd.RDBUFF)
        return silent, dpidr, ctrl, idr, posted, tar

    silent, dpidr, ctrl, idr, posted, tar = await session()
    trace.stop()
    if sigrok.available():
        # sigrok's SWD decoder on the whole session.
        seen = [text for _, _, text in trace.decode("swd")]
        assert seen == [
            "IDCODE", "NOREPLY", "LINERESET", "JTAG->SWD", "LINERESET",
            "IDCODE", "OK", f"0x{SWD_DPIDR:08x}",
            "W CTRL/STAT", "OK", "0x50000000", "R CTRL/STAT", "OK", "0xf0000000",
            "W SELECT", "OK", "0x000000f0", "R APc", "OK", "0x00000000",
            "RDBUFF", "OK", f"0x{SWD_AP_IDR:08x}",
            "W SELECT", "OK", "0x00000000", "W AP4", "OK", "0xdeadbeef",
            "R AP4", "OK", f"0x{SWD_AP_IDR:08x}", "RDBUFF", "OK", "0xdeadbeef"], seen
        # One bit of the first word written forced high: the decoder must
        # report different data and a parity error.
        start = next(a for a, _, text in trace.decode("swd") if text == "0x50000000")
        wrong = [text for _, _, text in
                 trace.forced("swdio", start, start + 60, 1).decode("swd")]
        assert "0x50000000" not in wrong and len(wrong) == len(seen) + 1, wrong
    assert silent, "the target answered before the JTAG-to-SWD switch"
    assert dpidr == SWD_DPIDR, f"DPIDR {dpidr:#x}"
    assert ctrl == 0xF0000000, f"CTRL/STAT {ctrl:#x}"  # both requests acknowledged
    assert idr == SWD_AP_IDR, f"AP IDR {idr:#x}"
    assert (posted, tar) == (SWD_AP_IDR, 0xDEADBEEF), f"posted {posted:#x}, RDBUFF {tar:#x}"
    assert int(dut.dp.parity_errors.value) == 0


# --- 1-Wire: a protocol added as firmware alone, on the finished chip ----------
#
# On the wire (tb.v, dev_mode 8) are three copies of Iztok Jeras's 1-Wire
# slave model (sockit_owm, LGPL), at the shortest, typical and longest
# timing the rules allow: each samples the host's bit 15, 30 or 60 us into a
# slot, holds a 0 that long, and answers a reset after that long. The model
# is bit level: it sends what dat_r says and reports what it read on dat_w.
# Above it, OneWireDevice is a DS18B20's ROM and function layers, written
# here from Maxim's data sheet, driven one slot at a time.

from cocotb.triggers import Timer  # noqa: E402
from cocotb.utils import get_sim_time  # noqa: E402

ONEWIRE_TS = (15, 30, 60)  # each slave model's time slot, us (tb.v)


class OneWireDevice:
    """A DS18B20 above the bit level: ROM commands (READ, MATCH, SKIP,
    SEARCH), then CONVERT T (reads 0 for three slots while busy) and READ
    SCRATCHPAD."""

    def __init__(self, serial, temp_raw):
        rom = [0x28] + [(serial >> (8 * i)) & 0xFF for i in range(6)]
        self.rom = bytes(rom + [pe.onewire_crc8(rom)])
        pad = [temp_raw & 0xFF, (temp_raw >> 8) & 0xFF, 0x4B, 0x46, 0x7F, 0xFF, 0x0C, 0x10]
        self.scratchpad = bytes(pad + [pe.onewire_crc8(pad)])
        self.mode = "idle"
        self.tx, self.rx, self.after = [], [], "idle"
        self.slots_seen = 0

    @staticmethod
    def bits(data):
        return [(b >> k) & 1 for b in data for k in range(8)]

    def reset(self):
        self.mode, self.rx, self.tx = "rom", [], []

    def send(self, data, after):
        self.mode, self.tx, self.after = "send", self.bits(data), after

    def to_send(self):
        if self.mode == "send":
            return self.tx[0]
        if self.mode == "search":
            b = self.rom_bits[self.i]
            return (b, 1 - b, 1)[self.phase]
        if self.mode == "busy":
            return 0 if self.busy else 1
        return 1

    def slot(self, seen):
        """After each slot, with the line as the slave model sampled it."""
        self.slots_seen += 1
        m = self.mode
        if m == "send":
            self.tx.pop(0)
            if not self.tx:
                self.mode = self.after
        elif m in ("rom", "match", "function"):
            self.rx.append(seen)
            if len(self.rx) == (64 if m == "match" else 8):
                v = sum(b << k for k, b in enumerate(self.rx))
                self.rx = []
                self.command(m, v)
        elif m == "search":
            if self.phase < 2:
                self.phase += 1
            elif seen != self.rom_bits[self.i]:
                self.mode = "idle"  # the host went the other way
            else:
                self.i, self.phase = self.i + 1, 0
                if self.i == 64:
                    self.mode = "function"
        elif m == "busy" and self.busy:
            self.busy -= 1

    def command(self, m, v):
        if m == "rom":
            if v == pe.OneWire.READ_ROM:
                self.send(self.rom, "function")
            elif v == pe.OneWire.SKIP_ROM:
                self.mode = "function"
            elif v == pe.OneWire.MATCH_ROM:
                self.mode = "match"
            elif v == pe.OneWire.SEARCH_ROM:
                self.mode, self.rom_bits, self.i, self.phase = "search", self.bits(self.rom), 0, 0
            else:
                self.mode = "idle"
        elif m == "match":
            self.mode = "function" if v == int.from_bytes(self.rom, "little") else "idle"
        elif v == pe.OneWire.CONVERT_T:
            self.mode, self.busy = "busy", 3
        elif v == pe.OneWire.READ_SCRATCHPAD:
            self.send(self.scratchpad, "idle")
        else:
            self.mode = "idle"


async def onewire_device(dut, k, dev, dat_r):
    """Feeds slave model k its next bit before each slot and hands what it
    read to [dev]. [dat_r] is shared by the three, so each write carries the
    others' bits."""
    line = dut.onewire
    while True:
        dat_r[0] = (dat_r[0] & ~(1 << k)) | (dev.to_send() << k)
        dut.onewire_dat_r.value = dat_r[0]
        await FallingEdge(line)
        t0 = get_sim_time("us")
        await Timer(ONEWIRE_TS[k] * 1000 + 500, "ns")  # past the model's sample point
        if not int(line.value):
            await RisingEdge(line)
        if get_sim_time("us") - t0 > 300:  # a reset pulse
            dev.reset()
            await Timer(330, "us")  # every device's presence pulse is over
            continue
        # The model's transfer task hands back what it read when it ends:
        # at its sample point, or when the line is released, if later.
        await Timer(100, "ns")
        dev.slot(int(str(dut.onewire_dat_w.value)[2 - k]))


def onewire_celsius(raw):
    return (raw - 0x10000 if raw & 0x8000 else raw) / 16


ONEWIRE_DEVICES = [  # serial number, raw temperature (1/16 degree)
    (0x00000000A5C1, 0x0191),  # 25.0625
    (0x00000000A5C3, 0xFF5E),  # -10.125
    (0x0000004213F0, 0x0550),  # 85.0
]


async def onewire_start(dut, enabled):
    """Puts the devices numbered in [enabled] on the wire, each running on
    the slave model of the same index."""
    dut.dev_mode.value = 8
    dut.onewire_ena.value = sum(1 << k for k in enabled)
    dat_r = [0b111]
    devs, tasks = {}, []
    for k in enabled:
        devs[k] = OneWireDevice(*ONEWIRE_DEVICES[k])
        tasks.append(cocotb.start_soon(onewire_device(dut, k, devs[k], dat_r)))
    await ClockCycles(dut.clk, 2)
    return devs, tasks


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_onewire_read_rom(dut):
    """Each device alone on the wire, at the shortest, typical and longest
    legal timing: the reset finds it, READ ROM returns its ROM code with a
    good CRC, and its temperature reads back. With none, no presence."""
    for k in range(3):
        await reset(dut)
        devs, tasks = await onewire_start(dut, [k])
        wire = sigrok.Trace(dut, {"owr": lambda: str(dut.onewire.value) != "0"})
        chip = pe.Chip(sim_port(dut))

        @bridge
        def session():
            ow = pe.OneWire(chip, firmware("onewire"))
            return ow.read_rom(), ow.ds18b20_temperature()

        rom, temp = await session()
        wire.stop()
        if sigrok.available() and k > 0:
            # sigrok's 1-Wire decoders on the wire itself, device and all:
            # the reset and presence, READ ROM and the code the device
            # sent, then the conversion and the nine-byte scratchpad read.
            # Not for the fastest device: it lets go of the wire 15 us into
            # a slot, which is where sigrok samples, and sigrok reads ones.
            # The chip samples sooner and reads it right (above).
            stack = "onewire_link:owr=owr,onewire_network"
            found = wire.decode(stack, "onewire_network")
            code = "ROM: 0x%016x" % int.from_bytes(devs[k].rom, "little")
            want = ["Reset/presence: true", "ROM command: 0x33 'Read ROM'", code, "Reset/presence: true",
                    "ROM command: 0xcc 'Skip ROM'", "Data: 0x44", "Reset/presence: true",
                    "ROM command: 0xcc 'Skip ROM'", "Data: 0xbe"]
            assert texts(found)[:len(want)] == want, texts(found)
            assert len(found) == len(want) + 9, texts(found)
            # The wire held low while the device sends its code: not that code.
            a, b = next((a, b) for a, b, text in found if text == code)
            assert code not in texts(wire.forced("owr", a, b, 0).decode(stack, "onewire_network"))
        for t in tasks:
            t.cancel()
        assert rom == devs[k].rom, f"device {k}: ROM {rom.hex()}"
        assert temp == onewire_celsius(ONEWIRE_DEVICES[k][1]), f"device {k}: {temp} C"
    await reset(dut)
    await onewire_start(dut, [])
    chip = pe.Chip(sim_port(dut))

    @bridge
    def empty():
        return pe.OneWire(chip, firmware("onewire")).reset()

    assert not await empty(), "presence with no device on the wire"


@cocotb.test(timeout_time=1500, timeout_unit="ms")
async def test_onewire_search(dut):
    """All three on one wire: SEARCH ROM finds every ROM code, and MATCH ROM
    reaches each device alone, reading its own temperature."""
    await reset(dut)
    devs, _ = await onewire_start(dut, [0, 1, 2])
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        ow = pe.OneWire(chip, firmware("onewire"))
        roms = ow.search()
        return roms, {rom: ow.ds18b20_temperature(rom) for rom in roms}

    roms, temps = await session()
    want = {devs[k].rom: onewire_celsius(ONEWIRE_DEVICES[k][1]) for k in devs}
    assert sorted(roms) == sorted(want), f"found {[r.hex() for r in roms]}"
    assert temps == want, f"temperatures {temps}"


# --- Devices on the 1-Wire controller: no new firmware --------------------------
#
# Other Maxim parts on the same wire and the same firmware: only the bytes
# the host writes change. Each part's function layer is written here from
# its data sheet, as a generator above OneWireDevice's ROM layer, and runs
# on the slave model with typical timing (the fastest lets go of the wire
# where sigrok samples; see test_onewire_read_rom). sigrok's decoder for the
# part, stacked on its 1-Wire link and network decoders, must read what
# the driver meant.

def onewire_crc16(data):
    """The 1-Wire CRC-16 (x^16 + x^15 + x^2 + 1, least significant bit
    first, starting from 0), as Maxim's data sheets give it. The parts send
    it inverted, low byte first."""
    crc = 0
    for b in data:
        for _ in range(8):
            mix = (crc ^ b) & 1
            crc >>= 1
            if mix:
                crc ^= 0xA001
            b >>= 1
    return crc


class OneWirePart(OneWireDevice):
    """A 1-Wire part with its own function commands, under the same ROM
    layer. After a ROM command selects it, [function] runs as a generator
    given the command byte: a bare yield returns the next byte the host
    writes, yielding bytes sends them, and yielding ("busy", n) reads 0 for
    n slots, then 1. When it returns the part sends 1s until a reset."""

    def __init__(self, family, serial):
        super().__init__(serial, 0)
        rom = [family] + [(serial >> (8 * i)) & 0xFF for i in range(6)]
        self.rom = bytes(rom + [pe.onewire_crc8(rom)])
        self.script = None

    def reset(self):
        super().reset()
        self.script = None

    def command(self, m, v):
        if m != "function":
            return super().command(m, v)
        if self.script is None:
            self.script = self.function(v)
            v = None
        self.run(v)

    def run(self, value):
        try:
            action = self.script.send(value)
        except StopIteration:
            self.mode = "idle"
            return
        if action is None:
            self.mode = "function"  # the next byte the host writes
        elif isinstance(action, tuple):
            self.mode, self.busy = "busy", action[1]
        else:
            self.send(action, "resume")

    def slot(self, seen):
        super().slot(seen)
        if self.mode == "resume":
            self.run(None)


class Ds2408(OneWirePart):
    """A DS2408 8-channel addressable switch (family 29h), from its data
    sheet: Read PIO Registers (F0h) sends the registers from the target
    address through 008Fh, then the inverted CRC-16 of the command, the
    address and those bytes; Channel-Access Write (5Ah) takes a byte and its
    inverse, sets the output latch (0 turns a channel's transistor on) and
    answers AAh and the pins as they now read, or, if the inverse is wrong,
    changes nothing and sends FFh. [outside] is what pulls on the pins from
    outside the part (0 is a pin held low)."""

    def __init__(self, serial, outside=0xFF):
        super().__init__(0x29, serial)
        self.outside, self.latch, self.activity = outside, 0xFF, 0x00
        self.control = 0x88  # VCCP: powered from VCC; PORL: a power-on reset happened

    def pins(self):
        return self.latch & self.outside

    def function(self, command):
        if command == 0xF0:  # Read PIO Registers
            ta1 = yield
            ta2 = yield
            start = ta1 | (ta2 << 8)
            if not 0x88 <= start <= 0x8F:
                return
            registers = [self.pins(), self.latch, self.activity, 0x00, 0x00, self.control, 0xFF, 0xFF]
            data = bytes(registers[start - 0x88:])
            crc = onewire_crc16(bytes([command, ta1, ta2]) + data) ^ 0xFFFF
            yield data + bytes([crc & 0xFF, crc >> 8])
        elif command == 0x5A:  # Channel-Access Write
            while True:
                value = yield
                inverse = yield
                if inverse != value ^ 0xFF:
                    return
                was = self.pins()
                self.latch = value
                self.activity |= was ^ self.pins()
                yield bytes([0xAA, self.pins()])


class Ds2432(OneWirePart):
    """A DS2432 1-Wire EEPROM (family 33h), its scratchpad from the data
    sheet: Write Scratchpad (0Fh) takes a target address, whose low three
    bits it clears, and eight bytes, then sends the inverted CRC-16 of the
    command, the address as sent and the data; Read Scratchpad (AAh) sends
    the address, the E/S byte, the eight bytes and the inverted CRC-16 of
    all of it with the command. E/S after a full write is 5Fh: bits 6, 4,
    3 and the ending offset always read 1, AA (copied) and PF (partial)
    are 0. Copying to the EEPROM takes the SHA-1 engine, not modelled."""

    def __init__(self, serial):
        super().__init__(0x33, serial)
        self.pad, self.target, self.es = bytearray(8), 0, 0x5F | 0x20  # PF: not yet written

    def function(self, command):
        if command == 0x0F:  # Write Scratchpad
            ta1 = yield
            ta2 = yield
            self.target = (ta1 | (ta2 << 8)) & ~7
            data = bytearray()
            while len(data) < 8:
                data.append((yield))
            self.pad, self.es = data, 0x5F
            crc = onewire_crc16(bytes([command, ta1, ta2]) + data) ^ 0xFFFF
            yield bytes([crc & 0xFF, crc >> 8])
        elif command == 0xAA:  # Read Scratchpad
            sent = bytes([self.target & 0xFF, self.target >> 8, self.es]) + self.pad
            crc = onewire_crc16(bytes([command]) + sent) ^ 0xFFFF
            yield sent + bytes([crc & 0xFF, crc >> 8])


class Ds28ea00(OneWirePart):
    """A DS28EA00 thermometer (family 42h), from its data sheet: Convert T
    (44h), during which a powered part reads 0 in every slot and then 1,
    here for 12 slots rather than up to 750 ms; Read Scratchpad (BEh), nine
    bytes: the temperature, TH, TL, the configuration (7Fh, 12 bits), the
    reserved FFh, 0Ch and 10h, and the CRC8 of the eight."""

    def __init__(self, serial, temp_raw):
        super().__init__(0x42, serial)
        pad = [temp_raw & 0xFF, temp_raw >> 8, 0x4B, 0x46, 0x7F, 0xFF, 0x0C, 0x10]
        self.scratchpad = bytes(pad + [pe.onewire_crc8(pad)])

    def function(self, command):
        if command == 0x44:  # Convert T
            yield ("busy", 12)
        elif command == 0xBE:  # Read Scratchpad
            yield self.scratchpad


async def onewire_part(dut, part, k=1):
    """[part] alone on the wire, on slave model k. Returns the recording
    of the wire and the task running the part."""
    await reset(dut)
    dut.dev_mode.value = 8
    dut.onewire_ena.value = 1 << k
    task = cocotb.start_soon(onewire_device(dut, k, part, [0b111]))
    await ClockCycles(dut.clk, 2)
    return sigrok.Trace(dut, {"owr": lambda: str(dut.onewire.value) != "0"}), task


ONEWIRE_STACK = "onewire_link:owr=owr,onewire_network"


def onewire_one_bit_low(trace, a, b):
    """The recording with one bit between samples a and b turned from 1 to
    0: the wire held low for 30 us from the first slot sigrok's link
    decoder read as 1 there, as a device sending 0 would hold it."""
    bits = trace.decode("onewire_link:owr=owr", "onewire_link=bit")
    s = next(s for s, e, text in bits if a <= s and e <= b and text == "Bit: 1")
    return trace.forced("owr", s, s + 300, 0)


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_ds2408_switch(dut):
    """A DS2408 8-channel switch on the 1-Wire controller, the only device
    on the wire: READ ROM, then Read PIO Registers from 0088h with its
    CRC-16 checked; then SKIP ROM and a Channel-Access Write turning four
    channels on, confirmed with AAh and the pins read back. sigrok's DS2408
    decoder must name both commands, the address, every register byte and
    the write's inverse, and the confirmation."""
    part = Ds2408(0x0000000A2408, outside=0xFE)  # something outside holds P0 low
    trace, task = await onewire_part(dut, part)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        ow = pe.OneWire(chip, firmware("onewire"))
        rom = ow.read_rom()
        ow.write([0xF0, 0x88, 0x00])  # Read PIO Registers from 0088h
        registers = ow.read(10)
        ow.select()  # SKIP ROM: the only device
        ow.write([0x5A, 0x0F, 0xF0])  # Channel-Access Write: P7 to P4 on
        return rom, registers, ow.read(2)

    rom, registers, answer = await session()
    trace.stop()
    task.cancel()
    assert rom == part.rom, rom.hex()
    assert registers[:8] == bytes([0xFE, 0xFF, 0x00, 0x00, 0x00, 0x88, 0xFF, 0xFF]), registers.hex()
    assert onewire_crc16(bytes([0xF0, 0x88, 0x00]) + registers) == 0xB001, registers.hex()
    assert answer == bytes([0xAA, 0x0E]), answer.hex()
    assert (part.latch, part.activity) == (0x0F, 0xF0)
    if sigrok.available():
        stack = ONEWIRE_STACK + ",ds2408"
        found = trace.decode(stack, "ds2408")
        code = "ROM: 0x%016x (family code 0x29)" % int.from_bytes(rom, "little")
        want = ["Reset/presence: true", code, "Read PIO Registers (0xf0)", "Target address: 0x0088"]
        want += ["Data: 0x%02x" % b for b in registers]
        want += ["Reset/presence: true", "Channel Access Write (0x5a)",
                 "Data: 0x0f (bit-inversion correct: 0xf0)", "Success"]
        assert texts(found) == want, texts(found)
        # One bit of the confirmation read as 0: not AAh, so no success.
        a, b = next((a, b) for a, b, text in found if text == "Success")
        wrong = texts(onewire_one_bit_low(trace, a, b).decode(stack, "ds2408"))
        assert wrong == want[:-1], wrong


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_ds2432_eeprom(dut):
    """A DS2432 1-Wire EEPROM on the 1-Wire controller: READ ROM, then the
    first half of every write, Write Scratchpad with eight bytes and the
    CRC-16 the part sends back; then SKIP ROM and Read Scratchpad to check
    them. sigrok's DS243x decoder must know the part from its family code,
    read both commands, the address, the bytes and the E/S byte, and find
    both CRCs good."""
    part = Ds2432(0x0000000B2432)
    trace, task = await onewire_part(dut, part)
    chip = pe.Chip(sim_port(dut))
    data = [0xDE, 0xAD, 0xBE, 0xEF, 0x01, 0x23, 0x45, 0x67]

    @bridge
    def session():
        ow = pe.OneWire(chip, firmware("onewire"))
        rom = ow.read_rom()
        ow.write([0x0F, 0x00, 0x00] + data)  # Write Scratchpad at 0000h
        written = ow.read(2)
        ow.select()  # SKIP ROM: the only device
        ow.write([0xAA])  # Read Scratchpad
        return rom, written, ow.read(13)

    rom, written, pad = await session()
    trace.stop()
    task.cancel()
    assert rom == part.rom, rom.hex()
    assert onewire_crc16(bytes([0x0F, 0x00, 0x00] + data) + written) == 0xB001, written.hex()
    assert pad[:11] == bytes([0x00, 0x00, 0x5F] + data), pad.hex()
    assert onewire_crc16(bytes([0xAA]) + pad) == 0xB001, pad.hex()
    if sigrok.available():
        stack = ONEWIRE_STACK + ",ds243x"
        found = trace.decode(stack, "ds243x")
        bytes_ = "Data: " + ",".join("0x%02x" % b for b in data)
        want = ["Reset/presence: true",
                "ROM: 0x%016x (family code is 0x33, DS2432 detected)" % int.from_bytes(rom, "little"),
                "Function command: Write scratchpad (0x0f)", "Target address: 0x0000", bytes_, "CRC: ok",
                "Reset/presence: true", "Function command: Read scratchpad (0xaa)",
                "Target address: 0x0000", "Data status (E/S): 0x5f", bytes_, "CRC: ok"]
        assert texts(found) == want, texts(found)
        # One bit of the CRC the part sent after the scratchpad read as 0.
        a, b = [(a, b) for a, b, text in found if text == "CRC: ok"][1]
        wrong = texts(onewire_one_bit_low(trace, a, b).decode(stack, "ds243x"))
        assert wrong == want[:-1] + ["CRC: error"], wrong


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_ds28ea00_thermometer(dut):
    """A DS28EA00 thermometer on the 1-Wire controller: READ ROM and Convert
    T, the conversion polled a byte at a time until it reads other than 0;
    then MATCH ROM and Read Scratchpad, its CRC8 checked and 25.0625 degrees
    read out of it. sigrok's DS28EA00 decoder must name both commands, the
    polls and every scratchpad byte."""
    part = Ds28ea00(0x0000000C28EA, 0x0191)  # 25.0625 degrees
    trace, task = await onewire_part(dut, part)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        ow = pe.OneWire(chip, firmware("onewire"))
        rom = ow.read_rom()
        ow.write([0x44])  # Convert T
        polls = [ow.read(1)[0]]
        while not polls[-1] and len(polls) < 4:
            polls.append(ow.read(1)[0])
        ow.select(rom)
        ow.write([0xBE])  # Read Scratchpad
        return rom, polls, ow.read(9)

    rom, polls, pad = await session()
    trace.stop()
    task.cancel()
    assert rom == part.rom, rom.hex()
    assert polls == [0x00, 0xF0], polls  # 12 slots of 0, then 1s
    assert pe.onewire_crc8(pad) == 0, pad.hex()
    assert onewire_celsius(pad[0] | (pad[1] << 8)) == 25.0625, pad.hex()
    if sigrok.available():
        stack = ONEWIRE_STACK + ",ds28ea00"
        found = trace.decode(stack, "ds28ea00")
        code = "ROM: 0x%016x" % int.from_bytes(rom, "little")
        want = ["Reset/presence: true", code, "Function command: 0x44 'Convert temperature'",
                "Temperature conversion status: 0x00", "Temperature conversion status: 0xf0",
                "Reset/presence: true", code, "Function command: 0xbe 'Read scratchpad'"]
        want += ["Scratchpad data: 0x%02x" % b for b in pad]
        assert texts(found) == want, texts(found)
        # One bit of the temperature's low byte read as 0: 0x90, not 0x91.
        a, b = next((a, b) for a, b, text in found if text == "Scratchpad data: 0x91")
        wrong = texts(onewire_one_bit_low(trace, a, b).decode(stack, "ds28ea00"))
        assert wrong == want[:8] + ["Scratchpad data: 0x90"] + want[9:], wrong


# --- Planted driver bugs: each must make its test fail ------------------------
#
# Each bug is planted by replacing one driver method for the length of one
# scenario, then restored. The scenarios are the checks above, cut down to
# what can fail without hanging: every call clocks a fixed number of bits,
# so a broken driver gets wrong data or an SwdError, never a wait for
# something that will not come.

def _pin_modes_one_bit_per_pin(self, modes):
    v = 0
    for pin, mode in modes.items():
        v |= mode << pin  # the bug: one bit per pin instead of two
    self.write(pe.PIN_MODES, v)


def _make_scan_swapped(original):
    def scan(self, tms, tdi):
        return original(self, tdi, tms)  # the bug: TMS and TDI swapped
    return scan


def _make_request_bad_parity(original):
    def _request(apndp, rnw, addr):
        req = original(apndp, rnw, addr)
        req[5] ^= 1  # the bug: request parity inverted
        return req
    return staticmethod(_request)


def _transfer_no_write_turnaround(self, apndp, rnw, addr, value=0):
    req = self._request(apndp, rnw, addr)
    if rnw:
        bits = req + [1] + [1] * 3 + [1] * 33 + [1] + [0, 0]
    else:  # the bug: no turnaround between the ACK and the write data
        data = [(value >> i) & 1 for i in range(32)]
        bits = req + [1] + [1] * 3 + data + [sum(data) & 1] + [0, 0]
    s = self.clock(bits)
    ack = s[9] | (s[10] << 1) | (s[11] << 2)
    if ack != 0b001:
        raise pe.SwdError("ACK %s" % format(ack, "03b"))
    if not rnw:
        return None
    v = sum(s[12 + i] << i for i in range(32))
    if (sum(s[12:44]) & 1) != s[44]:
        raise pe.SwdError("read data parity error")
    return v


async def _flash_read_ok(dut):
    address, data = 0x000200, [0xC4, 0x5E, 0x91]
    for k, b in enumerate(data):
        dut.flash.memory[address + k].value = b
    dut.dev_mode.value = 2
    chip = pe.Chip(sim_port(dut))

    @bridge
    def read_flash():
        spi = pe.SpiController(chip, firmware("spi_fast"))
        spi.transfer([0xAB])
        return spi.transfer([0x03, 0x00, 0x02, 0x00, 0, 0, 0])[4:]

    return await read_flash() == data


async def _jtag_idcode_ok(dut):
    dut.dev_mode.value = 5
    chip = pe.Chip(sim_port(dut))

    @bridge
    def idcode():
        j = pe.JtagController(chip, firmware("jtag"))
        j.reset()
        return j.shift_dr(0, 32)

    return await idcode() == JTAG_IDCODE


async def _swd_power_up_ok(dut):
    dut.dev_mode.value = 6
    chip = pe.Chip(sim_port(dut))
    errors_before = int(dut.dp.parity_errors.value)  # the target is never reset

    @bridge
    def session():
        swd = pe.SwdController(chip, firmware("swd"))
        try:
            dpidr = swd.connect()
            swd.write_dp(swd.CTRL_STAT, 0x50000000)
            return dpidr, swd.read_dp(swd.CTRL_STAT)
        except pe.SwdError:
            return None

    got = await session()
    return (got == (SWD_DPIDR, 0xF0000000)
            and int(dut.dp.parity_errors.value) == errors_before)


def _onewire_write_msb_first(self, data):
    bits = []
    for b in data:
        for k in range(7, -1, -1):  # the bug: most significant bit first
            bits.append((b >> k) & 1)
    self.slots(bits)


def _onewire_search_never_revisits(self):
    roms, rom = [], [0] * 64
    if not self.reset():
        return roms
    self.write([self.SEARCH_ROM])
    for i in range(64):
        bit, cmp = self.slots([1, 1])
        d = bit if bit != cmp else 0  # the bug: one pass, always the 0 branch
        rom[i] = d
        self.slots([d])
    return [bytes([sum(rom[8 * j + k] << k for k in range(8)) for j in range(8)])]


async def _onewire_read_rom_ok(dut):
    devs, tasks = await onewire_start(dut, [1])
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        try:
            return pe.OneWire(chip, firmware("onewire")).read_rom()
        except pe.OneWireError:
            return None

    got = await session()
    for t in tasks:
        t.cancel()
    return got == devs[1].rom


async def _onewire_search_two_ok(dut):
    devs, tasks = await onewire_start(dut, [0, 1])
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        try:
            return pe.OneWire(chip, firmware("onewire")).search()
        except pe.OneWireError:
            return None

    got = await session()
    for t in tasks:
        t.cancel()
    return got is not None and sorted(got) == sorted(d.rom for d in devs.values())


# --- PS/2: the chip as host, a keyboard written from the protocol's rules ----
#
# DATA and CLK are P0 and P1, open-drain, on the same testbench wiring as I2C
# (dev_mode 1: i2c_sda_dev and i2c_scl_dev are the device's drives). The
# keyboard makes every clock, 40 us a phase, starts a frame only on an idle
# bus, gives it up and sends it again if the host holds CLK low before the
# 11th clock, and takes a host byte after 100 us of CLK low followed by DATA
# low. Its command layer is a keyboard's: 0xFF reset (ACK, then 0xAA), 0xF2
# identify (ACK, 0xAB, 0x83), 0xED set LEDs (ACK, then ACK for the argument);
# a byte with bad parity or no stop bit gets 0xFE, resend.


class Ps2Keyboard:
    def __init__(self):
        self.queue, self.got, self.aborted, self.leds = [], [], 0, None
        self._want_leds = False

    def command(self, byte, ok):
        if not ok:
            self.queue.append(0xFE)
        elif self._want_leds:
            self.leds, self._want_leds = byte, False
            self.queue.append(0xFA)
        elif byte == 0xFF:
            self.queue += [0xFA, 0xAA]
        elif byte == 0xF2:
            self.queue += [0xFA, 0xAB, 0x83]
        elif byte == 0xED:
            self._want_leds = True
            self.queue.append(0xFA)
        else:
            self.queue.append(0xFA)


async def ps2_keyboard(dut, kb):
    dut.dev_mode.value = 1
    dut.i2c_sda_dev.value = 1
    dut.i2c_scl_dev.value = 1
    data, clk = dut.i2c_sda_dev, dut.i2c_scl_dev

    def lines():
        return int(dut.i2c_sda.value), int(dut.i2c_scl.value)

    async def released(us):
        """Waits with CLK released; False if the host pulls it low."""
        for _ in range(us):
            await Timer(1, "us")
            if not lines()[1]:
                return False
        return True

    async def send(byte):
        parity = 1 - bin(byte).count("1") % 2
        bits = [0] + [(byte >> k) & 1 for k in range(8)] + [parity, 1]
        for n, b in enumerate(bits):
            data.value = b
            if not await released(15):
                data.value = 1
                return False
            clk.value = 0
            await Timer(40, "us")
            clk.value = 1
            if n < 10 and not await released(25):
                data.value = 1
                return False
        return True

    async def receive():
        await Timer(500, "us")
        bits = []
        for _ in range(10):
            clk.value = 0
            await Timer(40, "us")
            bits.append(lines()[0])
            clk.value = 1
            await Timer(40, "us")
        data.value = 0  # the ACK
        await Timer(15, "us")
        clk.value = 0
        await Timer(40, "us")
        clk.value = 1
        data.value = 1
        byte = sum(b << k for k, b in enumerate(bits[:8]))
        kb.got.append(byte)
        kb.command(byte, (bin(byte).count("1") + bits[8]) % 2 == 1 and bits[9] == 1)

    clk_low = idle = 0
    while True:
        await Timer(1, "us")
        d, c = lines()
        inhibited = clk_low >= 100
        clk_low = 0 if c else clk_low + 1
        idle = idle + 1 if (c and d) else 0
        if inhibited and c and not d:
            await receive()
            clk_low = idle = 0
        elif idle >= 50 and kb.queue:
            if await send(kb.queue[0]):
                kb.queue.pop(0)
            else:
                kb.aborted += 1
            idle = 0


def _ps2_session(chip, kb):
    """Reset, identify, set the LEDs, then a key pressed and released."""
    ps2 = pe.Ps2(chip, firmware("ps2"))

    def expect(n):
        out = []
        while len(out) < n:
            b = ps2.read()
            if b is not None:
                out.append(b)
        return out

    ps2.write(0xFF)
    log = [expect(2)]
    ps2.write(0xF2)
    log.append(expect(3))
    ps2.write(0xED)
    log.append(expect(1))
    ps2.write(0x05)
    log.append(expect(1))
    kb.queue += [0x1C, 0xF0, 0x1C]  # A down, A up (scan code set 2)
    log.append(expect(3))
    return log


PS2_EXPECTED = [[0xFA, 0xAA], [0xFA, 0xAB, 0x83], [0xFA], [0xFA], [0x1C, 0xF0, 0x1C]]


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_ps2_keyboard(dut):
    """The driver resets and identifies a keyboard, sets its LEDs and reads a
    key press and release; the keyboard got each command intact. Then, with
    no keyboard, a write reports that nothing clocked."""
    await reset(dut)
    kb = Ps2Keyboard()
    task = cocotb.start_soon(ps2_keyboard(dut, kb))
    trace = sigrok.Trace(dut, {"clk": lambda: dut.i2c_scl.value,
                               "data": lambda: dut.i2c_sda.value})
    chip = pe.Chip(sim_port(dut))
    log = await bridge(lambda: _ps2_session(chip, kb))()
    task.cancel()
    trace.stop()
    if sigrok.available():
        # sigrok's PS/2 decoder on every frame, both ways.
        assert sigrok.ps2_frames(trace) == [
            ("host", 0xFF), ("device", 0xFA), ("device", 0xAA),
            ("host", 0xF2), ("device", 0xFA), ("device", 0xAB), ("device", 0x83),
            ("host", 0xED), ("device", 0xFA), ("host", 0x05), ("device", 0xFA),
            ("device", 0x1C), ("device", 0xF0), ("device", 0x1C)]
        # The keyboard's first reply, 0xFA, with its first data bit (a 0)
        # forced to 1: the decoder must report a parity error.
        low = trace.low_pulses("clk")
        try:
            sigrok.ps2_frames(trace.forced("data", low[12][1], low[13][1], 1))
            caught = False
        except AssertionError:
            caught = True
        assert caught, "sigrok's PS/2 decoder accepted a frame with a flipped bit"
    assert log == PS2_EXPECTED, [[hex(b) for b in group] for group in log]
    assert kb.got == [0xFF, 0xF2, 0xED, 0x05] and kb.leds == 0x05, (kb.got, kb.leds)

    await reset(dut)
    dut.dev_mode.value = 1
    dut.i2c_sda_dev.value = 1
    dut.i2c_scl_dev.value = 1
    chip = pe.Chip(sim_port(dut))

    @bridge
    def alone():
        try:
            pe.Ps2(chip, firmware("ps2")).write(0xFF)
        except pe.Ps2Error as e:
            return str(e)

    assert "never clocked" in (await alone() or ""), "no error with no keyboard"


def _ps2_even_parity(byte):
    return bin(byte & 0xFF).count("1") % 2


async def _ps2_identify_ok(dut):
    kb = Ps2Keyboard()
    task = cocotb.start_soon(ps2_keyboard(dut, kb))
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        try:
            ps2 = pe.Ps2(chip, firmware("ps2"))
            ps2.write(0xF2)
            out = []
            while len(out) < 3:
                b = ps2.read()
                if b is not None:
                    out.append(b)
                    if b == 0xFE:
                        break
            return out
        except pe.Ps2Error:
            return None

    got = await session()
    task.cancel()
    return got == [0xFA, 0xAB, 0x83]


# --- CAN: the chip as a node, and another node -----------------------------
#
# dev_mode 9: RXD (P0) is the wired-AND of the chip's TXD (P1) and can_dev,
# the node's drive. The node is written from ISO 11898-1's rules: it hard-
# synchronises on a start of frame, resynchronises on later falling edges,
# samples at 70%, removes stuff bits as they come, checks the CRC, drives
# the ACK slot of a good frame, and can send a frame of its own. Its clock
# is 1% slow. It is the only other thing on the bus, so an acknowledgement
# of one of its frames is the chip's. Its frames' bits are checked against
# the ones the OCaml suite prints for the same frame (sim/test_can.ml).

CAN_BIT = 160  # core clocks: 62.5 kbit/s at 10 MHz
CAN_NODE_BIT = 162
CAN_VECTOR = "01010101010100000110000010000111110111001000010110001111"


def can_crc15(bits):
    crc = 0
    for b in bits:
        top = (crc >> 14) & 1
        crc = (crc << 1) & 0x7FFF
        if top ^ b:
            crc ^= 0x4599
    return crc


def can_frame_bits(ident, data, crc_error=0):
    """A data frame on the wire (1 = recessive), from its start-of-frame
    bit to its ACK delimiter: what the node sends. Written here, apart
    from the chip's stuffing and CRC, which are firmware. [crc_error] is
    XORed into the CRC."""
    body = [0] + [(ident >> (10 - k)) & 1 for k in range(11)] + [0, 0, 0]
    body += [(len(data) >> (3 - k)) & 1 for k in range(4)]
    for byte in data:
        body += [(byte >> (7 - k)) & 1 for k in range(8)]
    crc = can_crc15(body) ^ crc_error
    body += [(crc >> (14 - k)) & 1 for k in range(15)]
    out, last, run = [], -1, 0
    for b in body:
        run = run + 1 if b == last else 1
        last = b
        out.append(b)
        if run == 5:
            last, run = 1 - b, 1
            out.append(last)
    return out + [1, 1, 1]


class CanNode:
    def __init__(self):
        self.got, self.to_send, self.sent, self.acked = [], [], 0, 0
        self.phase, self.prev, self.idle = -1, 1, 0
        self.drive = 1

    def _start(self, sending):
        self.phase, self.raw, self.bits = 0, [], []
        self.run, self.last, self.state, self.ones = 0, -1, "frame", 0
        self.sending = list(sending)
        self.drive = self.sending[0] if self.sending else 1

    def _sample(self, b):
        self.ones = self.ones + 1 if b else 0
        if self.state == "frame":
            if self.run == 5:
                self.state = "frame" if b != self.last else "bad"
                self.last, self.run = b, 1
                return
            self.run = self.run + 1 if b == self.last else 1
            self.last = b
            self.bits.append(b)
            if len(self.bits) >= 19:
                n = int("".join(map(str, self.bits[15:19])), 2)
                if n > 8:
                    self.state = "bad"
                elif len(self.bits) == 34 + 8 * n:
                    body, crc = self.bits[:19 + 8 * n], self.bits[19 + 8 * n:]
                    ok = int("".join(map(str, crc)), 2) == can_crc15(body)
                    self.state = "delim" if ok else "bad"
                    if ok and not self.sending:
                        ident = int("".join(map(str, body[1:12])), 2)
                        data = [int("".join(map(str, body[19 + 8 * k:27 + 8 * k])), 2)
                                for k in range(n)]
                        self.got.append((ident, data))
        elif self.state == "delim":
            if self.run == 5 and b != self.last:
                self.run = 0  # the stuff bit after the CRC
            else:
                self.state = "ack" if b else "bad"
        elif self.state == "ack":
            self.state = "done"

    def tick(self, bus):
        fell = self.prev and not bus
        self.prev = bus
        if self.phase < 0:
            self.idle = self.idle + 1 if bus else 0
            if fell:
                self._start([])
            elif self.idle >= 11 * CAN_NODE_BIT and self.to_send:
                self._start(self.to_send[0])
            return
        if fell and self.drive:
            # Resynchronise on an edge it did not cause: late in a bit, the
            # next bit is starting; early in one, this one has just begun.
            if self.phase > CAN_NODE_BIT // 2:
                self.phase = CAN_NODE_BIT - 1
            elif self.phase <= CAN_NODE_BIT // 4:
                self.phase = 0
        self.phase += 1
        if self.phase == CAN_NODE_BIT * 7 // 10:
            if len(self.sending) == 2 and not bus:
                self.acked += 1  # the ACK slot of a frame it is sending
            self._sample(bus)
        if self.phase >= CAN_NODE_BIT:
            self.phase = 0
            if self.sending:
                self.sending.pop(0)
                if self.sending:
                    self.drive = self.sending[0]
                else:
                    self.drive, self.sent = 1, self.sent + 1
                    self.to_send.pop(0)
            else:
                self.drive = 0 if self.state == "ack" else 1
            if self.ones >= 8 and not self.sending:
                self.phase, self.idle = -1, 0


async def can_node(dut, node):
    dut.dev_mode.value = 9
    dut.can_dev.value = 1
    while True:
        await RisingEdge(dut.clk)
        node.tick(int(dut.can_bus.value))
        dut.can_dev.value = node.drive


def _can_session(chip, node, stop_trace):
    can = pe.Can(chip, firmware("can"), bitrate=62_500)
    acked = can.send(0x123, [1, 2, 3])
    node.to_send.append(can_frame_bits(0x321, [0xAA, 0x55, 0x00, 0xFF]))
    got = []
    while len(got) < 1:
        f = can.receive()
        if f is not None:
            got.append(f)
    while node.sent < 1 or node.phase >= 0:
        chip.status()
    stop_trace()
    # A frame with a wrong CRC, then a good one: only the second comes out.
    node.to_send.append(can_frame_bits(0x0F0, [0xDE, 0xAD], crc_error=0x0100))
    node.to_send.append(can_frame_bits(0x0F1, [0xBE, 0xEF, 0x00, 0xFF, 0x00, 0xFF, 0x55, 0xAA]))
    while len(got) < 2:
        f = can.receive()
        if f is not None:
            got.append(f)
    return acked, got


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_can(dut):
    """The chip as a CAN node. The driver sends a frame that the other
    node receives and acknowledges. The other node sends one: the chip
    acknowledges it and hands it over. A frame with a wrong CRC it neither
    acknowledges nor hands over. With no other node, its own frame goes
    unacknowledged, and it does not receive it itself."""
    assert "".join(map(str, can_frame_bits(0x555, [0x00, 0xFF]))) == CAN_VECTOR
    await reset(dut)
    node = CanNode()
    task = cocotb.start_soon(can_node(dut, node))
    trace = sigrok.Trace(dut, {"rxd": lambda: dut.can_bus.value})
    chip = pe.Chip(sim_port(dut))
    acked, got = await bridge(lambda: _can_session(chip, node, trace.stop))()
    task.cancel()
    if sigrok.available():
        # sigrok's CAN decoder on the bus: the chip's frame, acknowledged by
        # the node, then the node's, acknowledged by the chip.
        def frames(t):
            found = t.decode("can:can_rx=rxd:nominal_bitrate=62500", "can=fields:warnings")
            return found, [text for _, _, text in found]

        found, seen = frames(trace)
        assert sigrok.can_frames(seen) == [
            (0x123, [1, 2, 3], sigrok.can_crc15(0x123, [1, 2, 3]), "ACK"),
            (0x321, [0xAA, 0x55, 0x00, 0xFF],
             sigrok.can_crc15(0x321, [0xAA, 0x55, 0x00, 0xFF]), "ACK"),
        ], seen
        # One bit of the first data byte forced recessive: the decoder must
        # no longer report the frame as sent.
        start = next(a for a, _, text in found if text.startswith("Data byte 0"))
        try:
            wrong = sigrok.can_frames(frames(trace.forced("rxd", start, start + 160, 1))[1])
        except (AssertionError, KeyError):
            wrong = None
        assert wrong is None or wrong[0][:3] != (0x123, [1, 2, 3], sigrok.can_crc15(0x123, [1, 2, 3]))
    assert acked and node.got == [(0x123, [1, 2, 3])], (acked, node.got)
    assert got == [(0x321, [0xAA, 0x55, 0x00, 0xFF], False),
                   (0x0F1, [0xBE, 0xEF, 0x00, 0xFF, 0x00, 0xFF, 0x55, 0xAA], False)], got
    # Three frames from the node; the chip acknowledged the two good ones.
    assert (node.sent, node.acked) == (3, 2), (node.sent, node.acked)

    await reset(dut)
    dut.dev_mode.value = 9
    dut.can_dev.value = 1
    chip = pe.Chip(sim_port(dut))

    @bridge
    def alone():
        can = pe.Can(chip, firmware("can"), bitrate=62_500)
        acked = can.send(0x7FF, [])
        for _ in range(20):
            chip.status()
        return acked, can.receive()

    assert await alone() == (False, None)


def _can_words_sixteen_bits(tx_words):
    def words(ident, data):
        right = tx_words(ident, data)
        bits = [(w >> k) & 1 for w in right[1:] for k in range(15)][:right[0] + 1]
        return [right[0]] + [sum(b << j for j, b in enumerate(bits[k:k + 16]))
                             for k in range(0, len(bits), 16)]

    return staticmethod(words)


async def _can_send_ok(dut):
    node = CanNode()
    task = cocotb.start_soon(can_node(dut, node))
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        return pe.Can(chip, firmware("can"), bitrate=62_500).send(0x100, [0x00, 0xFF, 0x00])

    acked = await session()
    task.cancel()
    return acked and node.got == [(0x100, [0x00, 0xFF, 0x00])]


async def _can_receive_ok(dut):
    node = CanNode()
    task = cocotb.start_soon(can_node(dut, node))
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        can = pe.Can(chip, firmware("can"), bitrate=62_500)
        # The receiver joins the bus after ten recessive bit times, as a CAN
        # node must: the other node's eleven are counted from here.
        node.idle = 0
        node.to_send.append(can_frame_bits(0x2C3, [0x81, 0x7E, 0x00]))
        for _ in range(400):
            f = can.receive()
            if f is not None:
                return f
        return None

    try:
        got = await session()
    except pe.CanError:
        got = None
    task.cancel()
    return got == (0x2C3, [0x81, 0x7E, 0x00], False)


def _can_frame_words_of_sixteen(frame):
    """The receiver's words read as 16 bits each: the last word's bits land
    in the wrong places."""
    def wrong(cls, words):
        right = frame.__func__(cls, words)
        if right is None:
            return None
        ident, data, remote = right
        bits = [(w >> (15 - j)) & 1 for w in words[1:] for j in range(16)]
        data = [sum(b << (7 - j) for j, b in enumerate(bits[4 + 8 * k:12 + 8 * k]))
                for k in range(len(data))]
        return ident, data, remote

    return classmethod(wrong)


async def _dali_query_ok(dut):
    """A DALI controller asks a gear for its status and reads the answer."""
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    bus = DaliBus(dut)
    tasks = [cocotb.start_soon(bus.follow(dut.uio_out)), cocotb.start_soon(bus.follow(dut.uio_oe)),
             cocotb.start_soon(dali_gear(bus, 0x03, {0x90: 0xC4}))]
    chip = pe.Chip(sim_port(dut))

    @bridge
    def query():
        try:
            controller = more.Dali(chip, firmware("dali_tx"), firmware("dali_rx"))
            return controller.query(0x03, 0x90, patience=6000, wait=3000)
        except more.DaliError:
            return None

    got = await query()
    for task in tasks:
        task.cancel()
    return got == 0xC4


def _dali_frame_backwards(frame):
    """A frame's bits handed over last first."""
    def wrong(words):
        bits = frame.__func__(words)
        return bits if bits is None else bits[::-1]

    return staticmethod(wrong)


DRIVER_BUGS = [
    ("pin modes packed one bit per pin", pe.Chip, "set_pin_modes",
     lambda _: _pin_modes_one_bit_per_pin, _flash_read_ok),
    ("JTAG TMS and TDI swapped", pe.JtagController, "scan",
     _make_scan_swapped, _jtag_idcode_ok),
    ("SWD request parity inverted", pe.SwdController, "_request",
     lambda _: _make_request_bad_parity(pe.SwdController._request), _swd_power_up_ok),
    ("SWD write turnaround missing", pe.SwdController, "_transfer",
     lambda _: _transfer_no_write_turnaround, _swd_power_up_ok),
    ("1-Wire bytes sent MSB first", pe.OneWire, "write",
     lambda _: _onewire_write_msb_first, _onewire_read_rom_ok),
    ("1-Wire search never revisits a fork", pe.OneWire, "search",
     lambda _: _onewire_search_never_revisits, _onewire_search_two_ok),
    ("PS/2 parity even, not odd", pe.Ps2, "_odd_parity",
     lambda _: staticmethod(_ps2_even_parity), _ps2_identify_ok),
    ("CAN frame's bits packed 16 to a word", pe.Can, "tx_words",
     _can_words_sixteen_bits, _can_send_ok),
    ("CAN received words read 16 bits each", pe.Can, "frame",
     _can_frame_words_of_sixteen, _can_receive_ok),
    ("DALI frames read last bit first", more.DaliRx, "frame",
     _dali_frame_backwards, _dali_query_ok),
]


@cocotb.test(timeout_time=1500, timeout_unit="ms")
async def test_driver_planted_bugs(dut):
    """Every planted driver bug fails its scenario, and each scenario passes
    with the real driver, so a later change cannot quietly blind the driver
    tests."""
    results = []
    for name, cls, attr, make, scenario in DRIVER_BUGS:
        await reset(dut)
        assert await scenario(dut), f"scenario for {name!r} fails without the bug"
        original = cls.__dict__[attr]
        setattr(cls, attr, make(original))
        try:
            await reset(dut)
            caught = not await scenario(dut)
        finally:
            setattr(cls, attr, original)
        dut._log.info("%-34s %s", name, "caught" if caught else "MISSED")
        results.append((name, caught))
    missed = [name for name, caught in results if not caught]
    assert not missed, f"planted driver bugs not caught: {missed}"



# --- Low-speed USB: the chip as host, usbhostslave's usbDevice as the device -

USB_CLK_PS = 83_334  # 12 MHz (even, for cocotb): 8 clocks per bit at 1.5 Mbit/s
USB_DEV_CLK_PS = 20_834  # 48 MHz, the device's own clock


def usb_line(dp, dm):
    return {(0, 1): "J", (1, 0): "K", (0, 0): "SE0"}.get((dp, dm), "SE1")


async def usb_monitor(dut, trace):
    """Records (who drives, line state) once per core clock: 8 per bit."""
    while True:
        await RisingEdge(dut.clk)
        who = "host" if dut.host_oe.value == 1 else "dev" if dut.dev_oe.value == 1 else None
        try:
            line = usb_line(int(dut.usb_dp.value), int(dut.usb_dm.value))
        except ValueError:
            line = "X"  # both sides driving
        trace.append((who, line))


def usb_decode(lines):
    """A low-speed receiver written from the USB 1.1 spec: from the first K,
    one sample in the middle of each 8-clock bit, NRZI and stuffing undone,
    up to an EOP of two bit times of SE0 then J. Returns the bytes after
    SYNC, or a string saying what is wrong."""
    start = lines.index("K") if "K" in lines else None
    if start is None:
        return "no packet"
    levels = []
    k = 0
    while True:
        i = start + 8 * k + 4
        if i >= len(lines):
            return "no EOP"
        if lines[i] == "SE0":
            tail = [lines[j] if j < len(lines) else "J" for j in (i + 8, i + 16)]
            if tail != ["SE0", "J"]:
                return "bad EOP"
            break
        levels.append(lines[i])
        k += 1
    bits, prev, run = [], "J", 0
    for lv in levels:
        b = 1 if lv == prev else 0
        prev = lv
        if run == 6:
            if b:
                return "stuffing violation"
            run = 0
            continue
        run = run + 1 if b else 0
        bits.append(b)
    if bits[:8] != [0, 0, 0, 0, 0, 0, 0, 1]:
        return "bad SYNC"
    bits = bits[8:]
    if not bits or len(bits) % 8:
        return "not whole bytes"
    return [sum(bits[8 * n + i] << i for i in range(8)) for n in range(len(bits) // 8)]


def usb_packets(trace):
    """Splits the bus record into packets by who drove them: [(who, bytes)]."""
    packets, cur, who = [], [], None
    for w, line in trace + [(None, "J")]:
        if w is not None and (who is None or w == who):
            cur.append(line)
            who = w
        elif cur:
            packets.append((who, usb_decode(["J"] + cur + ["J", "J"])))
            cur, who = ([line], w) if w is not None else ([], None)
    return packets


def check_usb_image():
    """The driver's constants must match the image: at the timeout vector is
    the engine's [mov osr, pins] (opcode 5, dst OSR = 4, src PINS = 2), and
    at its origin its first [pull]."""
    image = firmware("usb_host")
    assert image[pe.USB_ENGINE_ORIGIN + pe.USB_TMO] & 0xE1F8 == 0xA110, "USB_TMO"
    assert image[pe.USB_ENGINE_ORIGIN] & 0xE1FF == 0x8100, "USB_ENGINE_ORIGIN"


async def usb_start(dut):
    """Chip at 12 MHz, the device at 48 MHz on the bus; returns once the
    device has connected (its pull-up on D-)."""
    check_usb_image()
    await reset(dut, period_ps=USB_CLK_PS)
    cocotb.start_soon(Clock(dut.usb_clk, USB_DEV_CLK_PS, unit="ps").start())
    dut.dev_mode.value = 7
    dut.usb_rst.value = 1
    await ClockCycles(dut.usb_clk, 64)
    dut.usb_rst.value = 0
    for _ in range(200):
        await ClockCycles(dut.clk, 100)
        if dut.dev_dm_pullup.value == 1:
            return
    raise AssertionError("the USB device never connected")


USB_DEVICE_DESCRIPTOR = [  # usbhostslave/usbROM.v, bMaxPacketSize0 8 at low speed
    0x12, 0x01, 0x10, 0x01, 0x00, 0x00, 0x00, 0x08, 0xC7, 0x05,
    0x13, 0x01, 0x01, 0x00, 0x01, 0x02, 0x03, 0x01]
GET_DEVICE_DESCRIPTOR = [0x80, 0x06, 0x00, 0x01, 0x00, 0x00, 0x12, 0x00]


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_usb_device_acks_setup(dut):
    """The chip, as a low-speed USB host driven by the board driver, sends a
    SETUP token and GET_DESCRIPTOR's DATA0 to usbhostslave's USB device,
    which checks PID, bit stuffing, CRC5 and CRC16 before it answers; the
    chip receives its ACK. With one CRC16 bit flipped there is no answer."""
    await usb_start(dut)
    trace = []
    cocotb.start_soon(usb_monitor(dut, trace))
    chip = pe.Chip(sim_port(dut))
    setup = pe.usb_token(pe.USB_SETUP, 0, 0)
    request = pe.usb_data(pe.USB_DATA0, GET_DEVICE_DESCRIPTOR)
    corrupt = request[:-1] + [request[-1] ^ 0x01]

    @bridge
    def send(packets):
        usb = pe.UsbHost(chip, firmware("usb_host"))
        return usb.transaction(packets + [pe.RECEIVE], polls=60)

    silent = await send([setup, corrupt])
    bad = usb_packets(trace)
    trace.clear()
    answer = await send([setup, request])
    good = usb_packets(trace)
    assert silent is None, f"an answer to a corrupted packet: {silent}"
    assert bad == [("host", setup), ("host", corrupt)], f"corrupted CRC: {bad}"
    assert good == [("host", setup), ("host", request), ("dev", [0xD2])], f"bus saw {good}"
    assert answer == [0xD2], f"the chip received {answer}"


@cocotb.test(timeout_time=300, timeout_unit="ms")
async def test_usb_get_descriptor(dut):
    """A whole USB control transfer, GET_DESCRIPTOR (device), between the
    chip as a low-speed host and usbhostslave's USB device: SETUP stage, IN
    data stages (the chip receives each data packet with its own clock
    recovery and ACKs it in time), OUT status stage. The descriptor read
    must be the one in the device's ROM, and every packet on the bus must
    decode."""
    await usb_start(dut)
    trace = []
    cocotb.start_soon(usb_monitor(dut, trace))
    wires = sigrok.Trace(dut, {"dp": lambda: str(dut.usb_dp.value) == "1",
                               "dm": lambda: str(dut.usb_dm.value) == "1"}, clock_hz=12_000_000)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def read():
        usb = pe.UsbHost(chip, firmware("usb_host"))
        return usb.control_read(0, GET_DEVICE_DESCRIPTOR, 18)

    descriptor = await read()
    wires.stop()
    assert descriptor == USB_DEVICE_DESCRIPTOR, f"descriptor {descriptor}"
    if sigrok.available():
        # sigrok's USB decoders, three deep, on D+ and D- as recorded: the
        # line states, then the packets with their CRCs, then the request.
        def show(data):
            return "[ " + " ".join(f"{b:02X}" for b in data) + " ]"

        stack = "usb_signalling:dp=dp:dm=dm:signalling=low-speed,usb_packet"
        found = wires.decode(stack, "usb_packet")
        read = iter(texts(found))
        first = "DATA1 " + show(USB_DEVICE_DESCRIPTOR[:8])
        want = ["SETUP ADDR 0 EP 0", "DATA0 " + show(GET_DEVICE_DESCRIPTOR), "ACK", "IN ADDR 0 EP 0", first,
                "ACK", "IN ADDR 0 EP 0", "DATA0 " + show(USB_DEVICE_DESCRIPTOR[8:16]), "ACK",
                "IN ADDR 0 EP 0", "DATA1 " + show(USB_DEVICE_DESCRIPTOR[16:]), "ACK"]
        assert all(text in read for text in want), texts(found)
        # The decoder checks each packet's SYNC, PID and CRC, and says so.
        assert not any("ERR" in text for text in texts(found)), texts(found)
        request = f"SETUP in: {show(GET_DEVICE_DESCRIPTOR)}{show(USB_DEVICE_DESCRIPTOR)} : ACK"
        assert request in texts(wires.decode(stack + ",usb_request", "usb_request"))
        # D+ held high through the device's first data packet: not that packet.
        a, b = next((a, b) for a, b, text in found if text == first)
        assert first not in texts(wires.forced("dp", a, b, 1).decode(stack, "usb_packet"))
    packets = usb_packets(trace)
    assert all(isinstance(b, list) for _, b in packets), f"undecodable: {packets}"
    pids = [(who, b[0]) for who, b in packets]
    dev_data = [b for who, b in packets if who == "dev" and b[0] in (0xC3, 0x4B)]
    assert [len(b) - 3 for b in dev_data] == [8, 8, 2], f"data packets {dev_data}"
    assert ("host", 0xD2) in pids and pids[-1] == ("dev", 0xD2), f"PIDs {pids}"


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_usb_driver_planted_bugs(dut):
    """Planted bugs in the driver's USB code must each break a SETUP
    transaction with usbhostslave's device; the real driver must not."""
    await usb_start(dut)
    chip = pe.Chip(sim_port(dut))
    crc16, decode = pe.usb_crc16, pe.usb_decode
    bugs = [
        ("CRC16 sent uninverted", "usb_crc16", lambda data: ~crc16(data) & 0xFFFF),
        ("received levels read inverted", "usb_decode",
         lambda words: decode([~w & 0xFFFF for w in words[:-1]] + words[-1:])),
    ]

    @bridge
    def setup_acked():
        usb = pe.UsbHost(chip, firmware("usb_host"))
        got = usb.transaction([pe.usb_token(pe.USB_SETUP, 0, 0),
                               pe.usb_data(pe.USB_DATA0, GET_DEVICE_DESCRIPTOR),
                               pe.RECEIVE], polls=60)
        return got == [pe.usb_pid(pe.USB_ACK)]

    assert await setup_acked(), "the real driver's SETUP was not acknowledged"
    missed = []
    for name, attr, bug in bugs:
        original = getattr(pe, attr)
        setattr(pe, attr, bug)
        try:
            caught = not await setup_acked()
        finally:
            setattr(pe, attr, original)
        dut._log.info("%-32s %s", name, "caught" if caught else "MISSED")
        if not caught:
            missed.append(name)
    assert not missed, f"planted USB driver bugs not caught: {missed}"


# --- Protocols added on v2: each judged by a sigrok decoder -------------------
#
# Transmitters with no device model on the other end: what the pins did is
# recorded and handed to sigrok's decoder for that protocol, which must read
# back exactly what the host asked for. Each test also damages the recording
# once and requires the decoder's reading to change, so a decoder that would
# accept anything cannot pass.


def pin_trace(dut, **pins):
    """The named protocol pins as a receiver sees them: the chip's level
    while it drives the pin, high (a pull-up) while it does not."""
    def level(k):
        return (int(dut.uio_out.value) >> k) & 1 if (int(dut.uio_oe.value) >> k) & 1 else 1
    return sigrok.Trace(dut, {name: (lambda k=k: level(k)) for name, k in pins.items()})


def texts(found):
    return [text for _, _, text in found]


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_i2s(dut):
    """I2S: 16-bit stereo samples, read back by sigrok's I2S decoder. The
    first two frames are queued before the clock starts, so the bit clock
    must not stretch across them."""
    await reset(dut)
    trace = pin_trace(dut, sck=0, ws=1, sd=2)
    chip = pe.Chip(sim_port(dut))
    frames = [(0x1234, 0xABCD), (0x8001, 0x7FFE), (0x0000, 0xFFFF), (0x5A5A, 0xA5A5)]

    @bridge
    def play():
        # One more frame than is checked: a decoder closes a sample on the
        # word-select edge after it.
        more.I2sTx(chip, firmware("i2s_tx"), first=frames[:2]).write(frames[2:] + [(0, 0)])

    await play()
    await ClockCycles(dut.clk, 400)
    trace.stop()
    rises = [t for t, v in trace.level("sck") if v == 1][1:]  # [0]: before the pin drives
    gaps = {b - a for a, b in zip(rises[:63], rises[1:64])}
    assert gaps == {4}, f"bit clock periods over two queued frames: {sorted(gaps)}"
    if sigrok.available():
        want = [f"{side} channel: {v:08x}" for frame in frames
                for side, v in zip(("Left", "Right"), frame)]
        found = trace.decode("i2s")
        assert texts(found)[:8] == want, texts(found)
        # The data line held high across the first sample: it must read 0xffff.
        wrong = texts(trace.forced("sd", found[0][0], found[0][1], 1).decode("i2s"))
        assert wrong[0] == "Left channel: 0000ffff" and wrong[1:8] == want[1:], wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_dmx512(dut):
    """DMX512: two packets, read back by sigrok's DMX512 decoder, which
    also checks the break, the mark after it and both stop bits."""
    await reset(dut)
    trace = pin_trace(dut, dmx=0)
    chip = pe.Chip(sim_port(dut))
    packets = [[0x00, 0xFF, 0x55, 0x81, 0x7E], [0x10, 0x20]]

    @bridge
    def play():
        dmx = more.DmxTx(chip, firmware("dmx_tx"))
        for slots in packets:
            dmx.send(slots)

    await play()
    await ClockCycles(dut.clk, 3000)
    trace.stop()
    breaks = [a for a, b in trace.low_pulses("dmx") if b - a >= 920]  # 92 us or more
    assert len(breaks) == len(packets), f"{len(breaks)} breaks for {len(packets)} packets"
    if sigrok.available():
        # sigrok's decoder takes the first long run of either level as the
        # break and looks for the next one only after 512 slots, so it is
        # shown each packet on its own, from the moment its break begins.
        def read(recording, k):
            end = breaks[k + 1] if k + 1 < len(breaks) else None
            found = recording.decode("dmx512", start=breaks[k], end=end)
            names = texts(found)
            assert names[:2] == ["Break", "MAB"], names[:4]
            return ([int(t.split(" / ")[0]) for t in names if " / 0x" in t],
                    [t for t in names if "nvalid" in t], found)

        for k, slots in enumerate(packets):
            got, bad, found = read(trace, k)
            assert got == [0] + slots and not bad, (got, bad)
        # One slot's first stop bit pulled low: the decoder must object.
        at = next(a for a, _, text in found if text == "Stop bit")
        _, bad, _ = read(trace.forced("dmx", at, at + 40, 0), len(packets) - 1)
        assert bad, "a missing stop bit went unnoticed"


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_wiegand(dut):
    """Wiegand: a 26-bit card number, read back by sigrok's Wiegand
    decoder as one frame of 26 bits."""
    await reset(dut)
    trace = pin_trace(dut, d0=0, d1=1)
    chip = pe.Chip(sim_port(dut))
    facility, card = 0x9C, 0xB1E5

    @bridge
    def play():
        more.WiegandTx(chip, firmware("wiegand_tx")).send26(facility, card)

    await play()
    await ClockCycles(dut.clk, 300_000)
    trace.stop()
    pulses = sorted(trace.low_pulses("d0") + trace.low_pulses("d1"))
    assert len(pulses) == 26 and {b - a for a, b in pulses} == {500}, pulses
    assert {b[0] - a[0] for a, b in zip(pulses, pulses[1:])} == {10_000}, "bits not 1 ms apart"
    if sigrok.available():
        data = f"{facility:08b}{card:016b}"
        want = f"{data[:12].count('1') & 1}{data}{1 ^ (data[12:].count('1') & 1)}"
        frames = [t for t in texts(trace.decode("wiegand:bitwidth_ms=1")) if " bits " in t]
        assert frames == [f"26 bits {want}"], frames
        # Both lines low at once is not a Wiegand bit.
        a = pulses[5][0]
        wrong = texts(trace.forced("d0", a, a + 500, 0).forced("d1", a, a + 500, 0)
                      .decode("wiegand:bitwidth_ms=1"))
        assert f"26 bits {want}" not in wrong, wrong


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_nec_infrared(dut):
    """NEC infrared with its 38 kHz carrier, as the LED is driven: read
    back by sigrok's NEC decoder, which checks every interval to 5% and
    each byte against its complement."""
    await reset(dut)
    trace = pin_trace(dut, ir=0)
    chip = pe.Chip(sim_port(dut))
    address, command = 0x04, 0x08

    @bridge
    def play():
        more.NecTx(chip, firmware("nec_tx")).send(address, command)

    await play()
    await ClockCycles(dut.clk, 760_000)
    trace.stop()
    highs = [(a, b) for (a, _), (b, _) in zip(trace.level("ir"), trace.level("ir")[1:])]
    periods = {b[0] - a[0] for a, b in zip(highs[1::2], highs[3::2]) if b[0] - a[0] < 1000}
    assert periods == {264}, f"carrier periods {periods}"  # 37.9 kHz
    if sigrok.available():
        decoder = "ir_nec:polarity=active-high:cd_freq=38000"
        fields = [t for t in texts(trace.decode(decoder)) if ": 0x" in t]
        want = [f"Address: 0x{address:02X}", f"Address#: 0x{address ^ 0xFF:02X}",
                f"Command: 0x{command:02X}", f"Command#: 0x{command ^ 0xFF:02X}"]
        assert fields == want, fields
        # One burst of carrier blanked out: the frame must not decode.
        a = next(a for a, _, text in trace.decode(decoder) if text == "Command: 0x08")
        wrong = [t for t in texts(trace.forced("ir", a, a + 9000, 0).decode(decoder))
                 if ": 0x" in t]
        assert wrong != want, wrong


# Two device-level protocols that need no firmware of their own: the engine
# is one the chip already has, and sigrok's decoder for the device, stacked
# on its decoder for the bus, says what a real device would have understood.


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_midi(dut):
    """MIDI is 31,250 baud 8N1: the UART transmitter with a divisor of
    320. sigrok's MIDI decoder, on its UART decoder, must read the notes."""
    await reset(dut)
    trace = pin_trace(dut, midi=0)
    chip = pe.Chip(sim_port(dut))
    message = [0x90, 60, 100, 0x80, 60, 0, 0xB0, 7, 127, 0xC0, 5]

    @bridge
    def play():
        pe.UartTx(chip, firmware("uart_tx"), baud=31_250).write(message)

    await play()
    await ClockCycles(dut.clk, 5 * 3200)
    trace.stop()
    if sigrok.available():
        decoder = "uart:rx=midi:baudrate=31250,midi"
        found = trace.decode(decoder, "midi")
        want = ["Channel 1: note on (note = 60 'C4', velocity = 100)",
                "Channel 1: note off (note = 60 'C4', velocity = 0)",
                "Channel 1: control change 'channel volume MSB",
                "Channel 1: program change to instrument 6"]
        got = texts(found)
        assert len(got) == len(want) and all(g.startswith(w) for g, w in zip(got, want)), got
        # The lowest bit of the first note number held high: note 61, not 60.
        at = found[0][0] + 10 * 320  # the second byte's first data bit
        wrong = texts(trace.forced("midi", at, at + 320, 1).decode(decoder, "midi"))
        assert wrong[0].startswith("Channel 1: note on (note = 61"), wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_max7219(dut):
    """A MAX7219 display driver is set up and given two digits over the SPI
    controller; sigrok's MAX7219 decoder, on its SPI decoder, must read
    each register write."""
    await reset(dut)
    trace = pin_trace(dut, sck=0, mosi=1, cs=3)
    chip = pe.Chip(sim_port(dut))
    writes = [(0x0C, 0x01), (0x09, 0xFF), (0x0A, 0x08), (0x0B, 0x07), (0x01, 0x05), (0x08, 0x09)]

    @bridge
    def play():
        spi = pe.SpiController(chip, firmware("spi_fast"))
        for register, value in writes:
            spi.transfer([register, value])

    await play()
    await ClockCycles(dut.clk, 500)
    trace.stop()
    if sigrok.available():
        decoder = "spi:clk=sck:mosi=mosi:cs=cs,max7219"
        found = trace.decode(decoder, "max7219")
        want = ["Shutdown: off", "Decode: 0b11111111", "Intensity: 8", "Scan limit: 8",
                "Digit 1: 05", "Digit 8: 09"]
        assert texts(found) == want, texts(found)
        # The data line held high for the last write: not digit 8's 09.
        a, b, _ = found[-1]
        wrong = texts(trace.forced("mosi", a - 20, b, 1).decode(decoder, "max7219"))
        assert wrong[:-1] == want[:-1] and wrong[-1] != want[-1], wrong
    if sigrok.extra_available():
        # sigrok's newer MAX72xx decoder, which replaced this one, must
        # read the same writes.
        newer = trace.decode("spi:clk=sck:mosi=mosi:cs=cs,max72xx", "max72xx", extra=True)
        assert texts(newer) == want, texts(newer)



@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_a7105_radio(dut):
    """An AMICCOM A7105 2.4 GHz transceiver started over the SPI controller
    from its data sheet's registers and strobes: a reset (0 written to the
    mode register), the 4-byte ID, the mode control, FIFO end, clock and
    channel registers, a strobe to standby, a FIFO write pointer reset,
    four bytes into the TX FIFO and a strobe to transmit. DreamSourceLab's
    A7105 decoder, on sigrok's SPI decoder, must name every command and
    register. Under sigrok-cli it prints each value as DSView's "{$}"
    placeholder, so sigrok's SPI decoder judges the bytes."""
    await reset(dut)
    trace = pin_trace(dut, sck=0, mosi=1, cs=3)
    chip = pe.Chip(sim_port(dut))
    transfers = [[0x00, 0x00], [0x06, 0x54, 0x75, 0xC5, 0x2A], [0x01, 0x42], [0x03, 0x03],
                 [0x0D, 0x05], [0x0F, 0x0A], [0xA0], [0xE0], [0x05, 0x55, 0x01, 0x02, 0x03],
                 [0xD0]]

    @bridge
    def play():
        spi = pe.SpiController(chip, firmware("spi_fast"))
        for t in transfers:
            spi.transfer(t)

    await play()
    await ClockCycles(dut.clk, 500)
    trace.stop()
    if sigrok.extra_available():
        spi_bytes = trace.decode("spi:clk=sck:mosi=mosi:cs=cs", "spi=mosi-data", extra=True)
        assert texts(spi_bytes) == [f"{b:02X}" for t in transfers for b in t], texts(spi_bytes)
        decoder = "spi:clk=sck:mosi=mosi:cs=cs,a7105"
        want = ['Cmd W_REGISTER: MODE = "{$}"', "Cmd W_ID", 'W ID = "{$}"',
                'Cmd W_REGISTER: MODE_CTRL = "{$}"', 'Cmd W_REGISTER: FIFO_I = "{$}"',
                'Cmd W_REGISTER: CLOCK = "{$}"', 'Cmd W_REGISTER: PLL_I = "{$}"',
                "Cmd STANDBY_MODE", "Cmd FIFO_WRITE_PTR_RESET", "Cmd W_TX_FIFO",
                'TX FIFO = "{$}"', "Cmd TX_MODE"]
        found = trace.decode(decoder, "a7105", extra=True)
        assert texts(found) == want, texts(found)
        # The data line held high for the last strobe: 0xFF, a reset of the
        # FIFO read pointer, not the strobe to transmit.
        a, b, _ = found[-1]
        wrong = texts(trace.forced("mosi", a - 20, b, 1).decode(decoder, "a7105", extra=True))
        assert wrong == want[:-1] + ["Cmd FIFO_READ_PTR_RESET"], wrong


async def mdio_phy(dut, registers, driving, address=5, delay=3):
    """A PHY written from clause 22 of IEEE 802.3, on MDC (pin 0) and MDIO
    (pin 1, pulled up). It reads MDIO as MDC rises and, in a read addressed
    to it, drives the turnaround 0 and the register MSB first, each bit
    appearing [delay] cycles after a rising edge: 300 ns, the longest the
    standard allows. [driving]["phy"] is the level the PHY puts on the
    line."""
    bits, drive, out, was, cycle, due = [], [], 1, 0, 0, []
    while True:
        await RisingEdge(dut.clk)
        cycle += 1
        while due and due[0][0] <= cycle:
            out = due.pop(0)[1]
        driving["phy"] = out
        oe, pins = int(dut.uio_oe.value), int(dut.uio_out.value)
        mdc = pins & 1
        chip = 0 if (oe >> 1) & 1 and not (pins >> 1) & 1 else 1
        dut.uio_in.value = (int(dut.uio_in.value) & ~2) | ((chip & out) << 1)
        if mdc and not was:  # MDC rose on the pin one cycle ago
            if drive:
                due.append((cycle + delay - 2, drive.pop(0)))
            else:
                bits.append(chip & out)
                frame = bits[-46:]
                if len(frame) == 46 and all(frame[:32]) and frame[32:34] == [0, 1]:
                    number = lambda field: int("".join(map(str, field)), 2)
                    if frame[34:36] == [1, 0] and number(frame[36:41]) == address:
                        value = registers.get(number(frame[41:46]), 0xFFFF)
                        # Released, then 0, then the register, then released.
                        drive = [1, 0] + [(value >> (15 - k)) & 1 for k in range(16)] + [1]
                        due.append((cycle + delay - 2, drive.pop(0)))
                    bits = []
        was = mdc


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_mdio(dut):
    """MDIO: a register write and two reads against a PHY that takes the
    full 300 ns to answer, and a read of a PHY that is not there. sigrok's
    MDIO decoder reads every frame off the bus."""
    await reset(dut)
    dut.dev_mode.value = 0  # an earlier test's device may still be wired to the pins
    driving = {"phy": 1}
    # The line is low when either end pulls it low.
    line = lambda: driving["phy"] & ~(int(dut.uio_oe.value) & ~int(dut.uio_out.value)) >> 1 & 1
    trace = sigrok.Trace(dut, {"mdc": lambda: int(dut.uio_out.value) & 1, "mdio": line})
    cocotb.start_soon(mdio_phy(dut, {2: 0x0141, 3: 0x0DD1}, driving))
    chip = pe.Chip(sim_port(dut))
    got = []

    @bridge
    def play():
        bus = more.Mdio(chip, firmware("mdio"))
        bus.write(5, 0, 0x1140)
        got.append(bus.read(5, 2))
        got.append(bus.read(5, 3))
        try:
            bus.read(6, 2)
        except more.MdioError:
            got.append("nobody")

    await play()
    await ClockCycles(dut.clk, 100)
    trace.stop()
    assert got == [0x0141, 0x0DD1, "nobody"], got
    if sigrok.available():
        frames = lambda found: [t for t in texts(found) if t.startswith(("WRITE", "READ"))]
        found = trace.decode("mdio")
        want = ["WRITE: 1140 PHYAD: 05 REGAD: 00", "READ:  0141 PHYAD: 05 REGAD: 02",
                "READ:  0DD1 PHYAD: 05 REGAD: 03", "READ:  FFFF PHYAD: 06 REGAD: 02 ERROR"]
        assert frames(found) == want, frames(found)
        # The line held high through the first read's turnaround: an error.
        first_read = next(a for a, _, text in found if text == "OP: READ")
        a, b = next((a, b) for a, b, text in found if text == "TA" and a > first_read)
        wrong = frames(trace.forced("mdio", a, b, 1).decode("mdio"))
        assert wrong[1].endswith("ERROR") and wrong[2:] == want[2:], wrong


async def mdio_mmd(dut, registers, driving, prtad, devad, delay=3):
    """A clause 45 MMD written from IEEE 802.3 clause 45, on the same pins as
    mdio_phy. After 32 ones of preamble it takes ST 00, the opcode, PRTAD and
    DEVAD. An address frame (opcode 00) sets its register address and a
    write (01) stores to it, each from the 16 bits after the turnaround; a
    read (11) drives the turnaround 0 and the register MSB first, [delay]
    cycles after each rising edge, as mdio_phy does. Frames for another port
    or device, and clause 22 frames, it leaves alone."""
    bits, drive, out, was, cycle, due = [], [], 1, 0, 0, []
    address, taking = 0, None  # taking: (opcode, bits still to come)
    number = lambda field: int("".join(map(str, field)), 2)
    while True:
        await RisingEdge(dut.clk)
        cycle += 1
        while due and due[0][0] <= cycle:
            out = due.pop(0)[1]
        driving["phy"] = out
        oe, pins = int(dut.uio_oe.value), int(dut.uio_out.value)
        mdc = pins & 1
        chip = 0 if (oe >> 1) & 1 and not (pins >> 1) & 1 else 1
        dut.uio_in.value = (int(dut.uio_in.value) & ~2) | ((chip & out) << 1)
        if mdc and not was:  # MDC rose on the pin one cycle ago
            if drive:
                due.append((cycle + delay - 2, drive.pop(0)))
            elif taking is not None:
                bits.append(chip & out)
                if len(bits) == 18:  # the turnaround, then the 16 bits
                    if taking == 0b00:
                        address = number(bits[2:])
                    else:
                        registers[address] = number(bits[2:])
                    bits, taking = [], None
            else:
                bits.append(chip & out)
                frame = bits[-46:]
                if len(frame) == 46 and all(frame[:32]) and frame[32:34] == [0, 0]:
                    opcode = number(frame[34:36])
                    if number(frame[36:41]) == prtad and number(frame[41:46]) == devad:
                        if opcode == 0b11:
                            value = registers.get(address, 0xFFFF)
                            drive = [1, 0] + [(value >> (15 - k)) & 1 for k in range(16)] + [1]
                            due.append((cycle + delay - 2, drive.pop(0)))
                        elif opcode in (0b00, 0b01):
                            taking = opcode
                    bits = []
        was = mdc


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_cfp_module(dut):
    """A CFP 100 Gigabit module's management interface on the MDIO
    controller: MDIO clause 45, which the same firmware carries because the
    host writes the frame's header word. As the CFP MSA lays it out, the
    module answers device address 1 at its port address, and the host reads
    the first four registers of NVR 1, the basic ID table, each with an
    address frame and a read frame. sigrok's CFP decoder, on its MDIO
    decoder, must place each read in NVR 1 and name the module a CFP; the
    module is written here from the MSA's register map."""
    await reset(dut)
    dut.dev_mode.value = 0  # an earlier test's device may still be wired to the pins
    driving = {"phy": 1}
    line = lambda: driving["phy"] & ~(int(dut.uio_oe.value) & ~int(dut.uio_out.value)) >> 1 & 1
    trace = sigrok.Trace(dut, {"mdc": lambda: int(dut.uio_out.value) & 1, "mdio": line})
    # Identifier CFP; power class 2; LC connector; 100GE-LR4. Each a byte in
    # the low half of its register.
    nvr1 = {0x8000: 0x0E, 0x8001: 0x40, 0x8002: 0x07, 0x8003: 0x01}
    cocotb.start_soon(mdio_mmd(dut, dict(nvr1), driving, prtad=1, devad=1))
    chip = pe.Chip(sim_port(dut))
    got = []

    def header(opcode, prtad, devad):
        """ST 00 (clause 45), the opcode, the port and device, and the
        turnaround: released for a read, 10 otherwise."""
        return (opcode << 12) | (prtad << 7) | (devad << 2) | (0b11 if opcode & 0b10 else 0b10)

    @bridge
    def play():
        bus = more.Mdio(chip, firmware("mdio"))
        for register in nvr1:
            bus._words([0xFFFF, 0xFFFF, header(0b00, 1, 1), register])
            back = bus._words([0xFFFF, 0xFFFF, header(0b11, 1, 1), 0xFFFF])
            got.append(None if back[2] & 1 else back[3])

    await play()
    await ClockCycles(dut.clk, 100)
    trace.stop()
    assert got == list(nvr1.values()), got
    if sigrok.available():
        decoder = "mdio,cfp"
        want = ["CFP NVR 1: Basic ID register", "Module identifier: CFP"] + \
            ["CFP NVR 1: Basic ID register"] * 3
        found = trace.decode(decoder, "cfp")
        assert texts(found) == want, texts(found)
        reads = [t for t in texts(trace.decode("mdio")) if t.startswith("ADDR: ")]
        assert reads == [f"ADDR: {r:04X} READ:  {v:04X} PRTAD: 01 DEVAD: 01"
                         for r, v in nvr1.items()], reads
        # The identifier's last bit held high as the module sends it: 0x0F.
        a, b, _ = found[0]
        rises = [t for t, v in trace.level("mdc") if v == 1 and a <= t <= b]
        last = rises[-1]
        wrong = texts(trace.forced("mdio", last - 2, last + 2, 1).decode(decoder, "cfp"))
        assert wrong == [want[0], "Module identifier: CXP (TBD)"] + want[2:], wrong


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_dali(dut):
    """DALI forward frames, read back by sigrok's DALI decoder; every half
    bit must be the same length, whatever the bits either side of it."""
    await reset(dut)
    trace = pin_trace(dut, dali=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        dali = more.DaliTx(chip, firmware("dali_tx"))
        dali.send(0xFF, 0x05)  # broadcast: recall maximum level
        dali.send(0x02, 0xA5)  # short address 1: arc power 165

    await play()
    await ClockCycles(dut.clk, 500_000)
    trace.stop()
    half = 8 * 521
    lows = {b - a for a, b in trace.low_pulses("dali")}
    assert lows == {half, 2 * half}, f"low times {sorted(lows)}"
    if sigrok.available():
        want = ["BROADCAST", "Command: 5 (Recall Maximum Level)", "Short address: 1",
                "Arc Power Level: 165"]
        found = trace.decode("dali")
        got = [t for t in texts(found) if t in want]
        assert got == want, texts(found)
        # The second half of the last bit of the first frame held low: not
        # command 5 any more.
        a, b = next((a, b) for a, b, text in found if text == "Raw data: 05")
        wrong = texts(trace.forced("dali", b - half, b, 0).decode("dali"))
        assert "Command: 5 (Recall Maximum Level)" not in wrong, wrong


def ir_receiver(dut, pin, hold):
    """What an IR receiver module makes of the LED on [pin]: its output is
    active for as long as carrier has been seen within the last [hold]
    cycles."""
    since = [hold]

    def level():
        lit = (int(dut.uio_oe.value) >> pin) & (int(dut.uio_out.value) >> pin) & 1
        since[0] = 0 if lit else since[0] + 1
        return 1 if since[0] < hold else 0
    return level


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_rc5_infrared(dut):
    """RC-5 infrared with its 36 kHz carrier, as the LED is driven. The
    bursts must be whole numbers of carrier periods with no gap inside
    them; sigrok's RC-5 decoder, which takes a receiver module's output,
    is given the LED as such a module would report it."""
    await reset(dut)
    trace = sigrok.Trace(dut, {"ir": ir_receiver(dut, 0, 417)})  # 1.5 carrier periods
    led = pin_trace(dut, led=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        more.Rc5Tx(chip, firmware("rc5_tx")).send(0x05, 0x35)

    await play()
    await ClockCycles(dut.clk, 280_000)
    trace.stop()
    led.stop()
    rises = [t for t, v in led.level("led") if v == 1][1:]  # [0]: before the pin drives
    bursts, n = [], 1
    for a, b in zip(rises, rises[1:]):
        if b - a == 278:  # one carrier period, 36.0 kHz
            n += 1
        else:
            bursts.append(n)
            n = 1
    bursts.append(n)
    # Worked out here from RC-5's rules: a 1 is silence then a burst of 32
    # periods, a 0 a burst then silence, so where a 1 meets a 0 the two
    # bursts are one of 64.
    halves = "".join("01" if bit == "1" else "10" for bit in "111" "00101" "110101")
    want_bursts = [32 * len(run) for run in halves.split("0") if run]
    assert bursts == want_bursts, (bursts, want_bursts)
    if sigrok.available():
        decoder = "ir_rc5:polarity=active-high"
        fields = lambda found: [t for t in texts(found) if not t.isdigit()]
        want = ["Startbit1: 1", "Startbit2: 1", "Togglebit: 1",
                "Address: 5 (Video cassette recorder 1)", "Command: 53 (Play)"]
        found = trace.decode(decoder)
        assert fields(found) == want, fields(found)
        # The last burst blanked out: not command 53.
        a, b = next((a, b) for a, b, text in found if text.startswith("Command"))
        wrong = fields(trace.forced("ir", b - 10_000, b + 1_000, 0).decode(decoder))
        assert wrong != want, wrong


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_rc6_infrared(dut):
    """RC-6 infrared, with its 36 kHz carrier, on the infrared burst
    sender. The bursts must be whole numbers of carrier periods, as worked
    out here from RC-6's rules; sigrok's RC-6 decoder is given the LED as
    a receiver module would report it."""
    await reset(dut)
    trace = sigrok.Trace(dut, {"ir": ir_receiver(dut, 0, 417)})  # 1.5 carrier periods
    led = pin_trace(dut, led=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        more.Rc6Tx(chip, firmware("ir_tx")).send(0x04, 0x0C, toggle=1)

    await play()
    await ClockCycles(dut.clk, 300_000)
    trace.stop()
    led.stop()
    rises = [t for t, v in led.level("led") if v == 1][1:]  # [0]: before the pin drives
    bursts, n = [], 1
    for a, b in zip(rises, rises[1:]):
        if b - a == 278:  # one carrier period, 36.0 kHz
            n += 1
        else:
            bursts.append(n)
            n = 1
    bursts.append(n)
    # From RC-6's rules: a leader lit for 6 units of 16 periods and dark for
    # 2; then a 1 is lit then dark and a 0 dark then lit, the fifth bit
    # (the toggle) twice as long.
    bits = "1000" "T" "00000100" "00001100"
    halves = "11111100" + "".join(
        ("1100" if i == 4 else "10" if bit == "1" else "01") for i, bit in enumerate(bits))
    want_bursts = [16 * len(run) for run in halves.split("0") if run]
    assert bursts == want_bursts, (bursts, want_bursts)
    if sigrok.available():
        decoder = "ir_rc6:polarity=active-high"
        fields = lambda found: [t for t in texts(found) if len(t) > 3]
        found = trace.decode(decoder)
        want = ["Synchronisation", "Startbit", "Field: 0", "Toggle: 1", "Address: 04", "Data: 0C"]
        assert fields(found) == want, fields(found)
        # The last burst blanked out: not command 0C.
        a, b = next((a, b) for a, b, text in found if text.startswith("Data"))
        wrong = fields(trace.forced("ir", b - 10_000, b + 1_000, 0).decode(decoder))
        assert wrong != want, wrong


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_lin(dut):
    """A LIN frame from the master (break, sync, identifier, four data bytes,
    checksum) on the DMX512 engine at 19,200 baud: sigrok's LIN decoder, on
    its UART decoder, must read every field."""
    await reset(dut)
    trace = pin_trace(dut, lin=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        more.LinMaster(chip, firmware("dmx_tx")).send(0x23, [0x11, 0x22, 0x33, 0x44])

    await play()
    await ClockCycles(dut.clk, 80_000)
    trace.stop()
    if sigrok.available():
        decoder = "uart:rx=lin:baudrate=19200,lin"
        # Worked by hand: identifier 0x23 has parity bits 10, so 0xA3 goes on
        # the wire; 0xA3 + 0x11 + 0x22 + 0x33 + 0x44 with the carries added
        # back is 0x4E, and the checksum is its complement.
        want = ["Break condition", "Sync", "ID: 23 Parity: 2 (ok)", "Data: 0x11", "Data: 0x22",
                "Data: 0x33", "Data: 0x44", "Checksum: 0xB1"]
        found = trace.decode(decoder, "lin")
        assert texts(found) == want, texts(found)
        # One bit of the identifier held low: its parity no longer fits.
        a = found[2][0]
        wrong = texts(trace.forced("lin", a + 521, a + 2 * 521, 0).decode(decoder, "lin"))
        dut._log.info("%s", wrong)
        assert wrong != want and "ID: 23 Parity: 2 (ok)" not in wrong, wrong


# --- Receivers: sources written here from each protocol's rules ---------------


def drive_pin(dut, k, level):
    dut.uio_in.value = (int(dut.uio_in.value) & ~(1 << k)) | (level << k)


async def wiegand_send(dut, bits, pulse=500, interval=10_000):
    """A reader sending [bits] on D0 (pin 0) and D1 (pin 1): a low pulse of
    [pulse] cycles on D0 for a 0 and on D1 for a 1, [interval] cycles from
    one pulse to the next."""
    for b in bits:
        drive_pin(dut, b, 0)
        await ClockCycles(dut.clk, pulse)
        drive_pin(dut, b, 1)
        await ClockCycles(dut.clk, interval - pulse)


def wiegand26(facility, card):
    data = [(facility >> (7 - k)) & 1 for k in range(8)] + [(card >> (15 - k)) & 1 for k in range(16)]
    return [sum(data[:12]) & 1] + data + [1 ^ (sum(data[12:]) & 1)]


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_wiegand_receive(dut):
    """Wiegand frames from a reader: a 26-bit card, a 34-bit frame with the
    shortest pulses readers send, and a frame that stops short, which must
    be thrown away without spoiling the one after it."""
    await reset(dut)
    dut.dev_mode.value = 0  # an earlier test's device may still be wired to the pins
    dut.uio_in.value = 0xFF
    chip = pe.Chip(sim_port(dut))
    rx = []

    @bridge
    def start():
        rx.append(more.WiegandRx(chip, firmware("wiegand_rx")))

    @bridge
    def expect(bits):
        rx[0].expect(bits)

    @bridge
    def read26():
        try:
            return rx[0].read26(patience=20)
        except more.WiegandError as e:
            return str(e)

    @bridge
    def read():
        return rx[0].read(patience=20)

    await start()
    await expect(26)
    await wiegand_send(dut, wiegand26(0x9C, 0xB1E5))  # 50 us pulses, 1 ms apart
    assert await read26() == (0x9C, 0xB1E5)

    long = [(0x2A5C3F19B >> k) & 1 for k in range(34)]
    await expect(34)
    await wiegand_send(dut, long, pulse=200, interval=2_500)  # 20 us pulses
    assert await read() == long

    await expect(26)
    await wiegand_send(dut, wiegand26(0x9C, 0xB1E5)[:10])
    assert await read26() == "no complete frame of 26 bits"

    await expect(26)
    await wiegand_send(dut, wiegand26(0x01, 0x0203), pulse=1000, interval=5_000)
    assert await read26() == (0x01, 0x0203)


async def nec_send(dut, address_word, command_word, unit=5625, bits=32, repeat=False):
    """An IR receiver module's output (pin 0, low while it sees carrier) for
    an NEC frame: 16 units of burst and 8 of silence, then for each bit, LSB
    first, a burst of one unit and silence of one (a 0) or three (a 1), and a
    last burst. [unit]: cycles in 562.5 us. [repeat]: a repeat code instead,
    16 units of burst, 4 of silence and a burst."""
    async def burst(units):
        drive_pin(dut, 0, 0)
        await ClockCycles(dut.clk, units * unit)
        drive_pin(dut, 0, 1)

    await burst(16)
    await ClockCycles(dut.clk, (4 if repeat else 8) * unit)
    if not repeat:
        value = address_word | (command_word << 16)
        for k in range(bits):
            await burst(1)
            await ClockCycles(dut.clk, (3 if (value >> k) & 1 else 1) * unit)
    await burst(1)


@cocotb.test(timeout_time=600, timeout_unit="ms")
async def test_nec_receive(dut):
    """NEC frames from a receiver module: a plain frame, a repeat code (which
    must be ignored), an extended-address frame from a remote running 15%
    slow, a frame that stops after 20 bits, and a frame from one 15% fast,
    whose zeros come at a word boundary, where the receiver is busiest."""
    await reset(dut)
    dut.dev_mode.value = 0  # an earlier test's device may still be wired to the pins
    dut.uio_in.value = 0xFF
    chip = pe.Chip(sim_port(dut))
    rx = []

    @bridge
    def start():
        rx.append(more.NecRx(chip, firmware("nec_rx")))

    @bridge
    def read():
        try:
            return rx[0].read(patience=4)
        except more.NecError as e:
            return str(e)

    @bridge
    def waiting():
        return chip.status()["rx_level"]

    pair = lambda byte: byte | ((byte ^ 0xFF) << 8)
    rest = ClockCycles(dut.clk, 12 * 5625)  # longer than the 8 units that abandon a frame
    await start()
    await nec_send(dut, pair(0x04), pair(0x08))
    await rest
    assert await read() == (0x04, 0x08)

    await nec_send(dut, 0, 0, repeat=True)
    await rest
    assert await waiting() == 0, "a repeat code was taken for a frame"

    await nec_send(dut, 0x1234, pair(0xA5), unit=6470)
    await rest
    assert await read() == (0x1234, 0xA5)

    await nec_send(dut, pair(0x04), pair(0x08), bits=20)
    await rest
    assert await read() == "frame cut short"

    await nec_send(dut, pair(0xFF), pair(0x00), unit=4780)
    await rest
    assert await read() == (0xFF, 0x00)
    assert await waiting() == 0


async def dali_send(dut, value, bits, half=4167, pin=1):
    """The DALI bus on [pin] for one frame: the start bit, a 1, then [bits]
    bits of [value], the highest first. A 1 is low for half a bit and then
    high. [half]: cycles in the sender's half bit."""
    for k in [None] + list(range(bits - 1, -1, -1)):
        b = 1 if k is None else (value >> k) & 1
        drive_pin(dut, pin, 1 - b)
        await ClockCycles(dut.clk, half)
        drive_pin(dut, pin, b)
        await ClockCycles(dut.clk, half)
    drive_pin(dut, pin, 1)


@cocotb.test(timeout_time=900, timeout_unit="ms")
async def test_dali_receive(dut):
    """DALI received through the bit sampler and its prescaler: a forward
    frame; the answer to it 2.9 ms later, the shortest DALI allows; a
    24-bit frame from a sender 10% fast; a bus held low, which is no frame;
    and a forward frame from a sender 10% slow. The host takes the words
    as they come, as it must: a frame is more words than the FIFO holds.
    sigrok's DALI decoder reads the first two frames off the same wire
    and must find what the chip found."""
    await reset(dut)
    dut.dev_mode.value = 0  # an earlier test's device may still be wired to the pins
    dut.uio_in.value = 0xFF
    trace = sigrok.Trace(dut, {"dali": lambda: (int(dut.uio_in.value) >> 1) & 1})
    chip = pe.Chip(sim_port(dut))
    rx = []
    half = 4167

    @bridge
    def start():
        rx.append(more.DaliRx(chip, firmware("dali_rx")))

    @bridge
    def read():
        try:
            return rx[0].read(patience=4000)
        except more.DaliError as e:
            return str(e)

    async def bus():
        await ClockCycles(dut.clk, 12 * half)
        await dali_send(dut, 0xFF90, 16)  # broadcast: query status
        await ClockCycles(dut.clk, 7 * half)
        await dali_send(dut, 0xC4, 8)  # the gear's answer
        await ClockCycles(dut.clk, 12 * half)
        trace.stop()
        await dali_send(dut, 0xC1A55A, 24, half=3750)
        await ClockCycles(dut.clk, 12 * half)
        drive_pin(dut, 1, 0)
        await ClockCycles(dut.clk, 20 * half)
        drive_pin(dut, 1, 1)
        await ClockCycles(dut.clk, 12 * half)
        await dali_send(dut, 0x02A5, 16, half=4584)

    await start()
    sender = cocotb.start_soon(bus())
    got = [await read() for _ in range(5)]
    await sender
    assert got == [(0xFF90, 16), (0xC4, 8), (0xC1A55A, 24), "low for a whole bit", (0x02A5, 16)], got
    if sigrok.available():
        wire = lambda found: [t for t in texts(found)
                              if re.fullmatch(r"(Raw data|Reply): [0-9A-F]{2}", t)]
        found = trace.decode("dali")
        assert wire(found) == ["Raw data: FF", "Raw data: 90", "Reply: C4"], \
            [t for t in texts(found) if len(t) > 1]
        # The answer's last bit, a 0, held high throughout: not 0xC4.
        a, b = next((a, b) for a, b, text in found if text == "Reply: C4")
        wrong = texts(trace.forced("dali", b - 2 * half, b, 1).decode("dali"))
        assert "Reply: C4" not in wrong, wrong


class DaliBus:
    """A DALI bus between the chip and one gear: low while either pulls it
    low. The chip sends on pin 0 and listens on pin 1."""

    def __init__(self, dut):
        self.dut = dut
        self.gear = 1

    def chip(self):
        return (int(self.dut.uio_out.value) & 1) if int(self.dut.uio_oe.value) & 1 else 1

    def update(self):
        drive_pin(self.dut, 1, self.chip() & self.gear)

    async def follow(self, signal):
        while True:
            await ValueChange(signal)
            self.update()


async def dali_gear(bus, address, answers, half=4167):
    """A DALI gear, written from the standard's description of a frame. It
    reads each forward frame off the bus by looking at the middle of every
    half bit from the frame's first edge, and answers the commands in
    [answers] ({command: byte}) sent to [address] or to everyone (0xFF),
    about ten half bits after the frame: DALI asks for 7 to 22."""
    dut = bus.dut
    while True:
        while bus.chip():
            await ValueChange(dut.uio_out)
        await ClockCycles(dut.clk, half // 2)
        halves = []
        while halves[-4:] != [1, 1, 1, 1]:
            halves.append(bus.chip())
            await ClockCycles(dut.clk, half)
        pairs = list(zip(halves[0:-4:2], halves[1:-4:2]))
        if any(a == b for a, b in pairs) or len(pairs) != 17 or pairs[0] != (0, 1):
            continue  # not a forward frame
        bits = [b for _, b in pairs[1:]]
        to = int("".join(map(str, bits[:8])), 2)
        command = int("".join(map(str, bits[8:])), 2)
        if to not in (address, 0xFF) or command not in answers:
            continue
        await ClockCycles(dut.clk, 6 * half)
        for k in [None] + list(range(7, -1, -1)):
            b = 1 if k is None else (answers[command] >> k) & 1
            bus.gear = 1 - b
            bus.update()
            await ClockCycles(dut.clk, half)
            bus.gear = b
            bus.update()
            await ClockCycles(dut.clk, half)
        bus.gear = 1
        bus.update()


@cocotb.test(timeout_time=900, timeout_unit="ms")
async def test_dali_query(dut):
    """A DALI controller on the two threads: the transmitter on one, the
    receiver, through the bit sampler, on the other. It asks a gear for its
    status and reads the answer; a query to an address nobody has gets no
    answer; a broadcast query is answered. The receiver hears each of the
    chip's own frames first, and the driver checks it. sigrok's DALI
    decoder reads the first query and its answer off the bus."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    half = 4167
    bus = DaliBus(dut)
    tasks = [cocotb.start_soon(bus.follow(dut.uio_out)), cocotb.start_soon(bus.follow(dut.uio_oe)),
             cocotb.start_soon(dali_gear(bus, 0x03, {0x90: 0xC4, 0xA0: 0x7F}))]
    trace = sigrok.Trace(dut, {"dali": lambda: (int(dut.uio_in.value) >> 1) & 1})
    chip = pe.Chip(sim_port(dut))
    controller = []

    @bridge
    def start():
        controller.append(more.Dali(chip, firmware("dali_tx"), firmware("dali_rx")))

    @bridge
    def query(address, command):
        try:
            return controller[0].query(address, command, patience=6000, wait=3000)
        except more.DaliError as e:
            return str(e)

    await start()
    await ClockCycles(dut.clk, 12 * half)
    assert await query(0x03, 0x90) == 0xC4
    await ClockCycles(dut.clk, 12 * half)
    trace.stop()
    assert await query(0x05, 0x90) is None
    assert await query(0xFF, 0xA0) == 0x7F
    for task in tasks:
        task.cancel()
    if sigrok.available():
        wire = lambda found: [t for t in texts(found)
                              if re.fullmatch(r"(Raw data|Reply): [0-9A-F]{2}", t)]
        found = trace.decode("dali")
        assert wire(found) == ["Raw data: 03", "Raw data: 90", "Reply: C4"], \
            [t for t in texts(found) if len(t) > 1]
        # The answer's last bit, a 0, held high throughout: not 0xC4.
        a, b = next((a, b) for a, b, text in found if text == "Reply: C4")
        wrong = texts(trace.forced("dali", b - 2 * half, b, 1).decode("dali"))
        assert "Reply: C4" not in wrong, wrong


async def rc5_send(dut, bits, half=8890):
    """An IR receiver module's output (pin 0, low while it sees carrier) for
    the bits of an RC-5 transmission: a 1 is silence and then carrier, a 0
    carrier and then silence. [half]: cycles in the remote's half bit."""
    for b in bits:
        drive_pin(dut, 0, b)
        await ClockCycles(dut.clk, half)
        drive_pin(dut, 0, 1 - b)
        await ClockCycles(dut.clk, half)
    drive_pin(dut, 0, 1)


def rc5_bits(toggle, address, command):
    word = (0b11 << 12) | (toggle << 11) | (address << 6) | command
    return [(word >> k) & 1 for k in range(13, -1, -1)]


@cocotb.test(timeout_time=900, timeout_unit="ms")
async def test_rc5_receive(dut):
    """RC-5 from a receiver module, through the bit sampler and its
    prescaler: a frame; a transmission that stops after nine bits, which
    must be dropped; a frame from a remote 15% slow and one from a remote
    15% fast. sigrok's RC-5 decoder reads the first frame off the same
    wire and must find what the chip found."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    trace = sigrok.Trace(dut, {"ir": lambda: int(dut.uio_in.value) & 1})
    chip = pe.Chip(sim_port(dut))
    rx = []
    half = 8890
    rest = ClockCycles(dut.clk, 12 * half)

    @bridge
    def start():
        rx.append(more.Rc5Rx(chip, firmware("rc5_rx")))

    @bridge
    def read():
        try:
            return rx[0].read(patience=4)
        except more.Rc5Error as e:
            return str(e)

    @bridge
    def waiting():
        return chip.status()["rx_level"]

    await start()
    await rest
    await rc5_send(dut, rc5_bits(1, 5, 0x35))
    await rest
    trace.stop()
    assert await read() == (1, 5, 0x35)

    await rc5_send(dut, rc5_bits(0, 21, 42)[:9])
    await rest
    assert await waiting() == 0, "a transmission cut short was taken for a frame"

    await rc5_send(dut, rc5_bits(0, 16, 12), half=10_224)
    await rest
    assert await read() == (0, 16, 12)

    await rc5_send(dut, rc5_bits(1, 0, 63), half=7557)
    await rest
    assert await read() == (1, 0, 63)
    assert await waiting() == 0
    if sigrok.available():
        fields = lambda found: [t for t in texts(found) if not t.isdigit()]
        want = ["Startbit1: 1", "Startbit2: 1", "Togglebit: 1",
                "Address: 5 (Video cassette recorder 1)", "Command: 53 (Play)"]
        found = trace.decode("ir_rc5")
        assert fields(found) == want, fields(found)
        # The last bit's carrier blanked out: not command 53.
        a, b = next((a, b) for a, b, text in found if text.startswith("Command"))
        wrong = fields(trace.forced("ir", b - 3 * half, b + half, 1).decode("ir_rc5"))
        assert wrong != want, wrong


class Eeprom93c46Model:
    """A 93C46 serial EEPROM, 64 words of 16 bits, from its datasheet. It
    takes DI as SK rises while CS is high and changes DO at that edge. A
    command is a start bit, two opcode bits and six address bits; a read
    answers the last of them with a 0 and then sends the word, and the
    words after it for as long as it is clocked. A write is stored when CS
    falls, if writing is enabled, and for [busy] cycles after that the part
    takes no command and holds DO low whenever CS is high."""

    def __init__(self, busy=3000):
        self.mem = [0xFFFF] * 64
        self.enabled = False
        self.taken, self.to_send = [], []
        self.do, self.cs, self.sk = 1, 0, 0
        self.busy, self.busy_until, self.cycle = busy, 0, 0
        self.log = []

    @staticmethod
    def _value(bits):
        return int("".join(map(str, bits)), 2)

    def step(self, cs, sk, di):
        self.cycle += 1
        busy = self.cycle < self.busy_until
        if self.cs and not cs:
            t = self.taken
            if len(t) == 25 and t[:3] == [1, 0, 1]:
                address, word = self._value(t[3:9]), self._value(t[9:])
                if self.enabled:
                    self.mem[address] = word
                    self.busy_until = self.cycle + self.busy
                self.log.append(("write", address, word, self.enabled))
            self.taken, self.to_send, self.do = [], [], 1
        if cs and not self.cs:
            self.do = 0 if busy else 1
        if cs and busy:
            self.do = 0
        elif cs and not self.taken and not self.to_send:
            self.do = 1
        if cs and sk and not self.sk and not busy:
            if self.to_send:
                self.do = self.to_send.pop(0)
            elif self.taken or di:
                self.taken.append(di)
                t = self.taken
                if len(t) == 9 and t[:3] == [1, 1, 0]:
                    address = self._value(t[3:])
                    self.log.append(("read", address))
                    self.do = 0
                    self.to_send = [(w >> k) & 1 for w in self.mem[address:]
                                    for k in range(15, -1, -1)]
                elif len(t) == 9 and t[:5] == [1, 0, 0, 1, 1]:
                    self.enabled = True
                    self.log.append(("enable",))
                elif len(t) == 9 and t[:5] == [1, 0, 0, 0, 0]:
                    self.enabled = False
                    self.log.append(("disable",))
        self.cs, self.sk = cs, sk


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_microwire_eeprom(dut):
    """A 93C46 EEPROM on the Microwire controller: a write refused because
    writing is not enabled, the enable, two writes with the part's busy
    time waited out by asking it, and reads. The EEPROM is a model written
    from the datasheet; sigrok's Microwire decoder and its 93xx decoder on
    top read the wires and must name every command with its address and
    data."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    model = Eeprom93c46Model()

    async def wires():
        while True:
            await FallingEdge(dut.clk)
            out, oe = int(dut.uio_out.value), int(dut.uio_oe.value)
            driven = out & oe
            model.step(driven & 1, (driven >> 1) & 1, (driven >> 2) & 1)
            dut.uio_in.value = 0xF7 | (model.do << 3)

    line = lambda k: (lambda: (int(dut.uio_out.value) & int(dut.uio_oe.value)) >> k & 1)
    trace = sigrok.Trace(dut, {"cs": line(0), "sk": line(1), "si": line(2),
                               "so": lambda: (int(dut.uio_in.value) >> 3) & 1})
    bus = cocotb.start_soon(wires())
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        eeprom = more.Eeprom93c46(more.Microwire(chip, firmware("microwire")))
        eeprom.write(5, 0x1234)  # writing is not enabled yet
        refused = eeprom.read(5)
        eeprom.write_enable()
        waits = []
        for address, value in ((5, 0xBEEF), (63, 0x8001)):
            eeprom.write(address, value)
            waits.append(0)
            while not eeprom.ready():
                waits[-1] += 1
        return refused, waits, [eeprom.read(a) for a in (5, 63, 0)]

    refused, waits, read = await session()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    bus.cancel()
    assert refused == 0xFFFF and read == [0xBEEF, 0x8001, 0xFFFF], (refused, read)
    assert all(w > 0 for w in waits), f"the busy time was never seen: {waits}"
    assert (model.mem[5], model.mem[63]) == (0xBEEF, 0x8001)
    assert model.log[0] == ("write", 5, 0x1234, False), model.log
    if sigrok.available():
        decoder = "microwire,eeprom93xx:addresssize=6"
        named = lambda found: [t for t in texts(found) if t.startswith(
            ("Read word", "Write word", "Write enable", "Address: ", "Data: "))]
        word = lambda kind, address, data: [kind, "Address: 0x%04x" % address, "Data: 0x%04x" % data]
        want = (word("Write word", 5, 0x1234) + word("Read word", 5, 0xFFFF) + ["Write enable"]
                + word("Write word", 5, 0xBEEF) + word("Write word", 63, 0x8001)
                + word("Read word", 5, 0xBEEF) + word("Read word", 63, 0x8001)
                + word("Read word", 0, 0xFFFF))
        found = trace.decode(decoder, "eeprom93xx")
        assert named(found) == want, named(found)
        # The part's busy time shows too: the Microwire decoder sees it.
        assert "Busy" in texts(trace.decode("microwire")), "no busy time on the wire"
        # DO held low through the word read back from address 5: not 0xbeef.
        a, b = next((a, b) for a, b, text in found if text == "Data: 0xbeef" and a > found[10][0])
        wrong = named(trace.forced("so", a, b, 0).decode(decoder, "eeprom93xx"))
        assert wrong != want, wrong


def bits_of(value, width):
    return [(value >> (width - 1 - k)) & 1 for k in range(width)]


def value_of(bits):
    return int("".join(map(str, bits)), 2) if bits else 0


class Ade7758Model:
    """An ADE7758 energy meter's serial interface, from its datasheet, with
    CS tied low, as the datasheet allows when the part is alone on the
    bus. It takes DIN as SCLK falls. The first byte is the communications
    register: bit 7 set for a write, the register's address below it. A
    write's data follows, MSB first, a byte for every eight bits of the
    register or part of eight. A read's data goes out on DOUT from the
    next rising edge of SCLK, which must come 1.1 us (t9) or more after the
    command's last falling edge, and DOUT lets go after the last falling
    edge. Nothing pulls DOUT, so it keeps its last level: the part holds
    its bit 10 ns or more past that edge, which a recording at 10 MHz
    could not show had the line been made to move at once."""

    WIDTH = {0x13: 8, 0x1C: 16, 0x0D: 24}  # OPMODE, LINECYC, AVRMS

    def __init__(self, registers):
        self.registers = dict(registers)
        self.dout, self.sclk, self.cycle = 1, 0, 0
        self.taken, self.cmd, self.sending, self.sent = [], None, [], 0
        self.log, self.t9 = [], []

    def step(self, sclk, din):
        self.cycle += 1
        if sclk and not self.sclk and self.sending:
            if self.sent == 0:
                self.t9.append(self.cycle - self.last_fall)
            self.dout, self.sent = self.sending[self.sent], self.sent + 1
        elif self.sclk and not sclk:
            self.last_fall = self.cycle
            if self.sending:
                if self.sent == len(self.sending):
                    self.log.append(("read", self.cmd & 0x7F, value_of(self.sending)))
                    self.sending, self.cmd = [], None
            else:
                self.taken.append(din)
                if self.cmd is None and len(self.taken) == 8:
                    self.cmd, self.taken = value_of(self.taken), []
                    self.n = -(-self.WIDTH[self.cmd & 0x7F] // 8) * 8  # whole bytes
                    if not self.cmd & 0x80:
                        self.sending, self.sent = bits_of(self.registers[self.cmd], self.n), 0
                elif self.cmd is not None and len(self.taken) == self.n:
                    register, value = self.cmd & 0x7F, value_of(self.taken)
                    self.registers[register] = value
                    self.log.append(("write", register, value))
                    self.cmd, self.taken = None, []
        self.sclk = sclk


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_ade7758(dut):
    """An ADE7758 three-phase energy meter on the Microwire controller,
    which has the part's clock phase: the part takes DIN as SCLK falls and
    sends DOUT from each rise, and the controller changes DI after SK falls
    and reads DO after SK rises. Its chip select is tied low, as the
    datasheet allows for a part alone on its bus; the controller's CS goes
    nowhere. At CLKDIV 4, SK is low for 1.2 us, longer than the 1.1 us the
    part needs between a read's command and its data. The driver reads the
    mode register, sets the line cycle count and reads it back, and reads
    phase A's voltage. sigrok's ADE77xx decoder, on its SPI decoder with
    the same clock phase, must read each register and its value."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    model = Ade7758Model({0x13: 0x04, 0x1C: 0xFFFF, 0x0D: 0x0C1E8A})

    async def wires():
        while True:
            await FallingEdge(dut.clk)
            driven = int(dut.uio_out.value) & int(dut.uio_oe.value)
            model.step((driven >> 1) & 1, (driven >> 2) & 1)
            dut.uio_in.value = 0xF7 | (model.dout << 3)

    line = lambda k: (lambda: (int(dut.uio_out.value) & int(dut.uio_oe.value)) >> k & 1)
    trace = sigrok.Trace(dut, {"sclk": line(1), "din": line(2),
                               "dout": lambda: (int(dut.uio_in.value) >> 3) & 1})
    bus = cocotb.start_soon(wires())
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        wire = more.Microwire(chip, firmware("microwire"), sk_hz=500_000)

        def read(register, size):
            return value_of(wire.transfer(bits_of(register, 8) + [0] * 8 * size)[8:])

        def write(register, value, size):
            wire.transfer(bits_of(0x80 | register, 8) + bits_of(value, 8 * size))

        opmode = read(0x13, 1)
        write(0x1C, 200, 2)  # LINECYC: 200 half cycles of the line
        return opmode, read(0x1C, 2), read(0x0D, 3)

    got = await session()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    bus.cancel()
    assert got == (0x04, 200, 0x0C1E8A), got
    assert model.log == [("read", 0x13, 0x04), ("write", 0x1C, 200), ("read", 0x1C, 200),
                         ("read", 0x0D, 0x0C1E8A)], model.log
    assert min(model.t9) >= 11, model.t9  # cycles of 100 ns
    if sigrok.available():
        decoder = "spi:clk=sclk:mosi=din:miso=dout:cpha=1,ade77xx"
        found = trace.decode(decoder, "ade77xx")
        want = ["OPMODE: 0x4", "LINECYC: 0xc8", "LINECYC: 0xc8", "AVRMS: 0xc1e8a"]
        assert texts(found) == want, texts(found)
        assert texts(trace.decode(decoder, "ade77xx=write")) == ["LINECYC: 0xc8"]
        # DOUT held low through the voltage's middle byte: not that voltage.
        a, b = found[-1][0], found[-1][1]
        rises = [t for t, v in trace.level("sclk") if v and t <= b][-32:]  # command, three bytes
        assert a - 20 < rises[0] < a, (a, rises)
        wrong = texts(trace.forced("dout", rises[16], rises[24], 0).decode(decoder, "ade77xx"))
        assert wrong[:3] == want[:3] and wrong[3] != want[3], wrong


class X2444Model:
    """A Xicor X2444 NOVRAM, sixteen 16-bit words of RAM with an EEPROM
    copy, from its datasheet. CE high selects it; it takes DI as SK rises,
    passes over 0s until a 1, and takes that 1 and the seven bits after it
    as an instruction, 1AAAAOOO. WRITE (011) puts the next 16 bits in RAM
    word AAAA; STO (001) copies the RAM to the EEPROM; WREN (100) and WRDS
    (000) set and clear the write enable latch, which is clear at power-up
    and without which writes and stores are ignored. CE falling ends an
    instruction."""

    def __init__(self):
        self.ram, self.eeprom = [0xFFFF] * 16, [0xFFFF] * 16
        self.enabled, self.taken, self.ce, self.sk, self.log = False, [], 0, 0, []

    def step(self, ce, sk, di):
        if not ce:
            self.taken = []
        elif sk and not self.sk and (self.taken or di):
            self.taken.append(di)
            t = self.taken
            if len(t) == 8:
                op, address = value_of(t[5:]), value_of(t[1:5])
                if op == 0b100:
                    self.enabled = True
                elif op == 0b000:
                    self.enabled = False
                elif op == 0b001 and self.enabled:
                    self.eeprom = list(self.ram)
                if op != 0b011:
                    self.log.append(({0b100: "WREN", 0b000: "WRDS", 0b001: "STO"}.get(op, op), self.enabled))
            elif len(t) == 24 and value_of(t[5:8]) == 0b011:
                address, word = value_of(t[1:5]), value_of(t[8:])
                if self.enabled:
                    self.ram[address] = word
                self.log.append(("WRITE", address, word, self.enabled))
        self.ce, self.sk = ce, sk


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_x2444_novram(dut):
    """An X2444 NOVRAM on the Microwire controller, whose chip select is
    active high as the part's CE is: a write refused because the write
    enable latch is clear at power-up, the latch set, two words written to
    RAM, and the RAM stored in the EEPROM. Only writes: the part puts a
    read's first bit out as SK falls on the instruction's last bit and the
    rest as SK rises, and the controller reads DO only after SK rises, so
    that bit would be missed. The NOVRAM is a model written from the
    datasheet; sigrok's X2444M/P decoder, on its SPI decoder with CE active
    high, must name every instruction, with the address and word of each
    write."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    model = X2444Model()

    async def wires():
        while True:
            await FallingEdge(dut.clk)
            driven = int(dut.uio_out.value) & int(dut.uio_oe.value)
            model.step(driven & 1, (driven >> 1) & 1, (driven >> 2) & 1)

    line = lambda k: (lambda: (int(dut.uio_out.value) & int(dut.uio_oe.value)) >> k & 1)
    trace = sigrok.Trace(dut, {"ce": line(0), "sk": line(1), "di": line(2),
                               "do": lambda: (int(dut.uio_in.value) >> 3) & 1})
    bus = cocotb.start_soon(wires())
    chip = pe.Chip(sim_port(dut))
    writes = [(3, 0x1234), (5, 0xBEEF), (15, 0x8001)]

    @bridge
    def session():
        wire = more.Microwire(chip, firmware("microwire"))
        instruction = lambda address, op: bits_of(0x80 | (address << 3) | op, 8)
        wire.transfer(instruction(writes[0][0], 0b011) + bits_of(writes[0][1], 16))
        wire.transfer(instruction(0, 0b100))  # WREN
        for address, word in writes[1:]:
            wire.transfer(instruction(address, 0b011) + bits_of(word, 16))
        wire.transfer(instruction(0, 0b001))  # STO

    await session()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    bus.cancel()
    assert model.log == [("WRITE", 3, 0x1234, False), ("WREN", True), ("WRITE", 5, 0xBEEF, True),
                         ("WRITE", 15, 0x8001, True), ("STO", True)], model.log
    assert model.eeprom[3] == 0xFFFF and (model.eeprom[5], model.eeprom[15]) == (0xBEEF, 0x8001)
    if sigrok.available():
        decoder = "spi:clk=sk:mosi=di:miso=do:cs=ce:cs_polarity=active-high,x2444m"
        found = trace.decode(decoder, "x2444m")
        want = ["WRITE: 0x3 => 0x1234", "WREN", "WRITE: 0x5 => 0xbeef", "WRITE: 0xf => 0x8001", "STO"]
        assert texts(found) == want, texts(found)
        # DI held high through the word written to address 5: not 0xbeef.
        a, b = next((a, b) for a, b, text in found if text == "WRITE: 0x5 => 0xbeef")
        wrong = texts(trace.forced("di", (a + b) // 2, b, 1).decode(decoder, "x2444m"))
        assert wrong[:2] == want[:2] and wrong[2] != want[2] and wrong[3:] == want[3:], wrong


class CecFollower:
    """A CEC follower at [address], from the specification's timing table
    for receivers: a start bit is low for 3.5 to 3.9 ms of a 4.3 to 4.7 ms
    period; a bit is 2.05 to 2.75 ms long and low for 0.4 to 0.8 ms (a 1)
    or 1.3 to 1.7 ms (a 0). It acknowledges the blocks of a message sent
    to it by holding the line low for 1.5 ms from the ACK bit's edge. It
    looks at the line every [step] cycles of the 10 MHz clock."""

    def __init__(self, dut, address, step=200):
        self.dut, self.address, self.step = dut, address, step
        self.messages, self.errors = [], []

    @staticmethod
    def _within(us, lo, hi):
        return lo * 1000 <= us <= hi * 1000

    def _pulse(self, low, period):
        if self.ack_bit:
            self.ack_bit = False
            if period is not None and not self._within(period, 2.05, 2.75):
                self.errors.append(f"ACK bit {period} us long")
            self.bits = []
        elif self._within(low, 3.5, 3.9) and (period is None or self._within(period, 4.3, 4.7)):
            # A start bit begins a message whenever it comes.
            self.in_message, self.bits, self.blocks = True, [], []
        elif not self.in_message:
            self.errors.append(f"not a start bit: low {low} us")
        else:
            bit = 1 if self._within(low, 0.4, 0.8) else 0 if self._within(low, 1.3, 1.7) else None
            if bit is None or (period is not None and not self._within(period, 2.05, 2.75)):
                self.errors.append(f"a bit low {low} us of {period}")
                self.in_message = False
            else:
                self.bits.append(bit)

    async def run(self):
        dut, us = self.dut, self.step / 10
        t, line, fell, low, hold_until = 0, 1, None, 0, -1
        self.in_message, self.bits, self.blocks, self.ack_bit = False, [], [], False
        for_me = False
        while True:
            await ClockCycles(dut.clk, self.step)
            t += us
            chip_low = bool(int(dut.uio_oe.value) & 1) and not int(dut.uio_out.value) & 1
            now = 0 if chip_low or t < hold_until else 1
            drive_pin(dut, 0, now)
            if line and not now:
                if fell is not None:
                    self._pulse(low, t - fell)
                fell = t
                if self.in_message and len(self.bits) == 9:  # this pulse is the ACK bit
                    data = int("".join(map(str, self.bits[:8])), 2)
                    if not self.blocks:
                        for_me = data & 0xF == self.address
                    self.blocks.append(data)
                    self.ack_bit = True
                    if for_me:
                        hold_until = t + 1500
                    if self.bits[8]:
                        self.messages.append(self.blocks)
                        self.in_message = False
            elif not line and now and fell is not None:
                low = t - fell
            elif line and now and fell is not None and t - fell > 5000:
                self._pulse(low, None)
                fell = None
            line = now


@cocotb.test(timeout_time=900, timeout_unit="ms")
async def test_hdmi_cec(dut):
    """The HDMI-CEC initiator: a message a follower acknowledges; one to an
    address nobody has, which must stop at its header; and one to
    everyone. The follower is written from the specification's receiver
    timing and rejects any pulse outside it. sigrok's CEC decoder reads the
    same wire: it must name the three messages with their
    acknowledgements, and warn about nothing."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    follower = CecFollower(dut, 4)
    listening = cocotb.start_soon(follower.run())
    trace = sigrok.Trace(dut, {"cec": lambda: int(dut.uio_in.value) & 1})
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        cec = more.Cec(chip, firmware("cec"), address=1)
        return [cec.send(4, [0x04]), cec.send(5, [0x8F]), cec.send(15, [0x82, 0x10, 0x00])]

    got = await session()
    await ClockCycles(dut.clk, 60_000)
    trace.stop()
    listening.cancel()
    assert got == [True, False, True], got
    assert follower.errors == [], follower.errors
    assert follower.messages == [[0x14, 0x04], [0x1F, 0x82, 0x10, 0x00]], follower.messages
    if sigrok.available():
        found = trace.decode("cec")
        frames = lambda found: [t for a, b, t in found
                                if re.fullmatch(r"[0-9a-f]{2}(:[0-9a-f]{2})*", t) and b - a > 100_000]
        results = [t.rsplit("| R: ", 1)[1] for t in texts(found) if "| R: " in t]
        warnings = [t for t in texts(found) if re.search(r"Invalid|Expected|ERROR|exceeds|below", t)]
        assert frames(found) == ["14:04", "15", "1f:82:10:00"], frames(found)
        assert results == ["ACK", "NACK", "ACK"], results
        assert warnings == [], warnings
        # The first message's data block cut short by a line held high: not 14:04.
        a, b = next((a, b) for a, b, text in found if text == "14:04")
        wrong = frames(trace.forced("cec", (a + b) // 2, b, 1).decode("cec"))
        assert "14:04" not in wrong, wrong


def pjon_crc8(data):
    """PJON's CRC8, written here from its reference code: each byte into
    the low bits, then eight shifts right, adding 0x97 when a 1 falls out."""
    crc = 0
    for b in data:
        crc ^= b
        for _ in range(8):
            crc = (crc >> 1) ^ (0x97 if crc & 1 else 0)
    return crc


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_pjon_pjdl(dut):
    """A PJON packet over PJDL in mode 4 (pads 60 us, data bits 26 us): the
    chip sends the frame initializer, a synchronization pad before every
    byte, and the meta and end CRC8s; the host sends the receiver ID, the
    header configuration, the length, the sender ID and the payload.
    sigrok's PJDL decoder, with its PJON decoder on top, must read every
    field, find both CRCs right and warn about nothing."""
    await reset(dut)
    # The line has a pull-down: low while the chip does not drive it.
    trace = sigrok.Trace(dut, {"data": lambda: int(dut.uio_out.value) & int(dut.uio_oe.value) & 1})
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        return link.PjonPjdl(chip, firmware("pjdl")).send(42, [0x68], sender=1)

    got = await session()
    await ClockCycles(dut.clk, 3_200)  # a byte's time of idle line ends the frame
    trace.stop()
    header = [42, 0x02, 7]
    packet = header + [pjon_crc8(header), 1, 0x68]
    assert got == pjon_crc8(packet), (hex(got), hex(pjon_crc8(packet)))
    if sigrok.extra_available():
        decoder = "pjdl:data=data:mode=4,pjon"
        found = trace.decode(decoder, "pjon", extra=True)
        want = ["RX_ID 42", "CFG - - - - - - tx_info -", "LENGTH 7 (PAYLOAD 1)",
                "META_CRC %02x" % pjon_crc8(header), "TX_ID 1", "PAYLOAD 68",
                "END_CRC %02x" % pjon_crc8(packet), "RX 42 - TX 1 - DATA 68"]
        assert texts(found) == want, texts(found)
        # The line held high for bit 0 of the payload byte (a 0): the
        # decoders must read 69 and find the end CRC wrong.
        a = next(a for a, b, text in found if text == "PAYLOAD 68")
        s, e = next((s, e) for s, e, _ in trace.decode(decoder, "pjdl=bit_data", extra=True) if s >= a)
        wrong = texts(trace.forced("data", s, e, 1).decode(decoder, "pjon", extra=True))
        assert "PAYLOAD 69" in wrong and any("CRC mismatch" in t for t in wrong), wrong


@cocotb.test(timeout_time=20, timeout_unit="ms")
async def test_lfast_sipi(dut):
    """SIPI frames over LFAST at its low speed, 5 Mbit/s: the chip at 25 MHz,
    5 clocks a bit, every cycle. A write, a read and a request for the JTAG
    ID, back to back from the packet buffer. The chip makes each frame's
    sync pattern, the SIPI CRC-16 and the sleep bit. sigrok's LFAST decoder
    times the bits from the first one and its SIPI decoder on top must read
    every field and find every CRC right."""
    await reset(dut, period_ps=40_000)
    trace = sigrok.Trace(dut, {"data": lambda: int(dut.uio_out.value) & int(dut.uio_oe.value) & 1},
                         clock_hz=25_000_000)
    chip = pe.Chip(sim_port(dut))
    L = link.LfastSipi
    frames = [L.write_frame(0x40001000, 0xDEADBEEF, tag=1, channel=1),
              L.read_frame(0x40001000, tag=2, channel=1), L.id_frame(tag=3)]

    @bridge
    def session():
        L(chip, firmware("lfast")).send(frames)

    await session()
    await ClockCycles(dut.clk, 4_000)
    trace.stop()
    # Every level lasts a whole number of 5-clock bits, but for the idle
    # line between two frames.
    edges = [t for t, _ in trace.level("data")][1:]
    odd = [b - a for a, b in zip(edges, edges[1:]) if (b - a) % 5]
    assert len(odd) == 2 and all(d > 20 for d in odd), odd
    if sigrok.extra_available():
        fields = "lfast=sync:header_pl_size:header_ch_type:header_cts:sleep:warning"
        found = trace.decode("lfast:data=data,sipi", fields, extra=True)
        lfast = ["Sync OK", "96 bit / 12 byte", "Data Channel A", "0", "No LVDS sleep mode request",
                 "Sync OK", "64 bit / 8 byte", "Data Channel A", "0", "No LVDS sleep mode request",
                 "Sync OK", "32 bit / 4 byte", "Data Channel A", "0", "No LVDS sleep mode request"]
        assert texts(found) == lfast, texts(found)
        found = trace.decode("lfast:data=data,sipi", "sipi", extra=True)
        sipi = ["01", "Write 4 byte with ACK", "1", "40", "00", "10", "00", "DE", "AD", "BE", "EF", "CRC OK",
                "02", "Read 4 byte", "1", "40", "00", "10", "00", "CRC OK",
                "03", "Read 4-byte JTAG ID", "0", "CRC OK"]
        assert texts(found) == sipi, texts(found)
        # The line held high through the first data byte's top bit (DE's,
        # a 1, then its next, a 1, then a 0): the third bit held high makes
        # FE, and the CRC no longer fits.
        a, b = next((a, b) for a, b, text in found if text == "DE")
        bit = (b - a) // 8
        wrong = texts(trace.forced("data", a + 2 * bit, a + 3 * bit, 1).decode("lfast:data=data,sipi", "sipi",
                                                                              extra=True))
        assert "FE" in wrong and "DE" not in wrong and "CRC OK" not in wrong[:12], wrong


class KnxDevice:
    """A KNX TP1 device on the bus, written here from the TP1 rules: a bit
    is 104 us, a 0 a 35 us pulse at its start; a character is a start bit,
    8 data bits least significant first, even parity and a stop bit, and a
    telegram's characters start 13 bit times apart; its last byte is the
    checksum, the exclusive or of the others inverted. It reads each bit
    17 us in. When a telegram ends (no start bit 13 bit times after the
    last), it checks the checksum and, if the telegram is for [group],
    acknowledges as a KNX receiver does: 0xCC, 15 bit times after the last
    stop bit. It looks at the bus once a microsecond, every clock at 1 MHz,
    and is the bus's wired AND: it drives uio_in[0] low when either it or
    the chip pulls the line."""

    def __init__(self, dut, group):
        self.dut, self.group = dut, group
        self.telegrams, self.errors = [], []

    async def run(self):
        dut = self.dut
        t, prev, pull_until, start, chars, ack_at = 0, 1, set(), None, [], None
        while True:
            await RisingEdge(dut.clk)
            t += 1
            chip_low = bool(int(dut.uio_oe.value) & 1) and not int(dut.uio_out.value) & 1
            bus = 0 if chip_low or t in pull_until else 1
            drive_pin(dut, 0, bus)
            if start is not None and t == start + 17 + 104 * len(self.bits):
                self.bits.append(bus)
                if len(self.bits) == 11:
                    b = self.bits
                    byte = sum(b[1 + k] << k for k in range(8))
                    if b[0] != 0 or sum(b[1:10]) % 2 or b[10] != 1:
                        self.errors.append(("character", b))
                    chars.append((start, byte))
                    start = None
            if start is None and prev == 1 and bus == 0 and (not chars or t >= chars[-1][0] + 11 * 104):
                start, self.bits = t, []
            if chars and start is None and t == chars[-1][0] + 13 * 104 + 1:
                tel = [c for _, c in chars]
                self.telegrams.append(tel)
                if len(tel) > 1:
                    good = tel[-1] == knx_checksum(tel[:-1]) and tel[5] & 0x80
                    if not good:
                        self.errors.append(("telegram", tel))
                    elif (tel[3] << 8) | tel[4] == self.group:
                        first = chars[-1][0] + 26 * 104
                        bits = [0] + [(0xCC >> k) & 1 for k in range(8)] + [0, 1]
                        for k, v in enumerate(bits):
                            if v == 0:
                                pull_until |= set(range(first + 104 * k, first + 104 * k + 35))
                chars = []
            prev = bus


def knx_checksum(data):
    x = 0
    for b in data:
        x ^= b
    return ~x & 0xFF


@cocotb.test(timeout_time=300, timeout_unit="ms")
async def test_knx_tp1(dut):
    """KNX TP1: a light switched on, A_GroupValue_Write of 1 from 1.1.1 to
    the group 1/2/3. The chip at 1 MHz with a tick of 1 us (CLKDIV 1; 10
    at 10 MHz, 50 at 50 MHz give the same ticks): 104 us bits, 35 us
    pulses, 9615 bit/s. The chip makes the characters, the parity bits and
    the checksum; a device written from the TP1 rules acknowledges, and
    the host gets the ACK the chip read. Two KNX decoders for sigrok by
    others read the bus. mwalle's (knx-tp1) reads every field; its
    application row says "Invalid" for this telegram, because it looks the
    APCI up with the value's 6 bits still in it (0x81 where its table has
    0x80): a GroupValueWrite of 0 it names, one of 1 it does not. selfbus's
    (knx) reads every byte and the telegram, and checks the checksum. Both
    print group addresses as 4/4/8 bits, so 1/2/3 (0x0A03) shows as
    0/10/3. On the real bus the levels are 30 V DC through a transceiver;
    here the pin is the bus's wired AND, open-drain."""
    await reset(dut, period_ps=1_000_000)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    device = KnxDevice(dut, rail.KnxTp1.group(1, 2, 3))
    listening = cocotb.start_soon(device.run())
    trace = sigrok.Trace(dut, {"knx": lambda: int(dut.uio_in.value) & 1}, clock_hz=1_000_000)
    chip = pe.Chip(sim_port(dut))
    k = rail.KnxTp1
    telegram = k.group_write(k.individual(1, 1, 1), k.group(1, 2, 3), 1)

    @bridge
    def session():
        return k(chip, firmware("knx_tx"), clock_hz=1_000_000).send(telegram)

    got = await session()
    await ClockCycles(dut.clk, 500)
    trace.stop()
    listening.cancel()
    assert got == k.ACK, got
    assert device.errors == [], device.errors
    assert device.telegrams == [telegram + [knx_checksum(telegram)], [0xCC]], device.telegrams
    # Every pulse on the bus 35 us long, and every one of the chip's on the
    # 104 us grid of its character.
    pulses = trace.low_pulses("knx")
    assert all(b - a == 35 for a, b in pulses), pulses
    starts = [a for a, _ in pulses]
    assert all((a - starts[0]) % 104 == 0 for a in starts), starts
    if sigrok.extra_available():
        tp1 = "knx-tp1:knx=knx"
        want = ["Data Standard Frame, Low Priority", "Source Address:1/1/1", "Destination Address:0/10/3",
                "Group Address, Hop count:6, Length:1", "Invalid", "T_Data_Broadcast/T_Data_Group",
                "FCS OK", "ACK"]
        rows = "knx-tp1=link:transport:application:parity-err:stop-err"
        assert texts(trace.decode(tp1, rows, extra=True)) == want, texts(trace.decode(tp1, rows, extra=True))
        found = trace.decode("knx:rx=knx", extra=True, srzip=True)
        want2 = ["bc", "11", "01", "0a", "03", "e1", "00", "81", "3a",
                 "1.1.1 to 0/10/3: Group Value_Write: 1", "ACK", "cc"]
        assert texts(found) == want2, texts(found)
        # The bus held released through the pulse of the destination's
        # bit 2 (0x03: a 0): 0x07, a parity error and a wrong checksum.
        a = next(a for a, b, text in found if text == "03")
        p = next((s, e) for s, e in pulses if s > a + 104 * 2)
        forced = trace.forced("knx", p[0], p[1], 1)
        wrong = texts(forced.decode(tp1, rows, extra=True))
        assert "Destination Address:0/10/7" in wrong and "Parity error" in wrong and "FCS OK" not in wrong, wrong
        wrong2 = texts(forced.decode("knx:rx=knx", extra=True, srzip=True))
        assert "07" in wrong2 and "Parity Err" in wrong2 and "Checksum Err" in wrong2, wrong2


@cocotb.test(timeout_time=20, timeout_unit="ms")
async def test_mvb(dut):
    """MVB (IEC 61375-3-1): a master frame asking for process data port
    0x123, 4 bytes (function code 1), and a slave frame of 32 bits
    answering it, back to back from the packet buffer. The chip at 36 MHz
    (a period of 27.778 ns, the nearest the simulator's picoseconds give,
    8 ppm slow), 12 clocks a half bit: 1.5 Mbit/s; at 40 MHz no whole
    number of clocks makes an MVB bit. The chip makes the start
    delimiters, the Manchester code, each check sequence (CRC-7, the
    parity bit, inverted) and the end delimiter. The MVB decoder for sigrok
    by Libor Tomsik reads both frames and finds both check sequences
    right. The recording's VCD has whole nanoseconds, so it says 27 ns a
    sample and sigrok takes 37 MHz: the decoder counts samples (12 to its
    half-bit tick at 37 MHz, as at 36), and 12 is what the chip gives. The real bus
    is RS-485 or transformer coupled: pin 0 is the line driver's data,
    pin 1 its enable. The decoder ends a frame at the first pair of half
    bits that is not a bit, and needs it before the line goes quiet: the
    chip's NH end delimiter, then the silent line, low, give it that. It
    does not check a master frame's length."""
    await reset(dut, period_ps=27_778)
    trace = sigrok.Trace(dut, {"mvb": lambda: int(dut.uio_out.value) & int(dut.uio_oe.value) & 1},
                         clock_hz=36_000_000)
    enable = sigrok.Trace(dut, {"de": lambda: ((int(dut.uio_out.value) & int(dut.uio_oe.value)) >> 1) & 1},
                          clock_hz=36_000_000)
    chip = pe.Chip(sim_port(dut))
    M = rail.Mvb

    @bridge
    def session():
        M(chip, firmware("mvb")).send([M.master(0x123, 4), M.slave([0xCAFE, 0x0042])])

    await session()
    await ClockCycles(dut.clk, 6_000)
    trace.stop()
    enable.stop()
    # Two frames, each with every edge on its 12-clock half bits, and the
    # driver enabled from its start bit to the end of its end delimiter.
    de = enable.level("de")
    frames = [(a, b) for (a, v), (b, _) in zip(de, de[1:]) if v == 1]
    assert len(frames) == 2, de
    edges = [t for t, _ in trace.level("mvb")][1:]
    for a, b in frames:
        inside = [t for t in edges if a <= t <= b]
        assert inside[0] == a and inside[-1] == b and all((t - a) % 12 == 0 for t in inside), (a, b, inside)
    assert [b - a for a, b in frames] == [12 * (18 + 48 + 2), 12 * (18 + 80 + 2)], frames
    if sigrok.extra_available():
        found = trace.decode("mvb:mvb=mvb", extra=True)
        fields = [t for t in texts(found) if t not in ("0", "1")]
        assert fields == ["Master p", "0x31", "0x1", "0x123", "PD 4B", "291", "Slave p", "0x8c", "0xcafe0042"], fields
        # The slave frame's last data bit (0x0042's bit 0, a 0) turned to a 1.
        s = frames[1][0] + 12 * (18 + 2 * 31)
        wrong = texts(trace.forced("mvb", s, s + 12, 1).forced("mvb", s + 12, s + 24, 0).decode("mvb:mvb=mvb", extra=True))
        assert "CRC Error" in wrong and "0xcafe0042" not in wrong, [t for t in wrong if t not in ("0", "1")]


@cocotb.test(timeout_time=500, timeout_unit="ms")
async def test_ltc_timecode(dut):
    """SMPTE linear timecode at 25 frames a second, three frames from
    23:59:59:22 with user bits 1 2 3 4 A B C D, at the real rate: 2000
    bit/s, the chip at 400 kHz with a tick of 2.5 us (CLKDIV 1; 25 at 10
    MHz and 125 at 50 MHz give the same), so the 120 ms of timecode take
    48,000 clocks. The chip makes the biphase mark code, the sync words
    and each frame's polarity bit; the host sends each frame's time. The
    LTC decoder for sigrok (an unmerged pull request) uses the first sync
    word to lock and reads the next two frames' times and user bits. Here
    every edge must be on the 100-clock half bits, and every frame start
    at the same level, which is what the polarity bit is for. A real LTC
    output is an audio level: the pin needs a level shifter."""
    await reset(dut, period_ps=2_500_000)
    trace = sigrok.Trace(dut, {"data": lambda: int(dut.uio_out.value) & 1}, clock_hz=400_000)
    chip = pe.Chip(sim_port(dut))
    user = (1, 2, 3, 4, 0xA, 0xB, 0xC, 0xD)

    @bridge
    def session():
        rail.Ltc(chip, firmware("ltc"), clock_hz=400_000).send(
            [((23, 59, 59, f), user) for f in (22, 23, 24)])

    await session()
    level = trace.level("data")
    while len(level) < 100 or trace.n - level[-1][0] < 1_000:
        await ClockCycles(dut.clk, 500)
        level = trace.level("data")
    trace.stop()
    # The first change is the pin made an output, at its reset level
    # (high); the program's first edge, low, is the next.
    edges = [t for t, _ in level][2:]
    assert all((t - edges[0]) % 100 == 0 for t in edges), edges
    # The level after each sync word's last edge, and at the frames' starts.
    gaps = [b - a for a, b in zip(edges, edges[1:])]
    halves = [g // 100 for g in gaps]
    bits, i = [], 0
    while i < len(halves):
        if halves[i] == 1:
            bits.append(1)
            i += 2
        else:
            bits.append(0)
            i += 1
    sync = [0, 0] + [1] * 12 + [0, 1]
    ends = [k + 16 for k in range(len(bits) - 15) if bits[k:k + 16] == sync]
    assert len(ends) == 3, ends
    assert all(sum(bits[e - 80:e]) % 2 == 0 for e in ends), "a frame with an odd number of 1s"
    if sigrok.extra_available():
        found = trace.decode("ltc:data=data", "ltc=frame", extra=True)
        assert texts(found) == ["23:59:59:23", "23:59:59:24"], texts(found)
        users = texts(trace.decode("ltc:data=data", "ltc=userl:userh", extra=True))
        assert users[-16:] == [": %X" % u for u in user] * 2, users
        # The line held at its level through the last frame's first bit:
        # that frame is lost, or read as another time.
        start = next(t for t in edges if t >= found[0][1])
        lv = [v for t, v in level if t < start][-1]
        wrong = texts(trace.forced("data", start, start + 200, lv).decode("ltc:data=data", "ltc=frame", extra=True))
        assert wrong != texts(found) and "23:59:59:24" not in wrong, wrong


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_dcc(dut):
    """DCC, the track signal of a model railway (NMRA S-9.2), from the chip
    as a command station's signal generator: an idle packet, locomotive 3
    to full speed forward in 28 steps, its headlight and F1 on, and
    locomotive 1234 (a long address) to step 100 of 128. The chip is clocked at
    1 MHz with a 1 us tick (CLKDIV 1; 10 at 10 MHz, 40 at 40 MHz). It makes
    the preamble, the start bits, the error detection byte, the end bit and
    every half period; the host gives the bytes. Every half must be exactly
    58 us (a 1) or 100 us (a 0) and the rails always opposite. Two DCC
    decoders this project did not write read the rails: one from a sigrok
    pull request (by ZIMO, a maker of DCC decoders), which checks each
    packet's error detection byte and names the commands, and littleyoda's.
    Then one half period is stretched on the P rail and the packet it is in
    must no longer be read."""
    await reset(dut, period_ps=1_000_000)
    trace = sigrok.Trace(dut, {"p": lambda: int(dut.uio_out.value) & 1,
                               "n": lambda: (int(dut.uio_out.value) >> 1) & 1}, clock_hz=1_000_000)
    chip = pe.Chip(sim_port(dut))
    packets = [rail.Dcc.IDLE, rail.Dcc.speed28(3, 28), rail.Dcc.functions(3, f0=True, f1=True),
               rail.Dcc.speed128(1234, 100)]

    @bridge
    def session():
        rail.Dcc(chip, firmware("dcc"), clock_hz=1_000_000).send(packets)

    await session()
    # The last packet's end bit, 16 more ones and the next start bit's
    # first half, where the chip waits for a byte.
    level = trace.level("p")
    while trace.n - level[-1][0] < 3_000:
        await ClockCycles(dut.clk, 500)
        level = trace.level("p")
    trace.stop()
    edges = [t for t, _ in level][1:]  # the first: the pin made an output
    halves = [b - a for a, b in zip(edges, edges[1:])]
    assert set(halves) == {58, 100}, sorted(set(halves))
    # From the first half period on, N changes exactly when P does.
    n_edges = [t for t, _ in trace.level("n") if t >= edges[0]]
    assert n_edges == edges, "the rails are not opposite"
    if sigrok.extra_available():
        zimo = "dcc:p=p:n=n"
        rows = "dcc=idle_address:idle_instr:loco_address:loco_instr:frame_checksum"
        found = texts(trace.decode(zimo, rows, extra=True))
        assert found == [
            "Idle", "Digital Decoder Idle", "Checksum \u2714", "Checksum \u2714",
            "Basic Loco=3", "Speed and Direction: Direction=1 | Speed=28/28", "Checksum \u2714", "Checksum \u2714",
            "Basic Loco=3", "Function Group - F0-F4: F0=1 | F1=1 | F2=0 | F3=0 | F4=0", "Checksum \u2714",
            "Checksum \u2714",
            "Extended Loco=1234", "Advanced Operations - 128 Speed Step Control", "Direction=1 | Speed=100/128",
            "Checksum \u2714", "Checksum \u2714"], found
        other = texts(trace.decode("dcc_littleyoda:data=p", "dcc_littleyoda=frame1:error", extra=True))
        assert other.count("Checksum: OK") == 4 and "Checksum" not in other, other
        # Stretch one half period of a 1 in the speed packet's instruction
        # byte (0x7F, its bits 6-0 all 1s) by holding both rails where they
        # are for 120 us: the packet must no longer be read.
        speed = next(a for a, _, text in trace.decode(zimo, "dcc=loco_instr", extra=True)
                     if text.startswith("Speed and Direction"))
        start = next(t for t in edges if t > speed + 200)
        lv = [v for t, v in level if t <= start][-1]
        stretched = trace.forced("p", start, start + 120, lv).forced("n", start, start + 120, 1 - lv)
        wrong = texts(stretched.decode(zimo, rows, extra=True))
        assert "Speed and Direction: Direction=1 | Speed=28/28" not in wrong, wrong



@cocotb.test(timeout_time=2000, timeout_unit="ms")
async def test_opentherm(dut):
    """OpenTherm v2.2, a room thermostat and a boiler on one chip: the
    same program on two threads, the master (thread 0) driving P0 and
    reading P1, the slave (thread 1) driving P1 and reading P0. The
    thermostat's host asks for the boiler's status (giving its own:
    heating and hot water on), the boiler water's temperature, writes a
    setpoint of 55 C and asks for the boiler's configuration; the boiler's
    host answers each request the slave hands it. The chip makes every
    parity bit and the Manchester code, checks each frame it receives,
    and keeps the protocol's times: the answer 20 to 800 ms after the
    request, the next request 100 ms after the answer. It is clocked at 100 kHz
    with CLKDIV 5, a 50 us tick (CLKDIV 2000 at 40 MHz). Every half bit
    must be exactly 500 us, and every frame 34 bits.

    An OpenTherm decoder this project did not write reads both lines:
    sigrok pull request 120 (by MaxWolf), which checks each frame's
    timing, start and stop bits and parity, and names the data-ids. It
    reports a frame only when the next edge on its line arrives, so the
    fourth exchange is there to close the third, and is not reported
    itself. Two of its bugs show in what it says, and are asserted as it
    says them: it never describes a WRITE-ACK (pd.py line 273 tests for
    message type 1 where WRITE-ACK is 5), and its description of a
    WRITE-DATA drops the value written (otdecoder.py line 512 replaces
    the text that holds it); its frame row has the value either way. Then
    one bit of the second request (bit 0 of its data-id) is turned over on
    the recorded line, and the decoder must read another data-id and a
    parity error."""
    clock_hz = 100_000
    await reset(dut, period_ps=1_000_000_000_000 // clock_hz)
    trace = sigrok.Trace(dut, {"m": lambda: int(dut.uio_out.value) & 1,
                               "s": lambda: (int(dut.uio_out.value) >> 1) & 1}, clock_hz=clock_hz)
    chip = pe.Chip(sim_port(dut))
    OT = rail.OpenTherm
    requests = [(OT.READ_DATA, 0, 0x0300), (OT.READ_DATA, 25, 0), (OT.WRITE_DATA, 1, OT.f88(55)),
                (OT.READ_DATA, 3, 0)]

    def boiler(msg_type, data_id, value):
        if msg_type == OT.READ_DATA and data_id == 0:  # its status after the master's: heating, flame on
            return OT.READ_ACK, 0, (value & 0xFF00) | 0x0A
        if msg_type == OT.READ_DATA and data_id == 25:  # the boiler water: 45.5 C
            return OT.READ_ACK, 25, OT.f88(45.5)
        if msg_type == OT.READ_DATA and data_id == 3:  # its configuration: hot water present
            return OT.READ_ACK, 3, 0x0100
        if msg_type == OT.WRITE_DATA:
            return OT.WRITE_ACK, data_id, value
        return OT.UNKNOWN_DATAID, data_id, value

    @bridge
    def session():
        ot = OT(chip, firmware("opentherm"), clock_hz=clock_hz)
        heard, answers, todo = [], [], list(requests)
        for r in todo[:2]:  # two frames fill the master's FIFO
            ot.send(*r)
        todo = todo[2:]
        while len(answers) < len(requests):
            if ot.waiting(slave=True):
                heard.append(ot.receive(slave=True))
                ot.send(*boiler(*heard[-1]), slave=True)
            if ot.waiting():
                answers.append(ot.receive())
                if todo:
                    ot.send(*todo.pop(0))
        return heard, answers

    heard, answers = await session()
    trace.stop()
    assert heard == requests and answers == [boiler(*r) for r in requests], (heard, answers)

    def frames(name):  # each frame's edges, (sample, level); a sample is 10 us
        groups = [[]]
        for t, v in trace.level(name)[1:]:
            if groups[-1] and t - groups[-1][-1][0] > 200:
                groups.append([])
            groups[-1].append((t, v))
        return [g for g in groups if len(g) > 1]  # not the line first driven low

    sent, back = frames("m"), frames("s")
    assert len(sent) == len(back) == 4, (len(sent), len(back))
    for g in sent + back:
        halves = {b - a for (a, _), (b, _) in zip(g, g[1:])}
        assert g[0][1] == 1 and halves <= {50, 100} and g[-1][0] - g[0][0] == 3350, (g[0], halves)
    for q, a in zip(sent, back):
        assert 2_000 <= a[0][0] - (q[-1][0] + 50) <= 80_000, "an answer not 20 to 800 ms after its request"
    for a, q in zip(back, sent[1:]):
        assert q[0][0] - (a[-1][0] + 50) >= 10_000, "a request less than 100 ms after an answer"
    if sigrok.extra_available():
        rows = "opentherm=frame:otx:warnings:timing"
        found = trace.decode("opentherm:ot=m", rows, extra=True)
        assert texts(found) == [
            "Frame M2S READ-DATA(0) 0/0x0 768/0x300",
            "Descr:  Read input value: Master/slave status; +MS: CH enable; +MS: DHW enable;"
            " -MS: Cooling enable; -MS: OTC active; -MS: CH2 enable; -MS: Summer mode; -MS: DHW blocked;"
            " -MS: reserved",
            "Frame M2S READ-DATA(0) 25/0x19 0/0x0", "Descr: Boiler flow water temperature",
            "Frame M2S WRITE-DATA(1) 1/0x1 14080/0x3700",
            "Descr: CH water temperature Setpoint: CH water temperature Setpoint"], texts(found)
        found_s = texts(trace.decode("opentherm:ot=s", rows, extra=True))
        assert found_s == [
            "Frame S2M READ-ACK(4) 0/0x0 778/0x30a",
            "Descr: Master/slave status Response: Master/slave status; +MS: CH enable; +MS: DHW enable;"
            " -MS: Cooling enable; -MS: OTC active; -MS: CH2 enable; -MS: Summer/winter mode;"
            " -MS: DHW blocking; -MS: reserved; -SS: Fault; +SS: CH mode; -SS: DHW mode; +SS: Flame on;"
            " -SS: Cooling on; -SS: CH2 active; -SS: Diagnostic/service indication;"
            " -SS: Electricity production",
            "Frame S2M READ-ACK(4) 25/0x19 11648/0x2d80",
            "Descr: Boiler flow water temperature Response: Boiler flow water temperature; 45.5°C",
            "Frame S2M WRITE-ACK(5) 1/0x1 14080/0x3700"], found_s
        # Bit 0 of the second request's data-id is its 17th bit (after the
        # start bit and 15 more), a 1: high then low. Turned over, low then
        # high, it makes the data-id 24 and the parity odd.
        start = next(a for a, _, text in found if text.startswith("Frame M2S READ-DATA(0) 25/"))
        bit = start + 16 * 100
        wrong = texts(trace.forced("m", bit, bit + 50, 0).forced("m", bit + 50, bit + 100, 1)
                      .decode("opentherm:ot=m", rows, extra=True))
        assert ("Frame M2S READ-DATA(0) 25/0x19 0/0x0" not in wrong
                and "Frame M2S READ-DATA(0) 24/0x18 0/0x0" in wrong and "ParityError" in wrong), wrong

@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_adb(dut):
    """Apple Desktop Bus with the chip at both ends: the host on thread 0
    (pin 0) and a keyboard at address 2 on threads 1 and 2 (pin 1, and pin
    2 high while it holds a reply), both pins open-drain and joined here
    as one wire, low when either pulls. The chip is clocked at 1 MHz with a 5 us
    tick (CLKDIV 5; 50 at 10 MHz, 200 at 40 MHz). The keyboard is given H
    and I going down, then both going up, then later Shift going down; the
    host asks it four times for register 0 (the fourth time it has nothing
    new and must not answer), asks address 3, where nothing is, lights the
    keyboard's Caps Lock with Listen register 2, and ends with a Flush.
    Every low on the wire is 800 us (an attention), 35 us (a 1) or 65 us (a
    0), and each reply starts 200 us after its command's stop bit (140 to
    260 allowed). tmk's ADB decoder for sigrok, which this project did not
    write, reads the wire: every command, every attention, and each data
    packet's bytes. It names the sync after an attention "Start(1)", marks
    a stop bit only when the line next falls (so the last one is not
    marked), and does not check the stop-to-start time or the timing
    tolerances; it cannot tell the host's bits from a device's. Then one
    bit of the first reply is held low 30 us longer on the wire, a 1 made
    a 0, and the decoder must read that byte differently."""
    await reset(dut, period_ps=1_000_000)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF

    def pulled(k):
        return (int(dut.uio_oe.value) >> k) & 1 and not (int(dut.uio_out.value) >> k) & 1

    async def wire():
        while True:
            await RisingEdge(dut.clk)
            bus = 0 if pulled(0) or pulled(1) else 1
            dut.uio_in.value = (int(dut.uio_in.value) & ~3) | (3 * bus)

    joined = cocotb.start_soon(wire())
    trace = sigrok.Trace(dut, {"adb": lambda: int(dut.uio_in.value) & 1, "kbd": lambda: int(not pulled(1))},
                         clock_hz=1_000_000)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        adb = link.Adb(chip, firmware("adb_host"), firmware("adb_keyboard"), clock_hz=1_000_000)
        adb.keys(0x04, 0x22)  # H and I down
        adb.keys(0x84, 0xA2)  # both up
        got = [adb.talk(2)]
        adb.listen(2, 2, [0xFF, 0xFD])  # Caps Lock lit
        got += [adb.talk(2), adb.talk(2), adb.talk(3)]
        lights = adb.lights()
        adb.keys(0x38)  # Shift down
        got.append(adb.talk(2))
        adb.flush(2)
        return got, lights

    got, lights = await session()
    await ClockCycles(dut.clk, 3_000)
    trace.stop()
    joined.cancel()
    assert got == [[0x04, 0x22], [0x84, 0xA2], None, None, [0x38, 0xFF]], got
    assert lights == (0xFF, 0xFD), lights
    lows = trace.low_pulses("adb")
    assert sorted({b - a for a, b in lows}) == [35, 65, 800], sorted({b - a for a, b in lows})
    # The keyboard's pulls: three replies of a start bit, 16 bits and a
    # stop bit, each 200 us (a tick either way) after a stop bit.
    kbd = trace.low_pulses("kbd")
    assert len(kbd) == 3 * 18 and {b - a for a, b in kbd} <= {35, 65}, kbd
    starts = [a for k, (a, _) in enumerate(kbd) if k % 18 == 0]
    gaps = [s - max(b for a, b in lows if b < s) for s in starts]
    assert all(195 <= g <= 205 for g in gaps), gaps
    if sigrok.extra_available():
        rows = "adb=attn:start:stop:data:flush:listen:talk"
        found = trace.decode("adb:data=adb", rows, extra=True)

        def command(text):
            return ["Attn:800", "Start(1)", text, "Stop(0)"]

        def packet(*data):
            return ["Start(1)", *data, "Stop(0)"]

        talk2 = command("Talk($2,r0) 2C")
        want = (talk2 + packet("04", "22") + command("Listen($2,r2) 2A") + packet("FF", "FD")
                + talk2 + packet("84", "A2") + talk2 + command("Talk($3,r0) 3C") + talk2
                + packet("38", "FF") + ["Attn:800", "Start(1)", "Flush:21"])
        assert texts(found) == want, texts(found)
        # The first reply's first byte, 0x04: its bit 5 is a 1, and held
        # low to 65 us it is a 0, so the decoder must read 0x00.
        a = next(a for a, _, text in found if text == "04")
        wrong = texts(trace.forced("adb", a + 5 * 100 + 35, a + 5 * 100 + 65, 0).decode("adb:data=adb", rows,
                                                                                          extra=True))
        assert wrong == want[:5] + ["00"] + want[6:], wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_joybus(dut):
    """Joybus, the N64 and GameCube controller bus, with both ends on the
    chip: a console on thread 0 (P0) and a wired GameCube controller on
    thread 1 (P1), open-drain, joined here to the one line with its
    pull-up. The console sends what a GameCube sends as it starts, in an
    N64's 4 us bits: identify, origin, two polls (the second with the
    rumble motor on), a reset; then an N64 button read, which a GameCube
    controller does not answer. The test clocks the chip at 8 MHz, for a
    0.25 us tick (CLKDIV 2; 10 at 40 MHz, the clock the chip is designed
    for). Every low on the line must be 1 us (a 1, or the console's stop
    bit), 3 us (a 0) or 2 us (the controller's stop bit), and every answer
    must begin the same time after the console's stop bit. The host must
    get each answer.

    Two Joybus decoders this project did not write read the line. loopj's
    (joybus) names each command from its table of lengths and reads every
    byte of the command and the answer; for the N64 read it waits for the
    4 bytes its table says and reports the timeout. kipcode66's (gamecube)
    knows only the GameCube's commands and reads the buttons, sticks and
    triggers from each poll and origin. It forgets a message when the line
    is quiet for 10 us, so an answer must begin within 10 us of the
    console's stop bit (5 us here). It calls a 0x41 answer's last two
    bytes Origin X and Y, and does not name 0x01. Then the first bit of
    the main stick's X in the first poll's answer (0xC0) is held low for
    3 us, a 0: both must read 0x40, and nothing else may change."""
    await reset(dut, period_ps=125_000)
    dut.uio_in.value = 0xFF

    async def line():  # low while either end pulls it: the wired AND
        while True:
            await RisingEdge(dut.clk)
            low = int(dut.uio_oe.value) & ~int(dut.uio_out.value) & 3
            dut.uio_in.value = (int(dut.uio_in.value) & ~3) | (0 if low else 3)

    wire = cocotb.start_soon(line())
    trace = sigrok.Trace(dut, {"si": lambda: int(dut.uio_in.value) & 1}, clock_hz=8_000_000)
    chip = pe.Chip(sim_port(dut))
    J = misc.Joybus
    states = [J.state(), J.state(0x0180, stick=(0xC0, 0x80)),  # at rest; A, the stick right
              J.state(0x1290, stick=(0x80, 0x20), triggers=(0x40, 0))]  # B, Start, Z, stick down, L

    @bridge
    def session():
        j = J(chip, firmware("joybus_console"), firmware("joybus_controller"), clock_hz=8_000_000)
        got = []
        j.give(states[0])
        got += [j.identify(), j.origin()]
        j.give(states[1])
        got.append(j.poll())
        j.give(states[2])
        got.append(j.poll(rumble=True))
        j.give(J.state())  # the controller listens only with a state to give
        got += [j.reset(), j.transfer([0x01], 4)]
        return got

    got = await session()
    await ClockCycles(dut.clk, 400)
    trace.stop()
    wire.cancel()
    assert got == [J.IDENTITY, states[0] + [0, 0], states[1], states[2], J.IDENTITY, None], got
    pulses = trace.low_pulses("si")
    assert {b - a for a, b in pulses} == {8, 16, 24}, sorted({b - a for a, b in pulses})
    gaps = [b[0] - a[1] for a, b in zip(pulses, pulses[1:])]
    assert len([g for g in gaps if 24 < g < 400]) == 5 and {g for g in gaps if 24 < g < 400} == {40}, gaps
    if sigrok.extra_available():
        loopj, rows = "joybus:si=si", "joybus=command:command_data_byte:response_data_byte:error"
        found = texts(trace.decode(loopj, rows, extra=True))
        data = lambda bs: ["Data: 0x%02X" % b for b in bs]  # noqa: E731
        want = (["Command: Info"] + data(J.IDENTITY) + ["Command: Read Origin"] + data(states[0] + [0, 0])
                + ["Command: Short Poll"] + data([0x03, 0x00] + states[1])
                + ["Command: Short Poll"] + data([0x03, 0x01] + states[2])
                + ["Command: Reset"] + data(J.IDENTITY) + ["Command: Controller State", "Response timeout"])
        assert found == want, found
        gc, gc_rows = "gamecube:data=si", "gamecube=cmd:resp:warning"
        found2 = texts(trace.decode(gc, gc_rows, extra=True))
        probe = ["Standard Wired GC Controller with Rumble", "Rumble mode:OFF;Poll mode:3"]
        want2 = (["PROBE"] + probe
                 + ["ORIGIN", "Buttons:", "Analog X: 0", "Analog Y: 0", "C-Stick X: 0", "C-Stick Y: 0",
                    "L:0", "R:0", "Origin X: 0", "Origin Y: 0"]
                 + ["STATUS", "Mode: 0x03", "Rumble: OFF", "Buttons: A", "Analog X: 64", "Analog Y: 0",
                    "C-Stick X: 0", "C-Stick Y: 0", "L:0", "R:0"]
                 + ["STATUS", "Mode: 0x03", "Rumble: ON", "Buttons: BSZ", "Analog X: 0", "Analog Y: -96",
                    "C-Stick X: 0", "C-Stick Y: 0", "L:64", "R:0"]
                 + ["RESET"] + probe)
        assert found2 == want2, found2
        # The stick's 0xC0: its first bit, a 1, held low for 3 us, a 0.
        a = next(a for a, _, text in trace.decode(loopj, rows, extra=True) if text == "Data: 0xC0")
        flipped = trace.forced("si", a, a + 24, 0)
        wrong = texts(flipped.decode(loopj, rows, extra=True))
        k = found.index("Data: 0xC0")
        assert wrong == found[:k] + ["Data: 0x40"] + found[k + 1:], wrong
        wrong2 = texts(flipped.decode(gc, gc_rows, extra=True))
        k = found2.index("Analog X: 64")
        assert wrong2 == found2[:k] + ["Analog X: -64"] + found2[k + 1:], wrong2


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_iebus(dut):
    """IEBus mode 2 (NEC's Inter Equipment Bus, between car audio units)
    with the chip at both ends of one bus: the master on thread 0 and pin
    0, a unit at address 0x123 on thread 1 and pin 1, both open-drain, the
    bus their wired AND (low is the dominant level; on a car the pins go
    to an IEBus driver and receiver). The chip at 10 MHz with a 1 us tick
    (CLKDIV 10). Three frames from master 0x0A5: three bytes written to
    the unit, which acknowledges every field; a byte to 0x456, which
    nobody is, so the slave address is not acknowledged and the master
    stops there; and two bytes broadcast, which the unit leaves alone. The
    chip makes the start bit, the timing of every bit, the parity bits
    and the ACK bits: as master it reads them, as the unit it sends them.
    Each start bit must be exactly 170 us low, every bit 39 us from the
    last, a 1 exactly 20 us low and a 0 exactly 32 us, and each of the
    unit's ACKs 31.2 us. The IEBus decoder for sigrok from pull request
    106 (by Maciej Grela) reads all three frames and checks each parity
    bit. It reads each bit by the level 27 us after its falling edge and
    checks no timing at all: a start bit is anything low 100 us or more,
    and a bit of any length is read. That is why the timing is checked
    here on the recording. It knows mode 2 only, shows ACK bits for
    unicast frames only, and names control 0xE WRITE_CMD. Its error path
    for an unknown bus polarity uses a name it never defines (unreachable
    here: the option is one of its two values). Then the line is held low
    through the release of a 1 in the first data byte (0x12): the decoder
    must read 0x02 and find the parity wrong."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF

    async def bus():
        """Pins 0 and 1 joined: the line is low when either pulls it."""
        while True:
            await RisingEdge(dut.clk)
            oe, out = int(dut.uio_oe.value), int(dut.uio_out.value)
            low = oe & ~out & 3
            level = 0 if low else 1
            dut.uio_in.value = (int(dut.uio_in.value) & ~3) | (level * 3)

    wired = cocotb.start_soon(bus())
    trace = sigrok.Trace(dut, {"bus": lambda: int(dut.uio_in.value) & 1})
    chip = pe.Chip(sim_port(dut))
    B = auto.IeBus
    got = []

    @bridge
    def session():
        iebus = B(chip, firmware("iebus_master"), firmware("iebus_slave"), unit=0x123)
        got.append(iebus.send(0x0A5, 0x123, B.WRITE_DATA, [0x12, 0x34, 0xAB]))
        got.append(iebus.send(0x0A5, 0x456, B.WRITE_COMMAND, [0x01]))
        got.append(iebus.send(0x7FF, 0x123, B.WRITE_DATA, [0x00, 0xFF], broadcast=True))
        got.append(iebus.received())

    await session()
    await ClockCycles(dut.clk, 500)
    trace.stop()
    wired.cancel()
    assert got == [6, 0, 5, [(0x0A5, 0xF, [0x12, 0x34, 0xAB])]], got
    # Samples are 0.1 us. A frame: the start bit, 170 us low and 20 us
    # high, then a bit every 39 us until the next frame's start bit.
    pulses = trace.low_pulses("bus")
    starts = [k for k, (a, b) in enumerate(pulses) if b - a == 1700]
    assert len(starts) == 3 and starts[0] == 0, [b - a for a, b in pulses]
    # Every bit a 1 (20 us low) or a 0 (32 us), but the unit's six ACKs:
    # 31.2 us, as it counts from the edge it saw through its pin.
    bits = [b - a for a, b in pulses if b - a != 1700]
    assert set(bits) == {200, 320, 312} and bits.count(312) == 6, bits
    for k, s in enumerate(starts):
        end = starts[k + 1] if k + 1 < len(starts) else len(pulses)
        falls = [a for a, _ in pulses[s:end]]
        assert falls == [falls[0] + (1900 + 390 * (j - 1) if j else 0) for j in range(len(falls))], falls
    # Bits per frame: broadcast bit, master address and parity, slave
    # address, parity and ACK, then 4, 8 and 8 bits with parity and ACK.
    lengths = [(starts[k + 1] if k + 1 < len(starts) else len(pulses)) - s - 1 for k, s in enumerate(starts)]
    assert lengths == [1 + 13 + 14 + 6 + 10 + 3 * 10, 1 + 13 + 14, 1 + 13 + 14 + 6 + 10 + 2 * 10], lengths
    if sigrok.extra_available():
        dec = "iebus:bus=bus:bus_polarity=idle-high"
        rows = "iebus=start-bit:parity:ack:broadcast:maddr:saddr:control:datalen:byte:warning"
        found = trace.decode(dec, rows, extra=True)
        want = [
            "Start bit", "Unicast", "Master: 0x0a5", "Parity", "Slave: 0x123", "Parity", "ACK",
            "Parity", "ACK", "Control: WRITE_DATA", "Parity", "Data Length: 3", "ACK",
            "Data: 0x12", "Parity", "ACK", "Data: 0x34", "Parity", "ACK", "Data: 0xab", "Parity", "ACK",
            "Start bit", "Unicast", "Master: 0x0a5", "Parity", "Slave: 0x456", "Parity", "NAK",
            "Start bit", "Broadcast", "Master: 0x7ff", "Parity", "Slave: 0x123", "Parity",
            "Parity", "Control: WRITE_DATA", "Parity", "Data Length: 2",
            "Data: 0x00", "Parity", "Data: 0xff", "Parity"]
        assert texts(found) == want, texts(found)
        # Bit 3 of 0x12 (a 1) held low from 20 us to 32 us after its edge:
        # read as a 0 at 27 us, the byte 0x02 with the parity of 0x12.
        a = next(a for a, _, text in found if text == "Data: 0x12")
        falls = [p for p, _ in pulses]
        edge = falls[falls.index(a) + 3]
        wrong = texts(trace.forced("bus", edge + 200, edge + 320, 0).decode(dec, rows, extra=True))
        assert "Data: 0x02" in wrong and "Data: 0x12" not in wrong and "Parity error" in wrong, wrong


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_railcom(dut):
    """RailCom (RCN-217), DCC's way back, with the whole system on the
    chip's four threads: a command station that makes the cutout after
    every packet (thread 0, P and N on P0 and P1), a locomotive decoder at
    address 3 that reads the track (thread 1) and answers in the cutout on
    the RailCom line P2 (thread 2, told by thread 1 on P3 and P4), and a
    detector that reads that line (thread 3). The chip is clocked at 4 MHz:
    a 1 us tick for the first three (CLKDIV 4; 40 at 40 MHz) and 0.25 us for
    the detector (CLKDIV 1; 10 at 40 MHz). Five packets: idle, locomotive 3
    at full speed, a POM read of 3's CV 8 (answered 145, the host's answer
    given before it), locomotive 1234 at step 100, and 3's F0 and F1.

    On the recording every half of a bit is 58 or 100 us with the rails
    opposite, and after each end bit P stays on 29 us (TCS, 26 to 32) and
    both rails are low to 471 us (TCE, 454 to 488). The decoder sends its
    address in channel 1 after each of the four locomotive packets, ADR1
    and ADR2 by turns, each byte starting 84 us after the end bit (80 us
    at the soonest); and in channel 2 at 198 us (193 at the soonest),
    after the three packets to 3, an ACK, the answer ID 0 = 145 filled up
    with ACKs, and an ACK. After the idle packet it says nothing. The
    detector hands the host exactly those codes. Every RailCom bit is 4
    us.

    Two DCC decoders this project did not write read the wires. sigrok's
    from pull request #129 (by ZIMO, a maker of DCC decoders) reads P, N
    and the RailCom line: every command, every checksum, the cutout's
    timing, both channels and the datagrams in them. Its limits, as seen
    here: it marks a cutout (Cutout Start, Channel 1 and 2, Cutout End,
    and an empty mark it puts there on purpose) only when bytes were sent
    in it, so the idle packet's cutout shows only in its timings; and it
    keeps ADR1 and ADR2 from cutout to cutout, so the first ADR1, before
    any ADR2, is read as "?". littleyoda's reads the track alone and finds
    five good checksums and the preambles of 14 ones after the cutouts;
    the first preamble, 16 whole ones here (the first of the 17 was cut
    short by the pins becoming outputs), it counts as 15 while it is still
    finding the bits ("sync in progress"). Then one bit of the first byte
    of the answer (0xA9, its bit 0 a 1) is held low on the RailCom line:
    the byte has three 1s, which ZIMO's decoder must call an invalid byte,
    and CV 8's value must be gone."""
    await reset(dut, period_ps=250_000)
    trace = sigrok.Trace(dut, {"p": lambda: int(dut.uio_out.value) & 1,
                               "n": lambda: (int(dut.uio_out.value) >> 1) & 1,
                               "bidi": lambda: (int(dut.uio_out.value) >> 2) & 1}, clock_hz=4_000_000)
    chip = pe.Chip(sim_port(dut))
    R = rail.RailCom
    packets = [rail.Dcc.IDLE, rail.Dcc.speed28(3, 28), R.pom_read(3, 8), rail.Dcc.speed128(1234, 100),
               rail.Dcc.functions(3, f0=True, f1=True)]
    cutouts = []

    @bridge
    def session():
        r = R(chip, firmware("railcom_station"), firmware("railcom_decoder"), firmware("railcom_sender"),
              firmware("railcom_detector"), address=3, clock_hz=4_000_000)
        r.send(packets[:2])
        cutouts.append(r.cutout())
        r.send(packets[2:3])
        cutouts.append(r.cutout())
        r.answer(R.datagram(0, 145))  # CV 8's value, for the POM read
        r.send(packets[3:4])
        cutouts.append(r.cutout())
        r.send(packets[4:])
        cutouts.append(r.cutout())
        cutouts.append(r.cutout())

    await session()
    level = trace.level("p")
    while trace.n - level[-1][0] < 12_000:
        await ClockCycles(dut.clk, 2000)
        level = trace.level("p")
    trace.stop()
    A = R.ACK
    assert cutouts == [([], []), ([0xA3, 0xAC], [A]), ([0x99, 0xA5], [0xA9, 0xB4, A, A, A, A]),
                       ([0xA3, 0xAC], []), ([0x99, 0xA5], [A])], cutouts
    assert [R.datagrams(c1) + R.datagrams(c2) for c1, c2 in cutouts] == [
        [], [(1, 0), "ACK"], [(2, 3), (0, 145)] + ["ACK"] * 4, [(1, 0)], [(2, 3), "ACK"]], cutouts
    # Samples are 0.25 us. The rails: P and N opposite, every half 58 or
    # 100 us, but after each end bit P on for 29 us (TCS) and then both low
    # for 442 us (TCE 471 us). The first change: the pins made outputs, in
    # the middle of a half.
    rails = []
    for t, (p, n, _) in trace.changes:
        if not rails or rails[-1][1] != (p, n):
            rails.append((t, (p, n)))
    rails = rails[2:]
    runs = [(s, b - a) for (a, s), (b, _) in zip(rails, rails[1:])]
    assert set(runs) == {((1, 0), 232), ((0, 1), 232), ((1, 0), 400), ((0, 1), 400),
                         ((1, 0), 116), ((0, 0), 1768)}, sorted(set(runs))
    zeros = [a - 116 for a, s in rails if s == (0, 0)]  # the end bits' last edges
    assert len(zeros) == 5 and runs.count(((1, 0), 116)) == 5, zeros
    # The RailCom line (the first low: before it was an output): every
    # change between 80 and 454 us after an end bit, every bit 4 us; the
    # first byte in channel 1 at 84 us, in channel 2 at 198 us.
    pulses = trace.low_pulses("bidi")[1:]
    cuts = [[(a - z, b - z) for a, b in pulses if z <= a < z + 2000] for z in zeros]
    assert sum(len(c) for c in cuts) == len(pulses), pulses
    assert all(320 <= a and b <= 1816 and (b - a) % 16 == 0 for c in cuts for a, b in c), cuts
    firsts = [(min((a for a, _ in c if a < 708), default=None), min((a for a, _ in c if a >= 772), default=None))
              for c in cuts]
    assert firsts == [(None, None), (336, 792), (336, 792), (336, None), (336, 792)], firsts
    if sigrok.extra_available():
        zimo = "dcc:p=p:n=n:bidi=bidi"
        start = rails[0][0]  # the first whole half
        timings = texts(trace.decode(zimo, "dcc=timings", start=start, extra=True))
        assert set(timings) == {"58\u00b5s", "100\u00b5s", "29\u00b5s", "442\u00b5s (cutout)"}, set(timings)
        assert timings.count("29\u00b5s") == timings.count("442\u00b5s (cutout)") == 5, timings
        rows = ("dcc=idle_address:idle_instr:loco_address:loco_instr:frame_checksum:"
                "bidi_frames:bidi_datagrams:bidi_errors:errors")
        found = texts(trace.decode(zimo, rows, start=start, extra=True))
        ok = "Checksum \u2714"
        cut = ["", "Cutout End", "Cutout Start", "Channel 1", "Channel 2"]
        assert found == [
            "Idle", "Digital Decoder Idle", ok, ok,
            "Basic Loco=3", "Speed and Direction: Direction=1 | Speed=28/28", ok, ok,
            *cut, "app:adr_high ID=1", "?", "ACK",
            "Basic Loco=3", "CV Access - Long Form", "Verify CV8=0", ok, ok,
            *cut, "app:adr_low ID=2", "Basic Loco=3", "app:pom ID=0", "CV=145", "ACK", "ACK", "ACK", "ACK",
            "Extended Loco=1234", "Advanced Operations - 128 Speed Step Control", "Direction=1 | Speed=100/128",
            ok, ok, *cut, "app:adr_high ID=1", "Basic Loco=3",
            "Basic Loco=3", "Function Group - F0-F4: F0=1 | F1=1 | F2=0 | F3=0 | F4=0", ok, ok,
            *cut, "app:adr_low ID=2", "Basic Loco=3", "ACK"], found
        other = texts(trace.decode("dcc_littleyoda:data=p", "dcc_littleyoda=frame1:error", start=start, extra=True))
        checks = [t for t in other if "Checksum" in t]
        assert checks == ["Checksum: OK"] * 5, other
        assert [t for t in other if t.startswith("Preamble")] == ["Preamble: 15 bits (sync in progress)"] + [
            "Preamble: 14 bits"] * 4, other
        # Bit 0 of the answer's first byte (0xA9) held low: 0xA8.
        a = zeros[2] + 792 + 16
        wrong = texts(trace.forced("bidi", a, a + 16, 0).decode(zimo, rows, start=start, extra=True))
        assert "Invalid Byte" in wrong and "CV=145" not in wrong and wrong.count(ok) == 10, wrong


def ir_bursts(trace, name, period):
    """The bursts on the LED: (first rise, carrier periods), rises one
    [period] apart belonging to one burst."""
    rises = [t for t, v in trace.level(name) if v == 1][1:]  # [0]: before the pin drives
    bursts = []
    for a, b in zip([None] + rises, rises):
        if a is not None and b - a == period:
            bursts[-1][1] += 1
        else:
            bursts.append([b, 1])
    return [tuple(x) for x in bursts]


@cocotb.test(timeout_time=600, timeout_unit="ms")
async def test_kaseikyo(dut):
    """Kaseikyo, the 48-bit Japanese infrared format, with its 37 kHz
    carrier as the LED is driven: a Panasonic TV's power key (maker code
    0x2002, device 8, subdevice 0, function 0x3D), held for two frames.
    The chip makes the leader, the parity nibble, the check byte (0xBD),
    every bit and the 173 units dark after the stop bit; the host gives the
    four fields. The chip is clocked at 2 MHz with a tick of half a
    carrier period (CLKDIV 27: 37.04 kHz, a unit exactly 432 us; 135 at
    10 MHz, 541 at 40 MHz). Every burst must be a whole number of units of
    16 carrier periods and start where the published layout puts it. IRMP
    (sigrok's ir_irmp) is given the LED as a receiver module would report
    it, and must name KASEIKYO, the maker code as its address, and the
    second frame as a repeat. IRMP's command is the device in bits 15:12
    and the frame's bits 28 to 39 below it (the subdevice's high nibble,
    then the function): 0x83D0. It keeps the subdevice's low nibble in
    flag bits the decoder does not show, and it checks both the parity
    nibble and the check byte. Then one burst of the function in the
    first frame is blanked out: IRMP must find only the second frame, and
    no longer as a repeat."""
    clock_hz, period = 2_000_000, 54
    await reset(dut, period_ps=500_000)
    trace = sigrok.Trace(dut, {"ir": ir_receiver(dut, 0, 81)}, clock_hz=clock_hz)  # 1.5 carrier periods
    led = pin_trace(dut, led=0)
    chip = pe.Chip(sim_port(dut))
    tx = misc.KaseikyoTx

    @bridge
    def play():
        tx(chip, firmware("kaseikyo_tx"), clock_hz=clock_hz).send(tx.PANASONIC, 8, 0x00, 0x3D, repeat=2)

    await play()
    await ClockCycles(dut.clk, 380_000)
    trace.stop()
    led.stop()
    # From the published layout: a leader of 8 units lit and 4 dark, then
    # the bytes 02 20 80 00 3D BD least significant bit first, each bit a
    # unit lit and one dark (0) or three (1), a stop bit, 173 units dark.
    unit = 16 * period
    frame, at = [(0, 8)], 12
    for byte in (0x02, 0x20, 0x80, 0x00, 0x3D, 0xBD):
        for k in range(8):
            frame.append((at, 1))
            at += 2 + 2 * ((byte >> k) & 1)
    frame.append((at, 1))
    length = at + 1 + 173
    want = [(s, 16 * n) for s, n in frame] + [(s + length, 16 * n) for s, n in frame]
    bursts = ir_bursts(led, "led", period)
    t0 = bursts[0][0]
    got = [((t - t0) // unit if (t - t0) % unit == 0 else (t - t0) / unit, n) for t, n in bursts]
    assert got == want, got
    if sigrok.irmp_available():
        decoder = "ir_irmp:polarity=active-high"
        found = texts(trace.decode(decoder, extra=True))
        want = ["Protocol: KASEIKYO (5), Address 0x2002, Command: 0x83d0, Flags: -",
                "Protocol: KASEIKYO (5), Address 0x2002, Command: 0x83d0, Flags: repeat"]
        assert found == want, found
        # The first frame's bit 32, the function's bit 0, a 1: its burst
        # blanked out, as a receiver would see it.
        start = t0 + frame[1 + 32][0] * unit
        wrong = texts(trace.forced("ir", start, start + 2 * unit, 0).decode(decoder, extra=True))
        assert wrong == want[:1], wrong


@cocotb.test(timeout_time=800, timeout_unit="ms")
async def test_denon_sharp(dut):
    """Denon and Sharp infrared, 15-bit frames with their 38 kHz carrier as
    the LED is driven: a Denon key (address 2, command 0xE1, extra bits 0)
    held for two presses, then a Sharp key (address 1, command 0x11, extra
    bits 1). The host gives one word a press; the chip sends each press as
    two frames, the second with the command and the extra bits inverted,
    each followed by 165 units dark, and makes every bit. The chip is
    clocked at 2.5 MHz with a tick of half a carrier period (CLKDIV 33:
    37.88 kHz, a unit of 10 periods exactly 264 us; 132 at 10 MHz, 526 at
    40 MHz). Every burst must be a unit of 10 carrier periods and start
    where the published layout puts it. IRMP (sigrok's ir_irmp) is given
    the LED as a receiver module would report it and must find each press
    once, the second as a repeat. IRMP reads this format most significant
    bit first, against the published order: its address is the 5 bits
    reversed (2 is 0x08, 1 is 0x10) and its command the command and the
    extra bits reversed as 10 bits (0xE1 with 0 is 0x21C, 0x11 with 1 is
    0x222). It calls both makers' frames DENON, and reports a press only
    when the second frame is the first's inverse. Then one burst of the
    first press's second frame is blanked out: IRMP must no longer find
    that press."""
    clock_hz, period = 2_500_000, 66
    await reset(dut, period_ps=400_000)
    trace = sigrok.Trace(dut, {"ir": ir_receiver(dut, 0, 99)}, clock_hz=clock_hz)  # 1.5 carrier periods
    led = pin_trace(dut, led=0)
    chip = pe.Chip(sim_port(dut))
    presses = [(2, 0xE1, 0), (2, 0xE1, 0), (1, 0x11, 1)]

    @bridge
    def play():
        tx = misc.DenonTx(chip, firmware("denon_tx"), clock_hz=clock_hz)
        for address, command, extra in presses:
            tx.send(address, command, extra)

    await play()
    # From the published layout: 15 bits least significant first, each a
    # unit lit and three dark (0) or seven (1), a stop bit, 165 units dark;
    # then the address again, the command and the extra bits inverted.
    unit = 10 * period
    frames = []
    for address, command, extra in presses:
        for word in (address | command << 5 | extra << 13, address | (~command & 0xFF) << 5 | (~extra & 3) << 13):
            frames.append([4 + 4 * ((word >> k) & 1) for k in range(15)] + [1 + 165])
    await ClockCycles(dut.clk, (sum(map(sum, frames)) - 160) * unit)
    trace.stop()
    led.stop()
    want, at = [], 0
    for f in frames:
        for step in f:
            want.append((at, 10))
            at += step
    bursts = ir_bursts(led, "led", period)
    t0 = bursts[0][0]
    got = [((t - t0) // unit if (t - t0) % unit == 0 else (t - t0) / unit, n) for t, n in bursts]
    assert got == want, got
    if sigrok.irmp_available():
        decoder = "ir_irmp:polarity=active-high"
        found = texts(trace.decode(decoder, extra=True))
        want = ["Protocol: DENON (8), Address 0x0008, Command: 0x021c, Flags: -",
                "Protocol: DENON (8), Address 0x0008, Command: 0x021c, Flags: repeat",
                "Protocol: DENON (8), Address 0x0010, Command: 0x0222, Flags: -"]
        assert found == want, found
        # The first press's second frame: its third bit's burst blanked out.
        start = t0 + sum(frames[0]) * unit + sum(frames[1][:2]) * unit
        wrong = texts(trace.forced("ir", start, start + unit, 0).decode(decoder, extra=True))
        assert wrong == [want[0], want[2]], wrong


def ir_marks(trace, name, period):
    """The marks on the LED: (first rise, carrier periods), rises one
    [period] apart belonging to one mark."""
    rises = [t for t, v in trace.level(name) if v == 1][1:]  # [0]: before the pin drives
    marks = [[rises[0], 1]]
    for a, b in zip(rises, rises[1:]):
        if b - a == period:
            marks[-1][1] += 1
        else:
            marks.append([b, 1])
    return [tuple(m) for m in marks]


@cocotb.test(timeout_time=2000, timeout_unit="ms")
async def test_lego_pf(dut):
    """LEGO Power Functions IR from the chip as the remote (lego_pf): one
    key on channel 2, Single output mode, output B forward at PWM step 5,
    with the toggle bit set. The host gives the first three nibbles; the
    chip makes the LRC, the 38 kHz carrier, every mark and pause, and the
    five messages at the times LEGO's document gives for channel 2. The
    chip is clocked at 1 MHz (CLKDIV 13, a 38.46 kHz carrier; 526 at
    40 MHz gives 38.02 kHz), so the half second the five messages take is
    500,000 cycles. From the document: every mark 6 periods; marks 45
    periods apart after the start bit's, 16 after a 0 and 27 after a 1;
    the messages 5, 5, 10 and 10 times 608 periods (tm, 16 ms) apart,
    start to start. IRMP (sigrok's ir_irmp, a C library that knows about
    50 infrared protocols) is given the LED as a receiver module would
    report it, and must name LEGO and the command each time; it reads the
    16 bits, checks the LRC, and gives the first 12 as the command, with
    no address. Then one mark in the first message is blanked out, and
    IRMP must no longer read that message."""
    await reset(dut, period_ps=1_000_000)
    trace = sigrok.Trace(dut, {"ir": ir_receiver(dut, 0, 39)}, clock_hz=1_000_000)  # 1.5 carrier periods
    led = pin_trace(dut, led=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        misc.LegoPfTx(chip, firmware("lego_pf"), clock_hz=1_000_000).send(2, 0b101, 0b0101)

    await play()
    await ClockCycles(dut.clk, 530_000)
    trace.stop()
    led.stop()
    marks = ir_marks(led, "led", 26)  # 26 cycles: a period of 38.46 kHz
    assert {n for _, n in marks} == {6}, marks
    # Toggle 1, escape 0, channel 2 (01); address 0, single output, PWM,
    # output B (0101); step 5 (0101); LRC 0xF ^ 9 ^ 5 ^ 5 = 6.
    message = 0x9556
    bits = [(message >> (15 - k)) & 1 for k in range(16)]
    starts = [t for t, _ in marks]
    assert len(starts) == 5 * 18, len(starts)
    for m in range(5):
        s = starts[18 * m:18 * m + 18]
        gaps = [(b - a) / 26 for a, b in zip(s, s[1:])]
        assert gaps == [45] + [27 if b else 16 for b in bits], (m, gaps)
    firsts = starts[::18]
    assert [(b - a) / (26 * 608) for a, b in zip(firsts, firsts[1:])] == [5, 5, 10, 10], firsts
    if sigrok.irmp_available():
        decoder = "ir_irmp:polarity=active-high"
        found = trace.decode(decoder, extra=True)
        # IRMP flags the four after the first as repeats of it.
        want = ["Protocol: LEGO (29), Address 0x0000, Command: 0x0955, Flags: -"] + [
            "Protocol: LEGO (29), Address 0x0000, Command: 0x0955, Flags: repeat"] * 4
        assert texts(found) == want, texts(found)
        # The first message's fifth data bit's mark blanked out: two bits
        # run together, and IRMP reads only the other four messages.
        a = starts[5]
        wrong = trace.forced("ir", a, a + 6 * 26 + 39, 0).decode(decoder, extra=True)
        assert [t for t, _, _ in wrong] == [t for t, _, _ in found][1:], wrong


@cocotb.test(timeout_time=2000, timeout_unit="ms")
async def test_rc_mm(dut):
    """RC-MM (Philips' remote protocol for multimedia remotes, keyboards
    and mice) from the chip as the remote (rc_mm): a 12-bit keyboard code,
    a 24-bit OEM code and a 32-bit code. The host gives each frame's length
    and bits; the chip makes the 36 kHz carrier, lit a quarter of each
    period, the header, each pair's mark and space, the last mark and the
    frame period. On a 10 MHz clock (CLKDIV 69, 36.23 kHz; 278 at 40 MHz
    gives 35.97 kHz). From the published description: the header 15
    periods lit and 10 dark, each pair 6 lit and 10, 16, 22 or 28 dark, a
    last mark of 6. IRMP is given the LED as a receiver module would report
    it and must name RCMM12, RCMM24 and RCMM32 with their addresses and
    commands. IRMP's RC-MM times (500 us for the header's mark, 230 us for
    a pair's, 5% either way) were measured from a remote through a
    receiver module, which lengthens each mark; the receiver here does the
    same, holding its output for 3 periods after the carrier stops (a
    mark 2.25 periods, 63 us, longer than sent: IRMP's 230 us for 167 us).
    With the 1.5 periods of the other infrared tests IRMP misses the 24-bit
    frame here: whether a mark is long enough for it then depends on where
    its 50 us samples fall. Then a pair's mark in the 32-bit frame is
    blanked out, and IRMP must no longer read that frame."""
    await reset(dut)
    trace = sigrok.Trace(dut, {"ir": ir_receiver(dut, 0, 828)})  # 3 carrier periods
    led = pin_trace(dut, led=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        tx = misc.RcMmTx(chip, firmware("rc_mm"))
        tx.send(0x9A5)
        tx.send(0x0E0123, bits=24)
        tx.send(0x8E0A1234, bits=32)

    await play()
    await ClockCycles(dut.clk, 720_000)
    trace.stop()
    led.stop()
    marks = ir_marks(led, "led", 276)  # 276 cycles: a period of 36.23 kHz
    # Each frame: the header, a mark of 15 periods and 10 dark; each pair a
    # mark of 6 and 10, 16, 22 or 28 dark; a last mark of 6. Every space is
    # whole periods: one frame's marks start whole periods apart.
    heads = [k for k, (_, n) in enumerate(marks) if n == 15]
    assert len(heads) == 3, marks
    values = []
    for h, end in zip(heads, heads[1:] + [len(marks)]):
        frame = marks[h:end]
        assert all(n == 6 for _, n in frame[1:]), frame
        dark = [(b[0] - a[0]) // 276 - a[1] for a, b in zip(frame, frame[1:])]
        assert all((b[0] - a[0]) % 276 == 0 for a, b in zip(frame, frame[1:])), frame
        assert dark[0] == 10 and all(d in (10, 16, 22, 28) for d in dark[1:]), dark
        values.append((2 * len(dark[1:]), sum(((d - 10) // 6) << (2 * k) for k, d in enumerate(reversed(dark[1:])))))
    assert values == [(12, 0x9A5), (24, 0x0E0123), (32, 0x8E0A1234)], values
    # One length's frames start 1000 periods apart; a frame with more
    # pairs than the one before starts 34 periods sooner for each.
    firsts = [marks[h][0] for h in heads]
    assert [b - a for a, b in zip(firsts, firsts[1:])] == [(1000 - 34 * 6) * 276, (1000 - 34 * 4) * 276], firsts
    if sigrok.irmp_available():
        decoder = "ir_irmp:polarity=active-high"
        found = texts(trace.decode(decoder, extra=True))
        # IRMP's 12-bit frame: a 4-bit address and 8 bits of command; its
        # 24 and 32-bit frames: a 16-bit address, then a bit it leaves out
        # (it takes it for a toggle bit) and the rest as the command.
        want = ["Protocol: RCMM12 (38), Address 0x0009, Command: 0x00a5, Flags: -",
                "Protocol: RCMM24 (37), Address 0x0e01, Command: 0x0023, Flags: -",
                "Protocol: RCMM32 (36), Address 0x8e0a, Command: 0x1234, Flags: -"]
        assert found == want, found
        # The 32-bit frame's third pair's mark blanked out: that frame is
        # not read; the others are.
        a = marks[heads[2] + 3][0]
        wrong = texts(trace.forced("ir", a, a + 6 * 276 + 828, 0).decode(decoder, extra=True))
        assert wrong[:2] == want[:2] and want[2] not in wrong, wrong


@cocotb.test(timeout_time=1000, timeout_unit="ms")
async def test_fdxb(dut):
    """FDX-B (ISO 11784/11785), the animal identification transponder,
    with the chip as the tag and as a reader of it at once: the tag on
    thread 2 drives P0, the reader on threads 0 and 1 (chained) reads it
    back. The chip is clocked at 2.5498 MHz with CLKDIV 16, so that a bit
    is 608 clocks, 238.45 us, 4194 bit/s, as at 40 MHz with CLKDIV 251. The
    host gives each telegram's code and trailer; the chip makes the header,
    every control bit, the CRC and every edge. Four telegrams back to back:
    a cat in France twice, a dog in the United Kingdom, and a
    manufacturer's tag (985) with the data block flag, reserved bits and a
    trailer. Every edge must come 304 or 608 clocks after the one before,
    and the reader must hand over all four, with nothing it found wrong.

    swdee's FDX-B decoder for sigrok, which this project did not write,
    reads the recording. It needs a 1 before a header, which in a stream of
    telegrams is the last control bit of the one before, so it reads the
    last three: the tag numbers, the data block flag and each CRC. It
    checks none of the control bits (it only uses their places) and treats
    an edge 180 to 324 us after a bit's first as a 1, so the times are
    checked here on the recording. Some of its field labels use the wrong
    annotation class (the national code is drawn as application data, the
    country as the national code); only the values row is compared. It
    looks for the fields that end at the last bit at every edge, the first
    of a 0's two included, so a field followed by a 0 is drawn twice: here
    the data block flag, where the first reserved bit is 0. Its "Invalid
    Checksum: Got A, wanted B" gives as A the CRC it works out and as B
    the one sent. Then
    the middle edge of the first bit of the second telegram's national
    code, a 0, is held back 12 ticks: the decoder must read that bit as a
    1, the number one higher and the CRC wrong."""
    clock_hz = 2_549_800  # 38 ticks of 16 clocks at 4193.75 bit/s
    await reset(dut, period_ps=392_188)
    # P0 as a reader sees it: high (pulled up) until the chip drives it.
    trace = sigrok.Trace(dut, {"data": lambda: int(dut.uio_out.value) & 1 if int(dut.uio_oe.value) & 1 else 1},
                         clock_hz=clock_hz)
    chip = pe.Chip(sim_port(dut))
    F = coded.Fdxb
    cat, dog = (250, 269_500_001_234), (826, 98_100_000_123)
    maker = dict(data_block=True, reserved=0x2A5, trailer=0x123456)
    fdxb, got = [], []

    @bridge
    def session():
        f = F(chip, firmware("fdxb"), clock_hz=clock_hz)
        f.send(*cat, repeats=2)
        f.send(*dog)
        f.send(985, 1, **maker)
        f.flush()
        fdxb.append(f)

    await session()
    # The last telegram's last block and control bit, then quiet.
    await ClockCycles(dut.clk, 12 * 608)

    @bridge
    def collect():
        got.extend(fdxb[0].received())

    await collect()
    trace.stop()
    assert got == [(250, 269_500_001_234, True, False, 0, 0)] * 2 + [
        (826, 98_100_000_123, True, False, 0, 0), (985, 1, True, True, 0x2A5, 0x123456)], got
    assert fdxb[0].bad == 0
    # The line low from the tag's first instruction, then 4 x 128 bits:
    # every edge 304 or 608 clocks after the one before.
    edges = [t for t, _ in trace.level("data")][1:]
    gaps = [b - a for a, b in zip(edges, edges[1:])]
    assert set(gaps[1:]) == {304, 608}, sorted(set(gaps))
    assert sum(gaps[1:]) + 608 == 4 * 128 * 608, sum(gaps[1:])
    if sigrok.extra_available():
        dec = "fdx-b:data=data"
        rows = "fdx-b=id:extra-data-true:extra-data-false:valid-checksum:invalid-checksum"
        found = trace.decode(dec, rows, extra=True)
        # The data block flag is drawn twice where the bit after it is a 0.
        assert texts(found) == [
            "Tag ID: 250269500001234", "No Extra Data", "No Extra Data", "Valid Checksum: 0x4d7f",
            "Tag ID: 826098100000123", "No Extra Data", "No Extra Data", "Valid Checksum: 0x26ca",
            "Tag ID: 985000000000001", "Contains Extra Data", "Valid Checksum: 0xbc8e"], texts(found)
        assert texts(trace.decode(dec, "fdx-b=header", extra=True)) == ["Header"] * 3
        # The cat's first national code bit (0xD2: a 0) starts the Tag ID;
        # its middle edge is held back from tick 19 to tick 31.
        a = next(a for a, _, text in found if text.startswith("Tag ID"))
        assert a in edges and edges[edges.index(a) + 1] == a + 304
        level = [v for t, v in trace.level("data") if t <= a][-1]
        wrong = texts(trace.forced("data", a + 304, a + 496, level).decode(dec, rows, extra=True))
        assert wrong[:4] == ["Tag ID: 250269500001235", "No Extra Data", "No Extra Data",
                             "Invalid Checksum: Got 0xccc0, wanted 0x4d7f"], wrong
        assert wrong[4:] == texts(found)[4:], wrong


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_mfm(dut):
    """MFM, the code a PC's floppy controller writes on a disk (IBM System
    34 format), from the chip as the controller's write side on two
    chained threads: thread 0 turns the bytes the host gives into MFM
    cells, writes the three A1 sync marks with their clock left out where
    the host asks, and makes each field's CRC-16-CCITT (from 0xFFFF, over
    the marks, the address mark and the bytes) on the CRC register; thread
    1 puts the cells on P0, the drive's write data line, a pulse 250 ns
    low for each flux transition. Two sectors of 128 bytes at 500 kbit/s
    (a 1.44 MB disk's rate): cylinder 0, head 0, sector 1, and cylinder 79,
    head 1, sector 18, each an ID field and a data field, with gaps shorter
    than a formatted track's to keep the simulation short. The chip is
    clocked at 8 MHz with a 125 ns tick (CLKDIV 1 on thread 1; 5 at 40
    MHz); the host plays the words from the packet buffer, since the
    simulated host port is slower than a word every 16 us.

    On the recording every pulse is exactly 250 ns, transitions are 2, 3
    or 4 us apart and nothing else, and the stream runs unbroken from the
    first byte to the last. An MFM decoder for sigrok by David Wiens
    (MajenkoProjects' sigrok-mfm; no licence file, GPL-2.0 or later in its
    header) reads it, set for a floppy, 500 kbit/s, falling leading edges,
    eight-byte ID headers, 128-byte sectors and 16-bit data CRCs. It finds
    both ID fields with their cylinder, head, sector and length and both
    data fields, and every CRC good. Its limits, none changed here: it
    reads the sample rate in start(), so sigrok-cli 0.7.2 fails on a VCD
    file and the trace is given to it as a session file; the sector length
    is its option and not the ID's size code, and its data CRC is 32 bits
    unless told 16; it annotates every A1's missing clock as a clock error
    ("0 (clock error)" and "Err") even when it has taken the mark for one,
    so there are 12 such errors, one in each mark; and two of its paths
    call self.err_print, which it never defines (a second edge in one
    window, or two intervals of 2 samples), so input like that would stop
    it with an AttributeError; nothing here reaches them. It checks
    intervals only to within a fifth of a quarter cell and no pulse width,
    which the test does. Then the pulse of the first data byte's last bit
    (0x01) is taken off the recording: the decoder must find that data
    field's CRC wrong and the rest as before."""
    await reset(dut, period_ps=125_000)
    # The line as the drive sees it: pulled up, high until the pin drives it.
    trace = sigrok.Trace(dut, {"wd": lambda: (int(dut.uio_out.value) | ~int(dut.uio_oe.value)) & 1},
                         clock_hz=8_000_000)
    chip = pe.Chip(sim_port(dut))
    W = misc.MfmWriter
    data1 = [0x01, 0x00, 0xA1, 0xFF, 0x4E, 0x80] + [(i * 37) & 0xFF for i in range(6, 128)]
    data2 = list((b"Written on two threads of the protocol emulator. " * 3)[:128])
    words = (W.sector(0, 0, 1, data1, gap=16, gap3=24) + W.sector(79, 1, 18, data2, gap=16, gap3=24))

    @bridge
    def session():
        W(chip, firmware("mfm_encode"), firmware("mfm_write"), clock_hz=8_000_000).play(words)

    await session()
    # The line quiet for 200 us after its last pulse.
    while not trace.low_pulses("wd") or trace.n - trace.level("wd")[-1][0] < 1600:
        await ClockCycles(dut.clk, 1000)
    trace.stop()
    pulses = trace.low_pulses("wd")
    assert {b - a for a, b in pulses} == {2}, sorted({b - a for a, b in pulses})
    falls = [a for a, _ in pulses]
    gaps = [b - a for a, b in zip(falls, falls[1:])]
    assert set(gaps) == {16, 24, 32}, sorted(set(gaps))
    # The first transition is the clock of the first gap byte's first bit
    # (0x4E, after the line was idle), the last the data cell of the last
    # gap byte's bit 1: 16 cells of 1 us to every byte in between, three
    # for a word of marks and two for a CRC's.
    n = sum(3 if w == W.MARKS else 2 if w == W.CRC else 1 for w in words)
    assert falls[-1] - falls[0] == ((n - 1) * 16 + 13) * 8, (falls[0], falls[-1], n)
    if sigrok.extra_available():
        dec = ("mfm:data=wd:leading_edge=falling:data_rate=500000:type=FDD:header_bytes=8"
               ":sect_len=128:data_crc_bits=16")
        fields = trace.decode(dec, "mfm=fields", extra=True, srzip=True)
        want = ["ID Address Mark", "ID Record: cyl=0, sid=0, sec=1, len=128", "CRC OK",
                "Data Address Mark", "Data Record", "CRC OK",
                "ID Address Mark", "ID Record: cyl=79, sid=1, sec=18, len=128", "CRC OK",
                "Data Address Mark", "Data Record", "CRC OK"]
        assert texts(fields) == want, texts(fields)
        # Every data byte, as it shows them: hex, and the character if printable.
        found = trace.decode(dec, "mfm=bytes", extra=True, srzip=True)
        records = [(a, b) for a, b, text in fields if text == "Data Record"]
        for (a, b), data in zip(records, [data1, data2]):
            got = [text for s, e, text in found if a <= s and e <= b]
            assert got == ["%02X '%c'" % (v, v) if 32 <= v < 127 else "%02X" % v for v in data], got
        marks = [(a, b) for a, b, text in fields if text.endswith("Address Mark")]
        errs = [a for a, _, text in trace.decode(dec, "mfm=errors", extra=True, srzip=True) if text == "Err"]
        assert len(errs) == 12 and all(any(a <= t < b for a, b in marks) for t in errs), errs
        # The first data byte's last bit, a 1: its pulse is in the data half
        # of the byte's eighth cell.
        a = records[0][0]
        edge = next(t for t in falls if a + 120 <= t < a + 128)
        wrong = texts(trace.forced("wd", edge, edge + 2, 1).decode(dec, "mfm=fields", extra=True, srzip=True))
        assert wrong[:5] == want[:5] and wrong[5].startswith("CRC error") and wrong[6:] == want[6:], wrong


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_bissc(dut):
    """BiSS-C, the open interface of position encoders (iC-Haus), point to
    point, with the chip at both ends: the master on thread 0 (MA on pin
    0, SL read on pin 1) and a 26-bit single-turn encoder on thread 1 (MA
    read on pin 2, SLO on pin 3), wired MA to MA and SLO to SL here, as on
    a board. The chip at 10 MHz; MA at 625 kHz, the fastest at or below
    1 MHz it gives (CLKDIV 2, 8 ticks a period). The encoder answers
    1234567 with no flags, 2^26 - 1 with its warning bit and 2^25 (half a
    turn) with its error bit; it makes the CRC-6 and sends it inverted, and
    the master checks it and gives the host each position and flags. Every
    period of MA is 1.6 us, half low and half high; SLO changes only while
    MA is high; each frame is 39 rising edges (LAT, ACK, start, CDS, 28
    bits of data channel, 6 of CRC, the stop bit), after which MA stays
    high and SLO low for the encoder's timeout (20 us) before SLO goes
    high. gb16001's BiSS-C decoder for sigrok (a PulseView decoder for
    Timsens encoders) reads all three frames: the ACK, start and CDS bits,
    the position, the flags, a good CRC and the angle; read again with its
    options as 12 bits of turns and 14 of a turn, the same frames give
    their turns. It is for one slave with CDS 0 and takes the first 0 in a
    burst of clocks for the ACK, whatever came before it, so it would not
    notice an ACK at LAT or a frame started while SLO was low; it checks no
    stop bit, timeout or return of SLO to high, which the test does. Then
    one bit of the first position is held at 0 on the recorded SLO: the
    decoder must find the CRC wrong and withhold the angle."""
    await reset(dut)
    dut.uio_in.value = 0xFF

    async def wires():
        """MA (pin 0) to the encoder's pin 2, SLO (pin 3) to the master's pin 1."""
        while True:
            await RisingEdge(dut.clk)
            out = int(dut.uio_out.value)
            ma, slo = out & 1, (out >> 3) & 1
            dut.uio_in.value = (int(dut.uio_in.value) & ~6) | (slo << 1) | (ma << 2)

    wired = cocotb.start_soon(wires())
    trace = sigrok.Trace(dut, {"clk": lambda: int(dut.uio_out.value) & 1,
                               "data": lambda: (int(dut.uio_out.value) >> 3) & 1})
    chip = pe.Chip(sim_port(dut))
    answers = [(1234567, False, False), ((1 << 26) - 1, False, True), (1 << 25, True, False)]
    got = []

    @bridge
    def session():
        biss = motion.BissC(chip, firmware("bissc_master"), firmware("bissc_slave"))
        got.append(biss.rate_hz)
        # Each answer is given before the frame before it is read: the
        # encoder takes the next at the end of its timeout, and until it
        # has it holds SLO low. The fourth keeps the third frame's timeout
        # its own.
        biss.answer(*answers[0])
        for a in answers[1:] + [(0, False, False)]:
            biss.answer(*a)
            got.append(biss.read())

    await session()
    await ClockCycles(dut.clk, 400)  # the last frame's timeout
    trace.stop()
    wired.cancel()
    assert got == [625_000] + answers, got
    # Samples are 0.1 us. MA's frames: falls and rises 8 samples apart.
    ma = trace.level("clk")
    ma = ma[[v for _, v in ma].index(1) + 1:]  # from the first fall, once the pin drives
    slo = trace.level("data")
    frames, cur = [], []
    for (t, v), nxt in zip(ma, ma[1:] + [(trace.n, None)]):
        cur.append((t, v))
        if v == 1 and nxt[0] - t > 100:  # MA at rest: the frame's end
            frames.append(cur)
            cur = []
    assert len(frames) == 3, len(frames)
    for f in frames:
        times = [t for t, _ in f]
        assert [v for _, v in f] == [0, 1] * 39, f
        assert {b - a for a, b in zip(times, times[1:])} == {8}, times
        last = times[-1]
        # SLO changes only while MA is high: between a rise and the next fall.
        for t, _ in slo:
            if times[0] <= t <= last:
                k = max(i for i, x in enumerate(times) if x <= t)
                assert f[k][1] == 1, (t, f[k])
        # The stop bit: SLO low from just after the last rise for 20 us.
        up = next(t for t, v in slo if t > last and v == 1)
        before = [v for t, v in slo if t < last + 8][-1]
        assert before == 0 and not [t for t, _ in slo if last + 8 <= t < up], (last, up)
        assert 200 <= up - last <= 210, (last, up)
    if sigrok.extra_available():
        # From when MA is driven: before, the pin is an input and reads 0.
        start = frames[0][0][0] - 100
        dec = "timsens_biss_c:clk=clk:data=data"
        found = texts(trace.decode(dec, start=start, extra=True))
        want = [
            "ACK / Start=1 / CDS=0", "Position 1234567 (0x12D687), turns 0", "nE=1 nW=1 (active low)",
            "CRC OK: received 0x01 expected 0x01", "6.622733474 deg",
            "ACK / Start=1 / CDS=0", "Position 67108863 (0x3FFFFFF), turns 0", "nE=1 nW=0 (active low)",
            "CRC OK: received 0x21 expected 0x21", "359.999994636 deg [sensor error/warning]",
            "ACK / Start=1 / CDS=0", "Position 33554432 (0x2000000), turns 0", "nE=0 nW=1 (active low)",
            "CRC OK: received 0x2E expected 0x2E", "180.000000000 deg [sensor error/warning]"]
        assert found == want, found
        # The same frames read as 12 bits of turns and 14 of a turn.
        multi = texts(trace.decode(dec + ":position_bits=14:multiturn_bits=12", "timsens_biss_c=position",
                                   start=start, extra=True))
        assert multi == ["Position 5767 (0x1687), turns 75", "Position 16383 (0x3FFF), turns 4095",
                         "Position 0 (0x0), turns 2048"], multi
        # Bit 20 of 1234567, a 1, held at 0 on SLO through the clock that
        # reads it: 185991, and a CRC that does not match.
        fall, rise = frames[0][20][0], frames[0][21][0]
        wrong = texts(trace.forced("data", fall, rise + 1, 0).decode(dec, start=start, extra=True))
        assert wrong == [
            "ACK / Start=1 / CDS=0", "Position 185991 (0x2D687), turns 0 [UNVERIFIED]", "nE=1 nW=1 [UNVERIFIED]",
            "CRC FAIL: received 0x01 expected 0x1D", "CRC FAIL - angle withheld"] + want[5:], wrong


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_hdq(dut):
    """TI's HDQ, the wire of battery fuel gauges, with the chip at both
    ends: the host on thread 0 (pin 0) and a bq27000-like gauge on thread
    1 (pin 1), both open-drain and joined here as one wire, low when either
    pulls. The gauge's registers are kept by its driver (link.Hdq), which
    the gauge asks for each command's register as soon as the address is
    in. The chip is clocked at 10 MHz with a 5 us tick (CLKDIV 50; 200 at
    40 MHz). The host reads RSOC (0x0B), VOLT as TI's data sheet says to
    read a 16-bit value (high byte, low byte, high byte again), ID#2
    (0x7E), writes the at-rate register (0x02 and 0x03) and reads 0x02
    back. Every low on the wire is 250 us (a break), 40 us (a 1) or 115 us
    (a 0), every cell 210 us, every break recovery 60 us, and each answer
    falls exactly 300 us after its R/W bit (the data sheet allows 190 to
    320). The HDQ decoder for sigrok by JJTech and Nicolas Alvarez
    (nicolas17's gist), which this project did not write, reads every
    break, bit, address, R/W bit and byte. It checks only the length of
    each low (a break over 190 us, a 0 86 to 145, a 1 17 to 50) and drops
    any other low without a word, so a pulse out of its windows only shows
    as a transaction that goes missing or slips; it checks no cell time,
    no break recovery and no response time, which the test does on the
    recording. It cannot tell the host's bits from the gauge's: it reads
    every transaction as 16 bits after a break. Its windows are not quite
    the data sheet's: a gauge's 0 may be 80 us, which it drops, a host's
    1 may be 0.5 us, which it drops below 17 us, and a break of exactly
    190 us, the data sheet's least, is not over 190 and goes. Its decoder
    metadata says MIT while its header says GPL-2.0-or-later, and it
    prints INIT, RESET, METADATA, START and DECODE to stdout, which
    sigrok.py's parser passes over. Then the first answer's first bit (a 1
    of 0x55) is held low to 115 us on the wire: the decoder must read
    0x54."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF

    def pulled(k):
        return (int(dut.uio_oe.value) >> k) & 1 and not (int(dut.uio_out.value) >> k) & 1

    async def wire():
        """Pins 0 and 1 joined: the line is low when either pulls it."""
        while True:
            await RisingEdge(dut.clk)
            level = 0 if pulled(0) or pulled(1) else 1
            dut.uio_in.value = (int(dut.uio_in.value) & ~3) | (3 * level)

    joined = cocotb.start_soon(wire())
    trace = sigrok.Trace(dut, {"hdq": lambda: int(dut.uio_in.value) & 1, "gauge": lambda: int(not pulled(1))})
    chip = pe.Chip(sim_port(dut))
    registers = [0] * 128
    for address, value in [(0x0B, 0x55), (0x08, 0x68), (0x09, 0x0F), (0x7E, 0xA5)]:
        registers[address] = value

    @bridge
    def session():
        hdq = link.Hdq(chip, firmware("hdq_host"), firmware("hdq_gauge"), registers=registers)
        got = [hdq.read(0x0B), hdq.read_word(0x08), hdq.read(0x7E)]
        hdq.write(0x02, 0x2C)
        hdq.write(0x03, 0x01)
        got.append(hdq.read(0x02))
        return got, hdq.writes, hdq.registers[2:4]

    got, writes, at_rate = await session()
    await ClockCycles(dut.clk, 5_000)
    trace.stop()
    joined.cancel()
    assert got == [0x55, 0x0F68, 0xA5, 0x2C], got
    assert writes == [(0x02, 0x2C), (0x03, 0x01)] and at_rate == [0x2C, 0x01], (writes, at_rate)
    # Samples are 0.1 us. Each transaction: a break, 8 command bits, and 8
    # bits of a write's data or of the gauge's answer.
    lows = trace.low_pulses("hdq")
    assert sorted({b - a for a, b in lows}) == [400, 1150, 2500], sorted({b - a for a, b in lows})
    breaks = [k for k, (a, b) in enumerate(lows) if b - a == 2500]
    assert breaks == [17 * k for k in range(8)], breaks
    for k in breaks:
        assert lows[k + 1][0] - lows[k][1] == 600, lows[k:k + 2]
        falls = [a for a, _ in lows[k + 1:k + 17]]
        cells = [b - a for a, b in zip(falls, falls[1:])]
        write = k // 17 in (5, 6)
        assert cells == [2100] * 7 + [2100 if write else 3000] + [2100] * 7, (k, cells)
    # The gauge pulled the line for the six answers' bits and nothing else
    # (its pin a clock before the wire, which is joined a clock later).
    gauge = trace.low_pulses("gauge")
    answers = [lows[k + 9:k + 17] for k in breaks if k // 17 not in (5, 6)]
    assert gauge == [(a - 1, b - 1) for bits in answers for a, b in bits], gauge
    if sigrok.extra_available():
        found = trace.decode("hdq:data=hdq", extra=True)

        def bits(byte):
            return ["1" if byte >> k & 1 else "0" for k in range(8)]

        def transaction(address, data, write=False):
            command = bits(address | (0x80 if write else 0))
            return (["Reset"] + command[:7] + [f"Address: #0x{address:02x}"] + command[7:]
                    + ["Write" if write else "Read"] + bits(data)
                    + [f"Data {'to write' if write else 'read'}: 0x{data:x}",
                       f"{'Write' if write else 'Read'} addr 0x{address:02x} data 0x{data:02x}"])

        want = (transaction(0x0B, 0x55) + transaction(0x09, 0x0F) + transaction(0x08, 0x68)
                + transaction(0x09, 0x0F) + transaction(0x7E, 0xA5) + transaction(0x02, 0x2C, write=True)
                + transaction(0x03, 0x01, write=True) + transaction(0x02, 0x2C))
        assert texts(found) == want, texts(found)
        # The first answer's bit 0, a 1 (40 us low), held low to 115 us: a 0.
        a = lows[9][0]
        wrong = texts(trace.forced("hdq", a + 400, a + 1150, 0).decode("hdq:data=hdq", extra=True))
        assert wrong == want[:11] + ["0"] + want[12:19] + ["Data read: 0x54", "Read addr 0x0b data 0x54"] \
            + want[21:], wrong


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_svi2(dut):
    """SVI2, the serial VID interface 2.0 of AMD processors, with the chip
    at both ends on four threads: the processor's clock and commands
    (thread 0) and its telemetry reader (thread 1) on pins 0 (SVC), 1
    (SVD, open-drain) and 2 (SVT); the voltage regulator's command
    receiver (thread 2) and telemetry sender (thread 3) on pins 3, 4
    (open-drain) and 5. The test joins them as a board would: 0 to 3, 1
    and 4 as one wired-AND line, 5 to 2. The chip is clocked at 10 MHz
    with CLKDIV 2: SVC is 16 ticks of 200 ns, 312.5 kHz. Three commands
    (VDD1 to 1.15 V; VDD2 to 1.0 V in power state 0 with telemetry on;
    both to 0.75625 V, the load line 20% steeper and 25 mV more), each
    acknowledged in all three bytes and handed to the regulator's host
    whole; while they go the regulator reports VDD1's voltage and
    current, VDD2's, VOTF complete and both voltages, and the processor's
    host gets each report. SVC must be 16 samples high and 16 low every
    period; SVD and SVT never change in the same sample as SVC, and change
    while SVC is high only for 3 STARTs and 3 STOPs on SVD and 4 of each
    on SVT. himko9's SVI2 decoder reads the three wires and gives exactly
    the annotations expected: each command's START, STOP, bytes, three
    ACKs, fields, requested voltage and summary, each report's type,
    voltages, current and summary, and VOTF complete, with no warning.
    Its limits, none of which this test leans on: it checks no timing
    (a bit is the level at SVC's rising edge, wherever the data changed),
    which the test does; on SVT it accepts a STOP with or without the
    clock with SVT low before it, where on SVD it insists on that clock;
    and a telemetry voltage is read as 9 bits: up to 1.55 V a 1 and the
    VID, above it codes below 0x100, the voltage rising 6.25 mV as the
    code falls by one. That encoding is the decoder's, not checked here
    against a published table (so 0x0F0 reads 1.65 V). Then VID bit 6 of
    the first command (a 1) is held low on the recording through its
    clock: the decoder must read byte 2 as 0x80 and the request as 1.55 V
    (VID 0x00), and nothing else differently."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF

    async def board():
        """Pins 0 and 3 joined (SVC), 1 and 4 (SVD, low when either
        pulls it), 5 and 2 (SVT)."""
        while True:
            await RisingEdge(dut.clk)
            oe, out = int(dut.uio_oe.value), int(dut.uio_out.value)
            svc = (out & 1) if oe & 1 else 1
            svd = 0 if oe & ~out & 0x12 else 1
            svt = (out >> 5) & 1 if oe & 0x20 else 1
            dut.uio_in.value = 0xC0 | svc | (svd << 1) | (svt << 2) | (svc << 3) | (svd << 4) | (svt << 5)

    wired = cocotb.start_soon(board())
    trace = sigrok.Trace(dut, {name: (lambda k=k: (int(dut.uio_in.value) >> k) & 1)
                               for name, k in (("svc", 0), ("svd", 1), ("svt", 2))})
    chip = pe.Chip(sim_port(dut))
    got = {}

    @bridge
    def session():
        s = i2c2.Svi2(chip, firmware("svi2_cpu"), firmware("svi2_cpu_svt"), firmware("svi2_vr"),
                      firmware("svi2_vr_svt"), clock_hz=10_000_000, svc_hz=312_500)
        s.report(False, 0x140, 0x80)
        s.report(True, 0x158, 0x2A)
        # Each end's host takes what its threads give as it goes: two
        # reports or two commands fill an RX FIFO.
        acks, took, reports = [], [], []
        acks.append(s.command(0x40, vdd1=True))
        took += s.commands()
        reports += s.reports()
        s.votf_complete()
        s.report_voltages(0x17F, 0x0F0)
        acks.append(s.command(0x58, vdd1=False, vdd2=True, psi0_l=False, tfn=True))
        took += s.commands()
        reports += s.reports()
        acks.append(s.command(0x7F, vdd1=True, vdd2=True, load_line=4, offset=3))
        while len(took) < 3 or len(reports) < 4:
            took += s.commands()
            reports += s.reports()
        got.update(acks=acks, took=took, reports=reports)

    await session()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    wired.cancel()
    assert got["acks"] == [(True, True, True)] * 3, got
    want_took = [dict(vdd1=True, vdd2=False, vid=0x40, psi0_l=True, psi1_l=True, tfn=False,
                      load_line=3, offset=2),
                 dict(vdd1=False, vdd2=True, vid=0x58, psi0_l=False, psi1_l=True, tfn=True,
                      load_line=3, offset=2),
                 dict(vdd1=True, vdd2=True, vid=0x7F, psi0_l=True, psi1_l=True, tfn=False,
                      load_line=4, offset=3)]
    assert got["took"] == want_took, got
    assert got["reports"] == [("vdd1", 0x140, 0x80), ("vdd2", 0x158, 0x2A), ("votf",),
                              ("voltages", 0x17F, 0x0F0)], got
    # Samples are 0.1 us: SVC 1.6 us high and 1.6 us low, every period.
    svc = trace.level("svc")
    widths = [b[0] - a[0] for a, b in zip(svc[1:], svc[2:])]
    assert widths and set(widths) == {16}, sorted(set(widths))
    level = {name: dict(trace.level(name)) for name in ("svc", "svd", "svt")}

    def at(name, t):
        return max((u, v) for u, v in level[name].items() if u <= t)[1]

    for name, n in (("svd", 3), ("svt", 4)):
        starts = stops = 0
        for t, v in trace.level(name)[1:]:
            assert t not in level["svc"], (name, "changed with SVC", t)
            if at("svc", t):
                starts += v == 0
                stops += v == 1
        assert (starts, stops) == (n, n), (name, starts, stops)
    if sigrok.extra_available():
        dec = "svi2:svc=svc:svd=svd:svt=svt"
        found = trace.decode(dec, None, extra=True)

        def command(b1, b2, b3, domains, vid, psi0, psi1, tfn, ll, off, volts):
            sel = "+".join(d for d, on in (("VDD1", b1 & 4), ("VDD2", b1 & 2)) if on)
            return ["SVD START", "SVD STOP", "Byte 1: 0x%02X" % b1, "Byte 2: 0x%02X" % b2,
                    "Byte 3: 0x%02X" % b3, "ACK1 (low)", "ACK2 (low)", "ACK3 (low)",
                    "Fixed prefix: 11000", "Domains: " + domains, "Reserved: 0",
                    "PSI0_L: %d" % psi0, "VID[7:1]: 0x%02X" % (vid >> 1), "VID[0]: %d" % (vid & 1),
                    "PSI1_L: %d" % psi1, "TFN: %d" % tfn, "Load-line trim: %d" % ll,
                    "Offset trim: %d" % off,
                    "%s requested voltage: %s V (0x%02X)" % (sel, volts, vid),
                    "SVI2 command %s VID=0x%02X PSI=%d/%d TFN=%d LL=%d OFFSET=%d"
                    % (sel, vid, psi0, psi1, tfn, ll, off)]

        def current(d, raw, v, i, volts):
            return ["SVT START", "SVT STOP", "SVT type: {:02b} (VDD{} voltage/current)".format(d - 1, d),
                    "VDD%d voltage: 0x%03X" % (d, v), "Reserved: 0", "VDD%d current: 0x%02X" % (d, i),
                    "VDD%d measured voltage: %s V (0x%03X)" % (d, volts, v),
                    "SVI2 telemetry 0x%05X: VDD%d V=%03X I=%02X" % (raw, d, v, i)]

        want = (current(1, 0x28080, 0x140, 0x80, "1.15000")
                + current(2, 0x6B02A, 0x158, 0x2A, "1.00000")
                + command(0xC4, 0xA0, 0x4E, "VDD1=1 VDD2=0", 0x40, 1, 1, 0, 3, 2, "1.15000")
                + ["SVT START", "SVT STOP", "VOTF complete",
                   "SVT START", "SVT STOP", "SVT type: 11 (voltage-only)",
                   "VDD1 voltage: 0x17F", "VDD2 voltage: 0x0F0",
                   "VDD1 measured voltage: 0.75625 V (0x17F)",
                   "VDD2 measured voltage: 1.65000 V (0x0F0)",
                   "SVI2 telemetry 0xEFEF0: VDD1=17F VDD2=0F0"]
                + command(0xC2, 0x2C, 0x6E, "VDD1=0 VDD2=1", 0x58, 0, 1, 1, 3, 2, "1.00000")
                + command(0xC6, 0xBF, 0xD3, "VDD1=1 VDD2=1", 0x7F, 1, 1, 0, 4, 3, "0.75625"))
        assert texts(found) == want, texts(found)
        # VID bit 6 of the first command, a 1 and the third bit of byte 2,
        # held low through its rising edge of SVC (and not across any
        # edge of SVC): byte 2 reads 0x80, the VID 0x00, 1.55 V.
        a = next(a for a, _, text in found if text == "Byte 2: 0xA0")
        rises = [t for t, v in svc if v == 1]
        r = rises[rises.index(a) + 2]
        wrong = texts(trace.forced("svd", r - 10, r + 17, 0).decode(dec, None, extra=True))
        swap = {"Byte 2: 0xA0": "Byte 2: 0x80", "VID[7:1]: 0x20": "VID[7:1]: 0x00",
                "VDD1 requested voltage: 1.15000 V (0x40)": "VDD1 requested voltage: 1.55000 V (0x00)",
                "SVI2 command VDD1 VID=0x40 PSI=1/1 TFN=0 LL=3 OFFSET=2":
                    "SVI2 command VDD1 VID=0x00 PSI=1/1 TFN=0 LL=3 OFFSET=2"}
        assert wrong == [swap.get(t, t) for t in want], wrong



@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_rvswd(dut):
    """RVSWD, the two-wire debug interface of WCH's CH32V RISC-V chips,
    with the chip at both ends on four threads: the probe's clock and
    frames (thread 0) and its reader (thread 1) on pins 0 (SWCLK) and 1
    (SWDIO, open-drain); the debug module's listener (thread 2) and its
    answers (thread 3) on pins 2 (SWCLK in) and 3 (SWDIO, open-drain). The
    test joins them as a board would: 0 to 2, 1 and 3 as one wired-AND
    line. The chip is clocked at 10 MHz with CLKDIV 2: SWCLK is 16 ticks
    of 200 ns, 312.5 kHz (designed for 40 MHz, where CLKDIV 2 makes 1.25
    MHz). As minichlink halts a hart: DMCONTROL written; DMSTATUS read; a
    command copying x8 to DATA0; ABSTRACTCS read; DATA0 written and read
    back from the module's registers; 0x7F read with nothing loaded; and
    DATA0 read with the reply loaded for DATA1, which is dropped. The
    probe's host gets each value or None, the module's host each write and
    the address of each read. SWCLK must be 16 samples low and 16 high
    through each frame; SWDIO never changes in the same sample as SWCLK,
    and changes while SWCLK is high only for 8 STARTs and 8 STOPs.

    perigoso's RVSWD decoder (sigrok-rvswd; its repository's licence is
    BSD-3-Clause, while its pd.py declares GPL-2.0 or later) reads every
    frame exactly as expected: START, the 52 bits, its fields and STOP. Its
    limits: it checks no parity and no timing; it names the 52 bits its
    own way (bits 8-9 "PARITY HOST", so 2p + 1 with bit 9 let go; 10-13
    "PADDING HOST", 0xc; 46-47 "PARITY TARGET", 2p + 1; 48-49 "STATUS";
    50-51 "PADDING TARGET"), and calls the data of a write "DATA TARGET"
    too; and it reports a frame of the wrong length or a stray STOP with
    print(), not as an annotation. Then bit 22 of the DMSTATUS answer (a
    1) is held low on the recording through its clock: the decoder must
    read that bit as 0 and the data as 0x000c0382, and nothing else
    differently."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF

    async def board():
        """Pins 0 and 2 joined (SWCLK), 1 and 3 (SWDIO, low when either
        pulls it)."""
        while True:
            await RisingEdge(dut.clk)
            oe, out = int(dut.uio_oe.value), int(dut.uio_out.value)
            swclk = (out & 1) if oe & 1 else 1
            swdio = 0 if oe & ~out & 0x0A else 1
            dut.uio_in.value = 0xF0 | swclk | (swdio << 1) | (swclk << 2) | (swdio << 3)

    wired = cocotb.start_soon(board())
    trace = sigrok.Trace(dut, {name: (lambda k=k: (int(dut.uio_in.value) >> k) & 1)
                               for name, k in (("clk", 0), ("dio", 1))})
    chip = pe.Chip(sim_port(dut))
    got = {}

    @bridge
    def session():
        r = link.Rvswd(chip, firmware("rvswd_probe"), firmware("rvswd_probe_rx"),
                       firmware("rvswd_dm"), firmware("rvswd_dm_reply"),
                       registers={0x11: 0x004C0382, 0x16: 0x08000302},
                       clock_hz=10_000_000, swclk_hz=312_500)
        values = []
        r.write(0x10, 0x80000001)
        r.load(0x11)
        values.append(r.read(0x11))
        r.write(0x17, 0x00221008)
        r.load(0x16)
        values.append(r.read(0x16))
        r.write(0x04, 0x0000CAFE)
        while len(r.writes) < 3:  # the module's register written...
            r.serve()
        r.load(0x04)  # ...is what it answers with
        values.append(r.read(0x04))
        values.append(r.read(0x7F))
        r.load(0x05, 0x00000001)
        values.append(r.read(0x04))
        while len(r.reads) < 5:
            r.serve()
        got.update(values=values, writes=r.writes, reads=r.reads)

    await session()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    wired.cancel()
    assert got["values"] == [0x004C0382, 0x08000302, 0x0000CAFE, None, None], got
    assert got["writes"] == [(0x10, 0x80000001), (0x17, 0x00221008), (0x04, 0x0000CAFE)], got
    assert got["reads"] == [0x11, 0x16, 0x04, 0x7F, 0x04], got
    # Samples are 0.1 us: through a frame SWCLK is 1.6 us low and 1.6 us
    # high, 53 clocks a frame.
    lows = trace.low_pulses("clk")
    assert len(lows) == 8 * 53 and {b - a for a, b in lows} == {16}, sorted({b - a for a, b in lows})
    for f in range(8):
        falls = [a for a, _ in lows[53 * f:53 * f + 53]]
        assert {b - a for a, b in zip(falls, falls[1:])} == {32}, (f, falls)
    clk = trace.level("clk")
    level = dict(clk)

    def at(t):
        return max((u, v) for u, v in level.items() if u <= t)[1]

    starts = stops = 0
    for t, v in trace.level("dio")[1:]:
        assert t not in level, ("SWDIO changed with SWCLK", t)
        if at(t):
            starts += v == 0
            stops += v == 1
    assert (starts, stops) == (8, 8), (starts, stops)
    if sigrok.extra_available():
        dec = "rvswd:clk=clk:dio=dio"
        found = trace.decode(dec, None, extra=True)

        def parity(v):
            return bin(v).count("1") & 1

        def frame(address, write, data, answered=True):
            header = (address << 1) | write
            bits = [header >> (7 - k) & 1 for k in range(8)] + [parity(header), 1, 1, 1, 0, 0]
            if answered:
                bits += [data >> (31 - k) & 1 for k in range(32)] + [parity(data)]
            else:  # SWDIO let go: all ones
                bits += [1] * 33
            bits += [1, 1, 1, 1, 0]
            return (["START"] + ["BIT %d: %d" % (k, b) for k, b in enumerate(bits)]
                    + ["ADDR HOST 0x%02x" % address, "OPERATION 0x%x" % write,
                       "PARITY HOST 0x%x" % (2 * bits[8] + 1), "PADDING HOST 0xc",
                       "DATA TARGET 0x%08x" % (data if answered else 0xFFFFFFFF),
                       "PARITY TARGET 0x%x" % (2 * bits[46] + 1), "STATUS 0x3",
                       "PADDING TARGET 0x2", "STOP"])

        want = (frame(0x10, 1, 0x80000001) + frame(0x11, 0, 0x004C0382)
                + frame(0x17, 1, 0x00221008) + frame(0x16, 0, 0x08000302)
                + frame(0x04, 1, 0x0000CAFE) + frame(0x04, 0, 0x0000CAFE)
                + frame(0x7F, 0, 0, answered=False) + frame(0x04, 0, 0, answered=False))
        assert texts(found) == want, texts(found)
        # The second frame's bit 23 is bit 22 of DMSTATUS, a 1: held low
        # from just after the fall of SWCLK that starts it to just after
        # the next, so that it changes only while SWCLK is low.
        k = 62 + 1 + 23
        a, b, text = found[k]
        assert text == "BIT 23: 1", found[k]
        wrong = texts(trace.forced("dio", a + 2, b + 2, 0).decode(dec, None, extra=True))
        swap = {k: "BIT 23: 0", 62 + 1 + 52 + 4: "DATA TARGET 0x000c0382"}
        assert want[62 + 1 + 52 + 4] == "DATA TARGET 0x004c0382", want[62:125]
        assert wrong == [swap.get(i, t) for i, t in enumerate(want)], wrong

@cocotb.test(timeout_time=1500, timeout_unit="ms")
async def test_keeloq(dut):
    """KeeLoq code hopping as the Microchip HCS301 encoder sends it (data
    sheet DS21143), with the cipher computed on the chip, on four threads:
    the high half of the cipher's state and each round's new bit (thread
    0), the low half and the count of rounds (thread 3) and the 64-bit key
    (thread 2), which show each other the state on pins 0 to 5, 36 cycles a
    round; and the code word sender (thread 1, chained to thread 0) on pin
    6. The chip is clocked at 1 MHz: the cipher threads at CLKDIV 1 (528
    rounds in 19 ms; 0.48 ms at 40 MHz) and the sender with a 25 us tick
    (CLKDIV 25; 1000 at 40 MHz), so TE is 400 us, BSL 00. The host gives
    the key once, an encoder's key made by normal learning from a
    manufacturer's key and the serial number, and four code words: the
    synchronisation counter 5, 6, 7 and 8 with other buttons, VLOW once and
    RPT once. The pin must be exactly the code words the host's own KeeLoq
    gives, to the sample: 12 preamble pulses of 1 TE, a header of 10 TE,
    each bit 1 TE high and 2 low or 2 high and 1 low, and 39 TE of guard
    time between code words. The host's KeeLoq is checked against the
    published test vector first.

    Two KeeLoq decoders this project did not write read the pin. The one
    from sigrok pull request 116 (by Andrea Orazi) gives each code word's
    hopping code, serial number, each button bit, VLOW and RPT.
    RoganDawes's gives the same and, given the manufacturer's key, works
    out the encoder's key by normal learning and decrypts each hopping
    code with a KeeLoq of its own: it must find the plaintext the host gave,
    counter, discrimination value and buttons. It reports a code word at
    the rising edge after it, so the fourth code word is there to close the
    third. Then one bit of the second hopping code, a 1, is held high 1 TE
    longer, which makes it a 0: both decoders must read that hopping code
    with the bit cleared, and it no longer decrypts to the plaintext."""
    K = coded.KeeLoq
    assert K.encrypt(0xF741E2DB, 0x5CEC6701B79FD949) == 0xE44F4CDF
    assert K.decrypt(0xE44F4CDF, 0x5CEC6701B79FD949) == 0xF741E2DB
    await reset(dut, period_ps=1_000_000)
    trace = sigrok.Trace(dut, {"rf": lambda: (int(dut.uio_out.value) & int(dut.uio_oe.value)) >> 6 & 1},
                         clock_hz=1_000_000)
    chip = pe.Chip(sim_port(dut))
    mkey, serial = 0x5CEC6701B79FD949, 0x5A1C2E5
    key = K.normal_key(serial, mkey)
    words = [(0b0010, 5, False, False), (0b0010, 6, False, True), (0b1001, 7, True, False),
             (0b0100, 8, False, False)]  # S3-S0, counter, VLOW, RPT
    plains = [K.plaintext(b, c, serial & 0x3FF) for b, c, _, _ in words]
    hops = [K.encrypt(p, key) for p in plains]

    @bridge
    def session():
        kl = K(chip, firmware("keeloq_cipher"), firmware("keeloq_tx"), firmware("keeloq_key"),
               firmware("keeloq_low"), key, clock_hz=1_000_000)
        for b, c, vlow, rpt in words:
            kl.send(serial, b, c, vlow=vlow, rpt=rpt)

    await session()
    # 12 + 66 rising edges a code word, then the last one's guard time.
    while sum(v for _, v in trace.level("rf")) < 78 * len(words):
        await ClockCycles(dut.clk, 10_000)
    await ClockCycles(dut.clk, 20_000)
    trace.stop()

    def bits(hop, buttons, vlow, rpt):
        s = [(buttons >> k) & 1 for k in range(4)]
        return ([(hop >> i) & 1 for i in range(32)] + [(serial >> i) & 1 for i in range(28)]
                + [s[3], s[0], s[1], s[2], int(vlow), int(rpt)])

    te = 400  # samples of 1 us
    want = []
    for hop, (b, _, vlow, rpt) in zip(hops, words):
        if want:
            want[-1] += 39 * te  # the guard time
        want += [te] * 23 + [10 * te]
        for bit in bits(hop, b, vlow, rpt):
            want += [te, 2 * te] if bit else [2 * te, te]
    level = trace.level("rf")
    changes = [t for t, v in level][next(i for i, (_, v) in enumerate(level) if v):]
    got = [b - a for a, b in zip(changes, changes[1:])]
    assert got == want[:-1], next((i, g, w) for i, (g, w) in enumerate(zip(got, want)) if g != w)
    if sigrok.extra_available():
        orazi, orazi_rows = "keyloq:pwm=rf", "keyloq=encryp_data:fixed_data"
        rogan, rogan_rows = "keeloq:data=rf:mkey=%016x" % mkey, "keeloq=fields:decrypted"

        def orazi_want(hops):
            out = []
            for hop, (b, _, vlow, rpt) in zip(hops, words):
                s = [(b >> k) & 1 for k in range(4)]
                out += ["0x%07X" % hop, "0x%07X" % serial, "S3 = %d" % s[3], "S0 = %d" % s[0],
                        "S1 = %d" % s[1], "S2 = %d" % s[2], "Battery Low" if vlow else "Battery High",
                        "Yes" if rpt else "No"]
            return out

        def rogan_want(hops, decrypted):
            out = []
            for hop, plain, (b, _, vlow, rpt) in list(zip(hops, decrypted, words))[:-1]:
                s = [(b >> k) & 1 for k in range(4)]
                out += ["Hop: 0x%08x" % hop, "Serial: %07x" % serial,
                        "Buttons %x" % (s[3] | (s[0] << 1) | (s[1] << 2) | (s[2] << 3)),
                        "Vlow: %d" % vlow, "Repeat: %d" % rpt, "Decrypted: 0x%08x" % plain]
            return out

        found = texts(trace.decode(orazi, orazi_rows, extra=True))
        assert found == orazi_want(hops), found
        found = texts(trace.decode(rogan, rogan_rows, extra=True))
        assert found == rogan_want(hops, plains), found
        # The second hopping code's lowest 1 held high from 1 TE to 2.
        i = (hops[1] & -hops[1]).bit_length() - 1
        rises = [t for t, v in level if v]
        fall = rises[78 + 12 + i] + te
        wrong = trace.forced("rf", fall, fall + te, 1)
        bad = list(hops)
        bad[1] &= ~(1 << i)
        decrypted = list(plains)
        decrypted[1] = K.decrypt(bad[1], key)
        assert decrypted[1] != plains[1]
        found = texts(wrong.decode(orazi, orazi_rows, extra=True))
        assert found == orazi_want(bad), found
        found = texts(wrong.decode(rogan, rogan_rows, extra=True))
        assert found == rogan_want(bad, decrypted), found


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_adat(dut):
    """ADAT, the Alesis eight-channel digital audio interface (the
    lightpipe bit stream), from the chip as its transmitter on two chained
    threads: adat_frame (thread 0) builds each 256-bit frame from the
    host's nibbles, with the sync's ten 0s and the 1 before the user bits
    and before every nibble; adat_line (thread 1) puts it on P0, NRZI
    coded, 5 ticks a bit. The chip is clocked at 40 MHz with CLKDIV 1: 8
    Mbit/s and 31.25 kHz frames, not 48 kHz ADAT (12.288 Mbit/s, which is
    not a whole number of 40 MHz clocks a bit; see AdatTx). The host plays
    the frames from the packet buffer: three frames of known samples and
    user bits (the extremes of a 24-bit sample, every nibble value, runs
    of four 0s, every user bit), then one of silence: four frames are 49
    words exactly, and where they end the line stops, after the silent
    frame's last nibble and before the 1 that would end it.

    On the recording every edge from the first is a whole number of bits
    after it, 5 samples a bit, and 1 to 5 bits after the one before, or 11
    at a sync. Hans Baier's ADAT decoder (sigrok pull request 68; GPL-2.0
    or later), told the frame rate, reads the line and gives exactly the
    annotations expected: for each of the three frames its sync, user
    bits, and the eight samples in hex, then the samples as signed
    decimals and the user bits again; for the silent frame its sync, user
    bits and channels 0 to 6, since it reads a nibble only at an edge
    after it and the last has none. Its limits, none of which this test
    leans on: it checks no timing beyond rounding each interval to whole
    bits, which the test does; it takes at most one nibble at each edge,
    so nothing at the end of a recording is read without edges after it;
    it starts by counting bits from the recording's start, so the
    recording is given to it from just before the first edge; and it
    needs a sample rate of at least 2.5 samples a bit. Then the line is
    held at the other level for one bit time, the first bit of the third
    nibble of the first frame's channel 4 (0x123456): the two edges this
    makes turn its 0 0 1 1 into 1 1 1 1, and the decoder must read
    0x12f456 there (+1242198), and nothing else differently."""
    await reset(dut, period_ps=25_000)
    trace = sigrok.Trace(dut, {"line": lambda: (int(dut.uio_out.value) | ~int(dut.uio_oe.value)) & 1},
                         clock_hz=40_000_000)
    chip = pe.Chip(sim_port(dut))
    frames = [(0b0001, [0x000000, 0x7FFFFF, 0x800000, 0xFFFFFF, 0x123456, 0xABCDEF, 0x000001, 0x555555]),
              (0b1010, [0x111111 * (i + 1) for i in range(8)]),
              (0b1111, [0xF00000, 0x0F0000, 0x00F000, 0x000F00, 0x0000F0, 0x00000F, 0xFEDCBA, 0x010203]),
              (0, [0] * 8)]

    @bridge
    def session():
        coded.AdatTx(chip, firmware("adat_frame"), firmware("adat_line"), rate=31_250,
                     clock_hz=40_000_000).play(frames)

    await session()
    # The line still for 100 bits after its last edge.
    level = trace.level("line")
    while len(level) < 3 or trace.n - level[-1][0] < 500:
        await ClockCycles(dut.clk, 500)
        level = trace.level("line")
    trace.stop()
    # The pin made an output (low: thread 1 set it so first), then the
    # frames from the first rise on.
    rises = [t for t, v in level if v == 1]
    first = rises[1] if level[0][1] == 1 else rises[0]
    edges = [t for t, _ in level if t >= first]
    assert all((t - first) % 5 == 0 for t in edges), "an edge between bits"
    gaps = [(b - a) // 5 for a, b in zip(edges, edges[1:])]
    assert set(gaps) <= {1, 2, 3, 4, 5, 11} and gaps.count(11) == 4, sorted(set(gaps))
    # Up to the 1 before the silent frame's last nibble: 3 frames and 251 bits.
    assert (edges[-1] - first) // 5 == 3 * 256 + 251, (edges[-1] - first) // 5
    if sigrok.extra_available():
        dec = "adat:adat=line:samplerate=31250"
        rows = "adat=fields:user-data:" + ":".join("channel%d" % k for k in range(8))
        found = trace.decode(dec, rows, start=first - 1, extra=True)

        def signed(v):
            return "%+d" % (v - (1 << 24) if v & 0x800000 else v)

        want = []
        for user, samples in frames[:3]:
            want += (["SYNC", "USER DATA: 0b{:04b}".format(user)]
                     + ["Channel %d: 0x%06x" % (k, v) for k, v in enumerate(samples)]
                     + [signed(v) for v in samples] + [bin(user)])
        want += ["SYNC", "USER DATA: 0b0000"] + ["Channel %d: 0x000000" % k for k in range(7)]
        assert texts(found) == want, texts(found)
        # The first bit of channel 4's third nibble in frame 0: bit 16 + 5
        # x (4 x 6 + 2) + 1 of the frame, counted from the 1 before its
        # sync, held at the other level for one bit.
        a = first + 5 * (16 + 5 * 26 + 1)
        lv = [v for t, v in level if t <= a][-1]
        wrong = texts(trace.forced("line", a, a + 5, 1 - lv).decode(dec, rows, start=first - 1, extra=True))
        swap = {"Channel 4: 0x123456": "Channel 4: 0x12f456", "+1193046": "+1242198"}
        assert wrong == [swap.get(t, t) for t in want], wrong


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_swire(dut):
    """Telink SWire, the one-wire debug interface of Telink's TLSR chips,
    with the chip at both ends: the master (a programmer) on thread 0, pin
    0, and a slave on thread 1, pin 1, both open-drain and joined here as
    one wire, low when either pulls. The slave's memory is kept by its
    driver (link.Swire), which loads the slave with the bytes each read
    asks for, at most four at a time, before the master triggers them.
    The chip is clocked at 40 MHz with CLKDIV 2: a unit of 4 ticks is 200
    ns, a bit of 5 units 1 us, 1 Mbit/s. The master writes the SWS speed
    register (0x00B2) and reads it back, as TlsrComProg does first, writes
    four bytes at 0x840000 with ID 5 and reads them back, reads two
    bytes the slave's driver was given at 0x00007E, and reads six bytes
    from 0x83FFFE, two the driver never had (0) and four written before,
    in two loads of the slave. Every read gives back what was written,
    through the slave: its driver stores what the slave saw written. Every
    low on the wire is 200 ns (a 0, a frame's end, a trigger) or 800 ns
    (a 1), every cell inside a frame or a slave's byte 1 us, every answer
    falls 900 ns after its trigger ends (Telink asks only for more than
    the trigger's 200), and the slave pulls the line for its answers only.
    The SWire decoder for sigrok by Stefan Hacker (hacst), which this
    project did not write (GPL-2.0-or-later by its headers; its repository
    has no licence file), is given the bit rate, 1000000, and 3 address
    bytes, and reads every bit, START, address, R/W and ID, byte written,
    trigger, byte read and END. It checks only the length of each low
    (0.5 to 1.5 units a 0, 3.5 to 4.5 a 1) and a gap of over 10 units in
    a frame or before a slave's byte; it does not check that cells are 5
    units apart, that a frame's end or a trigger is short (a 1 of 4 units
    passes for either), that the slave's end is there at all as anything
    but one more low, or who pulled the line, which the test does on the
    recording. Then the first byte written, 0x32, has its first bit (a 0)
    held low for 4 units: the decoder must read 0xB2."""
    await reset(dut, period_ps=25_000)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF

    def pulled(k):
        return (int(dut.uio_oe.value) >> k) & 1 and not (int(dut.uio_out.value) >> k) & 1

    async def wire():
        """Pins 0 and 1 joined: the line is low when either pulls it."""
        while True:
            await RisingEdge(dut.clk)
            level = 0 if pulled(0) or pulled(1) else 1
            dut.uio_in.value = (int(dut.uio_in.value) & ~3) | (3 * level)

    joined = cocotb.start_soon(wire())
    trace = sigrok.Trace(dut, {"swire": lambda: int(dut.uio_in.value) & 1,
                               "slave": lambda: int(not pulled(1))}, clock_hz=40_000_000)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        sw = link.Swire(chip, firmware("swire_master"), firmware("swire_slave"), addr_bytes=3,
                        memory={0x7E: 0x02, 0x7F: 0x55}, bit_rate=1_000_000, clock_hz=40_000_000)
        sw.write(0x0000B2, [0x32])
        got = [sw.read(0x0000B2, 1)]
        sw.write(0x840000, [0xDE, 0xAD, 0x01, 0x7F], id=5)
        got += [sw.read(0x840000, 4, id=5), sw.read(0x00007E, 2), sw.read(0x83FFFE, 6)]
        while len(sw.transactions) < 6:
            sw.serve()
        return got, sw.transactions, sw.bit_rate

    got, seen, bit_rate = await session()
    await ClockCycles(dut.clk, 2_000)
    trace.stop()
    joined.cancel()
    assert bit_rate == 1_000_000, bit_rate
    assert got == [[0x32], [0xDE, 0xAD, 0x01, 0x7F], [0x02, 0x55], [0, 0, 0xDE, 0xAD, 0x01, 0x7F]], got
    assert seen == [("write", 0xB2, 0, [0x32]), ("read", 0xB2, 0), ("write", 0x840000, 5, [0xDE, 0xAD, 0x01, 0x7F]),
                    ("read", 0x840000, 5), ("read", 0x7E, 0), ("read", 0x83FFFE, 0)], seen
    # Samples are 25 ns, a unit 8. The master's frames: START, 3 address
    # bytes, RW_ID, a write's bytes, END, 10 lows each; a read's bytes: the
    # master's trigger, then the slave's 8 bits and its end.
    frames = [7, 10]  # the writes' frames
    reads = [1, 4, 2, 6]  # the reads' bytes
    lows = trace.low_pulses("swire")
    assert sorted({b - a for a, b in lows}) == [8, 32], sorted({b - a for a, b in lows})
    assert len(lows) == 10 * (sum(frames) + 6 * len(reads)) + 10 * sum(reads), len(lows)
    slave = set(trace.low_pulses("slave"))
    k, answers = 0, set()
    for kind, n in [("w", 7), ("r", 1), ("w", 10), ("r", 4), ("r", 2), ("r", 6)]:
        nframes = n if kind == "w" else 5
        for f in range(nframes):
            falls = [a for a, _ in lows[k:k + 10]]
            assert {b - a for a, b in zip(falls, falls[1:])} == {40}, (k, falls)
            assert lows[k + 9][1] - lows[k + 9][0] == 8, (k, lows[k + 9])
            assert not any((a - 1, b - 1) in slave for a, b in lows[k:k + 10]), k
            k += 10
        for _ in range(n if kind == "r" else 0):
            trig = lows[k]
            assert trig[1] - trig[0] == 8 and (trig[0] - 1, trig[1] - 1) not in slave, trig
            byte = lows[k + 1:k + 10]
            answers.add(byte[0][0] - trig[1])
            falls = [a for a, _ in byte]
            assert {b - a for a, b in zip(falls, falls[1:])} == {40}, (k, falls)
            assert byte[-1][1] - byte[-1][0] == 8, (k, byte[-1])
            assert all((a - 1, b - 1) in slave for a, b in byte), (k, byte)
            k += 10
        if kind == "r":
            falls = [a for a, _ in lows[k:k + 10]]  # END
            assert {b - a for a, b in zip(falls, falls[1:])} == {40}, (k, falls)
            k += 10
    assert k == len(lows) and answers == {36}, (k, answers)
    assert len(slave) == 9 * sum(reads), len(slave)
    if sigrok.extra_available():
        decoder = "swire:swire=swire:bitrate=1000000:addr_bytes=3"
        found = trace.decode(decoder, extra=True)

        def bits(byte):
            return ["1" if byte >> (7 - k) & 1 else "0" for k in range(8)]

        def frame(byte, cmd=0):
            return [str(cmd)] + bits(byte) + [f"0x{byte:02X}"]

        def head(address, id, read):
            return (frame(0x5A, 1) + ["START"]
                    + [t for k in (2, 1, 0) for t in frame((address >> (8 * k)) & 0xFF)]
                    + [f"ADDR: 0x{address:06X}"]
                    + frame((0x80 if read else 0) | id) + [f"{'R' if read else 'W'} ID:{id}"])

        def write(address, data, id=0):
            return (head(address, id, False) + [t for b in data for t in frame(b) + [f"0x{b:02X}"]]
                    + frame(0xFF, 1) + ["END"])

        def read(address, data, id=0):
            return (head(address, id, True)
                    + [t for b in data for t in ["Trigger"] + bits(b) + [f"0x{b:02X}"] * 2]
                    + frame(0xFF, 1) + ["END"])

        want = (write(0xB2, [0x32]) + read(0xB2, [0x32]) + write(0x840000, [0xDE, 0xAD, 0x01, 0x7F], 5)
                + read(0x840000, [0xDE, 0xAD, 0x01, 0x7F], 5) + read(0x7E, [0x02, 0x55])
                + read(0x83FFFE, [0, 0, 0xDE, 0xAD, 0x01, 0x7F]))
        assert texts(found) == want, texts(found)
        # The first byte written, 0x32: its first bit, a 0 (1 unit low),
        # held low for 4 units, a 1.
        a = lows[51][0]
        wrong = texts(trace.forced("swire", a, a + 32, 0).decode(decoder, extra=True))
        k = len(frame(0x5A, 1)) + 1 + 3 * len(frame(0)) + 1 + len(frame(0)) + 1
        assert want[k:k + 11] == frame(0x32) + ["0x32"], want[k:k + 11]
        assert wrong == want[:k] + frame(0xB2) + ["0xB2"] + want[k + 11:], wrong


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_tm1637(dut):
    """The TM1637 LED display driver and the microcontroller that drives it,
    on one chip: the controller (thread 2) on pins 2 (CLK) and 3 (DIO,
    open-drain), the TM1637's serial interface (thread 0) on pins 0 (CLK in)
    and 1 (DIO, open-drain) and its command decoder (thread 1), fed by
    CHAIN. The test joins them as a board would: 2 to 0, and 1 and 3 as one
    wired-AND line with a pull-up. The chip is clocked at 40 MHz (the clock
    it is designed for) with CLKDIV 40: CLK is 8 ticks of 1 us, 125 kHz,
    under the data sheet's 250 kHz for key reads. Eight transactions: three
    write "12.34" to registers 0 to 3 (the data command 0x40, the address
    command 0xC0 and four digits) and turn the display on at 4/16 (0x8A); a
    key read (0x42) answers with K1 and SG3 down, the image the host gave
    the TM1637 (0xF5); the fixed mode (0x44) writes "0" then "1" to register
    5 (0xC5); display control turns the display off at 1/16 (0x80); and a
    last key read, after the host gives no key, answers 0xFF. Every byte is
    acknowledged, and the TM1637's host gets each register write and display
    control in order. CLK is 4 us high (longer only around a START or STOP)
    and at least 4 us low (the data sheet asks for 400 ns); DIO never
    changes in the same sample as CLK, and changes while CLK is high only
    for the 8 STARTs and 8 STOPs.

    mrkalePythonApp's TM1637 decoder, stacked on his tmc decoder for the
    bus, reads CLK and DIO and gives exactly the annotations expected: each
    START, STOP, command and data byte with its ACK (tmc), and each
    command's fields, the segments of each digit and the digits shown
    ("Tubes", at STOP) (tm1637). Both use three helpers from his own
    srdhelper module, which extra_decoders.sh sets beside sigrok's. Its
    limits: it checks no timing (a bit is DIO as CLK rises, the ACK DIO
    at the ninth clock); it numbers the registers from 1 ("Digit: 1" is
    C0H); and it has no key scanning, so the byte a key read returns is
    taken for display data: its set bits shown as segments, and 0xF5
    shown as "?" and 0xFF as "8." in Tubes. The test asserts that as it
    is. Then two faults are planted on the recording, each held only while
    CLK is low or through one rising edge: the decimal point of the "2" (bit
    7 of 0xDB) held low, which the decoder must read as 0x5B, with no dp
    and "Tubes: 1234"; and DIO held high through the ACK of 0x8A, which
    it must report as NACK. Nothing else may change."""
    clock_hz = 40_000_000
    await reset(dut, period_ps=25_000)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF

    async def board():
        """Pins 2 and 0 joined (CLK), 1 and 3 (DIO, low when either pulls
        it)."""
        while True:
            await RisingEdge(dut.clk)
            oe, out = int(dut.uio_oe.value), int(dut.uio_out.value)
            clk = (out >> 2) & 1 if oe & 4 else 1
            dio = 0 if oe & ~out & 0x0A else 1
            dut.uio_in.value = 0xF0 | clk | (dio << 1) | (clk << 2) | (dio << 3)

    wired = cocotb.start_soon(board())
    trace = sigrok.Trace(dut, {name: (lambda k=k: (int(dut.uio_in.value) >> k) & 1)
                               for name, k in (("clk", 0), ("dio", 1))}, clock_hz=clock_hz)
    chip = pe.Chip(sim_port(dut))
    got = {}

    @bridge
    def session():
        t = i2c2.Tm1637(chip, firmware("tm1637_bus"), firmware("tm1637_regs"),
                        firmware("tm1637_ctl"), clock_hz=clock_hz, clk_hz=125_000)
        # The TM1637's host takes the updates as they come: 8 fill the FIFOs.
        acks, keys, took = [], [], []
        acks.append(t.display(i2c2.Tm1637.segments("12.34"), pulse=2))
        took += t.updates()
        t.key(i2c2.Tm1637.key_code(False, 3))
        keys.append(t.read_keys())
        acks.append(t.display(i2c2.Tm1637.segments("01"), address=5, fixed=True))
        took += t.updates()
        acks.append(t.brightness(0, on=False))
        t.key(i2c2.Tm1637.NO_KEY)
        keys.append(t.read_keys())
        while len(took) < 8:
            took += t.updates()
        got.update(acks=acks, keys=keys, took=took, state=(t.registers, t.on, t.pulse))

    await session()
    await ClockCycles(dut.clk, 400)
    trace.stop()
    wired.cancel()
    assert got["acks"] == [True] * 3, got
    assert got["keys"] == [0xF5, 0xFF], got
    assert got["took"] == [("digit", 0, 0x06), ("digit", 1, 0xDB), ("digit", 2, 0x4F),
                           ("digit", 3, 0x66), ("display", True, 2), ("digit", 5, 0x3F),
                           ("digit", 5, 0x06), ("display", False, 0)], got
    assert got["state"] == ([0x06, 0xDB, 0x4F, 0x66, 0, 0x06], False, 0), got
    # Samples are 25 ns: CLK 4 us high, and low 4 us or more (it waits low
    # for the host's next byte).
    # Every time CLK is high and DIO stays still (no START or STOP in it)
    # is one clock's.
    clk = trace.level("clk")
    moves = [t for t, _ in trace.level("dio")[1:]]
    spans = [(a, b, v) for (a, v), (b, _) in zip(clk, clk[1:]) if a > 0]
    highs = [b - a for a, b, v in spans if v == 1 and not any(a < t < b for t in moves)]
    lows = [b - a for a, b, v in spans if v == 0]
    stops = 8
    assert highs and set(highs) == {160}, sorted(set(highs))
    assert lows and min(lows) == 160, sorted(set(lows))
    level = {name: dict(trace.level(name)) for name in ("clk", "dio")}

    def at(name, t):
        return max((u, v) for u, v in level[name].items() if u <= t)[1]

    starts = ends = 0
    for t, v in trace.level("dio")[1:]:
        assert t not in level["clk"], ("DIO changed with CLK", t)
        if at("clk", t):
            starts += v == 0
            ends += v == 1
    assert (starts, ends) == (stops, stops), (starts, ends)
    if sigrok.extra_available():
        dec, ann = "tmc:clk=clk:dio=dio,tm1637", "tmc=data,tm1637"
        found = trace.decode(dec, ann, extra=True)
        seg = "abcdefg" + "p"

        def data(b, ack="ACK"):
            return ([("dp" if i == 7 else seg[i]) for i in range(8) if b >> i & 1]
                    + ["Data: 0x%02x" % b, ack])

        def data_command(b):
            return (["Data command", "Reserved", "Reserved", ("Normal", "Test")[b >> 3 & 1],
                     ("AutoAddr", "FixedAddr")[b >> 2 & 1], ("Write", "Read")[b >> 1 & 1],
                     "Reserved", "Command: 0x%02x" % b, "ACK"])

        def address(b):
            return (["Address command", "Reserved", "Reserved", "Reserved",
                     "Digit: %d" % ((b & 7) + 1), "Command: 0x%02x" % b, "ACK"])

        def control(b, ack="ACK"):
            return (["Display command", "Reserved", "Reserved", ("OFF", "ON")[b >> 3 & 1],
                     "Contrast: %d/16" % (1, 2, 4, 10, 11, 12, 13, 14)[b & 7],
                     "Command: 0x%02x" % b, ack])

        want = (["Start"] + data_command(0x40) + ["Stop"]
                + ["Start"] + address(0xC0) + data(0x06) + data(0xDB) + data(0x4F) + data(0x66)
                + ["Tubes: 12.34", "Stop"]
                + ["Start"] + control(0x8A) + ["Stop"]
                + ["Start"] + data_command(0x42) + data(0xF5) + ["Tubes: ?", "Stop"]
                + ["Start"] + data_command(0x44) + ["Stop"]
                + ["Start"] + address(0xC5) + data(0x3F) + data(0x06) + ["Tubes: 01", "Stop"]
                + ["Start"] + control(0x80) + ["Stop"]
                + ["Start"] + data_command(0x42) + data(0xFF) + ["Tubes: 8.", "Stop"])
        assert texts(found) == want, texts(found)
        rises = [t for t, v in clk if v == 1]
        tick = 40

        def nth_rise(text, k):
            """The k-th rising edge of CLK from the start of [text]'s byte."""
            a = next(a for a, _, x in found if x == text)
            return rises[rises.index(a) + k]

        # Bit 7 of 0xDB, its decimal point: held low from the middle of the
        # low half before its rising edge to just after the next falling
        # edge, before the TM1637 pulls DIO low for the ACK anyway.
        r = nth_rise("Data: 0xdb", 7)
        held = trace.forced("dio", r - 2 * tick, r + 4 * tick + 20, 0)
        wrong = texts(held.decode(dec, ann, extra=True))
        at_db = want.index("Data: 0xdb")
        swap = want[:at_db - 6] + data(0x5B) + want[at_db + 2:]
        swap[swap.index("Tubes: 12.34")] = "Tubes: 1234"
        assert wrong == swap, wrong
        # The ACK of 0x8A: DIO held high through the ninth clock, from the
        # middle of its low half to just after it falls, where the TM1637
        # lets go.
        r = nth_rise("Command: 0x8a", 8)
        held = trace.forced("dio", r - 2 * tick, r + 4 * tick + 20, 1)
        wrong = texts(held.decode(dec, ann, extra=True))
        at_8a = want.index("Command: 0x8a")
        assert wrong == want[:at_8a + 1] + ["NACK"] + want[at_8a + 2:], wrong


@cocotb.test(timeout_time=2000, timeout_unit="ms")
async def test_onkyo_ri(dut):
    """Onkyo RI, the 3.5 mm control link between Onkyo audio components,
    with the chip at both ends: the sender (thread 0) drives P0 and the
    receiver (thread 1) reads P1, and the test joins the two as one RI
    cable would. The sender's host gives five codes (amplifier power on,
    volume up, input CD, CD play, and 0xABC, which no list names); the
    chip makes each message, a header of 3 ms high and 1 ms low, the 12
    bits most significant first, each a 1 ms pulse and 1 ms low for a 0
    or 2 ms for a 1, a footer pulse of 1 ms and then 20 ms low, the times
    of docbender's OnkyoRI library for Arduino. The receiver checks each
    message's times, header and footer, and its host must get the five
    codes back. The chip is clocked at 100 kHz with CLKDIV 5, a 50 us
    tick (CLKDIV 2000 at 40 MHz), so the times are the real ones and the
    recording's samples are 10 us. Every pulse and low must be exactly
    the library's, and the messages 20 ms apart.

    Janusz Kostorz's Onkyo RI decoder (sigrok pull request 65, closed
    unmerged) reads the line and gives exactly the annotations expected:
    each message's start, its 12 bits, its code in hex, its stop, and the
    code's name from its list (lists.py), "Unknown RI code" for 0xABC. It
    reads the samplerate in start(), so it is given a session file. Its
    polarity option is set to "active high"; its default, "active-high",
    is not one of the values it offers ("auto", "active low", "active
    high"), and works only because anything but "active low" counts as
    active high; "auto" takes the level of the first sample as idle; with
    "active low" it finds nothing here. Its limits, which this test does
    not lean on: it times only from rise to rise (4 ms a header, 2 or 3 ms
    a bit, 10% either way), so it checks no pulse's width; it ends a
    message at the first edge after the 12th bit, whatever that is; it
    checks no gap between messages (more than 7 ms low only starts it
    afresh); and its stop annotation always ends 7 ms after the footer's
    rise. Then the last bit of CD play, a 1, has its low cut to 1 ms on
    the recording (the line held high 1 ms early): the decoder must read
    0xF1A, CD 7, and nothing else differently."""
    clock_hz = 100_000
    await reset(dut, period_ps=1_000_000_000_000 // clock_hz)

    def line():  # the RI line: P0 while the chip drives it, else low (idle)
        return int(dut.uio_out.value) & int(dut.uio_oe.value) & 1

    async def cable():  # P0 to P1
        while True:
            await RisingEdge(dut.clk)
            dut.uio_in.value = line() << 1

    wired = cocotb.start_soon(cable())
    trace = sigrok.Trace(dut, {"ri": line}, clock_hz=clock_hz)
    chip = pe.Chip(sim_port(dut))
    codes = [0x02F, 0x002, 0x020, 0xF1B, 0xABC]

    @bridge
    def session():
        ri = misc.OnkyoRi(chip, firmware("onkyo_ri_tx"), firmware("onkyo_ri_rx"), clock_hz=clock_hz)
        ri.send(*codes)  # the FIFO holds four; the fifth waits for room
        return [ri.receive() for _ in codes]

    got = await session()
    await ClockCycles(dut.clk, 100)
    trace.stop()
    wired.cancel()
    assert got == codes, ["0x%03X" % c for c in got]
    # Each message's pulses (rise, fall) and the lows between them, in
    # samples of 10 us.
    edges = trace.level("ri")
    rises = [t for t, v in edges if v == 1]
    falls = [t for t, v in edges if v == 0 and t > 0]
    pulses = list(zip(rises, falls))
    assert len(pulses) == 14 * len(codes), len(pulses)
    for k, code in enumerate(codes):
        p = pulses[14 * k:14 * k + 14]
        assert [f - r for r, f in p] == [300] + [100] * 13, (k, p)
        lows = [b[0] - a[1] for a, b in zip(p, p[1:])]
        assert lows == [100] + [200 if (code >> (11 - i)) & 1 else 100 for i in range(12)], (k, lows)
        if k:
            assert p[0][0] - pulses[14 * k - 1][1] == 2000, "the gap is not 20 ms"
    if sigrok.extra_available():
        dec = "onkyo_ri:ri=ri:polarity=active high"
        found = trace.decode(dec, None, extra=True, srzip=True)
        names = {0x02F: "Amplifier power on", 0x002: "Amplifier volume up",
                 0x020: "Amplifier input CD", 0xF1B: "CD play", 0xF1A: "CD 7",
                 0xABC: "Unknown RI code"}

        def message(code):
            return (["Start", "Start"] + [str((code >> (11 - i)) & 1) for i in range(12)]
                    + ["0x%03X" % code, "Stop", "Stop", names[code]])

        want = [t for c in codes for t in message(c)]
        assert texts(found) == want, texts(found)
        # The start of each message is its header's rise.
        assert [a for a, _, text in found if text == "Start"][::2] == [p[0] for p in pulses[::14]], found
        # CD play's last bit: its pulse is the 13th of the 4th message;
        # the line held high from 1 ms after its pulse ends to the footer.
        _, f = pulses[14 * 3 + 12]
        wrong = texts(trace.forced("ri", f + 100, f + 200, 1).decode(dec, None, extra=True, srzip=True))
        assert wrong == [t for c in [0x02F, 0x002, 0x020, 0xF1A, 0xABC] for t in message(c)], wrong


# --- Devices on the engines the chip already had ------------------------------
#
# A device's own protocol on top of a bus: no new firmware, only what the
# host sends. sigrok's decoder for the device, stacked on its decoder for the
# bus, must find in the recording what the host meant.


async def i2c_session(dut, address, size=None, device=None):
    """The divider-timed I2C controller on a bus with cocotbext-i2c's memory
    at [address], or with the model [device] makes of the bus wires; returns
    the memory (or model) and a function running one transfer (the words to
    push; the reports popped)."""
    dut.dev_mode.value = 1
    pins = dict(sda=dut.i2c_sda, sda_o=dut.i2c_sda_dev, scl=dut.i2c_scl, scl_o=dut.i2c_scl_dev)
    memory = device(**pins) if device else I2cMemory(**pins, addr=address, size=size)
    await load(dut, firmware("i2c"))
    await configure_i2c(dut)
    await write(dut, PIN_MODES, 0b1010)  # P0 SDA, P1 SCL open-drain
    await write(dut, CTRL, 1)

    async def transfer(words):
        reports = []
        for w in words:  # a report comes back for every word, and the FIFOs hold four
            await push(dut, w)
            reports.append(await pop(dut))
        return reports

    def write_bytes(data):
        """START, address + W, the bytes, STOP."""
        return [i2c_write_word(address << 1, False)] + [
            i2c_write_word(b, k == len(data) - 1) for k, b in enumerate(data)]

    def read_bytes(pointer, n):
        """Set the pointer, repeated START, address + R, n bytes, STOP."""
        return [i2c_write_word(address << 1, False),
                i2c_write_word(pointer, False, restart=True),
                i2c_write_word((address << 1) | 1, False)] + [
                    i2c_read_word(k == n - 1) for k in range(n)]

    return memory, transfer, write_bytes, read_bytes


def i2c_trace(dut):
    return sigrok.Trace(dut, {"scl": lambda: int(dut.i2c_scl.value),
                              "sda": lambda: int(dut.i2c_sda.value)})


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_eeprom_24xx(dut):
    """A 24Cxx EEPROM on the I2C controller: a page write, a byte write, a
    read from the address they leave behind, and a read from an address of
    the host's choosing, which takes a repeated START. sigrok's 24xx
    decoder, on its I2C decoder, names the writes and that read;
    cocotbext-i2c's memory holds what was written and supplies what is
    read."""
    await reset(dut)
    trace = i2c_trace(dut)
    memory, transfer, write_bytes, read_bytes = await i2c_session(dut, 0x50, 256)
    await transfer(write_bytes([0x10, 0xDE, 0xAD, 0xBE]))
    await ClockCycles(dut.clk, 200)
    await transfer(write_bytes([0x0F, 0x55]))
    await ClockCycles(dut.clk, 200)
    reports = await transfer([i2c_write_word(0xA1, False)] + [i2c_read_word(k == 2) for k in range(3)])
    await ClockCycles(dut.clk, 200)
    random = await transfer(read_bytes(0x11, 2))
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert memory.read_mem(0x0F, 4) == bytes([0x55, 0xDE, 0xAD, 0xBE])
    assert [rev8(r & 0xFF) for r in reports[1:]] == [0xDE, 0xAD, 0xBE], reports
    assert [rev8(r & 0xFF) for r in random[3:]] == [0xAD, 0xBE], random
    if sigrok.available():
        decoder = "i2c,eeprom24xx"
        named = lambda found: [t for t in texts(found) if "(addr=" in t]
        want = ["Page write (addr=10, 3 bytes): DE AD BE", "Byte write (addr=0F, 1 byte): 55",
                "Sequential random read (addr=11, 2 bytes): AD BE"]
        found = trace.decode(decoder, "eeprom24xx")
        assert named(found) == want, named(found)
        # One START in the session is a repeated one, and no STOP comes
        # between the pointer and the read.
        bus = texts(trace.decode("i2c"))
        assert bus.count("Start repeat") == 1 and bus.count("Stop") == 4, \
            [t for t in bus if t.startswith(("Start", "Stop"))]
        # The data line held low through the first data byte: not 0xDE.
        a, b = next((a, b) for a, b, text in found if text == "Data byte 10: DE")
        wrong = named(trace.forced("sda", a, b, 0).decode(decoder, "eeprom24xx"))
        assert wrong != want, wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_ds1307_clock(dut):
    """A DS1307 real-time clock on the I2C controller: the seven time
    registers are set and read back. sigrok's DS1307 decoder, on its I2C
    decoder, must read the date and time out of the bytes on the bus."""
    await reset(dut)
    trace = i2c_trace(dut)
    memory, transfer, write_bytes, read_bytes = await i2c_session(dut, 0x68, 64)
    # Seconds, minutes, hours, weekday, date, month, year, in BCD.
    await transfer(write_bytes([0x00, 0x56, 0x34, 0x12, 0x04, 0x19, 0x11, 0x26]))
    await ClockCycles(dut.clk, 200)
    reports = await transfer(read_bytes(0x00, 7))
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert [rev8(r & 0xFF) for r in reports[3:]] == [0x56, 0x34, 0x12, 0x04, 0x19, 0x11, 0x26]
    if sigrok.available():
        times = [t for t in texts(trace.decode("i2c,ds1307", "ds1307")) if "date/time" in t]
        assert len(times) == 2 and all(
            t.endswith("date/time: Wednesday, 19.11.2026 12:34:56") for t in times), times


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_lm75_thermometer(dut):
    """An LM75 temperature sensor on the I2C controller: the two-byte read
    every driver does. sigrok's LM75 decoder must make 25.5 degrees of it."""
    await reset(dut)
    trace = i2c_trace(dut)
    memory, transfer, _, _ = await i2c_session(dut, 0x48, 8)
    memory.write_mem(0, bytes([0x19, 0x80]))  # 25.5 degrees: 9 bits, 0.5 each
    reports = await transfer([i2c_write_word(0x91, False)] + [i2c_read_word(k == 1) for k in range(2)])
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert [rev8(r & 0xFF) for r in reports[1:]] == [0x19, 0x80], reports
    if sigrok.available():
        found = trace.decode("i2c,lm75", "lm75")
        assert "Temperature: 25.5 °C" in texts(found), texts(found)
        # The top data bit held high: a negative temperature.
        a, b, _ = found[0]
        wrong = texts(trace.forced("sda", a, a + 60, 1).decode("i2c,lm75", "lm75"))
        assert "Temperature: 25.5 °C" not in wrong, wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_rtc8564_clock(dut):
    """An RTC-8564 real-time clock on the I2C controller: the seven time
    registers are set, then read back through a repeated START, as the
    part's data sheet shows a read. sigrok's RTC-8564 decoder, on its I2C
    decoder, must read the time out of the bytes both ways."""
    await reset(dut)
    trace = i2c_trace(dut)
    memory, transfer, write_bytes, read_bytes = await i2c_session(dut, 0x51, 16)
    # From register 2: seconds, minutes, hours, day, weekday, month, year, in BCD.
    await transfer(write_bytes([0x02, 0x56, 0x34, 0x12, 0x21, 0x06, 0x11, 0x26]))
    await ClockCycles(dut.clk, 200)
    reports = await transfer(read_bytes(0x02, 7))
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert [rev8(r & 0xFF) for r in reports[3:]] == [0x56, 0x34, 0x12, 0x21, 0x06, 0x11, 0x26]
    if sigrok.available():
        decoder = "i2c,rtc8564"
        fields = lambda found: [t for t in texts(found) if t.startswith(
            ("Second: ", "Minute: ", "Hour: ", "Day: ", "Weekday: ", "Month: ", "Year: "))]
        want = ["Second: 56", "Minute: 34", "Hour: 12", "Day: 21", "Weekday: 6", "Month: 11", "Year: 26"]
        found = trace.decode(decoder, "rtc8564")
        assert fields(found) == want + want, fields(found)  # written, then read
        # The data line held low through the minutes as they are read back.
        a, b = [(a, b) for a, b, text in found if text == "Minute: 34"][1]
        wrong = fields(trace.forced("sda", a, b, 0).decode(decoder, "rtc8564"))
        assert wrong != want + want, wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_tca6408a_expander(dut):
    """A TCA6408A port expander on the I2C controller: its configuration
    and output registers are written, and its inputs read through a
    repeated START. sigrok's TCA6408A decoder must name each register and
    its value."""
    await reset(dut)
    trace = i2c_trace(dut)
    memory, transfer, write_bytes, read_bytes = await i2c_session(dut, 0x20, 8)
    memory.write_mem(0, bytes([0x5A]))  # what the pins read
    await transfer(write_bytes([0x03, 0x0F]))  # configuration: four inputs, four outputs
    await ClockCycles(dut.clk, 200)
    await transfer(write_bytes([0x01, 0xA0]))  # the output port
    await ClockCycles(dut.clk, 200)
    reports = await transfer(read_bytes(0x00, 1))  # the input port
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert rev8(reports[3] & 0xFF) == 0x5A, reports
    assert memory.read_mem(1, 1) == bytes([0xA0]) and memory.read_mem(3, 1) == bytes([0x0F])
    if sigrok.available():
        decoder = "i2c,tca6408a"
        values = lambda found: [t for t in texts(found) if re.search(r": [0-9A-F]{2}$", t)]
        want = ["Configuration: 0F", "Outputs set: A0", "State of inputs: 5A"]
        found = trace.decode(decoder, "tca6408a")
        assert values(found) == want, texts(found)
        assert not any("Warning" in t for t in texts(found)), texts(found)
        # The data line held low through the output value: not A0.
        a, b = next((a, b) for a, b, text in found if text == "Outputs set: A0")
        wrong = values(trace.forced("sda", a, b, 0).decode(decoder, "tca6408a"))
        assert wrong != want, wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_mxc6225xu_accelerometer(dut):
    """An MXC6225XU accelerometer on the I2C controller: its X and Y
    readings, read through a repeated START from register 0. sigrok's
    decoder for the part must make the same two numbers of them."""
    await reset(dut)
    trace = i2c_trace(dut)
    memory, transfer, _, read_bytes = await i2c_session(dut, 0x15, 8)
    memory.write_mem(0, bytes([0x2A, 0x60]))  # X = 42, Y = 96
    reports = await transfer(read_bytes(0x00, 2))
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert [rev8(r & 0xFF) for r in reports[3:]] == [0x2A, 0x60], reports
    if sigrok.available():
        decoder = "i2c,mxc6225xu"
        axes = lambda found: [t for t in texts(found) if t.startswith(("XOUT", "YOUT"))]
        found = trace.decode(decoder, "mxc6225xu")
        assert axes(found) == ["XOUT: 42", "YOUT: 96"], texts(found)
        # The data line held low through the X reading: not 42.
        a, b = next((a, b) for a, b, text in found if text == "XOUT: 42")
        wrong = axes(trace.forced("sda", a, b, 0).decode(decoder, "mxc6225xu"))
        assert "XOUT: 42" not in wrong, wrong


def edid_block():
    """A 128-byte EDID 1.3 block for a made-up 1024x768 monitor, with its
    checksum."""
    block = [0x00, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x00]
    letters = [ord(c) - 64 for c in "PEM"]  # the maker's three letters, five bits each
    maker = (letters[0] << 10) | (letters[1] << 5) | letters[2]
    block += [maker >> 8, maker & 0xFF, 0x34, 0x12, 0x78, 0x56, 0x34, 0x12]  # product, serial
    block += [47, 36, 1, 3]  # week 47 of 2026; EDID 1.3
    block += [0x80, 32, 24, 120, 0x0A]  # digital; 32 x 24 cm; gamma 2.2
    block += [0xEE, 0x91, 0xA3, 0x54, 0x4C, 0x99, 0x26, 0x0F, 0x50, 0x54]  # chromaticity
    block += [0x00, 0x08, 0x00]  # established timings: 1024x768 at 60 Hz
    block += [0x01, 0x01] * 8  # no standard timings
    # 1024x768 at 60 Hz, 65 MHz pixel clock.
    block += [0x64, 0x19, 0x00, 0x40, 0x41, 0x00, 0x26, 0x30, 0x18, 0x88,
              0x36, 0x00, 0x40, 0xF0, 0x10, 0x00, 0x00, 0x18]
    name = b"PROTO-EMU\n   "
    block += [0, 0, 0, 0xFC, 0] + list(name[:13])
    block += [0, 0, 0, 0xFD, 0, 50, 75, 30, 80, 8, 0, 0x0A, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20]
    block += [0, 0, 0, 0x10, 0] + [0] * 13
    block += [0]  # no extension blocks
    assert len(block) == 127, len(block)
    return block + [(-sum(block)) & 0xFF]


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_edid(dut):
    """A monitor's EDID read over DDC, which is I2C at address 0x50: the
    pointer set to 0, a repeated START, then all 128 bytes. sigrok's EDID
    decoder must find the header, the maker's letters and a checksum that
    adds up."""
    await reset(dut)
    trace = i2c_trace(dut)
    memory, transfer, _, read_bytes = await i2c_session(dut, 0x50, 256)
    block = edid_block()
    memory.write_mem(0, bytes(block))
    reports = await transfer(read_bytes(0x00, 128))
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert [rev8(r & 0xFF) for r in reports[3:]] == block, "the block as read"
    if sigrok.available():
        decoder = "i2c,edid"
        found = trace.decode(decoder, "edid")
        said = texts(found)
        assert any(t.startswith("Checksum: ") and t.endswith("(OK)") for t in said), said[-12:]
        assert any("PEM" in t for t in said), [t for t in said if "anufactur" in t or "endor" in t]
        # The data line held low through the last byte, the checksum.
        a, b = next((a, b) for a, b, text in found if text.startswith("Checksum: "))
        wrong = texts(trace.forced("sda", a, b, 0).decode(decoder, "edid"))
        assert not any(t.startswith("Checksum: ") and t.endswith("(OK)") for t in wrong), wrong[-6:]


def atsha_crc(data):
    """The ATSHA204A's CRC-16 as its data sheet gives it: polynomial 0x8005,
    each byte taken from its low bit, sent low byte first. The wake token
    04 11 checks to 33 43."""
    crc = 0
    for byte in data:
        for k in range(8):
            top = crc >> 15
            crc = (crc << 1) & 0xFFFF
            if (byte >> k) & 1 != top:
                crc ^= 0x8005
    return [crc & 0xFF, crc >> 8]


class Atsha204a(I2cDevice):
    """An ATSHA204A's I/O, written from its data sheet. Asleep it answers no
    address. SDA held low for 60 us or more wakes it, and 2.5 ms later it
    answers at 0x64 with the wake token (count 4, status 0x11, CRC). After
    word address 0x03 it takes a command packet, checks its count and CRC,
    and leaves the answer (count, data, CRC) for the next read; a packet
    that fails is answered with status 0xFF. Word address 0x01 puts it to
    sleep. Of the commands only Read of four configuration bytes is here."""

    def __init__(self, config, **pins):
        self.config, self.awake, self.packet, self.answer, self.at = list(config), False, [], [], 0
        super().__init__(**pins)
        cocotb.start_soon(self._wake())

    @property
    def addr(self):
        return 0x64 if self.awake else None

    def reply(self, data):
        self.answer, self.at = [len(data) + 3] + data + atsha_crc([len(data) + 3] + data), 0

    async def _wake(self):
        while True:
            await FallingEdge(self.sda)
            fell = get_sim_time("us")
            await RisingEdge(self.sda)
            if not self.awake and get_sim_time("us") - fell >= 60:  # tWLO
                await Timer(2500, "us")  # tWHI
                self.awake = True
                self.reply([0x11])

    def handle_start(self):
        self.packet = []

    async def handle_write(self, data):
        self.packet.append(data)

    def handle_stop(self):
        packet, self.packet = self.packet, []
        if not packet:
            return
        if packet[0] in (0x01, 0x02):  # sleep, idle
            self.awake = False
        elif packet[0] == 0x00:  # reset: read the answer from its start
            self.at = 0
        elif packet[0] == 0x03:  # command
            body = packet[1:]
            if len(body) < 7 or body[0] != len(body) or atsha_crc(body[:-2]) != body[-2:]:
                self.reply([0xFF])
            elif body[1] == 0x02 and body[2] == 0x00:  # Read, configuration zone, 4 bytes
                word = body[3] | (body[4] << 8)
                self.reply(self.config[4 * word:4 * word + 4])
            else:
                self.reply([0x03])  # parse error

    async def handle_read(self):
        data = self.answer[self.at] if self.at < len(self.answer) else 0xFF
        self.at += 1
        return data


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_atsha204a_crypto(dut):
    """A Microchip ATSHA204A crypto authentication chip on the I2C
    controller, its I/O written from the data sheet. The driver wakes it
    (address 0 sent at 98 kHz holds SDA low for 87 us), reads the wake
    token, sends a Read command for the first configuration word with its
    CRC, reads the answer, the first four bytes of the serial number, and
    puts the chip to sleep. sigrok's ATSHA204A decoder, on its I2C decoder,
    must name every field of the command and of the answer."""
    await reset(dut)
    trace = i2c_trace(dut)
    config = [0x01, 0x23, 0x9A, 0x4C]  # SN[0:3]; every part's serial number begins 01 23
    chip, transfer, write_bytes, _ = await i2c_session(
        dut, 0x64, device=lambda **pins: Atsha204a(config, **pins))
    read = lambda n: [i2c_write_word(0xC9, False)] + [i2c_read_word(k == n - 1) for k in range(n)]
    await write(dut, CLKDIV, 17)  # the wake: 98 kHz, so the zeros last past tWLO
    wake = await transfer([i2c_write_word(0x00, True)])
    await ClockCycles(dut.clk, 200)
    await write(dut, CLKDIV, 3)
    await Timer(2500, "us")  # tWHI
    token = await transfer(read(4))
    await ClockCycles(dut.clk, 200)
    command = [0x07, 0x02, 0x00, 0x00, 0x00]  # count, Read, 4 bytes of the configuration zone, word 0
    await transfer(write_bytes([0x03] + command + atsha_crc(command)))
    await ClockCycles(dut.clk, 200)
    answer = await transfer(read(7))
    await ClockCycles(dut.clk, 200)
    await transfer(write_bytes([0x01]))  # sleep
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    got = lambda reports: [rev8(r & 0xFF) for r in reports[1:]]
    assert rev8(wake[0] & 0xFF) == 0x00 and wake[0] & 0x100, wake  # nobody answers address 0
    assert got(token) == [0x04, 0x11, 0x33, 0x43], token
    assert got(answer) == [0x07] + config + atsha_crc([0x07] + config), answer
    assert not chip.awake
    if sigrok.available():
        decoder = "i2c,atsha204a"
        want = ["Count: 4",
                "Word addr: COMMAND", "Count: 7", "Opcode: Read",
                "Zone: CONFIG, Length: 4 bytes", "Address: 00 00", "CRC: 1E 2D",
                "Count: 7", "Data: 01 23 9a 4c", "CRC: C5 74",
                "Word addr: SLEEP"]
        found = trace.decode(decoder, "atsha204a")
        assert texts(found) == want, texts(found)
        # The data line held low through the command's count: 0, not 7.
        a, b = next((a, b) for a, b, text in found if text == "Count: 7")
        wrong = texts(trace.forced("sda", a, b, 0).decode(decoder, "atsha204a"))
        assert wrong != want and any(t.startswith("Warning: Invalid frame length") for t in wrong), wrong


class Pca9571(I2cDevice):
    """A PCA9571's one register, written from its data sheet: it answers at
    0x25 only, every byte written sets the eight outputs, and a read
    returns them. Outputs high at power-on."""

    def __init__(self, **pins):
        self.addr, self.port = 0x25, 0xFF
        super().__init__(**pins)

    async def handle_write(self, data):
        self.port = data

    async def handle_read(self):
        return self.port


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_pca9571_expander(dut):
    """An NXP PCA9571 8-bit output expander on the I2C controller, written
    from its data sheet: the driver sets the outputs, then reads them back
    to check them. sigrok's PCA9571 decoder must name the value set and the
    value read, and find them the same."""
    await reset(dut)
    trace = i2c_trace(dut)
    chip, transfer, write_bytes, _ = await i2c_session(dut, 0x25, device=Pca9571)
    await transfer(write_bytes([0x3C]))
    await ClockCycles(dut.clk, 200)
    reports = await transfer([i2c_write_word(0x4B, False), i2c_read_word(True)])
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert chip.port == 0x3C
    assert rev8(reports[1] & 0xFF) == 0x3C, reports
    if sigrok.available():
        decoder = "i2c,pca9571"
        want = ["Outputs set: 3C", "Outputs read: 3C"]
        found = trace.decode(decoder, "pca9571")
        assert texts(found) == want, texts(found)
        # The data line held low through the value set: the read no longer matches it.
        a, b = next((a, b) for a, b, text in found if text == "Outputs set: 3C")
        wrong = texts(trace.forced("sda", a, b, 0).decode(decoder, "pca9571"))
        assert wrong != want and any(t.startswith("Warning: read value") for t in wrong), wrong


def i2c_bit(trace, at, k):
    """The samples over which SDA carries bit k (0 the first, MSB) of the
    byte whose first bit SCL clocks in at sample [at]: from the fall of SCL
    before that bit's rising edge to the fall after it. Holding SDA there
    changes that one bit and makes no START or STOP."""
    scl = trace.level("scl")
    rise = [t for t, v in scl if v == 1 and t >= at][k]
    before = max(t for t, v in scl if v == 0 and t < rise)
    after = min(t for t, v in scl if v == 0 and t > rise)
    return before + 1, after


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_xfp_module(dut):
    """An XFP optical module's management interface on the I2C controller:
    at address 0x50 (0xA0 on the wire), as INF-8077i lays it out, the host
    reads from byte 0 the module identifier and the alarm and warning
    thresholds that follow it, through a repeated START, as a host does on
    finding a module. sigrok's XFP decoder, on its I2C decoder, must name
    the module and read each threshold in degrees and milliwatts;
    cocotbext-i2c's memory holds the module's lower memory."""
    await reset(dut)
    trace = i2c_trace(dut)
    memory, transfer, _, read_bytes = await i2c_session(dut, 0x50, 256)
    lower = [0x06, 0x00]  # identifier XFP; signal conditioner control
    word = lambda v: [(v >> 8) & 0xFF, v & 0xFF]
    lower += word(75 * 256) + word(-10 * 256) + word(70 * 256) + word(-5 * 256)  # 1/256 degree
    lower += [0] * 8  # reserved
    lower += [0] * 8  # bias current thresholds, not set
    lower += word(20000) + word(1000) + [0] * 4  # TX power alarms, 0.1 uW each
    lower += [0] * 24  # RX power and AUX thresholds, not set
    assert len(lower) == 58
    memory.write_mem(0, bytes(lower))
    reports = await transfer(read_bytes(0x00, len(lower)))
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert [rev8(r & 0xFF) for r in reports[3:]] == lower, reports
    if sigrok.available():
        decoder = "i2c,xfp"
        want = ["Module identifier: XFP", "Temp high alarm: 75.0 C", "Temp low alarm: -10.0 C",
                "Temp high warning: 70.0 C", "Temp low warning: -5.0 C",
                "TX power high alarm: 2.00 mW", "TX power low alarm: 0.10 mW"]
        found = trace.decode(decoder, "xfp=fieldnames-and-values")
        assert texts(found) == want, texts(found)
        # The identifier's last bit held high as it is read: 0x07, an XFF.
        a, b = i2c_bit(trace, found[0][0], 7)
        wrong = texts(trace.forced("sda", a, b, 1).decode(decoder, "xfp=fieldnames-and-values"))
        assert wrong == ["Module identifier: XFF"] + want[1:], wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_hdcp(dut):
    """HDCP 1.4 authentication as a source starts it over the HDMI DDC, which
    is I2C with the sink's HDCP port at 0x3A (0x74 on the wire): read Bcaps,
    write An and then Aksv, read Bksv, read Ri'. Each read sets the offset
    and turns round with a repeated START. The sink is cocotbext-i2c's
    memory holding a fixed Bksv, Bcaps and Ri'; no cipher runs, only the
    register traffic. sigrok's HDCP decoder, on its I2C decoder, must name
    each step."""
    await reset(dut)
    trace = i2c_trace(dut)
    memory, transfer, write_bytes, read_bytes = await i2c_session(dut, 0x3A, 256)
    bksv = [0x51, 0x1E, 0xF2, 0x1A, 0xCD]  # a KSV has twenty ones and twenty zeros
    aksv = [0x14, 0xF7, 0x61, 0x03, 0xB7]
    an = [0x34, 0x27, 0x1C, 0x13, 0x0A, 0x22, 0x13, 0x80]
    ri = [0x3E, 0x51]
    assert sum(bin(b).count("1") for b in bksv) == sum(bin(b).count("1") for b in aksv) == 20
    memory.write_mem(0x00, bytes(bksv))
    memory.write_mem(0x08, bytes(ri))
    memory.write_mem(0x40, bytes([0x80]))  # Bcaps: HDMI capable, not a repeater
    bcaps = await transfer(read_bytes(0x40, 1))
    await ClockCycles(dut.clk, 200)
    await transfer(write_bytes([0x18] + an))
    await ClockCycles(dut.clk, 200)
    await transfer(write_bytes([0x10] + aksv))
    await ClockCycles(dut.clk, 200)
    got_bksv = await transfer(read_bytes(0x00, 5))
    await ClockCycles(dut.clk, 200)
    got_ri = await transfer(read_bytes(0x08, 2))
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert rev8(bcaps[3] & 0xFF) == 0x80, bcaps
    assert [rev8(r & 0xFF) for r in got_bksv[3:]] == bksv, got_bksv
    assert [rev8(r & 0xFF) for r in got_ri[3:]] == ri, got_ri
    assert memory.read_mem(0x18, 8) == bytes(an) and memory.read_mem(0x10, 5) == bytes(aksv)
    if sigrok.available():
        decoder = "i2c,hdcp"
        want = ["1.4 Bcaps", "1.4 An - Session random number", "1.4 Aksv - Transmitter KSV",
                "1.4 Bksv - Receiver KSV", "1.4 Ri' - Link Verification"]
        found = trace.decode(decoder, "hdcp")
        assert texts(found) == want, texts(found)
        # In the last session the offset's bit 3 held low: 0x00, not 0x08,
        # so the sink is asked for Bksv again instead of Ri'.
        at = [a for a, _, text in trace.decode("i2c") if text == "Data write: 08"][-1]
        a, b = i2c_bit(trace, at, 4)
        wrong = texts(trace.forced("sda", a, b, 0).decode(decoder, "hdcp"))
        assert wrong == want[:-1] + ["1.4 Bksv - Receiver KSV"], wrong


class AnyOf(frozenset):
    """Equal to each of its members: a device model's address when the
    part answers more than one (cocotbext-i2c compares with ==)."""

    def __eq__(self, other):
        return other in set(self)

    __hash__ = frozenset.__hash__


class Ltc2607(I2cDevice):
    """An LTC2607 dual 16-bit DAC's I2C side, written from its data sheet.
    It only receives: it answers its own address and the global address
    0x73, and takes three bytes, a command and DAC address (C3-C0, A3-A0)
    and the code, most significant byte first. Commands: 0 writes input
    register n, 1 updates DAC register n from it and powers it up, 3 does
    both, 4 powers n down, 15 does nothing. n is 0 for DAC A, 1 for B, 15
    for both. At power-on both DACs are at zero scale."""

    def __init__(self, address, **pins):
        self.addr = AnyOf({address, 0x73})
        self.input, self.dac, self.powered, self.word = [0, 0], [0, 0], [False, False], []
        super().__init__(**pins)

    def handle_start(self):
        self.word = []

    async def handle_write(self, data):
        self.word.append(data)
        if len(self.word) != 3:
            return
        command, n, code = self.word[0] >> 4, self.word[0] & 15, (self.word[1] << 8) | self.word[2]
        for k in ([0, 1] if n == 15 else [n] if n < 2 else []):
            if command in (0, 3):
                self.input[k] = code
            if command in (1, 3):
                self.dac[k], self.powered[k] = self.input[k], True
            if command == 4:
                self.powered[k] = False


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_ltc2607_dac(dut):
    """A Linear Technology LTC2607 dual 16-bit DAC on the I2C controller,
    written from its data sheet, with its address pins set GND, VCC, GND
    (0x22). As Linear's own driver does, the host writes and updates DAC A
    in one command, writes DAC B's input register alone (its output must
    not move), then sends Update to both DACs at the global address, as a
    board with several of the parts does to change their outputs at once.
    sigrok's LTC26x7 decoder, on its I2C decoder, must name the address
    pins, each command and DAC, and the voltage of each code."""
    await reset(dut)
    trace = i2c_trace(dut)
    chip, transfer, write_bytes, _ = await i2c_session(
        dut, 0x22, device=lambda **pins: Ltc2607(0x22, **pins))
    reports = await transfer(write_bytes([0x30, 0xC0, 0x00]))  # write and update DAC A
    assert chip.dac == [0xC000, 0] and chip.powered == [True, False]
    await ClockCycles(dut.clk, 200)
    reports += await transfer(write_bytes([0x01, 0x40, 0x00]))  # DAC B's input register
    assert chip.input[1] == 0x4000 and chip.dac == [0xC000, 0]
    await ClockCycles(dut.clk, 200)
    # Update, both DACs; the data bytes are sent and not used.
    reports += await transfer([i2c_write_word(0x73 << 1, False)] + [
        i2c_write_word(b, k == 2) for k, b in enumerate([0x1F, 0x00, 0x00])])
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert chip.dac == [0xC000, 0x4000] and chip.powered == [True, True]
    assert len(reports) == 12 and not any(r & 0x100 for r in reports), reports  # every byte acknowledged
    if sigrok.extra_available():
        decoder = "i2c,ltc26x7:vref=4.096"
        # The decoder reads the Update's unused data as a code for both DACs.
        want = ["CA2=GND CA1=VCC CA0=GND", "Write and Power Up DAC", "DAC A", "3.072047V",
                "CA2=GND CA1=VCC CA0=GND", "Write Input Register", "DAC B", "1.024016V",
                "Global address", "Update DAC", "All DACs", "0.000000V", "0.000000V"]
        found = trace.decode(decoder, "ltc26x7", extra=True)
        assert texts(found) == want, texts(found)
        # The first command's bit 5 held low: 0x10, Update, not Write and Update.
        at = next(a for a, _, text in found if text == "Write and Power Up DAC")
        a, b = i2c_bit(trace, at, 2)
        wrong = texts(trace.forced("sda", a, b, 0).decode(decoder, "ltc26x7", extra=True))
        assert wrong == want[:1] + ["Update DAC"] + want[2:], wrong


class Mcp23017(I2cDevice):
    """A Microchip MCP23017 16-bit port expander, written from its data
    sheet, in its power-on register map (IOCON.BANK = 0, A and B registers
    paired, 0x00 to 0x15). The register pointer is the first byte written
    and moves on after every byte, wrapping after 0x15 (IOCON.SEQOP = 0).
    A write to GPIO sets OLAT; INTF and INTCAP cannot be written. GPIO
    reads an output pin's latch, and an input pin's level, inverted where
    IPOL says: [pressed] are the pins a switch pulls low, and every other
    input reads its pull-up if GPPU turns it on, else low. IODIR is all
    inputs at power-on."""

    NAMES = ["IODIR", "IPOL", "GPINTEN", "DEFVAL", "INTCON", "IOCON", "GPPU", "INTF", "INTCAP",
             "GPIO", "OLAT"]

    def __init__(self, address, pressed, **pins):
        self.addr, self.pressed = address, pressed
        self.regs = [0] * 22
        self.regs[0] = self.regs[1] = 0xFF  # IODIRA, IODIRB
        self.pointer, self.first = 0, False
        super().__init__(**pins)

    def reg(self, name, port):
        return self.regs[2 * self.NAMES.index(name) + port]

    def pins(self, port):
        """The levels on port A (0) or B (1)."""
        inputs = (self.reg("GPPU", port) & ~self.pressed[port]) & 0xFF
        iodir = self.reg("IODIR", port)
        return (self.reg("OLAT", port) & ~iodir) | (inputs & iodir)

    def handle_start(self):
        self.first = True

    async def handle_write(self, data):
        if self.first:
            self.pointer, self.first = data, False
            return
        name, port = self.NAMES[self.pointer // 2], self.pointer % 2
        assert name != "IOCON" or not data & 0x80, "BANK = 1 is not modelled"
        if name == "GPIO":
            self.regs[self.pointer + 2] = data  # OLAT
        elif name not in ("INTF", "INTCAP"):
            self.regs[self.pointer] = data
        if name == "IOCON":
            self.regs[self.pointer ^ 1] = data  # one register at two addresses
        self.pointer = (self.pointer + 1) % 22

    async def handle_read(self):
        name, port = self.NAMES[self.pointer // 2], self.pointer % 2
        if name == "GPIO":
            data = self.pins(port) ^ (self.reg("IPOL", port) & self.reg("IODIR", port))
        else:
            data = self.regs[self.pointer]
        self.pointer = (self.pointer + 1) % 22
        return data


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_mcp23017_expander(dut):
    """A Microchip MCP23017 16-bit port expander on the I2C controller,
    written from its data sheet, at 0x20, as a driver sets it up: port A
    made outputs and port B inputs in one write (the register pointer moves
    on by itself), port B's pull-ups on, a value written to port A, then
    both ports read from GPIOA through a repeated START, with switches
    pulling four of port B's pins low. sigrok's MCP230XX decoder must name
    each register written and read, and its value."""
    await reset(dut)
    trace = i2c_trace(dut)
    chip, transfer, write_bytes, read_bytes = await i2c_session(
        dut, 0x20, device=lambda **pins: Mcp23017(0x20, [0x00, 0x3C], **pins))
    await transfer(write_bytes([0x00, 0x00, 0xFF]))  # IODIRA, IODIRB
    await ClockCycles(dut.clk, 200)
    await transfer(write_bytes([0x0D, 0xFF]))  # GPPUB
    await ClockCycles(dut.clk, 200)
    await transfer(write_bytes([0x12, 0x5A]))  # GPIOA
    await ClockCycles(dut.clk, 200)
    reports = await transfer(read_bytes(0x12, 2))  # GPIOA, GPIOB
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert chip.pins(0) == 0x5A and chip.reg("OLAT", 0) == 0x5A
    assert [rev8(r & 0xFF) for r in reports[3:]] == [0x5A, 0xC3], reports
    if sigrok.extra_available():
        decoder = "i2c,mcp230xx"
        want = ["Write IODIRA: 00", "Write IODIRB: FF", "Write GPPUB: FF", "Write GPIOA: 5A",
                "Read GPIOA: 5A", "Read GPIOB: C3"]
        found = trace.decode(decoder, "mcp230xx", extra=True)
        assert texts(found) == want, texts(found)
        # The pointer of the port A write with its bit 1 held low: 0x10, INTCAPA.
        at = [a for a, _, text in trace.decode("i2c") if text == "Data write: 12"][0]
        a, b = i2c_bit(trace, at, 6)
        wrong = texts(trace.forced("sda", a, b, 0).decode(decoder, "mcp230xx", extra=True))
        assert wrong == want[:3] + ["Write INTCAPA: 5A"] + want[4:], wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_spi_flash_commands(dut):
    """A SPI NOR flash on the SPI controller, driven by the board driver:
    release from power-down, then a read. sigrok's flash decoder, on its
    SPI decoder, must name the commands, the address and the data."""
    await reset(dut)
    address, data = 0x000100, [0x12, 0x34, 0x56]
    for k, b in enumerate(data):
        dut.flash.memory[address + k].value = b
    dut.dev_mode.value = 2
    trace = sigrok.Trace(dut, {"sck": lambda: int(dut.uio_out.value) & 1,
                               "mosi": lambda: (int(dut.uio_out.value) >> 1) & 1,
                               "miso": lambda: 0 if str(dut.flash_io1.value) == "0" else 1,
                               "cs": lambda: (int(dut.uio_out.value) >> 3) & 1})
    chip = pe.Chip(sim_port(dut))

    @bridge
    def read_flash():
        spi = pe.SpiController(chip, firmware("spi_fast"))
        spi.transfer([0xAB])
        return spi.transfer([0x03, 0x00, 0x01, 0x00, 0, 0, 0])[4:]

    assert await read_flash() == data
    await ClockCycles(dut.clk, 200)
    trace.stop()
    if sigrok.available():
        decoder = "spi:clk=sck:mosi=mosi:miso=miso:cs=cs,spiflash"
        found = trace.decode(decoder, "spiflash")
        got = texts(found)
        assert "Command: Release from deep powerdown / Read electronic ID (RDP/RES)" in got, got
        assert "Read data (addr 0x000100, 3 bytes): 12 34 56" in got, got
        # The data-out line held high through the middle address byte.
        a, b = next((a, b) for a, b, text in found if text == "Address bits 15..8: 0x01")
        wrong = texts(trace.forced("mosi", a - 20, b, 1).decode(decoder, "spiflash"))
        assert "Read data (addr 0x000100, 3 bytes): 12 34 56" not in wrong, wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_ws2801_leds(dut):
    """WS2801 LED pixels on the SPI controller: three bytes a pixel. sigrok's
    decoder for SPI LED strips must read the two colours."""
    await reset(dut)
    dut.dev_mode.value = 0
    trace = pin_trace(dut, sck=0, mosi=1, cs=3)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def light():
        pe.SpiController(chip, firmware("spi_fast")).transfer([0xFF, 0x80, 0x00, 0x00, 0x40, 0xFF])

    await light()
    await ClockCycles(dut.clk, 600)
    trace.stop()
    if sigrok.available():
        decoder = "spi:clk=sck:mosi=mosi:cs=cs,rgb_led_spi"
        found = trace.decode(decoder, "rgb_led_spi")
        assert texts(found) == ["#ff8000", "#0040ff"], texts(found)
        a, b, _ = found[1]
        wrong = texts(trace.forced("mosi", a - 20, a + 200, 1).decode(decoder, "rgb_led_spi"))
        assert wrong[0] == "#ff8000" and wrong[1] != "#0040ff", wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_modbus_rtu(dut):
    """A Modbus RTU request on the UART transmitter: the example in the
    Modbus specification (read three holding registers from 0x006B of
    server 17), whose bytes and CRC are copied from there. sigrok's Modbus
    decoder, on its UART decoder, must read the request and pass the CRC."""
    await reset(dut)
    dut.dev_mode.value = 0
    trace = pin_trace(dut, tx=0)
    chip = pe.Chip(sim_port(dut))
    frame = more.modbus_frame(0x11, 0x03, [0x00, 0x6B, 0x00, 0x03])
    assert frame == bytes([0x11, 0x03, 0x00, 0x6B, 0x00, 0x03, 0x76, 0x87]), frame.hex()

    @bridge
    def send():
        pe.UartTx(chip, firmware("uart_tx"), baud=115_200).write(frame)  # 114,943 baud

    await send()
    await ClockCycles(dut.clk, 8000)  # the silence that ends a frame
    trace.stop()
    if sigrok.available():
        decoder = "uart:tx=tx:baudrate=114943,modbus"
        want = ["Slave ID: 17", "Function 3: Read Holding Registers",
                "Start at address 0x6B / 30108", "Read 3 units of data", "CRC correct"]
        found = trace.decode(decoder, "modbus")
        assert texts(found) == want, texts(found)
        # One data bit of the register count held high: the CRC no longer fits.
        a = found[3][0]
        wrong = texts(trace.forced("tx", a + 2 * 87, a + 3 * 87, 1).decode(decoder, "modbus"))
        assert "CRC correct" not in wrong, wrong


def uart_bytes(trace, line, baud):
    """Where each byte on a UART line starts, as [(first data bit's sample,
    byte)], read by sigrok's UART decoder: to aim a forced bit at one."""
    found = trace.decode(f"uart:rx={line}:baudrate={baud}", "uart=rx-data")
    return [(a, int(text, 16)) for a, _, text in found]


async def uart_device_session(dut, divisor):
    """The chip as one end of a serial link: the UART transmitter on P0 and
    the receiver on P1 (uart_duplex.hex, one per thread, as in
    test_thirdparty_uart), wired to cocotbext-uart's sink and source for the
    device on the other end. Returns the sink, the source, and a trace of
    both lines named as the chip sees them, tx and rx."""
    dut.dev_mode.value = 3
    baud = 10_000_000 // divisor
    sink = UartSink(dut.uart_tx, baud=baud, bits=8)
    source = UartSource(dut.uart_rx, baud=baud, bits=8)
    trace = sigrok.Trace(dut, {
        "tx": lambda: (int(dut.uio_out.value) & 1) if int(dut.uio_oe.value) & 1 else 1,
        "rx": lambda: int(dut.uart_rx.value)})
    await load(dut, firmware("uart_duplex"))
    await write(dut, OUT_CFG, 0x10)
    await write(dut, SET_CFG, 0x10)
    await write(dut, START + BANK1, UART_RX_ORIGIN)
    await write(dut, IN_BASE + BANK1, 1)
    await write(dut, 0x45 + BANK1, 9)
    await write(dut, TIMEOUT + BANK1, 0)
    await write(dut, TIMEOUT_VECTOR + BANK1, UART_RX_ORIGIN + 13)
    await write(dut, PIN_MODES, 0b00_01)
    await write(dut, CTRL, 0b11)
    for v in [divisor - 4, divisor // 2 - 1]:
        await push(dut, v, bank=BANK1)
    await push(dut, divisor - 4)
    return sink, source, trace


async def uart_exchange(dut, command, reply_length):
    """The host's side of one exchange: send [command] on the chip's
    transmitter, then take [reply_length] bytes from its receiver, each
    with its stop bit seen."""
    for b in command:
        await push(dut, b)
    words = [await pop(dut, bank=BANK1) for _ in range(reply_length)]
    assert all(w & 0x100 for w in words), f"stop bits: {[hex(w) for w in words]}"
    return bytes(w & 0xFF for w in words)


async def sink_read_until(sink, end):
    got = bytearray()
    while not got.endswith(end):
        got += await sink.read(1)
    return bytes(got)


async def pan1321_module(sink, source):
    """A Panasonic PAN1321 Bluetooth module's serial side, as its AT
    command set has it: "ROK" once it has started, then "OK" for each
    command line the host sends. Every line ends in CR LF."""
    await source.write(b"ROK\r\n")
    while True:
        line = await sink_read_until(sink, b"\r\n")
        assert line.startswith(b"AT+J"), line
        await source.write(b"OK\r\n")


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_pan1321_bluetooth(dut):
    """A Panasonic PAN1321 Bluetooth module on the UART, both directions,
    at 114,943 baud (115,200 within 0.3%). The host waits for the module's
    "ROK", then sets it up as a driver does after reset: security first
    (fixed PIN 1234), then the name it advertises, then auto-accept of
    connections, reading the module's "OK" after each. The module is
    scripted from its AT command set. sigrok's PAN1321 decoder, on its
    UART decoder with the host's line as TX and the module's as RX, must
    read every command and every reply."""
    await reset(dut)
    sink, source, trace = await uart_device_session(dut, 87)
    module = cocotb.start_soon(pan1321_module(sink, source))
    replies = [await uart_exchange(dut, b"", 5)]
    for command in [b"AT+JSEC=1,1,2,04,1234\r\n", b"AT+JSLN=04,PE01\r\n", b"AT+JAAC=1\r\n"]:
        replies.append(await uart_exchange(dut, command, 4))
    assert replies == [b"ROK\r\n"] + [b"OK\r\n"] * 3, replies
    await ClockCycles(dut.clk, 1000)
    module.cancel()
    trace.stop()
    if sigrok.available():
        decoder = "uart:tx=tx:rx=rx:baudrate=114943,pan1321"
        want = ["Device initialized correctly",
                'Host set the Bluetooth PIN to "1234"', "Device acknowledged last command",
                'Host set the Bluetooth name to "PE01"', "Device acknowledged last command",
                "Auto-accept new connections", "Device acknowledged last command"]
        found = trace.decode(decoder, "pan1321=text-verbose")
        assert texts(found) == want, texts(found)
        # The lowest bit of the first reply's "O" held low: the module said
        # "NK", which is no reply the decoder knows.
        a = [s for s, b in uart_bytes(trace, "rx", 114943)][5]
        wrong = texts(trace.forced("rx", a, a + 87, 0).decode(decoder, "pan1321=text-verbose"))
        assert wrong[2] == "Device sent an unknown reply: NK" and wrong[4:] == want[4:], wrong


def ufcs_crc8(data):
    """UFCS's CRC-8 as DSView's decoder checks it: x^8 + x^5 + x^3 + 1,
    from 0, most significant bit first."""
    crc = 0
    for b in data:
        crc ^= b
        for _ in range(8):
            crc = ((crc << 1) ^ 0x29) & 0xFF if crc & 0x80 else (crc << 1) & 0xFF
    return crc


def ufcs_packet(message_id, command, data=None):
    """A UFCS message from a sink, its fields where DSView's decoder of
    T/TAF 083-2021 reads them: the start byte 0xAA, a 2-byte header (the
    role 2, a sink, the message ID, the protocol revision, the type: 0
    control, 1 data), the command, for a data message its length and data,
    and the CRC of the bytes after the start."""
    header = (2 << 13) | (message_id << 9) | (2 << 3) | (0 if data is None else 1)
    body = [header >> 8, header & 0xFF, command] + ([] if data is None else [len(data)] + data)
    return [0xAA] + body + [ufcs_crc8(body)]


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_ufcs(dut):
    """A phone negotiating fast charging with UFCS (T/TAF 083-2021), the
    phone's side as a UART sends it at 114,943 baud (115,200 within 0.3%):
    it asks for the charger's output capabilities, requests output 1 at
    9 V and 2 A, and reports its own state, 9 V, 1.98 A, the battery at
    31 C and the port at 35 C. DreamSourceLab's UFCS decoder, on sigrok's
    UART decoder, must read each message and find every CRC right."""
    await reset(dut)
    trace = pin_trace(dut, tx=0)
    chip = pe.Chip(sim_port(dut))
    word = lambda v: [(v >> (8 * k)) & 0xFF for k in range(7, -1, -1)]
    request = word((1 << 60) | (900 << 16) | 200)  # output 1; 10 mV and 10 mA units
    state = word(((31 + 50) << 40) | ((35 + 50) << 32) | (900 << 16) | 198)  # temperatures + 50
    sent = ufcs_packet(0, 0x06) + ufcs_packet(1, 0x02, request) + ufcs_packet(2, 0x04, state)
    assert 0xAA not in sent[1:5] + sent[6:19] + sent[20:]  # 0xAA starts a message

    @bridge
    def send():
        pe.UartTx(chip, firmware("uart_tx"), baud=115_200).write(sent)

    await send()
    await ClockCycles(dut.clk, (FIFO_DEPTH + 2) * 870)
    trace.stop()
    if sigrok.extra_available():
        on_wire = uart_bytes(trace, "tx", 114943)
        assert [b for _, b in on_wire] == sent, on_wire
        decoder = "uart:rx=tx:baudrate=114943,ufcs"
        want = ["SOP:0xaa", "HEAD:4010", "(r2) SNK[0]: GET OUTPUT CAP", "CMD:06",
                f"CRC:{sent[4]:02x}",
                "SOP:0xaa", "HEAD:4211", "(r2) SNK[1]: REQUEST", "CMD:02", "LEN:08",
                "H:10000000038400c8", "(PDO #1) 9V 2A", f"CRC:{sent[18]:02x}",
                "SOP:0xaa", "HEAD:4411", "(r2) SNK[2]: SINK INFO", "CMD:04", "LEN:08",
                "H:5155038400c6",
                "(SNK info: 9V 1.98A ,battery temp 31C ,usb port temp 35C)",
                f"CRC:{sent[-1]:02x}"]
        found = texts(trace.decode(decoder, "ufcs", extra=True))
        assert found == want, found
        # The lowest bit of the requested voltage's low byte held high: 9.01 V,
        # and the CRC no longer matches.
        a = on_wire[sent.index(0x84)][0]
        wrong = texts(trace.forced("tx", a, a + 87, 1).decode(decoder, "ufcs", extra=True))
        assert "(PDO #1) 9.01V 2A" in wrong and any(t.startswith("Bad CRC") for t in wrong), wrong


async def amulet_display(sink, source):
    """An Amulet LCD controller's serial side, from Amulet's ASCII protocol:
    each command to set a variable in the display's internal RAM is answered
    with the same bytes under the reply code, the command's plus 0x10.
    Addresses and values travel as ASCII hex; a string ends in a zero."""
    lengths = {0xD5: 4, 0xD6: 6}  # Set byte: address, value. Set word: address, value.
    while True:
        command = await sink.read(1)
        code = command[0]
        if code == 0xD7:  # Set string: address, then the string and its zero
            command += await sink_read_until(sink, b"\x00")
        else:
            while len(command) < 1 + lengths[code]:
                command += await sink.read(1)
        await source.write(bytes([code + 0x10]) + command[1:])


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_amulet_display(dut):
    """An Amulet LCD controller on the UART, both directions, at 114,943
    baud: the host sets a byte, a word and a string variable in the
    display's internal RAM, the way a program updates what a screen shows,
    and reads each echo the display sends back. The display is scripted
    from Amulet's ASCII protocol. sigrok's Amulet ASCII decoder, on its
    UART decoder, must read each command and each reply."""
    await reset(dut)
    sink, source, trace = await uart_device_session(dut, 87)
    display = cocotb.start_soon(amulet_display(sink, source))
    commands = [bytes([0xD5]) + b"02" + b"7F",      # byte variable 0x02 = 0x7F
                bytes([0xD6]) + b"10" + b"1234",    # word variable 0x10 = 0x1234
                bytes([0xD7]) + b"20" + b"READY\0"]  # string variable 0x20
    for command in commands:
        echo = await uart_exchange(dut, command, len(command))
        assert echo == bytes([command[0] + 0x10]) + command[1:], echo
    await ClockCycles(dut.clk, 1000)
    display.cancel()
    trace.stop()
    if sigrok.available():
        decoder = "uart:tx=tx:rx=rx:baudrate=114943,amulet_ascii:ms_chan=TX:sm_chan=RX"
        want = []
        for name, short, address, value in [("Set byte variable", "SBV", "0x02", "0x7F"),
                                            ("Set word variable", "SWV", "0x10", "0x1234"),
                                            ("Set string variable", "SSV", "0x20", "READY")]:
            for n, s in [(name, short), (name + " reply", short + "R")]:
                command = f"Command: {n} ({s})"
                want += [command, f"Address: {address}", f"Value: {value}", command]
        found = trace.decode(decoder, "amulet_ascii=fields:commands")
        assert texts(found) == want, texts(found)
        # The lowest bit of the address's second digit in the first echo held
        # high: the display answered for variable 0x03, not 0x02.
        a = [s for s, b in uart_bytes(trace, "rx", 114943)][2]
        wrong = texts(trace.forced("rx", a, a + 87, 1).decode(decoder, "amulet_ascii=fields:commands"))
        assert wrong[5] == "Address: 0x03" and wrong[:5] + wrong[6:] == want[:5] + want[6:], wrong


# ARM trace over SWO in its NRZ mode, which is a UART: 8 data bits, LSB
# first, no parity. The chip plays a Cortex-M's trace output (or a test
# source for a trace probe). ITM packets are from the ARMv7-M Architecture
# Reference Manual, appendix "Debug ITM and DWT Packet Protocol":
# a software packet is a header (stimulus port << 3 | size code) and its
# payload, little-endian; an exception trace packet is 0x0E, the exception
# number, and the function (1 entry, 2 exit) in bits 5:4; a local
# timestamp is 0xC0 and the count in 7-bit groups, a set top bit meaning
# more follow.
ITM_ENTER_SYSTICK = [0x0E, 15, 0x10]
ITM_EXIT_SYSTICK = [0x0E, 15, 0x20]
ITM_TIMESTAMP_400 = [0xC0, 0x80 | (400 & 0x7F), 400 >> 7]
ITM_PORT1_WORD = [0x0B, 0x78, 0x56, 0x34, 0x12]  # 0x12345678 on stimulus port 1


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_arm_itm(dut):
    """ARM ITM over SWO, the formatter bypassed, as a Cortex-M sends it at
    114,943 baud: firmware prints "boot" through stimulus port 0 a
    character at a time, as ITM_SendChar does, and later writes a 32-bit
    word to port 1, while the DWT reports SysTick's entry and exit with a
    local timestamp between. sigrok's ITM decoder, on its UART decoder,
    must read every packet."""
    await reset(dut)
    trace = pin_trace(dut, swo=0)
    chip = pe.Chip(sim_port(dut))
    boot = [b for c in b"boot" for b in (0x01, c)]
    later = ITM_PORT1_WORD + ITM_ENTER_SYSTICK + ITM_TIMESTAMP_400 + ITM_EXIT_SYSTICK
    uart = None

    @bridge
    def start():
        nonlocal uart
        uart = pe.UartTx(chip, firmware("uart_tx"), baud=115_200)
        uart.write(boot)

    @bridge
    def send_later():
        uart.write(later)

    await start()
    # A pause of 20 characters after the last of the four still queued: the
    # decoder closes a string only when the next software packet comes more
    # than 16 characters after it.
    await ClockCycles(dut.clk, (FIFO_DEPTH + 20) * 870)
    await send_later()
    await ClockCycles(dut.clk, (FIFO_DEPTH + 2) * 870)
    trace.stop()
    if sigrok.available():
        decoder = "uart:rx=swo:baudrate=114943,arm_itm"
        want = ['0: "boot"', "1: 0x12345678", "Enter: SysTick", "Timestamp: 400 (exact)",
                "SysTick", "Exit: SysTick"]
        found = trace.decode(decoder, "arm_itm")
        assert texts(found) == want, texts(found)
        # The lowest bit of the exception number on entry held low: 14,
        # PendSV, not 15, SysTick.
        sent = uart_bytes(trace, "swo", 114943)
        assert [b for _, b in sent] == boot + later, sent
        a = sent[len(boot) + len(ITM_PORT1_WORD) + 1][0]
        wrong = texts(trace.forced("swo", a, a + 87, 0).decode(decoder, "arm_itm"))
        assert wrong[2] == "Enter: PendSV" and "Enter: SysTick" not in wrong, wrong


def tpiu_frames(items):
    """The TPIU formatter's 16-byte frames, written from the CoreSight
    Architecture Specification, for [items], a list of (source ID, byte).
    In the first 15 bytes, an odd byte is always data; an even byte is
    either an ID change (ID << 1 | 1) or data with its lowest bit moved to
    byte 15, which holds those bits for the even bytes in order. For an ID
    change, its bit in byte 15 says when it takes effect: 0 at once, 1
    after the byte that follows it. The last frame is filled out with null
    source (ID 0) data."""
    get = lambda k: items[k] if k < len(items) else (0, 0)
    frames, cur, i = [], None, 0
    while i < len(items):
        frame, aux = [], 0
        while len(frame) < 15:
            p = len(frame)
            source, b = get(i)
            if p % 2:
                assert source == cur
                frame.append(b)
                i += 1
            elif source != cur:  # an ID change, at once
                frame.append((source << 1) | 1)
                cur = source
            elif p < 14 and get(i + 1)[0] != cur:  # one, delayed past this byte
                frame += [(get(i + 1)[0] << 1) | 1, b]
                aux |= 1 << (p // 2)
                i += 1
                cur = get(i)[0]
            else:
                frame.append(b & 0xFE)
                aux |= (b & 1) << (p // 2)
                i += 1
        frames.append(bytes(frame + [aux]))
    return frames


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_arm_tpiu(dut):
    """ARM trace through the TPIU's formatter, on SWO at 114,943 baud: a
    full frame sync, then two 16-byte frames that carry ITM packets as
    source 1 (a word written to stimulus port 1, SysTick's entry, a
    timestamp, its exit) with the ETM's A-sync packet as source 2 between
    them. The frames use every form the formatter has: data in odd and even
    bytes, an ID change at once and one delayed, a lowest bit carried in
    byte 15. sigrok's TPIU decoder, on its UART decoder, must hand each
    source its own bytes, and sigrok's ITM decoder stacked on it must read
    source 1's packets."""
    await reset(dut)
    trace = pin_trace(dut, swo=0)
    chip = pe.Chip(sim_port(dut))
    itm = ITM_PORT1_WORD + ITM_ENTER_SYSTICK + ITM_TIMESTAMP_400 + ITM_EXIT_SYSTICK
    etm = [0x00] * 5 + [0x80]  # the ETM's A-sync packet
    items = [(1, b) for b in itm[:5]] + [(2, b) for b in etm] + [(1, b) for b in itm[5:]]
    frames = tpiu_frames(items)
    assert frames == [bytes.fromhex("03 0b 78 56 34 12 05 00 00 00 00 00 03 80 0e 40"),
                      bytes.fromhex("0e 10 c0 90 02 0e 0e 20 01 00 00 00 00 00 00 0d")], frames
    sent = [0xFF, 0xFF, 0xFF, 0x7F] + [b for f in frames for b in f]

    @bridge
    def send():
        pe.UartTx(chip, firmware("uart_tx"), baud=115_200).write(sent)

    await send()
    await ClockCycles(dut.clk, (FIFO_DEPTH + 2) * 870)
    trace.stop()
    if sigrok.available():
        on_wire = uart_bytes(trace, "swo", 114943)
        assert [b for _, b in on_wire] == sent, on_wire
        decoder = "uart:rx=swo:baudrate=114943,arm_tpiu:stream={}"
        streams = ["Stream 1", "Stream 2", "Stream 1"]
        for source, data in [(1, itm), (2, etm)]:
            found = texts(trace.decode(decoder.format(source), "arm_tpiu"))
            assert [t for t in found if t.startswith("0x")] == [f"0x{b:02x}" for b in data], found
            assert [t for t in found if t.startswith("Stream")] == streams, found
        itm_decoder = decoder.format(1) + ",arm_itm"
        want = ["1: 0x12345678", "Enter: SysTick", "Timestamp: 400 (exact)", "SysTick",
                "Exit: SysTick"]
        assert texts(trace.decode(itm_decoder, "arm_itm")) == want
        # Bit 0 of the second frame's byte 15 held low: the lowest bit of
        # the exception number in its byte 0 is lost, 14, PendSV, not 15.
        a = on_wire[4 + 16 + 15][0]
        wrong = texts(trace.forced("swo", a, a + 87, 0).decode(itm_decoder, "arm_itm"))
        assert wrong[1] == "Enter: PendSV" and "Enter: SysTick" not in wrong, wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_arm_etm(dut):
    """ARM ETMv3 instruction trace through the TPIU's formatter, as source
    2, on SWO at 114,943 baud: an A-sync, an I-sync as tracing starts at a
    Thumb address, then atoms of executed instructions, a branch, and a
    branch into the SysTick handler that carries the exception, each packet
    built from the ETMv3 architecture specification. sigrok's TPIU decoder
    must hand source 2's bytes to sigrok's ETMv3 decoder, which must read
    every packet."""
    await reset(dut)
    trace = pin_trace(dut, swo=0)
    chip = pe.Chip(sim_port(dut))
    etm = ([0x00] * 5 + [0x80]                       # A-sync
           + [0x08, 0x20, 0x35, 0x01, 0x00, 0x08]   # I-sync: tracing enabled, 0x08000134, Thumb
           + [0x8C]                                 # 3 instructions executed
           + [0x81, 0x04]                           # branch to 0x...0200
           + [0x88]                                 # 2 executed
           + [0xC1, 0x43, 0x1E]                     # branch to 0x...01C0, exception 15
           + [0x8C])
    frames = tpiu_frames([(2, b) for b in etm])
    sent = [0xFF, 0xFF, 0xFF, 0x7F] + [b for f in frames for b in f]

    @bridge
    def send():
        pe.UartTx(chip, firmware("uart_tx"), baud=115_200).write(sent)

    await send()
    await ClockCycles(dut.clk, (FIFO_DEPTH + 2) * 870)
    trace.stop()
    if sigrok.extra_available():
        on_wire = uart_bytes(trace, "swo", 114943)
        assert [b for _, b in on_wire] == sent, on_wire
        decoder = "uart:rx=swo:baudrate=114943,arm_tpiu:stream=2,arm_etmv3"
        rows = "arm_etmv3=trace:branch:exception:execution"
        want = ["Synchronization", "I-Sync: Tracing enabled, PC 0x08000134, thumb state",
                "3 instructions executed", "Branch to 0x08000200", "2 instructions executed",
                "Branch to 0x080001c0, exception SysTick", "3 instructions executed"]
        found = texts(trace.decode(decoder, rows, extra=True))
        assert found == want, found
        # Bit 1 of the branch's second byte held high: 0x06, a branch to
        # 0x08000300.
        k = 4 + sent[4:].index(0x04)
        a = on_wire[k][0]
        wrong = texts(trace.forced("swo", a + 87, a + 2 * 87, 1).decode(decoder, rows, extra=True))
        assert wrong == want[:3] + ["Branch to 0x08000300"] + want[4:], wrong


async def nes_pad_model(dut, state):
    """A gamepad's 4021 shift register, from its data sheet: while the latch
    (pin 0) is high it holds the eight buttons, A at the output; each rising
    edge of the clock (pin 1) moves the next one to the output (pin 2).
    [state]["held"] is the set of buttons down; a button down reads 0."""
    order = ("A", "B", "Select", "Start", "Up", "Down", "Left", "Right")
    register, was = [1] * 8, 1
    while True:
        await RisingEdge(dut.clk)
        pins = int(dut.uio_out.value)
        latch, clock = pins & 1, (pins >> 1) & 1
        if latch:
            register = [0 if name in state["held"] else 1 for name in order]
        elif clock and not was:
            register = register[1:] + [1]
        was = clock
        state["out"] = register[0]
        drive_pin(dut, 2, register[0])


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_nes_gamepad(dut):
    """An NES gamepad read as the console reads it, against a pad's shift
    register written from its data sheet. sigrok's gamepad decoder, on its
    SPI decoder, must name the buttons held in each reading."""
    await reset(dut)
    dut.dev_mode.value = 0  # an earlier test's device may still be wired to the pins
    dut.uio_in.value = 0xFF
    state = {"held": set(), "out": 1}
    cocotb.start_soon(nes_pad_model(dut, state))
    clock = lambda: (int(dut.uio_out.value) >> 1) & 1 if (int(dut.uio_oe.value) >> 1) & 1 else 1
    trace = sigrok.Trace(dut, {"clk": clock, "data": lambda: state["out"]})
    latch = pin_trace(dut, latch=0, clock=1)
    chip = pe.Chip(sim_port(dut))
    pad = []

    @bridge
    def start():
        pad.append(more.NesPad(chip, firmware("nes_pad")))

    @bridge
    def read():
        return set(pad[0].read())

    await start()
    readings = [set(), {"A"}, {"Start", "Right"}, {"B", "Select", "Up", "Down", "Left"}]
    for held in readings:
        state["held"] = held
        assert await read() == held
    await ClockCycles(dut.clk, 500)
    trace.stop()
    latch.stop()
    # The console's timing: latch 12 us; clock low 6 us, eight times a reading.
    lows = [b - a for a, b in latch.low_pulses("clock")]
    assert lows == [60] * (8 * len(readings)), lows
    if sigrok.available():
        decoder = "spi:clk=clk:miso=data:cpol=1:cpha=0,nes_gamepad"
        found = trace.decode(decoder, "nes_gamepad")
        want = ["No button is pressed", "A", "Start + East", "B + Select + North + South + West"]
        assert texts(found) == want, texts(found)
        # The data line held low for the second reading: every button down.
        a, b, _ = found[1]
        wrong = texts(trace.forced("data", a - 200, b + 200, 0).decode(decoder, "nes_gamepad"))
        assert wrong[1] != "A" and wrong[2:] == want[2:], wrong


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_pwm(dut):
    """PWM: 30% of a 1 ms period, then a servo's 1.5 ms pulse every 20 ms,
    each exact to the clock cycle. sigrok's PWM decoder measures both."""
    await reset(dut)
    trace = pin_trace(dut, pwm=0)
    chip = pe.Chip(sim_port(dut))
    pwm = []

    @bridge
    def start():
        pwm.append(more.Pwm(chip, firmware("pwm")))
        pwm[0].set(300, 1000)

    @bridge
    def servo():
        pwm[0].servo(1500)

    await start()
    await ClockCycles(dut.clk, 60_000)
    changed = trace.n  # samples so far
    await servo()
    await ClockCycles(dut.clk, 3 * 200_000)
    trace.stop()
    edges = trace.level("pwm")
    rises = [t for t, v in edges if v == 1][1:]  # [0]: before the pin drives
    falls = [t for t, v in edges if v == 0]
    first = [(r, f) for r, f in zip(rises, falls[1:]) if f < changed]
    assert len(first) >= 4 and {f - r for r, f in first} == {3000}, first
    assert {b[0] - a[0] for a, b in zip(first, first[1:])} == {10_000}
    last = [(r, f) for r, f in zip(rises, falls[1:]) if r > changed + 1000]
    assert len(last) >= 2 and {f - r for r, f in last} == {15_000}, last
    assert {b[0] - a[0] for a, b in zip(last, last[1:])} == {200_000}
    if sigrok.available():
        found = texts(trace.decode("pwm"))
        assert found[:2] == ["30.000000%", "1000.0 μs"], found[:4]
        assert found[-2:] == ["7.500000%", "20.0 ms"], found[-4:]


# --- v2.1: Ethernet ----------------------------------------------------------------

def ethernet_receive(levels):
    """One 10BASE-T frame from the pair, a sample every 25 ns, written from
    IEEE 802.3's description of the wire and not from the firmware. Each
    sample is (TD+, TD-): the two at the same level is idle, no voltage
    across the pair. A bit is four samples: low then high is a 1, high then
    low a 0. The frame
    ends where the pair stays high, for 250 to 450 ns, and must then be
    idle. Returns the frame without preamble, delimiter and frame check
    sequence; the sequence is checked with zlib's CRC-32."""
    high, low = (1, 0), (0, 1)
    start = next(t for t, v in enumerate(levels) if v[0] != v[1])
    bits, t = [], start
    while True:
        cell = levels[t:t + 4]
        if cell == [low, low, high, high]:
            bits.append(1)
        elif cell == [high, high, low, low]:
            bits.append(0)
        else:
            break
        t += 4
    held = 0
    while levels[t + held] == high:
        held += 1
    idle_ns = 25 * (held + (2 if bits and bits[-1] else 0))
    assert held > 0, f"the pair broke the code at sample {t}: {levels[t:t + 4]}"
    assert 250 <= idle_ns <= 450, f"start of idle lasted {idle_ns} ns, after {len(bits)} bits"
    assert all(v[0] == v[1] for v in levels[t + held:]), "the pair is not idle after the frame"
    assert len(bits) % 8 == 0, f"{len(bits)} bits is not a whole number of bytes"
    data = bytes(sum(b << k for k, b in enumerate(bits[n:n + 8])) for n in range(0, len(bits), 8))
    assert data[:8] == bytes([0x55] * 7 + [0xD5]), "bad preamble or start-of-frame delimiter"
    frame, fcs = data[8:-4], data[-4:]
    assert len(frame) + 4 >= 64, f"a frame of {len(frame) + 4} bytes is shorter than 64"
    assert int.from_bytes(fcs, "little") == zlib.crc32(frame), "frame check sequence is wrong"
    return frame


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_ethernet(dut):
    """10BASE-T Ethernet transmit at a 40 MHz clock: whole frames from the
    packet buffer, with the preamble, the Manchester code, the CRC-32 and
    the idle signal made on the chip. An ARP request, the same with one
    more byte (an odd length), and a frame of the largest size. Then the
    link pulses the chip sends between frames, with the time between them
    cut from 16 ms to 100 us so that a few go by."""
    await reset(dut, period_ps=25_000)
    chip = pe.Chip(sim_port(dut))
    arp = bytes.fromhex(
        "ffffffffffff" "02004e455431" "0806"  # to everyone, from a local address, ARP
        "0001" "0800" "06" "04" "0001"        # Ethernet, IPv4, request
        "02004e455431" "c0a80102" "000000000000" "c0a80101")
    rng = random.Random(8023)
    frames = [arp, arp + bytes(18) + b"\x5a", bytes(rng.randrange(256) for _ in range(1514))]
    levels = []

    async def watch():
        while True:
            await RisingEdge(dut.clk)
            out, oe = int(dut.uio_out.value), int(dut.uio_oe.value)
            levels.append(((out & oe) & 1, ((out & oe) >> 1) & 1))

    eth = None
    for frame in frames:
        @bridge
        def send():
            nonlocal eth
            eth = eth or more.EthernetTx(chip, firmware("eth_tx"))
            eth.send(frame)

        @bridge
        def sent():
            return eth.sent()

        watcher = cocotb.start_soon(watch())
        await send()
        # 8 bytes of preamble, the frame padded to 60, 4 of FCS; 32 clocks a byte.
        await ClockCycles(dut.clk, 32 * (max(len(frame), 60) + 12) + 64)
        assert await sent(), "the thread is not where a finished frame leaves it"
        watcher.kill()
        got = ethernet_receive(levels)
        want = frame + bytes(max(0, 60 - len(frame)))
        assert got == want, f"{len(frame)} bytes sent, {len(got)} received"
        levels.clear()

    @bridge
    def link_only():
        more.EthernetTx(chip, firmware("eth_tx"), link_us=100)

    await link_only()
    watcher = cocotb.start_soon(watch())
    await ClockCycles(dut.clk, 4 * 4030)
    watcher.kill()
    # A link pulse is TD+ high and TD- low for 100 ns, four clocks; the
    # rest of the time the pair is idle.
    pulses, t = [], 0
    while t < len(levels):
        if levels[t] == (1, 0):
            length = 1
            while t + length < len(levels) and levels[t + length] == (1, 0):
                length += 1
            pulses.append((t, length))
            t += length
        else:
            assert levels[t][0] == levels[t][1], f"TD+ low and TD- high between frames, clock {t}"
            t += 1
    assert len(pulses) >= 3, f"{len(pulses)} link pulses in {len(levels)} clocks"
    assert all(length == 4 for _, length in pulses), f"link pulses not 4 clocks long: {pulses}"
    gaps = [b[0] - a[0] for a, b in zip(pulses, pulses[1:])]
    assert all(4000 <= gap <= 4060 for gap in gaps), f"link pulses not 10 waits of 400 apart: {gaps}"


@cocotb.test(timeout_time=80, timeout_unit="ms")
async def test_ethernet_keep_link(dut):
    """40 MHz, unshortened 16 ms link interval. Pause during a maximum
    upload, request the next handoff mid-pulse, then lose a park write."""
    import time
    import pytest
    sys.path.insert(0, os.path.join(HERE, "..", "flex", "ethernet_check"))
    import eth10_check
    sys.path.pop(0)

    await reset(dut, period_ps=25_000)
    port = sim_port(dut)
    chip = pe.Chip(port)
    tx = await bridge(more.EthernetTx)(chip, firmware("eth_tx"), keep_link=True)
    epoch = get_sim_time("ps")
    changes = []
    pulse_times = []

    def now_ns(offset_ps=0):
        return int(get_sim_time("ps") - epoch - offset_ps) // 1000

    async def watch():
        last = 0
        while True:
            await FallingEdge(dut.clk)
            pair = int(dut.uio_out.value) & 3
            assert int(dut.uio_oe.value) & 3 == 3 and pair != 3
            if pair != last:
                # Sample halfway through the clock, timestamp the rising edge.
                t = now_ns(12_500)
                changes.append((t, ("idle", "1", "0")[pair]))
                if not last and pair == 1:
                    pulse_times.append(time.monotonic())
                last = pair

    # Time the BUF_DATA batch on the actual bit-banged port, pauses included.
    upload = []
    transfer_many = port.transfer_many
    transfer_one = port.transfer

    @resume
    async def mark():
        upload.append(now_ns())

    @resume
    async def pause():
        await ClockCycles(dut.clk, 1_100_000)

    def batch(words):
        if words[0] >> 16 != (0x80 | pe.BUF_DATA):
            return transfer_many(words)
        mark()
        if len(upload) == 1:
            result = transfer_many(words[:4])
            pause()
            result += transfer_many(words[4:])
        else:
            result = transfer_many(words)
        mark()
        return result

    @resume
    async def align():
        # The last SCK rise is 48 half-periods into a BitBangPort write.
        # Allow three clocks for sampling, synchronization and commit.
        start = frame_end + (640_021 + 2 - 48 * HALF - 3) * 25
        await ClockCycles(dut.clk, (start - now_ns()) // 25)

    park_word = ((0x80 | pe.TIMEOUT_VECTOR) << 16) | tx.START

    def transaction(word):
        if word == park_word and len(upload) == 4:
            align()
        return transfer_one(word)

    port.transfer_many = batch
    port.transfer = transaction
    watcher = cocotb.start_soon(watch())
    rng = random.Random(8023)
    for n, size in enumerate((1514, 61)):
        frame = bytes.fromhex("ffffffffffff02004e4554310800") + rng.randbytes(size - 14)
        await bridge(tx.send)(frame)
        if n == 0:
            with pytest.raises(RuntimeError, match="busy"):
                await bridge(tx.send)(frame)
        await ClockCycles(dut.clk, 32 * (size + 12) + 64)
        assert await bridge(tx.sent)()
        assert await bridge(tx.buffer.position)() == (size + 1) // 2
        assert (await bridge(chip.status)())["tx_level"] == 0

        # Check every burst, including pulses too short for analyze() to report.
        *pulses, packet = eth10_check.bursts(changes, differential=True)
        assert len(pulses) == (2 if n == 0 else 1), len(pulses)
        for pulse in pulses:
            t = pulse[0][0]
            assert pulse == [(t, "1"), (t + 100, "idle")], pulse[:4]
        a, b = upload[-2:]
        if n == 0:
            assert a <= pulses[0][0][0] and pulses[-1][-1][0] <= b
            gap = max(q[0][0] - p[0][0] for p, q in zip(pulses, pulses[1:]))
            assert gap == 16_000_650
            dut._log.info("NLP width 100 ns, largest gap %d ns (%.3f s wall)",
                          gap, pulse_times[1] - pulse_times[0])
        else:
            assert t - frame_end == 640_021 * 25
        assert 100 < packet[0][0] - t < 2_000_000
        dut._log.info("%d bytes, upload %d ns, last pulse to preamble %d ns",
                      size, b - a, packet[0][0] - t)
        decoded = eth10_check.check_frame(packet, differential=True)
        assert decoded["valid"], decoded["errors"]
        assert decoded["destination"] == "ff:ff:ff:ff:ff:ff"
        assert decoded["source"] == "02:00:4e:45:54:31"
        assert decoded["type_length"] == 0x0800
        assert decoded["payload_hex"] == frame[14:].hex()
        frame_end = packet[-1][0]
        changes.clear()

    # Drop just the park request. Even after another full pulse interval
    # the pads must stay driven low, with no blind STOP or playback.
    port.transfer = lambda word: 0 if word == park_word else transfer_one(word)
    with pytest.raises(RuntimeError, match="park timed out"):
        await bridge(tx.send)(frame)
    assert await bridge(chip.read)(pe.CTRL) == 1
    assert await bridge(chip.read)(pe.BUF_CTRL) == 0
    await ClockCycles(dut.clk, 640_026)
    assert not changes, changes[:4]
    watcher.cancel()


def ethernet_line(frame, start_ps, bit_ps=100_000, jitter_ps=0, rng=None, bad_fcs=False):
    """The times, in ps, at which a 10BASE-T pair changes level for one
    frame, starting low, written from IEEE 802.3's description of the wire:
    the preamble and delimiter, the frame, its frame check sequence from
    zlib's CRC-32, each bit a Manchester cell (a 1 is low then high), then
    the pair held high for three bit times. [bit_ps] is the sender's bit
    time, which is not the chip's, and every change is moved by up to
    [jitter_ps] either way."""
    fcs = zlib.crc32(frame) ^ (0x80 if bad_fcs else 0)
    sent = bytes([0x55] * 7 + [0xD5]) + frame + fcs.to_bytes(4, "little")
    halves = []
    for byte in sent:
        for k in range(8):
            bit = (byte >> k) & 1
            halves += [1 - bit, bit]
    halves += [1] * 6 + [0]
    times, level = [], 0
    for k, v in enumerate(halves):
        if v != level:
            level = v
            j = rng.randint(-jitter_ps, jitter_ps) if jitter_ps else 0
            times.append(start_ps + k * bit_ps // 2 + j)
    return times


@cocotb.test(timeout_time=80, timeout_unit="ms")
async def test_ethernet_receive(dut):
    """10BASE-T Ethernet receive at a 40 MHz clock. The pair is driven on
    pin 2 at times that have nothing to do with the chip's clock, from a
    sender whose own clock is 100 ppm off and whose edges are each up to
    5 ns early or late. The chip recovers the clock with samples on both
    clock edges, decodes the Manchester code, finds the start of each
    frame, runs the CRC-32 and records the frames. Four of them, 9.6 us
    apart: an ARP request, an odd length, the largest size, and one whose
    frame check sequence is wrong, which must be told apart."""
    await reset(dut, period_ps=25_000)
    chip = pe.Chip(sim_port(dut))
    arp = bytes.fromhex(
        "ffffffffffff" "02004e455431" "0806"
        "0001" "0800" "06" "04" "0001"
        "02004e455431" "c0a80102" "000000000000" "c0a80101") + bytes(18)
    rng = random.Random(8024)
    frames = [arp, arp + b"\x5a", bytes(rng.randrange(256) for _ in range(1514)), arp[::-1]]

    eth = None

    @bridge
    def listen():
        nonlocal eth
        eth = more.EthernetRx(chip, firmware("eth_rx"))
        eth.listen()

    @bridge
    def waiting():
        return eth.waiting()

    @bridge
    def read_back():
        return eth.frames()

    await listen()
    now = get_sim_time("ps")
    start = now + 20_000 + 7_301  # not on a clock edge
    times = []
    for n, frame in enumerate(frames):
        bit_ps = 100_010 if n % 2 == 0 else 99_990  # 100 ppm slow, then fast
        line = ethernet_line(frame, start, bit_ps=bit_ps, jitter_ps=5_000, rng=rng,
                             bad_fcs=(n == 3))
        times += line
        start = line[-1] + 9_600_000

    async def pair():
        level = 0
        for t in times:
            await Timer(t - get_sim_time("ps"), unit="ps")
            level ^= 1
            dut.uio_in.value = (int(dut.uio_in.value) & ~4) | (level << 2)

    await cocotb.start_soon(pair())
    await ClockCycles(dut.clk, 40)
    assert await waiting(), "the thread is not waiting for another frame"
    got = await read_back()
    want = [(f + zlib.crc32(f).to_bytes(4, "little"), True) for f in frames[:3]]
    bad = frames[3] + (zlib.crc32(frames[3]) ^ 0x80).to_bytes(4, "little")
    want.append((bad, False))
    assert len(got) == len(want), f"{len(got)} frames read back, {len(want)} sent"
    for n, (g, w) in enumerate(zip(got, want)):
        assert g[1] == w[1], f"frame {n}: CRC {'good' if g[1] else 'bad'}, should be the other"
        assert g[0] == w[0], f"frame {n}: {len(w[0])} bytes sent, {len(g[0])} read back, or they differ"


async def spi_device(dut, replies):
    """A device on the SPI controller's pins that answers each selection
    with the next string of bytes from [replies], most significant bit
    first, the first bit as CS_N falls and each next one as SCK falls: what
    a mode-0 device does. High when it has nothing left to say."""
    selections, was_cs, was_sck, bits = 0, 1, 0, []
    while True:
        await FallingEdge(dut.clk)  # mid-cycle: chip outputs have settled
        out, oe = int(dut.uio_out.value), int(dut.uio_oe.value)
        sck = out & oe & 1
        cs = (out >> 3) & 1 if (oe >> 3) & 1 else 1  # not selected until the chip drives it
        step = False
        if was_cs and not cs:
            data = replies[selections] if selections < len(replies) else b""
            selections += 1
            bits = [(byte >> k) & 1 for byte in data for k in range(7, -1, -1)]
            step = True
        elif not cs and was_sck and not sck:
            step = True
        if step:
            dut.uio_in.value = (int(dut.uio_in.value) & ~4) | ((bits.pop(0) if bits else 1) << 2)
        was_cs, was_sck = cs, sck


async def spi_device_session(dut, transfers):
    """Runs [transfers], each (bytes sent, bytes the device answers), on the
    SPI controller against [spi_device]. Returns the recorded pins and what
    the controller read back in each."""
    await reset(dut)
    dut.dev_mode.value = 0
    trace = sigrok.Trace(dut, {
        "sck": lambda: int(dut.uio_out.value) & 1,
        "mosi": lambda: (int(dut.uio_out.value) >> 1) & 1,
        "miso": lambda: (int(dut.uio_in.value) >> 2) & 1,
        "cs": lambda: (int(dut.uio_out.value) >> 3) & 1 if (int(dut.uio_oe.value) >> 3) & 1 else 1,
    })
    device = cocotb.start_soon(spi_device(dut, [bytes(reply) for _, reply in transfers]))
    chip = pe.Chip(sim_port(dut))

    @bridge
    def run():
        spi = pe.SpiController(chip, firmware("spi_fast"))
        return [bytes(spi.transfer(list(sent))) for sent, _ in transfers]

    read = await run()
    await ClockCycles(dut.clk, 500)
    trace.stop()
    device.kill()
    for (sent, reply), got in zip(transfers, read):
        want = bytes(reply) + bytes([0xFF] * (len(sent) - len(reply)))
        assert got == want, f"sent {bytes(sent).hex()}: read {got.hex()}, the device answered {want.hex()}"
    return trace


SPI_BUS = "spi:clk=sck:mosi=mosi:miso=miso:cs=cs"


def spi_judged(trace, decoder, want, damage, line):
    """sigrok's [decoder], stacked on its SPI decoder, must read [want] in
    the recording: every text, in that order. Then, with [line] held high
    for as long as the text [damage] spans, that text must be gone."""
    stack = SPI_BUS + "," + decoder
    found = trace.decode(stack, decoder)
    read = iter(texts(found))
    assert all(text in read for text in want), texts(found)
    spans = [(a, b) for a, b, text in found if text == damage]
    assert len(spans) == 1, f"{damage!r} read {len(spans)} times"
    a, b = spans[0]
    assert damage not in texts(trace.forced(line, a, b, 1).decode(stack, decoder)), damage


H = bytes.fromhex


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_nrf24l01(dut):
    """An nRF24L01 radio on the SPI controller: two registers set, a
    payload queued, a register read back, the transmit FIFO flushed.
    sigrok's nRF24L01 decoder must read each command, and the register the
    device answered with."""
    trace = await spi_device_session(dut, [
        (H("200e"), H("0e")), (H("254c"), H("0e")), (H("a0deadbeef"), H("0e")),
        (H("05ff"), H("0e4c")), (H("e1"), H("0e"))])
    if sigrok.available():
        spi_judged(trace, "nrf24l01",
                   ['Cmd W_REGISTER: CONFIG = "0E"', 'Cmd W_REGISTER: RF_CH = "4C"', 'Cmd W_TX_PAYLOAD',
                    'Cmd R_REGISTER "RF_CH"', 'Reg RF_CH = "4C"', 'Cmd FLUSH_TX'],
                   damage='Reg RF_CH = "4C"', line="miso")


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_cc1101(dut):
    """A CC1101 sub-GHz radio on the SPI controller: a reset strobe, the
    channel register written and read back, a no-operation strobe. sigrok's
    CC1101 decoder must read all four, with the status byte the device
    returns each time."""
    trace = await spi_device_session(dut, [
        (H("30"), H("0f")), (H("0a05"), H("0f0f")), (H("8a00"), H("0f05")), (H("3d"), H("0f"))])
    if sigrok.available():
        spi_judged(trace, "cc1101",
                   ["Strobe SRES", "Status = 0F; STATE is IDLE, 15 bytes free in TX FIFO",
                    "Write: CHANNR (0A) = 05", "Read: CHANNR (0A) = 05", "Strobe SNOP"],
                   damage="Write: CHANNR (0A) = 05", line="mosi")


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_adf435x(dut):
    """An ADF4350 synthesiser on the SPI controller: 32-bit register
    writes, latched as the select line rises. sigrok's ADF435x decoder must
    read the fields of registers 5 and 4; it shows a write once the next
    one begins, so a third follows."""
    trace = await spi_device_session(dut, [(H("00580005"), b""), (H("008c803c"), b""), (H("000004b3"), b"")])
    if sigrok.available():
        spi_judged(trace, "adf435x",
                   ["Register: 5", "LD Pin Mode: Digital Lock Detect", "Register: 4", "Output Power: +5dBm",
                    "Output Enable: Enabled", "Band Select Clock Divider: 200", "RF Divider Select: ÷1"],
                   damage="Band Select Clock Divider: 200", line="mosi")


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_enc28j60(dut):
    """An ENC28J60 Ethernet controller on the SPI controller: a system
    reset, a control register written, read back, and one of its bits set.
    sigrok's ENC28J60 decoder must read each command and the value the
    device returned."""
    trace = await spi_device_session(dut, [
        (H("ff"), b""), (H("5f03"), b""), (H("1f00"), H("ff05")), (H("9f80"), b"")])
    if sigrok.available():
        spi_judged(trace, "enc28j60",
                   ["System Reset Command", "Write Control Register", "Reg ECON1", "Data 0x03",
                    "Read Control Register", "Reg ECON1", "Data 0x05", "Bit Field Set", "Reg ECON1",
                    "Data 0b10000000"],
                   damage="Data 0x05", line="miso")


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_mrf24j40(dut):
    """An MRF24J40 802.15.4 radio on the SPI controller: a short-address
    register written, another read, and a long-address register written.
    sigrok's MRF24J40 decoder must read all three, and what the status
    register's bits mean."""
    trace = await spi_device_session(dut, [(H("3701"), b""), (H("4800"), H("ff20")), (H("c01003"), b"")])
    if sigrok.available():
        spi_judged(trace, "mrf24j40",
                   ["TXNCON: 0x1", "TXSTAT: 0x20", "CCAFAIL (channel busy)", "RFCON0: 0x3"],
                   damage="TXSTAT: 0x20", line="miso")


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_sd_card(dut):
    """An SD card in SPI mode on the SPI controller: the first two commands
    of every initialisation, CMD0 and CMD8, each answered by the card with
    "idle". sigrok's SD card decoder must read the commands, their
    arguments and CRCs, and the card's answers."""
    trace = await spi_device_session(dut, [
        (H("400000000095ffff"), H("ffffffffffffff01")),
        (H("48000001aa87ffffffffffff"), H("ffffffffffffff01000001aa"))])
    if sigrok.available():
        spi_judged(trace, "sdcard_spi",
                   ["Command: CMD0 (GO_IDLE_STATE)", "CRC7: 0x4a", "R1: 0x01", "Card is in idle state",
                    "Command: CMD8 (SEND_IF_COND)", "Argument: 0x01aa", "CRC7: 0x43", "R1: 0x01"],
                   damage="Argument: 0x01aa", line="mosi")


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_rfm12(dut):
    """An RFM12 radio module on the SPI controller: its 16-bit
    configuration, power and frequency commands, and a status read.
    sigrok's RFM12 decoder must read the band and the crystal load the
    configuration command sets."""
    trace = await spi_device_session(dut, [
        (H("80e7"), b""), (H("8209"), b""), (H("a640"), b""), (H("0000"), H("4000"))])
    if sigrok.available():
        spi_judged(trace, "rfm12",
                   ["Configuration command", "Frequency: 868MHz", "Capacitance: 12.0pF", "Power management",
                    "Frequency setting"],
                   damage="Frequency: 868MHz", line="mosi")


class AvrIsp:
    """An ATmega168 at 16 MHz, as its serial programming interface is
    described in its datasheet. While RESET is low it takes MOSI as SCK
    rises and shifts MISO out as SCK falls, MSB first. Instructions are
    four bytes, counted from the fall of RESET. Its shift register echoes
    each byte one byte later, except that a read instruction's answer
    takes the place of the fourth. Programming Enable (AC 53) is taken only
    20 ms or more after RESET falls, and the other instructions only once
    programming is enabled. MISO floats (high here) while RESET is high."""

    SIGNATURE = (0x1E, 0x94, 0x06)
    FUSES = {(0x50, 0x00): 0x62, (0x58, 0x08): 0xDF, (0x50, 0x08): 0xF9}  # as shipped

    def __init__(self, dut):
        self.dut, self.miso, self.was_reset, self.was_sck = dut, 1, 1, 0
        self.log, self.widths = [], []  # instructions taken; SCK's high and low times, ns

    def _answer(self, cmd):
        """The byte that replaces the echo in a read instruction's fourth."""
        if not self.enabled:
            return None
        if cmd[0] == 0x30:
            return self.SIGNATURE[cmd[2] & 3]
        return self.FUSES.get((cmd[0], cmd[1]))

    async def run(self):
        """Watches the pins; nothing is lost if it is stopped while they
        stand still and started again."""
        dut = self.dut
        while True:
            await FallingEdge(dut.clk)  # mid-cycle: chip outputs have settled
            now = get_sim_time("ns")
            out, oe = int(dut.uio_out.value), int(dut.uio_oe.value)
            sck, mosi = out & oe & 1, (out & oe) >> 1 & 1
            reset = (out >> 4) & 1 if (oe >> 4) & 1 else 1  # a pull-up on RESET
            if self.was_reset and not reset:
                self.fell, self.enabled, self.edge = now, False, None
                self.cmd, self.shift, self.bits, self.out, self.started = [], 0, 0, 0x00, None
                self.miso = self.out >> 7
            if reset:
                self.miso = 1
            elif sck != self.was_sck:
                if self.edge is not None:
                    self.widths.append(now - self.edge)
                self.edge = now
                if sck:
                    self.shift, self.bits = ((self.shift << 1) | mosi) & 0xFF, self.bits + 1
                    if self.started is None:
                        self.started = now
                else:
                    if self.bits == 8:
                        self.cmd.append(self.shift)
                        self.out, self.bits = self.shift, 0
                        if len(self.cmd) == 3 and self._answer(self.cmd) is not None:
                            self.out = self._answer(self.cmd)
                        if len(self.cmd) == 4:
                            if self.cmd[:2] == [0xAC, 0x53]:
                                self.enabled = self.started - self.fell >= 20_000_000  # 20 ms
                            self.log.append((bytes(self.cmd).hex(), self.enabled))
                            self.cmd, self.started = [], None
                    self.miso = (self.out >> (7 - self.bits)) & 1
            dut.uio_in.value = (int(dut.uio_in.value) & ~4) | (self.miso << 2)
            self.was_reset, self.was_sck = reset, sck


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_avr_isp(dut):
    """An ATmega168 programmed in system over the SPI controller, as
    avrdude begins: RESET held low, 20 ms waited, Programming Enable, the
    three signature bytes and the three fuse bytes read. SCK runs at 900
    kHz on the controller with a half-period word, as a 16 MHz part needs
    SCK high and low for more than three of its clocks. RESET is pin 4,
    which every MOV of the firmware holds low once OUT spans four pins;
    letting it go ends the session. sigrok's AVR ISP decoder must name the
    part from its signature and read each fuse. (The 20 ms, in which the
    pins stand still, are left out of the recording.)"""
    clock = await reset(dut)
    dut.dev_mode.value = 0
    avr = AvrIsp(dut)
    running = cocotb.start_soon(avr.run())
    chip = pe.Chip(sim_port(dut))
    spi_pins = {0: pe.PUSH_PULL, 1: pe.PUSH_PULL, 3: pe.PUSH_PULL}
    commands = [H("ac530000"), H("30000000"), H("30000100"), H("30000200"),
                H("50000000"), H("58080000"), H("50080000")]

    @bridge
    def hold_reset():
        chip.stop()
        chip.load(firmware("spi_controller"))
        # MOV writes pins 1 to 4: MOSI, MISO's unused output, CS_N, RESET.
        chip.configure(set_base=0, set_count=1, out_base=1, out_count=4, in_base=2)
        chip.set_pin_modes({**spi_pins, 4: pe.PUSH_PULL})
        chip.run()
        chip.push(1)  # H = 1: 11 cycles a bit, SCK high 5 and low 6

    @bridge
    def program():
        replies = []
        for cmd in commands:  # each its own selection; CS_N goes nowhere
            for i, b in enumerate(cmd):
                chip.push(pe.rev8(b) | (int(i == 3) << 8))
            replies.append(bytes(pe.rev8(chip.pop() & 0xFF) for _ in cmd))
        chip.set_pin_modes(spi_pins)  # RESET let go: the part runs again
        return replies

    await hold_reset()
    await ClockCycles(dut.clk, 20)
    assert avr.was_reset == 0, "RESET is not held low"
    # Nothing moves on the pins for 20 ms: the chip's clock is stopped
    # meanwhile, which only spares the simulator.
    running.cancel()
    clock.stop()
    await Timer(20, unit="ms")
    clock.start()
    running = cocotb.start_soon(avr.run())
    trace = sigrok.Trace(dut, {
        "sck": lambda: int(dut.uio_out.value) & int(dut.uio_oe.value) & 1,
        "mosi": lambda: (int(dut.uio_out.value) >> 1) & 1,
        "miso": lambda: (int(dut.uio_in.value) >> 2) & 1,
        "reset": lambda: (int(dut.uio_out.value) >> 4) & 1 if (int(dut.uio_oe.value) >> 4) & 1 else 1,
    })
    replies = await program()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    running.cancel()
    assert avr.log == [(c.hex(), True) for c in commands], avr.log
    assert min(avr.widths) >= 200, min(avr.widths)  # ns: over three clocks at 16 MHz
    # The echo of each byte in the next, and the answers in the fourth.
    assert replies == [H("00ac5300"), H("0030001e"), H("00300094"), H("00300006"),
                       H("00500062"), H("005808df"), H("005008f9")], [r.hex() for r in replies]
    if sigrok.available():
        decoder = "spi:clk=sck:mosi=mosi:miso=miso:cs=reset,avr_isp"
        found = trace.decode(decoder, "avr_isp")
        want = ["Programming enable", "Vendor code: 0x1e (Atmel)", "Part family / memory size: 0x94",
                "Part number: 0x06", "Device: Atmel ATmega168", "Read fuse bits: 0x62",
                "Read fuse high bits: 0xdf", "Read extended fuse bits: 0xf9"]
        assert texts(found) == want, texts(found)
        # MISO held high through the low fuse's instruction: not 0x62.
        a, b = next((a, b) for a, b, text in found if text == "Read fuse bits: 0x62")
        wrong = texts(trace.forced("miso", a, b, 1).decode(decoder, "avr_isp"))
        assert "Read fuse bits: 0x62" not in wrong and "Read fuse bits: 0xff" in wrong, wrong


class Nrf905:
    """An nRF905 radio's SPI side, from its product specification. As CSN
    falls the status register goes out (AM in bit 7, DR in bit 5), and the
    first byte is the instruction: W_CONFIG and R_CONFIG (0000AAAA,
    0001AAAA) on the ten-byte RF configuration register from byte AAAA,
    its reset values as listed; W_TX_PAYLOAD, R_TX_PAYLOAD, W_TX_ADDRESS,
    R_TX_ADDRESS and R_RX_PAYLOAD (20h to 24h) from byte 0; CHANNEL_CONFIG
    (1000pphc cccccccc), which sets PA_PWR, HFREQ_PLL and the 9-bit
    channel in one go. A packet received for this node sets AM and DR,
    and both fall once its payload has been clocked out. What the part
    shifts out after the status byte of a write is not specified: high
    here. transfer() takes one selection's bytes and returns its answer."""

    def __init__(self):
        self.config = bytearray(H("6c00442020e7e7e7e7e7"))
        self.tx_address = bytearray(H("e7e7e7e7"))
        self.tx_payload, self.rx_payload = bytearray(32), bytearray(32)
        self.am = self.dr = 0

    def received(self, payload):
        self.rx_payload[:len(payload)] = payload
        self.am = self.dr = 1

    def transfer(self, sent):
        cmd, data = sent[0], bytes(sent[1:])
        out = bytes([self.am << 7 | self.dr << 5])
        at = cmd & 0x0F
        if cmd >> 4 == 0x0:
            self.config[at:at + len(data)] = data[:10 - at]
        elif cmd >> 4 == 0x1:
            out += self.config[at:at + len(data)]
        elif cmd == 0x20:
            self.tx_payload[:len(data)] = data
        elif cmd == 0x21:
            out += self.tx_payload[:len(data)]
        elif cmd == 0x22:
            self.tx_address[:len(data)] = data
        elif cmd == 0x23:
            out += self.tx_address[:len(data)]
        elif cmd == 0x24:
            out += self.rx_payload[:len(data)]
            if len(data) >= self.config[3] & 0x3F:  # RX_PW bytes clocked out
                self.am = self.dr = 0
        elif cmd >> 4 == 0x8:
            self.config[0] = data[0]
            self.config[1] = (self.config[1] & 0xF0) | (cmd & 0x0F)
        return out


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_nrf905(dut):
    """An nRF905 radio on the SPI controller, set up as a driver does in
    standby: the whole RF configuration written (channel 108 at 433 MHz,
    +10 dBm, 4-byte addresses and payloads, its own address, 16-bit CRC,
    16 MHz crystal) and its first two bytes read back, the TX address and
    a payload written; then a packet that has arrived is read out, and the
    TX payload read back. The part is written from its product
    specification. sigrok's nRF905 decoder must read every instruction,
    the status byte the part sends with each, and every register field.
    (CHANNEL_CONFIG is left out: the decoder's handler for it adds a tuple
    to an integer and stops.)"""
    radio = Nrf905()
    sent = [H("00") + H("6c0c440404c0ffee02d8"), H("10") + bytes(2), H("22c0ffee01"), H("2048692100")]
    transfers = [(s, radio.transfer(s)) for s in sent]
    radio.received(b"ACK!")
    for s in [H("24") + bytes(4), H("21") + bytes(4)]:
        transfers.append((s, radio.transfer(s)))
    # Read back: the two configuration bytes, the packet with AM and DR
    # set, and the payload with both clear again.
    assert [reply for _, reply in transfers] == [
        H("00"), H("006c0c"), H("00"), H("00"), H("a0") + b"ACK!", H("0048692100")]
    trace = await spi_device_session(dut, transfers)
    if sigrok.extra_available():
        stack = SPI_BUS + ",nrf905"
        found = trace.decode(stack, "nrf905", extra=True)
        no_change = "STAT = AM = 0 | DR = 0"
        band = ("CFG_REG[0x1] -> AUTO_RETRAN = 0 (No retransmission) | RX_RED_PWR = 0 (Normal operation)"
                " | PA_PWR = 3 (+10 dBm) | HFREQ_PLL = 0 (433 MHz) | CH_NO_8 = 0")
        want = ["CMD: W_CONFIG (WC)", no_change, "CFG_REG[0x0] -> CH_NO = 108", band,
                "CFG_REG[0x2] -> TX_AFW (TX addr width) = 4 | RX_AFW (RX addr width) = 4",
                "CFG_REG[0x3] -> RW_PW (RX payload width) = 4", "CFG_REG[0x4] -> TX_PW (TX payload width) = 4",
                "CFG_REG[0x5] -> RX_ADDR_0 = 192", "CFG_REG[0x6] -> RX_ADDR_1 = 255",
                "CFG_REG[0x7] -> RX_ADDR_2 = 238", "CFG_REG[0x8] -> RX_ADDR_3 = 2",
                "CFG_REG[0x9] -> CRC_MODE = 1 (16 CRC check bit) | CRC_EN = 1 (Enabled) | XOR = 3 (16 MHz)"
                " | UP_CLK_EN = 0 (No external clock signal avail.) | UP_CLK_FREQ = 0 (4 MHz)",
                "CMD: R_CONFIG (RC)", no_change, "CFG_REG[0x0] -> CH_NO = 108", band,
                "CMD: W_TX_ADDRESS (WTA)", no_change, "Write TX addr: C0 FF EE 01",
                "CMD: W_TX_PAYLOAD (WTP)", no_change, "Write TX payload.: 48 69 21 00",
                "CMD: R_RX_PAYLOAD (RRP)", "STAT = AM = 1 | DR = 1", "Read RX payload: 41 43 4B 21",
                "CMD: R_TX_PAYLOAD (RTP)", no_change, "Read TX payload: 48 69 21 00"]
        assert texts(found) == want, texts(found)
        # MISO held high through the packet: not what the part sent.
        a, b = next((a, b) for a, b, text in found if text == "Read RX payload: 41 43 4B 21")
        wrong = texts(trace.forced("miso", a, b, 1).decode(stack, "nrf905", extra=True))
        assert wrong == [t.replace("41 43 4B 21", "FF FF FF FF") for t in want], wrong


class SpiPart:
    """A part on the SPI controller's pins (P0 SCK, P1 MOSI, P2 MISO, P3
    CS_N with a pull-up) that takes MOSI as SCK rises and shifts MISO out
    as SCK falls, most significant bit first, its first bit as CS_N falls.
    A subclass says what it does: selected() gives the bytes it shifts out
    from the fall of CS_N, rose(mosi) and fell() are told each edge of
    SCK, deselected() the rise of CS_N, and pins() every cycle. MISO is high when it has nothing
    to send. It counts SCK's edges in a selection, notes SCK's level as
    CS_N falls, and keeps SCK's high and low times and its period, in ns.
    Nothing is lost if it is stopped while the pins stand still."""

    def __init__(self, dut):
        self.dut, self.highs, self.lows, self.periods = dut, [], [], []
        self.was_cs, self.was_sck, self.miso = 1, 0, 1

    def selected(self):
        return b""

    def rose(self, mosi):
        pass

    def fell(self):
        pass

    def deselected(self):
        pass

    def pins(self, out, oe, cs):
        pass

    async def run(self):
        dut = self.dut
        while True:
            await FallingEdge(dut.clk)  # mid-cycle: chip outputs have settled
            self.now = get_sim_time("ns")
            out, oe = int(dut.uio_out.value), int(dut.uio_oe.value)
            sck, mosi = out & oe & 1, (out >> 1) & 1
            cs = (out >> 3) & 1 if (oe >> 3) & 1 else 1
            self.pins(out, oe, cs)
            if self.was_cs and not cs:
                self.sck_at_select, self.rises, self.falls = sck, 0, 0
                self.edge = self.rise = None
                self.bits = [(b >> k) & 1 for b in self.selected() for k in range(7, -1, -1)]
                self.miso = self.bits.pop(0) if self.bits else 1
            elif not cs and sck != self.was_sck:
                if self.edge is not None:
                    (self.highs if self.was_sck else self.lows).append(self.now - self.edge)
                self.edge = self.now
                if sck:
                    if self.rise is not None:
                        self.periods.append(self.now - self.rise)
                    self.rise, self.rises = self.now, self.rises + 1
                    self.rose(mosi)
                else:
                    self.falls += 1
                    self.fell()
                    self.miso = self.bits.pop(0) if self.bits else 1
            elif cs and not self.was_cs:
                self.deselected()
            if cs:
                self.miso = 1
            dut.uio_in.value = (int(dut.uio_in.value) & ~4) | (self.miso << 2)
            self.was_cs, self.was_sck = cs, sck


def spi_slow_start(chip, half, out_count=3):
    """The SPI controller of spi_controller.hex, mode 0, a bit taking
    2 * half + 9 cycles. With out_count 4, every MOV of the firmware also
    drives pin 4 low, which it does only while the host makes that pin an
    output."""
    chip.stop()
    chip.load(firmware("spi_controller"))
    chip.configure(set_base=0, set_count=1, out_base=1, out_count=out_count, in_base=2)
    chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL, 3: pe.PUSH_PULL})
    chip.run()
    chip.push(half)


def spi_slow_transfer(chip, data):
    """One selection on spi_slow_start's controller: [data] out, the bytes
    read back in."""
    words = []
    for i, b in enumerate(data):
        chip.push(pe.rev8(b) | (int(i == len(data) - 1) << 8))
        if i >= FIFO_DEPTH - 1:
            words.append(chip.pop())
    while len(words) < len(data):
        words.append(chip.pop())
    return bytes(pe.rev8(w & 0xFF) for w in words)


def spi_part_trace(dut):
    """The SPI controller's pins as SpiPart sees them, for sigrok."""
    return sigrok.Trace(dut, {
        "sck": lambda: int(dut.uio_out.value) & int(dut.uio_oe.value) & 1,
        "mosi": lambda: (int(dut.uio_out.value) >> 1) & 1,
        "miso": lambda: (int(dut.uio_in.value) >> 2) & 1,
        "cs": lambda: (int(dut.uio_out.value) >> 3) & 1 if (int(dut.uio_oe.value) >> 3) & 1 else 1,
    })


def selection_rises(trace, n):
    """The samples at which SCK rises in the [n]th selection, from 0."""
    a, b = trace.low_pulses("cs")[n]
    return [t for t, v in trace.level("sck") if v == 1 and a < t < b]


class Ad5626(SpiPart):
    """An AD5626 12-bit DAC, from its data sheet: while CS is low each
    rising SCLK edge shifts SDIN into a 12-bit input register, MSB first,
    so the first four bits of a 16-bit word are pushed out the far end. A
    falling edge of LDAC (pin 4, pulled up) while CS is high copies the
    input register to the DAC register; the output is 1 mV a code, 0 to
    4.095 V. Data must not be clocked in while LDAC is low. CLR is tied
    high."""

    def __init__(self, dut):
        super().__init__(dut)
        self.input, self.dac, self.ldac, self.loads, self.clocked_in_load = 0, 0, 1, [], False

    def rose(self, mosi):
        self.input = ((self.input << 1) | mosi) & 0xFFF
        self.clocked_in_load |= not self.ldac

    def pins(self, out, oe, cs):
        ldac = (out >> 4) & 1 if (oe >> 4) & 1 else 1
        if self.ldac and not ldac:
            assert cs, "LDAC fell while CS was low"
            self.dac = self.input
            self.loads.append(self.dac)
        self.ldac = ldac


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_ad5626(dut):
    """An AD5626 DAC on the SPI controller: two codes written as 16-bit
    words, each moved to the output by a pulse on LDAC once CS is high, as
    the data sheet's microcontroller example does. LDAC is pin 4, which
    every MOV of the firmware holds low once OUT spans four pins: the host
    makes it an output for the pulse and lets it go, and a pull-up holds it
    high meanwhile. The part is written from its data sheet. sigrok's
    AD5626 decoder must read each voltage."""
    await reset(dut)
    dut.dev_mode.value = 0
    dac = Ad5626(dut)
    cocotb.start_soon(dac.run())
    trace = spi_part_trace(dut)
    chip = pe.Chip(sim_port(dut))
    codes, outputs = [0x7D0, 0xABC], []
    spi_pins = {0: pe.PUSH_PULL, 1: pe.PUSH_PULL, 3: pe.PUSH_PULL}

    @bridge
    def start():
        spi_slow_start(chip, 0, out_count=4)

    @bridge
    def write(code):
        spi_slow_transfer(chip, code.to_bytes(2, "big"))
        chip.set_pin_modes({**spi_pins, 4: pe.PUSH_PULL})  # LDAC low
        chip.set_pin_modes(spi_pins)  # and high again

    await start()
    for code in codes:
        await write(code)
        outputs.append(dac.dac)
    await ClockCycles(dut.clk, 200)
    trace.stop()
    assert dac.loads == codes and outputs == codes and not dac.clocked_in_load, (dac.loads, outputs)
    assert min(dac.highs + dac.lows) >= 30, (min(dac.highs), min(dac.lows))  # ns, tCH and tCL
    if sigrok.extra_available():
        stack = SPI_BUS + ",ad5626"
        found = trace.decode(stack, "ad5626", extra=True)
        assert texts(found) == ["2.000V", "2.748V"], texts(found)
        # MOSI held high for the first word's bit 11, its 5th clock: 2.000 V
        # becomes 4.048 V.
        at = selection_rises(trace, 0)[4]
        wrong = texts(trace.forced("mosi", at - 2, at + 2, 1).decode(stack, "ad5626", extra=True))
        assert wrong == ["4.048V", "2.748V"], wrong


class Ad7920(SpiPart):
    """An AD7920 12-bit ADC, from its data sheet: the input is sampled as
    CS falls, which also puts out the first of four leading zeros; the
    rest, then the 12 bits MSB first, follow on SCLK's falling edges, and
    a conversion needs 16 of them. CS taken high after the second falling
    edge and before the tenth puts the part in power-down. The input range
    is 0 V to VDD, straight binary, VDD / 4096 a code. A conversion begun
    in power-down is a dummy one, not modelled here."""

    VDD = 3.3

    def __init__(self, dut, inputs):
        super().__init__(dut)
        self.inputs, self.mode, self.log = list(inputs), "normal", []

    def selected(self):
        assert self.mode == "normal", "a conversion begun in power-down"
        self.code = min(4095, int(self.inputs.pop(0) / self.VDD * 4096 + 1e-9))
        return self.code.to_bytes(2, "big")

    def deselected(self):
        if 2 <= self.falls < 10:
            self.mode = "power-down"
            self.log.append("power-down")
        elif self.falls >= 16:
            self.log.append(self.code)


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_ad7920(dut):
    """An AD7920 ADC on the SPI controller at 78 kHz: two conversions,
    16 clocks each, read as two bytes; then a selection of one byte, whose
    CS rising between the second and tenth falling clock edges puts the
    part in power-down. The part is written from its data sheet, VDD 3.3 V.
    sigrok's AD79x0 decoder must read each conversion as complete, with
    its voltage, and the power-down. (The decoder counts the clocks from
    the time CS is low over the first bit's length, so SCK must not pause
    between the bytes: a byte must outlast the host's next push, which a
    half-period word of 60 gives with room to spare.)"""
    await reset(dut)
    dut.dev_mode.value = 0
    adc = Ad7920(dut, [1.65, 0.825, 2.0])
    cocotb.start_soon(adc.run())
    trace = spi_part_trace(dut)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def convert():
        spi_slow_start(chip, 60)
        return [spi_slow_transfer(chip, bytes(n)) for n in (2, 2, 1)]

    read = await convert()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    assert read == [H("0800"), H("0400"), H("09")], [r.hex() for r in read]
    assert adc.log == [2048, 1024, "power-down"], adc.log
    # 10 kHz to 5 MHz, high and low each 40% of the period or more.
    period = min(adc.periods)
    assert 200 <= period and max(adc.periods) <= 100_000, adc.periods
    assert max(adc.periods) - period <= 500, adc.periods  # SCK never waited on the host
    assert min(adc.highs + adc.lows) >= 0.4 * period, (min(adc.highs), min(adc.lows), period)
    if sigrok.extra_available():
        stack = SPI_BUS + ",ad79x0:vref=3.3"
        found = trace.decode(stack, "ad79x0", extra=True)
        conversion = ["Normal Mode", "Complete conversion"]
        want = conversion + ["1.650403V"] + conversion + ["0.825201V"] + ["Power Down Mode", "Invalid data"]
        assert texts(found) == want, texts(found)
        # MISO held high for the first result's bit 10, its 6th clock: code
        # 2048 becomes 3072.
        at = selection_rises(trace, 0)[5]
        wrong = texts(trace.forced("miso", at - 2, at + 2, 1).decode(stack, "ad79x0", extra=True))
        assert wrong == conversion + ["2.475604V"] + want[3:], wrong


class Ltc2422(SpiPart):
    """An LTC2422 two-channel 20-bit ADC, from its data sheet, in external
    serial clock mode (SCK low as CS falls) and single-cycle operation.
    Its conversions alternate between CH0 and CH1, the first after power-up
    on CH0. While CS is low SDO gives EOC, low once the conversion is done,
    and the rest of the 24-bit word follows on SCK's falling edges: the
    channel, SIG, EXR and 20 bits, VREF / 2^20 a code, offset so that 0 V
    is 0x200000 with SIG high (two's complement below 0 V). The 24th
    falling edge starts the next conversion and SDO goes high, until the
    conversion is done, at most 163.44 ms later with the internal
    oscillator. SCK may run to 2 MHz, high and low 250 ns or more."""

    VREF, T_CONV = 2.5, 163_440_000  # V, ns

    def __init__(self, dut, inputs):
        super().__init__(dut)
        self.inputs, self.channel, self.done_at, self.log = inputs, 0, 0, []
        self.result = self.convert(0)  # powered up long ago

    def convert(self, channel):
        code = round(self.inputs[channel] / self.VREF * 2**20)
        return max(-(2**17), min(code, 2**20 + 2**17))  # -0.125 to 1.125 VREF

    def selected(self):
        assert self.sck_at_select == 0, "SCK high as CS fell: internal SCK mode"
        self.busy = self.now < self.done_at
        if self.busy:
            return b""  # EOC high
        return ((self.channel << 22) | ((self.result + 2**21) & 0x3FFFFF)).to_bytes(3, "big")

    def fell(self):
        if self.falls == 24 and not self.busy:
            self.log.append((self.channel, self.result))
            self.channel ^= 1
            self.result, self.done_at = self.convert(self.channel), self.now + self.T_CONV


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_ltc2422(dut):
    """An LTC2422 ADC on the SPI controller at 1.1 MHz: the result of
    CH0 read, the next conversion (CH1) waited for, and read. The part is
    written from its data sheet, VREF 2.5 V, CH0 at half of it and CH1 at
    -VREF / 16. sigrok's LTC242x decoder must read each voltage on its
    channel's row. (Nothing moves on the pins for the 164 ms of the second
    conversion: the chip's clock is stopped meanwhile, which only spares
    the simulator.)"""
    clock = await reset(dut)
    dut.dev_mode.value = 0
    adc = Ltc2422(dut, {0: 1.25, 1: -0.15625})
    cocotb.start_soon(adc.run())
    trace = spi_part_trace(dut)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def start():
        spi_slow_start(chip, 0)

    @bridge
    def read():
        return spi_slow_transfer(chip, bytes(3))

    await start()
    first = await read()
    await ClockCycles(dut.clk, 20)
    clock.stop()
    await Timer(164, unit="ms")
    clock.start()
    second = await read()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    assert [first, second] == [H("280000"), H("5f0000")], (first.hex(), second.hex())
    assert adc.log == [(0, 2**19), (1, -(2**16))], adc.log
    assert min(adc.highs + adc.lows) >= 250 and min(adc.periods) >= 500, (adc.highs, adc.lows)
    if sigrok.extra_available():
        stack = SPI_BUS + ",ltc242x:vref=2.5"

        def rows(t):  # what the decoder puts on each channel's row
            return [texts(t.decode(stack, "ltc242x=" + row, extra=True)) for row in ("ch0_voltage", "ch1_voltage")]

        assert texts(trace.decode(stack, "ltc242x", extra=True)) == ["1.250001V", "-0.156250V"]
        assert rows(trace) == [["1.250001V"], ["-0.156250V"]], rows(trace)
        # MISO held high for the first word's channel bit, its 2nd clock:
        # the CH0 reading moves to CH1's row.
        at = selection_rises(trace, 0)[1]
        assert rows(trace.forced("miso", at - 2, at + 2, 1)) == [[], ["1.250001V", "-0.156250V"]]


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_ws2812(dut):
    """The WS2812 driver that was written blind (examples/ws2812), on the
    chip, with its own host-side encoder: two LEDs' colours. sigrok's WS281x
    decoder must read both from the pin."""
    import importlib.util
    spec = importlib.util.spec_from_file_location(
        "ws2812_host", os.path.join(os.path.dirname(__file__), "..", "examples", "ws2812", "host.py"))
    encoder = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(encoder)
    await reset(dut)
    # The strip's data input has no pull-up: low until the chip drives it.
    trace = sigrok.Trace(dut, {"din": lambda: int(dut.uio_out.value) & int(dut.uio_oe.value) & 1})
    chip = pe.Chip(sim_port(dut))
    leds = [(0xFF, 0x80, 0x00), (0x00, 0x40, 0xFF)]  # red, green, blue each

    @bridge
    def light():
        # The whole frame queued before the thread starts, so no bit waits
        # on the host.
        misc.Ws2812Tx(chip, firmware("ws2812"), first=encoder.encode([leds]))

    await light()
    await ClockCycles(dut.clk, 8000)
    trace.stop()
    if sigrok.available():
        def colours(found):
            return [text for text in texts(found) if text.startswith("#")]

        found = trace.decode("rgb_led_ws281x:din=din", "rgb_led_ws281x")
        assert colours(found) == ["#ff8000", "#0040ff"], texts(found)
        # The line held high through one bit time of the second LED: not
        # its colour.
        a, b = next((a, b) for a, b, text in found if text == "#0040ff")
        wrong = colours(trace.forced("din", a + 26, a + 39, 1).decode("rgb_led_ws281x:din=din", "rgb_led_ws281x"))
        assert wrong[:1] == ["#ff8000"] and "#0040ff" not in wrong, wrong


# --- Step and direction, a sensor's pulse lengths, audio frames, a DAC ----------

@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_stepper_motor(dut):
    """Step and direction for a stepper driver: a ramp up to speed and back
    down, then a move the other way. Every step must be exactly its period
    after the last, STEP high for two ticks, and DIR settled before the
    first. sigrok's stepper motor decoder follows the position and the
    speed from the two wires."""
    await reset(dut)
    trace = pin_trace(dut, step=0, dir=1)
    chip = pe.Chip(sim_port(dut))
    moves = [(3, 400), (6, 100), (3, 400), (-5, 250)]  # steps, microseconds each

    @bridge
    def play():
        motor = extra.Stepper(chip, firmware("stepper"))
        motor.ramp(moves[:3])
        motor.move(*moves[3])
        return motor.position

    position = await play()
    await ClockCycles(dut.clk, 2_000)
    trace.stop()
    assert position == 7, position
    at = dict(trace.changes)
    step = trace.level("step")
    rises = [t for t, v in step if v == 1][1:]  # [0]: before the pin drives
    falls = [t for t, v in step if v == 0]
    assert {f - r for r, f in zip(rises, falls[1:])} == {20}, "STEP high for two ticks of 1 us"
    names = trace.names
    dirs = [dict(zip(names, at[max(k for k in at if k <= t)]))["dir"] for t in rises]
    assert dirs == [1] * 12 + [0] * 5, dirs
    # Each step its period after the last; a move's first comes six ticks
    # after the last period of the move before has run out.
    want = []
    for i, (n, period) in enumerate(moves):
        want += [period * 10] * (abs(n) - 1)
        if i < len(moves) - 1:
            want.append((period + 6) * 10)
    got = [b - a for a, b in zip(rises, rises[1:])]
    # The host fetches the report before it sends the last move: that gap
    # is the host's.
    assert got[:11] == want[:11] and got[12:] == want[12:], (got, want)
    assert got[11] >= want[11]
    dir_falls = [t for t, v in trace.level("dir") if v == 0]
    # DIR three ticks ahead of the first step, or more: the period comes
    # in the host's second word.
    assert rises[12] - dir_falls[-1] >= 30
    if sigrok.available():
        found = texts(trace.decode("stepper_motor", start=rises[0] - 100))
        positions = [t for t in found if t.endswith(" steps")]
        speeds = [t for t in found if t.endswith(" steps/s")]
        # The decoder writes the position reached at each step when the
        # next one comes.
        up = [f"{k} steps" for k in range(1, 13)]
        down = [f"{k} steps" for k in range(11, 7, -1)]
        assert positions == up + down, positions
        assert speeds[:2] == ["2500 steps/s"] * 2 and speeds[3:8] == ["10000 steps/s"] * 5, speeds
        assert speeds[-4:] == ["4000 steps/s"] * 4, speeds
        # DIR held the other way through the ramp: not those positions.
        wrong = texts(trace.forced("dir", rises[4] - 5, rises[8] - 5, 0)
                      .decode("stepper_motor", start=rises[0] - 100))
        assert [t for t in wrong if t.endswith(" steps")] != positions


class Am2302:
    """An AM2302 on pin 0, from its datasheet: after the host has held the
    line low for 0.8 ms or more and let go, it waits [go] us, answers with
    80 us low and 80 us high, and sends 40 bits, each 50 us low and then
    high for 26 us (a 0) or 70 us (a 1); 50 us low ends them. [present]
    False: it never answers."""

    def __init__(self, dut, humidity, temperature, go=30, present=True):
        self.dut, self.go, self.present = dut, go, present
        data = [humidity >> 8, humidity & 0xFF, temperature >> 8, temperature & 0xFF]
        data.append(sum(data) & 0xFF)
        self.bits = [(b >> k) & 1 for b in data for k in range(7, -1, -1)]
        self.low = 0  # whether the sensor holds the line low
        self.starts = []

    def line(self):
        chip_low = bool(int(self.dut.uio_oe.value) & 1) and not int(self.dut.uio_out.value) & 1
        return 0 if chip_low or self.low else 1

    async def _hold(self, low, us):
        self.low = low
        for _ in range(us):  # the chip reads its own pin: keep it right
            drive_pin(self.dut, 0, self.line())
            await ClockCycles(self.dut.clk, 10)

    async def run(self):
        dut = self.dut
        while True:
            low_for = 0
            while True:
                await ClockCycles(dut.clk, 10)
                now = self.line()
                drive_pin(dut, 0, now)
                if now:
                    if low_for:
                        break
                else:
                    low_for += 1
            self.starts.append(low_for)
            if low_for < 800 or not self.present:
                continue
            await self._hold(0, self.go)
            await self._hold(1, 80)
            await self._hold(0, 80)
            for b in self.bits:
                await self._hold(1, 50)
                await self._hold(0, 70 if b else 26)
            await self._hold(1, 50)
            await self._hold(0, 1)


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_dht22_sensor(dut):
    """The AM2302 / DHT22 reader: a sensor written from the datasheet sends
    65.2 % and -10.1 degrees, and the host must get exactly those; then the
    sensor is taken away, and the host must be told so rather than given a
    reading. sigrok's AM230x decoder reads the same wire: the start pulse
    must be one it accepts, and it must find the same two values."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    sensor = Am2302(dut, humidity=652, temperature=0x8000 | 101)
    running = cocotb.start_soon(sensor.run())
    trace = sigrok.Trace(dut, {"sda": sensor.line})
    chip = pe.Chip(sim_port(dut))
    dht = []

    @bridge
    def read():
        dht.append(extra.Dht(chip, firmware("dht")))
        return dht[0].read()

    @bridge
    def read_again():
        try:
            return dht[0].read()
        except extra.DhtError as e:
            return str(e)

    got = await read()
    await ClockCycles(dut.clk, 5_000)
    sensor.present = False
    again = await read_again()
    trace.stop()
    running.cancel()
    assert got == (65.2, -10.1), got
    assert again == "the sensor stopped answering", again
    assert len(sensor.starts) == 2 and all(1250 <= s <= 1350 for s in sensor.starts), sensor.starts  # us
    if sigrok.available():
        found = trace.decode("am230x")
        results = lambda found: [t for t in texts(found)
                                 if t.startswith(("Humidity", "Temperature", "Checksum"))]
        want = ["Humidity: 65.2 %", "Temperature: -10.1 °C", "Checksum: OK"]
        assert results(found) == want, results(found)
        # A 1's high cut to 30 us on the wire: a different reading, and the
        # checksum says so.
        a, b = next((a, b) for a, b, text in found if text == "Bit: 1")
        wrong = results(trace.forced("sda", b - 400, b, 0).decode("am230x"))
        assert wrong != want and "Checksum: not OK" in wrong, wrong


@cocotb.test(timeout_time=300, timeout_unit="ms")
async def test_qi_packets(dut):
    """Qi: the packets a phone sends its charger, on the level stream
    sender: a signal strength packet and one of four bytes, which end with
    the line at different levels. Every time between changes of the line
    must be a half bit or a whole one, exactly; sigrok's Qi decoder reads
    the bytes, their parities and the checksums."""
    await reset(dut)
    trace = pin_trace(dut, qi=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        qi = extra.Qi(chip, firmware("bitstream"))
        qi.send(0x01, [0x80])
        qi.send(0x28, [0x12, 0x34])
        qi.flush()

    await play()
    await ClockCycles(dut.clk, 60_000)
    trace.stop()
    edges = [t for t, _ in trace.level("qi")][2:]  # [0], [1]: before the pin drives, and its first low
    gaps = [b - a for a, b in zip(edges, edges[1:])]
    # 250 us and 500 us; after each packet a rest of two bit times or more.
    assert {g for g in gaps if g < 10_000} == {2500, 5000}, sorted(set(gaps))
    assert len([g for g in gaps if g >= 10_000]) == 2, sorted(set(gaps))
    if sigrok.available():
        fields = lambda found: [t for t in texts(found) if len(t) > 2 and "bit" not in t]
        found = trace.decode("qi")
        want = ["01", "80", "81", "Signal Strength: 128", "Checksum OK",
                "28", "12", "34", "0e", "Proprietary", "Checksum OK"]
        assert [t for t in texts(found) if "err" in t.lower()] == [], texts(found)
        got = [t for t in texts(found) if t in want or "Checksum" in t or ":" in t]
        assert got == want, got
        # The line held low for one bit time of the message byte, across
        # the change that starts a bit: not that packet.
        a, b = next((a, b) for a, b, text in found if text == "80")
        wrong = texts(trace.forced("qi", a + 6250, a + 11_250, 0).decode("qi"))
        assert "Signal Strength: 128" not in wrong, wrong


@cocotb.test(timeout_time=300, timeout_unit="ms")
async def test_em4100_tag(dut):
    """An EM4100 tag's 64 bits, twice over, on the level stream sender, at
    64 periods of a 125 kHz field to a bit. sigrok's EM4100 decoder, like a
    reader, uses the first pass to find where a bit begins and reads the
    second: there it must find the header, every row and column parity
    right, and the tag's number."""
    await reset(dut)
    trace = pin_trace(dut, data=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        tag = extra.Em4100(chip, firmware("bitstream"))
        tag.send(0x06, 0x001259E3, repeats=2)
        tag.flush()

    await play()
    await ClockCycles(dut.clk, 60_000)
    trace.stop()
    edges = [t for t, _ in trace.level("data")][2:]
    gaps = {b - a for a, b in zip(edges, edges[1:])}
    assert gaps == {2560, 5120}, gaps  # half a bit and a whole one: 256 us, 512 us
    # From EM4100's rules, worked out here: nine ones, ten rows of four
    # bits and their parity, four column parities, a 0; a 1 high then low.
    rows = [[(n >> k) & 1 for k in (3, 2, 1, 0)] for n in (0, 6, 0, 0, 1, 2, 5, 9, 0xE, 3)]
    bits = ([1] * 9 + [b for r in rows for b in r + [sum(r) % 2]]
            + [sum(r[k] for r in rows) % 2 for k in range(4)] + [0])
    want = "".join("10" if b else "01" for b in bits) * 2
    changes = trace.level("data")
    level_at = lambda t: [v for at, v in changes if at <= t][-1]
    got = "".join(str(level_at(edges[0] + 1280 + 2560 * k)) for k in range(256))
    assert got == want
    if sigrok.available():
        found = trace.decode("em4100")
        tags = lambda found: [t for t in texts(found) if t.startswith("Tag")]
        assert tags(found) == ["Tag: 06001259E3"], tags(found)
        start = next(a for a, b, text in found if text.startswith("Tag"))
        assert [t for a, b, t in found if "ERROR" in t and a >= start] == [], texts(found)
        fields = [t for a, b, t in found if a >= start and t.startswith(("Version", "Data"))]
        assert fields == ["Version/customer: 0", "Version/customer: 6"] + [
            f"Data: {d}" for d in "001259E3"], fields
        # The line held low for two bit times of the number: no tag.
        a = next(a for a, b, t in found if a >= start and t == "Data: 5")
        wrong = trace.forced("data", a, a + 10_240, 0).decode("em4100")
        assert tags(wrong) == [], tags(wrong)


@cocotb.test(timeout_time=300, timeout_unit="ms")
async def test_morse(dut):
    """Morse code on the level stream sender, a dot of 0.5 ms: sigrok's
    Morse decoder must read the letters and the words."""
    await reset(dut)
    trace = pin_trace(dut, data=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        key = extra.Morse(chip, firmware("bitstream"), unit_ms=0.5)
        key.send("sos pe 73")
        key.flush()

    await play()
    await ClockCycles(dut.clk, 120_000)
    trace.stop()
    level = trace.level("data")[2:]  # [0], [1]: before the pin drives, and its first low
    marks = [(b[0] - a[0]) // 5000 for a, b in zip(level, level[1:]) if a[1] == 1]
    assert all((b[0] - a[0]) % 5000 == 0 for a, b in zip(level, level[1:]))
    # s o s  p e  7 3
    assert marks == [1, 1, 1, 3, 3, 3, 1, 1, 1, 1, 3, 3, 1, 1, 3, 3, 1, 1, 1, 1, 1, 1, 3, 3], marks
    if sigrok.available():
        decoder = "morse:timeunit=0.0005"
        found = texts(trace.decode(decoder, "morse=word"))
        assert found == ["sos", "pe", "73"], found
        # A dash of the o cut to a dot: not sos.
        start = level[6][0]  # the o's first dash
        assert level[6][1] == 1 and level[7][0] - start == 15_000
        wrong = texts(trace.forced("data", start + 5000, start + 15_000, 0).decode(decoder, "morse=word"))
        assert wrong and wrong[0] != "sos", wrong


@cocotb.test(timeout_time=300, timeout_unit="ms")
async def test_oregon_sensor(dut):
    """An Oregon Scientific THGN800 temperature and humidity sensor's
    version 3 frame on the level stream sender, as its 433 MHz transmitter
    is keyed: channel 1, rolling code 0x3A, battery good, -4.7 C and 63%,
    and the checksum. sigrok's OOK decoder, set as for Oregon's own
    captures, and sigrok's Oregon decoder stacked on it must name the
    sensor and read every field and the checksum."""
    await reset(dut)
    trace = pin_trace(dut, data=0)
    chip = pe.Chip(sim_port(dut))
    #          sensor ID   ch roll   flags temperature sign humidity
    nibbles = [0xF, 8, 2, 4, 1, 3, 0xA, 0, 7, 4, 0, 8, 3, 6, 0]

    @bridge
    def play():
        sensor = extra.OregonV3(chip, firmware("bitstream"))
        sensor.send_cells(extra.OregonV3.cells(nibbles))
        sensor.flush()

    await play()
    await ClockCycles(dut.clk, 200_000)
    trace.stop()
    cell = 2 * 2441  # 2048 cells a second
    level = trace.level("data")[2:]  # [0], [1]: before the pin drives, and its first low
    assert all((b[0] - a[0]) % cell == 0 for a, b in zip(level, level[1:])), level
    if sigrok.extra_available():
        decoder = "ook:data=data,ook_oregon"
        rows = "ook_oregon=field:l2"
        want = ["Oregon v3 Preamble", "Sync", "SensorID: f824", "Ch: 1", "RollingCode: 3a",
                "Flags1: 0", "7", "4", "0", "8", "3", "6", "0", "7", "4",
                "THGN800,THGN801,THGR810 - Temp_Hum", "Ch 1", "Batt OK", "-4.7\u2103",
                "Hum 63%", "Checksum OK Calc 47 Rx 47"]
        found = texts(trace.decode(decoder, rows, extra=True))
        assert found == want, found
        # The first bit of the temperature's units digit sent as a 1: 5, not
        # 4, so -5.7 C and a checksum that no longer matches.
        t = level[0][0] + (24 + 4 + 4 * 9) * 2 * cell
        wrong = trace.forced("data", t, t + cell, 1).forced("data", t + cell, t + 2 * cell, 0)
        wrong = texts(wrong.decode(decoder, rows, extra=True))
        assert "-5.7\u2103" in wrong and "Checksum BAD Calc 48 Rx 47" in wrong, wrong


def sbus_receive(changes, bit):
    """An SBUS input as a flight controller has one, written here from the
    protocol's rules: the line inverted, each byte read at the middle of
    its bits, its even parity and both stop bits checked; a message is the
    bytes between idle gaps longer than a byte, and must be 25 bytes long
    and start with 0x0F and end with 0x00. Returns each message as (the 16
    channels, channel 17, channel 18, frame lost, failsafe)."""
    def logic(t):
        return 1 - [v for at, v in changes if at <= t][-1]
    rises = [t for (t, v), (_, before) in zip(changes[1:], changes) if v == 1 and before == 0]
    messages, current, free_from = [], [], 0
    for t in rises:
        if t < free_from:
            continue  # an edge inside a byte
        if current and t - free_from > 12 * bit:
            messages.append(current)
            current = []
        frame = [logic(t + bit // 2 + k * bit) for k in range(12)]
        data = frame[1:9]
        assert frame[0] == 0 and (sum(data) + frame[9]) % 2 == 0 and frame[10:] == [1, 1], frame
        current.append(sum(b << k for k, b in enumerate(data)))
        free_from = t + 12 * bit
    messages.append(current)
    out = []
    for m in messages:
        assert len(m) == 25 and m[0] == 0x0F and m[24] == 0x00, m
        bits = [(b >> k) & 1 for b in m[1:23] for k in range(8)]
        channels = [sum(bits[11 * c + k] << k for k in range(11)) for c in range(16)]
        out.append((channels,) + tuple((m[23] >> k) & 1 for k in range(4)))
    return out


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_sbus(dut):
    """Futaba SBUS, the serial bus from a radio control receiver to a
    flight controller or servos: one message of sixteen proportional
    channels and the two digital ones. The host hands over the message's
    25 bytes; the firmware makes every character on the wire: the line
    resting low, a start bit high, the 8 bits inverted, the even parity it
    works out itself, inverted, and two stop bits low. Run here at 100
    kbit/s on the 10 MHz clock, 100 clocks a bit (500 at 50 MHz). Every
    change of the line must fall on a bit boundary and the message last
    3 ms, exactly. An SBUS input written here from the protocol's rules
    must read every channel and flag, and sigrok's SBUS decoder, on its
    UART decoder set to invert the line, must read the same."""
    await reset(dut)
    trace = pin_trace(dut, sbus=0)
    chip = pe.Chip(sim_port(dut))
    channels = [992, 1500, 172, 992, 1811, 172, 992, 992, 1200, 800, 992, 992, 992, 992, 992, 2047]

    @bridge
    def play():
        i2c2.SbusTx(chip, firmware("sbus_tx")).send(channels, ch17=True)

    await play()
    await ClockCycles(dut.clk, 3000)  # the last byte, and a rest longer than a character
    trace.stop()
    level = trace.level("sbus")[1:]  # [0]: before the pin drives
    assert level[0][1] == 0 and level[-1][1] == 0  # the line rests low before and after
    first = level[1][0]  # the first start bit
    assert all((t - first) % 100 == 0 for t, _ in level[1:]), [t - first for t, _ in level[1:]]
    # The last change is the fall into the footer's stop bits.
    assert level[-1][0] - first == 298 * 100, level[-1][0] - first
    assert sbus_receive(level, 100) == [(channels, 1, 0, 0, 0)]
    if sigrok.extra_available():
        decoder = ("uart:rx=sbus:baudrate=100000:parity=even:stop_bits=2.0:invert_rx=yes,"
                   "sbus_futaba")
        want = ["0x0f"] + [str(v) for v in channels] + ["1", "0", "0", "0", "0x00"]
        found = trace.decode(decoder, "sbus_futaba", start=level[0][0], extra=True)
        assert texts(found) == want, texts(found)
        # Read as a line that is not inverted, the wire carries no message.
        upright = texts(trace.decode(decoder.replace("invert_rx=yes", "invert_rx=no"),
                                     "sbus_futaba", start=level[0][0], extra=True))
        assert "0x0f" not in upright and not set(want[1:17]) & set(upright), upright
        # Channel 2's first bit (1500's lowest, a 0, so high on the wire)
        # held low, a 1: that byte's parity fails and the decoder gives up
        # the message.
        a = next(a for a, _, text in found if text == "1500")
        wrong = texts(trace.forced("sbus", a, a + 100, 0).decode(
            decoder, "sbus_futaba", start=level[0][0], extra=True))
        assert wrong != want and "Invalid data" in wrong, wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_tdm_audio(dut):
    """TDM audio: frames of four 16-bit samples on one data line, with a
    frame sync pulse one bit ahead of each frame. sigrok's TDM decoder
    reads the three wires and must give every sample to its slot."""
    await reset(dut)
    trace = pin_trace(dut, clock=0, frame=1, data=2)
    chip = pe.Chip(sim_port(dut))
    frames = [[0x8001, 0x1234, 0xFFFF, 0x0000], [0xA5A5, 0x5A5A, 0x7FFE, 0xC003]]

    @bridge
    def play():
        # A last frame of silence clocks out the one before.
        extra.TdmTx(chip, firmware("tdm_tx"), slots=4, bclk_hz=625_000).write(frames + [[0] * 4])

    await play()
    await ClockCycles(dut.clk, 3_000)
    trace.stop()
    clock = trace.level("clock")
    rises = [t for t, v in clock if v == 1][1:]  # [0]: before the pin drives
    at = dict(trace.changes)
    seen = [dict(zip(trace.names, at[max(k for k in at if k <= t)])) for t in rises]
    syncs = [i for i, s in enumerate(seen) if s["frame"]]
    assert [b - a for a, b in zip(syncs, syncs[1:])] == [64, 64], syncs
    bits = [s["data"] for s in seen[syncs[0] + 1:]]
    words = [int("".join(map(str, bits[k:k + 16])), 2) for k in range(0, 128, 16)]
    assert words == frames[0] + frames[1], [hex(w) for w in words]
    if sigrok.available():
        decoder = "tdm_audio:bps=16:channels=4"
        found = trace.decode(decoder)
        want = [f"Channel {k + 1}: {s:04x}" for f in frames for k, s in enumerate(f)]
        assert texts(found)[:8] == want, texts(found)
        # A bit of the second sample held high on the wire: not that sample.
        a, b = found[1][0], found[1][1]
        wrong = texts(trace.forced("data", a, a + (b - a) // 4, 1).decode(decoder))
        assert wrong[1] != want[1] and wrong[0] == want[0], wrong[:3]


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_tlc5620_dac(dut):
    """The TLC5620 quad DAC: four writes whose outputs must change
    together, then one output changed by itself. sigrok's TLC5620 decoder
    reads CLK, DATA, LOAD and LDAC: it must name each DAC, gain and value,
    and report the voltages at each LDAC pulse."""
    await reset(dut)
    trace = pin_trace(dut, clk=0, data=1, load=2, ldac=3)
    chip = pe.Chip(sim_port(dut))
    writes = [(0, 64, False, False), (1, 128, True, False), (2, 255, False, False),
              (3, 1, True, True), (2, 0, False, True)]

    @bridge
    def play():
        dac = extra.Tlc5620(chip, firmware("tlc5620"), tick_ns=200)
        for d, value, double, update in writes:
            dac.write(d, value, double=double, update=update)

    await play()
    await ClockCycles(dut.clk, 500)
    trace.stop()
    # LOAD and LDAC low for three ticks, never together, never with CLK high.
    for name in ("load", "ldac"):
        level = trace.level(name)
        lows = [b[0] - a[0] for a, b in zip(level, level[1:]) if a[1] == 0]
        assert lows == [6] * (5 if name == "load" else 2), (name, lows)
    if sigrok.available():
        decoder = "tlc5620:clk=clk:data=data:load=load:ldac=ldac"
        found = trace.decode(decoder)
        volts = lambda value, double: "%.2fV" % (3.3 * (value / 256) * (2 if double else 1))
        want_fields, want_sets = [], []
        for d, value, double, update in writes:
            want_fields += [f"DAC select: DAC{'ABCD'[d]}", f"Gain: x{2 if double else 1}",
                            f"DAC value: {value}"]
            want_sets.append(f"Setting DAC{'ABCD'[d]} register value to {volts(value, double)}")
        fields = lambda found: [t for t in texts(found) if t.startswith(("DAC select", "Gain", "DAC value"))]
        assert fields(found) == want_fields, fields(found)
        assert [t for t in texts(found) if t.startswith("Setting")] == want_sets, texts(found)
        updates = [t for t in texts(found) if t.startswith("Updating")]
        assert updates == [
            "Updating voltages: DACA=%s DACB=%s DACC=%s DACD=%s"
            % (volts(64, False), volts(128, True), volts(255, False), volts(1, True)),
            "Updating voltages: DACA=%s DACB=%s DACC=%s DACD=%s"
            % (volts(64, False), volts(128, True), volts(0, False), volts(1, True)),
        ], updates
        assert [t for t in texts(found) if "too short" in t] == [], texts(found)
        # DATA held high through the first write: not DAC A at 64.
        a = next(a for a, b, text in found if text == "DAC select: DACA")
        wrong = fields(trace.forced("data", a - 50, a + 200, 1).decode(decoder))
        assert wrong[:3] != want_fields[:3], wrong[:3]


# --- Motion: DShot to an ESC, XY2-100 to a galvo scanner, a caliper's port -------
#
# Judged by decoders the packaged sigrok-cli does not ship (see
# extra_decoders.sh): DShot by one published by hyp0dermik, XY2-100 and the
# caliper by sigrok's own newer source.


def dshot_checksum(value, telemetry):
    """The exclusive or of the nibbles of the 12 bits, from the protocol."""
    v = (value << 1) | int(telemetry)
    return (v ^ (v >> 4) ^ (v >> 8)) & 0xF


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_dshot(dut):
    """DShot600 to an ESC: the handbook's example (throttle 1046), a command
    with the telemetry bit, full throttle and disarm. The host sends 12 bits
    a frame and the chip makes the checksum. A bit is 8 ticks of 2 clocks:
    625 kbit/s at this 10 MHz clock, 4% fast of DShot600, with a 0 high for
    37.5% and a 1 for 75%; at 50 MHz the divider gives DShot600 (10, 4%
    fast) and DShot1200 (5, 4% fast). The decoder (DShot for sigrok, by
    hyp0dermik) calls a bit a 1 past half its period, ends a frame after
    three nominal bit times of low line and checks the checksum. It reads
    the sample rate in start(), which sigrok-cli gives it only from a
    session file, so the trace is converted to one first.

    Bidirectional DShot is left out: the request half is levels inverted
    and the checksum inverted, both within reach, but the ESC answers on
    the same wire 30 us later with 21 bits of GCR at 5/4 the rate, a
    receiver this firmware does not have."""
    await reset(dut)
    trace = pin_trace(dut, din=0)
    chip = pe.Chip(sim_port(dut))
    frames = [(1046, False), (13, True), (2047, False), (0, False)]

    @bridge
    def play():
        esc = motion.Dshot(chip, firmware("dshot"), rate=600)
        for value, telemetry in frames:
            esc.send(value, telemetry)
        return esc.bitrate

    assert await play() == 625_000
    await ClockCycles(dut.clk, 600)
    trace.stop()
    level = trace.level("din")
    rises = [t for t, v in level if v == 1][1:]  # [0]: before the pin drives
    falls = [t for t, v in level if v == 0][1:]
    assert len(rises) == 16 * len(frames), len(rises)
    highs = [f - r for r, f in zip(rises, falls)]
    assert set(highs) == {6, 12}, sorted(set(highs))
    periods = {b - a for k, (a, b) in enumerate(zip(rises, rises[1:])) if k % 16 != 15}
    assert periods == {16}, periods
    # The bits on the wire: the 12 the host sent, then the chip's checksum.
    got = [int("".join("1" if h == 12 else "0" for h in highs[16 * k:16 * k + 16]), 2)
           for k in range(len(frames))]
    want = [(v << 5) | (t << 4) | dshot_checksum(v, t) for v, t in frames]
    assert got == want, [hex(w) for w in got]
    if sigrok.extra_available():
        decoder = "dshot:din=din:dshot_rate=600"
        fields = "dshot=cmd:throttle:checksum:errors"
        frame_texts = texts
        found = trace.decode(decoder, fields, extra=True, srzip=True)
        want_texts = []
        for v, t in frames:
            c = dshot_checksum(v, t)
            want_texts += ["%04d" % v, "Calc CRC: %04d TXed CRC:%04d" % (c, c)]
        assert frame_texts(found) == want_texts, texts(found)
        # The first frame's second bit, a 0, held high to three quarters:
        # a 1, another value, and the checksum no longer agrees.
        a = rises[1]
        wrong = frame_texts(trace.forced("din", a + 6, a + 12, 1).decode(decoder, fields, extra=True, srzip=True))
        assert wrong[0] == "%04d" % (1046 | 0x200) and "CRC INVALID" in wrong[:3], wrong
        assert wrong[-6:] == want_texts[-6:], wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_xy2_100(dut):
    """XY2-100 to a galvanometer scanner: four X and Y positions at the
    standard 2 MHz clock (5 core clocks a bit at 10 MHz; at 50 MHz the
    divider is 5), played from the packet buffer so frames follow with no
    gap. Thread 0 makes CLK, SYNC and X, thread 1 Y, each axis's parity on
    its thread's CRC register. One pin per line here; a real cable is four
    RS-422 pairs (the scanner's status line is not driven or read).
    sigrok's XY2-100 decoder reads one data line at a time: it is run for X
    and for Y. It reports a bit at the rising edge after it, so the last
    frame shows only when another begins: one more point is sent than is
    checked."""
    await reset(dut)
    trace = pin_trace(dut, clk=0, sync=1, x=2, y=3)
    chip = pe.Chip(sim_port(dut))
    points = [(0, 0), (32767, -32768), (-1, 1), (0x1234, -0x5A5A)]

    @bridge
    def play():
        scanner = motion.Xy2100(chip, firmware("xy2_x"), firmware("xy2_y"))
        scanner.play(points + [(0, 0)])
        scanner.wait()

    await play()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    rises = [t for t, v in trace.level("clk") if v == 1][1:]  # [0]: before the pin drives
    assert len(rises) >= 20 * len(points), len(rises)
    periods = {b - a for a, b in zip(rises, rises[1:])}
    assert periods == {5}, f"2 MHz from the first bit to the last: {sorted(periods)}"
    # X, Y and SYNC change only as CLK rises.
    at = dict(trace.changes)
    first = rises[0]
    names = trace.names
    for t, levels in trace.changes:
        if t > rises[-1] + 4:
            break  # after the last frame Y is set to bit 0's level, waiting
        prev = at[max(k for k in at if k < t)] if t > first else None
        if prev is None:
            continue
        moved = [n for n, a, b in zip(names, prev, levels) if a != b and n != "clk"]
        assert not moved or t in rises, (t, moved)
    if sigrok.extra_available():
        def frames(trace, axis):
            found = trace.decode(f"xy2-100:clk=clk:sync=sync:data={axis}",
                                 "xy2-100=type:parity:position:warning", extra=True)
            return texts(found)

        for k, axis in enumerate(("x", "y")):
            want = []
            for p in points:
                want += ["16 bit Position Frame", "OK", "%d" % p[k]]
            assert frames(trace, axis) == want, (axis, frames(trace, axis))
        # X held high through bit 4 of the first frame: position 0x4000
        # with the parity wrong, and Y untouched.
        a = rises[4]
        wrong = trace.forced("x", a, a + 5, 1)
        assert frames(wrong, "x")[:4] == ["Parity error", "16 bit Position Frame", "NOK", "16384"] \
            or frames(wrong, "x")[:4] == ["16 bit Position Frame", "NOK", "16384", "Parity error"], \
            frames(wrong, "x")
        assert frames(wrong, "y") == frames(trace, "y")


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_caliper(dut):
    """The chip as a digital caliper: three readings, 12.34 mm, -0.5 mm and
    0.5005 in, each a 24-bit packet with a bit of 12.8 us (CLKDIV 16; 81 at
    50 MHz gives 12.96 us, the 77 kHz clock of real calipers). The host
    gives the reading in counts, its sign and its unit; the chip places
    them. sigrok's caliper decoder reads DATA as CLK rises, 16 bits of
    reading, the sign in bit 20 and inches in bit 23, and divides by 100 or
    2000."""
    await reset(dut)
    trace = pin_trace(dut, clk=0, data=1)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        caliper = motion.Caliper(chip, firmware("caliper"))
        caliper.send(12.34)
        caliper.send(-0.5)
        caliper.send(0.5005, inches=True)

    await play()
    await ClockCycles(dut.clk, 28_000)
    trace.stop()
    rises = [t for t, v in trace.level("clk") if v == 1][1:]  # [0]: before the pin drives
    assert len(rises) == 72, len(rises)
    for k in range(3):
        bits = rises[24 * k:24 * k + 24]
        assert {b - a for a, b in zip(bits, bits[1:])} == {128}, k
        if k:
            assert bits[0] - rises[24 * k - 1] >= 64 * 128, "64 bit times of rest"
    if sigrok.extra_available():
        found = trace.decode("caliper", extra=True)
        want = ["12.34mm", "-0.5mm", "0.5005in"]
        assert texts(found) == want, texts(found)
        # DATA held low through the second packet's sign bit: not negative.
        a = rises[24 + 20]
        wrong = texts(trace.forced("data", a - 30, a + 30, 0).decode("caliper", extra=True))
        assert wrong == ["12.34mm", "0.5mm", "0.5005in"], wrong


class I3cTargetModel:
    """An I3C target on the SDA and SCL lines, from the MIPI I3C Basic
    specification, written apart from the OCaml one in sim/test_i3c.ml. It
    looks at the lines once a cycle and decides what to put on SDA,
    taking a bit as SCL rises and changing its own SDA only after SCL
    falls. It ACKs the broadcast address 0x7E/W, takes the CCC after it
    with its T bit checked for odd parity (RSTDAA forgets the dynamic
    address, ENTDAA starts address assignment until STOP), answers 0x7E/R
    in ENTDAA while it has no address by sending its provisioned ID, BCR and
    DCR (64 bits, giving way if another target sends a 0 where it sends a
    1) and ACKs the dynamic address that follows if its parity bit makes the
    ones odd. At its dynamic address a write's first byte sets a pointer
    into eight bytes of memory and the bytes after it are stored there; a
    read sends from the pointer, T = 1 while another byte is left, then
    T = 0; after T = 1 it stops if SDA is low as SCL falls. Anything else
    found on the wires is put in [errors]."""

    def __init__(self, pid, bcr, dcr, memory):
        self.bits64 = [(pid >> (47 - k)) & 1 for k in range(48)] + \
            [(bcr >> (7 - k)) & 1 for k in range(8)] + [(dcr >> (7 - k)) & 1 for k in range(8)]
        self.mem, self.ptr, self.da = list(memory), 0, None
        self.scl, self.sda, self.pull = 1, 1, 0
        self.state, self.bits, self.entdaa = "off", [], False
        self.log, self.errors = [], []

    def _value(self):
        return int("".join(map(str, self.bits)), 2) if self.bits else 0

    def step(self, scl, sda, chip_sda_moved):
        if scl != self.scl:
            if chip_sda_moved:
                self.errors.append("the controller moved SDA as SCL moved")
            self.sda = sda
            (self._rise if scl else self._fall)()
        elif scl and sda != self.sda:
            self.sda = sda
            self._condition(stop=bool(sda))
        self.scl, self.sda = scl, sda

    def _condition(self, stop):
        ok = self.state in ("off", "ignore", "ended") or (
            self.state in ("address", "rx") and len(self.bits) <= 1)
        if self.state == "tx" and self.k == 8 and self.more and not stop:
            self.log.append(("read ended by the controller", self.sent))
        elif not ok:
            self.errors.append(("STOP" if stop else "START") + " in state " + self.state)
        self.pull, self.bits = 0, []
        if stop:
            self.state, self.entdaa = "off", False
        else:
            self.state = "address"

    def _rise(self):
        st = self.state
        if st in ("address", "dynamic") and len(self.bits) < 8:
            self.bits.append(self.sda)
        elif st == "rx":
            if len(self.bits) < 8:
                self.bits.append(self.sda)
            else:
                byte = self._value()
                if (bin(byte).count("1") + self.sda) % 2 == 0:
                    self.errors.append("parity error after 0x%02x" % byte)
                self._take(byte)
                self.bits = []
        elif st == "tx" and self.k == 8 and self.more:
            self.pull = 0  # T = 1: let go, so the controller may end the read
        elif st == "tx" and self._bit() and not self.sda:
            self.errors.append("SDA low while the target sends a 1")
        elif st == "id" and self.bits64[self.k] and not self.sda:
            self.state, self.pull = "ignore", 0  # a lower ID won

    def _bit(self):
        return (self.byte >> (7 - self.k)) & 1 if self.k < 8 else int(self.more)

    def _drive(self):
        self.pull = 1 - self._bit()

    def _next_byte(self):
        self.byte, self.k = self.mem[self.ptr], 0
        self.more = self.ptr < len(self.mem) - 1
        self.ptr = min(self.ptr + 1, len(self.mem) - 1)
        self.sent += 1
        self._drive()

    def _fall(self):
        st = self.state
        if st == "address" and len(self.bits) == 8:
            a = self._value()
            address, read = a >> 1, a & 1
            if a == 0xFC:
                ack, self.after = 1, ("rx", "ccc")
            elif a == 0xFD and self.entdaa and self.da is None:
                ack, self.after = 1, ("id", None)
            elif self.da is not None and address == self.da:
                ack, self.after = 1, ("tx", None) if read else ("rx", "pointer")
            else:
                ack, self.after = 0, ("ignore", None)
            self.pull, self.state = ack, "ninth"
        elif st == "ninth":
            self.pull, self.bits = 0, []
            self.state, self.kind = self.after
            if self.state == "tx":
                self.sent = 0
                self._next_byte()
            elif self.state == "id":
                self.k = 0
                self.pull = 1 - self.bits64[0]
        elif st == "tx":
            if self.k < 8:
                self.k += 1
                self._drive()
            elif not self.more:
                self.pull, self.state = 0, "ended"
                self.log.append(("read ended by the target", self.sent))
            else:
                self._next_byte()
        elif st == "ended":
            self.errors.append("a clock after the target ended its read")
        elif st == "id":
            self.k += 1
            if self.k == 64:
                self.pull, self.state, self.bits = 0, "dynamic", []
            else:
                self.pull = 1 - self.bits64[self.k]
        elif st == "dynamic" and len(self.bits) == 8:
            v = self._value()
            ok = bin(v).count("1") % 2 == 1
            if ok:
                self.da = v >> 1
                self.log.append(("dynamic address", self.da))
            else:
                self.errors.append("parity error in the dynamic address")
            self.pull, self.state, self.after = int(ok), "ninth", ("ignore", None)

    def _take(self, byte):
        if self.kind == "ccc":
            self.log.append(("CCC", byte))
            if byte == 0x06:
                self.da = None
            elif byte == 0x07:
                self.entdaa = True
            self.kind = "ccc data"
        elif self.kind == "pointer":
            self.ptr, self.kind = byte % len(self.mem), "data"
        elif self.kind == "data":
            self.mem[self.ptr] = byte
            self.log.append(("write", self.ptr, byte))
            self.ptr = min(self.ptr + 1, len(self.mem) - 1)


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_i3c(dut):
    """An I3C SDR controller, at 2 MHz (CLKDIV 1, a tick of 100 ns; at 50
    MHz the same rate is CLKDIV 5), with one target written from the
    specification: RSTDAA, ENTDAA giving it dynamic address 0x09, a write
    of three bytes, a register read the controller ends after two bytes
    in a T bit of 1, and one the target ends with T = 0 after two of the
    four asked for. SDA is open-drain throughout (the chip cannot switch a
    pin's drive mode inside a frame), so the frame keeps to the
    specification's open-drain timing.

    The I3C decoder from sigrok's extra decoders (i3c_ext) reads the
    wires and must give the frames back exactly: START, the addresses with
    ACK or NAK, the CCC bytes with their parity bits, the 64 bits of ENTDAA
    as eight bytes, the dynamic address byte, data written with its T bit
    as parity, data read with its T bit as CONT or ABORT, repeated START
    and STOP. It needs no sample rate and has no timing checks; it tells
    I3C from I2C by what follows 0x7E. Two things in what it shows are its
    own. It recognises ENTDAA only in the first round after the CCC (its
    detector, pd.py lines 589-590 and 624-630, is armed by the CCC byte
    and disarmed after one round of eight bytes), so with two targets the
    second would be decoded as an ordinary read; hence one target here,
    and several in the model test. And after ENTDAA's eight bytes it
    labels the dynamic address byte 'Data write' and the target's ACK
    after it 'Par0' (pd.py line 361 marks what follows as a write); the
    waveform there is the specification's: seven address bits, the parity
    bit, then the target's ACK. It also holds each annotation until the
    next edge on either line, so the recording is given one more falling
    edge of SCL after the last STOP, which it takes for nothing, and its
    annotations are put in order of where they start."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    pid, bcr, dcr = 0x04A6_1234_5678, 0x06, 0x44
    target = I3cTargetModel(pid, bcr, dcr, [0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x77, 0x88])
    last = {"chip": 1}

    def chip_sda():
        return 0 if (int(dut.uio_oe.value) & 1) and not (int(dut.uio_out.value) & 1) else 1

    def scl():
        return (int(dut.uio_out.value) >> 1) & 1 if (int(dut.uio_oe.value) >> 1) & 1 else 1

    # What the target puts on SDA, a cycle after it decides: it holds its
    # old bit for that long after SCL falls, as a target's data hold time
    # lets it, and a recording taken once a cycle can see the order.
    held = {"pull": 0, "next": 0}

    def sda():
        return chip_sda() & (1 - held["pull"])

    async def wires():
        while True:
            await FallingEdge(dut.clk)
            held["pull"] = held["next"]
            mine = chip_sda()
            target.step(scl(), sda(), mine != last["chip"])
            last["chip"] = mine
            held["next"] = target.pull
            dut.uio_in.value = 0xFE | sda()

    trace = sigrok.Trace(dut, {"scl": scl, "sda": sda})
    bus = cocotb.start_soon(wires())
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        i3c = i3c_protocols.I3c(chip, firmware("i3c"))
        reset_ack = i3c.rstdaa()
        assigned = i3c.entdaa([0x09, 0x0A])
        wrote = i3c.write(0x09, [0x02, 0xA5, 0x3C])
        return (reset_ack, assigned, wrote, i3c.write_read(0x09, [0x02], 2),
                i3c.write_read(0x09, [0x06], 4))

    reset_ack, assigned, wrote, read1, read2 = await session()
    await ClockCycles(dut.clk, 100)
    trace.stop()
    bus.cancel()
    assert reset_ack and wrote, (reset_ack, wrote)
    assert assigned == [(pid, bcr, dcr, 0x09, True)], assigned
    assert (read1, read2) == ([0xA5, 0x3C], [0x77, 0x88]), (read1, read2)
    assert target.errors == [], target.errors
    assert target.da == 0x09 and target.mem[2:4] == [0xA5, 0x3C], (target.da, target.mem)
    assert target.log == [("CCC", 0x06), ("CCC", 0x07), ("dynamic address", 0x09),
                          ("write", 2, 0xA5), ("write", 3, 0x3C),
                          ("read ended by the controller", 2),
                          ("read ended by the target", 2)], target.log
    if sigrok.extra_available():
        decoder = "i3c:scl=scl:sda=sda"
        rows = "i3c=addr-data"
        found = sorted(trace.decode(decoder, rows, then_fall="scl", extra=True))
        par = lambda b: "Par%d" % i3c_protocols.I3c.odd_parity(b)
        da_byte = (0x09 << 1) | i3c_protocols.I3c.odd_parity(0x09, 7)
        ident = [(pid >> s) & 0xFF for s in range(40, -8, -8)] + [bcr, dcr]
        want = (["Start", "Address write: 7E", "ACK", "CONT", "Data write: 06", par(0x06), "Stop"]
                + ["Start", "Address write: 7E", "ACK", "CONT", "Data write: 07", par(0x07),
                   "Start repeat", "Address read: 7E", "ACK", "CONT"]
                + ["ENTDAA read: %02X" % b for b in ident]
                + ["Data write: %02X" % da_byte, "Par0",
                   "Start repeat", "Address read: 7E", "NAK", "ABORT", "Stop"]
                + ["Start", "Address write: 09", "ACK", "CONT"]
                + sum((["Data write: %02X" % b, par(b)] for b in (0x02, 0xA5, 0x3C)), []) + ["Stop"]
                + ["Start", "Address write: 09", "ACK", "CONT", "Data write: 02", par(0x02),
                   "Start repeat", "Address read: 09", "ACK", "CONT",
                   "Data read: A5", "CONT", "CONT", "Data read: 3C", "CONT", "ABORT", "Stop"]
                + ["Start", "Address write: 09", "ACK", "CONT", "Data write: 06", par(0x06),
                   "Start repeat", "Address read: 09", "ACK", "CONT",
                   "Data read: 77", "CONT", "CONT", "Data read: 88", "ABORT", "ABORT", "Stop"])
        assert texts(found) == want, texts(found)
        # SDA held low through the T bit after 0xA5 (odd parity: 1): the
        # decoder reads Par0 there.
        k = next(i for i, (a, b, t) in enumerate(found) if t == "Data write: A5")
        a, b = found[k + 1][0], found[k + 1][1]
        wrong = texts(sorted(trace.forced("sda", a, b + 1, 0).decode(
            decoder, rows, then_fall="scl", extra=True)))
        assert wrong[k + 1] == "Par0" and wrong[:k + 1] + wrong[k + 2:] == want[:k + 1] + want[k + 2:], wrong


# --- Automotive: a SENT sensor, a J1850 VPW node --------------------------------

def sent_crc4(data):
    """SAE J2716's CRC-4 the recommended way, written here from the
    standard: x^4 + x^3 + x^2 + 1, seed 0101, over the data nibbles most
    significant bit first and then a nibble of zeros; not the status."""
    crc = 0b0101
    for nibble in list(data) + [0]:
        for k in range(3, -1, -1):
            crc = (crc << 1) | ((nibble >> k) & 1)
            if crc & 0x10:
                crc ^= 0b11101
    return crc


def every_tenth(trace):
    """The trace as a logic analyser sampling at a tenth of the clock rate
    would have recorded it."""
    other = sigrok.Trace.__new__(sigrok.Trace)
    other.names, other.clock_hz, other.n = trace.names, trace.clock_hz // 10, (trace.n + 9) // 10
    other.changes = []
    for t, levels in trace.changes:
        k = (t + 9) // 10  # the first sample at or after the change
        if other.changes and other.changes[-1][0] == k:
            other.changes[-1] = (k, levels)
        else:
            other.changes.append((k, levels))
    return other


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_sent_sensor(dut):
    """SAE J2716 SENT, a sensor's side, at the nominal tick of 3 us (half a
    tick is the thread's, CLKDIV 15 at 10 MHz): frames of a status nibble
    and six data nibbles, the CRC-4 nibble computed on the chip. Every
    pulse must last its nibble's ticks to the cycle and be low for five,
    and the CRC must be the standard's, computed here. The SENT decoder
    for sigrok by enp6s0 must read every nibble and find each CRC good.

    Two things about that decoder. It closes a frame at a pulse longer
    than 100 ticks: the pause pulse here is 120, which the standard
    allows (12 to 768), and the frame is closed by the falling edge that
    ends the pause, so a third frame is sent and the trace stops as it
    begins. And it reckons 100 ticks as 1e6 x 100 x tick / samplerate
    samples, which is right only at a sample rate of 1 MHz (at 10 MHz it
    would be 10 ticks, and every pulse would end a frame). So it is shown
    the wire at 1 MHz, every tenth sample; every edge here is a whole
    number of microseconds after the last, so the pulses keep their
    lengths."""
    await reset(dut)
    trace = pin_trace(dut, sent=0)
    chip = pe.Chip(sim_port(dut))
    frames = [(0x5, [0x0, 0xF, 0x8, 0x7, 0x1, 0xE]), (0xA, [0x3, 0xC, 0x5, 0xA, 0x6, 0x9]),
              (0x0, [0] * 6)]

    @bridge
    def play():
        sensor = auto.SentTx(chip, firmware("sent_tx"))
        for status, data in frames:
            sensor.send(status, data)

    await play()
    falls = lambda: [t for t, v in trace.level("sent") if v == 0]
    while len(falls()) < 21:  # nine pulses and a pause, twice; then the third frame begins
        await ClockCycles(dut.clk, 300)
    trace.stop()
    tick = 30
    want = []
    for status, data in frames[:2]:
        want += [56, 12 + status] + [12 + d for d in data] + [12 + sent_crc4(data), 120]
    got = [b - a for a, b in zip(falls(), falls()[1:])]
    assert got == [n * tick for n in want], [g / tick for g in got]
    lows = {b - a for a, b in trace.low_pulses("sent")}
    assert lows == {5 * tick}, lows
    if sigrok.extra_available():
        decoder = "sae_j2716_sent:sent=sent"
        slow = every_tenth(trace)
        nib = lambda v: "0X%X" % v

        def frame_texts(status, data, crc=None):
            good = crc is None or crc == sent_crc4(data)
            return (["Calibration (tick: 3.0 samples)", "Status: " + nib(status)]
                    + ["Data: " + nib(d) for d in data]
                    + ["CRC: " + nib(sent_crc4(data) if crc is None else crc)]
                    + ["SENT frame of length 9" if good else
                       "Invalid SENT frame of length 9 (CRC error: expected %s, got %s)"
                       % (nib(sent_crc4(data)), nib(crc))])

        want = frame_texts(*frames[0]) + frame_texts(*frames[1])
        assert texts(slow.decode(decoder, extra=True)) == want, texts(slow.decode(decoder, extra=True))
        # The edge between the first two data nibbles held back one tick:
        # 0x0 and 0xF read as 0x1 and 0xE, and the CRC no longer fits.
        edge = [t for t, v in slow.level("sent") if v == 0][3]
        status, data = frames[0]
        moved = [1, 0xE] + data[2:]
        assert sent_crc4(moved) != sent_crc4(data)
        wrong = texts(slow.forced("sent", edge, edge + 3, 1).decode(decoder, extra=True))
        assert wrong == frame_texts(status, moved, crc=sent_crc4(data)) + want[10:], wrong


def j1850_crc8(data):
    """SAE J1850's CRC-8, written here from the standard: x^8 + x^4 + x^3 +
    x^2 + 1, from all ones, most significant bit first, sent inverted."""
    crc = 0xFF
    for b in data:
        crc ^= b
        for _ in range(8):
            crc = ((crc << 1) ^ 0x1D) & 0xFF if crc & 0x80 else (crc << 1) & 0xFF
    return crc ^ 0xFF


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_j1850_vpw(dut):
    """SAE J1850 VPW at 10.4 kbit/s (a tick of 1 us, CLKDIV 10 at 10 MHz):
    an OBD-II request, 68 6A F1 for the header and mode 3, read the stored
    trouble codes; the CRC-8 after it computed on the chip. The bus idles
    low (passive), so undriven it reads 0 here. Start of frame must be 200
    us, every symbol 64 or 128 us to the cycle as its bit and level say,
    and the CRC the standard's, computed here. sigrok's J1850 VPW decoder
    must read the start of frame, priority, target, source, mode, the CRC
    byte and the end of the frame.

    That decoder does not check the CRC; the test does. It also stops with
    an error at the end of any mode 1 frame (handle_databytes formats the
    (byte, start, end) tuple it keeps as if it were the byte), so the
    request is mode 3."""
    await reset(dut)
    level = lambda: (int(dut.uio_out.value) & 1) if (int(dut.uio_oe.value) & 1) else 0
    trace = sigrok.Trace(dut, {"vpw": level})
    chip = pe.Chip(sim_port(dut))
    frame = [0x68, 0x6A, 0xF1, 0x03]

    @bridge
    def play():
        auto.J1850Vpw(chip, firmware("j1850_tx")).send(frame)  # returns at the frame's end

    await play()
    await ClockCycles(dut.clk, 2_600)  # 260 us: the decoder takes 240 of passive bus as the end
    trace.stop()
    crc = j1850_crc8(frame)
    bits = [(b >> (7 - k)) & 1 for b in frame + [crc] for k in range(8)]
    changes = [t for t, v in trace.level("vpw")][1:]  # [0]: the trace's first sample
    assert len(changes) == 2 + len(bits), len(changes)
    # Active symbols are the odd ones: a 1 is short there, and long when passive.
    want = [2000] + [640 if b == (k % 2) else 1280 for k, b in enumerate(bits)]
    assert [b - a for a, b in zip(changes, changes[1:])] == want
    if sigrok.extra_available():
        decoder = "sae_j1850_vpw:data=vpw"
        fields = "sae_j1850_vpw=sof:prio:dest:src:mode:data:csum:ifs:warn"
        want = ["1x SOF"] + ["%02x" % b for b in frame + [crc]] + ["EOF"]
        assert texts(trace.decode(decoder, fields, extra=True)) == want
        assert texts(trace.decode(decoder, "sae_j1850_vpw=csum", extra=True)) == ["%02x" % crc]
        # The edge after the source byte's first symbol moved 64 us earlier:
        # passive long (1) and active short (1) read as passive short (0)
        # and active long (0), so F1 is read as 31, and the CRC no longer fits.
        at = changes[1 + 16 + 1]
        wrong = texts(trace.forced("vpw", at - 640, at, 1).decode(decoder, fields, extra=True))
        assert wrong == want[:3] + ["31"] + want[4:], wrong
        assert j1850_crc8([0x68, 0x6A, 0x31, 0x03]) != crc


# --- Sony SIRC, an SLE 4442 card, TI's SDQ: judged by decoders sigrok has
# in its source but not in the packaged release (test/extra_decoders.sh) --


def sirc_bursts(trace, name, period):
    """The bursts on the LED, each in carrier periods: rises one [period]
    apart belong to one burst."""
    rises = [t for t, v in trace.level(name) if v == 1][1:]  # [0]: before the pin drives
    bursts, n = [], 1
    for a, b in zip(rises, rises[1:]):
        if b - a == period:
            n += 1
        else:
            bursts.append(n)
            n = 1
    return bursts + [n]


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_sony_sirc(dut):
    """Sony SIRC with its 40 kHz carrier, as the LED is driven: a TV's
    power key, a 12-bit frame. The firmware makes the frame from the
    command and address. The bursts must be whole units of 24 carrier
    periods as SIRC's rules give them; sigrok's SIRC decoder (from
    sigrok's source; test/extra_decoders.sh) is given the LED as a
    receiver module would report it, and must name the command, the
    address and the key. Line rate: SIRC's own, 600 us a unit, on a
    10 MHz clock (CLKDIV 125; 625 at 50 MHz). The frame alone is 19.8 ms
    (SIRC's shortest is 17.4 ms), so this test runs about 23 ms of
    simulated time, longer than most."""
    await reset(dut)
    trace = sigrok.Trace(dut, {"ir": ir_receiver(dut, 0, 375)})  # 1.5 carrier periods
    led = pin_trace(dut, led=0)
    chip = pe.Chip(sim_port(dut))
    command, address = 0x15, 0x01

    @bridge
    def play():
        misc.SircTx(chip, firmware("sirc_tx")).send(command, address)

    await play()
    await ClockCycles(dut.clk, 212_000)
    trace.stop()
    led.stop()
    # From SIRC's rules: a start burst of 4 units, then for each bit,
    # least significant first, a unit dark and a burst of 2 units for a 1
    # or 1 for a 0. A unit is 24 periods of 40 kHz (250 cycles).
    bits = [(command >> k) & 1 for k in range(7)] + [(address >> k) & 1 for k in range(5)]
    assert sirc_bursts(led, "led", 250) == [96] + [24 * (1 + b) for b in bits], sirc_bursts(led, "led", 250)
    if sigrok.extra_available():
        decoder = "ir_sirc:polarity=active-high"
        fields = lambda found: [t for t in texts(found) if t not in ("0", "1")]
        found = trace.decode(decoder, extra=True)
        want = ["AGC", "Pause", "Start", "Command: 0x15", "Address: 0x01", "TV: Power"]
        assert fields(found) == want, fields(found)
        # The first bit's second unit of burst blanked out: not the power key.
        a = next(a for a, _, text in found if text == "Command: 0x15")
        wrong = fields(trace.forced("ir", a + 6000, a + 12_000, 0).decode(decoder, extra=True))
        assert wrong[:3] == want[:3] and wrong[3:] != want[3:], wrong


class Sle4442Card:
    """An SLE 4442 card written from the SLE 4432/4442 data sheet, on RST
    (pin 0), CLK (pin 1) and I/O (pin 2, open-drain, pulled up). A reset
    is RST high with a clock pulse in it; as RST falls the card puts out
    the first bit of its answer (its first four bytes), and changes I/O
    after each falling edge of CLK, 2 us after it; the 33rd clock lets I/O
    go. A command is START (I/O falling while CLK is high), 24 bits taken
    as CLK rises, least significant first, a 25th clock, and STOP (I/O
    rising while CLK is high). Read Main Memory (30h) from address N then
    puts out 256 - N bytes from the next falling edge, and the clock after
    the last bit lets I/O go. START and STOP are ignored while it sends.
    CLK must be high and low 9 us at least, and 50 kHz at most."""

    def __init__(self, dut, memory):
        self.dut, self.memory = dut, memory
        self.errors, self.commands = [], []

    async def run(self):
        dut, step = self.dut, 10  # a microsecond
        t, rst, clk, line = 0, 0, 0, 1
        drive, due = 1, None  # the card's I/O, 0 pulling low; (when, level)
        mode, taken, out, clocks, in_reset_clock = "idle", [], [], 0, False
        rose = fell = -100
        while True:
            await ClockCycles(dut.clk, step)
            t += 1
            oe, pins = int(dut.uio_oe.value), int(dut.uio_out.value)
            now_rst = pins & oe & 1
            now_clk = (pins & oe) >> 1 & 1
            reader = 0 if (oe >> 2) & 1 and not (pins >> 2) & 1 else 1
            if due is not None and due[0] <= t:
                drive, due = due[1], None
            if now_rst and not rst:
                mode, drive, due, in_reset_clock = "idle", 1, None, False
            if rst and not now_rst:
                if in_reset_clock:
                    out = [(b >> k) & 1 for b in self.memory[:4] for k in range(8)]
                    due, out, mode, clocks = (t + 2, out[0]), out[1:], "send", 33
                    self.commands.append("answer to reset")
                else:
                    self.errors.append("a reset with no clock pulse")
            if now_clk and not clk:
                if t - fell < 9 or t - rose < 20:
                    self.errors.append(f"CLK low {t - fell} us, period {t - rose} us")
                rose = t
                if now_rst:
                    in_reset_clock = True
                elif mode == "command":
                    taken.append(reader)
                elif mode == "send":
                    clocks -= 1
                    if clocks == 0:
                        drive, due = 1, None
            if clk and not now_clk:
                if t - rose < 9:
                    self.errors.append(f"CLK high {t - rose} us")
                fell = t
                if mode == "send":
                    if clocks == 0:
                        mode = "idle"
                    elif out:
                        due, out = (t + 2, out[0]), out[1:]
            wire = reader & drive
            if now_clk and clk and not now_rst and wire != line and mode != "send":
                if not wire:
                    mode, taken = "command", []
                elif mode == "command":
                    mode = "idle"
                    if len(taken) != 25:
                        self.errors.append(f"STOP after {len(taken)} clocks")
                    else:
                        control, address, data = (
                            sum(taken[8 * i + k] << k for k in range(8)) for i in range(3))
                        self.commands.append((control, address, data))
                        if control == 0x30:
                            out = [(b >> k) & 1 for b in self.memory[address:] for k in range(8)]
                            mode, clocks = "send", len(out) + 1
            rst, clk, line = now_rst, now_clk, wire
            drive_pin(dut, 2, wire)


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_sle4442_card(dut):
    """The SLE 4442 card reader: a reset and the card's answer to it, then
    Read Main Memory from F8h, eight bytes and the clock that ends them,
    against a card written from the data sheet. CLK is 40 kHz, inside the
    card's 7 to 50 kHz, on a 10 MHz clock. sigrok's SLE44xx decoder (from
    sigrok's source; test/extra_decoders.sh) reads RST, CLK and I/O: it
    must find the answer to reset, the command, and the eight bytes."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    memory = bytes([0xA2, 0x13, 0x10, 0x91]) + bytes((37 * a + 11) & 0xFF for a in range(4, 256))
    card = Sle4442Card(dut, memory)
    task = cocotb.start_soon(card.run())
    driven = lambda k: lambda: int(dut.uio_out.value) >> k & 1 if int(dut.uio_oe.value) >> k & 1 else 0
    trace = sigrok.Trace(dut, {"rst": driven(0), "clk": driven(1),
                               "io": lambda: int(dut.uio_in.value) >> 2 & 1})
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        reader = misc.Sle4442(chip, firmware("sle4442"))
        return reader.reset(), reader.read_main(0xF8)

    atr, data = await session()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    task.cancel()
    assert card.errors == [], card.errors
    assert card.commands == ["answer to reset", (0x30, 0xF8, 0x00)], card.commands
    assert atr == memory[:4] and data == memory[0xF8:], (atr.hex(), data.hex())
    if sigrok.extra_available():
        decoder = "sle44xx:rst=rst:clk=clk:io=io"
        fields = lambda found: [t for t in texts(found) if t not in ("0", "1")]
        found = trace.decode(decoder, extra=True)
        hexes = " ".join("%02x" % b for b in memory[0xF8:])
        want = (["Reset"] + ["Answer To Reset: %02x" % b for b in memory[:4]]
                + ["Answer To Reset: a2 13 10 91", "Start", "Command: 30", "Command: f8",
                   "Command: 00", "read main memory, addr f8", "Stop"]
                + ["Outgoing data: %02x" % b for b in memory[0xF8:]] + ["Outgoing: " + hexes])
        assert fields(found) == want, fields(found)
        # I/O held low through the first byte the card sends: not that byte.
        a, b = next((a, b) for a, b, text in found if text == "Outgoing data: %02x" % memory[0xF8])
        wrong = fields(trace.forced("io", a, b, 0).decode(decoder, extra=True))
        assert wrong[:-9] == want[:-9] and wrong[-9:] != want[-9:], wrong


def sdq_crc8(data):
    """CRC8 as TI's BQ2022A data sheet gives it: x^8 + x^5 + x^4 + 1, least
    significant bit first, from 0."""
    crc = 0
    for byte in data:
        for k in range(8):
            mix = (crc ^ (byte >> k)) & 1
            crc >>= 1
            if mix:
                crc ^= 0x8C
    return crc


class Bq2022aDevice:
    """A BQ2022A written from TI's data sheet, on SDQ (pin 0, open-drain,
    pulled up). A low of 480 us or more is a reset: 30 us after it ends the
    part pulls the line low for 120 us (presence; tPPD 15 to 60, tPP 60 to
    240). Every other fall begins a bit: the part takes a written bit 30 us
    in (the host's data is valid by 15 us, tWDSU, and a 0 lasts 60 us,
    tWDH), and sends a 0 by holding the line low 45 us from the fall
    (valid by 13 us, tODD; let go before the 60 us slot can end). Bytes go
    least significant bit first. It answers READ ROM (33h) with its ROM,
    and after SKIP ROM (CCh), READ MEMORY (F0h) and the address, low byte
    first, with the CRC8 of those three bytes, the memory from the address
    to the end of the 128 bytes, the CRC8 of the bytes read, then 1s. It
    checks the host's timing against the data sheet's limits."""

    def __init__(self, dut, rom, memory):
        self.dut, self.rom, self.memory = dut, rom, memory
        self.errors, self.heard = [], []

    def _check(self, ok, what):
        if not ok and what not in self.errors:
            self.errors.append(what)

    async def run(self):
        dut, us = self.dut, 0
        host_low, fell, rose, hold_until, presence = False, None, -1000, -1, None
        sending, taken, state, need = [], [], None, 8
        sample_at = None
        while True:
            await ClockCycles(dut.clk, 10)  # a microsecond
            us += 1
            low = bool(int(dut.uio_oe.value) & 1) and not int(dut.uio_out.value) & 1
            if low and not host_low:  # the host pulls the line low
                fell = us
                self._check(us - rose >= 1, "less than 1 us of recovery (trec)")
                if presence is None and state is not None:
                    bit = sending.pop(0) if sending else None
                    if bit == 0:
                        hold_until = us + 45
                    if bit is None:
                        sample_at = us + 30
            if host_low and not low:
                length, rose = us - fell, us
                if length >= 480:  # a reset
                    presence, state, sending, taken, need = us + 30, "rom", [], [], 8
                    self.heard.append("reset")
                else:
                    self._check(length <= 15 or 60 <= length <= 120,
                                f"a low of {length} us is no bit (tWSTRB, tWDH)")
            if sample_at is not None and us == sample_at:
                sample_at = None
                taken.append(0 if low else 1)
                if len(taken) == need:
                    value = sum(b << k for k, b in enumerate(taken))
                    taken = []
                    if state == "rom" and value == 0x33:
                        self.heard.append("read rom")
                        sending, state = self._bits(self.rom), "done"
                    elif state == "rom" and value == 0xCC:
                        self.heard.append("skip rom")
                        state = "function"
                    elif state == "function" and value == 0xF0:
                        state, need = "address", 16
                    elif state == "address":
                        self.heard.append(f"read memory from {value:02x}")
                        data = self.memory[value:]
                        sending = self._bits(bytes([sdq_crc8([0xF0, value & 0xFF, value >> 8])])
                                             + data + bytes([sdq_crc8(data)]))
                        state, need = "done", 8
                    else:
                        self.heard.append(f"{value:02x} not understood")
                        state = None
            part_low = us < hold_until or (presence is not None and presence <= us < presence + 120)
            if presence is not None and us >= presence + 120:
                presence = None
            drive_pin(dut, 0, 0 if low or part_low else 1)
            host_low = low

    @staticmethod
    def _bits(data):
        return [(b >> k) & 1 for b in data for k in range(8)]


@cocotb.test(timeout_time=300, timeout_unit="ms")
async def test_sdq_bq2022a(dut):
    """TI's SDQ, the wire of the BQ2022A battery-pack EPROM: the chip reads
    the part's ROM (reset, presence, READ ROM, CRC8), then the last two
    bytes of its memory (SKIP ROM, READ MEMORY F0h with the address, the
    CRC8 of command and address, the data and its CRC8). No new firmware:
    SDQ has 1-Wire's standard-speed timing (TI's table: reset 480 us,
    presence 15 to 60 us after, slots of 60 to 120 us, a 1 written within
    15 us), so the 1-Wire engine runs it with only the host's bytes new.
    The part is written from TI's data sheet. sigrok's SDQ decoder (from
    sigrok's source; test/extra_decoders.sh) reads the wire: it tells a 0
    from a 1 by the low time against half its bit time and a break by more
    than 1.2 bit times, so it is given the engine's slot, 76 us, as its
    bit rate (its default, 98425 bit/s, is Apple's faster SDQ). A 0 the
    part sends must then be low for more than 38 us: it holds 45, inside
    TI's limits. Likewise it reads the presence pulse as a break only if
    it is longer than 1.2 bit times, 91 us, where TI allows 60 to 240: the
    part holds 120. Line rate: one bit every 76 us, on a 10 MHz clock. The
    test takes about 16 ms of simulated time, as SDQ's slots make it."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    rom = bytes([0x09, 0x5A, 0x3C, 0x81, 0x00, 0x24, 0x7E])
    rom += bytes([sdq_crc8(rom)])
    memory = bytes((29 * a + 3) & 0xFF for a in range(128))
    part = Bq2022aDevice(dut, rom, memory)
    task = cocotb.start_soon(part.run())
    trace = sigrok.Trace(dut, {"sdq": lambda: int(dut.uio_in.value) & 1})
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        bq = misc.Bq2022a(pe.OneWire(chip, firmware("onewire")))
        return bq.read_rom(), bq.read_memory(0x7E)

    got_rom, data = await session()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    task.cancel()
    assert part.errors == [], part.errors
    assert part.heard == ["reset", "read rom", "reset", "skip rom", "read memory from 7e"], part.heard
    assert got_rom == rom and data == memory[0x7E:], (got_rom.hex(), data.hex())
    if sigrok.extra_available():
        decoder = "sdq:bitrate=13158"
        fields = lambda found: [t for t in texts(found) if not t.startswith("Bit")]
        found = trace.decode(decoder, extra=True)
        command = [0xF0, 0x7E, 0x00]
        sent = ([0x33] + list(rom), [0xCC] + command + [sdq_crc8(command)]
                + list(memory[0x7E:]) + [sdq_crc8(memory[0x7E:])])
        want = [text for part_bytes in sent for text in
                ["Break", "Break"] + ["Byte: 0x%02x" % b for b in part_bytes]]
        assert fields(found) == want, fields(found)
        # The wire held low through the family code's first bit, a 1: a
        # break where the ROM was.
        a, b = next((a, b) for a, b, text in found if text == "Byte: 0x09")
        wrong = fields(trace.forced("sdq", a, a + 400, 0).decode(decoder, extra=True))
        assert "Byte: 0x09" not in wrong and wrong != want, wrong


# --- Aerospace: MIL-STD-1553B, ARINC 429, SpaceWire -----------------------------
#
# Judged by decoders the packaged sigrok-cli does not ship (see
# extra_decoders.sh): two unmerged sigrok pull requests (MIL-STD-1553,
# SpaceWire) and two ARINC 429 decoders published by others.


def m1553_odd_parity(value):
    return 1 - bin(value).count("1") % 2


class Rt1553:
    """A MIL-STD-1553B remote terminal at address 5, written from the
    standard apart from the OCaml one in sim/test_mil1553.ml. It looks at
    the bus once a cycle (10 cycles a bit, so a half bit is 5): the chip's
    TX and TX-bar make it +1, -1 or 0. A word starts where the bus leaves 0;
    each of its 40 half bits must be one level throughout: a sync of three
    halves one way and three the other (positive first for a command or
    status word), then 17 Manchester bits (+- for a 1, -+ for a 0), most
    significant first, odd parity. A word that starts as the last ends is
    the same message. When the bus has been quiet two bit times after the
    BC's message, the terminal acts on it: a receive command's data words
    are stored at the subaddress and answered with the status word; a
    transmit command is answered with the status word and the stored
    words; a broadcast (address 31) is not answered. The answer's mid sync
    comes 6 us after the mid parity of the BC's last word (4 to 12 is the
    standard's window). The bus, the chip's words and its own, is what the
    chip reads on RX. Anything else wrong goes in [errors]."""

    def __init__(self, address=5):
        self.address = address
        self.memory = {}
        self.now = 0
        self.bus = []  # +1, -1 or 0 a cycle
        self.mine = []  # whether the RT drove it
        self.start = None  # where the word being read began
        self.message = []
        self.quiet_since = None
        self.sending, self.send_at = [], None
        self.log, self.errors, self.words = [], [], []

    def _word(self, s):
        halves = []
        for k in range(40):
            cells = set(self.bus[s + 5 * k:s + 5 * k + 5])
            if len(cells) != 1 or 0 in cells:
                self.errors.append("%d: half bit %d is not one level" % (s, k))
                return None
            halves.append(cells.pop())
        if halves[:6] == [1, 1, 1, -1, -1, -1]:
            command = True
        elif halves[:6] == [-1, -1, -1, 1, 1, 1]:
            command = False
        else:
            self.errors.append("%d: no sync" % s)
            return None
        bits = []
        for k in range(6, 40, 2):
            pair = (halves[k], halves[k + 1])
            if pair not in ((1, -1), (-1, 1)):
                self.errors.append("%d: not Manchester" % s)
                return None
            bits.append(1 if pair == (1, -1) else 0)
        value = int("".join(map(str, bits[:16])), 2)
        return (value, command, sum(bits) % 2 == 1)

    def _halves(self, command, value):
        sync = [1, 1, 1, -1, -1, -1] if command else [-1, -1, -1, 1, 1, 1]
        bits = [(value >> (15 - k)) & 1 for k in range(16)] + [m1553_odd_parity(value)]
        return sync + [h for b in bits for h in ((1, -1) if b else (-1, 1))]

    def _answer(self, ended, words):
        self.send_at = ended + 40  # 6 us mid parity to mid sync: 4 us of quiet
        self.sending = [h for c, v in words for h in self._halves(c, v) for _ in range(5)]

    def _act(self, ended):
        msg, self.message = self.message, []
        if not msg:
            return
        (cmd, command, ok), data = msg[0], msg[1:]
        rt, tx, sa, wc = cmd >> 11, (cmd >> 10) & 1, (cmd >> 5) & 31, cmd & 31
        if rt not in (self.address, 31):
            self.log.append(("not mine", cmd))
            return
        if not command or not ok or any(c or not p for _, c, p in data):
            self.errors.append("a bad message: no answer")
            return
        status = self.address << 11
        if sa in (0, 31):
            self.log.append(("mode code", wc, [v for v, _, _ in data]))
            if rt != 31:
                self._answer(ended, [(True, status)] + ([(False, 0x0ABC)] if tx and wc >= 16 else []))
        elif tx:
            n = wc or 32
            out = [self.memory.get((sa, k), 0) for k in range(n)]
            self.log.append(("sent", sa, out))
            self._answer(ended, [(True, status)] + [(False, v) for v in out])
        else:
            if len(data) != (wc or 32):
                self.errors.append("%d data words for a count of %d" % (len(data), wc))
                return
            for k, (v, _, _) in enumerate(data):
                self.memory[(sa, k)] = v
            self.log.append(("received", sa, [v for v, _, _ in data]))
            if rt != 31:
                self._answer(ended, [(True, status)])

    def step(self, bc):
        """One cycle; [bc] the level the chip drives. Returns the bus."""
        mine = 0
        if self.send_at is not None and self.now >= self.send_at and self.sending:
            mine = self.sending.pop(0)
        if mine and bc:
            self.errors.append("%d: the BC talks over the RT" % self.now)
        level = mine or bc
        self.bus.append(level)
        self.mine.append(bool(mine))
        t = self.now
        if self.start is not None and t == self.start + 200:
            w = self._word(self.start)
            if w is not None:
                self.words.append((self.start, self.mine[self.start]) + w)
                if not self.mine[self.start]:
                    self.message.append(w)
            self.start = t if level else None
            if not level and not self.mine[t - 1]:
                self.quiet_since = t
        elif self.start is None and level:
            self.start = t
        if self.quiet_since is not None and t == self.quiet_since + 20:
            self._act(self.quiet_since)
            self.quiet_since = None
        self.now += 1
        return level


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_mil1553(dut):
    """MIL-STD-1553B, the chip as the bus controller at 1 Mbit/s (10 core
    clocks a bit at 10 MHz; CLKDIV 5 at 50 MHz): a receive command with
    three data words to RT 5's subaddress 2, then a transmit command for
    them back. The chip makes each word's sync, Manchester code and odd
    parity, works out from the command how many data words follow it, and
    waits for the bus to be quiet for 14 us before the next command. A
    remote terminal written here from MIL-STD-1553B checks every half bit
    and answers; the chip's second thread hears the whole bus, its own
    words and the terminal's, and the host gets them back. On a real bus
    TX, TX-bar and RX go through a 1553 transceiver and a coupling
    transformer.

    The decoder (sigrok pull request 28) reads one line, the bus's
    positive side. It tells a command or status sync from a data sync but
    cannot tell a command from a status word, which share a sync: its
    'device_type' option says which to call them, so the recording is
    decoded once as from the BC ('master': each command's address, T/R and
    word count) and once as from a terminal ('slave': each status word's
    flags, OK when none is set). A word in the second view that is a
    command, and in the first that is a status word, is read with the
    other's fields (a status word 0x2800 as a mode command 'error code of
    command'); those rows are not compared. Its data-word details row
    (a numero sign and the word's place) is left out. It times each edge
    from the one before, and from the start of the recording for the
    first: a recording that starts 2 us before the first sync has it read
    that quiet bus as half a data sync. So the recording handed to it
    starts 10 us before. And as 'master' it stops on a mode command with
    code 5 (pd.py line 189 names m_unlocktx, which it never defines): no
    mode command is sent here, and sim/test_mil1553.ml runs them against
    the terminal written from the standard."""
    await reset(dut)
    dut.uio_in.value = 0
    rt = Rt1553()
    state = {"bus": 0}

    def bc_level():
        out, oe = int(dut.uio_out.value), int(dut.uio_oe.value)
        tx = (out & 1) if oe & 1 else 0
        txb = ((out >> 1) & 1) if (oe >> 1) & 1 else 0
        if tx and txb:
            rt.errors.append("TX and TX-bar both high")
        return 1 if tx and not txb else -1 if txb and not tx else 0

    async def wires():
        while True:
            await FallingEdge(dut.clk)
            state["bus"] = rt.step(bc_level())
            dut.uio_in.value = (4 if state["bus"] == 1 else 0) | (8 if state["bus"] == -1 else 0)

    bus = cocotb.start_soon(wires())
    trace = sigrok.Trace(dut, {"bus": lambda: int(state["bus"] == 1)})
    chip = pe.Chip(sim_port(dut))
    data = [0x1234, 0xABCD, 0x0001]

    @bridge
    def session():
        bc = aero.Mil1553Bc(chip, firmware("mil1553_bc"), firmware("mil1553_mon"))
        bc.receive(5, 2, data)
        bc.transmit(5, 2, 3)
        return bc.heard()

    heard = await session()
    trace.stop()
    bus.cancel()
    assert rt.errors == [], rt.errors
    assert rt.log == [("received", 2, data), ("sent", 2, data)], rt.log
    rx_cmd, tx_cmd, status = 0x2843, 0x2C43, 0x2800
    on_bus = [(rx_cmd, True)] + [(v, False) for v in data] + [(status, True), (tx_cmd, True),
                                                              (status, True)] + [(v, False) for v in data]
    assert [(v, c) for _, _, v, c, _ in rt.words] == on_bus, rt.words
    assert [m for _, m, _, _, _ in rt.words] == [False] * 4 + [True, False] + [True] * 4
    # The words of each message follow each other with no gap; the answer
    # comes 4 us after; the next command after 14 us or more of quiet.
    starts = [s for s, _, _, _, _ in rt.words]
    gaps = [b - a - 200 for a, b in zip(starts, starts[1:])]
    assert gaps[:3] == [0, 0, 0] and gaps[3] == 40 and gaps[4] >= 140 and gaps[5] == 40 \
        and gaps[6:] == [0, 0, 0], gaps
    # What the host got back: every word on the bus, with its sync and parity.
    assert heard == [(v, c, True) for v, c in on_bus], heard
    if sigrok.extra_available():
        rows = "mil-std-1553=cw:dw:warning:error:cw_details"
        first = rt.words[0][0]

        def decode(trace, device):
            return texts(trace.decode(f"mil-std-1553:DP=bus:language=en:device_type={device}",
                                      rows, start=first - 100, extra=True))

        def view(words, cmd_text):
            out = []
            for v, c in words:
                out += ["CW: 0x%04X" % v, cmd_text(v)] if c else ["DW: 0x%04X" % v]
            return out

        master = decode(trace, "master")
        bc_says = {rx_cmd: "to TD5 for reception 3 DW", tx_cmd: "from TD5 for transmit 3 DW",
                   status: "to TD5 error code of command"}
        assert master == view(on_bus, bc_says.get), master
        slave = decode(trace, "slave")
        status_rows = [slave[k + 1] for k, t in enumerate(slave) if t == "CW: 0x%04X" % status]
        assert status_rows == ["OK", "OK"], slave
        # The second data word's last bit flipped on the wire (both halves):
        # the decoder reports its parity.
        bit = starts[2] + 30 + 15 * 10
        wrong = trace.forced("bus", bit, bit + 5, 0).forced("bus", bit + 5, bit + 10, 1)
        got = decode(wrong, "master")
        assert got[:3] + got[5:] == master[:3] + master[4:] and got[3:5] == ["DW", "parity error"], got


def arinc429_receive(trace, bit):
    """ARINC 429 words from the HI and LO lines, written from ARINC
    Specification 429: a word starts where the line leaves NULL; each of
    its 32 bits starts a bit time after the last, HI (a 1) or LO (a 0) for
    its first half and NULL for the second; bit 1 to 8 the label, most
    significant first; 9 and 10 the SDI, 11 to 29 the data, 30 and 31 the
    SSM, least significant first; odd parity. Returns [(start, label, sdi,
    data, ssm)] and checks the rest between words is four bit times or
    more."""
    at = dict(trace.changes)
    times = sorted(at)
    hi, lo = trace.names.index("hi"), trace.names.index("lo")

    def level(t):
        v = at[max(k for k in times if k <= t)]
        return v[hi], v[lo]

    starts = [t for t, v in trace.changes if (v[hi] or v[lo]) and t > 0
              and level(t - 1) == (0, 0)]
    words, end = [], None
    k = 0
    while k < len(starts):
        s = starts[k]
        bits = []
        for b in range(32):
            a = s + b * bit
            first = level(a)
            assert first in ((1, 0), (0, 1)), (s, b, first)
            # One level for the first half, NULL for the second, and nothing
            # in between.
            inside = [t for t in times if a < t < a + bit and t != a + bit // 2]
            assert not inside and level(a + bit // 2) == (0, 0), (s, b, inside)
            bits.append(first[0])
        assert sum(bits) % 2 == 1, "parity"
        if end is not None:
            assert s - end >= 4 * bit, (s, end)
        end = s + 32 * bit
        field = lambda lo_, n: sum(b << i for i, b in enumerate(bits[lo_:lo_ + n]))
        label = int("".join(map(str, bits[:8])), 2)
        words.append((s, label, field(8, 2), field(10, 19), field(29, 2)))
        k += 1
        while k < len(starts) and starts[k] < end:
            k += 1
    return words


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_arinc429(dut):
    """ARINC 429 at 100 kbit/s, high speed (20 ticks a bit: CLKDIV 5 at 10
    MHz, 25 at 50 MHz; 12.5 kbit/s is CLKDIV 40 or 200): four words. The
    host gives each word's label as its octal number, SDI, data and SSM;
    the chip sends the label most significant bit first and the rest least
    significant first, makes the odd parity and keeps four bit times of
    NULL between words. The pins are HI and LO, the two logic inputs of an
    ARINC 429 line driver, which makes the +-10 V line. A receiver written
    here from the specification checks every half bit and reads the words.

    Two decoders published by others read the two lines and must both
    agree. FrancescoTalotta's (ARINC429) shows the label and SDI as the
    standard numbers them, but its DATA and SSM with the first bit sent as
    the most significant, the reverse of the standard (pd.py's
    'data |= (1 << 19-counter)' and 'ssm |= (1 << 2-counter)'): the
    expected rows are turned round to match; the wire is the standard's.
    Aleksandr-Kai's (arinc429, written for DSView; it runs unchanged in
    sigrok-cli) measures the bit rate from the first pulse and looks for a
    rest of three bit times before it decodes, so it skips the first
    word."""
    await reset(dut)
    trace = pin_trace(dut, hi=0, lo=1)
    chip = pe.Chip(sim_port(dut))
    words = [(0o205, 1, 0x12345, 3), (0o310, 2, 0x7FFFF, 0), (0o001, 0, 0x00001, 2),
             (0o377, 3, 0x40000, 1)]

    @bridge
    def play():
        tx = aero.Arinc429Tx(chip, firmware("arinc429_tx"))
        for label, sdi, data, ssm in words:
            tx.send(label, data, sdi=sdi, ssm=ssm)

    await play()
    await ClockCycles(dut.clk, 4 * 36 * 100)
    trace.stop()
    got = arinc429_receive(trace, 100)
    assert [w[1:] for w in got] == words, got
    starts = [w[0] for w in got]
    assert [b - a for a, b in zip(starts, starts[1:])] == [3600] * 3, starts  # 32 bits and 4 of rest
    if sigrok.extra_available():
        rev = lambda v, n: int(format(v, "0%db" % n)[::-1], 2)
        start = next(t for t, v in trace.changes if v == (0, 0))  # driven, at NULL

        def francesco(trace):
            return texts(trace.decode("ARINC429:A=hi:B=lo", "ARINC429=label:sdi:data:ssm:parity",
                                      start=start, extra=True))

        def aleksandr(trace):
            return texts(trace.decode("arinc429:pos=hi:neg=lo",
                                      "arinc429=ann_addr:ann_id:ann_data:ann_matrix:ann_parity",
                                      start=start, extra=True))

        want_f = []
        for label, sdi, data, ssm in words:
            want_f += ["LABEL: " + oct(label), "SDI: %d" % sdi, "DATA: " + hex(rev(data, 19)),
                       "SSM: %d" % rev(ssm, 2), "PARITY OK"]
        want_a = []
        for label, sdi, data, ssm in words[1:]:
            want_a += ["Addr: %o" % label, "ID: %d" % sdi, "Data: 0x%X" % data, "M: %d" % ssm, "P: Ok"]
        assert francesco(trace) == want_f, francesco(trace)
        assert aleksandr(trace) == want_a, aleksandr(trace)
        # The second word's bit 11, a 1, sent as a 0 on the wire (HI held
        # low, LO high for its first half): data bit 11 off, parity wrong.
        a = starts[1] + 10 * 100
        wrong = trace.forced("hi", a, a + 50, 0).forced("lo", a, a + 50, 1)
        f, k = francesco(wrong), aleksandr(wrong)
        assert f[7:10] == ["DATA: " + hex(rev(0x7FFFE, 19)), "SSM: 0", "PARITY ERR"], f
        assert f[:7] + f[10:] == want_f[:7] + want_f[10:], f
        assert k[2] == "Data: 0x7FFFE" and k[4] == "P: Er" and k[:2] + k[5:] == want_a[:2] + want_a[5:], k


def spacewire_receive(trace):
    """SpaceWire characters from D and S, written from ECSS-E-ST-50-12C:
    a bit at each change of D or S, never both at once, the bit being D's
    new level; then characters, each a parity bit, a flag and 8 data bits
    least significant first (flag 0) or 2 control bits (flag 1: FCT 00,
    EOP 01, EEP 10, ESC 11 as sent), the parity bit making the ones odd
    over itself, the flag and the character before's data bits; ESC then
    FCT is NULL. Both lines must be low before the first bit. Returns the
    characters and the times of the bits."""
    d, s = trace.names.index("d"), trace.names.index("s")
    levels = [(t, (v[d], v[s])) for t, v in trace.changes]
    first = next(k for k, (_, v) in enumerate(levels) if v == (0, 0))
    bits, times = [], []
    for (_, (d0, s0)), (t, (d1, s1)) in zip(levels[first:], levels[first + 1:]):
        assert (d0 != d1) != (s0 != s1), ("D and S changed together", t)
        bits.append(d1)
        times.append(t)
    chars, prev, k = [], [], 0
    while k + 4 <= len(bits):
        p, flag = bits[k], bits[k + 1]
        n = 2 if flag else 8
        if k + 2 + n > len(bits):
            break
        data = bits[k + 2:k + 2 + n]
        assert (sum(prev) + p + flag) % 2 == 1, ("parity", len(chars))
        if flag:
            c = {(0, 0): "FCT", (0, 1): "EOP", (1, 0): "EEP", (1, 1): "ESC"}[tuple(data)]
        else:
            c = sum(b << i for i, b in enumerate(data))
        if c == "FCT" and chars and chars[-1] == "ESC":
            chars[-1] = "NULL"
        else:
            chars.append(c)
        prev, k = data, k + 2 + n
    return chars, times


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_spacewire(dut):
    """SpaceWire, data-strobe encoded: three NULLs, a packet of five bytes
    ended by EOP, and two NULLs, at 2 Mbit/s (5 ticks a bit at CLKDIV 1;
    at 50 MHz the same program runs 10 Mbit/s, the rate a link starts at).
    The host hands over the bytes; thread 0 makes the characters and each
    parity bit, thread 1 puts the bits on D and S, CHAIN between them, the
    words played from the packet buffer. A receiver written here from the
    standard reads the characters; every bit must be 5 clocks. A real link
    is LVDS pairs, so each pin would feed an LVDS driver; and this is a
    transmitter alone, with no FCTs of its own.

    The decoder (sigrok pull request 82) finds a NULL to start from and
    then reads characters, reporting each when the first bit of the next
    arrives, so the last NULL's FCT is not shown; it puts a parity error
    ('PE') on the character after the one whose data bits it covers, as
    the parity bit there is the one that covers them."""
    await reset(dut)
    trace = pin_trace(dut, d=0, s=1)
    chip = pe.Chip(sim_port(dut))
    packet = [0x00, 0x5B, 0xFF, 0x80, 0x42]

    @bridge
    def play():
        tx = aero.SpaceWireTx(chip, firmware("spacewire_chars"), firmware("spacewire_ds"))
        tx.send(packet, nulls_before=3, nulls_after=2)
        tx.wait()
        return tx.bitrate

    assert await play() == 2_000_000
    await ClockCycles(dut.clk, 500)
    trace.stop()
    chars, times = spacewire_receive(trace)
    assert chars == ["NULL"] * 3 + packet + ["EOP"] + ["NULL"] * 2, chars
    assert {b - a for a, b in zip(times, times[1:])} == {5}, sorted({b - a for a, b in zip(times, times[1:])})
    assert len(times) == 3 * 8 + 5 * 10 + 4 + 2 * 8
    if sigrok.extra_available():
        decoder = "spacewire:data=d:strobe=s"
        rows = "spacewire=ctrl-char:data-char:code:time:warning"
        start = next(t for t, v in trace.changes if v == (0, 0))
        found = trace.decode(decoder, rows, start=start, extra=True)
        null = ["ESC", "FCT", "NULL"]
        want = ["NULL"] + null * 2 + ["0x%02x" % b for b in packet] + ["EOP"] + null + ["ESC"]
        assert texts(found) == want, texts(found)
        # The third byte's bit 1 (0xFF's: D stays high and S changes for it
        # and for the bit after) held low on D for that bit: both lines
        # change at its start and again at the next bit's, so the decoder
        # still counts every bit, reads the byte as 0xfd and the next
        # character's parity bit no longer agrees.
        k = 3 * 8 + 2 * 10 + 3  # the bit's place in the stream
        a = times[k]
        wrong = texts(trace.forced("d", a, a + 5, 0).decode(decoder, rows, start=start, extra=True))
        at = want.index("0xff")
        assert wrong[at:at + 3] == ["0xfd", "PE", "0x80"] and wrong[:at] == want[:at] \
            and wrong[at + 3:] == want[at + 2:], wrong


# --- ISO 7816-3 smart cards and a TPM 2.0 on SPI: each judged by two
# decoders for sigrok that this project did not write, published by others
# or in a pull request sigrok has not merged (test/extra_decoders.sh) ---


class Iso7816Card:
    """A smart card written from ISO/IEC 7816-3, T=0, direct convention: CLK
    on pin 0, RST on pin 1, I/O on pin 2, open-drain on both sides and
    pulled up. Its etu is 372 cycles of CLK: 744 core cycles, as the test
    checks from the recording that CLK is 5 MHz throughout. A reset is RST
    low for 400 clock cycles or more with CLK running; the answer to reset
    starts 1,000 clock cycles after RST rises (400 to 40,000 are allowed),
    a character every 12 etu. A character is a start bit, 8 data bits
    least significant first, an even parity bit, then the line let go for
    the guard time; the card looks at I/O at 11 etu for an error signal. A
    character from the reader is read in the middle of each bit and must be
    steady from 0.3 to 0.7 of it, have its parity right, and start 12 etu
    or more after the reader's last and 16 or more after the card's. The
    card answers half an etu after the 16 etu it must leave, procedure byte
    first: SELECT (A4) takes its data and answers 90 00 for the master file
    3F00, 6A 82 for any other; READ BINARY (B0) its bytes and 90 00;
    anything else 6D 00."""

    E = 744  # core cycles an etu

    def __init__(self, dut, atr, memory=bytes(range(256))):
        self.dut, self.atr, self.memory = dut, atr, memory
        self.errors, self.commands = [], []
        self.drive, self.n = 1, 0
        self.last_card = self.last_reader = None

    def pin(self, k):
        """What the chip drives on pin k, or None while it is an input."""
        out, oe = int(self.dut.uio_out.value), int(self.dut.uio_oe.value)
        return (out >> k) & 1 if (oe >> k) & 1 else None

    def wire(self):
        return (0 if self.pin(2) == 0 else 1) & self.drive

    def _set(self, level):
        self.drive = level
        drive_pin(self.dut, 2, level)

    async def _wait(self, cycles):
        if cycles > 0:
            await ClockCycles(self.dut.clk, cycles)
            self.n += cycles

    async def _send(self, byte):
        E = self.E
        if self.last_reader is not None and (self.last_card is None or self.last_reader > self.last_card):
            await self._wait(self.last_reader + 16 * E + E // 2 - self.n)
        start = self.n
        for b in [0] + [(byte >> k) & 1 for k in range(8)] + [bin(byte).count("1") % 2]:
            self._set(b)
            await self._wait(E)
        self._set(1)
        await self._wait(E)
        if self.wire() == 0:
            self.errors.append("an error signal on %02x" % byte)
        await self._wait(E)
        self.last_card = start

    async def _receive(self):
        E = self.E
        for _ in range(400 * E // 4):
            if self.wire() == 0:
                break
            await self._wait(4)
        else:
            self.errors.append("no character from the reader")
            raise RuntimeError("no character")
        start = self.n
        if self.last_reader is not None and self.last_reader > (self.last_card or -1) \
                and start - self.last_reader < 12 * E:
            self.errors.append("reader characters %d cycles apart" % (start - self.last_reader))
        if self.last_card is not None and self.last_card > (self.last_reader or -1) \
                and start - self.last_card < 16 * E:
            self.errors.append("the reader sent %d cycles after the card" % (start - self.last_card))
        bits, t = [], 0
        for k in range(10):
            a, b = k * E + 3 * E // 10, k * E + 7 * E // 10
            await self._wait(a - t)
            early = self.wire()
            await self._wait(b - a)
            t = b
            if self.wire() != early:
                self.errors.append("bit %d of a character from the reader not steady" % k)
            bits.append(early)
        await self._wait(10 * E - t)
        byte = sum(bits[1 + k] << k for k in range(8))
        if bits[0] != 0 or sum(bits[1:]) % 2:
            self.errors.append("a character from the reader with its start bit or parity wrong: %02x" % byte)
        self.last_reader = start
        return byte

    async def run(self):
        low = None
        while True:  # RST low with CLK running, then high
            rst = self.pin(1) == 1
            if self.pin(0) is not None and not rst and low is None:
                low = self.n
            if rst and low is not None:
                break
            await self._wait(8)
        if self.n - low < 800:
            self.errors.append("RST low %d clock cycles with CLK running" % ((self.n - low) // 2))
        await self._wait(2000)
        for b in self.atr:
            await self._send(b)
        while True:
            header = [await self._receive() for _ in range(5)]
            ins, p1, p2, p3 = header[1:]
            data = []
            if ins == 0xA4 and p3:
                await self._send(ins)
                data = [await self._receive() for _ in range(p3)]
                answer = [0x90, 0x00] if data == [0x3F, 0x00] else [0x6A, 0x82]
            elif ins == 0xB0:
                answer = [ins] + list(self.memory[(p1 << 8 | p2) & 0xFF:][:p3 or 256]) + [0x90, 0x00]
            else:
                answer = [0x6D, 0x00]
            self.commands.append((bytes(header), bytes(data)))
            for b in answer:
                await self._send(b)


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_iso7816(dut):
    """An ISO 7816-3 card reader: the clock, a cold reset, the card's
    answer to reset 3B 90 11 00 (TA1 11: F 372, D 1; TD1: T=0), then
    SELECT of the master file, 00 A4 00 00 02 with 3F 00, under T=0: the
    procedure byte A4, the two data bytes after it, the status word 90 00.
    The card is written here from ISO/IEC 7816-3. CLK is 5 MHz, the most a
    card may be given during its answer to reset, on a 10 MHz core clock
    (at 50 MHz the same 5 MHz); an etu is 372 cycles of it, 74.4 us, so a
    character takes 893 us and this test 17.5 ms of simulated time: the
    answer to reset alone is 3.6 ms, and ISO 7816-3 allows no faster clock
    or shorter etu before a PPS exchange.

    Two decoders judge the recording, both from test/extra_decoders.sh:
    svenso's iso7816 reads CLK and I/O and counts 372 rising edges of CLK
    to the etu; arthursimas1's arthur_iso7816 reads RST and I/O and takes
    the etu from the length of the TS character's start bit. Each must read
    the answer to reset and the whole command exactly, and each complains
    when one bit of the status word is held low. Neither knows the error
    signal: shown a character repeated after one, svenso's takes the
    signal for a character and arthursimas1's reports an invalid stop bit
    (checked here before trusting them), so the error signal and the
    repetition, both ways, are tested on the reference model
    (sim/test_iso7816.ml) and not shown to them. Both read the direct
    convention; svenso's has no inverse one."""
    await reset(dut)
    dut.dev_mode.value = 0
    dut.uio_in.value = 0xFF
    atr = bytes.fromhex("3b901100")
    card = Iso7816Card(dut, atr)
    task = cocotb.start_soon(card.run())
    trace = sigrok.Trace(dut, {"clk": lambda: card.pin(0) or 0, "rst": lambda: card.pin(1) or 0,
                               "io": card.wire})
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        reader = card_proto.Iso7816(chip, firmware("iso7816"), firmware("iso7816_clk"))
        return reader.reset(), reader.command(0x00, 0xA4, 0x00, 0x00, data=b"\x3f\x00")

    got_atr, result = await session()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    task.cancel()
    assert card.errors == [], card.errors
    assert card.commands == [(bytes.fromhex("00a4000002"), bytes.fromhex("3f00"))], card.commands
    assert got_atr == atr and result == (b"", 0x9000), (got_atr.hex(), result)
    # CLK: 5 MHz from its first rise on, high half of each period.
    clk = trace.level("clk")
    first = next(k for k, (_, v) in enumerate(clk) if v == 1)
    assert all(b - a == 1 for (a, _), (b, _) in zip(clk[first:], clk[first + 1:])), "CLK is not 5 MHz"
    rst_rise = next(t for t, v in trace.level("rst") if v == 1)
    assert (rst_rise - clk[first][0]) // 2 >= 400, "RST rose before 400 clock cycles"
    if sigrok.extra_available():
        svenso = "iso7816:clk=clk:data=io"
        want = (["0x3b", "0x90", "0x11", "0x0", "ATR"]
                + ["0x0", "0xa4", "0x0", "0x0", "0x2", "0xa4", "0x3f", "0x0", "0x90", "0x0", "T=0", "APDU"])
        found = trace.decode(svenso, extra=True)
        assert texts(found) == want, texts(found)
        arthur = "arthur_iso7816:reset=rst:io=io"
        fields = lambda found: [t for t in texts(found) if t not in ("0", "1", "S", "T", "P:0", "P:1")]
        want_a = ["3B", "TS: 3B", "90", "T0: 90", "11", "TA1: 11", "00", "TD1: 00", "ATR",
                  "00", "CLA: 00", "A4", "INS: A4", "00", "P1: 00", "00", "P2: 00", "02", "Lc/Le: 02",
                  "A4", "ACK", "3F", "Data: 3F", "00", "Data: 00", "90", "SW1: 90", "00", "SW2: 00",
                  "T=0 APDU"]
        found_a = trace.decode(arthur, extra=True)
        assert fields(found_a) == want_a, fields(found_a)
        # I/O held low through bit 4 of SW1 (a 1): 90 becomes 80, its
        # parity wrong. svenso's warns and reads 80; arthursimas1's warns,
        # and 80 is no status byte to it.
        start = next(s for s, _, text in found_a if text == "SW1: 90")  # its start bit's leading edge
        held = trace.forced("io", start + 5 * 744, start + 6 * 744, 0)
        wrong = texts(held.decode(svenso, extra=True))
        assert (wrong[:13] == want[:13] and wrong.count("0x90") == 1 and "0x80" in wrong
                and any(t.startswith("CHKSUM ERROR") for t in wrong)), wrong
        wrong_a = fields(held.decode(arthur, extra=True))
        assert (wrong_a[:25] == want_a[:25] and "SW1: 90" not in wrong_a
                and "Invalid Parity Bit" in wrong_a), wrong_a


class TpmDevice:
    """A TPM 2.0 on SPI written from the TCG PC Client Platform TPM Profile
    for TPM 2.0 (PTP), its FIFO interface (TIS) over SPI, mode 0, on the
    SPI controller's pins. A transaction is CS_N low, a header of 4 bytes
    (bit 7 of the first set for a read, bit 6 0, bits 5:0 the size less
    one; then a 24-bit address, 0xD40000 plus the locality times 0x1000
    plus the register), then the data. MISO is 0 through the header but its
    last bit, which is 1 if the TPM is ready and 0 for a wait state,
    decided from the 31 bits before it; each wait byte is 0 but its last
    bit, 1 on the last. Then the bytes a read returns, or 0 while the host
    writes. Every transaction must be exactly that long.

    Registers, locality 0: TPM_ACCESS (81h: valid, the establishment bit;
    a write of requestUse grants the locality, activeLocality relinquishes
    it), TPM_STS (stsValid, commandReady, dataAvail, Expect; burstCount 64;
    tpmFamily 01, TPM 2.0; a write may set one bit only: commandReady,
    tpmGo), TPM_DATA_FIFO, TPM_DID_VID (an Infineon SLB 9670's, 001B15D1h).
    Only TPM_ACCESS may be touched without the locality. The state machine
    is the PTP's: Idle, Ready, Reception (Expect until the command's size is
    in), Execution, Completion (dataAvail until the response is read).
    TPM2_Startup answers TPM_RC_SUCCESS once, TPM_RC_INITIALIZE again, as
    every other command does before it. The TPM inserts [waits] wait states
    on a write to TPM_STS after a response has been read out, the one place
    it is given to need time."""

    def __init__(self, dut, waits=2):
        self.dut, self.waits = dut, waits
        self.errors, self.heard = [], []
        self.access = 0x81
        self.state, self.cmd, self.rsp, self.at, self.started = "idle", bytearray(), b"", 0, False

    def _error(self, what):
        if what not in self.errors:
            self.errors.append(what)

    def _expect(self):
        return len(self.cmd) < 6 or len(self.cmd) < int.from_bytes(self.cmd[2:6], "big")

    def sts(self):
        v = 0x80 | (0x40 if self.state == "ready" else 0)
        v |= 0x08 if self.state == "reception" and self._expect() else 0
        v |= 0x10 if self.state == "completion" and self.at < len(self.rsp) else 0
        return bytes([v, 64, 0, 0x04])

    def waits_for(self, read, addr):
        if (not read and addr >> 1 == 0xD40018 >> 1 and self.state == "completion"
                and self.at >= len(self.rsp)):
            return self.waits
        return 0

    def _check(self, reg):
        if reg != 0 and not self.access & 0x20:
            self._error("a register touched without the locality")

    def read(self, addr, n):
        reg = addr & 0xFFF
        self._check(reg)
        if addr & ~0xFFF != 0xD40000:
            self._error("an address outside locality 0: %06x" % addr)
        if reg == 0x000:
            return bytes([self.access]) + bytes(n - 1)
        if 0x18 <= reg < 0x1C:
            return (self.sts()[reg - 0x18:] + bytes(4))[:n]
        if reg == 0x024:
            if self.state != "completion" or self.at + n > len(self.rsp):
                self._error("a FIFO read with no response there")
            out = (self.rsp[self.at:self.at + n] + b"\xff" * n)[:n]
            self.at += n
            return out
        if 0xF00 <= reg < 0xF04:
            return ((0x001B15D1).to_bytes(4, "little")[reg - 0xF00:] + bytes(4))[:n]
        self._error("a read of register %03x" % reg)
        return b"\xff" * n

    def write(self, addr, data):
        reg = addr & 0xFFF
        self._check(reg)
        if reg == 0x000 and data == b"\x02":
            self.access |= 0x20
        elif reg == 0x000 and data == b"\x20":
            self.access &= ~0x20
        elif reg == 0x018 and data == b"\x40":
            if self.state in ("idle", "ready", "completion"):
                self.state, self.cmd, self.rsp, self.at = "ready", bytearray(), b"", 0
            else:
                self._error("commandReady in state " + self.state)
        elif reg == 0x018 and data == b"\x20":
            if self.state != "reception" or self._expect():
                self._error("tpmGo with no whole command")
            else:
                self._execute()
        elif reg == 0x024 and self.state in ("ready", "reception"):
            self.cmd += data
            self.state = "reception"
            if len(self.cmd) >= 6 and len(self.cmd) > int.from_bytes(self.cmd[2:6], "big"):
                self._error("more command than its size says")
        else:
            self._error("a write of %s to register %03x in state %s" % (data.hex(), reg, self.state))

    def _execute(self):
        tag, size, code = int.from_bytes(self.cmd[0:2], "big"), len(self.cmd), int.from_bytes(self.cmd[6:10], "big")
        if tag != 0x8001:
            rc = 0x01E  # TPM_RC_BAD_TAG
        elif code == 0x144 and not self.started and size == 12:
            self.started, rc = True, 0
        elif code == 0x144 or not self.started:
            rc = 0x100  # TPM_RC_INITIALIZE
        else:
            rc = 0x143  # TPM_RC_COMMAND_CODE
        self.heard.append((code, rc))
        self.rsp = bytes([0x80, 0x01]) + (10).to_bytes(4, "big") + rc.to_bytes(4, "big")
        self.state, self.at = "completion", 0

    def _miso(self, p, bits):
        if p < 31:
            return 0
        if p == 31:
            read = bits[0]
            addr = sum(b << (23 - k) for k, b in enumerate(bits[8:31]))
            self.w = self.waits_for(read, addr)
            return 0 if self.w else 1
        q = p - 32
        if q < 8 * self.w:
            return int(q % 8 == 7 and q // 8 == self.w - 1)
        q -= 8 * self.w
        if q == 0 and bits[0]:
            n = (sum(b << (5 - k) for k, b in enumerate(bits[2:8]))) + 1
            self.data = self.read(sum(b << (23 - k) for k, b in enumerate(bits[8:32])), n)
        if bits[0] and q // 8 < len(self.data):
            return (self.data[q // 8] >> (7 - q % 8)) & 1
        return 0

    def _end(self, bits):
        if len(bits) < 32:
            self._error("a transaction of %d bits" % len(bits))
            return
        read = bits[0]
        n = (sum(b << (5 - k) for k, b in enumerate(bits[2:8]))) + 1
        addr = sum(b << (23 - k) for k, b in enumerate(bits[8:32]))
        if bits[1]:
            self._error("bit 6 of the header set")
        if len(bits) != 32 + 8 * (self.w + n):
            self._error("a transaction of %d bits, not %d" % (len(bits), 32 + 8 * (self.w + n)))
            return
        body = bits[32 + 8 * self.w:]
        data = bytes(sum(b << (7 - k) for k, b in enumerate(body[8 * i:8 * i + 8])) for i in range(n))
        if not read:
            self.write(addr, data)
        self.heard.append(("R" if read else "W", addr, self.data if read else data, self.w))

    async def run(self):
        dut = self.dut
        was_cs, was_sck, bits, p = 1, 0, [], 0
        while True:
            await FallingEdge(dut.clk)  # mid-cycle: the chip's outputs have settled
            out, oe = int(dut.uio_out.value), int(dut.uio_oe.value)
            sck, mosi = out & oe & 1, (out >> 1) & 1
            cs = (out >> 3) & 1 if (oe >> 3) & 1 else 1
            miso = None
            if was_cs and not cs:
                bits, p, self.w, self.data = [], 0, 0, b""
                miso = self._miso(0, bits)
            elif not cs and sck and not was_sck:
                bits.append(mosi)
                p += 1
            elif not cs and was_sck and not sck:
                miso = self._miso(p, bits)
            elif cs and not was_cs:
                self._end(bits)
                miso = 1
            if miso is not None:
                drive_pin(dut, 2, miso)
            was_cs, was_sck = cs, sck


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_tpm_tis_spi(dut):
    """A TPM 2.0 on the SPI controller (spi_fast, 5 Mbit/s at 10 MHz, no
    new firmware), started as a driver starts one: locality 0 requested
    and granted through TPM_ACCESS, TPM_DID_VID read (an Infineon SLB
    9670's), TPM_STS read, then TPM2_Startup(SU_CLEAR) through the FIFO:
    commandReady, the burst count, the command, Expect clear, tpmGo,
    dataAvail, the 10-byte response, and commandReady again, on which the
    TPM inserts two wait states. The TPM is written here from the TCG PC
    Client Platform TPM Profile. The SPI controller holds CS_N low while it
    waits for the host's next byte, so the driver (TpmTis in
    host/card_protocols.py) clocks the wait bytes one at a time inside the
    one selection and reads MISO's last bit of each, as the PTP has a TPM
    driver do; the firmware knows nothing of TPMs.

    Two decoders judge it: ghecko's spi_tpm must read every transaction,
    the wait states included; the TPM TIS pair from sigrok pull request
    88 (tpm_tis_spi, then tpm_fifo_tis on it) must read every transaction,
    name the registers and their fields, and read the command and the
    response. That pair takes the bytes after a header as the data even
    when the header ends in a wait state (it marks the wait and reads the
    wait byte as the first data byte), so it is shown the recording up to
    the transaction with the wait states, and shown that transaction too,
    to check that this is what it does. The DID_VID read held low on MISO
    must change both verdicts. 8 ms of simulated time: each byte is a
    write and a read on the chip's host port, which this testbench clocks
    at 833 kHz; on the SPI side a byte takes 1.6 us."""
    await reset(dut)
    dut.dev_mode.value = 0
    trace = sigrok.Trace(dut, {
        "sck": lambda: int(dut.uio_out.value) & 1,
        "mosi": lambda: (int(dut.uio_out.value) >> 1) & 1,
        "miso": lambda: (int(dut.uio_in.value) >> 2) & 1,
        "cs": lambda: (int(dut.uio_out.value) >> 3) & 1 if (int(dut.uio_oe.value) >> 3) & 1 else 1,
    })
    tpm_dev = TpmDevice(dut)
    task = cocotb.start_soon(tpm_dev.run())
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        tpm = card_proto.TpmTis(pe.SpiController(chip, firmware("spi_fast")))
        access = tpm.request_locality()
        ids = tpm.did_vid()
        sts = tpm.status()
        return access, ids, sts, tpm.command(card_proto.tpm2_startup()), tpm.waits

    access, ids, sts, rsp, waits = await session()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    task.cancel()
    startup = card_proto.tpm2_startup()
    assert tpm_dev.errors == [], tpm_dev.errors
    assert (access, ids, sts, waits) == (0xA1, (0x001B, 0x15D1), 0x80, 2), (access, ids, sts, waits)
    assert rsp == bytes.fromhex("80010000000a00000000"), rsp.hex()
    assert card_proto.tpm2_response_code(rsp) == 0 and (0x144, 0) in tpm_dev.heard, tpm_dev.heard
    if sigrok.extra_available():
        bus = "spi:clk=sck:mosi=mosi:miso=miso:cs=cs"
        ghecko = bus + ",spi_tpm"
        txs = [("Write", "TPM_ACCESS_0", "02"), ("Read", "TPM_ACCESS_0", "a1"),
               ("Read", "TPM_DID_VID_0", "d1151b00"), ("Read", "TPM_STS_0", "80"),
               ("Write", "TPM_STS_0", "40"), ("Read", "TPM_STS_0", "c0400004"),
               ("Write", "TPM_DATA_FIFO_0", startup.hex()), ("Read", "TPM_STS_0", "80"),
               ("Write", "TPM_STS_0", "20"), ("Read", "TPM_STS_0", "90"),
               ("Read", "TPM_DATA_FIFO_0", rsp.hex()), ("Read", "TPM_STS_0", "80")]
        want = [t for op, reg, data in txs for t in (op, "Register: " + reg, data)]
        want += ["Write", "Register: TPM_STS_0", "Wait", "40"]
        found = trace.decode(ghecko, "spi_tpm", extra=True)
        assert texts(found) == want, texts(found)
        pr88 = bus + ",tpm_tis_spi,tpm_fifo_tis"

        def tis(read, addr, data, fields):
            n, data = len(data) // 2, data.upper()
            arrow = "%X -> %s" if read else "%X <- %s"
            return ["%s %d" % ("R" if read else "W", n), "%X" % addr, data, arrow % (addr, data), fields]

        want88 = (tis(0, 0xD40000, "02", "TPM_ACCESS_0={requestUse=1 (request)}(1b)")
                  + tis(1, 0xD40000, "a1", "TPM_ACCESS_0={tpmRegValidSts=1,activeLocality=1,tpmEstablishment=1}(1b)")
                  + tis(1, 0xD40F00, "d1151b00", "TPM_DID_VID_0={DID=27,VID=Infineon}(4b)")
                  + tis(1, 0xD40018, "80", "TPM_STS_0={stsValid=1,selfTestDone=0}(1b)")
                  + tis(0, 0xD40018, "40", "TPM_STS_0={commandReady=1}(1b)")
                  + tis(1, 0xD40018, "c0400004", "TPM_STS_0={tpmFamily=TPM2_0,burstCount=64,stsValid=1,"
                        "commandReady=1,selfTestDone=0}(4b)")
                  + tis(0, 0xD40024, startup.hex(), "TPM_DATA_FIFO_0=" + startup.hex()) + ["TpmState.Ready"]
                  + tis(1, 0xD40018, "80", "TPM_STS_0={stsValid=1,selfTestDone=0}(1b)")
                  + tis(0, 0xD40018, "20", "TPM_STS_0={tpmGo=1}(1b)")
                  + ["Startup (0144): " + startup.hex().upper(), "TpmState.Reception"]
                  + tis(1, 0xD40018, "90", "TPM_STS_0={stsValid=1,dataAvail=1,selfTestDone=0}(1b)")
                  + ["TpmState.Execution"]
                  + tis(1, 0xD40024, rsp.hex(), "TPM_DATA_FIFO_0=" + rsp.hex())
                  + tis(1, 0xD40018, "80", "TPM_STS_0={stsValid=1,selfTestDone=0}(1b)")
                  + ["Success (0000): " + rsp.hex().upper(), "TpmState.Completion"])
        last = [t for t, v in trace.level("cs") if v == 0][-1]  # the transaction with the wait states
        found88 = trace.decode(pr88, "tpm_tis_spi,tpm_fifo_tis", end=last, extra=True)
        assert texts(found88) == want88, texts(found88)
        # Shown the last transaction, it marks the wait state, takes the
        # wait byte (MOSI 00) for the data, then the real byte for a header.
        whole = texts(trace.decode(pr88, "tpm_tis_spi,tpm_fifo_tis", extra=True))
        assert whole[:len(want88)] == want88 and whole[len(want88):] == [
            "W 1", "D40018", "wait state", "00", "D40018 <- 00", "TPM_STS_0={}(1b)",
            "Only one field may be set at a time when writing to TPM_STS_X", "TpmState.Idle",
            "unexpected duplex operation", "W 1"], whole[len(want88):]
        # MISO held low through the DID_VID read's data: no device, no vendor.
        a, b = next((a, b) for a, b, text in found if text == "d1151b00")
        held = trace.forced("miso", a, b, 0)
        wrong = texts(held.decode(ghecko, "spi_tpm", extra=True))
        assert wrong == want[:8] + ["00000000"] + want[9:], wrong
        wrong88 = texts(held.decode(pr88, "tpm_tis_spi,tpm_fifo_tis", end=last, extra=True))
        assert wrong88[:12] + wrong88[15:] == want88[:12] + want88[15:] and wrong88[12:15] == [
            "00000000", "D40F00 -> 00000000", "TPM_DID_VID_0={DID=0,VID=<unknown>}(4b)"], wrong88[10:16]


class SpiCpha1Part:
    """A part on the SPI controller's pins (P0 SCK, P1 MOSI, P2 MISO, P3
    CS_N with a pull-up) for CPHA=1 modes: mode 1 (cpol=0, leading edge
    rising, trailing edge falling) and mode 3 (cpol=1, leading edge falling,
    trailing edge rising). MISO shifts out on each leading edge and MOSI is
    sampled on each trailing edge, MSB first. Subclasses implement
    byte_received(b) returning the next MISO byte to shift out (or None for
    0xFF), and optionally reset_transfer() on CS falling."""

    def __init__(self, dut, cpol):
        self.dut, self.cpol = dut, cpol
        self.was_cs, self.was_sck, self.miso = 1, cpol, 1
        self.sck_at_select = None
        self._rx_bits, self._tx_bits = [], []

    def reset_transfer(self):
        pass

    def byte_received(self, byte):
        return 0xFF

    def queue_tx(self, byte):
        self._tx_bits = [(byte >> k) & 1 for k in range(7, -1, -1)]

    async def run(self):
        dut = self.dut
        while True:
            await FallingEdge(dut.clk)  # mid-cycle: chip outputs have settled
            out, oe = int(dut.uio_out.value), int(dut.uio_oe.value)
            sck = (out & 1) if (oe & 1) else self.cpol
            mosi = (out >> 1) & 1
            cs = (out >> 3) & 1 if (oe >> 3) & 1 else 1
            if self.was_cs and not cs:
                self.sck_at_select = sck
                self._rx_bits, self._tx_bits = [], [0] * 8
                self.reset_transfer()
            elif not cs and sck != self.was_sck:
                leading = (sck != self.cpol)
                if leading:
                    self.miso = self._tx_bits.pop(0) if self._tx_bits else 1
                else:
                    self._rx_bits.append(mosi)
                    if len(self._rx_bits) == 8:
                        val = sum(b << (7 - i) for i, b in enumerate(self._rx_bits))
                        self._rx_bits = []
                        nxt = self.byte_received(val)
                        self.queue_tx(0xFF if nxt is None else nxt)
            elif cs and not self.was_cs:
                self.miso = 1
            if cs:
                self.miso = 1
            dut.uio_in.value = (int(dut.uio_in.value) & ~4) | (self.miso << 2)
            self.was_cs, self.was_sck = cs, sck


def spi_mode_start(chip, name, half):
    """Loads spi_mode1 or spi_mode3 and sets its half-period H."""
    chip.stop()
    chip.load(firmware(name))
    chip.configure(set_base=0, set_count=1, out_base=1, out_count=3, in_base=2)
    chip.set_pin_modes({0: pe.PUSH_PULL, 1: pe.PUSH_PULL, 3: pe.PUSH_PULL})
    chip.run()
    chip.push(half)


class Adxl345(SpiCpha1Part):
    """Analog Devices ADXL345 3-axis accelerometer in 4-wire SPI mode 3
    (CPOL=1, CPHA=1), from the datasheet: bit 7 is R/W, bit 6 is MB
    (multi-byte auto-increment), bits 5..0 are the register address."""

    def __init__(self, dut, axes=(0x1234, 0x5678, 0x0100)):
        super().__init__(dut, cpol=1)
        x, y, z = axes
        self.regs = {
            0x00: 0xE5,  # DEVID
            0x2C: 0x0A,
            0x2D: 0x00,
            0x31: 0x00,
            0x32: x & 0xFF, 0x33: (x >> 8) & 0xFF,
            0x34: y & 0xFF, 0x35: (y >> 8) & 0xFF,
            0x36: z & 0xFF, 0x37: (z >> 8) & 0xFF,
        }
        self.reset_transfer()

    def reset_transfer(self):
        self.addr, self.reading, self.mb = None, False, False

    def byte_received(self, byte):
        if self.addr is None:
            self.reading = bool(byte & 0x80)
            self.mb = bool(byte & 0x40)
            self.addr = byte & 0x3F
            return self.regs.get(self.addr, 0x00) if self.reading else 0x00
        if not self.reading:
            self.regs[self.addr] = byte
            if self.mb:
                self.addr = (self.addr + 1) & 0x3F
            return 0x00
        if self.mb:
            self.addr = (self.addr + 1) & 0x3F
        return self.regs.get(self.addr, 0x00)


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_adxl345(dut):
    """An ADXL345 3-axis accelerometer over SPI mode 3 (CPOL=1, CPHA=1):
    read DEVID (0xE5), configure DATA_FORMAT (full resolution, +/-16 g),
    BW_RATE (100 Hz) and POWER_CTL (measurement mode), then burst-read all
    six axis data bytes (DATAX0..DATAZ1). sigrok's ADXL345 decoder, on its
    SPI decoder in mode 3, must decode every register and axis reading."""
    await reset(dut)
    dut.dev_mode.value = 0
    part = Adxl345(dut, axes=(0x1234, 0x5678, 0x0100))
    trace = sigrok.Trace(dut, {
        "sck": lambda: (int(dut.uio_out.value) & 1) if (int(dut.uio_oe.value) & 1) else 1,
        "mosi": lambda: (int(dut.uio_out.value) >> 1) & 1,
        "miso": lambda: (int(dut.uio_in.value) >> 2) & 1,
        "cs": lambda: (int(dut.uio_out.value) >> 3) & 1 if (int(dut.uio_oe.value) >> 3) & 1 else 1,
    })
    dev = cocotb.start_soon(part.run())
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        spi_mode_start(chip, "spi_mode3", half=4)
        devid = spi_slow_transfer(chip, [0x80, 0x00])[1]
        spi_slow_transfer(chip, [0x31, 0x0B])  # DATA_FORMAT: full res, +/-16 g
        spi_slow_transfer(chip, [0x2C, 0x0A])  # BW_RATE: 100 Hz, normal op
        spi_slow_transfer(chip, [0x2D, 0x08])  # POWER_CTL: measurement mode
        raw = spi_slow_transfer(chip, [0xF2, 0, 0, 0, 0, 0, 0])[1:]
        return devid, raw

    devid, raw = await session()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    dev.cancel()
    assert part.sck_at_select == 1, f"mode 3 SCK must idle high, saw {part.sck_at_select}"
    assert devid == 0xE5, hex(devid)
    assert part.regs[0x31] == 0x0B and part.regs[0x2C] == 0x0A and part.regs[0x2D] == 0x08
    assert raw == bytes([0x34, 0x12, 0x78, 0x56, 0x00, 0x01]), raw.hex()
    if sigrok.extra_available():
        stack = "spi:clk=sck:mosi=mosi:miso=miso:cs=cs:cpol=1:cpha=1,adxl345"
        want_reg = [
            "READ REG", "SINGLE BYTE", "ADDRESS: 0x00", "0",
            "WRITE REG", "SINGLE BYTE", "ADDRESS: 0x31", "DATA_FORMAT",
            "WRITE REG", "SINGLE BYTE", "ADDRESS: 0x2C", "BW_RATE",
            "WRITE REG", "SINGLE BYTE", "ADDRESS: 0x2D", "POWER_CTL",
            "READ REG", "MULTIPLE BYTES", "ADDRESS: 0x32",
            "DATAX0", "DATAX1", "DATAY0", "DATAY1", "DATAZ0", "DATAZ1",
        ]
        found_reg = trace.decode(stack, "adxl345=reg", extra=True)
        assert texts(found_reg) == want_reg, texts(found_reg)
        found_data = trace.decode(stack, "adxl345=data", extra=True)
        got_data = texts(found_data)
        for item in ("229", "Full resolution", "+/-16 g", "100.000000", "Measurement mode",
                     "X: 0x1234", "Y: 0x5678", "Z: 0x0100"):
            assert item in got_data, got_data
        # MISO held low through the X-axis reading: must read X: 0x0000.
        a, b = next((a, b) for a, b, text in found_data if text == "X: 0x1234")
        wrong = texts(trace.forced("miso", a, b, 0).decode(stack, "adxl345=data", extra=True))
        assert "X: 0x0000" in wrong and "X: 0x1234" not in wrong and "Y: 0x5678" in wrong, wrong


class St25r39xx(SpiCpha1Part):
    """STMicroelectronics ST25R3916 NFC reader in SPI mode 1 (CPOL=0, CPHA=1),
    from DS12484: 0x00..0x3F Space A write, 0x40..0x7F Space A read, 0x80
    FIFO write, 0x9F FIFO read, 0xC0..0xE8 direct command, 0xFB Space B
    prefix."""

    def __init__(self, dut, rx_fifo=b"\x04\x00\xAB\xCD"):
        super().__init__(dut, cpol=0)
        self.regs_a = {0x3F: 0x28}  # ICIDENT: ST25R3916 rev 0
        self.regs_b = {}
        self.tx_fifo = bytearray()
        self.rx_fifo = list(rx_fifo)
        self.cmds = []
        self.reset_transfer()

    def reset_transfer(self):
        self.mode, self.addr, self.space_b = None, 0, False

    def byte_received(self, byte):
        if self.mode is None:
            if byte == 0xFB:
                self.space_b = True
                return 0x00
            if byte == 0x80:
                self.mode = "fifow"
                return 0x00
            if byte == 0x9F:
                self.mode = "fifor"
                return self.rx_fifo.pop(0) if self.rx_fifo else 0x00
            if 0xC0 <= byte <= 0xE8:
                self.cmds.append(byte)
                self.mode = "cmd"
                return 0x00
            if (byte & 0xC0) == 0x00:
                self.mode, self.addr = "write", byte & 0x3F
                return 0x00
            if (byte & 0xC0) == 0x40:
                self.mode, self.addr = "read", byte & 0x3F
                table = self.regs_b if self.space_b else self.regs_a
                return table.get(self.addr, 0x00)
            return 0x00
        if self.mode == "write":
            table = self.regs_b if self.space_b else self.regs_a
            table[self.addr] = byte
            self.addr = (self.addr + 1) & 0x3F
            return 0x00
        if self.mode == "read":
            self.addr = (self.addr + 1) & 0x3F
            table = self.regs_b if self.space_b else self.regs_a
            return table.get(self.addr, 0x00)
        if self.mode == "fifow":
            self.tx_fifo.append(byte)
            return 0x00
        if self.mode == "fifor":
            return self.rx_fifo.pop(0) if self.rx_fifo else 0x00
        return 0x00


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_st25r39xx(dut):
    """An ST25R3916 NFC reader over SPI mode 1 (CPOL=0, CPHA=1): read
    ICIDENT (0x28), send SET_DEFAULT, burst-write OPCTRL and MODEDEF,
    write Space B CORRCONF1, load the FIFO, send TXREQA, and read the
    tag response from the FIFO. sigrok's st25r39xx_spi decoder, on its
    SPI decoder in mode 1, must decode every register, command and FIFO
    transfer with zero warnings."""
    await reset(dut)
    dut.dev_mode.value = 0
    part = St25r39xx(dut, rx_fifo=bytes([0x04, 0x00, 0xAB, 0xCD]))
    trace = spi_part_trace(dut)
    dev = cocotb.start_soon(part.run())
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        spi_mode_start(chip, "spi_mode1", half=4)
        icident = spi_slow_transfer(chip, [0x7F, 0x00])[1]
        spi_slow_transfer(chip, [0xC1])              # SET_DEFAULT
        spi_slow_transfer(chip, [0x02, 0xC8, 0x08])  # OPCTRL, MODEDEF
        spi_slow_transfer(chip, [0xFB, 0x0C, 0x51])  # Space B: CORRCONF1
        spi_slow_transfer(chip, [0x80, 0x93, 0x20])  # FIFO write
        spi_slow_transfer(chip, [0xC6])              # TXREQA
        fifo = spi_slow_transfer(chip, [0x9F, 0, 0, 0, 0])[1:]
        return icident, fifo

    icident, fifo = await session()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    dev.cancel()
    assert part.sck_at_select == 0, f"mode 1 SCK must idle low, saw {part.sck_at_select}"
    assert icident == 0x28, hex(icident)
    assert part.regs_a[0x02] == 0xC8 and part.regs_a[0x03] == 0x08
    assert part.regs_b[0x0C] == 0x51
    assert part.cmds == [0xC1, 0xC6] and bytes(part.tx_fifo) == bytes([0x93, 0x20])
    assert fifo == bytes([0x04, 0x00, 0xAB, 0xCD]), fifo.hex()
    if sigrok.extra_available():
        stack = "spi:clk=sck:mosi=mosi:miso=miso:cs=cs:cpol=0:cpha=1,st25r39xx_spi"
        want = [
            "Read: ICIDENT (3F) = 28",
            "Cmd SET_DEFAULT",
            "Write: OPCTRL (02) = C8 08",
            "WriteB: CORRCONF1 (0C) = 51",
            "FIFOW: 93 20",
            "Cmd TXREQA",
            "FIFOR: 04 00 AB CD",
        ]
        found = trace.decode(stack, "st25r39xx_spi", extra=True)
        assert texts(found) == want, texts(found)
        assert texts(trace.decode(stack, "st25r39xx_spi=warnings", extra=True)) == []
        # MISO held low through the FIFO read: must read 00 00 00 00.
        a, b = next((a, b) for a, b, text in found if text == "FIFOR: 04 00 AB CD")
        wrong = texts(trace.forced("miso", a, b, 0).decode(stack, "st25r39xx_spi", extra=True))
        assert wrong == want[:-1] + ["FIFOR: 00 00 00 00"], wrong


class NunchukDevice(I2cDevice):
    """A Nintendo Wii Nunchuk at I2C address 0x52: accepts the two-byte
    init write [0x40, 0x00] and returns a 6-byte stick/accelerometer/button
    report on each 6-byte read."""

    def __init__(self, report, **pins):
        self.addr = 0x52
        self.report = list(report)
        self.writes = []
        self._idx = 0
        super().__init__(**pins)

    def handle_start(self):
        self._idx = 0

    async def handle_write(self, data):
        self.writes.append(data)

    async def handle_read(self):
        val = self.report[self._idx] if self._idx < len(self.report) else 0xFF
        self._idx += 1
        return val


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_nunchuk(dut):
    """A Nintendo Wii Nunchuk on the I2C controller (i2c.hex): send the
    0x40 0x00 init sequence, then read the 6-byte controller report.
    sigrok's nunchuk decoder, on its I2C decoder, must decode the init and
    the full stick/accelerometer/button summary with zero warnings."""
    await reset(dut)
    trace = i2c_trace(dut)
    # SX=128, SY=128, AX=512, AY=512, AZ=512, Z=pressed (bit 0 = 0), C=not pressed (bit 1 = 1).
    report = [0x80, 0x80, 0x80, 0x80, 0x80, 0x02]
    dev, transfer, write_bytes, _ = await i2c_session(
        dut, 0x52, device=lambda **pins: NunchukDevice(report, **pins))
    await transfer(write_bytes([0x40, 0x00]))
    await ClockCycles(dut.clk, 200)
    read_words = [i2c_write_word((0x52 << 1) | 1, False)] + [
        i2c_read_word(k == 5) for k in range(6)]
    reports = await transfer(read_words)
    await ClockCycles(dut.clk, 2000)
    trace.stop()
    assert dev.writes == [0x40, 0x00], dev.writes
    assert [rev8(r & 0xFF) for r in reports[1:]] == report, reports
    if sigrok.extra_available():
        stack = "i2c,nunchuk"
        regs = trace.decode(stack, "nunchuk=regs", extra=True)
        assert "Initialize Nunchuk" in texts(regs), texts(regs)
        assert texts(trace.decode(stack, "nunchuk=warnings", extra=True)) == []
        want = "Analog stick: 128/128, accelerometer: 512/512/512, Z: pressed, C: not pressed"
        summaries = trace.decode(stack, "nunchuk=summaries", extra=True)
        assert texts(summaries) == [want], texts(summaries)
        # SDA held low through the first report byte (SX): stick X becomes 0.
        a, b = next((a, b) for a, b, text in regs if text == "Analog stick X position: 0x80")
        wrong = texts(trace.forced("sda", a, b, 0).decode(stack, "nunchuk=summaries", extra=True))
        assert wrong == [want.replace("128/128", "0/128")], wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_ssi32(dut):
    """Bosch 32-bit Synchronous Serial Interface (SSI32) over the SPI
    controller (spi_fast.hex): a full-duplex 8-byte CTRL frame followed by
    a 4-byte ACK frame. sigrok's ssi32 decoder, on its SPI decoder, must
    decode both TX and RX CTRL and ACK frames."""
    ctrl_tx = bytes([0x01, 0x02, 0x04, 0xAA, 0xDE, 0xAD, 0xBE, 0xEF])
    ctrl_rx = bytes([0x01, 0x02, 0x04, 0x55, 0xCA, 0xFE, 0x12, 0x34])
    ack_tx = bytes([0x81, 0x00, 0x00, 0x00])
    ack_rx = bytes([0x82, 0x00, 0x00, 0x00])
    trace = await spi_device_session(dut, [(ctrl_tx, ctrl_rx), (ack_tx, ack_rx)])
    if sigrok.extra_available():
        stack = SPI_BUS + ",ssi32:msgsize=8"
        want_tx = ["> CTRL:0x01, LUN:0x02, SIZE:0x04, CRC:0xaa, DATA:0xdeadbeef", "> ACK:0x81"]
        want_rx = ["< CTRL:0x01, LUN:0x02, SIZE:0x04, CRC:0x55, DATA:0xcafe1234", "< ACK:0x82"]
        found_tx = trace.decode(stack, "ssi32=tx", extra=True)
        found_rx = trace.decode(stack, "ssi32=rx", extra=True)
        assert texts(found_tx) == want_tx, texts(found_tx)
        assert texts(found_rx) == want_rx, texts(found_rx)
        # MISO held low through the RX CTRL frame: payload no longer 0xcafe1234.
        a, b = found_rx[0][0], found_rx[0][1]
        wrong = texts(trace.forced("miso", a, b, 0).decode(stack, "ssi32=rx", extra=True))
        assert wrong[0] != want_rx[0] and wrong[1] == want_rx[1], wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_st7735(dut):
    """A Sitronix ST7735 TFT LCD controller on the SPI controller
    (spi_controller.hex with out_count=4): pin 4 drives D/C (push-pull low
    for commands, input pulled high for data). Sends SWRESET, SLPOUT,
    COLMOD (16-bit), CASET, RAMWR (one red pixel 0xF800), DISPON and a
    trailing NOP to flush the last description. sigrok's st7735 decoder
    must name every command."""
    await reset(dut)
    dut.dev_mode.value = 0
    trace = sigrok.Trace(dut, {
        "sck": lambda: int(dut.uio_out.value) & int(dut.uio_oe.value) & 1,
        "mosi": lambda: (int(dut.uio_out.value) >> 1) & 1,
        "cs": lambda: (int(dut.uio_out.value) >> 3) & 1 if (int(dut.uio_oe.value) >> 3) & 1 else 1,
        "dc": lambda: (int(dut.uio_out.value) >> 4) & 1 if (int(dut.uio_oe.value) >> 4) & 1 else 1,
    })
    chip = pe.Chip(sim_port(dut))

    @bridge
    def session():
        spi_slow_start(chip, half=2, out_count=4)
        cmd_modes = {0: pe.PUSH_PULL, 1: pe.PUSH_PULL, 3: pe.PUSH_PULL, 4: pe.PUSH_PULL}
        data_modes = {0: pe.PUSH_PULL, 1: pe.PUSH_PULL, 3: pe.PUSH_PULL}

        def send(c, payload=()):
            chip.set_pin_modes(cmd_modes)
            spi_slow_transfer(chip, [c])
            if payload:
                chip.set_pin_modes(data_modes)
                spi_slow_transfer(chip, payload)

        send(0x01)                               # SWRESET
        send(0x11)                               # SLPOUT
        send(0x3A, [0x05])                       # COLMOD: 16-bit/pixel
        send(0x2A, [0x00, 0x00, 0x00, 0x7F])     # CASET
        send(0x2C, [0xF8, 0x00])                 # RAMWR
        send(0x29)                               # DISPON
        send(0x00)                               # NOP (flushes DISPON)

    await session()
    await ClockCycles(dut.clk, 200)
    trace.stop()
    if sigrok.extra_available():
        decoder = "st7735:cs=cs:clk=sck:mosi=mosi:dc=dc"
        want = [
            "SWRESET: Software reset",
            "SLPOUT: Sleep out & booster on",
            "COLMOD: Interface pixel format",
            "CASET: Column address set",
            "RAMWR: Memory write",
            "DISPON: Display on",
        ]
        found = trace.decode(decoder, "st7735=descriptions", extra=True)
        assert texts(found) == want, texts(found)
        # MOSI held high through COLMOD's command byte: becomes unknown 0xFF.
        a, b = next((a, b) for a, b, text in found if text == "COLMOD: Interface pixel format")
        wrong = texts(trace.forced("mosi", a, a + 200, 1).decode(decoder, "st7735=descriptions", extra=True))
        assert "COLMOD: Interface pixel format" not in wrong and wrong[:2] == want[:2], wrong


@cocotb.test(timeout_time=60, timeout_unit="ms")
async def test_adns5020(dut):
    """An Avago ADNS-5020 optical mouse sensor on the SPI controller
    (spi_fast.hex): Chip_Reset write, Mouse_Control write, Product_ID read
    and Delta_X read. sigrok's adns5020 decoder, on its SPI decoder, must
    decode every register access with zero warnings."""
    transfers = [
        (bytes([0xBA, 0x5A]), bytes(2)),  # write Chip_Reset (0x3A) = 0x5A
        (bytes([0x8D, 0x01]), bytes(2)),  # write Mouse_Control (0x0D) = 0x01
        (bytes([0x00, 0x12]), bytes(2)),  # read Product_ID (0x00) = 18
        (bytes([0x03, 0x07]), bytes(2)),  # read Delta_X (0x03) = 7
    ]
    trace = await spi_device_session(dut, transfers)
    if sigrok.extra_available():
        stack = SPI_BUS + ",adns5020"
        want = ["Chip_Reset: 0x5a", "Mouse_Control: 0x1", "Product_ID: 18", "Delta_X: 7"]
        found = trace.decode(stack, "adns5020", extra=True)
        assert texts(found) == want, texts(found)
        assert texts(trace.decode(stack, "adns5020=warnings", extra=True)) == []
        # MOSI held high through Delta_X: no longer Delta_X: 7.
        a, b = next((a, b) for a, b, text in found if text == "Delta_X: 7")
        wrong = texts(trace.forced("mosi", a, b, 1).decode(stack, "adns5020", extra=True))
        assert wrong[:-1] == want[:-1] and wrong[-1] != want[-1], wrong


# --- The same four codes, with their frames made on the chip -------------
# RC-6, EM4100, Qi and Morse again, judged the same way, but with firmware
# that makes the whole frame: the host sends only the payload. (At the end
# of the file, with their driver's import, so that the line numbers the
# playground page links to stay put.)

import coded_protocols as coded  # noqa: E402

@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_rc6_on_chip(dut):
    """RC-6 with the frame made on the chip (rc6_tx): the host sends the
    mode, the toggle bit, the address and the command. The bursts must be
    whole numbers of carrier periods, as RC-6's rules give them, and
    sigrok's RC-6 decoder must read every field."""
    await reset(dut)
    trace = sigrok.Trace(dut, {"ir": ir_receiver(dut, 0, 417)})  # 1.5 carrier periods
    led = pin_trace(dut, led=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        coded.Rc6(chip, firmware("rc6_tx")).send(0x04, 0x0C, toggle=1)

    await play()
    await ClockCycles(dut.clk, 300_000)
    trace.stop()
    led.stop()
    rises = [t for t, v in led.level("led") if v == 1][1:]  # [0]: before the pin drives
    bursts, n = [], 1
    for a, b in zip(rises, rises[1:]):
        if b - a == 278:  # one carrier period, 36.0 kHz
            n += 1
        else:
            bursts.append(n)
            n = 1
    bursts.append(n)
    bits = "1000" "T" "00000100" "00001100"
    halves = "11111100" + "".join(
        ("1100" if i == 4 else "10" if bit == "1" else "01") for i, bit in enumerate(bits))
    want_bursts = [16 * len(run) for run in halves.split("0") if run]
    assert bursts == want_bursts, (bursts, want_bursts)
    # Every burst starts a whole number of units (16 periods) after the
    # leader's: the silences are exact too.
    starts = [rises[0]] + [b for a, b in zip(rises, rises[1:]) if b - a != 278]
    assert all((s - starts[0]) % (16 * 278) == 0 for s in starts), starts
    if sigrok.available():
        decoder = "ir_rc6:polarity=active-high"
        fields = lambda found: [t for t in texts(found) if len(t) > 3]
        found = trace.decode(decoder)
        want = ["Synchronisation", "Startbit", "Field: 0", "Toggle: 1", "Address: 04", "Data: 0C"]
        assert fields(found) == want, fields(found)
        a, b = next((a, b) for a, b, text in found if text.startswith("Data"))
        wrong = fields(trace.forced("ir", b - 10_000, b + 1_000, 0).decode(decoder))
        assert wrong != want, wrong


@cocotb.test(timeout_time=300, timeout_unit="ms")
async def test_qi_on_chip(dut):
    """Qi with the packet made on the chip (qi_tx): the host sends the
    header and the message, and the chip adds the preamble, each byte's
    start, parity and stop bits and the checksum. Every time between
    changes must be a half bit or a whole one; sigrok's Qi decoder must read
    the bytes, their parities and the checksums."""
    await reset(dut)
    trace = pin_trace(dut, qi=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        qi = coded.QiTx(chip, firmware("qi_tx"))
        qi.send(0x01, [0x80])
        qi.send(0x28, [0x12, 0x34])
        qi.flush()

    await play()
    # The last word is taken as its byte starts: that byte and the
    # checksum's are still to go, 22 bits of 5000 cycles, and the rest.
    await ClockCycles(dut.clk, 160_000)
    trace.stop()
    edges = [t for t, _ in trace.level("qi")][2:]  # [0], [1]: before the pin drives, and its first low
    gaps = [b - a for a, b in zip(edges, edges[1:])]
    assert {g for g in gaps if g < 10_000} == {2500, 5000}, sorted(set(gaps))
    assert len([g for g in gaps if g >= 10_000]) == 2, sorted(set(gaps))
    if sigrok.available():
        found = trace.decode("qi")
        want = ["01", "80", "81", "Signal Strength: 128", "Checksum OK",
                "28", "12", "34", "0e", "Proprietary", "Checksum OK"]
        assert [t for t in texts(found) if "err" in t.lower()] == [], texts(found)
        got = [t for t in texts(found) if t in want or "Checksum" in t or ":" in t]
        assert got == want, got
        a, b = next((a, b) for a, b, text in found if text == "80")
        wrong = texts(trace.forced("qi", a + 6250, a + 11_250, 0).decode("qi"))
        assert "Signal Strength: 128" not in wrong, wrong


@cocotb.test(timeout_time=300, timeout_unit="ms")
async def test_em4100_on_chip(dut):
    """An EM4100 tag with the frame made on the chip (em4100_tx): the host
    sends the version and the number, a nibble a word, and the chip adds
    the header, the row and column parities and the stop bit, twice over
    with no gap. sigrok's EM4100 decoder must find no error and the tag's
    number."""
    await reset(dut)
    trace = pin_trace(dut, data=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        tag = coded.Em4100Tag(chip, firmware("em4100_tx"))
        tag.send(0x06, 0x001259E3, repeats=2)
        tag.flush()

    await play()
    await ClockCycles(dut.clk, 60_000)
    trace.stop()
    edges = [t for t, _ in trace.level("data")][2:]
    gaps = {b - a for a, b in zip(edges, edges[1:])}
    assert gaps == {2560, 5120}, gaps  # half a bit and a whole one: 256 us, 512 us
    rows = [[(n >> k) & 1 for k in (3, 2, 1, 0)] for n in (0, 6, 0, 0, 1, 2, 5, 9, 0xE, 3)]
    bits = ([1] * 9 + [b for r in rows for b in r + [sum(r) % 2]]
            + [sum(r[k] for r in rows) % 2 for k in range(4)] + [0])
    want = "".join("10" if b else "01" for b in bits) * 2
    changes = trace.level("data")
    level_at = lambda t: [v for at, v in changes if at <= t][-1]
    got = "".join(str(level_at(edges[0] + 1280 + 2560 * k)) for k in range(256))
    assert got == want
    assert level_at(edges[-1] + 1) == 0  # low again after the last
    if sigrok.available():
        found = trace.decode("em4100")
        tags = lambda found: [t for t in texts(found) if t.startswith("Tag")]
        assert tags(found) == ["Tag: 06001259E3"], tags(found)
        start = next(a for a, b, text in found if text.startswith("Tag"))
        assert [t for a, b, t in found if "ERROR" in t and a >= start] == [], texts(found)
        a = next(a for a, b, t in found if a >= start and t == "Data: 5")
        wrong = trace.forced("data", a, a + 10_240, 0).decode("em4100")
        assert tags(wrong) == [], tags(wrong)


@cocotb.test(timeout_time=300, timeout_unit="ms")
async def test_morse_on_chip(dut):
    """Morse keyed by the chip (morse_tx), a dot of 0.5 ms: the host sends
    each letter's dots and dashes, and the chip times every mark and gap.
    sigrok's Morse decoder must read the letters and the words."""
    await reset(dut)
    trace = pin_trace(dut, data=0)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        key = coded.MorseKey(chip, firmware("morse_tx"), unit_ms=0.5)
        key.send("sos pe 73")
        key.flush()

    await play()
    await ClockCycles(dut.clk, 120_000)
    trace.stop()
    level = trace.level("data")[2:]  # [0], [1]: before the pin drives, and its first low
    marks = [(b[0] - a[0]) // 5000 for a, b in zip(level, level[1:]) if a[1] == 1]
    spaces = [(b[0] - a[0]) // 5000 for a, b in zip(level, level[1:]) if a[1] == 0]
    assert all((b[0] - a[0]) % 5000 == 0 for a, b in zip(level, level[1:]))
    assert marks == [1, 1, 1, 3, 3, 3, 1, 1, 1, 1, 3, 3, 1, 1, 3, 3, 1, 1, 1, 1, 1, 1, 3, 3], marks
    # inside a letter 1, between letters 3, between words 7
    assert spaces == [1, 1, 3, 1, 1, 3, 1, 1, 7, 1, 1, 1, 3, 7, 1, 1, 1, 1, 3, 1, 1, 1, 1], spaces
    if sigrok.available():
        decoder = "morse:timeunit=0.0005"
        found = texts(trace.decode(decoder, "morse=word"))
        assert found == ["sos", "pe", "73"], found
        start = level[6][0]  # the o's first dash
        assert level[6][1] == 1 and level[7][0] - start == 15_000
        wrong = texts(trace.forced("data", start + 5000, start + 15_000, 0).decode(decoder, "morse=word"))
        assert wrong and wrong[0] != "sos", wrong



# Infrared through IRMP: sigrok's ir_irmp decoder hands the receiver's output
# to IRMP, a C library that knows about 50 infrared protocols and names the
# one it finds, with its address and command. It is a second judge, written
# by people who did not write sigrok's RC-5 and SIRC decoders, for the frames
# the chip's own RC-5 and SIRC firmware make.


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_rc5_irmp(dut):
    """RC-5 from the chip's RC-5 firmware, given to IRMP as a receiver
    module would report the LED: IRMP must name RC-5, the address and
    the command, and must not, with the last burst blanked out."""
    await reset(dut)
    trace = sigrok.Trace(dut, {"ir": ir_receiver(dut, 0, 417)})  # 1.5 carrier periods
    chip = pe.Chip(sim_port(dut))

    @bridge
    def play():
        more.Rc5Tx(chip, firmware("rc5_tx")).send(0x05, 0x35)

    await play()
    await ClockCycles(dut.clk, 280_000)
    trace.stop()
    if sigrok.irmp_available():
        decoder = "ir_irmp:polarity=active-high"
        found = texts(trace.decode(decoder, extra=True))
        want = ["Protocol: RC5 (7), Address 0x0005, Command: 0x0035, Flags: -"]
        assert found == want, found
        # The last burst blanked out, as in test_rc5_infrared: not this frame.
        end = max(t for t, v in trace.level("ir") if v == 0)
        wrong = texts(trace.forced("ir", end - 10_000, end + 1_000, 0).decode(decoder, extra=True))
        assert wrong != want, wrong


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_sirc_irmp(dut):
    """Sony SIRC from the chip's SIRC firmware, given to IRMP as a
    receiver module would report the LED: IRMP must name SIRCS, the
    address and the command, and must not, with one burst blanked out."""
    await reset(dut)
    trace = sigrok.Trace(dut, {"ir": ir_receiver(dut, 0, 375)})  # 1.5 carrier periods
    chip = pe.Chip(sim_port(dut))
    command, address = 0x15, 0x01

    @bridge
    def play():
        misc.SircTx(chip, firmware("sirc_tx")).send(command, address)

    await play()
    await ClockCycles(dut.clk, 212_000)
    trace.stop()
    if sigrok.irmp_available():
        decoder = "ir_irmp:polarity=active-high"
        found = texts(trace.decode(decoder, extra=True))
        # IRMP gives a 12-bit SIRC frame's 5-bit device as the top of its
        # command, with address 0: 0x95 is device 0x01 and command 0x15.
        assert (address << 7 | command) == 0x95
        want = ["Protocol: SIRCS (1), Address 0x0000, Command: 0x0095, Flags: -"]
        assert found == want, found
        # The first bit's burst blanked out: not this frame.
        a, b = [t for t, _ in trace.level("ir")[3:5]]
        wrong = texts(trace.forced("ir", a, b, 0).decode(decoder, extra=True))
        assert wrong != want, wrong


def _pxx1_crc16(payload):
    """FrSky PXX1 table-driven CRC-16 (reflected 0x8408 per byte)."""
    crc = 0
    for b in payload:
        v = ((crc >> 8) ^ b) & 0xFF
        t = 0
        for _ in range(8):
            if (v ^ t) & 1:
                t = (t >> 1) ^ 0x8408
            else:
                t >>= 1
            v >>= 1
        crc = (((crc << 8) & 0xFFFF) ^ t) & 0xFFFF
    return crc


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_pxx1(dut):
    """FrSky PXX1 across two chained threads (pxx1_crc + pxx1_tx): on-chip
    CRC-16 via the v2.4 1-cycle xor instruction, exact pulse-position timing
    (8 us low, 16 us '0', 24 us '1'), bit-stuffing, and DSView pxx1 decode."""
    clock_hz = 40_000_000  # the v2.5 clock; the driver derives its divider from it
    us = clock_hz // 1_000_000  # cycles per microsecond
    await reset(dut)
    trace = pin_trace(dut, data=0)
    trace.clock_hz = clock_hz
    chip = pe.Chip(sim_port(dut))
    rx, flag1, flag2, extra = 1, 0x3E, 0x00, 0x00
    channels = [1000, 1500, 2000, 1024, 512, 1536, 768, 1280]
    payload = misc.Pxx1Tx.pack_payload(rx, flag1, flag2, channels, extra)
    want_crc = _pxx1_crc16(payload)

    @bridge
    def play():
        tx = misc.Pxx1Tx(chip, firmware("pxx1_crc"), firmware("pxx1_tx"), clock_hz=clock_hz)
        tx.send(rx, flag1, flag2, channels, extra)

    await play()
    await ClockCycles(dut.clk, 220_000)
    trace.stop()

    # Verify exact cycle-level pulse-position waveform on pin 0:
    # every low pulse is 8 us, every '0' bit 16 us and every '1' bit 24 us,
    # in whole cycles of the clock above.
    edges = trace.level("data")
    falls = [t for i, (t, v) in enumerate(edges) if v == 0 and i > 0 and edges[i - 1][1] == 1]
    rises = [t for i, (t, v) in enumerate(edges) if v == 1 and i > 0 and edges[i - 1][1] == 0]
    assert len(falls) == len(rises) and len(falls) > 160, (len(falls), len(rises))
    for f, r in zip(falls, rises):
        assert r - f == 8 * us, f"low pulse {r - f} != {8 * us}"
    bits = []
    for a, b in zip(falls, falls[1:]):
        dt = b - a
        assert dt in (16 * us, 24 * us), f"bit period {dt} not {16 * us} or {24 * us}"
        bits.append(0 if dt == 16 * us else 1)
    bits.append(0)  # final bit of closing 0x7E is '0'

    # Unstuff body between opening and closing 0x7E flags.
    flag = [0, 1, 1, 1, 1, 1, 1, 0]
    assert bits[:8] == flag, bits[:8]
    assert bits[-8:] == flag, bits[-8:]
    body = bits[8:-8]
    unstuffed, ones = [], 0
    for bit in body:
        if ones == 5:
            assert bit == 0, "missing stuffed 0 after five 1s"
            ones = 0
        else:
            unstuffed.append(bit)
            ones = ones + 1 if bit == 1 else 0
    assert len(unstuffed) == 18 * 8, len(unstuffed)
    got_bytes = [
        sum(unstuffed[i + j] << (7 - j) for j in range(8))
        for i in range(0, len(unstuffed), 8)
    ]
    assert got_bytes[:16] == payload, (got_bytes[:16], payload)
    got_crc = (got_bytes[16] << 8) | got_bytes[17]
    assert got_crc == want_crc, (hex(got_crc), hex(want_crc))

    if sigrok.extra_available():
        decoder = "pxx1:data=data"
        found = texts(trace.decode(decoder, extra=True, then_fall="data"))
        assert any(f"{want_crc:04X}" in s or f"{want_crc:04x}" in s for s in found), found
        assert not any("error" in s.lower() for s in found), found
        # Corrupt one bit in the payload: DSView must flag a CRC error.
        corrupt_t = falls[12] + 8 * us
        wrong = texts(
            trace.forced("data", corrupt_t, corrupt_t + 8 * us, 0).decode(
                decoder, extra=True, then_fall="data"
            )
        )
        assert wrong != found, wrong


# --- Output fault injection -------------------------------------------------

async def injector_samples(dut, samples):
    while True:
        await FallingEdge(dut.clk)
        samples.append((int(dut.uio_out.value), int(dut.uio_oe.value)))


@cocotb.test(timeout_time=40, timeout_unit="ms")
async def test_output_injector(dut):
    """Predict the pads from a three-instruction loop and a concurrent UART."""
    await reset(dut)
    # SET pins, 0 / SET pins, 1 / JMP 0. Each period starts low for
    # one clock and ends high for two. Firmware SRAM survives chip reset.
    await write(dut, pe.LOAD, 0x10)
    await load(dut, [0xC000, 0xC001, 0])
    await write(dut, pe.LOAD, 0x20)
    await load(dut, firmware("uart_tx"))

    async def clear():
        dut.rst_n.value = 0
        await ClockCycles(dut.clk, 5)
        dut.rst_n.value = 1
        await ClockCycles(dut.clk, 4)
        assert int(dut.uio_oe.value) == int(dut.uio_out.value) == 0

    # Relative to the first falling-edge sample of the enable transfer:
    # 48 half periods to the last SCK rise, two synchronizer stages,
    # one cycle for the register write, one for the first instruction.
    first = 48 * HALF + 4
    divisor, byte = 20, 0xA6
    frame = [0] + [(byte >> n) & 1 for n in range(8)] + [1]
    cases = [
        # pin, edge, count, offset, length, mode
        (0, 2, 1, 0, 1, pe.PUSH_PULL),
        (1, 1, 1, 0, 255, pe.PUSH_PULL),
        (2, 0, 255, 255, 255, pe.PUSH_PULL),
        (3, 3, 2, 0, 0, pe.PUSH_PULL),
        (4, 1, 255, 0, 1, pe.PUSH_PULL),
        (5, 2, 1, 255, 0, pe.PUSH_PULL),
        (6, 2, 1, 0, 11, pe.OPEN_DRAIN),
        (7, 3, 3, 7, 3, pe.PUSH_PULL),
        (7, 0, 1, 0, 255, pe.INPUT),
    ]
    for pin, edge, count, offset, length, mode in cases:
        await clear()
        mask = 1 << pin
        other = (pin + 1) % 8
        await write(dut, SET_CFG, 0x10 | pin)
        await write(dut, SET_CFG + BANK1, 0x10 | other)
        await write(dut, OUT_CFG + BANK1, 0x10 | other)
        await write(dut, TX_FIFO + BANK1, divisor - 4)
        await write(dut, TX_FIFO + BANK1, byte)
        await write(dut, PIN_MODES, 0x5555 ^ ((1 ^ mode) << (2 * pin)))
        await write(dut, pe.PAIR, 1)
        ctrl = (count << 8) | 0xE0 | (edge << 3) | pin  # both reserved bits set
        await write(dut, pe.INJ_TIME, (offset << 8) | length)
        await write(dut, pe.INJ_CTRL, ctrl)
        await write(dut, pe.INJ_STATUS, 0xFFFF)
        await write(dut, pe.PAIR, 0)
        assert await read(dut, pe.INJ_CTRL) == ctrl
        assert await read(dut, pe.INJ_TIME) == (offset << 8) | length
        assert await read(dut, pe.INJ_STATUS) == (count << 4) | 1

        # Index into the known periodic edges, independently of the DUT.
        falls = range(first, first + 1500, 3)
        rises = range(first + 1, first + 1500, 3)
        edges = sorted([*falls, *rises])
        eligible = {1: rises, 2: falls}.get(edge, edges)
        trigger = eligible[count - 1]
        end = trigger + offset + length
        overlap = any(trigger < t < end for t in edges)
        samples = []
        watcher = cocotb.start_soon(injector_samples(dut, samples))
        await write(dut, CTRL, 3)
        if pin == 1:
            assert await read(dut, pe.INJ_STATUS) == 0xB  # armed, active, overlap
        await ClockCycles(dut.clk, max(300, end + 30 - len(samples)))
        watcher.cancel()
        assert len(samples) > end
        for t, actual in enumerate(samples):
            logical = 0xFF ^ (mask if t in falls else 0)
            # The independent uart_tx starts on its fifth instruction.
            bit = (t - first - 4) // divisor
            if 0 <= bit < len(frame) and frame[bit] == 0:
                logical ^= 1 << other
            physical = logical ^ (mask if trigger + offset <= t < end else 0)
            out, oe = physical, 0xFF
            if mode != pe.PUSH_PULL:
                out &= ~mask
                if mode == pe.INPUT or physical & mask:
                    oe &= ~mask
            assert actual == (out, oe), (pin, t, actual, (out, oe))
        assert await read(dut, pe.INJ_STATUS) == 4 | (int(overlap) << 3)

    # At the minimum legal SCK half-period a whole write fits in 255 clocks.
    # The second arm lands on a falling edge, which must not be counted.
    await clear()
    await write(dut, PIN_MODES, 1)
    await write(dut, pe.INJ_TIME, 255)
    await write(dut, pe.INJ_CTRL, 0x130)
    samples = []
    watcher = cocotb.start_soon(injector_samples(dut, samples))
    await write(dut, CTRL, 1)
    disarm = len(samples) + 48 * 4 + 3
    await transfer(dut, True, pe.INJ_CTRL, 0, half=4)
    rearm = len(samples) + 48 * HALF + 3
    await write(dut, pe.INJ_CTRL, 0x130)
    await ClockCycles(dut.clk, 50)
    watcher.cancel()
    assert first < disarm < first + 255
    assert (rearm - first) % 3 == 0
    for t, actual in enumerate(samples):
        low = t >= first and (t - first) % 3 == 0
        invert = first <= t < disarm or t >= rearm + 3
        assert actual == (int(not low) ^ int(invert), 1), (t, actual, low, invert)
    await clear()  # still inside the second window
    for addr in (pe.INJ_CTRL, pe.INJ_TIME, pe.INJ_STATUS):
        assert await read(dut, addr) == 0
    await write(dut, PIN_MODES, 0x5555)
    assert int(dut.uio_out.value) == 0xFF

    # Reprogram the timing while active. The old window is interrupted
    # on the write clock and resumes at the newly programmed offset.
    await write(dut, pe.INJ_TIME, 255)
    await write(dut, pe.INJ_CTRL, 0x120)
    samples = []
    watcher = cocotb.start_soon(injector_samples(dut, samples))
    await write(dut, CTRL, 1)
    change = len(samples) + 48 * 4 + 3
    await transfer(dut, True, pe.INJ_TIME, (230 << 8) | 4, half=4)
    await ClockCycles(dut.clk, 40)
    watcher.cancel()
    assert first < change < first + 230
    for t, actual in enumerate(samples):
        low = t >= first and (t - first) % 3 == 0
        invert = first <= t < change or first + 230 <= t < first + 234
        assert actual == (0xFF ^ int(low) ^ int(invert), 0xFF), (t, actual)
    assert await read(dut, pe.INJ_STATUS) == 12
    await write(dut, pe.INJ_CTRL, 0x20)  # K=0 disarms, preserving both flags
    assert await read(dut, pe.INJ_STATUS) == 12


@cocotb.test(timeout_time=20, timeout_unit="ms")
async def test_inject_uart(dut):
    """Run the same UART image twice. Flip just data bit 3 on the pads."""
    await reset(dut)
    chip = pe.Chip(sim_port(dut))
    divisor, byte = 20, 0x55
    await load(dut, firmware("uart_tx"))
    await write(dut, PIN_MODES, 1)
    await write(dut, CTRL, 1)
    await push(dut, divisor - 4)

    @bridge
    def configure(enabled):
        if enabled:
            chip.inject_arm(pin=0, edge=2, count=1, offset=4 * divisor, length=divisor)
        else:
            chip.inject_disarm()
        chip.capture_start(mask=1, trig_pin=0, trig_level=0, trig_en=True, words=16)
        return chip.inject_status()

    @bridge
    def readback():
        return chip.inject_status(), pe.capture_expand(chip.capture_read())

    for enabled in (False, True):
        before = await configure(enabled)
        assert before["armed"] == enabled and before["remaining"] == int(enabled)
        trace = pin_trace(dut, tx=0)
        await push(dut, byte)
        await ClockCycles(dut.clk, 12 * divisor)
        trace.stop()
        expected = byte ^ (8 if enabled else 0)
        bits = [0] + [(expected >> n) & 1 for n in range(8)] + [1]
        start = trace.low_pulses("tx")[0][0]
        transitions = [(start + i * divisor, b) for i, b in enumerate(bits) if b != bits[i - 1]]
        assert trace.level("tx") == [(0, 1)] + transitions
        if sigrok.available():
            decoded = [b for _, b in uart_bytes(trace, "tx", 10_000_000 // divisor)]
            assert decoded == [expected], decoded
            dut._log.info("sigrok UART, injection %s: 0x%02X", enabled, decoded[0])
        status, events = await readback()
        # The internal capture still sees all ten alternating levels of 0x55.
        assert [(t, pins & 1) for t, pins in events if t < 10 * divisor] == [
            (i * divisor, i % 2) for i in range(10)
        ]
        assert status == {
            "armed": False, "active": False, "remaining": 0,
            "fired": enabled, "overlap": enabled,
        }


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_glitch_can(dut):
    """One bit of a CAN frame damaged on the wire by the output injector, the
    firmware unchanged (examples/glitch). The same frame goes out three times
    to another node: clean, with one data bit turned from dominant to
    recessive, and clean again with the injector left alone. The node takes
    the first and last and refuses the middle one for its CRC, and the chip,
    which did not see the damage, reports it unacknowledged. A CAN checker
    that shares no code with the node, the driver or the firmware
    (flex/can_check) must find a CRC error in that frame alone. sigrok's CAN
    decoder reads the fields: it prints the CRC but does not check it."""
    ident, data = glitch.IDENT, glitch.DATA
    bit_cycles = glitch.CLOCK_HZ // glitch.BITRATE
    _, at = glitch.can_plan(ident, data, glitch.BYTE, glitch.BIT, bit_cycles)
    await reset(dut)
    node = CanNode()
    task = cocotb.start_soon(can_node(dut, node))
    trace = sigrok.Trace(dut, {"rxd": lambda: dut.can_bus.value})
    results = await bridge(lambda: glitch.can_session(pe.Chip(sim_port(dut)), firmware("can")))()
    await ClockCycles(dut.clk, 12 * bit_cycles)
    trace.stop()
    task.cancel()
    acked, status = [r[0] for r in results], [r[1] for r in results]
    assert acked == [True, False, True], acked
    assert node.got == [(ident, data)] * 2, node.got
    # Fired once, with no other edge under the window; sending again does not
    # arm it again.
    assert [s["fired"] for s in status] == [False, True, True], status
    assert not any(s["armed"] or s["overlap"] or s["remaining"] for s in status), status

    # On the wire: each frame's start, found after 11 recessive bit times.
    level = trace.level("rxd")
    starts = [t for (u, _), (t, v) in zip([(-11 * bit_cycles, 1)] + level, level)
              if v == 0 and t - u >= 11 * bit_cycles]
    assert len(starts) == 3, starts
    bits = glitch.frame_bits(ident, data)
    wire, source = glitch.stuff(bits)

    def read(start):
        return [[v for t, v in level if t <= start + k * bit_cycles + bit_cycles // 2][-1]
                for k in range(len(wire))]

    clean, damaged, again = map(read, starts)
    assert clean == again == wire
    assert [k for k in range(len(wire)) if damaged[k] != wire[k]] == [at]

    wrong = list(data)
    wrong[glitch.BYTE] |= 1 << glitch.BIT
    crc = sigrok.can_crc15(ident, data)
    assert sigrok.can_crc15(ident, wrong) != crc
    frames = can_check.decode([(100 * t, v) for t, v in level], glitch.BITRATE, end_ns=100 * trace.n)
    first = source.index(len(bits) - 15)  # the first CRC bit, on the wire
    for n, (frame, start, sent) in enumerate(zip(frames, starts, (data, wrong, data))):
        assert (frame["status"], frame["id"], frame["data"]) == ("decoded", ident, sent), frame
        assert frame["start_ns"] == 100 * start, (frame, start)
        assert frame["crc_received"] == crc, frame
        assert frame["crc_computed"] == sigrok.can_crc15(ident, sent), frame
        errors = [(e["kind"], e["field"], e["wire_index"], e["span"]) for e in frame["errors"]]
        want = [("crc", "crc", first, 15), ("ack_missing", "ack", len(wire) + 1, 1)]
        assert errors == (want if n == 1 else []), (n, errors, want)
    assert len(frames) == 3, frames
    dut._log.info("can_check: data %s, CRC sent 0x%04X, computed 0x%04X, at wire bit %d",
                  bytes(wrong).hex(" "), crc, frames[1]["crc_computed"], first)

    if sigrok.available():
        found = trace.decode("can:can_rx=rxd:nominal_bitrate=62500", "can=fields:warnings")
        assert sigrok.can_frames([text for _, _, text in found]) == [
            (ident, data, crc, "ACK"), (ident, wrong, crc, "NACK"), (ident, data, crc, "ACK")]


@cocotb.test(timeout_time=100, timeout_unit="ms")
async def test_glitch_sbus(dut):
    """One bit of an SBUS message inverted on the wire by the output injector,
    the firmware unchanged (examples/glitch). The same 25 bytes go out three
    times: clean, with one data bit of byte 6 inverted, and clean again with
    the injector left alone. sigrok's UART decoder checks the even parity
    that the firmware computed. It must report one parity error, on byte 6's
    parity bit in the second message, and every other byte as sent."""
    bit_cycles = glitch.CLOCK_HZ // glitch.SBUS_BAUD
    message = i2c2.SbusTx.message(glitch.SBUS_CHANNELS)
    _, at = glitch.sbus_plan(message, glitch.SBUS_BYTE, glitch.SBUS_BIT, bit_cycles)
    await reset(dut)
    trace = pin_trace(dut, sbus=0)
    chip = pe.Chip(sim_port(dut))

    def gap():
        for _ in range(10):  # each a whole SPI read: past the last byte, and a rest
            chip.status()

    status = await bridge(lambda: glitch.sbus_session(chip, firmware("sbus_tx"), gap))()
    await ClockCycles(dut.clk, 20 * bit_cycles)
    trace.stop()
    assert [s["fired"] for s in status] == [False, True, True], status
    assert not any(s["armed"] or s["overlap"] or s["remaining"] for s in status), status

    level = trace.level("sbus")[1:]  # [0]: before the pin drives
    wire = glitch.sbus_wire(message)
    starts, t = [], 0
    for when, v in level[1:]:
        if v == 1 and when >= t:
            starts.append(when)
            t = when + len(wire) * bit_cycles
    assert len(starts) == 3, starts

    def read(start):
        return [[v for t, v in level if t <= start + k * bit_cycles + bit_cycles // 2][-1]
                for k in range(len(wire))]

    clean, damaged, again = map(read, starts)
    assert clean == again == wire
    assert [k for k in range(len(wire)) if damaged[k] != wire[k]] == [at]

    if sigrok.available():
        uart = "uart:rx=sbus:baudrate=100000:parity=even:stop_bits=2.0:invert_rx=yes"
        first = level[0][0]
        got = [int(text, 16) for text in texts(trace.decode(uart, "uart=rx-data", start=first))]
        wrong = list(message)
        wrong[glitch.SBUS_BYTE] ^= 1 << glitch.SBUS_BIT
        assert got == message + wrong + message, got
        errors = trace.decode(uart, "uart=rx-parity-err", start=first)
        assert len(errors) == 1, errors
        a, b, text = errors[0]
        parity = 12 * glitch.SBUS_BYTE + 9
        dut._log.info("sigrok: %s, at bits %.2f to %.2f of the message (the parity bit is %d)",
                      text, (a - starts[1]) / bit_cycles, (b - starts[1]) / bit_cycles, parity)
        assert text == "Parity error", errors
        assert abs(a - starts[1] - parity * bit_cycles) <= bit_cycles // 10, (errors, starts)


class WordPort:
    """Use the same SPI transfers as the register tests for the long SRAM sweeps."""

    def __init__(self, dut):
        self.dut = dut

    @resume
    async def transfer(self, word):
        return await transfer(self.dut, word >> 23, (word >> 16) & 127, word, half=4)


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_selftest(dut):
    """The bare-board self-test a user would run (examples/selftest), through
    the SPI port with nothing on the pins but pull-ups. All 16 parts pass on
    a good chip. Then one fault at a time, each
    made through the pins or the SPI port: a pad stuck high, a pad stuck low,
    a buffer word corrupted, a program word corrupted. Each must fail its own
    part and no other; the stuck-low pad reads as a missing pull-up, which is
    not a pass. The faulty runs sweep 16 buffer words, the good one all 1024."""
    # The CAN checker also has a selftest.py. Use the full module path.
    sys.path.insert(0, os.path.join(HERE, ".."))
    from examples.selftest import selftest

    await reset(dut)
    stuck = [0, 0]  # force high, force low

    async def pullups():
        while True:
            out = int(dut.uio_out.value)
            oe = int(dut.uio_oe.value)
            dut.uio_in.value = ((out | ~oe | stuck[0]) & ~stuck[1]) & 0xFF
            await cocotb.triggers.First(ValueChange(dut.uio_oe), ValueChange(dut.uio_out))

    pins = cocotb.start_soon(pullups())

    class FaultChip(pe.Chip):
        # Corrupt the actual SRAMs by an extra host write. Works on GL too.
        def load(self, words, origin=0, threads=(0, 1)):
            super().load(words, origin, threads)
            self.walking = len(words) == pe.PROGRAM_WORDS
            if fault == "program" and self.walking:
                super().load([words[137] ^ 0x200], origin=137, threads=(2,))

        def stop(self):
            if fault is None and self.walking:
                # The last word stalls on PULL after the measured pulse.
                assert [self.status(t)["pc"] for t in range(4)] == [255] * 4
            super().stop()

        def read(self, addr):
            if fault == "buffer" and addr == pe.BUF_DATA and not self.corrupted:
                self.corrupted = True
                self.write(pe.BUF_PTR, 7)
                word = super().read(pe.BUF_DATA)
                self.write(pe.BUF_PTR, 7)
                self.write(pe.BUF_DATA, word ^ 1)
                self.write(pe.BUF_PTR, 0)
            return super().read(addr)

    for fault in (None, "pad 2", "pad 7", "buffer", "program"):
        stuck[:] = [4 if fault == "pad 2" else 0, 128 if fault == "pad 7" else 0]
        dut.uio_in.value = 0xFF ^ stuck[1]
        chip = FaultChip(WordPort(dut))
        chip.walking = chip.corrupted = False

        @bridge
        def exercise():
            chip.write(pe.CLKDIV + chip.bank(3), 0xDEAD)
            chip.write(pe.BUF_PTR, 789)
            # Only the clean run needs the full 4096 buffer transactions.
            results = selftest.run(chip) if fault is None else selftest._run(chip, 16)
            assert chip.read(pe.PAIR) == chip.pair == 1
            assert chip.read(pe.CLKDIV + pe.BANK) == 0xDEAD
            assert chip.read(pe.BUF_PTR) == 789
            return results

        results = await exercise()
        failures = [(name, detail) for name, ok, detail in results if not ok]
        dut._log.info("selftest fault=%s: %d results, failures=%s", fault, len(results), failures)
        assert len({name for name, _, _ in results}) == len(results) == 16
        assert [name for name, _ in failures] == ([fault] if fault else []), results
        if fault == "pad 2":
            assert "sampled ffff" in failures[0][1]
        if fault == "pad 7":
            assert failures[0][1] == "not run: no pull-up"
    pins.cancel()


@cocotb.test(timeout_time=20, timeout_unit="ms")
async def test_inject_spi_clock(dut):
    """Delay the third rising SCK edge by two clocks in an unchanged SPI transfer."""
    await reset(dut)
    await load(dut, firmware("spi_controller"))
    await write(dut, OUT_CFG, 0x31)
    await write(dut, IN_BASE, 2)
    await write(dut, PIN_MODES, 0b01_00_01_01)
    await write(dut, CTRL, 1)
    await push(dut, 4)
    traces = []
    for enabled in (False, True):
        if enabled:
            await write(dut, pe.INJ_TIME, 2)
            await write(dut, pe.INJ_CTRL, 0x328)
        trace = pin_trace(dut, sck=0, mosi=1, cs=3)
        await push(dut, 0x1A5)
        await ClockCycles(dut.clk, 300)
        trace.stop()
        traces.append(trace)
        assert await pop(dut) == 0
    clean, damaged = traces
    for line in ("cs", "mosi"):
        assert damaged.level(line) == clean.level(line)
    edges = clean.level("sck")
    assert len(edges) == 17 and edges[5][1] == 1
    edges[5] = (edges[5][0] + 2, 1)
    assert damaged.level("sck") == edges
    assert await read(dut, pe.INJ_STATUS) == 4


@cocotb.test(timeout_time=50, timeout_unit="ms")
async def test_onchip_capture(dut):
    """On-chip RLE edge-timestamp capture, a sample a clock (BUF_CTRL mode 3): arms a
    falling-edge trigger on pin 0, captures a live 1 Mbaud UART transmission
    from thread 0, reads back the RLE words, checks exact cycle timing and
    cap_done on uo_out[7], and decodes the captured trace with sigrok-cli."""
    clock_hz = 40_000_000  # the v2.5 clock; the UART driver derives its divider from it
    bit_len = clock_hz // 1_000_000  # cycles per bit at 1 Mbaud
    await reset(dut)
    chip = pe.Chip(sim_port(dut))
    message = b"v2.4"

    @bridge
    def arm_and_check_idle():
        uart = pe.UartTx(chip, firmware("uart_tx"), baud=1_000_000, clock_hz=clock_hz, pin=0)
        chip.capture_start(mask=0x01, trig_pin=0, trig_level=0, trig_en=True, words=64)
        st = chip.capture_status()
        return uart, st

    uart, idle_status = await arm_and_check_idle()
    assert not idle_status["triggered"] and idle_status["words"] == 0, idle_status

    @bridge
    def send_msg():
        uart.write(message)

    await send_msg()
    await ClockCycles(dut.clk, 4_000)

    @bridge
    def read_capture():
        st = chip.capture_status()
        words = chip.capture_read()
        return st, words

    st, words = await read_capture()
    assert st["triggered"] and len(words) > 10, (st, len(words))

    events = pe.capture_expand(words)
    assert events[0] == (0, 0), events[0]  # triggered on start-bit falling edge
    # Filter heartbeats to check UART edge transitions and decode 8N1 bytes
    # directly at bit_len cycles a bit (1 Mbaud at 40 MHz).
    changes = []
    for t, pins in events:
        lvl = pins & 1
        if not changes or lvl != changes[-1][1]:
            changes.append((t, lvl))

    def level_at(cycle):
        lvl = changes[0][1]
        for t, v in changes:
            if t > cycle:
                break
            lvl = v
        return lvl

    decoded = bytearray()
    idx = 0
    while idx < len(changes):
        t_start, lvl = changes[idx]
        if lvl == 0:
            # Verify every edge inside this 9-bit data window is a whole number of bits.
            for t, _ in changes[idx:]:
                if t >= t_start + 10 * bit_len:
                    break
                assert (t - t_start) % bit_len == 0, (t_start, t, t - t_start)
            b = 0
            for bit in range(8):
                b |= level_at(t_start + bit_len * (bit + 1) + bit_len // 2) << bit
            assert level_at(t_start + bit_len * 9 + bit_len // 2) == 1  # stop bit
            decoded.append(b)
            while idx < len(changes) and changes[idx][0] < t_start + 9 * bit_len:
                idx += 1
        else:
            idx += 1
    assert bytes(decoded) == message, (bytes(decoded), message)

    # Decode the chip's own on-chip capture with sigrok-cli.
    if sigrok.available():
        cap_trace = sigrok.Trace.__new__(sigrok.Trace)
        cap_trace.names = ["tx"]
        cap_trace.clock_hz = clock_hz
        # Prepend a bit of idle-high so sigrok's UART decoder sees the
        # falling edge of the first start bit (which triggered capture at t=0).
        cap_trace.changes = [(0, (1,))] + [(t + bit_len, (lvl,)) for t, lvl in changes]
        cap_trace.n = events[-1][0] + 5 * bit_len
        got = bytes(int(s, 16) for s in texts(cap_trace.decode("uart:rx=tx:baudrate=1000000", "uart=rx-data")))
        assert got == message, (got, message)

    # Verify cap_done asserts on uo_out[7] and CAP_STATUS bit 1 when buffer fills.
    @bridge
    def fill_small_capture():
        chip.capture_start(mask=0x01, trig_pin=0, trig_level=1, trig_en=False, words=2)

    await fill_small_capture()
    await ClockCycles(dut.clk, 600)
    assert (int(dut.uo_out.value) >> 7) & 1 == 1, int(dut.uo_out.value)

    @bridge
    def read_small_status():
        return chip.capture_status()

    small_st = await read_small_status()
    assert small_st["triggered"] and small_st["done"] and small_st["words"] == 2, small_st

    # The default length, untriggered: it must capture (heartbeats on an idle
    # line, one every 256 clocks), not end at once with no words, and a
    # length the 10-bit BUF_END cannot hold must be refused.
    @bridge
    def default_capture():
        chip.capture_start(mask=0x01, trig_en=False)

    await default_capture()
    await ClockCycles(dut.clk, 2_000)

    @bridge
    def read_default_status():
        st = chip.capture_status()
        try:
            chip.capture_start(mask=0x01, words=pe.BUF_WORDS)
            refused = False
        except ValueError:
            refused = True
        return st, refused

    default_st, refused = await read_default_status()
    assert default_st["triggered"] and not default_st["done"], default_st
    assert 2 <= default_st["words"] < pe.BUF_WORDS - 1, default_st
    assert refused, "capture_start accepted 1024 words"


# --- Four threads (v2.5) ---------------------------------------------------
#
# Four protocols on the four threads at once, each from its own program
# memory and each judged by sigrok's decoder for it; then a check that one
# thread's pin timing does not depend on what the other three are doing.

FOUR_I2S_START = 8  # more.I2sTx.START (Firmware.i2s_tx_start)


def four_thread_setup(chip, run=(0, 1, 2, 3)):
    """UART on P0 (thread 0), Wiegand on P1 and P2 (thread 1), DMX512 on
    P3 (thread 2) and I2S on P4 to P6 (thread 3), each program in its own
    thread's memory and each TX FIFO filled before any thread starts.
    Returns what each was given, for the judges."""
    uart_divisor, uart_data = 16, [0x55, 0xA3, 0x0F]
    facility, card = 0x9C, 0xB1E5
    data = [(facility >> (7 - k)) & 1 for k in range(8)] + [(card >> (15 - k)) & 1 for k in range(16)]
    wiegand = [sum(data[:12]) & 1] + data + [1 ^ (sum(data[12:]) & 1)]
    dmx_start, dmx_slots = 0x00, [0xC3, 0x5A]
    i2s_frames = [(0x1234, 0xABCD), (0x8001, 0x7FFE)]
    chip.stop()
    for t, name in enumerate(["uart_tx", "wiegand_tx", "dmx_tx", "i2s_tx"]):
        chip.load(firmware(name), threads=(t,))
    chip.configure(thread=0, out_base=0, set_base=0)
    chip.configure(thread=1, set_base=1, set_count=2, threshold=16, clkdiv=10_000_000 // 40_000)
    chip.configure(thread=2, out_base=3, set_base=3, threshold=9)
    chip.configure(thread=3, start=FOUR_I2S_START, sideset_base=4, sideset_count=2, out_base=6,
                   out_count=1, threshold=16, out_msb_first=True, clkdiv=4)
    fifo = {
        0: [uart_divisor - 4] + uart_data,
        1: [len(wiegand) - 1, sum(b << i for i, b in enumerate(wiegand[:16])),
            sum(b << i for i, b in enumerate(wiegand[16:]))],
        2: [10_000_000 // 250_000 - 4, 1 | (dmx_start << 1)] + [s << 1 for s in dmx_slots],
        3: [w for frame in i2s_frames for w in frame],
    }
    for t, words in fifo.items():
        for w in words:
            chip.write(pe.TX_FIFO + chip.bank(t), w)
    # As each driver does: UART and I2S pins drive from the start; Wiegand's
    # and DMX512's firmware raises its lines before those pins drive them.
    early = {0: pe.PUSH_PULL, 4: pe.PUSH_PULL, 5: pe.PUSH_PULL, 6: pe.PUSH_PULL}
    chip.set_pin_modes(early)
    chip.run(threads=run)
    chip.set_pin_modes({**early, 1: pe.PUSH_PULL, 2: pe.PUSH_PULL, 3: pe.PUSH_PULL})
    return {"uart": (uart_divisor, uart_data), "wiegand": wiegand,
            "dmx": [dmx_start] + dmx_slots, "i2s": i2s_frames}


@cocotb.test(timeout_time=400, timeout_unit="ms")
async def test_four_protocols_four_threads(dut):
    """UART, Wiegand, DMX512 and I2S on threads 0 to 3 at once, each read
    back by sigrok's decoder for it."""
    await reset(dut)
    trace = pin_trace(dut, tx=0, d0=1, d1=2, dmx=3, sck=4, ws=5, sd=6)
    chip = pe.Chip(sim_port(dut))

    @bridge
    def start():
        given = four_thread_setup(chip)
        # One more I2S frame closes the last checked sample on its WS edge.
        chip.push(0, thread=3)
        chip.push(0, thread=3)
        return given

    given = await start()
    await ClockCycles(dut.clk, 300_000)  # the 26 Wiegand bits take 26 ms
    trace.stop()
    assert int(dut.uo_out.value) & 0b10010 == 0b10010, "threads 0 and 1 reported running"
    if not sigrok.available():
        return
    # One trace holds seven lines, so each decoder is told its channels by name.
    divisor, uart_data = given["uart"]
    got = [b for _, b in uart_bytes(trace, "tx", 10_000_000 // divisor)]
    assert got == uart_data, f"UART (thread 0): sent {uart_data}, sigrok read {got}"
    want = "".join(map(str, given["wiegand"]))
    frames = [t for t in texts(trace.decode("wiegand:d0=d0:d1=d1:bitwidth_ms=1")) if " bits " in t]
    assert frames == [f"26 bits {want}"], f"Wiegand (thread 1): {frames}"
    breaks = [a for a, b in trace.low_pulses("dmx") if b - a >= 920]
    assert len(breaks) == 1, f"DMX512 (thread 2): {len(breaks)} breaks"
    names = texts(trace.decode("dmx512:dmx=dmx", start=breaks[0]))
    assert names[:2] == ["Break", "MAB"], names[:4]
    slots = [int(t.split(" / ")[0]) for t in names if " / 0x" in t]
    assert slots == given["dmx"] and not [t for t in names if "nvalid" in t], \
        f"DMX512 (thread 2): sent {given['dmx']}, sigrok read {slots}"
    want_i2s = [f"{side} channel: {v:08x}" for frame in given["i2s"]
                for side, v in zip(("Left", "Right"), frame)]
    found_i2s = trace.decode("i2s:sck=sck:ws=ws:sd=sd")
    got_i2s = texts(found_i2s)[:4]
    assert got_i2s == want_i2s, f"I2S (thread 3): {got_i2s}"
    # Each judge must notice one fault forced on its own line.
    a = uart_bytes(trace, "tx", 10_000_000 // divisor)[0][0]
    forced = [b for _, b in uart_bytes(trace.forced("tx", a, a + divisor, 0), "tx",
                                       10_000_000 // divisor)]
    assert forced != uart_data, "UART: a forced data bit went unnoticed"
    a = trace.low_pulses("d0")[0][0]
    wrong = texts(trace.forced("d1", a, a + 500, 0).decode("wiegand:d0=d0:d1=d1:bitwidth_ms=1"))
    assert f"26 bits {want}" not in wrong, "Wiegand: both lines low at once went unnoticed"
    stop = next(a for a, _, t in trace.decode("dmx512:dmx=dmx", start=breaks[0]) if t == "Stop bit")
    wrong = texts(trace.forced("dmx", stop, stop + 40, 0).decode("dmx512:dmx=dmx", start=breaks[0]))
    assert [t for t in wrong if "nvalid" in t], "DMX512: a missing stop bit went unnoticed"
    wrong = texts(trace.forced("sd", found_i2s[0][0], found_i2s[0][1], 1)
                  .decode("i2s:sck=sck:ws=ws:sd=sd"))
    assert wrong[0] == "Left channel: 0000ffff", f"I2S: a forced data line went unnoticed: {wrong[:2]}"


@cocotb.test(timeout_time=200, timeout_unit="ms")
async def test_four_threads_timing_isolation(dut):
    """Thread 0's pin, cycle by cycle from the cycle it starts, is the same
    whether it runs alone or beside three busy threads: no thread's timing
    depends on another's."""
    cycles = 3000

    async def run_thread0(others):
        await reset(dut)
        chip = pe.Chip(sim_port(dut))
        seen, started = [], []

        async def record():
            while len(seen) < cycles:
                await RisingEdge(dut.clk)
                if not started and (int(dut.uo_out.value) >> 1) & 1:
                    started.append(True)
                if started:
                    seen.append(((int(dut.uio_out.value) & 1), int(dut.uio_oe.value) & 1))

        recorder = cocotb.start_soon(record())

        @bridge
        def start():
            four_thread_setup(chip, run=(0, 1, 2, 3) if others else (0,))
            if others:  # keep the other three busy while thread 0 runs
                for _ in range(3):
                    chip.push(0x5A5A, thread=3)

        await start()
        await recorder
        return seen

    alone = await run_thread0(others=False)
    beside = await run_thread0(others=True)
    assert len(alone) == len(beside) == cycles
    edges = sum(1 for a, b in zip(alone, alone[1:]) if a != b)
    assert edges >= 10, f"thread 0's UART made only {edges} changes in {cycles} cycles"
    first = next((k for k, (a, b) in enumerate(zip(alone, beside)) if a != b), None)
    assert first is None, f"thread 0's pin differs at cycle {first}: alone {alone[first]}, beside {beside[first]}"
