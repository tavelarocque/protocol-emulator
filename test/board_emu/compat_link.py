# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# The same for host/link_protocols.py, run after compat_extra.py: it uses
# compat_more.py's recorder. Expects the module's names in scope.

# Compact JTAG: online, a reset, an IDCODE read, an IR scan, the words of a
# scan, and what is refused.
_chip = _Recorder(words=[0x3D, 0xE8, 0xA0, 0x15, 0x05])
_j = CJtagController(_chip, _image)
CJtagController(_chip, _image, tck_hz=385_000)
_j.activate()
_j.reset()
print("cjtag idcode", hex(_j.shift_dr(0, 32)), "ir", _j.shift_ir(0b1111, 4))
print("cjtag words", CJtagController.words([1, 0, 0, 1, 1, 0, 0, 0, 1], [0, 1, 1, 0, 1, 0, 1, 0, 1]))
for _bad in [([], []), ([1, 0], [1])]:
    try:
        CJtagController.words(*_bad)
    except ValueError as e:
        print("cjtag error:", e)
_show("cjtag", _chip)

# PJON over PJDL: packets with and without a sender, the CRC8, and a packet
# too long for it.
_chip = _Recorder(line=0xCC)
_p = PjonPjdl(_chip, _image)
PjonPjdl(_chip, _image, mode=1, clock_hz=12_000_000)
print("pjdl sent", hex(_p.send(42, [0x68], sender=1)), hex(_p.send(0, [1, 2, 3])))
print("pjdl words", PjonPjdl.words(7, [0xFF] * 9, sender=255), pjon_crc8([42, 2, 7]),
      pjon_crc8([42, 2, 7, 0x2F, 1, 0x68]))
for _bad in [(1, [0] * 10, 2), (1, [256])]:
    try:
        PjonPjdl.words(*_bad)
    except ValueError as e:
        print("pjdl error:", e)
_show("pjdl", _chip)

# SIPI over LFAST: a write, a read and an ID request through the packet
# buffer, and what is refused.
_chip = _Recorder()
_l = LfastSipi(_chip, _image)
LfastSipi(_chip, _image, clock_hz=10_000_000, bit_rate=2_000_000)
_l.send([LfastSipi.write_frame(0x40001000, 0xDEADBEEF, tag=1, channel=1),
         LfastSipi.read_frame(0x40001000, tag=2, channel=1), LfastSipi.id_frame(tag=3)])
print("lfast words", LfastSipi.words([LfastSipi.header(0b10111, 5, 7)] + [0] * 16))
try:
    LfastSipi.words([0, 0])
except ValueError as e:
    print("lfast error:", e)
try:
    LfastSipi(_chip, _image, clock_hz=12_000_000)
except ValueError as e:
    print("lfast error:", e)
_show("lfast", _chip)

# ADB: the host's words, a reply of two bytes, none at all, the keyboard's
# words and the lights it took, and what is refused.
class _AdbRecorder(_Recorder):
    def __init__(self, replies, **kw):
        _Recorder.__init__(self, **kw)
        self.replies = list(replies)

    def pop(self):
        return self.replies.pop(0)


_chip = _AdbRecorder([0x04, 0x22, 0xFFED, 0xFFFF, 0x01, 0x02, 0x03, 0xFFE4], words=[0xFFFD, 0xFFFB])
_a = Adb(_chip, _image, _image)
Adb(_chip, host_image=_image, clock_hz=1_000_000)
Adb(_chip, keyboard_image=_image, clock_hz=40_000_000)
print("adb talk", _a.talk(2), _a.talk(3, 0))
try:
    _a.talk(4, 1)  # three bytes, and an end word that does not fit them
except AdbError as e:
    print("adb error:", e)
_a.listen(2, 2, [0xFF, 0xFD])
_a.flush(2)
_a.keys(0x04, 0x22)
_a.keys(0x38)
print("adb lights", _a.lights(), _a.lights(), _a.lights(), _a.lights(), _a.lights())
print("adb words", Adb.words(Adb.command(15, "listen", 3), [1, 2, 3, 4, 5, 6, 7, 8]),
      Adb.command(0, "reset"), Adb.command(2, "talk", 3))
for _bad in [lambda: Adb.command(16, "talk"), lambda: Adb.command(2, "talk", 4), lambda: Adb.command(2, "poll"),
             lambda: Adb.words(0x2A, [1]), lambda: Adb.words(0x2C, [1, 2]), lambda: Adb(_chip),
             lambda: Adb(_chip, _image, clock_hz=1_100_000)]:
    try:
        _bad()
    except ValueError as e:
        print("adb error:", e)
_show("adb", _chip)

# HDQ: a read answered and one not, a 16-bit read whose high byte changed
# between its reads, writes, the gauge's driver replying and storing, and
# what is refused.
class _HdqRecorder(_Recorder):
    def __init__(self, host, gauge, **kw):
        _Recorder.__init__(self, **kw)
        self.rx = {0: list(host), 1: list(gauge)}

    def status(self, thread=0):
        return {"pc": 0, "tx_level": 0}

    def push(self, value, thread=0):
        self.log.append(("push", thread, value))

    def try_pop(self, thread=0):
        return self.rx[thread].pop(0) if self.rx[thread] else None


