# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
#
# The same for host/misc_protocols.py, run after compat_extra.py: it uses
# compat_more.py's recorder. Expects the module's names in scope.


def _answers(chip, words):
    """pop returns [words] in order, then 0xFFFF."""
    words = list(words)
    chip.pop = lambda thread=0: words.pop(0) if words else 0xFFFF
    return chip


# Sony SIRC: a frame of each length, sent twice, and what is refused.
_chip = _Recorder()
_s = SircTx(_chip, _image)
SircTx(_chip, _image, clock_hz=12_000_000)
_s.send(0x15, 0x01)
_s.send(0x2A, 0xA5, bits=15, repeat=2)
_s.send(0x1A, 0x1A, bits=20, extended=0xE2)
print("sirc", SircTx.words(0x7F, 0x1F), SircTx.words(0, 0xFF, bits=15),
      SircTx.words(0x7F, 0x1F, bits=20, extended=0xFF))
for _bad in [(0x80, 0, 12, 0), (0, 0x20, 12, 0), (0, 0, 16, 0), (0, 0, 20, 0x100), (0, 0, 12, 1)]:
    try:
        SircTx.words(*_bad)
    except ValueError as e:
        print("sirc error:", _bad, e)
_show("sirc", _chip)

# SLE 4442: a reset, a read of the last eight bytes, the protection and
# security memories; a missing card; what is refused.
_chip = _answers(_Recorder(), [0xA2, 0x13, 0x10, 0x91] + list(range(0xE0, 0xE8))
                 + [0x00, 0xFF, 0xFF, 0xFF, 0x07, 0x00, 0x00, 0x00])
_r = Sle4442(_chip, _image)
Sle4442(_chip, _image, clock_hz=12_000_000)
print("sle4442", list(_r.reset()), list(_r.read_main(0xF8)), list(_r.read_protection()),
      list(_r.read_security()))
try:
    _r.reset()
except Sle4442Error as e:
    print("sle4442 error:", e)
for _bad in [lambda: Sle4442(_Recorder(), _image, clock_hz=12_100_000), lambda: _r.read_main(256),
             lambda: Sle4442.words(512), lambda: Sle4442.words(4, reset=True, command=(0x30, 0, 0))]:
    try:
        _bad()
    except ValueError as e:
        print("sle4442 error:", e)
print("sle4442 words", Sle4442.words(4, reset=True), Sle4442.words(8, command=(0x30, 0xF8, 0)),
      Sle4442.words(3))
_show("sle4442", _chip)

# The BQ2022A on the 1-Wire engine: its ROM, the end of its memory with
# both CRCs, and a CRC that is wrong.
_rom = [0x09, 0x5A, 0x3C, 0x81, 0x00, 0x24, 0x7E]
_rom.append(pe.onewire_crc8(_rom))
_data = [0x41, 0x5E]
_cmd = [0xF0, 0x7E, 0x00]
_chip = _answers(_Recorder(), [0, 0] + _rom + [0, 0, 0, 0, 0, pe.onewire_crc8(_cmd)] + _data
                 + [pe.onewire_crc8(_data), 0, 0, 0, 0, 0, 0x55])
_b = Bq2022a(pe.OneWire(_chip, _image))
print("bq2022a", list(_b.read_rom()), list(_b.read_memory(0x7E)))
try:
    _b.read_memory(0x7E)
except pe.OneWireError as e:
    print("bq2022a error:", e)
try:
    _b.read_memory(128)
except ValueError as e:
    print("bq2022a error:", e)
_show("bq2022a", _chip)

# Joybus: both ends set up, a state given, an identify, a poll, a poll the
# controller did not answer, the words, and what is refused.
_chip = _answers(_Recorder(), [0x0900, 0x0300, 0, 0x0180, 0xC080, 0x8080, 0x0000, 0,
                               0, 0, 0, 0, 1])
_j = Joybus(_chip, _image, _image)
Joybus(_chip, _image, _image, clock_hz=8_000_000)
_j.give(Joybus.state(0x0180, stick=(0xC0, 0x80)))
print("joybus", _j.identify(), _j.poll(), _j.poll(rumble=True))
print("joybus words", Joybus.words([0x40, 0x03, 0x01], 8), Joybus.words([0x00], 3),
      Joybus.words([0x41], 10), Joybus.state(triggers=(0x40, 0xFF)))
for _bad in [lambda: Joybus.words([], 3), lambda: Joybus.words([0, 0, 0, 0, 0], 3),
             lambda: Joybus.words([0x00], 17), lambda: Joybus.words([0x100], 3),
             lambda: Joybus.state(stick=(0x100, 0)), lambda: _j.give([0] * 7),
             lambda: Joybus(_chip, _image, _image, clock_hz=10_000_000)]:
    try:
        _bad()
    except ValueError as e:
        print("joybus error:", e)
_show("joybus", _chip)

# Kaseikyo and Denon/Sharp: a frame each, held for two, and what is refused.
_chip = _Recorder()
_k = KaseikyoTx(_chip, _image)
KaseikyoTx(_chip, _image, clock_hz=40_000_000, carrier_hz=36_700)
_k.send(KaseikyoTx.PANASONIC, 8, 0x00, 0x3D, repeat=2)
print("kaseikyo", KaseikyoTx.words(KaseikyoTx.DENON, 1, 0xFF, 0x80), KaseikyoTx.words(0xFFFF, 15, 255, 255))
for _bad in [(0x10000, 0, 0, 0), (0, 16, 0, 0), (0, 0, 256, 0), (0, 0, 0, -1)]:
    try:
        KaseikyoTx.words(*_bad)
    except ValueError as e:
        print("kaseikyo error:", _bad, e)
