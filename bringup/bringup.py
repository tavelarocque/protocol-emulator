# Untested on hardware: no chip exists yet. Checked in simulation only.
# SPDX-License-Identifier: Apache-2.0
"""MicroPython bench steps. Start each with a reset chip. See README.md."""

import protocol_emulator as pe

CLOCK = 10_000_000
SWEEP = (10, 20, 40)
# Checked against examples/glitch/glitch.py in test_bringup.
CHANNELS = [992, 1500, 172, 992, 1811, 172, 992, 992, 1200, 800] + [992] * 6
SBUS = dict(pin=0, edge=0, count=31, offset=0, length=100)
CAN = dict(pin=1, edge=2, count=8, offset=0, length=160)
IDENT = 0x123
DATA = [1, 2, 3]


def _step(name):
    def wrap(action):
        def step(chip, *args):
            try:
                result, detail = action(chip, *args)
            except Exception as exc:
                result, detail = "FAIL", str(exc)
            print(result, name, detail)
            return result
        return step
    return wrap


@_step("link")
def link(chip):
    # No output enables or SRAM writes.
    old = chip.read(pe.CLKDIV)
    try:
        got = []
        for value in (0xA55A, 0x5AA5):
            chip.write(pe.CLKDIV, value)
            got.append(chip.read(pe.CLKDIV))
    finally:
        chip.write(pe.CLKDIV, old)
    ok = got == [0xA55A, 0x5AA5] and chip.read(pe.CLKDIV) == old
    return ("PASS" if ok else "FAIL"), "CLKDIV %04X %04X" % tuple(got)


@_step("self-test")
def self_test(chip, mhz=10):
    import selftest
    results = selftest.run(chip)
    bad = [n + " " + d for n, ok, d in results if not ok]
    count = len(results) - len(bad)
    detail = "%d MHz %d/16" % (mhz, count)
    if bad:
        detail += " " + ", ".join(bad)
    return ("PASS" if count == 16 and not bad else "FAIL"), detail


def _uart(chip, baud, data):
    tx = pe.UartTx(chip, pe.load_hex("uart_tx.hex"), baud)
    tx.write(data)
    # FIFO empty can still mean the last byte is shifting out.
    for _ in range(120):
        s = chip.status()
        if s["enabled"] and s["pc"] == 3 and not s["tx_level"]:
            return
    raise RuntimeError("UART did not return to PULL")


@_step("uart")
def uart(chip):
    _uart(chip, 115200, b"hello")
    return "LOOK", "P0 115200 8N1 hello (5 bytes)"


@_step("midi")
def midi(chip):
    _uart(chip, 31250, [0x90, 60, 100, 0x80, 60, 0])
    return "LOOK", "P0 31250 note 60 on 100 off 0"


def _triplet(chip, plan, send):
    chip.inject_disarm()
    states = []
    for i in range(3):
        if i == 1:
            chip.inject_arm(**plan)
        send()
        states.append(chip.read(pe.INJ_STATUS))
    return states


@_step("sbus")
def sbus(chip):
    from i2c2_protocols import SbusTx
    tx = SbusTx(chip, pe.load_hex("sbus_tx.hex"))

    def send():
        tx.send(CHANNELS)
        for _ in range(10):  # at least 1920 clocks for the last byte and idle
            chip.status()

    states = _triplet(chip, SBUS, send)
    return ("LOOK" if states == [0, 4, 4] else "FAIL"), (
        "P0 INJ %s byte 6 expect 37 3F 37" % states)


@_step("can")
def can(chip):
    # Bare TXD. P0 (RXD) pulled high, so no frame gets an ACK.
    # A real CAN node needs a transceiver. Do not connect it for this test.
    pe.Can(chip, pe.load_hex("can.hex"), bitrate=62500)
    words = pe.Can.tx_words(IDENT, DATA)
    replies = []

    def send():
        # The bit-banged host cannot promise a refill every 15 bits.
        # Queue the entire frame on the stopped transmitter.
        chip.stop()
        for w in words:
            chip.push(w, thread=1)
        chip.run((1,))
        for _ in range(100):
            result = chip.try_pop(thread=1)
            if result is not None:
                replies.append(result)
                return
        raise RuntimeError("no TX result, check P0 pull-up")

    states = _triplet(chip, CAN, send)
    ok = states == [0, 4, 4] and replies == [1, 1, 1]
    return ("LOOK" if ok else "FAIL"), (
        "P1 INJ %s TX %s (1 = no ACK)" % (states, replies))


