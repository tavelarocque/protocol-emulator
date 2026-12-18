# Untested on hardware: no chip exists yet. Checked in simulation only.
# SPDX-License-Identifier: Apache-2.0
"""Compare the SPI requests made by each demo on two interpreters."""


class _Port:
    def __init__(self):
        self.regs = {}
        self.log = []

    def transfer(self, word):
        self.log.append(word)
        reg = (word >> 16) & 127
        if word >> 23:
            self.regs[reg] = word & 65535
            if reg == pe.INJ_CTRL and word & 32:
                self.regs[pe.INJ_STATUS] = 4
            if reg == pe.BUF_DATA:
                self.regs[pe.BUF_PTR] += 1
            return 0
        if reg == pe.STATUS:
            return 0x390  # waiting for a UART byte, one RX word for SPI
        if reg == pe.STATUS + pe.BANK:
            return 0x90
        if reg == pe.RX_FIFO + pe.BANK:
            return 1  # no ACK
        if reg == pe.RX_FIFO:
            return 255
        if reg == pe.BUF_PTR:
            return self.regs[pe.BUF_END]
        return self.regs.get(reg, 0)

    def transfer_many(self, words):
        return [self.transfer(w) for w in words]


def load_hex(path):
    print(path)
    return [0xABCD, 0x1234]


# A short image must reach the real self-test and fail before touching SRAM.
__file__ = "selftest.py"
assert self_test(pe.Chip(_Port())) == "FAIL"
_results = []
for _step_fn in (link, uart, sbus, can, midi, ws, spi, four):
    _port = _Port()
    _results.append(_step_fn(pe.Chip(_port)))
    print(_port.log)
summary(_results)
assert _results == ["PASS"] + ["LOOK"] * 7
