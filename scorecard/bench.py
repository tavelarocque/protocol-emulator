"""One Icarus process, one receiver, at most one failed follow-up."""
import json
import os
from pathlib import Path
from time import monotonic

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge, ValueChange
from cocotb.utils import get_sim_time

import test as tb
from test import bridge, firmware, glitch, i2c2, pe, sigrok
from classify import classify, verdict
from plan import check_window

RX = os.environ["RX"]
JOB = Path(os.environ["JOB_DIR"])
PERIOD = tb.USB_CLK_PS if RX == "usb" else 100_000
UART = list(b"The quick brown ")
I2C = [0x5a, 0xa5]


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
    if RX == "can":
        pe.Can(chip, firmware("can"), bitrate=10_000_000 // bit)
        words = pe.Can.tx_words(glitch.IDENT, glitch.DATA)

        def send():
            # One attempt. A recessive bit driven dominant by the injector
            # can cause the chip itself to report arbitration loss (2).
            chip.write_many([(pe.TX_FIFO + pe.BANK, w) for w in words])
            return chip.pop(thread=1)
    elif RX == "uart":
        pe.UartTx(chip, firmware("uart_tx"), baud=10_000_000 // bit)

        def send():
            chip.write_many([(pe.TX_FIFO, b) for b in UART[:4]])
            for b in UART[4:]:
                chip.push(b)
            while chip.status()["tx_level"]:
                pass
    elif RX == "i2c":
        chip.load(firmware("i2c_controller"))
        chip.configure(set_base=1, timeout=10000, timeout_vector=tb.I2C_TIMEOUT_VECTOR)
        chip.set_pin_modes({0: pe.OPEN_DRAIN, 1: pe.OPEN_DRAIN})
        chip.run()
        chip.push(4)

        def send():
            chip.write_many([(pe.TX_FIFO, w) for w in tb.i2c_words(0x2a, I2C)])
            # Each queued word produces one report even on a clock
            # stretch timeout. Drain all three before the next transfer.
            return [chip.pop() for _ in range(3)]
    elif RX == "sbus":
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


def sbus_decode(frame):
    trace = object.__new__(sigrok.Trace)
    trace.names, trace.clock_hz, trace.n = ["sbus"], 10_000_000, frame["cycles"]
    trace.changes = [(t, (v & 1,)) for t, v in frame["wire"]]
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
    if RX in ("usb", "i2c", "uart"):
        event = dut.usb_event if RX == "usb" else dut.rx_event
        tasks.append(cocotb.start_soon(changes(event, events, origin)))
    if RX == "can":
        bsp = dut.receiver.i_can_bsp
        before = int(bsp.byte_cnt.value)
        tasks.append(cocotb.start_soon(can_writes(bsp, events, origin)))
    host = await bridge(send)()
    # Include any part still queued or transmitting when the driver returns.
    gap = {"uart": 34, "sbus": 32, "usb": 20, "i2c": 24, "can": 4 * 80}[RX]
    await ClockCycles(dut.clk, gap * bit)
    for task in tasks:
        task.cancel()
    frame = dict(wire=wire, cycles=cycle() - origin, host=host)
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
    if RX == "usb":
        await tb.usb_start(dut)
    else:
        await tb.reset(dut)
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
