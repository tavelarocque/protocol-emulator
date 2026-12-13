#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Every protocol in two outside decoder catalogues, and what happened to it.

The catalogues are the protocol decoders this project did not write:

  sigrok     sigrok-cli 0.7.2's decoders (libsigrokdecode 0.5.3, the package
             the tests use) and libsigrokdecode at commit 71f45144, which
             has decoders the package does not ship;
  DSView     DreamSourceLab's decoders, libsigrokdecode4DSL/decoders in
             DSView at commit 2e9e2c8.

A decoder counts if it reads pins (its input is "logic") and decodes a
protocol (the measuring tools of flex/PREREG.md rule 2 are out). Decoders of
the same protocol count once: DSView's "0:i2c" is I2C, "cjtag_oscan1" is the
cJTAG this repository runs, "smart_qspi" is Quad SPI. Each protocol is then
matched to its evidence, which this script finds in the repository rather
than taking from a list: a chip-level test in test/test.py that hands the
pins to that decoder, or a census or pilot hand-in under flex/ with its
result as RESULTS.md, RESULTS2.md and RESULTS3.md report it.

  python3 flex/coverage.py --fetch            # clone the two newer catalogues
  python3 flex/coverage.py --cli DIR --lsd DIR --dsview DIR [--markdown FILE]
  python3 flex/coverage.py --fetch --check flex/COVERAGE.md   # what CI runs

A second table does the same for the decoders stacked on another decoder
(a device's commands on I2C or SPI, USB's requests on its packets): each is
matched to the chip-level tests it judges, and says who makes what it checks,
the chip's program or the host driver (STACKED_MADE_BY).

