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

# KeeLoq: the four threads set up with a key, three code words, the cipher
# against the published test vector both ways, a key by normal learning, a
# code word's words, and what is refused.
_chip = _FdxbRecorder()
_kl = KeeLoq(_chip, _image, _image, _image, _image, 0x5CEC6701B79FD949)
_kl.send(0x5A1C2E5, 0b0010, 5)
_kl.send(0x5A1C2E5, 0b0010, 6, rpt=True)
_kl.send(0x0000001, 0b1111, 0xFFFF, disc=0x3FF, ovr=3, vlow=True)
_kl.flush()
KeeLoq(_chip, _image, _image, _image, _image, (1 << 64) - 1, clock_hz=10_000_000, te_us=200)
_show("keeloq", _chip)
print("keeloq vector", hex(KeeLoq.encrypt(0xF741E2DB, 0x5CEC6701B79FD949)),
      hex(KeeLoq.decrypt(0xE44F4CDF, 0x5CEC6701B79FD949)))
print("keeloq normal key", hex(KeeLoq.normal_key(0x5A1C2E5, 0x0123456789ABCDEF)))
print("keeloq words", KeeLoq.words(0xFFFFFFF, 0b1001, 0x1234, vlow=True, rpt=True),
      hex(KeeLoq.plaintext(0b0101, 0xBEEF, 0x2A5, ovr=1)))
for _bad in [lambda: KeeLoq.words(1 << 28, 0, 0), lambda: KeeLoq.plaintext(16, 0, 0),
             lambda: KeeLoq.plaintext(0, 0x10000, 0), lambda: KeeLoq.plaintext(0, 0, 1024),
             lambda: KeeLoq(_chip, _image, _image, _image, _image, 1 << 64),
             lambda: KeeLoq(_chip, _image, _image, _image, _image, 0, clock_hz=1_000, te_us=400)]:
    try:
        _bad()
    except ValueError as e:
        print("keeloq error:", e)

# ADAT: two frames pushed in two calls (the nibbles short of a word kept),
# a play, the rates, and what is refused.
_chip = _Recorder()
_chip.run = lambda threads=(0,), chain=False: _chip.log.append(("run", list(threads), chain))
_x = AdatTx(_chip, _image, _image)
AdatTx(_chip, _image, _image, rate=6_250)
AdatTx(_chip, _image, _image, rate=1_000, clock_hz=10_240_000)
_x.send([(1, [0, 0x7FFFFF, 0x800000, -1, 0x123456, 0xABCDEF, 1, 0x555555])])
_x.send([(0xA, [0x111111 * (i + 1) for i in range(8)])])
print("adat left", _x.left, AdatTx.nibbles(15, [-0x800000] * 8)[:8], len(AdatTx.words([(0, [0] * 8)] * 4)))
_x.play([(3, [i << 16 for i in range(8)])] * 2)
for _bad in [lambda: AdatTx.nibbles(16, [0] * 8), lambda: AdatTx.nibbles(0, [0] * 7),
             lambda: AdatTx.nibbles(0, [0x1000000] + [0] * 7), lambda: _x.play([(0, [0] * 8)] * 84),
             lambda: AdatTx(_chip, _image, _image, rate=48_000)]:
    try:
        _bad()
    except ValueError as e:
        print("adat error:", e)
_show("adat", _chip)
