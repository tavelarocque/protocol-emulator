# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Cocotb harness that runs a blind census hand-in on the actual RTL or
post-layout gate-level netlist, driven strictly through the chip's pins.

Invoked by flex/run_on_chip.py with CENSUS_JOB pointing to a JSON file:
  {
    "name": "ac97",
    "words": [0x..., ...],
    "config": {"set_base": 1, ...},
    "modes": {"1": "pp", "2": "pp"},
    "tx": [0x..., ...],
    "inputs": 255,
    "stimulus": [[cycle, hex_val], ...],
    "cycles": 10000,
    "out_path": "/tmp/.../chip_out.txt"
  }

Program memory, thread configuration, pin modes, and TX data are loaded
over the SPI slave port. TX streams of more than 4 words use the chip's
hardware 1024-word packet buffer in PLAY mode so words enter thread 0's
TX FIFO at 1 word/cycle, matching pe_sim without any testbench backdoor.
When len(tx) <= 4, the packet buffer runs in RECORD mode so up to 1023
RX words are captured without overflowing thread 0's 4-deep RX FIFO.
"""

import json
import os
import sys

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "host"))
import protocol_emulator as pe  # noqa: E402

try:
    from cocotb import bridge, resume
except ImportError:
    from cocotb._bridge import bridge, resume

HALF = 6  # core clocks per SCK phase (must be >= 4)
BUF_CTRL, BUF_PTR, BUF_END, BUF_DATA = 0x68, 0x69, 0x6A, 0x6B


def drive_spi(dut, sck, cs_n, mosi):
    dut.ui_in.value = sck | (cs_n << 1) | (mosi << 2)


def sim_port(dut):
    state = {"bits": 0, "write": False}

    @resume
    async def set_pins(sck, cs_n, mosi):
        if cs_n:
            state["bits"] = 0
        elif sck:
            if state["bits"] == 0:
                state["write"] = bool(mosi)
            state["bits"] += 1
        drive_spi(dut, sck, cs_n, mosi)
        await ClockCycles(dut.clk, HALF)

    @resume
    async def read_miso():
        miso = dut.uo_out.value[0]
        if state["write"] and not miso.is_resolvable:
            return 0
        return int(miso)

    return pe.BitBangPort(set_pins, read_miso)


def mode_code(name):
    return {"in": pe.INPUT, "pp": pe.PUSH_PULL, "od": pe.OPEN_DRAIN}[name]


def driven_pins(dut):
    """Output register byte as pe_sim prints it: driven level on active
    push-pull/open-drain outputs, 1 on released open-drain and inputs."""
    out = int(dut.uio_out.value)
    oe = int(dut.uio_oe.value)
    v = 0
    for k in range(8):
        bit = ((out >> k) & 1) if ((oe >> k) & 1) else 1
        v |= bit << k
    return v


@cocotb.test(timeout_time=3000, timeout_unit="ms")
async def test_census_program(dut):
    job_path = os.environ.get("CENSUS_JOB")
    assert job_path, "CENSUS_JOB environment variable must point to a job JSON file"
    with open(job_path) as f:
        job = json.load(f)

    words = job["words"]
    cfg = job.get("config", {})
    modes = {int(k): mode_code(v) for k, v in job.get("modes", {}).items()}
    tx = job.get("tx", [])
    default_inputs = int(job.get("inputs", 0xFF)) & 0xFF
    stimulus = [(int(c), int(v) & 0xFF) for c, v in job.get("stimulus", [])]
    cycles = int(job["cycles"])
    out_path = job["out_path"]

    clock = Clock(dut.clk, 100_000, unit="ps")  # 10 MHz
    clock.start()
    dut.ena.value = 1
    dut.dev_mode.value = 0
    drive_spi(dut, 0, 1, 0)
    dut.uio_in.value = 0xFF  # idle high through reset and SPI load (sync1=sync2=0xFF)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 4)

    chip = pe.Chip(sim_port(dut))

    @bridge
    def setup_chip():
        chip.stop()
        chip.write(BUF_CTRL, 0)
        chip.load(words, threads=(0,))
        auto = (
            (1 if cfg.get("autopull", 0) else 0)
            | (2 if cfg.get("autopush", 0) else 0)
            | (4 if cfg.get("crc_invert", 0) else 0)
            | (8 if cfg.get("crc_in", 0) else 0)
        )
        chip.configure(
            thread=0,
            start=cfg.get("start", 0),
            out_base=cfg.get("out_base", 0),
            out_count=cfg.get("out_count", 1),
            set_base=cfg.get("set_base", 0),
            set_count=cfg.get("set_count", 1),
            in_base=cfg.get("in_base", 0),
            threshold=cfg.get("threshold", 8),
            timeout_vector=cfg.get("timeout_vector", 0),
            timeout=cfg.get("timeout", 0),
            sideset_base=cfg.get("sideset_base", 0),
            sideset_count=cfg.get("sideset_count", 0),
            clkdiv=cfg.get("clkdiv", 0),
            out_msb_first=bool(cfg.get("out_msb_first", 0)),
            in_msb_first=bool(cfg.get("in_msb_first", 0)),
            auto=auto,
        )
        crc_poly = int(cfg.get("crc_poly", 0)) & 0xFFFFFFFF
        crc_init = int(cfg.get("crc_init", 0)) & 0xFFFFFFFF
        chip.write(pe.CRC_POLY, crc_poly & 0xFFFF)
        chip.write(pe.CRC_POLY + 1, (crc_poly >> 16) & 0xFFFF)
        chip.write(pe.CRC_INIT, crc_init & 0xFFFF)
        chip.write(pe.CRC_INIT + 1, (crc_init >> 16) & 0xFFFF)
        chip.set_pin_modes(modes)

        if tx and len(tx) > pe.FIFO_DEPTH:
            assert len(tx) <= 1023, f"TX stream too long for packet buffer ({len(tx)})"
            chip.write(BUF_PTR, 0)
            chip.write_many([(BUF_DATA, w & 0xFFFF) for w in tx])
            chip.write(BUF_PTR, 0)
            chip.write(BUF_END, len(tx))
            chip.write(BUF_CTRL, 1)  # PLAY into thread 0 TX FIFO
        else:
            for w in tx:
                chip.write(pe.TX_FIFO, w & 0xFFFF)
            chip.write(BUF_PTR, 0)
            chip.write(BUF_END, 1023)
            chip.write(BUF_CTRL, 2)  # RECORD from thread 0 RX FIFO

    await setup_chip()
    # Give packet buffer a few cycles to pre-fill TX FIFO before starting thread 0.
    await ClockCycles(dut.clk, 8)

    lines_out = []
    done_ev = cocotb.triggers.Event()

    async def watch_and_drive():
        # Wait for the exact cycle thread 0 becomes enabled (uo_out[1] == 1).
        while True:
            await RisingEdge(dut.clk)
            if (int(dut.uo_out.value) >> 1) & 1:
                break

        stim_idx = 0
        cur_in = default_inputs
        last_pins = -1

        for c in range(cycles):
            pins = driven_pins(dut)
            if pins != last_pins:
                lines_out.append(f"pins {c} {pins:02x}")
                last_pins = pins

            # Drive uio_in for cycle c + 1 before the next rising edge so the
            # input synchroniser captures stimulus[k] on rising edge k,
            # matching pe_sim's cycle-for-cycle timing.
            while stim_idx < len(stimulus) and stimulus[stim_idx][0] <= c + 1:
                cur_in = stimulus[stim_idx][1]
                stim_idx += 1
            dut.uio_in.value = cur_in

            await RisingEdge(dut.clk)

        done_ev.set()

    watcher = cocotb.start_soon(watch_and_drive())

    @bridge
    def start_thread():
        chip.run(threads=(0,))

    await start_thread()
    await done_ev.wait()
    watcher.kill()

    recording = len(tx) <= pe.FIFO_DEPTH

    @bridge
    def collect_rx():
        chip.stop()
        got = []
        if recording:
            count = chip.read(BUF_PTR)
            chip.write(BUF_CTRL, 0)
            chip.write(BUF_PTR, 0)
            for _ in range(count):
                got.append(chip.read(BUF_DATA))
        else:
            chip.write(BUF_CTRL, 0)
        while True:
            w = chip.try_pop(0)
            if w is None:
                break
            got.append(w)
        return got

    rx_words = await collect_rx()
    for w in rx_words:
        lines_out.append(f"rx {w}")

    with open(out_path, "w") as f:
        for line in lines_out:
            f.write(line + "\n")
