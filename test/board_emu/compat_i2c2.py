# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# The same for host/i2c2_protocols.py, run after compat_extra.py: it uses
# that file's _ready and compat_more.py's recorder. Expects the module's
# names in scope.

# SBUS: the bytes of a message, what is refused, and what the driver
# writes to send one through the packet buffer.
print("sbus message", SbusTx.message([992] * 16))
print("sbus message", SbusTx.message(list(range(0, 2048, 128)), ch17=True, failsafe=True))
print("sbus message", SbusTx.message([2047, 0] * 8, ch18=True, frame_lost=True))
for _bad in ([992] * 15, [992] * 15 + [2048], [-1] + [992] * 15):
    try:
        SbusTx.message(_bad)
    except ValueError as e:
        print("sbus error:", e)
for _clock, _baud in ((10_000_000, 3_000_000), (10_000_000, 300_000), (50_000_000, 100)):
    try:
        SbusTx(_ready(_Recorder()), _image, clock_hz=_clock, baud=_baud)
    except ValueError as e:
        print("sbus error:", e)
_chip = _ready(_Recorder())
SbusTx(_chip, _image, clock_hz=50_000_000)
_s = SbusTx(_chip, _image)
_chip.reads = {BUF_PTR: [3, 25]}  # the buffer part played, then all of it
_s.send([172, 992, 1811] * 5 + [1024], ch17=True)
_chip.reads = {BUF_PTR: [2]}
_s.send_bytes([0x55, 0xAA])
for _bad in ([], [0] * 1024):
    try:
        _s.send_bytes(_bad)
    except ValueError as e:
        print("sbus error:", e)
_show("sbus", _chip)

# SVI2: both ends and each alone, a command and its ACKs, the commands the
# regulator took, reports sent and read, the words of others, and what is
# refused.
_chip = _Recorder()
_popped = [0b010, 0x2C6E]
_chip.pop = lambda thread=0: _popped.pop(0)
_s = Svi2(_chip, _image, _image, _image, _image, clock_hz=40_000_000, svc_hz=1_000_000)
print("svi2 acks", _s.command(0x58, vdd1=False, vdd2=True, psi0_l=False, tfn=True))
_chip.words = [0xC2, 0xC4]
_popped += [0xA04E]
for _ in range(6):  # a word at every third look
    for _c in _s.commands():
        print("svi2 took", sorted(_c.items()))
_chip.words = [0x8000, 0x6B02, 0xEFEF]
_popped += [0xA, 0x0]
print("svi2 reports", [_s.reports() for _ in range(9)])
_s.report(False, 0x140, 0x80)
_s.report(True, 0x158, 0x2A)
_s.report_voltages(0x17F, 0x0F0)
_s.votf_complete()
_show("svi2", _chip)
_chip = _Recorder()
Svi2(_chip, cpu_image=_image)
Svi2(_chip, vr_image=_image, vr_svt_image=_image, clock_hz=10_000_000, svc_hz=100_000)
_show("svi2 alone", _chip)
print("svi2 words", Svi2.words(0x40), Svi2.words(0xFF, True, True, False, False, True, 7, 0),
      Svi2.report_words(0xFFFFF), [Svi2.microvolts(v) for v in (0, 0x40, 0xF7, 0xF8)])
for _bad in [lambda: Svi2.words(256), lambda: Svi2.words(0, load_line=8),
             lambda: Svi2.words(0, offset=4), lambda: Svi2.words(0, vdd1=False),
             lambda: Svi2.report_words(0x80000), lambda: Svi2.report_words(1 << 20),
             lambda: Svi2.microvolts(-1), lambda: Svi2(_chip),
             lambda: Svi2(_chip, cpu_svt_image=_image, vr_image=_image),
             lambda: Svi2(_chip, cpu_image=_image, vr_svt_image=_image),
             lambda: Svi2(_chip, vr_image=_image).command(0x40),
             lambda: Svi2(_chip, cpu_image=_image).commands(),
             lambda: Svi2(_chip, cpu_image=_image).reports(),
             lambda: Svi2(_chip, vr_image=_image).votf_complete(),
             lambda: Svi2(_chip, vr_image=_image, vr_svt_image=_image).report(False, 512, 0),
             lambda: Svi2(_chip, vr_image=_image, vr_svt_image=_image).report_voltages(0, 512),
             lambda: Svi2(_chip, _image, clock_hz=10_000_000, svc_hz=1)]:
    try:
        _bad()
    except ValueError as e:
        print("svi2 error:", e)
