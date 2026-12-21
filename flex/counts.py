#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Trace the protocol counts to the chip tests and the blind results.

    python3 flex/counts.py
    python3 flex/counts.py --check
    python3 flex/counts.py --check --cli /usr/share/libsigrokdecode/decoders

The last form also checks the saved decoder IDs against libsigrokdecode
0.5.3. To reproduce the inventory, sort the keys returned by coverage.py's
decoders(directory, "sigrok") and write one per line. No simulator, imports
from the test bench, network access or unpublished hand-ins are needed.
"""

import argparse
import ast
import collections
from pathlib import Path
import re
import runpy
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
COVERAGE = runpy.run_path(str(HERE / "coverage.py"))
PACKAGE = HERE / "sigrok-0.5.3.txt"
OUTPUT = HERE / "COUNTS.md"


def read(path):
    return (ROOT / path).read_text(encoding="utf-8")


def rows(path, header):
    """Read one Markdown table, retaining the evidence line for each row."""
    lines = read(path).splitlines()
    i = next((i for i, line in enumerate(lines) if line.startswith("| " + header)), None)
    if i is None:
        raise ValueError(f"{path} has no table starting with {header}")
    for j in range(i + 2, len(lines)):
        if not lines[j].startswith("|"):
            break
        yield j + 1, [s.strip() for s in lines[j].strip("|").split("|")]


def bindings(nodes):
    for stmt in nodes:
        if isinstance(stmt, ast.Assign):
            target, value = stmt.targets[0], stmt.value
            if isinstance(target, ast.Name):
                yield target.id, value
            elif isinstance(target, ast.Tuple) and isinstance(value, ast.Tuple):
                for key, item in zip(target.elts, value.elts):
                    if isinstance(key, ast.Name):
                        yield key.id, item


def stack(expr, names):
    """Resolve decoder IDs in extra=True calls. Options can vary at runtime."""
    if isinstance(expr, ast.Constant) and isinstance(expr.value, str):
        return expr.value
    if isinstance(expr, ast.Name) and expr.id in names:
        return stack(names[expr.id], names)
    if isinstance(expr, ast.JoinedStr):
        return "".join(stack(x, names) if isinstance(x, ast.Constant) else "?"
                       for x in expr.values)
    if isinstance(expr, ast.BinOp) and isinstance(expr.op, ast.Add):
        return stack(expr.left, names) + stack(expr.right, names)
    if isinstance(expr, ast.BinOp) and isinstance(expr.op, ast.Mod):
        return stack(expr.left, names)  # format the KeeLoq options
    if isinstance(expr, ast.Call) and getattr(expr.func, "attr", "") == "replace":
        return stack(expr.func.value, names)  # invert_rx on SBUS
    raise ValueError(f"unknown decoder stack at test/test.py:{expr.lineno}")


def chip_tests():
    sigrok = ast.parse(read("test/sigrok.py"))
    ps2 = next(n for n in sigrok.body if isinstance(n, ast.FunctionDef) and n.name == "ps2_frames")
    if not any(isinstance(n, ast.Call) and getattr(n.func, "attr", "") == "decode"
               for n in ast.walk(ps2)):
        raise ValueError("review the PS/2 decoder helper")
    tree = ast.parse(read("test/test.py"))
    funcs = {n.name: n for n in tree.body if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef))}
    tests = {k: n.lineno for k, n in funcs.items()
             if any(isinstance(d, ast.Call) and getattr(d.func, "attr", "") == "test"
                    for d in n.decorator_list)}
    helpers = collections.defaultdict(set)
    images = collections.defaultdict(set)
    decodes = collections.defaultdict(set)
    extra = collections.defaultdict(set)
    globals_ = dict(bindings(tree.body))
    for name, func in funcs.items():
        names = {**globals_, **dict(bindings(ast.walk(func)))}
        for call in ast.walk(func):
            if not isinstance(call, ast.Call):
                continue
            f = call.func
            if isinstance(f, ast.Name):
                if f.id in funcs:
                    helpers[name].add(f.id)
                if f.id == "firmware" and isinstance(call.args[0], ast.Constant):
                    images[name].add(call.args[0].value)
                continue
            if not isinstance(f, ast.Attribute):
                continue
            if f.attr == "ps2_frames" and getattr(f.value, "id", "") == "sigrok":
                decodes[name].add("sigrok.ps2_frames")
            if f.attr != "decode" or getattr(f.value, "id", "") == "can_check":
                continue
            decodes[name].add(name)
            if any(k.arg == "extra" and ast.literal_eval(k.value) for k in call.keywords):
                spec = stack(call.args[0], names)
                extra[name].update(part.split(":")[0] for part in spec.split(","))

    judged, extras, firmware = {}, {}, {}
    for test in tests:
        todo, seen = [test], set()
        while todo:
            name = todo.pop()
            seen.add(name)
            todo.extend(helpers[name] - seen)
        firmware[test] = set().union(*(images[n] for n in seen))
        found = set().union(*(decodes[n] for n in seen))
        if found:
            judged[test] = found
        ids = set().union(*(extra[n] for n in seen))
        if ids:
            extras[test] = ids
    return tests, judged, extras, firmware


# Short table titles whose spelling differs from the witnessing test.
# Use one test that actually loads the program. Other roles do not add specs.
WITNESS = {
    "UART": "uart_duplex", "SPI": "thirdparty_spi_flash", "I2C": "i2c",
    "JTAG": "thirdparty_jtag", "Arm SWD": "swd", "USB, low speed": "usb_get_descriptor",
    "1-Wire": "onewire_read_rom", "10BASE-T Ethernet": "ethernet", "PS/2": "ps2_keyboard",
    "RC-5 infrared": "rc5_infrared", "PWM, RC servo": "pwm", "Microwire": "microwire_eeprom",
    "RC-6 infrared": "rc6_on_chip", "Step and direction": "stepper_motor",
    "AM2302 / DHT22, DHT11": "dht22_sensor", "TLC5620 DAC": "tlc5620_dac",
    "Qi": "qi_on_chip", "EM4100": "em4100_on_chip", "Morse": "morse_on_chip",
    "XY2-100": "xy2_100", "Digital caliper data port": "caliper", "MIPI I3C, SDR": "i3c",
    "SAE J2716 SENT": "sent_sensor", "SAE J1850 VPW": "j1850_vpw",
    "Sony SIRC infrared": "sony_sirc", "SLE 4442 memory card": "sle4442_card",
    "Compact JTAG": "cjtag", "PJON over PJDL": "pjon_pjdl", "NXP LFAST with SIPI": "lfast_sipi",
    "MIL-STD-1553B": "mil1553", "ARINC 429": "arinc429", "ISO 7816-3 smart card": "iso7816",
    "SMPTE linear timecode": "ltc_timecode", "Apple Desktop Bus": "adb",
    "IEBus mode 2": "iebus", "Kaseikyo infrared": "kaseikyo",
    "Denon and Sharp infrared": "denon_sharp", "LEGO Power Functions IR": "lego_pf",
    "RC-MM infrared": "rc_mm", "FDX-B": "fdxb", "MFM floppy disk": "mfm",
    "BiSS-C": "bissc", "TI HDQ": "hdq", "WCH RVSWD": "rvswd", "Telink SWire": "swire",
    "FrSky PXX1": "pxx1",
}


def programs(firmware):
    table = "docs/protocols.md" if (ROOT / "docs/protocols.md").exists() else "README.md"
    titles = set()
    for _, (title, _, size, _) in rows(table, "Protocol | Role | Instructions"):
        if size == "no new firmware" or title in {
                "I2C to SPI", "RC-6, Qi, EM4100, Morse again",
                "ADXL345 accelerometer (SPI mode 3), ST25R3916 NFC reader (SPI mode 1)"}:
            continue
        titles.add(title.partition(" (")[0])
    # The table originally missed the repair after the blind CRC failure.
    if "| FrSky PXX1 |" in read("docs/firmware.md"):
        titles.add("FrSky PXX1")
    result = {}
    for title in sorted(titles):
        name = "test_" + WITNESS.get(title, re.sub(r"[- ]", "_", title.lower()))
        if not firmware.get(name) or any(not (ROOT / "test" / (img + ".hex")).is_file()
                                         for img in firmware[name]):
            raise ValueError(f"{title} lacks a tested firmware image in {name}")
        if name in result.values():
            raise ValueError(f"{title} reuses another protocol's witness {name}")
        result[title] = name
    return result


def devices(judged, extras):
    # Use coverage.py's classifications, checked against the actual stacks.
    found = COVERAGE["stacked_in_repo"]()
    made = COVERAGE["STACKED_MADE_BY"]
    devices = {}
    running = set()
    for _, (key, _, _, status, evidence) in rows("flex/COVERAGE.md", "Protocol (decoder id) | Stacked"):
        if status != "runs":
            continue
        did = key.strip("`")
        running.add(did)
        names = set(re.findall(r"`(test_\w+)`", evidence))
        if not names or names != set(found.get(did, ())) or not names <= judged.keys():
            raise ValueError(f"stale test evidence for {did} in COVERAGE.md")
        if made[did] == "host" and did not in {
                "usb_packet", "usb_request", "onewire_network", "sbus_futaba", "eeprom93xx"}:
            devices[did] = names
    if running != made.keys():
        raise ValueError(f"review stacked classifications for {sorted(running ^ made.keys())}")
    # These two use shared engines but their decoders read logic directly.
    for did in ("st7735", "sdq"):
        names = {test for test, ids in extras.items() if did in ids}
        if not names:
            raise ValueError(f"no chip test decodes {did}")
        devices[did] = names
    return devices


def blind_results():
    """Key the original pass tables by protocol, merging roles and judges."""
    first, rebuilds = {}, collections.defaultdict(dict)
    pilot = "flex/pilot/README.md"
    if "All nine passed the hidden test" not in read(pilot):
        raise ValueError("review the pilot verdicts")
    for line, row in rows(pilot, "Protocol | Full chip |"):
        first[row[0].split("`")[1]] = ("pilot", pilot, line)

    for stage, path, header, column in [
        ("round 1", "flex/RESULTS.md", "# | Protocol", 1),
        ("round 2", "flex/RESULTS2.md", "Protocol | Decoder", 1),
        ("2B", "flex/RESULTS2.md", "Protocol, role | Judge", 1),
        ("3A", "flex/RESULTS3.md", "Protocol | Decoder", 1),
        ("3B", "flex/RESULTS3.md", "Order | Receiver", 2),
    ]:
        for line, row in rows(path, header):
            if row[4] != "pass":
                continue
            raw = row[column] if stage == "round 1" else row[column].split("`")[1]
            did = COVERAGE["SAME_PROTOCOL"].get(raw, raw).lower()
            if stage.startswith("round"):
                first[did] = (stage, path, line)
            else:
                rebuilds[did].setdefault(stage, []).append((path, line))
    # Compare the primary results to the classifications used in CI.
    census = COVERAGE["CENSUS"]
    expected = {k: stage for k, (stage, verdict, _) in census.items()
                if verdict == "pass" and stage != "round 3"}
    if {k: v[0] for k, v in first.items()} != expected:
        raise ValueError("first passes disagree with coverage.py")
    if {k for k, v in rebuilds.items() if "3A" in v} != {
            k for k, (stage, verdict, _) in census.items() if stage == "round 3" and verdict == "pass"}:
        raise ValueError("round 3A passes disagree with coverage.py")
    return first, rebuilds


# The same protocol can appear as a table title, a decoder ID and a test name.
REBUILT = {
    "am230x": "AM2302 / DHT22, DHT11", "arinc429": "ARINC 429", "cec": "HDMI-CEC",
    "cjtag": "Compact JTAG", "ir_rc6": "RC-6 infrared", "ir_sirc": "Sony SIRC infrared",
    "lfast": "NXP LFAST with SIPI", "ltc": "SMPTE linear timecode", "pjdl": "PJON over PJDL",
    "ps2": "PS/2", "sae_j2716_sent": "SAE J2716 SENT", "sae_j1850_vpw": "SAE J1850 VPW",
    "sbus_futaba": "SBUS", "sle44xx": "SLE 4442 memory card", "tlc5620": "TLC5620 DAC",
    "caliper": "Digital caliper data port", "tdm_audio": "TDM audio",
}


def decoder_pins(extras):
    """Follow the installer from each decoder folder to its pinned source."""
    script = read("test/extra_decoders.sh")
    pins = dict(re.findall(r"^fetch (\w+) \S+ ([0-9a-f]{40})$", script, re.M))
    folders = dict(re.findall(r'copy_py ([\w-]+) "\$SRC/(\w+)', script))
    folders.update(re.findall(r"([\w-]+):(pr\d+)\b", script))
    folders.update((did, repo) for repo, did in re.findall(
        r'^cp (?:-r )?"\$SRC/(\w+)/.*?"\$OUT/([\w-]+)/?"$', script, re.M))
    if 'cp -r "$SRC/libsigrokdecode/decoders/." "$OUT/"' not in script:
        raise ValueError("review the sigrok installation")
    sigrok = {row[0].strip("`") for col in ("Catalogue", "Stacked")
              for _, row in rows("flex/COVERAGE.md", "Protocol (decoder id) | " + col)
              if "sigrok" in row[-3]}
    result = {}
    for did in set().union(*extras.values()):
        repo = folders.get(did)
        if not repo and COVERAGE["SAME_PROTOCOL"].get(did, did) in sigrok:
            repo = "libsigrokdecode"
        if repo not in pins:
            raise ValueError(f"no pinned decoder source for {did}")
        result[did] = (repo, pins[repo])
    return result


def extra_protocols(extras, own, shared):
    by_test = {test: title for title, test in own.items()}
    for did, names in shared.items():
        # The TPIU formatter can also carry ITM or ETMv3.
        for name in names:
            ids = {COVERAGE["SAME_PROTOCOL"].get(k, k) for k in extras.get(name, ())}
            if did in ids and (did != "arm_tpiu" or name == "test_arm_tpiu"):
                by_test[name] = did
    by_test.update(test_rc5_irmp="RC-5 infrared", test_sirc_irmp="Sony SIRC infrared")
    result = collections.defaultdict(dict)
    for name, ids in extras.items():
        result[by_test[name]][name] = ids
    return result


def generate(packaged):
    tests, judged, extras, firmware = chip_tests()
    own, shared = programs(firmware), devices(judged, extras)
    first, rebuilds = blind_results()
    pins = decoder_pins(extras)
    extra = extra_protocols(extras, own, shared)
    contents = ["# Protocol and test counts", "",
                "Run `python3 flex/counts.py` to regenerate this file or add `--check` to check it.",
                "These lists trace static test paths and published results. They do not rerun the chip.",
                "Test links go to `test/test.py`. Image names refer to `test/*.hex`.", ""]
    out = []

    def section(title, rule, header, members):
        anchor = title.lower().replace(" ", "-")
        contents.append(f"- [{title}](#{anchor}-{len(members)}) ({len(members)})")
        out.extend([f"## {title} ({len(members)})", "", rule, "",
                    "| " + " | ".join(header) + " |", "|" + "---|" * len(header)])
        out.extend("| " + " | ".join(row) + " |" for row in members)
        out.append("")

    def links(names):
        return ", ".join(f"[`{name}`](../test/test.py#L{tests[name]})" for name in sorted(names))

    def codes(names):
        return ", ".join(f"`{name}`" for name in sorted(names))

    def evidence(label, path, line):
        return f"[{label}](../{path}#L{line})"

    programs_list = [(title, links([name]), codes(firmware[name])) for title, name in own.items()]
    devices_list = [(did, links(names)) for did, names in sorted(shared.items())]
    blind_list = [(did, evidence(*source)) for did, source in sorted(first.items())]
    tested = [(title, "dedicated", test) for title, test, _ in programs_list]
    blind = [(did, "blind", source) for did, source in blind_list]
    devices_list_all = [(did, "shared", test) for did, test in devices_list]
    header = ["Protocol", "Program", "Test or result"]
    section("Protocols with their own program",
            "Combine the dedicated chip programs with the first blind passes. "
            "A later rebuild adds no specification. The pilot's ST7735 has its own program "
            "even though its later chip test uses SPI.", header, tested + blind)
    section("Dedicated programs in chip tests",
            "Count each specification once in the protocol table (`docs/protocols.md`, formerly "
            "`README.md`). Merge SPI and I2C roles. Skip the bridge, repeat senders, shared engines "
            "and SPI mode variants. Include FrSky PXX1 from [the firmware list](../docs/firmware.md) "
            "after its failed blind attempt. Each row gives one witness.",
            ["Protocol", "Chip test", "Loaded images"], programs_list)
    stages = collections.Counter(source[0] for source in first.values())
    section("Protocols first written blind",
            f"Count {stages['pilot']} full-chip pilot passes, {stages['round 1']} round 1 passes "
            f"and {stages['round 2']} round 2 Part A passes by decoder ID. "
            "Use the original results. The other draws repeat protocols already tested.",
            ["Protocol", "Passing result"], blind_list)

    titles = {title.lower(): title for title in own}
    rebuilt = {did: REBUILT.get(did, titles.get(did, did)) for did in rebuilds}
    unmatched = set(rebuilt.values()) - own.keys() - shared.keys() - first.keys()
    if unmatched:
        raise ValueError(f"unmatched rebuilds: {unmatched}")
    round3 = {title for did, title in rebuilt.items() if "3A" in rebuilds[did]}
    section("Dedicated chip protocols also rebuilt blind",
            f"Count a protocol once across rounds 2B, 3A and 3B. Of {len(round3)} passes in 3A, "
            f"{len(round3 & own.keys())} have dedicated chip programs. "
            f"[SDQ](../flex/RESULTS3.md#L{rebuilds['sdq']['3A'][0][1]}) uses 1-Wire in "
            f"{links(shared['sdq'])}. Counting its first dedicated program as blind instead "
            f"would give {len(first) + 1} blind and {len(first) + len(own) + 1} overall.",
            ["Protocol", "Chip test", "Blind passes"],
            [(title, links([own[title]]), ", ".join(evidence(stage, *source)
              for stage, sources in rebuilds[did].items() for source in sources))
             for did, title in sorted(rebuilt.items()) if title in own])

    section("Protocols in chip tests",
            "Combine dedicated programs and shared-engine tests. Exclude blind-only evidence.",
            header, tested + devices_list_all)
    added = {"a7105", "ufcs", "arm_etmv3", "ook_oregon"} & shared.keys()
    section("Device protocols on shared engines",
            "Start with host-framed rows in [COVERAGE.md](COVERAGE.md). Fold USB packets and "
            "requests into USB, the 1-Wire network into 1-Wire and SBUS into its own transmitter. "
            "Count the 93C46 with Microwire as in commit `2d71b2e`. Include SDQ and ST7735 "
            "whose decoders read pins. The SPI mode variants serve ADXL345 and ST25R3916 "
            "as in `fc82681`. Counting `eeprom93xx` separately in "
            f"{links(['test_microwire_eeprom'])} gives {len(shared) + 1} devices and "
            f"{len(own) + len(shared) + 1} chip protocols.\n\n"
            f"Commit `ba5ac13` added {codes(added)}. Without those tests the list has "
            f"{len(shared) - len(added)} devices.",
            ["Decoder ID", "Chip tests"], devices_list)

    groups = collections.Counter()
    missing, available = [], []
    renamed = set()
    for title, calls in sorted(extra.items()):
        ids = set().union(*calls.values())
        absent = ids - packaged
        if not absent:
            available.append((title, links(calls), codes(ids), codes({pins[i][1][:8] for i in ids})))
            continue
        if all(COVERAGE["SAME_PROTOCOL"].get(did, did) in packaged for did in absent):
            renamed.add(title)
        repos = {pins[did][0] for did in absent}
        group = ("sigrok PR" if any(r.startswith("pr") for r in repos) else
                 "DSView" if "dsview" in repos else
                 "newer sigrok" if "libsigrokdecode" in repos else "other")
        groups[group] += 1
        sources = ", ".join(f"`{did}` ({pins[did][0]} `{pins[did][1][:8]}`)" for did in sorted(absent))
        missing.append((title, group, links(calls), sources))
    summary = ", ".join(f"{n} {group}" for group, n in sorted(groups.items()))
    # RC-5 has its own packaged decoder and is also judged through IRMP.
    alternatives = renamed.copy()
    if "ir_rc5" in packaged and "RC-5 infrared" in extra:
        alternatives.add("RC-5 infrared")
    section("Protocols using a decoder ID absent from the package",
            "Count each protocol with at least one `extra=True` decoder ID outside the "
            "[libsigrokdecode 0.5.3 inventory](sigrok-0.5.3.txt). The inventory matches the "
            f"{len(packaged)} IDs listed by `sigrok-cli -L` on version 0.7.2. Match decoder folders to "
            "[installer pins](../test/extra_decoders.sh). Count a second judge once and "
            "assign dual sources to the sigrok pull request first. DCC and RailCom share a "
            f"decoder. IRMP reads several formats. The split is {summary}.\n\n"
            f"Treating `max72xx` as the packaged `max7219` under another name gives "
            f"{len(missing) - len(renamed)}. Excluding RC-5 as well gives "
            f"{len(missing) - len(alternatives)}. Its {links([own['RC-5 infrared']])} "
            "uses the packaged `ir_rc5` alongside the separate IRMP test.",
            ["Protocol", "Source", "Chip tests", "Absent IDs and source commits"], missing)
    section("Extra decoder calls with only packaged IDs",
            f"Counting any pinned copy gives {len(extra)} protocols in {len(extras)} tests. "
            "The following protocols use IDs the package also ships. Versions can differ.",
            ["Protocol", "Chip tests", "IDs in the stack", "Source commit"], available)
    section("Chip tests using an outside decoder",
            "Follow calls to Trace.decode and [sigrok.ps2_frames](../test/sigrok.py), "
            "including helpers and the on-chip capture. Exclude the local CAN checker.",
            ["Chip test", "Decoder call in"],
            [(links([test]), codes({"test body" if n == test else n for n in judged[test]}))
             for test in tests if test in judged])
    section("Chip tests",
            "Count functions decorated with `@cocotb.test` once, regardless of roles or decoders.",
            ["Chip test", "Outside decoder"],
            [(links([test]), "yes" if test in judged else "no") for test in tests])
    return "\n".join(contents + [""] + out)


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--check", nargs="?", const=OUTPUT, type=Path, help="compare with COUNTS.md or FILE")
    ap.add_argument("--cli", help="also verify the decoder inventory against this 0.5.3 directory")
    args = ap.parse_args()
    packaged = set(PACKAGE.read_text(encoding="utf-8").splitlines())
    if args.cli:
        installed = set(COVERAGE["decoders"](args.cli, "sigrok"))
        if sorted(installed) != PACKAGE.read_text(encoding="utf-8").splitlines():
            sys.exit(f"decoder inventory differs: {sorted(installed ^ packaged)}")
    text = generate(packaged)
    if args.check:
        if not args.check.is_file() or args.check.read_bytes() != text.encode():
            sys.exit(f"{args.check} is stale. Run python3 flex/counts.py")
    else:
        OUTPUT.write_text(text, encoding="utf-8")
    print("\n".join(line[3:] for line in text.splitlines() if line.startswith("## ")))


if __name__ == "__main__":
    main()
