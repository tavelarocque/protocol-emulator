# SPDX-License-Identifier: Apache-2.0
"""Bare-board check for v2.6. Call run(chip) after reset."""

import protocol_emulator as pe


THREADS = (0, 1, 2, 3)
MEMORY_CYCLES = 674
THREAD_TICKS = 62
PAD_SAMPLE = 0xFE0F
CRC_POLY = 0xEDB88320
# From pe_sim, checked by check.py. First OUT shifts right, then left.
SIGNATURES = (
    ((0x65C9, 0xCB6E, 0xD082, 0xFEA6),
     (0xED41, 0xC88C, 0xE9EB, 0xFF8E),
     (0x218D, 0xCCAA, 0xA250, 0xBDC6),
     (0xA905, 0xCF48, 0x9B39, 0xEBAE)),
    ((0x65C9, 0xEB2F, 0x6639, 0x7AEC),
     (0xED41, 0xF27E, 0x7600, 0x7B86),
     (0x218D, 0xE4A7, 0x839D, 0xBCC6),
     (0xA905, 0xFDF6, 0x93A4, 0xD3AC)),
)


def _image(name):
    path = __file__.rsplit("/", 1)
    return pe.load_hex((path[0] + "/" if len(path) == 2 else "") + name + ".hex")


def _tx(t):
    return (0x93A6 ^ (t * 0x1111), 0xA55A ^ (t * 0x3333))


# Register and mask of the bits to exercise. Keep buffer mode off, leave
# the injector disarmed and never enable a thread on uninitialised SRAM.
_GLOBAL = (
    (pe.PIN_MODES, 0xFFFF), (pe.SYNC_BYPASS, 0xFF), (pe.LOAD, 0xF3),
    (pe.CAP_CTRL, 0x1FFF), (pe.INJ_CTRL, 0xFF1F), (pe.INJ_TIME, 0xFFFF),
    (pe.BUF_CTRL, 0xC), (pe.BUF_PTR, 0x3FF), (pe.BUF_END, 0x3FF),
    (pe.SMP_CTRL, 0x1FF), (pe.SMP_TIME, 0x7FFF), (pe.SMP_PRE, 0xFFFF),
    (pe.SMP_SYNC, 0xFF),
)
_BANK = (
    (pe.START, 0xFF), (pe.OUT_CFG, 0xF7), (pe.SET_CFG, 0xF7),
    (pe.IN_BASE, 7), (pe.THRESHOLD, 0x1F), (pe.TIMEOUT_VECTOR, 0xFF),
    (pe.TIMEOUT, 0xFFFF), (pe.SIDESET, 0x37), (pe.CLKDIV, 0xFFFF),
    (pe.SHIFT, 0x3F), (pe.CRC_POLY, 0xFFFF), (pe.CRC_POLY + 1, 0xFFFF),
    (pe.CRC_INIT, 0xFFFF), (pe.CRC_INIT + 1, 0xFFFF),
)


def _registers(chip, saved):
    # Write all banks before reading any back, to catch a PAIR alias.
    regs = [(None, a, mask) for a, mask in _GLOBAL]
    regs += [(t, a, mask) for t in THREADS for a, mask in _BANK]

    def address(t, a):
        return a if t is None else a + chip.bank(t)

    for t, a, _ in regs:
        saved.append((t, a, chip.read(address(t, a))))
    for pattern in (0x5555, 0xAAAA):
        expected = []
        for i, (t, a, mask) in enumerate(regs):
            value = (pattern ^ (i * 0x101)) & mask
            if a == pe.PIN_MODES:
                value = pattern  # all push-pull, then all open-drain
            chip.write(address(t, a), value)
            expected.append((t, a, value))
        for t, a, value in expected:
            actual = chip.read(address(t, a))
            if a == pe.START and chip.read(pe.PAIR) != t // 2:
                return "PAIR did not select thread %d" % t
            if actual != value:
                bank = "global" if t is None else "thread %d" % t
                return "%s reg %02x got %04x expected %04x" % (bank, a, actual, value)
    return ""


def _buffer(chip, words):
    # The odd multiplier makes every address distinct modulo 2^16.
    def word(i):
        return ((i * 0x9E37) & 0xFFFF) ^ pattern

    error = ""
    for pattern in (0x5AA5, 0xA55A):
        chip.write(pe.BUF_PTR, 0)
        for i in range(words):
            chip.write(pe.BUF_DATA, word(i))
        chip.write(pe.BUF_PTR, 0)
        for i in range(words):
            got = chip.read(pe.BUF_DATA)
            if got != word(i) and not error:
                error = "word %d got %04x expected %04x" % (i, got, word(i))
    return error


