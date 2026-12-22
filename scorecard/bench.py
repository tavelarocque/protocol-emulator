"""One Icarus process, one receiver, at most one failed follow-up."""
import json
import os
from pathlib import Path
from time import monotonic

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge, ValueChange
from cocotb.utils import get_sim_time

import test as tb
from test import bridge, firmware, glitch, i2c2, more, pe, sigrok
from classify import classify, verdict
from plan import FRAME, I2C_DIV, check_window

RX = os.environ["RX"]
JOB = Path(os.environ["JOB_DIR"])
PERIOD = dict(usb=tb.USB_CLK_PS, lin=500_000).get(RX, 100_000)
CLOCK_HZ = 10**12 // PERIOD
# Receivers with a clock of their own: the 16550 at 16 MHz (divisor 10 for
# 100 kbaud), i2cSlave at the 48 MHz its defines assume.
AUX_PS = dict(u16550=62_500, i2cslave=tb.USB_DEV_CLK_PS)
UART = list(b"The quick brown ")
I2C = [0x5a, 0xa5]
I2C_SLAVE = [0x00, 0x5a, 0xa5]  # register pointer, then the data
SPI = [0x5a, 0xa5, 0x3c, 0xc3]
LIN_ID, LIN_DATA, LIN_CHECKSUM = 0x23, [0x11, 0x22, 0x33, 0x44], 0xB1
DMX = [0x5a, 0xa5, 0x3c, 0xc3]


class Port(tb.WordPort):
    """Use the suite's four-clock SPI half-period for the timed batches."""
    def transfer_many(self, words):
        return [self.transfer(w) for w in words]


class Once(pe.UsbHost):
    def transaction(self, commands, rx_buffered=False, polls=60):
        answer = super().transaction(commands, rx_buffered, polls)
        self.answers.append(answer)
        if answer == [pe.usb_pid(pe.USB_NAK)]:
            raise pe.UsbError("NAK on first attempt")
        return answer


