#!/usr/bin/env bash
# Fetches the sigrok protocol decoders that the packaged sigrok-cli 0.7.2
# does not ship, each at a fixed commit, into test/extra_decoders/. The tests
# that use them (sigrok.Trace.decode with extra=True) run sigrok-cli with
# SIGROKDECODE_DIR pointing there; every other test uses the packaged ones.
# Nothing here is part of the chip, and nothing is copied into this
# repository: the decoders keep their own licences (GPL-3.0 for sigrok's,
# the DShot and I3C decoders and gb16001's BiSS-C; MIT for the SENT decoder
# and loopj's Joybus).
#
#   libsigrokdecode  sigrok's own decoder source, newer than the 0.5.3
#                    package: AD5626, AD79x0, ADXL345, LTC242x, LTC26x7,
#                    MCP230xx, nRF905, ST25R39xx, Sony SIRC, SAE J1850 VPW,
#                    XY2-100, SDQ, caliper, cJTAG, PJDL, PJON, SLE44xx ...
#   sent-decoder     SAE J2716 SENT, by enp6s0
#   dshot            DShot, by hyp0dermik-code
#   i3c              MIPI I3C, by xyphro
#   sigrok pull requests not merged: #28 MIL-STD-1553 (Michel Pollet),
#                    #82 SpaceWire (Theo Hussey), #88 TPM TIS over SPI
#                    (Tobias Peter), #136 SMPTE linear timecode (Simon Wood)
#   iso7816          ISO 7816-3 smart cards, by svenso and by arthursimas1
#   arinc429         ARINC 429, by Aleksandr-Kai and by FrancescoTalotta
#   spi_tpm          TPM over SPI, by ghecko
#   knx              KNX TP1, by mwalle and by the selfbus project
#   mvb              IEC 61375 Multifunction Vehicle Bus, by yeckel
#   DSView           DreamSourceLab's decoders that sigrok does not have:
#                    FrSky PXX1, AMICCOM A7105, UFCS (T/TAF 083-2021)
#   pr129            DCC, the model railway track signal (pull request 129)
#   dcc_littleyoda   DCC, by littleyoda
#   pr120            OpenTherm, boiler and thermostat (pull request 120)
#   adb              Apple Desktop Bus, by Jun Wako (tmk); its repository has
#                    no licence file, so it is fetched here and never copied
#   joybus           N64 and GameCube Joybus, by loopj (MIT)
#   gcdec            GameCube controllers, by kipcode66
#   pr106            IEBus, the car audio bus (pull request 106, Maciej Grela)
#   fdxb             FDX-B (ISO 11784/11785) animal tags, by swdee; its
#                    repository has no licence file (the source says
#                    GPL-3.0 or later), so it is fetched here and never copied
#   mfm              FM and MFM floppy and hard disk data, by David Wiens;
#                    the repository (MajenkoProjects) has no licence file, the
#                    decoder's header says GPL-2.0 or later; fetched, never copied
#   timsens_biss_c   BiSS-C position encoders, single slave, by gb16001
#   hdq              TI's HDQ (battery fuel gauges), by JJTech and Nicolas
#                    Alvarez (nicolas17), a GitHub gist (GPL-2.0-or-later)
#   svi2             SVI2, the serial VID interface 2.0, by himko9 (GPL-3.0)
#   rvswd            WCH RVSWD, the CH32V debug wires, by Rafael Silva
#                    (perigoso): its repository's licence is BSD-3-Clause, its
#                    pd.py says GPL-2.0 or later; fetched, never copied
#   pr116            KeeLoq code words of the HCS300 and HCS301 (pull request
#                    116, Andrea Orazi; GPL-2.0 or later)
#   keeloq_rogan     KeeLoq code words, RoganDawes's keeloq-pd; no licence
#                    file, the decoder's header says GPL-2.0 or later and its
#                    cipher's WTFPL; fetched, never copied
#   pr68             ADAT, the Alesis lightpipe bit stream (pull request 68,
#                    Hans Baier; GPL-2.0-or-later)
#   swire            Telink SWire, by Stefan Hacker (hacst); the repository
#                    has no licence file, the decoder's header says
#                    GPL-2.0 or later; fetched, never copied
#   tm1637           the TM1637 LED driver, by Libor Gabaj (mrkalePythonApp;
#                    GPL-2.0 or later); it stacks on his tmc, the two-wire
#                    bus, whose repository has no licence file (the source
#                    says GPL-2.0 or later); both need three helpers from his
#                    srdhelper, likewise; all fetched here, never copied
#   pr65             Onkyo RI, the 3.5 mm link between Onkyo audio components,
#                    by Janusz Kostorz (pull request 65, closed unmerged;
#                    GPL-2.0-or-later)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/extra_decoders"
SRC="$HERE/extra_decoders.src"