--cli defaults to /usr/share/libsigrokdecode/decoders (sigrok-cli 0.7.2).
The script exits non-zero if any protocol has no evidence, or a stacked one
no class, so it cannot report coverage that is not there.
"""

import argparse
import ast
import collections
import os
import re
import subprocess
import sys
import tempfile
import warnings

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LSD_COMMIT = "71f451443029322d57376214c330b518efd84f88"
DSVIEW_COMMIT = "2e9e2c8e726df4ef5687d39b83d4f797cc44b574"

# flex/PREREG.md rule 2: tools that measure a signal rather than decode a
# protocol. numbers_and_state (newer sigrok) and DSView's example decoder are
# the same kind.
MEASURING = {"counter", "graycode", "guess_bitrate", "jitter", "signature",
             "timing", "parallel", "numbers_and_state", "example"}

# Decoder id -> protocol, where two decoders decode one protocol.
SAME_PROTOCOL = {
    "0:i2c": "i2c", "1:i2c": "i2c", "0:spi": "spi", "1:spi": "spi",
    "0:uart": "uart", "1:uart": "uart", "cjtag_oscan1": "cjtag",
    "smart_qspi": "qspi", "C2": "c2", "MIPI_DSI": "mipi_dsi",
    "can-fd": "can_fd", "eth_auto_negotiation": "eth_an",
    # stacked: sigrok's max72xx and DSView's max7219 decode one chip family
    "max72xx": "max7219",
}

# Parallel buses wider than the chip's 8 protocol pins. gpib and ieee488 were
# left out by flex/PREREG.md rule 4; z80 and mcs48 were drawn in round 1 and
# reported out of reach for the same reason (their channel counts are
# computed, so rule 4 could not see them).
TOO_WIDE = {"gpib": 16, "ieee488": 16, "z80": 11, "mcs48": 14}

# The second tier: decoders stacked on another decoder (their input is a
# protocol, not pins), such as a device's commands on I2C or SPI, or USB's
# requests on its packets. These three take a stacked input but decode no
# protocol of their own: they split, filter or draw another decoder's output.
NOT_A_PROTOCOL = {
    "i2cdemux": "splits an I2C stream into one stream per address",
    "i2cfilter": "passes on the I2C traffic of one address",
    "ook_vis": "draws on-off keying pulses in several formats",
}

# Stacked decoders that cannot judge a correct transaction, so no test could
# honestly pass them.
CANNOT_JUDGE = {
    "mlx90614": "every copy reports a temperature only for data written after a "
                "repeated START and a write address; a real MLX90614 read (SMBus "
                "Read Word) sends a read address there and reads the data, which it never decodes",
}

# Census and pilot outcomes, as the results files report them. The folder
# must exist; the result is the one the file states.
CENSUS = {
    # flex/RESULTS.md, round 1 (flex/census/<id>/)
    **{p: ("round 1", "pass", f"flex/census/{p}") for p in (
        "ac97", "ook", "aud", "rc_encode", "lpc", "avr_pdi", "dsi",
        "maple_bus", "em4305", "seven_segment", "iec", "flexray",
        "usb_power_delivery", "t55xx", "dcf77", "swim", "sda2506",
        "sdcard_sd")},
    # flex/pilot/README.md (not part of the census count)
    **{p: ("pilot", "pass", f"flex/pilot/{p}") for p in (
        "st7735", "miller", "spdif")},
    # flex/RESULTS2.md, round 2 part A (flex/census2/<dir>/)
    **{p: ("round 2", "pass", f"flex/census2/{p}") for p in (
        "c2", "can_fd", "eth_an", "fsi", "mipi_dsi", "mipi_rffe", "qspi",
        "st7789")},
    "pxx1": ("round 2", "fail", "flex/census2/pxx1"),
    "ir_irmp": ("round 2", "no judge", "flex/census2/ir_irmp"),
    # flex/RESULTS3.md, round 3 part A (flex/census3/A/<dir>/): rebuilt blind
    # after the repository's own chip-level tests ran them
    "cjtag": ("round 3", "pass", "flex/census3/A/cjtag"),
    "sae_j1850_vpw": ("round 3", "pass", "flex/census3/A/j1850_vpw"),
    "ir_sirc": ("round 3", "pass", "flex/census3/A/sirc"),
    "sle44xx": ("round 3", "pass", "flex/census3/A/sle4442"),
    "sdq": ("round 3", "pass", "flex/census3/A/sdq"),
}


def decoders(folder, source):
    """{id: (inputs, required channel count or None)} for one catalogue."""
    found = {}
    for name in sorted(os.listdir(folder)):
        path = os.path.join(folder, name, "pd.py")
        if not os.path.isfile(path):
            continue
        with open(path, encoding="utf-8", errors="replace") as f:
            text = f.read()
        try:
            with warnings.catch_warnings():  # old escape sequences in decoder sources
                warnings.simplefilter("ignore", SyntaxWarning)
                tree = ast.parse(text)
        except SyntaxError:
            continue
        info = {}
        for node in ast.walk(tree):
            if isinstance(node, ast.ClassDef) and node.name == "Decoder":
                for stmt in node.body:
                    if isinstance(stmt, ast.Assign) and isinstance(stmt.targets[0], ast.Name):
                        key = stmt.targets[0].id
                        if key in ("id", "inputs", "channels"):
                            try:
                                value = ast.literal_eval(stmt.value)
                            except ValueError:
                                value = None  # computed, as z80's and mcs48's are
                            info[key] = len(value) if key == "channels" and value is not None else value
        if "id" in info:
            found[info["id"]] = (info.get("inputs"), info.get("channels", 0), source)
    return found


def tested_in_repo():
    """Decoder ids that a chip-level test hands recorded pins to."""
    ids = set()
    patterns = (
        # trace.decode("qi"), decoder = "tlc5620:clk=clk:..."
        re.compile(r"""(?:decode\(\s*|decoder\s*=\s*)f?["']([A-Za-z0-9_\-]+)"""),
        # a sigrok-cli decoder spec held in a constant: "jtag:tdi=tdi:..."
        re.compile(r"""["']([A-Za-z0-9_\-]+):[A-Za-z0-9_]+=[^"']*["']"""),
    )
    for name in sorted(os.listdir(os.path.join(ROOT, "test"))):
        if name.endswith(".py"):
            with open(os.path.join(ROOT, "test", name), encoding="utf-8") as f:
                text = f.read()
            for pattern in patterns:
                ids.update(pattern.findall(text))
    return ids


# Who makes the stacked protocol in each chip-level test: the chip's own
# program, or the host driver, which hands bytes or commands to a generic bus
# program (SPI, I2C, UART, 1-Wire ...). Read from the tests; see
# flex/COVERAGE.md.
MADE_BY = {
    "chip": "made by the chip's program",
    "host": "framed by the host driver over a bus program",
    "both": "split between the chip's program and the host driver",
}
MADE_BY_SUMMARY = {"chip": "made by the chip's own program",
                   "host": "framed by the host driver",
                   "both": "split between the two"}
