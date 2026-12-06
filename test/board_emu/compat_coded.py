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
