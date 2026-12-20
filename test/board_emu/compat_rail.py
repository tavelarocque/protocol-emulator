# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# The same for host/rail_protocols.py, run after compat_extra.py: it uses
# compat_more.py's recorder. Expects the module's names in scope.

# KNX TP1: a switch telegram and its acknowledgement as the chip reports
# it (0x2CC), one with a parity error, none at all, and what is refused.
_chip = _Recorder(line=0x2CC)
_k = KnxTp1(_chip, _image)
KnxTp1(_chip, _image, clock_hz=1_000_000, ack_timeout_us=3000)
_t = KnxTp1.group_write(KnxTp1.individual(1, 1, 1), KnxTp1.group(1, 2, 3), 1)
print("knx telegram", _t, KnxTp1.words(_t), knx_checksum(_t))
print("knx ack", _k.send(_t), KnxTp1(_Recorder(line=0x3CC), _image).send(_t),
      KnxTp1(_Recorder(line=0), _image).send(_t))
for _bad in [lambda: KnxTp1.group_write(0x1101, 0x0A03, 64), lambda: KnxTp1.words([1] * 6),
             lambda: KnxTp1(_chip, _image, clock_hz=12_500_000)]:
    try:
        _bad()
    except ValueError as e:
        print("knx error:", e)
_show("knx", _chip)

# MVB: a process data request and its answer through the packet buffer,
# the words of a long slave frame, and what is refused.
_chip = _Recorder()
_m = Mvb(_chip, _image)
Mvb(_chip, _image, clock_hz=72_000_000)
_m.send([Mvb.master(0x123, 4), Mvb.slave([0xCAFE, 0x0042])])
print("mvb words", Mvb.words(Mvb.master(0xFFF, 32)), Mvb.words(Mvb.slave(list(range(16)))))
for _bad in [lambda: Mvb.master(0x123, 3), lambda: Mvb.slave([1, 2, 3]), lambda: Mvb(_chip, _image, clock_hz=50_000_000)]:
    try:
        _bad()
    except ValueError as e:
        print("mvb error:", e)
_show("mvb", _chip)

# LTC: three frames with user bits, the words of one, and what is refused.
_chip = _Recorder()
_l = Ltc(_chip, _image)
Ltc(_chip, _image, clock_hz=400_000)
_l.send([((23, 59, 59, 22), (1, 2, 3, 4, 10, 11, 12, 13)), (23, 59, 59, 23)])
print("ltc words", Ltc.words(12, 34, 56, 24, user=(15,) * 8, colour=True))
for _bad in [lambda: Ltc.words(24, 0, 0, 0), lambda: Ltc.words(0, 0, 0, 25), lambda: Ltc(_chip, _image, clock_hz=1_000_000)]:
    try:
        _bad()
    except ValueError as e:
        print("ltc error:", e)
_show("ltc", _chip)

# DCC: an idle packet, three commands, and what is refused.
_chip = _Recorder()
_d = Dcc(_chip, _image)
Dcc(_chip, _image, clock_hz=1_000_000)
_d.idle()
_d.send([Dcc.speed28(3, 28), Dcc.functions(3, f0=True, f1=True), Dcc.speed128(1234, 100)])
print("dcc words", Dcc.words(Dcc.speed28(127, 1, forward=False)), Dcc.speed28(3, 0), Dcc.speed128(10239, 126))
for _bad in [lambda: Dcc.speed28(0, 5), lambda: Dcc.speed28(3, 29), lambda: Dcc.speed128(127, 1),
             lambda: Dcc.words([1]), lambda: Dcc(_chip, _image, clock_hz=12_500_000)]:
    try:
        _bad()
    except ValueError as e:
        print("dcc error:", e)
_show("dcc", _chip)

# OpenTherm: both ends, a read, a write and a missing answer as the
# master's host sees them, a request as the slave's does, the words, and
# what is refused.
class _OtRecorder(_Recorder):
    def status(self, thread=0):
        self.log.append(("status", thread))
        return {"rx_level": len(self.words)}

    def pop(self, thread=0):
        self.log.append(("pop", thread))
        return self.words.pop(0)


_chip = _OtRecorder(words=[0x4019, 0x2D80, 0x5001, 0x3700, 0xFFFF, 0xFFFF, 0x0019, 0x0000])
_o = OpenTherm(_chip, _image)
OpenTherm(_chip, _image, master=False, clock_hz=40_000_000)
print("opentherm read", _o.read(25), _o.write(1, OpenTherm.f88(55)), _o.read(3))
print("opentherm request", _o.waiting(slave=True), _o.receive(slave=True), _o.waiting(slave=True))
_o.send(OpenTherm.READ_ACK, 25, OpenTherm.f88(45.5), slave=True)
print("opentherm words", OpenTherm.words(OpenTherm.UNKNOWN_DATAID, 255, 0xFFFF), OpenTherm.f88(-1.5),
      OpenTherm.from_f88(0xFE80), OpenTherm.frame(0x7FFF, 1))
for _bad in [lambda: OpenTherm.words(8, 0, 0), lambda: OpenTherm.words(0, 256, 0), lambda: OpenTherm.f88(128),
             lambda: OpenTherm(_chip, _image, clock_hz=12_345_678), lambda: OpenTherm(_chip, _image, False, False)]:
    try:
        _bad()
    except ValueError as e:
        print("opentherm error:", e)
_show("opentherm", _chip)

# RailCom: all four threads at 40 MHz, an answer, a POM read, the words
# of an address and an answer, a cutout as the detector gives it, codes
# read back, and what is refused.
class _FourThreads(_Recorder):
    """The detector's words come from thread 3."""

    def pop(self, thread=0):
        self.log.append(("pop", thread))
        return self.line


_chip = _FourThreads(line=0xACA3)
_r = RailCom(_chip, _image, _image, _image, _image, address=1234)
RailCom(_chip, None, _image, None, None, address=3, clock_hz=4_000_000)
_r.answer(RailCom.datagram(0, 145))
_r.send([RailCom.pom_read(3, 8), RailCom.pom_read(1234, 1000)])
print("railcom words", RailCom.decoder_word(3), RailCom.decoder_word(1234), RailCom.address_words(3),
      RailCom.address_words(1234), RailCom.answer_words([RailCom.NAK]))
print("railcom cutout", _r.cutout(), RailCom.datagrams([0xA3, 0xAC, 0x0F, 0xA9, 0xB4, 0x3C, 0x00, 0x12]),
      [RailCom.decode(c) for c in (0xF0, 0x3C, 0x47, 0x00)])
for _bad in [lambda: RailCom.code(64), lambda: RailCom.datagram(16, 0), lambda: RailCom.answer_words([]),
             lambda: RailCom.pom_read(3, 1025), lambda: RailCom(_chip, _image, None, None, None, clock_hz=10_000_000),
             lambda: RailCom(_chip, None, None, None, None), lambda: RailCom.decoder_word(10240)]:
    try:
        _bad()
    except ValueError as e:
        print("railcom error:", e)
_show("railcom", _chip)