def _pulse(chip, threads, cycles):
    # Capture the internal push-pull readback. No external levels or host
    # timestamps enter this measurement. Include 256-clock heartbeats.
    mask = sum(1 << t for t in threads)
    expected = [(0, 0)]
    levels = 0
    for end in sorted(set(cycles)):
        while end - expected[-1][0] > 256:
            expected.append((expected[-1][0] + 256, levels))
        for t, length in zip(threads, cycles):
            if length == end:
                levels |= 1 << t
        expected.append((end, levels))
    chip.capture_start(mask=mask, trig_pin=threads[0], trig_en=True, words=len(expected))
    chip.run(threads)
    ctrl = chip.read(pe.CTRL)
    for _ in range(10):
        if chip.read(pe.CAP_STATUS) & 2:
            break
    chip.stop()
    count = chip.read(pe.BUF_PTR)
    words = chip.capture_read(min(count, len(expected)))
    if ctrl != chip.ctrl(threads):
        return "CTRL got %02x expected %02x" % (ctrl, chip.ctrl(threads))
    if count != len(expected):
        return "capture timed out after %d of %d events" % (count, len(expected))
    got = [(c, p & mask) for c, p in pe.capture_expand(words)]
    if got != expected:
        return "capture %s expected %s" % (got, expected)
    return ""


def _threads(chip, threads):
    together = len(threads) > 1
    for t in threads:
        chip.configure(t, set_base=t, threshold=16, clkdiv=t + 2,
                       out_msb_first=together, in_msb_first=not together, auto=7)
        bank = chip.bank(t)
        for reg, value in ((pe.CRC_POLY, CRC_POLY), (pe.CRC_INIT, 0xFFFFFFFF)):
            chip.write(bank + reg, value & 0xFFFF)
            chip.write(bank + reg + 1, value >> 16)
        for value in _tx(t):
            chip.write(bank + pe.TX_FIFO, value)

    error = _pulse(chip, threads, [THREAD_TICKS * (t + 2) for t in threads])
    for t in threads:
        status = chip.status(t)
        got = tuple(chip.read(chip.bank(t) + pe.RX_FIFO)
                    for _ in range(min(status["rx_level"], pe.FIFO_DEPTH)))
        expected = SIGNATURES[int(together)][t]
        if status["tx_level"] or got != expected:
            error = "thread %d TX left %d RX %s expected %s" % (
                t, status["tx_level"], got, expected)
    return error


def _memory(chip, image):
    chip.load(image, threads=THREADS)
    for t in THREADS:
        chip.configure(t, set_base=t)
    return _pulse(chip, THREADS, [MEMORY_CYCLES] * 4)


def _pad(chip, pin):
    chip.write(pe.SET_CFG, 0x10 | pin)
    chip.write(pe.IN_BASE, pin)
    for inject in (False, True):
        if inject:
            chip.inject_arm(pin, edge=1, count=1, offset=128, length=5)
        else:
            chip.inject_disarm()
        chip.run()
        # The sample takes 144 clocks. Even the next SPI write needs
        # at least 192 clocks to stop the thread. The FIFO survives.
        chip.stop()
        count = chip.status()["rx_level"]
        if count != 1:
            return "expected one sample word, got %d" % count
        got = chip.read(pe.RX_FIFO)
        if not inject and got != 0xFFFF:
            return "not run: no pull-up"
        if inject:
            if chip.read(pe.INJ_STATUS) != 4:
                return "injector did not fire cleanly"
            # First sample at +126. Low at +128, seen two clocks later.
            if got != PAD_SAMPLE:
                return "sampled %04x expected %04x" % (got, PAD_SAMPLE)
    return ""


def run(chip):
    """Return (name, passed, detail) triples. Overwrites both kinds of SRAM."""
    return _run(chip, pe.BUF_WORDS)


def _run(chip, buffer_words):
    results = []

    def report(name, error):
        results.append((name, not error, error or "ok"))

    images = {}
    for name, length in (("thread", 18), ("memory", 256), ("pad", 22)):
        try:
            images[name] = _image(name)
        except (OSError, ValueError) as exc:
            return [("selftest", False, "not run: %s.hex: %s" % (name, exc))]
        if len(images[name]) != length:
            return [("selftest", False, "not run: wrong length for %s.hex" % name)]

    pair = chip.read(pe.PAIR)
    chip.pair = pair
    saved = []
    if chip.read(pe.CTRL) or chip.read(pe.BUF_CTRL) & 3 or chip.inject_status()["armed"]:
        return [("selftest", False, "not run: reset the chip first")]
    try:
        for t in THREADS:
            status = chip.status(t)
            if status["tx_level"] or status["rx_level"]:
                return [("selftest", False, "not run: reset to clear FIFOs")]
        report("registers", _registers(chip, saved))
        chip.write(pe.SMP_CTRL, 0)
        chip.write(pe.SYNC_BYPASS, 0)
        chip.write(pe.BUF_CTRL, 0)
        chip.inject_disarm()
        report("buffer", _buffer(chip, buffer_words))

        chip.write(pe.PIN_MODES, 0x55)
        chip.load(images["thread"], threads=THREADS)
        for t in THREADS:
            report("thread %d" % t, _threads(chip, (t,)))
        report("together", _threads(chip, THREADS))
        report("program", _memory(chip, images["memory"]))

        chip.write(pe.PIN_MODES, 0xAAAA)
        chip.load(images["pad"], threads=(0,))
        chip.configure(0, threshold=16, auto=2)
        for pin in range(8):
            report("pad %d" % pin, _pad(chip, pin))
    finally:
        chip.stop()
        chip.inject_disarm()
        chip.write(pe.BUF_CTRL, 0)
        for t, a, value in saved:
            chip.write(a if t is None else a + chip.bank(t), value)
        chip.bank(pair * 2)
    return results