_show("kaseikyo", _chip)
_chip = _Recorder()
_d = DenonTx(_chip, _image)
DenonTx(_chip, _image, clock_hz=40_000_000)
_d.send(2, 0xE1)
_d.send(1, 0x11, DenonTx.SHARP, repeat=2)
print("denon", DenonTx.words(31, 255, 1), DenonTx.words(0, 0))
for _bad in [(32, 0, 0), (0, 256, 0), (0, 0, 2)]:
    try:
        DenonTx.words(*_bad)
    except ValueError as e:
        print("denon error:", _bad, e)
_show("denon", _chip)

# LEGO Power Functions IR: set up at two clocks, commands that flip the
# toggle bit, a Combo PWM command, the words, and what is refused.
_chip = _Recorder()
_l = LegoPfTx(_chip, _image)
LegoPfTx(_chip, _image, clock_hz=1_000_000)
_l.send(2, 0b101, 0b0101)
_l.send(2, 0b101, 0b0101)
_l.combo_pwm(4, 0b0000, 0b1111, address=1)
print("lego_pf", LegoPfTx.word(1, 5, 5), LegoPfTx.word(0xF, 0xF, 0xF), _l.toggle)
for _bad in [lambda: LegoPfTx.word(16, 0, 0), lambda: _l.send(0, 1, 0), lambda: _l.send(5, 1, 0),
             lambda: _l.send(1, 8, 0), lambda: _l.send(1, 1, 0, address=2),
             lambda: _l.combo_pwm(1, 0, 0, address=3)]:
    try:
        _bad()
    except ValueError as e:
        print("lego_pf error:", e)
_show("lego_pf", _chip)

# RC-MM: a frame of each length, one sent twice, and what is refused.
_chip = _Recorder()
_m = RcMmTx(_chip, _image)
RcMmTx(_chip, _image, clock_hz=40_000_000)
_m.send(0x9A5)
_m.send(0x0E0123, bits=24, repeat=2)
_m.send(0x8E0A1234, bits=32)
print("rc_mm", RcMmTx.words(0xFFF), RcMmTx.words(0, bits=24), RcMmTx.words(0xFFFFFFFF, bits=32))
for _bad in [(0, 16), (0x1000, 12), (1 << 24, 24), (-1, 32)]:
    try:
        RcMmTx.words(*_bad)
    except ValueError as e:
        print("rc_mm error:", _bad, e)
_show("rc_mm", _chip)

# MFM: both threads set up at 500 and 250 kbit/s, a field and a sector
# pushed, a sector played from the buffer, and what is refused.
_chip = _Recorder()
_chip.run = lambda threads=(0,), chain=False: _chip.log.append(("run", list(threads), chain))
_f = MfmWriter(_chip, _image, _image)
MfmWriter(_chip, _image, _image, data_rate=250_000, clock_hz=8_000_000)
_f.send(MfmWriter.gap(2) + MfmWriter.field(0xFB, [0x01, 0xA1]))
_f.play(MfmWriter.sector(79, 1, 18, list(range(128))))
print("mfm words", MfmWriter.field(MfmWriter.ID_MARK, [0, 0, 1, 2]), MfmWriter.gap(3, 0),
      len(MfmWriter.sector(0, 0, 1, [0xE5] * 512, gap=80, gap3=84)))
for _bad in [lambda: MfmWriter(_chip, _image, _image, clock_hz=10_000_000),
             lambda: MfmWriter(_chip, _image, _image, data_rate=300_000),
             lambda: MfmWriter.sector(0, 0, 1, [0] * 100), lambda: MfmWriter.field(0xFB, [256]),
             lambda: _f.play([0] * 1025)]:
    try:
        _bad()
    except ValueError as e:
        print("mfm error:", e)
_show("mfm", _chip)

# Onkyo RI: both ends, the sender alone at 40 MHz, codes sent, codes
# received as the host sees them, and what is refused.
class _RiRecorder(_Recorder):
    def run(self, threads=(0,)):
        self.log.append(("run", list(threads)))

    def pop(self, thread=0):
        self.log.append(("pop", thread))
        return self.words.pop(0)


_chip = _RiRecorder(words=[0xF02F, 0x0002, 0x0F1B, 0x0020])
_o = OnkyoRi(_chip, _image, _image)
_t = OnkyoRi(_chip, _image, clock_hz=40_000_000)
_o.send(0x02F, 0x002, 0xFFF)
print("onkyo_ri", _o.receive(), [_o.received() for _ in range(4)], OnkyoRi.words(0xABC))
for _bad in [lambda: OnkyoRi.words(0x1000), lambda: OnkyoRi.words(-1),
             lambda: OnkyoRi(_chip, _image, clock_hz=12_345_678), lambda: OnkyoRi(_chip),
             lambda: _t.receive(), lambda: OnkyoRi(_chip, None, _image).send(1)]:
    try:
        _bad()
    except ValueError as e:
        print("onkyo_ri error:", e)
_show("onkyo_ri", _chip)
