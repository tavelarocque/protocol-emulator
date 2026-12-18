#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Run all 60 passing blind census firmware hand-ins (Round 1, Round 2 Parts A
and B, and Round 3 Parts A and B) and the 3 programs of the census pilot on the actual
Hardcaml RTL (or post-layout gate netlist) through the chip's SPI slave port
and packet buffer, and compare both pin events (cycle-for-cycle) and RX words
against the reference model
(docs/playground.html JS bundle via node).

Usage:
  python3 flex/run_on_chip.py [--gates] [--all] [--check-model] [PROTOCOL ...]

By default runs all 60 passing blind-census hand-ins and the 3 pilot programs. Pass --check-model to
validate assembly, reference model execution, and RX quiescence locally
without invoking iverilog/cocotb.
"""

import argparse
import json
import os
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEST_DIR = os.path.join(ROOT, "test")


def _aud_stim():
    # P0 AUDCK (period 50 cycles), P1 nAUDSYNC, P2..P5 AUDATA0..3.
    nibbles = [
        (1, 0x3), (1, 0x3), (1, 0x3), (1, 0x3),
        (1, 0x9), (0, 0xA), (0, 0x5),
        (1, 0x3), (1, 0x8), (0, 0x7),
        (1, 0x3), (1, 0x3),
    ]
    stim = [(0, (1 << 1) | (0x3 << 2))]
    for idx, (sync, nib) in enumerate(nibbles):
        base = (sync << 1) | (nib << 2)
        t_rise = 50 + 50 * idx
        stim.append((t_rise - 15, base))
        stim.append((t_rise, base | 1))
        stim.append((t_rise + 25, base))
    return stim


def _dcf77_stim():
    # clkdiv=100 (1 tick = 100 cycles = 1 ms), timeout=1350 ticks (135,000 cycles).
    # Initial pulse, >1350 ms minute gap, then 100 ms (->2), 200 ms (->1), 100 ms (->0).
    return [
        (0, 0x00),
        (5_000, 0x01), (15_000, 0x00),
        (175_000, 0x01), (185_000, 0x00),
        (220_000, 0x01), (240_000, 0x00),
        (270_000, 0x01), (280_000, 0x00),
    ]


def _i2c_target_stim():
    # P0=SDA, P1=SCL: START, 0x53 write (0xA6), ACK clock, 0x5A, ACK clock, STOP.
    t = 100
    stim = [(0, 0xFF)]

    def bit(val):
        nonlocal t
        stim.append((t, 0xFC | (val & 1)))
        t += 40
        stim.append((t, 0xFE | (val & 1)))
        t += 40
        stim.append((t, 0xFC | (val & 1)))
        t += 20

    stim.append((t, 0xFE))
    t += 40
    stim.append((t, 0xFC))
    t += 40
    for byte in (0xA6, 0x5A):
        for k in range(7, -1, -1):
            bit((byte >> k) & 1)
        bit(1)
    stim.append((t, 0xFC))
    t += 40
    stim.append((t, 0xFE))
    t += 40
    stim.append((t, 0xFF))
    return stim


# All 60 passing blind-census hand-ins (18 Round 1 + 8 Round 2 Part A + 19 Round 2 Part B
# + 5 Round 3 Part A + 10 Round 3 Part B, the last added after CASES below)
# and the 3 pilot programs.
# Each entry is (round_dir, tx_words, stimulus_events, cycles), and for some a
# fifth field, the program's name when it is not the key.
CASES = {
    # --- Round 1 (flex/census/<name>/full/, 18 protocols) ---
    "ac97": (
        "flex/census/ac97/full",
        [0x0102, 0x0808, 0x1234, 0xEDCB],
        [(0, 0x00)] + [(200 + 4 * k + o, v) for k in range(320) for o, v in ((0, 1), (2, 0))],
        1_800,
    ),
    "aud": (
        "flex/census/aud/full",
        [],
        _aud_stim(),
        1_200,
    ),
    "avr_pdi": (
        "flex/census/avr_pdi/full",
        [0x0180, 0x00C1, 0x0059, 0x8000],
        [(9805, 0xFD), (9905, 0xFF), (9955, 0xFD), (10255, 0xFF)],
        13_500,
    ),
    "dcf77": (
        "flex/census/dcf77/full",
        [],
        _dcf77_stim(),
        300_000,
    ),
    "dsi": (
        "flex/census/dsi/full",
        [0x00A5],
        [],
        250_000,
    ),
    "em4305": (
        "flex/census/em4305/full",
        [0x0001, 0xA55A],
        [],
        40_000,
    ),
    "flexray": (
        "flex/census/flexray/full",
        [0x0001, 0x0002, 0x0002, 0x1234, 0x5678],
        [],
        30_000,
    ),
    "iec": (
        "flex/census/iec/full",
        [0x0704, 0x0048, 0x0149],
        [],
        40_000,
    ),
    "lpc": (
        "flex/census/lpc/full",
        [0x0000, 0x0080],
        [(350, 0xF0), (370, 0xFA), (390, 0xF5), (410, 0xFF)],
        2_000,
    ),
    "maple_bus": (
        "flex/census/maple_bus/full",
        [0x0001, 0x0000, 0x0020, 0x0001],
        [],
        35_000,
    ),
    "ook": (
        "flex/census/ook/full",
        [0x0002, 0x5A, 0xA5],
        [],
        25_000,
    ),
    "rc_encode": (
        "flex/census/rc_encode/full",
        [0x05A5],
        [],
        40_000,
    ),
    "sda2506": (
        "flex/census/sda2506/full",
        [0x1201, 0x923C, 0x1200],
        [],
        25_000,
    ),
    "sdcard_sd": (
        "flex/census/sdcard_sd/full",
        [0x0000, 0x0000, 0x0000],
        [],
        8_000,
    ),
    "seven_segment": (
        "flex/census/seven_segment/full",
        [0x0102, 0x0304],
        [],
        15_000,
    ),
    "swim": (
        "flex/census/swim/full",
        [0x0000],
        [],
        30_000,
    ),
    "t55xx": (
        "flex/census/t55xx/full",
        [0x0001, 0x1234, 0x5678],
        [],
        40_000,
    ),
    "usb_power_delivery": (
        "flex/census/usb_power_delivery/full",
        [0x0004, 0x11A1, 0x912C, 0x0001],
        [],
        15_000,
    ),
    # --- Pilot (flex/pilot/<name>/full/, 3 protocols, not part of the census count) ---
    "st7735": (
        "flex/pilot/st7735/full",
        [0x12A, 0x000, 0x000, 0x000, 0x27F, 0x12B, 0x000, 0x000, 0x000, 0x29F,
         0x12C, 0x0F8, 0x000, 0x007, 0x0E0, 0x000, 0x21F],
        [],
        6_000,
    ),
    "miller": (
        "flex/pilot/miller/full",
        [0x048, 0x169],
        [],
        41_800,
    ),
    "spdif": (
        "flex/pilot/spdif/full",
        [0x3456, 0x0012, 0xCDEF, 0x00AB, 0x0001, 0x0080, 0xFFFE, 0x007F],
        [],
        14_096,
    ),
    # --- Round 2 Part A (flex/census2/<name>/handin/, 8 protocols) ---
    "c2": (
        "flex/census2/c2/handin",
        [0x1055, 0x2000],
        [],
        8_000,
    ),
    "can_fd": (
        "flex/census2/can_fd/handin",
        [0x0123, 0x0002, 0xA55A],
        [],
        35_000,
    ),
    "eth_an": (
        "flex/census2/eth_an/handin",
        [0x01E1],
        [],
        60_000,
    ),
    "fsi": (
        "flex/census2/fsi/handin",
        [0x0004, 0x0000, 0x0800],
        [],
        5_000,
    ),
    "mipi_dsi": (
        "flex/census2/mipi_dsi/handin",
        [0x0005, 0x0029, 0x0000],
        [],
        30_000,
    ),
    "mipi_rffe": (
        "flex/census2/mipi_rffe/handin",
        [0x0111, 0x0005, 0x00A5],
        [],
        5_000,
    ),
    "qspi": (
        "flex/census2/qspi/handin",
        [0x0004, 0x00EB, 0x0012, 0x0034, 0x0056],
        [],
        10_000,
    ),
    "st7789": (
        "flex/census2/st7789/handin",
        [0x002A, 0x0100, 0x0100, 0x0100, 0x01EF],
        [],
        10_000,
    ),
    # --- Round 2 Part B (flex/census2/partB/<name>/handin/, 19 protocols) ---
    "arinc429": (
        "flex/census2/partB/arinc429/handin",
        [0x1283, 0x6001],
        [],
        6_000,
    ),
    "caliper": (
        "flex/census2/partB/caliper/handin",
        [0x09EC, 0x0001],
        [],
        20_000,
    ),
    "can": (
        "flex/census2/partB/can/handin",
        [0x0002, 0x0123, 0xA55A],
        [],
        20_000,
    ),
    "cec": (
        "flex/census2/partB/cec/handin",
        [0x0001, 0x000F],
        [],
        450_000,
    ),
    "dht": (
        "flex/census2/partB/dht/handin",
        [0x0001],
        [],
        35_000,
    ),
    "dmx512": (
        "flex/census2/partB/dmx512/handin",
        [0x0000, 0x0001, 0x01C3],
        [],
        60_000,
    ),
    "dshot": (
        "flex/census2/partB/dshot/handin",
        [0x05DC, 0x800A],
        [],
        10_000,
    ),
    "i2c_ctrl": (
        "flex/census2/partB/i2c_ctrl/handin",
        [0x0150, 0x00A5],
        [],
        15_000,
    ),
    "i2c_target": (
        "flex/census2/partB/i2c_target/handin",
        [0x00A5],
        _i2c_target_stim(),
        3_000,
    ),
    "jtag": (
        "flex/census2/partB/jtag/handin",
        [0x1000, 0x2004, 0x0005, 0x4002],
        [(0, 0xF7), (400, 0xFF), (600, 0xF7)],
        3_000,
    ),
    "lfast": (
        "flex/census2/partB/lfast/handin",
        [0x0000, 0x1234, 0x5678],
        [],
        15_000,
    ),
    "ltc": (
        "flex/census2/partB/ltc/handin",
        [0x4512, 0x051E, 0x0123, 0xA37C],
        [],
        55_000,
    ),
    "pjon": (
        "flex/census2/partB/pjon/handin",
        [0x0223, 0x0007, 0x00A5, 0x003C],
        [],
        30_000,
    ),
    "sbus": (
        "flex/census2/partB/sbus/handin",
        [0x00AC, 0x03E0, 0x0713, 0x03E8] + [0x0400] * 12 + [0x0009],
        [],
        120_000,
    ),
    "sent": (
        "flex/census2/partB/sent/handin",
        [0x6123, 0x0ABC],
        [],
        35_000,
    ),
    "spacewire": (
        "flex/census2/partB/spacewire/handin",
        [0x0012, 0x0134, 0x0256],
        [],
        5_000,
    ),
    "tlc5620": (
        "flex/census2/partB/tlc5620/handin",
        [0x03A5, 0x0C3C],
        [],
        5_000,
    ),
    "wiegand": (
        "flex/census2/partB/wiegand/handin",
        [0x0001, 0x007A, 0x3039],
        [],
        120_000,
    ),
    "xy2_100": (
        "flex/census2/partB/xy2_100/handin",
        [0x2A3C, 0xC0DE, 0x8000, 0x7FFF],
        [],
        5_000,
    ),
    # --- Round 3 Part A (flex/census3/A/<name>/handin/, 5 protocols): each task
    # sheet's example, its words, stimulus and cycles as its hidden test makes them ---
    "cjtag": (
        "flex/census3/A/cjtag/handin",
        [0x2004, 0x000E, 0x1020, 0x0000, 0x0000],
        [
            (0, 0xFF), (4462, 0xFD), (4503, 0xFF), (4612, 0xFD), (4653, 0xFF), (4762, 0xFD),
            (4803, 0xFF), (6262, 0xFD), (6303, 0xFF), (6862, 0xFD), (6903, 0xFF), (7012, 0xFD),
            (7053, 0xFF), (7162, 0xFD), (7203, 0xFF), (7462, 0xFD), (7503, 0xFF), (7612, 0xFD),
            (7653, 0xFF), (7762, 0xFD), (7803, 0xFF), (7912, 0xFD), (7953, 0xFF), (8062, 0xFD),
            (8103, 0xFF), (8212, 0xFD), (8253, 0xFF), (8362, 0xFD), (8403, 0xFF), (8512, 0xFD),
            (8553, 0xFF), (8662, 0xFD), (8703, 0xFF), (8812, 0xFD), (8853, 0xFF), (9112, 0xFD),
            (9153, 0xFF), (9712, 0xFD), (9753, 0xFF), (10012, 0xFD), (10053, 0xFF), (10162, 0xFD),
            (10203, 0xFF), (10462, 0xFD), (10503, 0xFF),
        ],
        11_950,
    ),
    "j1850_vpw": (
        "flex/census3/A/j1850_vpw/handin",
        [0x0048, 0x006B, 0x0010, 0x0041, 0x0100],
        [],
        88_080,
    ),
    "sirc": (
        "flex/census3/A/sirc/handin",
        [0x000C, 0x0013, 0x0004],
        [],
        500_000,
    ),
    "sle4442": (
        "flex/census3/A/sle4442/handin",
        [0x0100, 0x0230, 0x00FC],
        [
            (0, 0xFF), (2270, 0xFB), (2645, 0xFF), (2895, 0xFB), (3645, 0xFF), (3895, 0xFB),
            (4145, 0xFF), (4895, 0xFB), (5395, 0xFF), (5645, 0xFB), (7395, 0xFF), (7645, 0xFB),
            (8395, 0xFF), (8645, 0xFB), (9395, 0xFF), (9645, 0xFB), (10145, 0xFF), (17145, 0xFB),
            (17395, 0xFF), (17645, 0xFB), (17895, 0xFF), (18395, 0xFB), (18645, 0xFF), (18895, 0xFB),
            (19145, 0xFF), (20145, 0xFB), (21145, 0xFF), (21645, 0xFB), (22645, 0xFF), (23395, 0xFB),
            (24895, 0xFF),
        ],
        26_750,
    ),
    "sdq": (
        "flex/census3/A/sdq/handin",
        [0x0100, 0x027C],
        [
            (0, 0xFF), (7300, 0xFE), (8800, 0xFF), (18845, 0xFE), (19340, 0xFF), (19605, 0xFE),
            (20100, 0xFF), (21125, 0xFE), (21620, 0xFF), (21885, 0xFE), (22380, 0xFF), (22645, 0xFE),
            (23140, 0xFF), (23405, 0xFE), (23900, 0xFF), (25685, 0xFE), (26180, 0xFF), (28725, 0xFE),
            (29220, 0xFF), (29485, 0xFE), (29980, 0xFF), (30245, 0xFE), (30740, 0xFF), (31005, 0xFE),
            (31500, 0xFF), (32525, 0xFE), (33020, 0xFF), (33285, 0xFE), (33780, 0xFF), (34805, 0xFE),
            (35300, 0xFF), (38605, 0xFE), (39100, 0xFF), (40125, 0xFE), (40620, 0xFF), (40885, 0xFE),
            (41380, 0xFF), (41645, 0xFE), (42140, 0xFF), (42405, 0xFE), (42900, 0xFF), (43165, 0xFE),
            (43660, 0xFF), (43925, 0xFE), (44420, 0xFF), (44685, 0xFE), (45180, 0xFF), (45445, 0xFE),
            (45940, 0xFF), (47725, 0xFE), (48220, 0xFF), (48485, 0xFE), (48980, 0xFF), (49245, 0xFE),
            (49740, 0xFF), (50005, 0xFE), (50500, 0xFF), (50765, 0xFE), (51260, 0xFF), (51525, 0xFE),
            (52020, 0xFF), (52285, 0xFE), (52780, 0xFF), (53045, 0xFE), (53540, 0xFF), (53805, 0xFE),
            (54300, 0xFF), (54565, 0xFE), (55060, 0xFF), (55325, 0xFE), (55820, 0xFF), (56085, 0xFE),
            (56580, 0xFF), (56845, 0xFE), (57340, 0xFF), (57605, 0xFE), (58100, 0xFF), (58365, 0xFE),
            (58860, 0xFF), (59125, 0xFE), (59620, 0xFF), (59885, 0xFE), (60380, 0xFF), (60645, 0xFE),
            (61140, 0xFF), (63685, 0xFE), (64180, 0xFF), (74020, 0xFE), (75520, 0xFF), (103045, 0xFE),
            (103540, 0xFF), (105325, 0xFE), (105820, 0xFF), (108365, 0xFE), (108860, 0xFF), (109125, 0xFE),
            (109620, 0xFF), (112165, 0xFE), (112660, 0xFF), (112925, 0xFE), (113420, 0xFF), (113685, 0xFE),
            (114180, 0xFF), (114445, 0xFE), (114940, 0xFF), (115965, 0xFE), (116460, 0xFF), (117485, 0xFE),
            (117980, 0xFF), (118245, 0xFE), (118740, 0xFF), (119005, 0xFE), (119500, 0xFF), (119765, 0xFE),
            (120260, 0xFF), (120525, 0xFE), (121020, 0xFF), (121285, 0xFE), (121780, 0xFF), (122045, 0xFE),
            (122540, 0xFF), (122805, 0xFE), (123300, 0xFF), (123565, 0xFE), (124060, 0xFF), (125845, 0xFE),
            (126340, 0xFF), (126605, 0xFE), (127100, 0xFF), (130405, 0xFE), (130900, 0xFF), (131925, 0xFE),
            (132420, 0xFF), (132685, 0xFE), (133180, 0xFF), (136485, 0xFE), (136980, 0xFF), (138765, 0xFE),
            (139260, 0xFF),
        ],
        143_520,
    ),
}

# --- Round 3 Part B (flex/census3/B/<name>/handin/, 10 receivers): each hidden
# test's first case (seed 1), its words, stimulus and cycles exactly as the test
# passed them to pe_sim, recorded in flex/census3/rtl_cases_B.json. CAN, S/PDIF
# and Wiegand were also earlier hand-ins, so these three run as <name>_r3b; a
# fifth field names the program, <name>.s ---
with open(os.path.join(ROOT, "flex", "census3", "rtl_cases_B.json")) as _f:
    for _name, _case in json.load(_f).items():
        CASES[_name + "_r3b" if _name in CASES else _name] = (
            f"flex/census3/B/{_name}/handin",
            _case["tx"],
            [tuple(e) for e in _case["stimulus"]],
            _case["cycles"],
            _name,
        )


def find_node():
    node = shutil.which("node")
    if node:
        return node
    for candidate in ("/usr/local/bin/node", "/opt/homebrew/bin/node"):
        if os.path.exists(candidate):
            return candidate
    sys.exit("node not found on PATH (needed for docs/playground.html reference model)")


HANDIN_FLAGS = ("config", "mode", "sampler", "bypass", "config1", "thread1")


def parse_kv(val, config, config_raw):
    for kv in val.split(","):
        kv = kv.strip()
        if not kv:
            continue
        k, v = kv.split("=", 1)
        k, v = k.strip(), v.strip()
        config[k] = int(v, 0)
        config_raw[k] = v


def parse_run_args(path):
    """Parse run_args.txt: -config k=v,..., -mode P=pp|od|in, and for a
    second thread -thread1 FILE and -config1 k=v,..., and -sampler k=v,...
    and -bypass N, as pe_sim takes them.

    Raw strings are kept so 32-bit hex literals like crc_poly=0xEDB88320
    reach js_of_ocaml's Int.of_string verbatim.
    """
    tokens = shlex.split(open(path).read())
    r = {"config": {}, "config_raw": {}, "config1": {}, "config1_raw": {},
         "modes": {}, "thread1": None, "sampler": "", "bypass": "0"}
    i = 0
    while i < len(tokens):
        flag = tokens[i]
        if not flag.startswith("-"):  # the pilot's spdif: a first line cell_cycles=N
            i += 1
            continue
        val = tokens[i + 1]
        name = flag.lstrip("-")
        if name not in HANDIN_FLAGS:
            matches = [f for f in HANDIN_FLAGS if f.startswith(name)]
            if len(matches) != 1:
                sys.exit(f"{path}: flag {flag} is unknown or ambiguous")
            name = matches[0]
        if name == "config":
            parse_kv(val, r["config"], r["config_raw"])
        elif name == "config1":
            parse_kv(val, r["config1"], r["config1_raw"])
        elif name == "mode":
            p, m = val.split("=", 1)
            r["modes"][int(p.strip())] = m.strip().lower()
        elif name == "thread1":
            r["thread1"] = os.path.join(os.path.dirname(path), val)
        elif name == "sampler":
            r["sampler"] = val
        elif name == "bypass":
            r["bypass"] = val
        i += 2
    return r


def sampler_dict(text):
    """The -sampler string as the fields of the chip's sampler registers,
    with pe_sim's defaults: all 0, and on once any key is given."""
    keys = ("enable", "pin", "invert", "sync_enable", "misses", "blank",
            "sample", "wrap", "sync", "prescale", "shift", "stuff")
    parts = [x for x in text.split(",") if x.strip()]
    if not parts:
        return None
    d = {k: 0 for k in keys}
    d["enable"] = 1
    for kv in parts:
        k, v = kv.split("=", 1)
        k = k.strip()
        if k not in keys:
            sys.exit(f"-sampler: unknown key {k}")
        d[k] = int(v.strip(), 0)
    return d