STACKED_MADE_BY = {
    # The four added on v2.5: spi_fast, uart_tx and bitstream carry bytes
    # and cells the host driver composed.
    "a7105": "host", "ufcs": "host", "arm_etmv3": "host", "ook_oregon": "host",
    # The chip's program makes the frame the decoder checks: nes_pad makes
    # the latch pulse and the eight clocks; the host only asks for a reading.
    "nes_gamepad": "chip",
    # pjdl makes the frame initializer, the pads and both CRC8s, the host
    # the IDs, header and payload; lfast makes the sync pattern, the SIPI
    # CRC-16 and the sleep bit, the host the headers, address and data.
    "pjon": "both", "sipi": "both",
    # A generic bus program (SPI, I2C, UART, 1-Wire, Microwire, MDIO, JTAG,
    # the USB engine, or sbus_tx and dmx_tx, which make single characters
    # and breaks) carries bytes that the host driver or the test composed.
    "ad5626": "host", "ad79x0": "host", "ade77xx": "host", "adf435x": "host",
    "adns5020": "host", "adxl345": "host", "amulet_ascii": "host",
    "arm_itm": "host", "arm_tpiu": "host", "atsha204a": "host",
    "avr_isp": "host", "cc1101": "host", "cfp": "host", "ds1307": "host",
    "ds2408": "host", "ds243x": "host", "ds28ea00": "host", "edid": "host",
    "eeprom24xx": "host", "eeprom93xx": "host", "enc28j60": "host",
    "hdcp": "host", "jtag_ejtag": "host", "jtag_stm32": "host", "lin": "host",
    "lm75": "host", "ltc242x": "host", "ltc26x7": "host", "max7219": "host",
    "mcp230xx": "host", "midi": "host", "modbus": "host", "mrf24j40": "host",
    "mxc6225xu": "host", "nrf24l01": "host", "nrf905": "host",
    "nunchuk": "host", "onewire_network": "host", "pan1321": "host",
    "pca9571": "host", "rfm12": "host", "rgb_led_spi": "host",
    "rtc8564": "host", "sbus_futaba": "host", "sdcard_spi": "host",
    "spi_tpm": "host", "spiflash": "host", "ssi32": "host",
    "st25r39xx_spi": "host", "tca6408a": "host", "usb_packet": "host",
    "usb_request": "host", "x2444m": "host", "xfp": "host",
}


def stacked_in_repo():
    """{decoder id: sorted test names} for every decoder a chip-level test in
    test/test.py reads annotations from: the second argument of
    trace.decode(stack, "max7219"), a decoder named in a stack string
    ("spi:clk=sck:cs=cs,max7219", ",ad5626"), or a decoder id handed to a
    helper that decodes, as in spi_judged(trace, "cc1101", ...). A helper's
    decoders count for the tests that call it."""
    path = os.path.join(ROOT, "test", "test.py")
    with open(path, encoding="utf-8") as f:
        text = f.read()
    tree = ast.parse(text)
    component = r"[A-Za-z0-9_\-]+(?::[^,\"']*)?"
    spec = re.compile(rf"^{component}(?:,{component})*$")
    named, calls, tests = {}, {}, set()
    for node in tree.body:
        if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            continue
        if any(isinstance(d, ast.Call) and getattr(d.func, "attr", "") == "test"
               for d in node.decorator_list):
            tests.add(node.name)
        ids, handed = set(), collections.defaultdict(set)
        for sub in ast.walk(node):
            if isinstance(sub, ast.Constant) and isinstance(sub.value, str) \
                    and ("," in sub.value or ":" in sub.value) \
                    and spec.match(sub.value.lstrip(",")):
                ids.update(c.split(":")[0] for c in sub.value.lstrip(",").split(","))
            if isinstance(sub, ast.Call):
                strings = [a.value for a in sub.args
                           if isinstance(a, ast.Constant) and isinstance(a.value, str)]
                if getattr(sub.func, "attr", "") == "decode" and len(sub.args) > 1 \
                        and isinstance(sub.args[1], ast.Constant) and isinstance(sub.args[1].value, str):
                    ids.add(sub.args[1].value.split("=")[0])
                if isinstance(sub.func, ast.Name):
                    handed[sub.func.id].update(x.split("=")[0] for x in strings)
        named[node.name] = ids
        calls[node.name] = handed
    decodes = {name for name, node in ((n.name, n) for n in tree.body
               if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)))
               if any(isinstance(x, ast.Call) and getattr(x.func, "attr", "") == "decode"
                      for x in ast.walk(node))}
    found = collections.defaultdict(set)
    for name in tests:
        ids = set(named[name])
        for helper, strings in calls[name].items():
            if helper in named:
                ids |= named[helper]
            if helper in decodes:
                ids |= strings
        for did in ids:
            found[did].add(name)
    return {did: sorted(names) for did, names in found.items()}


