# Untested on hardware: no chip exists yet. Checked in simulation only.
# SPDX-License-Identifier: Apache-2.0
"""Standalone SPI bench. Run make COCOTB_TEST_MODULES=test_bringup."""

import importlib.util
import subprocess
import sys
from pathlib import Path

import cocotb
from cocotb.triggers import ClockCycles, First, ValueChange
import test as bench

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "bringup"), str(ROOT / "examples/selftest")]
import bringup as kit
import capture
import glitch
import sigrok
import protocol_emulator as pe


class Port(bench.WordPort):
    def transfer_many(self, words):
        return [self.transfer(w) for w in words]


async def pullups(dut, jedec=None):
    # Optional mode-0 MISO stimulus. The picosoc model lacks opcode 9F.
    reply = int.from_bytes(b"\xff" + (jedec or b""), "big")
    bit, last = 31, 0
    while True:
        value = (int(dut.uio_out.value) | ~int(dut.uio_oe.value)) & 255
        if jedec and not value & 8:
            if last and not value & 1:
                bit -= 1
            last = value & 1
            if bit >= 0 and not reply >> bit & 1:
                value &= ~4
        dut.uio_in.value = value
        await First(ValueChange(dut.uio_oe), ValueChange(dut.uio_out))


@cocotb.test(timeout_time=300, timeout_unit="ms")
async def bare_board(dut):
    results = []
    assert kit.SWEEP == (10, 20, 40)
    for mhz in kit.SWEEP:
        clock = await bench.reset(dut, period_ps=1_000_000 // mhz)
        pins = cocotb.start_soon(pullups(dut))
        chip = pe.Chip(Port(dut))
        if mhz == 10:
            results.append(await bench.bridge(kit.link)(chip))
            assert results[-1] == "PASS"
        results.append(await bench.bridge(kit.self_test)(chip, mhz))
        pins.cancel()
        clock.stop()
        assert results[-1] == "PASS"
    kit.summary(results)


spec = importlib.util.spec_from_file_location("ws2812_host", ROOT / "examples/ws2812/host.py")
encoder = sys.modules["ws2812_host"] = importlib.util.module_from_spec(spec)
spec.loader.exec_module(encoder)


def check_plans():
    assert kit.CLOCK == glitch.CLOCK_HZ
    assert kit.CHANNELS == glitch.SBUS_CHANNELS
    message = glitch.i2c2.SbusTx.message(kit.CHANNELS)
    assert bytes(message) == capture.SBUS
    assert kit.SBUS == glitch.sbus_plan(message, glitch.SBUS_BYTE, glitch.SBUS_BIT,
                                        kit.CLOCK // glitch.SBUS_BAUD)[0]
    assert (kit.IDENT, kit.DATA) == (glitch.IDENT, glitch.DATA)
    assert kit.CAN == glitch.can_plan(kit.IDENT, kit.DATA, glitch.BYTE, glitch.BIT,
                                      kit.CLOCK // glitch.BITRATE)[0]


def recordings(trace, demo, path):
    # Match the FX2 edge and pretrigger. In particular WS2812 must start
    # in the low idle interval, after P0 first switches from input to output.
    rate, count, last, trigger = capture.SETTINGS[demo]
    pin, edge = trigger.split("=")
    at = next(t for t, v in trace.level(pin)[1:] if v == int(edge == "r"))
    start = at - (count // 100) * kit.CLOCK // rate
    trace.vcd(path, start=max(start, 0))
    # Also exercise the .sr path at the analyser rate. Extend idle on
    # either side of the fast simulated SPI host to fill the sample window.
    raw = bytearray()
    value = 255  # released pads before the first recorded sample
    for t, levels in trace.changes:
        index = min(count, max(0, round((t - start) * rate / kit.CLOCK)))
        raw.extend(bytes([value]) * (index - len(raw)))
        value = sum(v << k for k, v in enumerate(levels))
    raw.extend(bytes([value]) * (count - len(raw)))
    binary = path.with_suffix(".bin")
    binary.write_bytes(raw)
    try:
        subprocess.run(["sigrok-cli", "-i", str(binary), "-I",
                        f"binary:numchannels=8:samplerate={rate}",
                        "-C", ",".join(f"{p}=D{p}" for p in range(last + 1)),
                        "-O", "srzip", "-o", str(path.with_suffix(".sr"))], check=True)
    finally:
        binary.unlink()


class NoArm(pe.Chip):
    def inject_arm(self, **settings):
        pass


@cocotb.test(timeout_time=150, timeout_unit="ms")
async def demos(dut):
    check_plans()
    results = []
    out = ROOT / "test/sim_build/bringup"
    out.mkdir(parents=True, exist_ok=True)
    for case in (*capture.SETTINGS, "part", "unarmed"):
        demo = {"part": "spi", "unarmed": "sbus"}.get(case, case)
        jedec = bytes.fromhex("123456") if case == "part" else None
        clock = await bench.reset(dut)
        pins = cocotb.start_soon(pullups(dut, jedec))
        await ClockCycles(dut.clk, 5)
        trace = sigrok.Trace(dut, {"D%d" % p: lambda p=p: int(dut.uio_in.value[p])
                                   for p in range(8)})
        chip = (NoArm if case == "unarmed" else pe.Chip)(Port(dut))
        args = (chip, jedec) if jedec else (chip,)
        result = await bench.bridge(getattr(kit, demo))(*args)
        await ClockCycles(dut.clk, 110000 if demo == "four" else 10000)
        trace.stop()
        pins.cancel()
        clock.stop()
        path = out / (case + ".vcd")
        recordings(trace, demo, path)
        if case == "unarmed":
            assert result == "FAIL"
            try:
                capture.judge(demo, path)
            except ValueError as error:
                assert "got '37', expected '3F'" in str(error), error
                print("PASS rejected unarmed recording", error)
            else:
                raise AssertionError("accepted three clean SBUS messages")
            continue
        assert result == "LOOK"
        results.append(result)
        expected = jedec or b"\xff\xff\xff"
        verdict = capture.judge(demo, path, expected)
        assert capture.judge(demo, path.with_suffix(".sr"), expected) == verdict
        print("PASS VCD + SR", verdict)
    kit.summary(results)