def extract_playground_js(tmpdir):
    """Extract the embedded peModel JS bundle from docs/playground.html."""
    html = open(os.path.join(ROOT, "docs", "playground.html")).read()
    scripts = re.findall(r"<script>(.*?)</script>", html, re.S)
    js_path = os.path.join(tmpdir, "pe_js.js")
    with open(js_path, "w") as f:
        f.write(scripts[0])
    return js_path


def run_reference_js(node_bin, js_path, threads, modes_list, tx, stimulus, cycles, sampler="", bypass="0"):
    """Assemble and run via the exact JS reference model from docs/playground.html."""
    driver = r"""
const fs = require("fs");
const job = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
const pe = require(job.js_path).peModel;
const asm = pe.assemble(job.threads[0].source);
if (!asm.ok) { console.error("ASM FAIL:", asm.message); process.exit(1); }
const run = pe.run({
  threads: job.threads.map((t, i) => ({ source: t.source, config: t.config, tx: i === 0 ? job.tx : "" })),
  modes: job.modes,
  cycles: job.cycles,
  inputs: "0xFF",
  stimulus: job.stimulus,
  bypass: job.bypass,
  sampler: job.sampler,
  lines: false,
});
if (!run.ok) { console.error("RUN FAIL:", run.message); process.exit(1); }
fs.writeFileSync(job.out_path, JSON.stringify({
  words: asm.words.map((w) => parseInt(w, 16)),
  output: run.output,
}));
"""
    with tempfile.TemporaryDirectory() as d:
        job_in = os.path.join(d, "in.json")
        job_out = os.path.join(d, "out.json")
        stim_text = "\n".join(f"{c} {v:02x}" for c, v in stimulus)
        tx_text = "\n".join(f"0x{w:04x}" for w in tx)
        with open(job_in, "w") as f:
            json.dump({
                "js_path": js_path,
                "threads": [{"source": src, "config": cfg} for src, cfg in threads],
                "sampler": sampler,
                "bypass": bypass,
                "modes": modes_list,
                "tx": tx_text,
                "stimulus": stim_text,
                "cycles": cycles,
                "out_path": job_out,
            }, f)
        r = subprocess.run([node_bin, "-e", driver, job_in], capture_output=True, text=True)
        if r.returncode != 0:
            raise RuntimeError(f"reference JS failed: {r.stderr.strip()}")
        res = json.load(open(job_out))
        return res["words"], res["output"]


