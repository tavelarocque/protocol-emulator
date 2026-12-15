# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# The same for host/auto_protocols.py, run after compat_extra.py: it uses
# compat_more.py's recorder and compat_extra.py's _ready. Expects the
# module's names in scope.

# SENT: frames, other lengths and ticks, and what is refused.
_chip = _ready(_Recorder())
_s = SentTx(_chip, _image)
SentTx(_chip, _image, nibbles=3, tick_us=90, clock_hz=50_000_000)
_s.send(0x5, [0x0, 0xF, 0x8, 0x7, 0x1, 0xE])
_s.send(0xA, [3, 12, 5, 10, 6, 9])
print("sent words", SentTx(_chip, _image, nibbles=1).words(0xF, [0xF]),
      SentTx(_chip, _image, nibbles=4).words(1, [2, 3, 4, 5]))
for _bad in [(16, [0] * 6), (0, [0] * 5), (0, [0, 0, 16, 0, 0, 0]), (0, [-1, 0, 0, 0, 0, 0])]:
    try:
        _s.words(*_bad)
    except ValueError as e:
        print("sent error:", _bad, e)
for _bad in [{"nibbles": 0}, {"nibbles": 7}, {"tick_us": 2}, {"tick_us": 91},
             {"clock_hz": 12_345_678}]:
    try:
        SentTx(_chip, _image, **_bad)
    except ValueError as e:
        print("sent error:", sorted(_bad.items()), e)
_show("sent", _chip)

# J1850 VPW: a frame, the words of others, and what is refused.
_chip = _ready(_Recorder(line=0))
_v = J1850Vpw(_chip, _image)
J1850Vpw(_chip, _image, clock_hz=50_000_000)
_v.send([0x68, 0x6A, 0xF1, 0x03])
print("j1850 words", J1850Vpw.words([0x48, 0x6B, 0x10, 0x43, 0x01]), J1850Vpw.words([0xFF] * 11))
for _bad in [[], [0] * 12, [256], [-1]]:
    try:
        J1850Vpw.words(_bad)
    except ValueError as e:
        print("j1850 error:", _bad, e)
try:
    J1850Vpw(_chip, _image, clock_hz=12_500_000)
except ValueError as e:
    print("j1850 error:", e)
_show("j1850", _chip)

# IEBus: the master and a unit together and each alone, a frame sent, the
# frames the unit took, other frames' words, and what is refused.
_chip = _ready(_Recorder(line=6))
_b = IeBus(_chip, _image, _image, unit=0x123)
print("iebus sent", _b.send(0x0A5, 0x123, IeBus.WRITE_DATA, [0x12, 0x34, 0xAB]))
_chip.reads = {pe.BUF_PTR: [12], pe.BUF_DATA: [0x10A5, 0xF, 3, 0x12, 0x34, 0xAB, 0x17FF, 0xE, 2, 0x1001, 0xB, 1]}
print("iebus took", _b.received())
_show("iebus", _chip)
_chip = _ready(_Recorder())
IeBus(_chip, master_image=_image, clock_hz=40_000_000)
IeBus(_chip, slave_image=_image, unit=0xFFF, clock_hz=1_000_000)
_show("iebus alone", _chip)
print("iebus words", IeBus.words(0xFFF, 0, IeBus.WRITE_COMMAND_LOCK, [0xFF], broadcast=True),
      IeBus.words(1, 2, IeBus.WRITE_DATA_LOCK, [0, 1, 2, 3]))
for _bad in [lambda: IeBus.words(0x1000, 0, 0xF, [1]), lambda: IeBus.words(0, 0, 0x7, [1]),
             lambda: IeBus.words(0, 0, 0xF, []), lambda: IeBus.words(0, 0, 0xF, [0] * 129),
             lambda: IeBus.words(0, 0, 0xF, [256]), lambda: IeBus(_chip),
             lambda: IeBus(_chip, slave_image=_image), lambda: IeBus(_chip, _image, clock_hz=12_500_000),
             lambda: IeBus(_chip, slave_image=_image, unit=5).send(1, 5, 0xF, [1]),
             lambda: IeBus(_chip, _image).received()]:
    try:
        _bad()
    except ValueError as e:
        print("iebus error:", e)