def fetch(where):
    subprocess.run(["git", "clone", "-q", "--filter=blob:none", "--no-checkout",
                    "https://github.com/sigrokproject/libsigrokdecode.git", f"{where}/lsd"], check=True)
    subprocess.run(["git", "-C", f"{where}/lsd", "sparse-checkout", "set", "decoders"], check=True)
    subprocess.run(["git", "-C", f"{where}/lsd", "checkout", "-q", LSD_COMMIT], check=True)
    subprocess.run(["git", "clone", "-q", "--filter=blob:none", "--no-checkout",
                    "https://github.com/DreamSourceLab/DSView.git", f"{where}/dsview"], check=True)
    subprocess.run(["git", "-C", f"{where}/dsview", "sparse-checkout", "set",
                    "libsigrokdecode4DSL/decoders"], check=True)
    subprocess.run(["git", "-C", f"{where}/dsview", "checkout", "-q", DSVIEW_COMMIT], check=True)
    return f"{where}/lsd/decoders", f"{where}/dsview/libsigrokdecode4DSL/decoders"


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--cli", default="/usr/share/libsigrokdecode/decoders")
    ap.add_argument("--lsd")
    ap.add_argument("--dsview")
    ap.add_argument("--fetch", action="store_true")
    ap.add_argument("--markdown")
    ap.add_argument("--check", help="fail unless this file holds the summary and table, as generated")
    args = ap.parse_args()
    tmp = None
    if args.fetch:
        tmp = tempfile.TemporaryDirectory()
        args.lsd, args.dsview = fetch(tmp.name)
    if not (args.lsd and args.dsview):
        ap.error("give --lsd and --dsview, or --fetch")

    sources = collections.defaultdict(set)
    stacked = collections.defaultdict(lambda: [set(), set()])  # protocol -> [inputs, catalogues]
    for folder, source in ((args.cli, "sigrok"), (args.lsd, "sigrok"), (args.dsview, "DSView")):
        for did, (inputs, _channels, src) in decoders(folder, source).items():
            if did in MEASURING or not inputs:
                continue
            if inputs == ["logic"]:
                sources[SAME_PROTOCOL.get(did, did)].add(src)
            else:
                entry = stacked[SAME_PROTOCOL.get(did, did)]
                entry[0].update(inputs)
                entry[1].add(src)

    tested = tested_in_repo()
    rows, missing = [], []
    for proto in sorted(sources, key=str.lower):
        where = " and ".join(sorted(sources[proto]))
        if proto in TOO_WIDE:
            rows.append((proto, where, "needs more pins", f"{TOO_WIDE[proto]} parallel lines; the chip has 8"))
        elif proto in CENSUS:
            stage, result, folder = CENSUS[proto]
            assert os.path.isdir(os.path.join(ROOT, folder)), folder
            if (result != "pass" or stage == "round 3") and proto in tested:
                # A census result stands as reported; a chip-level test that
                # came after it is the evidence that the protocol runs. Round
                # 3 rebuilt blind protocols whose chip-level tests came first,
                # so those tests stay the first evidence.
                rows.append((proto, where, "runs", f"chip-level test in `test/test.py`; "
                             f"{stage}: {result}, `{folder}/`"))
                continue
            label = {"pass": "runs", "fail": "failed", "no judge": "no judge"}[result]
            rows.append((proto, where, label, f"{stage}, `{folder}/`"))
        elif proto in tested:
            rows.append((proto, where, "runs", "chip-level test in `test/test.py`"))
        else:
            missing.append(proto)
            rows.append((proto, where, "NO EVIDENCE", ""))

    count = collections.Counter(r[2] for r in rows)
    fits = len(rows) - count["needs more pins"]
    lines = [
        "| Protocol (decoder id) | Catalogue | Result | Evidence |",
        "|---|---|---|---|",
        *[f"| `{p}` | {w} | {r} | {e} |" for p, w, r, e in rows],
    ]
    rest = [f"{count['failed']} failed" if count["failed"] else "",
            f"{count['no judge']} has no decoder that runs" if count["no judge"] else ""]
    summary = (f"{len(rows)} protocols decoded from pins in the two catalogues; "
               f"{count['needs more pins']} need more than 8 pins; of the {fits} that fit, "
               f"{count['runs']} run" + "".join(f", {r}" for r in rest if r)
               + (f", {len(missing)} have NO EVIDENCE: {', '.join(missing)}" if missing else ""))
    print(summary)
    text = summary + ".\n\n" + "\n".join(lines) + "\n"

    # The second tier: protocols stacked on another decoder.
    in_tests = stacked_in_repo()
    rows2, missing2 = [], []
    for proto in sorted(stacked, key=str.lower):
        inputs, where = stacked[proto]
        if proto in sources:
            continue  # decoded from pins too: counted in the first tier
        on = ", ".join(sorted(inputs))
        where = " and ".join(sorted(where))
        if proto in NOT_A_PROTOCOL:
            rows2.append((proto, on, where, "not a protocol", NOT_A_PROTOCOL[proto]))
            continue
        if proto in CANNOT_JUDGE:
            rows2.append((proto, on, where, "decoder cannot judge it", CANNOT_JUDGE[proto]))
            continue
        names = in_tests.get(proto)
        if not names:
            missing2.append(proto)
            rows2.append((proto, on, where, "NO EVIDENCE", ""))
            continue
        made = STACKED_MADE_BY.get(proto)
        if made is None:
            missing2.append(proto)
            rows2.append((proto, on, where, "UNCLASSIFIED", ", ".join(f"`{n}`" for n in names)))
            continue
        rows2.append((proto, on, where, "runs",
                      f"{MADE_BY[made]}; " + ", ".join(f"`{n}`" for n in names)))
    count2 = collections.Counter(r[3] for r in rows2)
    protocols2 = len(rows2) - count2["not a protocol"]
    made_count = collections.Counter(STACKED_MADE_BY[r[0]] for r in rows2 if r[3] == "runs")
    summary2 = (f"{len(rows2)} decoders stacked on another protocol in the two catalogues; "
                f"{count2['not a protocol']} decode no protocol of their own; of the "
                f"{protocols2} protocols, {count2['runs']} run ("
                + ", ".join(f"{made_count[k]} {MADE_BY_SUMMARY[k]}" for k in MADE_BY if made_count[k]) + ")"
                + (f", {count2['decoder cannot judge it']} has a decoder that cannot judge a correct "
                   "transaction" if count2["decoder cannot judge it"] else "")
                + (f", {len(missing2)} have NO EVIDENCE or class: {', '.join(missing2)}" if missing2 else ""))
    print(summary2)
    lines2 = [
        "| Protocol (decoder id) | Stacked on | Catalogue | Result | Evidence |",
        "|---|---|---|---|---|",
        *[f"| `{p}` | {o} | {w} | {r} | {e} |" for p, o, w, r, e in rows2],
    ]
    text2 = summary2 + ".\n\n" + "\n".join(lines2) + "\n"
    missing += missing2
    stale = False
    if args.check:
        with open(args.check) as f:
            held = f.read()
        stale = text not in held or text2 not in held
        if stale:
            print(f"{args.check} does not hold both summaries and tables: regenerate them")
    if args.markdown:
        with open(args.markdown, "w") as f:
            f.write(text + "\n" + text2)
    elif not args.check:
        print("\n".join(lines))
        print("\n".join(lines2))
    sys.exit(1 if missing or stale else 0)


if __name__ == "__main__":
    main()