def assemble_js(node_bin, js_path, source_text):
    """The words the reference assembler makes of a program."""
    driver = r"""
const fs = require("fs");
const pe = require(process.argv[1]).peModel;
const asm = pe.assemble(fs.readFileSync(process.argv[2], "utf8"));
if (!asm.ok) { console.error("ASM FAIL:", asm.message); process.exit(1); }
console.log(JSON.stringify(asm.words.map((w) => parseInt(w, 16))));
"""
    with tempfile.NamedTemporaryFile("w", suffix=".s", delete=False) as f:
        f.write(source_text)
        src = f.name
    try:
        r = subprocess.run([node_bin, "-e", driver, js_path, src], capture_output=True, text=True)
    finally:
        os.unlink(src)
    if r.returncode != 0:
        raise RuntimeError(f"reference assembler failed: {r.stderr.strip()}")
    return json.loads(r.stdout)


def pins_lines(text):
    return [l.strip() for l in text.splitlines() if l.strip().startswith("pins ")]


RX_TAGS = ("rx", "rx1", "rx2", "rx3")


def model_rx_words(text):
    """(tag, word) for each word pushed, thread 0's first, then thread 1's
    ("rx CYCLE WORD", "rx1 CYCLE WORD", ...)."""
    got = [l.split() for l in text.splitlines()]
    return [(t, int(f[2])) for t in RX_TAGS for f in got if f and f[0] == t]


