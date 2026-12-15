# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# The same for host/coded_protocols.py, run after compat_extra.py: it uses
# compat_more.py's recorder and compat_extra.py's _ready. Expects the
# module's names in scope.

# RC-6: two frames, the second with another mode.
_chip = _Recorder()
_r = Rc6(_chip, _image)
_r.send(0x04, 0x0C, toggle=1)
_r.send(0xFF, 0x00, mode=6)
Rc6(_chip, _image, carrier_hz=38_000, clock_hz=12_000_000)
_show("rc6", _chip)

# EM4100: a tag twice over, then once.
_chip = _ready(_Recorder())
_t = Em4100Tag(_chip, _image)
_t.send(0x06, 0x001259E3, repeats=2)
_t.send(0xFF, 0xFFFFFFFF)
_t.flush()
_show("em4100", _chip)

# Qi: two packets.
_chip = _ready(_Recorder())
_q = QiTx(_chip, _image)
_q.send(0x01, [0x80])
_q.send(0x28, [0x12, 0x34])
_q.flush()
_show("qi", _chip)

# Morse: words, a letter's word, and what is refused.
_chip = _ready(_Recorder())
_k = MorseKey(_chip, _image, unit_ms=0.5)
_k.send("sos pe 73")
_k.flush()
print("morse words", MorseKey.words("paris 0"))
for _bad in (0.0001, 70):
    try:
        MorseKey(_chip, _image, unit_ms=_bad)
    except ValueError as e:
        print("morse error:", e)
_show("morse", _chip)

# FDX-B: the tag and the reader on one chip, a telegram twice and another,
# the reader's words read back (two telegrams, a cut one, a mark with too
# few bytes), each end alone, a telegram's words, and what is refused.


class _FdxbRecorder(_Recorder):
    """With what Fdxb uses beyond the others: any thread's registers,
    CHAIN, and thread 2's status and FIFO."""

    def bank(self, thread):
        return pe.BANK * (thread % 2)

    def run(self, threads=(0,), chain=False):
        self.log.append(("run", list(threads), chain))

    def status(self, thread=0):
        return {"pc": 1, "tx_level": 0}

    def push(self, value, thread=0):
        self.log.append(("push", thread, value))


_chip = _FdxbRecorder()
_f = Fdxb(_chip, _image)
_f.send(250, 269_500_001_234, repeats=2)
_f.send(985, 1, data_block=True, reserved=0x2A5, trailer=0x123456)
_f.flush()
_cat = Fdxb.words(250, 269_500_001_234)
_chip.reads = {pe.BUF_PTR: [35],
               pe.BUF_DATA: _cat + [0xFFFF] + _cat[:5] + [0xFFFE] + _cat[:4] + [0xFFFF]
               + Fdxb.words(985, 1, data_block=True, reserved=0x2A5, trailer=0x123456) + [0xFFFF]}
print("fdxb took", _f.received(), _f.bad)
_show("fdxb", _chip)
_chip = _FdxbRecorder()
Fdxb(_chip, _image, reader=False, clock_hz=10_000_000)
Fdxb(_chip, _image, tag=False, clock_hz=12_000_000)
_show("fdxb alone", _chip)
print("fdxb words", Fdxb.words(826, 98_100_000_123),
      Fdxb.words(1023, (1 << 38) - 1, animal=False, data_block=True, reserved=0x3FFF, trailer=0xFFFFFF))
print("fdxb decode", Fdxb.decode(Fdxb.words(1023, (1 << 38) - 1, animal=False, reserved=0x1234, trailer=7)))
for _bad in [lambda: Fdxb.words(1024, 0), lambda: Fdxb.words(0, 1 << 38), lambda: Fdxb.words(0, 0, reserved=1 << 14),
             lambda: Fdxb.words(0, 0, trailer=-1), lambda: Fdxb(_chip, _image, clock_hz=1_000_000),
             lambda: Fdxb(_chip, _image, tag=False, reader=False),
             lambda: Fdxb(_chip, _image, tag=False).send(1, 1), lambda: Fdxb(_chip, _image, reader=False).received()]:
    try:
        _bad()
    except ValueError as e:
        print("fdxb error:", e)