fetch() {  # fetch NAME URL COMMIT
    local dir="$SRC/$1"
    if [ "$(git -C "$dir" rev-parse HEAD 2>/dev/null || true)" != "$3" ]; then
        rm -rf "$dir"
        git init -q "$dir"
        git -C "$dir" fetch -q --depth 1 "$2" "$3"
        git -C "$dir" checkout -q FETCH_HEAD
    fi
    [ "$(git -C "$dir" rev-parse HEAD)" = "$3" ]
}

mkdir -p "$SRC"
fetch libsigrokdecode https://github.com/sigrokproject/libsigrokdecode 71f451443029322d57376214c330b518efd84f88
fetch sent https://github.com/enp6s0/sent-decoder 620dd1fa794dce75e35781e350bea18e2424ca17
fetch dshot https://github.com/hyp0dermik-code/sigrok-decoder-dshot 7145f2aa1db97c84d49417507a69e40c491ca574
fetch i3c https://github.com/xyphro/Sigrok-I3C-decoder 0b43721ec0e52f79bdacb6453bbd6dec28907679
L=https://github.com/sigrokproject/libsigrokdecode
fetch pr28 "$L" 535d50a9efe8fad94c13971e2937ff720c8badba
fetch pr82 "$L" 04d7ea2c1f8a16b35461376c7b1eaa2d2719b202
fetch pr88 "$L" 032306cc35ec31130b1e4ec1946e64de2fb73ff1
fetch pr136 "$L" 176102a0c7d4ca1e4d91c101153e06a34b92b57c
fetch iso_svenso https://github.com/svenso/sigrok_iso7816 e364a79b4d58a40905e4dfce2f445ada00a72ec8
fetch iso_arthur https://github.com/arthursimas1/sigrok_iso7816 32ab9c32371f61c9b292c77a7508d5ba690ac8d1
fetch a429_kai https://github.com/Aleksandr-Kai/DSView_ARINC429_Decoder d19f65c0d98eb4f6c09008a3b1efa312553e5109
fetch a429_ft https://github.com/FrancescoTalotta/ARINC-429 9aee7981c4b84d5bd44facd49e69422464463b45
fetch tpm_ghecko https://github.com/ghecko/libsigrokdecoder_spi-tpm 663bd8b9474318fcf8fd99a7f2db40f92ba543b6
fetch knx_mwalle https://github.com/mwalle/libsigrokdecode-knx-tp1 fa752b0f3c164848ef3d843772995e51a4e57726
fetch knx_selfbus https://github.com/selfbus/development-tools 49240e349ce0aa313442ce3c1ecec65188837b18
fetch mvb https://github.com/yeckel/sigrok_mvb_decoder 5b7119c3117065ab4d47f8c5a16f9099fa34767d
fetch dsview https://github.com/DreamSourceLab/DSView 2e9e2c8e726df4ef5687d39b83d4f797cc44b574
fetch pr129 "$L" f3bf32a4a845b73f68ebe25a2d6aa92dd556061e
fetch dcc_littleyoda https://github.com/littleyoda/sigrok-DCC-Protocoll 7b2b00f1e3fa8e813033cbfdea34777a6da8a54b
fetch pr120 "$L" b5545f17e6863f8de3f685d8609d2e8c5f4ad579
fetch pr106 "$L" 07610d2864e9b2e7260a1c54df47e8303d5f9731
fetch adb https://github.com/tmk/decoder-adb 25c6bfa2b9cae4886873c21786848f6da24b9e90
fetch joybus https://github.com/loopj/sigrok-joybus-decoder ab0549afd8f38e286a60b4311437d2c7334aab3c
fetch gcdec https://github.com/kipcode66/gcdecoder af239a056e7d43c0b665c7d428294127534e0eb5
fetch fdxb https://github.com/swdee/fdx-b-decoder 536b2f0eb3795074ccc8a30ec372b04112e36962
fetch mfm https://github.com/MajenkoProjects/sigrok-mfm 4b4c4e6f9ba9c9f2d3f6aae21b520ff3137348c8
fetch biss_gb16001 https://github.com/gb16001/pulseview-biss-c bdb4ef30208e7637f8c791a2eacbc2b93e845aa6
fetch hdq https://gist.github.com/16e7b51ae861cce6000aa5904826168d.git c8ead52192a9820347ea60ee7df3acd82563907f
fetch svi2 https://github.com/himko9/libsigrokdecode 8a4af177cca205365c23e1da7e8b0418255e1f48
fetch rvswd https://github.com/perigoso/sigrok-rvswd 5d2e1d5ba1e10e70fdef293bdcf3b7d6c976f8af
fetch pr116 "$L" 8c5fccf584b7d54bbc00620adcacb538b89dd91a
fetch keeloq_rogan https://github.com/RoganDawes/keeloq-pd 4820daeda672a0008a5dd6daca9a1a853dedd94f
fetch pr68 "$L" 43e71773c441b6c9c920145075b9dbf243503d4c
fetch swire https://github.com/hacst/swire 0a2a0cc9df16b49960173747d098099e51e5dab4
fetch tm1637 https://github.com/mrkalePythonApp/tm1637 47c085324abea805ab626f2f4f45eea449d3bfd3
fetch tmc https://github.com/mrkalePythonApp/tmc 937b1e515f143d7d12a9e2b6c0972e3c04dcea85
fetch srdhelper https://github.com/mrkalePythonApp/srdhelper 0a9c743c455f325fead02277e6a46e294dbc7c51
fetch pr65 "$L" d16a1490fb90e1f2be86d8d8b70a13fdb470a61c