def chip_rx_words(text):
    got = [l.split() for l in text.splitlines()]
    return [(t, int(f[1])) for t in RX_TAGS for f in got if f and f[0] == t]


def rx_threads(rx):
    return sorted({RX_TAGS.index(t) for t, _ in rx})


def first_diff(a, b, label="event"):
    for i in range(max(len(a), len(b))):
        la = a[i] if i < len(a) else "<EOF>"
        lb = b[i] if i < len(b) else "<EOF>"
        if la != lb:
            return f"{label} {i}: model={la!r}, chip={lb!r}"
    return "none"


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--gates", action="store_true", help="run on post-layout gate netlist (GATES=yes)")
    ap.add_argument("--all", action="store_true", help="run all 60 passing blind-census protocols and the 3 pilot programs (default)")
    ap.add_argument("--check-model", action="store_true", help="verify assembly, reference output, and RX quiescence locally without RTL sim")
    ap.add_argument("protocols", nargs="*", help="specific protocol names to run")
    args = ap.parse_args()

    names = args.protocols or list(CASES.keys())
    unknown = [n for n in names if n not in CASES]
    if unknown:
        sys.exit(f"unknown protocol(s): {unknown} (available: {list(CASES.keys())})")

    node_bin = find_node()
    target = "reference model only" if args.check_model else ("post-layout gate netlist" if args.gates else "Hardcaml RTL")
    print(f"Running {len(names)} blind census programs on {target} (via SPI + packet buffer):")

    failures = 0
    rows = []
    with tempfile.TemporaryDirectory(prefix="census-chip-") as tmp:
        js_path = extract_playground_js(tmp)
        for name in names:
            rel_dir, tx, stimulus, cycles, *stem = CASES[name]
            folder = os.path.join(ROOT, rel_dir)
            s_file = os.path.join(folder, f"{stem[0] if stem else name}.s")
            args_file = os.path.join(folder, "run_args.txt")
            source_text = open(s_file).read()
            ra = parse_run_args(args_file)
            config, modes = ra["config"], ra["modes"]
            threads = [(source_text, ",".join(f"{k}={v}" for k, v in ra["config_raw"].items()))]
            if ra["thread1"]:
                threads.append((open(ra["thread1"]).read(),
                                ",".join(f"{k}={v}" for k, v in ra["config1_raw"].items())))
            modes_list = [f"{p}={m}" for p, m in sorted(modes.items())]
            run_ref = lambda n_cycles: run_reference_js(
                node_bin, js_path, threads, modes_list, tx, stimulus, n_cycles,
                sampler=ra["sampler"], bypass=ra["bypass"])

            words, model_out = run_ref(cycles)
            model_pins = pins_lines(model_out)
            model_rx = model_rx_words(model_out)

            if args.check_model:
                _, model_out_tail = run_ref(cycles + 1000)
                rx_stable = model_rx == model_rx_words(model_out_tail)
                ok = ((len(model_pins) > 1 or len(model_rx) > 0) and rx_stable
                      and not (len(tx) > 4 and len(model_rx) > 4) and len(rx_threads(model_rx)) <= 1)
                status = "OK" if ok else "CHECK_FAIL"
                if not ok:
                    failures += 1
                print(
                    f"  {name:18s} {status:4s}  {len(words):3d} words  {cycles:7d} cycles"
                    f"  {len(model_pins):5d} pin events  {len(model_rx):2d} rx"
                )
                rows.append((name, len(words), cycles, len(model_pins), len(model_rx), status))
                continue

            job_file = os.path.join(tmp, f"{name}.json")
            chip_out_file = os.path.join(tmp, f"{name}.out")
            with open(job_file, "w") as f:
                json.dump({
                    "name": name,
                    "words": words,
                    "config": config,
                    "threads": [0, 1] if ra["thread1"] else [0],
                    "words1": assemble_js(node_bin, js_path, threads[1][0]) if ra["thread1"] else [],
                    "config1": ra["config1"],
                    "sampler": sampler_dict(ra["sampler"]),
                    "bypass": int(ra["bypass"], 0),
                    "rx_thread": (rx_threads(model_rx) or [0])[0],
                    "modes": {str(k): v for k, v in modes.items()},
                    "tx": tx,
                    "inputs": 0xFF,
                    "stimulus": stimulus,
                    "cycles": cycles,
                    "out_path": chip_out_file,
                }, f)

            env = dict(os.environ, CENSUS_JOB=job_file)
            cmd = ["make", "COCOTB_TEST_MODULES=test_census"]
            if args.gates:
                cmd.append("GATES=yes")
            r = subprocess.run(cmd, cwd=TEST_DIR, env=env, capture_output=True, text=True)
            if r.returncode != 0 or not os.path.exists(chip_out_file):
                failures += 1
                msg = (r.stdout + "\n" + r.stderr).strip().splitlines()[-8:]
                print(f"  {name:18s} FAIL (cocotb error)")
                for line in msg:
                    print(f"    {line}")
                rows.append((name, len(words), cycles, 0, 0, "ERROR"))
                continue

            chip_text = open(chip_out_file).read()
            chip_pins = pins_lines(chip_text)
            chip_rx = chip_rx_words(chip_text)
            if chip_pins == model_pins and chip_rx == model_rx:
                print(
                    f"  {name:18s} PASS  {len(words):3d} words  {cycles:7d} cycles"
                    f"  {len(chip_pins):5d} pin events  {len(chip_rx):2d} rx (exact match)"
                )
                rows.append((name, len(words), cycles, len(chip_pins), len(chip_rx), "PASS"))
            else:
                failures += 1
                if chip_pins != model_pins:
                    diff = first_diff(model_pins, chip_pins, "pin event")
                else:
                    diff = first_diff(model_rx, chip_rx, "rx word")
                print(f"  {name:18s} FAIL  {diff}")
                rows.append((name, len(words), cycles, len(chip_pins), len(chip_rx), f"MISMATCH ({diff})"))

    summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary_path:
        with open(summary_path, "a") as f:
            f.write(f"### Blind census firmware on {target}\n\n")
            f.write("| Protocol | Words | Cycles | Pin events | RX words | Result |\n")
            f.write("|---|---:|---:|---:|---:|---|\n")
            for name, w, cyc, ev, rx_n, status in rows:
                f.write(f"| `{name}` | {w} | {cyc} | {ev} | {rx_n} | {status} |\n")

    print(f"\nSummary: {len(names) - failures}/{len(names)} exact cycle-for-cycle matches on {target}.")
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