def configure(chip, bit):
    rx = FRAME.get(RX, RX)
    if RX == "spi":
        spi = pe.SpiController(chip, firmware("spi_fast"), sck_hz=CLOCK_HZ // bit)

        def send():
            return spi.transfer(SPI)
        return send
    if RX in ("lin", "dmx"):
        if RX == "lin":
            line = more.LinMaster(chip, firmware("dmx_tx"), clock_hz=CLOCK_HZ)
            frame = lambda: line.send(LIN_ID, LIN_DATA)
        else:
            line = more.DmxTx(chip, firmware("dmx_tx"), clock_hz=CLOCK_HZ)
            frame = lambda: line.send(DMX)

        def send():
            frame()
            while chip.status()["tx_level"]:
                pass
        return send
    if rx == "can":
        pe.Can(chip, firmware("can"), bitrate=10_000_000 // bit)
        words = pe.Can.tx_words(glitch.IDENT, glitch.DATA)

        def send():
            # One attempt. A recessive bit driven dominant by the injector
            # can cause the chip itself to report arbitration loss (2).
            chip.write_many([(pe.TX_FIFO + pe.BANK, w) for w in words])
            return chip.pop(thread=1)
    elif rx == "uart":
        pe.UartTx(chip, firmware("uart_tx"), baud=10_000_000 // bit)

        def send():
            chip.write_many([(pe.TX_FIFO, b) for b in UART[:4]])
            for b in UART[4:]:
                chip.push(b)
            while chip.status()["tx_level"]:
                pass
    elif rx in ("i2c", "i2cslave"):
        address, data = (0x2a, I2C) if RX == "i2c" else (0x3c, I2C_SLAVE)
        chip.load(firmware("i2c_controller"))
        slower = dict(clkdiv=I2C_DIV[RX]) if I2C_DIV[RX] > 1 else {}
        chip.configure(set_base=1, timeout=10000, timeout_vector=tb.I2C_TIMEOUT_VECTOR, **slower)
        chip.set_pin_modes({0: pe.OPEN_DRAIN, 1: pe.OPEN_DRAIN})
        chip.run()
        chip.push(4)

        def send():
            words = tb.i2c_words(address, data)
            chip.write_many([(pe.TX_FIFO, w) for w in words])
            # Each queued word produces one report even on a clock
            # stretch timeout. Drain them all before the next transfer.
            return [chip.pop() for _ in words]
    elif rx == "sbus":
        tx = i2c2.SbusTx(chip, firmware("sbus_tx"))

        def send():
            tx.send(glitch.SBUS_CHANNELS)
    else:
        usb = Once(chip, firmware("usb_host"))

        def send():
            usb.answers = []
            try:
                descriptor = usb.control_read(0, tb.GET_DEVICE_DESCRIPTOR, 18)
            except pe.UsbError:
                descriptor = None
            return dict(answers=usb.answers, descriptor=descriptor)
    return send


async def wishbone(dut, address, value=None):
    """One classic Wishbone cycle on the 16550's 8-bit bus (its own clock)."""
    await FallingEdge(dut.aux_clk)
    dut.wb_adr.value = address
    dut.wb_we.value = value is not None
    dut.wb_dat.value = value or 0
    dut.wb_stb.value = 1
    while True:
        await RisingEdge(dut.aux_clk)
        if dut.wb_ack.value:
            break
    data = int(dut.wb_out.value)
    await FallingEdge(dut.aux_clk)
    dut.wb_stb.value = dut.wb_we.value = 0
    return data


async def u16550_init(dut):
    # Divisor 10, then 8 data bits, even parity, 2 stop bits; FIFOs on and
    # reset, trigger level 1; no interrupts.
    for addr, value in [(3, 0x9f), (0, 10), (1, 0), (3, 0x1f), (2, 0x07), (1, 0)]:
        await wishbone(dut, addr, value)
    assert await wishbone(dut, 3) == 0x1f


async def u16550_poll(dut, lsr, data, origin, stop):
    """Read the LSR in a loop and the receive buffer whenever a byte is
    ready. Keep every LSR value that is not idle, with its time."""
    while not stop:
        value = await wishbone(dut, 5)
        if value & 0x1f:
            lsr.append([cycle() - origin, value])
        if value & 1:
            data.append(await wishbone(dut, 0))


async def register(dut, address, value=None):
    """Default multiplexed 8051 interface on the OpenCores controller."""
    await FallingEdge(dut.clk)
    dut.port_in.value = address
    dut.ale.value = 1
    await FallingEdge(dut.clk)
    dut.ale.value = 0
    if value is None:
        dut.rd.value = 1
    else:
        dut.port_in.value = value
        dut.wr.value = 1
    await FallingEdge(dut.clk)
    if value is None:
        value = int(dut.port_io.value)
    dut.rd.value = dut.wr.value = 0
    return value


async def can_init(dut, bit):
    # PeliCAN, single open filter, BEI and RI, SJW=1, TSEG2=5, TSEG1=14.
    for addr, value in [(31, 128), (0, 9), (4, 129), (6, bit // 40 - 1), (7, 0x4d)]:
        await register(dut, addr, value)
        assert await register(dut, addr) == value
    for addr in range(16, 24):
        await register(dut, addr, 255 if addr >= 20 else 0)
    await register(dut, 0, 8)
    assert await register(dut, 0) == 8


async def can_read(dut):
    regs = {name: await register(dut, a) for name, a in
            [('ir', 3), ('ecc', 12), ('sr', 2), ('rxerr', 14), ('txerr', 15), ('rmc', 29)]}
    frames = []
    counts = [regs["rmc"]]
    while counts[-1]:
        info = await register(dut, 16)
        header = 5 if info & 128 else 3
        size = 0 if info & 64 else min(8, info & 15)
        frames.append([info] + [await register(dut, 16 + i) for i in range(1, header + size)])
        await register(dut, 1, 4)
        await ClockCycles(dut.clk, 5)
        counts.append(await register(dut, 29))
        assert counts[-1] == counts[-2] - 1, counts
    return dict(regs, delivered=frames, rmc_history=counts)


async def can_writes(bsp, writes, origin):
    # Diagnostic only. Sample the temporary buffer's address and data
    # before the rising clock edge that commits each byte.
    while True:
        await RisingEdge(bsp.write_data_to_tmp_fifo)
        await FallingEdge(bsp.clk)
        writes.append([cycle() - origin, int(bsp.byte_cnt.value), int(bsp.tmp_data.value)])


def cycle():
    return int(get_sim_time(unit="ps") // PERIOD)


async def changes(signal, rows, origin, shift=0):
    while True:
        await ValueChange(signal)
        value = int(signal.value) >> shift
        rows.append([cycle() - origin, value])


def trace_of(frame, name):
    trace = object.__new__(sigrok.Trace)
    trace.names, trace.clock_hz, trace.n = [name], CLOCK_HZ, frame["cycles"]
    trace.changes = [(t, (v & 1,)) for t, v in frame["wire"]]
    return trace


def lin_decode(frame):
    trace = trace_of(frame, "lin")
    decoder = "uart:rx=lin:baudrate=19200,lin"
    fields = trace.decode(decoder, "lin=data:control:inline_error")
    found = trace.decode(decoder, "uart=rx-warnings:rx-break,lin=error:inline_error")
    # The break is a character with its stop bit low: the UART decoder
    # reports it as a frame error inside the span it marks as the break.
    breaks = [(a, b) for a, b, text in found if text == "Break condition"]
    errors = [e for e in found if e[2] != "Break condition" and not (
        e[2] == "Frame error" and any(a <= e[0] and e[1] <= b for a, b in breaks))]
    delivered = []
    for _, _, text in fields:
        if text.startswith("ID: "):
            delivered.append(int(text.split()[1], 16))
        elif text.startswith(("Data: ", "Checksum: ")):
            delivered.append(int(text.split()[-1], 16))
    return dict(delivered=delivered, errors=errors, fields=[x for _, _, x in fields])


def dmx_decode(frame):
    found = trace_of(frame, "dmx").decode("dmx512")
    names = [x for _, _, x in found]
    return dict(delivered=[int(x.split(" / ")[0]) for x in names if " / 0x" in x],
                errors=[e for e in found if "nvalid" in e[2]],
                fields=[x for x in names if x not in ("0", "1", "Start bit", "Stop bit")])


def sbus_decode(frame):
    trace = trace_of(frame, "sbus")
    uart = "uart:rx=sbus:baudrate=100000:parity=even:stop_bits=2.0:invert_rx=yes"
    data = trace.decode(uart, "uart=rx-data")
    errors = trace.decode(uart, "uart=rx-parity-err:rx-warnings")
    channels = trace.decode(uart + ",sbus_futaba", "sbus_futaba", extra=True)
    return dict(delivered=[int(x, 16) for _, _, x in data], errors=errors,
                channels=[x for _, _, x in channels])


async def capture(dut, send, bit):
    await FallingEdge(dut.clk)
    origin = cycle()
    wire = [[0, int(dut.sample.value) >> 6]]
    events = []
    tasks = [cocotb.start_soon(changes(dut.sample, wire, origin, 6))]
    if RX in ("usb", "i2c", "uart", "ueuart", "fpgacan", "spi", "i2cslave", "wbuart"):
        event = dut.usb_event if RX == "usb" else dut.rx_event
        tasks.append(cocotb.start_soon(changes(event, events, origin)))
    if RX == "u16550":
        lsr, data, stop = [], [], []
        poll = cocotb.start_soon(u16550_poll(dut, lsr, data, origin, stop))
    if RX == "can":
        bsp = dut.receiver.i_can_bsp
        before = int(bsp.byte_cnt.value)
        tasks.append(cocotb.start_soon(can_writes(bsp, events, origin)))
    host = await bridge(send)()
    # Include any part still queued or transmitting when the driver returns.
    gap = {"uart": 34, "sbus": 32, "usb": 20, "i2c": 24, "can": 4 * 80, "spi": 24,
           "i2cslave": 24, "lin": 64, "dmx": 32}[FRAME.get(RX, RX) if RX != "spi" else RX]
    await ClockCycles(dut.clk, gap * bit)
    for task in tasks:
        task.cancel()
    frame = dict(wire=wire, cycles=cycle() - origin, host=host)
    if RX == "u16550":
        stop.append(True)
        await poll
        frame.update(lsr=lsr, delivered=data)
        return frame
    if RX in ("lin", "dmx"):
        frame.update((lin_decode if RX == "lin" else dmx_decode)(frame))
        return frame
    if RX in ("ueuart", "spi"):
        frame["events"] = [[t, v] for t, v in events if v]
        frame["delivered"] = [v & 255 for t, v in events if v]
        if RX == "ueuart":
            frame["rx_error"] = any(v & 2 for _, v in wire)
        return frame
    if RX == "wbuart":
        # Each o_wr with its byte and the three error lines in that clock;
        # the lines themselves are wire bits 1 to 3.
        frame["events"] = [[t, v] for t, v in events if v]
        frame["delivered"] = [v & 255 for t, v in events if v]
        frame["rx_error"] = any(v & 14 for _, v in wire)
        return frame
    if RX == "i2cslave":
        frame["events"] = [[t, v] for t, v in events if v]
        frame["delivered"] = [[v >> 8 & 255, v & 255] for t, v in events if v]
        return frame
    if RX == "fpgacan":
        frame["events"] = [[t, v] for t, v in events if v]
        frames, current = [], []
        for _, v in frame["events"]:
            if not current:
                current.append(v >> 8 & 0x7ff)
            current.append(v & 255)
            if v >> 19 & 1:
                frames.append(current)
                current = []
        if current:
            frames.append(current)
        frame["delivered"] = frames
        frame["acked"] = any(not v & 2 for _, v in wire)
        return frame
    if RX == "can":
        frame.update(await can_read(dut))
        frame.update(tmp_writes=events, byte_cnt_before=before, byte_cnt_after=int(bsp.byte_cnt.value))
    elif RX == "sbus":
        frame.update(sbus_decode(frame))
    elif RX == "usb":
        for shift, field in enumerate(("status", "pids", "fifo")):
            frame[field] = [[t, v >> (9 * shift) & 255] for t, v in events if v & (256 << (9 * shift))]
    else:
        frame["events"] = [[t, v] for t, v in events if v]
        frame["delivered"] = [v & 255 for t, v in events if v]
        if RX == "i2c":
            frame["addressed"] = any(v & 16 for _, v in wire)
        else:
            frame["frame_error"] = any(v & 2 for _, v in wire)
            frame["overrun_error"] = any(v & 4 for _, v in wire)
    if RX == "usb":
        frame["delivered"] = dict(request=[b for _, b in frame["fifo"]],
                                  handshake=frame["pids"][0][1] if frame["pids"] else None,
                                  descriptor=host["descriptor"])
    return frame


def expected_output():
    if RX in FRAME:
        return {"u16550": i2c2.SbusTx.message(glitch.SBUS_CHANNELS), "ueuart": UART,
                "fpgacan": [[glitch.IDENT, *glitch.DATA]],
                "wbuart": i2c2.SbusTx.message(glitch.SBUS_CHANNELS)}[RX]
    if RX in ("spi", "dmx"):
        return SPI if RX == "spi" else [0] + DMX
    if RX == "i2cslave":
        return [[0, I2C_SLAVE[1]], [1, I2C_SLAVE[2]]]
    if RX == "lin":
        return [LIN_ID] + LIN_DATA + [LIN_CHECKSUM]
    return {
        "can": [[len(glitch.DATA), glitch.IDENT >> 3, (glitch.IDENT & 7) << 5, *glitch.DATA]],
        "usb": dict(request=tb.GET_DEVICE_DESCRIPTOR, handshake=pe.usb_pid(pe.USB_ACK),
                    descriptor=tb.USB_DEVICE_DESCRIPTOR),
        "uart": UART,
        "sbus": i2c2.SbusTx.message(glitch.SBUS_CHANNELS),
        "i2c": I2C,
    }[RX]


def save(name, record):
    (JOB / name).write_text(json.dumps(record, separators=(",", ":")) + "\n")


@cocotb.test(timeout_time=5000, timeout_unit="ms")
async def run(dut):
    job = json.loads((JOB / "job.json").read_text())
    bit = job["bit"]
    expected = expected_output()
    if RX in AUX_PS:
        # Running before the reset, so that the receiver sees it.
        cocotb.start_soon(Clock(dut.aux_clk, AUX_PS[RX], unit="ps").start())
    if RX == "usb":
        await tb.usb_start(dut)
    else:
        await tb.reset(dut, period_ps=PERIOD)
    if RX == "u16550":
        dut.wb_stb.value = dut.wb_we.value = 0
        await u16550_init(dut)
    if RX == "can":
        await can_init(dut, bit)
    if RX == "uart":
        dut.prescale.value = bit // 8
    chip = pe.Chip(Port(dut))
    send = await bridge(configure)(chip, bit)
    await bridge(chip.inject_disarm)()
    if job["gate"]:
        frames = []
        for _ in range(10):
            frame = await capture(dut, send, bit)
            frame["outcome"] = verdict(RX, frame, expected)
            frames.append(frame)
            save("gate.json", dict(receiver=RX, bit=bit, expected=expected, frames=frames))
            if frame["outcome"] != "no effect":
                break
        return
    for fault, position in job["points"]:
        start = monotonic()
        clean = await capture(dut, send, bit)
        assert verdict(RX, clean, expected) == "no effect", clean
        settings = job["plan"][position][fault]
        await bridge(lambda: chip.inject_arm(**settings))()
        armed = await capture(dut, send, bit)
        status = await bridge(chip.inject_status)()
        await bridge(chip.inject_disarm)()
        followup = await capture(dut, send, bit)
        record = dict(receiver=RX, bit=bit, position=position, fault=fault, settings=settings,
                      expected=expected, status=status, clean=clean, armed=armed, followup=followup)
        record["outcome"] = classify(record)
        record["seconds"] = round(monotonic() - start, 4)
        save(f"{fault}-{position:03}.json", record)
        assert status == dict(armed=False, active=False, fired=True, overlap=False, remaining=0), record
        check_window(armed, settings)
        if record["outcome"] == "receiver hung":
            break  # runner starts a new process for the remaining points