rm -rf "$OUT"
mkdir -p "$OUT"
cp -r "$SRC/libsigrokdecode/decoders/." "$OUT/"
# sigrok-cli loads a decoder by importing the folder named as the id it is
# given, so a folder must have its decoder's id for its name.
mkdir "$OUT/sae_j2716_sent" "$OUT/dshot"
cp "$SRC/sent/__init__.py" "$SRC/sent/pd.py" "$SRC/sent/crc4.py" "$OUT/sae_j2716_sent/"
cp "$SRC/dshot/__init__.py" "$SRC/dshot/pd.py" "$OUT/dshot/"
cp -r "$SRC/i3c/i3c" "$OUT/i3c"
for d in mil-std-1553:pr28 spacewire:pr82 tpm_tis_spi:pr88 tpm_fifo_tis:pr88 ltc:pr136 dcc:pr129 opentherm:pr120 iebus:pr106; do
    cp -r "$SRC/${d#*:}/decoders/${d%%:*}" "$OUT/${d%%:*}"
done
copy_py() {  # copy_py ID FROM_DIR: the decoder's Python files only
    mkdir -p "$OUT/$1"
    cp "$2"/*.py "$OUT/$1/"
    rm -f "$OUT/$1"/test_*.py
}
copy_py iso7816 "$SRC/iso_svenso"
copy_py arthur_iso7816 "$SRC/iso_arthur"
copy_py arinc429 "$SRC/a429_kai"
# This one ships without the package file every decoder folder needs.
[ -e "$OUT/arinc429/__init__.py" ] || echo "from .pd import Decoder" > "$OUT/arinc429/__init__.py"
# The second ARINC 429 decoder's id differs only in case: on a filesystem
# that ignores case the two folders would be one, so it is left out there.
[ -e "$OUT/ARINC429" ] || copy_py ARINC429 "$SRC/a429_ft/sigrok"
copy_py spi_tpm "$SRC/tpm_ghecko"
copy_py spi_tpm_sniff "$SRC/tpm_ghecko/spi_tpm_sniff"
copy_py knx-tp1 "$SRC/knx_mwalle"
copy_py knx "$SRC/knx_selfbus/sigrok/decoders/knx"
copy_py mvb "$SRC/mvb/mvb"
copy_py pxx1 "$SRC/dsview/libsigrokdecode4DSL/decoders/pxx1"
copy_py a7105 "$SRC/dsview/libsigrokdecode4DSL/decoders/a7105"
copy_py ufcs "$SRC/dsview/libsigrokdecode4DSL/decoders/ufcs"
# Both DCC decoders call themselves dcc; the second gets a folder and an id
# of its own so that both load. Nothing else in it is changed.
copy_py dcc_littleyoda "$SRC/dcc_littleyoda/dcc"
sed -i.orig "s/^    id          = 'dcc'$/    id          = 'dcc_littleyoda'/" "$OUT/dcc_littleyoda/pd.py"
rm -f "$OUT/dcc_littleyoda/pd.py.orig"
grep -q "id          = 'dcc_littleyoda'" "$OUT/dcc_littleyoda/pd.py"
copy_py adb "$SRC/adb"
copy_py joybus "$SRC/joybus/joybus"
copy_py gamecube "$SRC/gcdec/gamecube"
copy_py fdx-b "$SRC/fdxb"
copy_py mfm "$SRC/mfm/mfm"
copy_py timsens_biss_c "$SRC/biss_gb16001/decoders/timsens_biss_c"
copy_py hdq "$SRC/hdq"
copy_py svi2 "$SRC/svi2/decoders/svi2"
copy_py rvswd "$SRC/rvswd"
# Pull request 116's KeeLoq decoder is in a folder named keeloq but calls
# itself keyloq, so it goes in a folder of that name; RoganDawes's calls
# itself keeloq. Nothing in either is changed.
copy_py keyloq "$SRC/pr116/decoders/keeloq"
grep -q "id = 'keyloq'" "$OUT/keyloq/pd.py"
copy_py keeloq "$SRC/keeloq_rogan"
grep -q "id = 'keeloq'" "$OUT/keeloq/pd.py"
copy_py adat "$SRC/pr68/decoders/adat"
copy_py swire "$SRC/swire/swire"
copy_py tmc "$SRC/tmc"
copy_py tm1637 "$SRC/tm1637"
# Both import create_annots, compose_annot and format_data from their
# author's common.srdhelper, which sigrok's lacks. His module goes in beside
# sigrok's, and sigrok's package takes those three from it; sigrok's own
# helpers are untouched.
cp "$SRC/srdhelper/mod.py" "$OUT/common/srdhelper/mrkale.py"
echo "from .mrkale import create_annots, compose_annot, format_data" >> "$OUT/common/srdhelper/__init__.py"
copy_py onkyo_ri "$SRC/pr65/decoders/onkyo_ri"

# sigrok's IRMP decoder (ir_irmp) hands every sample to IRMP, a C library in
# the same libsigrokdecode source, which the 0.5.3 package neither builds nor
# installs. It is built here from that source, at the commit above, the way
# libsigrokdecode's Makefile.am builds it, against the Python that
# sigrok-cli runs its decoders in; decode(..., extra=True) finds it in $OUT.
# Without a C compiler, glib's headers or that Python's headers, it is left
# out and the IRMP checks skip (or fail, where REQUIRE_SIGROK is set).
irmp="$SRC/libsigrokdecode/irmp"
py=$(ldd "$(command -v sigrok-cli 2>/dev/null || echo /nonexistent)" 2>/dev/null \
     | grep -o 'libpython3\.[0-9]*' | head -n 1 | sed 's/^lib//' || true)
if [ -n "$py" ] && [ -f "/usr/include/$py/Python.h" ] && command -v cc >/dev/null \
   && pkg-config --exists glib-2.0 2>/dev/null; then
    cc -shared -fPIC -O2 -o "$OUT/libirmp.so" "$irmp/irmp-main-sharedlib.c" \
       -I"/usr/include/$py" $(pkg-config --cflags --libs glib-2.0)
    echo "libirmp.so built for $py"
else
    echo "libirmp.so not built: needs sigrok-cli, a C compiler, glib's and Python's headers"
fi
echo "extra decoders in $OUT"