_regs = [0] * 128
_regs[0x0B] = 0x55
_chip = _HdqRecorder([0x55, 0xFFFF, 0x0F, 0x68, 0x10, 0x00], [0x0B, 0x7E, 0x2C82, 0x09])
_h = Hdq(_chip, _image, _image, registers=_regs)
Hdq(_chip, host_image=_image, clock_hz=1_000_000)
Hdq(_chip, gauge_image=_image, clock_hz=40_000_000)
print("hdq read", _h.read(0x0B), _h.read(0x0C), hex(_h.read_word(0x08)))
_h.write(0x02, 0x2C)
_h.serve()
print("hdq gauge", _h.writes, _h.registers[2], Hdq.command(0x7F), hex(Hdq.command(0x03, 0x01)))
for _bad in [lambda: Hdq.command(0x80), lambda: Hdq.command(1, 256), lambda: Hdq(_chip),
             lambda: Hdq(_chip, _image, clock_hz=1_100_000), lambda: Hdq(_chip, _image, registers=[0] * 127),
             lambda: Hdq(_chip, gauge_image=_image).read(0)]:
    try:
        _bad()
    except ValueError as e:
        print("hdq error:", e)
_show("hdq", _chip)

# RVSWD: both ends, a write, a read answered and one not, replies loaded
# from the registers and given, what the debug module took and saw, each
# end alone, the words, and what is refused.
class _RvswdRecorder(_Recorder):
    """With any thread's registers, status and FIFOs."""

    def __init__(self, rx, **kw):
        _Recorder.__init__(self, **kw)
        self.rx = {t: list(words) for t, words in rx.items()}

    def bank(self, thread):
        return pe.BANK * (thread % 2)

    def run(self, threads=(0,), chain=False):
        self.log.append(("run", list(threads), chain))

    def status(self, thread=0):
        return {"pc": 0, "tx_level": 0}

    def push(self, value, thread=0):
        self.log.append(("push", thread, value))

    def pop(self, thread=0):
        return self.rx[thread].pop(0)

    def try_pop(self, thread=0):
        return self.rx[thread].pop(0) if self.rx.get(thread) else None


_chip = _RvswdRecorder({1: [0x004C, 0x0382, 0, 0xFFFF, 0xFFFF, 1],
                        2: [0x0042, 0x8000, 0x0001, 0x0044, 0x01FD, 0x0012, 0x0000, 0xCAFE]})
_r = Rvswd(_chip, _image, _image, _image, _image, registers={0x11: 0x004C0382},
           clock_hz=40_000_000)
_r.write(0x10, 0x80000001)
_r.load(0x11)
print("rvswd read", hex(_r.read(0x11)), _r.read(0x7F))
_r.load(0x04, 0xF00D)
_r.serve()
print("rvswd module", _r.writes, _r.reads, sorted(_r.registers.items()))
_show("rvswd", _chip)
_chip = _RvswdRecorder({})
Rvswd(_chip, probe_image=_image)
Rvswd(_chip, dm_image=_image, dm_reply_image=_image, clock_hz=10_000_000, swclk_hz=400_000)
_show("rvswd alone", _chip)
print("rvswd words", Rvswd.words(0x7F), Rvswd.words(0x04, 0xDEADBEEF), Rvswd.words(0, 0))
for _bad in [lambda: Rvswd.words(0x80), lambda: Rvswd.words(0, 1 << 32), lambda: Rvswd(_chip),
             lambda: Rvswd(_chip, probe_rx_image=_image, dm_image=_image),
             lambda: Rvswd(_chip, _image, dm_reply_image=_image),
             lambda: Rvswd(_chip, _image, registers={0x80: 0}),
             lambda: Rvswd(_chip, dm_image=_image).write(0x10, 1),
             lambda: Rvswd(_chip, _image).read(0x11),
             lambda: Rvswd(_chip, _image, _image, _image).load(0x04),
             lambda: Rvswd(_chip, dm_image=_image, dm_reply_image=_image).load(0x80),
             lambda: Rvswd(_chip, dm_image=_image, dm_reply_image=_image).load(0, -1),
             lambda: Rvswd(_chip, _image, clock_hz=10_000_000, swclk_hz=1)]:
    try:
        _bad()
    except ValueError as e:
        print("rvswd error:", e)

# SWire: a write and a read with both ends here, the slave loaded from the
# memory its driver keeps, a byte not answered, the frames the slave saw
# made into transactions (a lone END, a dropped frame, a stray byte), the
# divider for another clock, and what is refused.
_chip = _HdqRecorder([0xDE, 0xFFFF], [0x1FF, 0x15A, 0x84, 0x00, 0x01, 0x00, 0xAD, 0x01, 0x1FF,
                                      0x15A, 0x84, 0x00, 0x00, 0x80, 0x1FF, 0x200, 0x15A, 0x84, 0x200, 0x33])
_s = Swire(_chip, _image, _image, memory={0x840000: 0xDE})
_s.write(0x840001, [0xAD, 0x01])
print("swire read", _s.read(0x840000, 2))
_s.serve()
print("swire slave", _s.transactions, sorted(_s.memory.items()))
_s2 = Swire(_chip, master_image=_image, addr_bytes=2, clock_hz=10_000_000)
print("swire 2", _s2.header(0x0602), _s2.header(0x7E, 5, read=True), _s2.bit_rate)
_s3 = Swire(_chip, slave_image=_image, bit_rate=2_000_000)
_s3.load([0x55, 0x02])
for _bad in [lambda: Swire(_chip), lambda: Swire(_chip, _image, addr_bytes=4),
             lambda: _s2.header(0x10000), lambda: _s.header(0, 128), lambda: _s.write(0, [256]),
             lambda: _s.read(0, 0), lambda: _s3.write(0, [1]), lambda: _s2.load([1])]:
    try:
        _bad()
    except ValueError as e:
        print("swire error:", e)
_show("swire", _chip)
