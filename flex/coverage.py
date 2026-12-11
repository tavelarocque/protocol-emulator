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

--cli defaults to /usr/share/libsigrokdecode/decoders (sigrok-cli 0.7.2).
The script exits non-zero if any protocol has no evidence, so it cannot
report full coverage that is not there.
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
}

# Parallel buses wider than the chip's 8 protocol pins. gpib and ieee488 were
# left out by flex/PREREG.md rule 4; z80 and mcs48 were drawn in round 1 and
# reported out of reach for the same reason (their channel counts are
# computed, so rule 4 could not see them).
TOO_WIDE = {"gpib": 16, "ieee488": 16, "z80": 11, "mcs48": 14}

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
    for folder, source in ((args.cli, "sigrok"), (args.lsd, "sigrok"), (args.dsview, "DSView")):
        for did, (inputs, _channels, src) in decoders(folder, source).items():
            if inputs != ["logic"] or did in MEASURING:
                continue
            sources[SAME_PROTOCOL.get(did, did)].add(src)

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
    stale = False
    if args.check:
        with open(args.check) as f:
            stale = text not in f.read()
        if stale:
            print(f"{args.check} does not hold this summary and table: regenerate it")
    if args.markdown:
        with open(args.markdown, "w") as f:
            f.write(text)
    elif not args.check:
        print("\n".join(lines))
    sys.exit(1 if missing or stale else 0)


if __name__ == "__main__":
    main()