@_step("ws")
def ws(chip):
    from misc_protocols import Ws2812Tx
    from ws2812_host import encode
    tx = Ws2812Tx(chip, pe.load_hex("ws2812.hex"))
    # Establish low on the pad before starting the preloaded frame.
    chip.stop()
    tx.write(encode([[(255, 128, 0), (0, 64, 255)]]))
    chip.run()
    return "LOOK", "P0 48 bits #FF8000 #0040FF"


@_step("spi")
def spi(chip, expected=(255, 255, 255)):
    flash = pe.SpiController(chip, pe.load_hex("spi_fast.hex"), sck_hz=500000)
    reply = flash.transfer([0x9F, 0, 0, 0])[1:]
    return ("LOOK" if reply == list(expected) else "FAIL"), (
        "9F reply %02X %02X %02X" % tuple(reply))


@_step("four")
def four(chip):
    # One CTRL write starts all four. No FIFO refills during the burst.
    chip.stop()
    for t, name in enumerate(("uart_tx", "uart_tx", "wiegand_tx", "i2s_tx")):
        chip.load(pe.load_hex(name + ".hex"), threads=(t,))
    chip.configure(0)
    chip.configure(1, out_base=1, set_base=1)
    chip.configure(2, set_base=2, set_count=2, threshold=16, clkdiv=250)
    chip.configure(3, start=8, sideset_base=4, sideset_count=2, out_base=6,
                   threshold=16, out_msb_first=True, clkdiv=4)
    # Wiegand 10100101 LSB first. A second stereo pair closes the first.
    for t, words in enumerate(([83, 0x55, 0x41], [316, 0x90, 60, 100],
                               [7, 0xA5], [0x1234, 0xABCD, 0, 0])):
        for word in words:
            chip.push(word, thread=t)
    chip.set_pin_modes({p: pe.PUSH_PULL for p in range(7)})
    chip.run((0, 1, 2, 3))
    return "LOOK", "P0 UART 55 41, P1 MIDI 60, P2/3 Wiegand A5, P4-6 I2S 1234 ABCD"


def summary(results):
    print("Summary PASS %d FAIL %d LOOK %d" %
          (results.count("PASS"), results.count("FAIL"), results.count("LOOK")))


# Board only. Keep SDK imports out of the steps above.
def board():
    from ttboard.demoboard import DemoBoard
    from ttboard.mode import RPMode
    tt = DemoBoard.get()
    design = tt.shuttle.tt_um_tavelarocque_protocol_emulator
    tt.clock_project_stop()
    tt.mode = RPMode.ASIC_RP_CONTROL
    tt.reset_project(True)
    # The SDK can automatically start the design's declared clock on enable.
    # Keep reset asserted and choose the first rate explicitly in reset().
    saved = tt.apply_configs
    try:
        tt.apply_configs = False
        enabled = design.enable()
    finally:
        tt.apply_configs = saved
    if not enabled or tt.mode != RPMode.ASIC_RP_CONTROL:
        raise RuntimeError("check project and config.ini mode")
    return tt


def reset(tt, mhz=10):
    from machine import Pin
    tt.reset_project(True)
    tt.clock_project_stop()
    tt.ui_in.value = 2  # SCK low, CS_N high, MOSI low
    tt.uio_oe_pico.value = 0
    for i in range(8):
        getattr(tt.pins, "uio%d" % i).pull = Pin.PULL_UP
    tt.clock_project_PWM(mhz * 1000000)
    if tt.auto_clocking_freq != mhz * 1000000:
        raise RuntimeError("check PWM rate %s" % tt.auto_clocking_freq)
    tt.reset_project(False)
    return pe.Chip(pe.demo_board_port())


def demos(tt):
    """Analyser only. Wait for the PC verdict before resetting the pads."""
    results = []
    try:
        for name, step in (("uart", uart), ("sbus", sbus), ("can", can),
                           ("ws", ws), ("midi", midi), ("spi", spi), ("four", four)):
            chip = reset(tt)
            input("Arm capture.py %s then press Enter " % name)
            results.append(step(chip))
            if results[-1] == "FAIL" or input("After PC verdict, Enter to continue or q to stop "):
                break
    finally:
        summary(results)


def sweep(tt):
    results = []
    try:
        for mhz in SWEEP:
            try:
                chip = reset(tt, mhz)
            except Exception as exc:
                print("FAIL clock", mhz, "MHz", exc)
                results.append("FAIL")
                break
            results.append(self_test(chip, mhz))
            if results[-1] == "FAIL":
                break
    finally:
        summary(results)
        reset(tt)
