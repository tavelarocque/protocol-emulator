#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Run blind census firmware hand-ins on the actual Hardcaml RTL (or post-layout
gate netlist) through the chip's SPI slave port, and compare their pin output
cycle-for-cycle against the reference model (pe_sim / playground JS model).

Usage:
  python3 flex/run_on_chip.py [--gates] [--all] [PROTOCOL ...]

By default runs a fast, high-signal batch spanning Round 1 and Round 2 Part A.
Set PE_SIM to a native pe_sim binary if available; otherwise uses the exact
reference model and assembler embedded in docs/playground.html (via node).
"""

import argparse
import json
import os
import re
import shlex
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEST_DIR = os.path.join(ROOT, "test")

# Default representative batch: TX-only blind programs from Round 1 and Part A
# covering side-set, clkdiv, CRC, multi-page, open-drain, and stimulus inputs.
# Each entry is (name, round_dir, tx_words, stimulus_lines, cycles).
CASES = {
    # --- Round 1 (flex/census/<name>/full/) ---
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
    "seven_segment": (
        "flex/census/seven_segment/full",
        [0x0102, 0x0304],
        [],
        15_000,
    ),
    "maple_bus": (
        "flex/census/maple_bus/full",
        [0x0001, 0x0000, 0x0020, 0x0001],
        [],
        35_000,
    ),
    "em4305": (
        "flex/census/em4305/full",
        [0x0001, 0xA55A],
        [],
        40_000,
    ),
    "t55xx": (
        "flex/census/t55xx/full",
        [0x0001, 0x1234, 0x5678],
        [],
        40_000,
    ),
    "flexray": (
        "flex/census/flexray/full",
        [0x0001, 0x0002, 0x0002, 0x1234, 0x5678],
        [],
        30_000,
    ),
    "ac97": (
        "flex/census/ac97/full",
        [0x0102, 0x0808, 0x1234, 0xEDCB],
        [(0, 0x00)] + [(200 + 4 * k + o, v) for k in range(320) for o, v in ((0, 1), (2, 0))],
        1_800,
    ),
    # --- Round 2 Part A (flex/census2/<name>/handin/) ---
    "st7789": (
        "flex/census2/st7789/handin",
        [0x002A, 0x0100, 0x0100, 0x0100, 0x01EF],
        [],
        10_000,
    ),
    "qspi": (
        "flex/census2/qspi/handin",
        [0x0004, 0x00EB, 0x0012, 0x0034, 0x0056],
        [],
        10_000,
    ),
    "can_fd": (
        "flex/census2/can_fd/handin",
        [0x0123, 0x0002, 0xA55A],
        [],
        35_000,
    ),
    "mipi_dsi": (
        "flex/census2/mipi_dsi/handin",
        [0x0005, 0x0029, 0x0000],
        [],
        30_000,
    ),
}

DEFAULT_BATCH = [
    "ook",
    "rc_encode",
    "seven_segment",
    "maple_bus",
    "flexray",
    "ac97",
    "st7789",
    "qspi",
    "can_fd",
    "mipi_dsi",
]


def parse_run_args(path):
    """Parse run_args.txt (-config k=v,... and -mode P=pp|od|in)."""
    tokens = shlex.split(open(path).read())
    config, modes = {}, {}
    i = 0
    while i < len(tokens):
        flag = tokens[i]
        val = tokens[i + 1]
        if flag.startswith("-c"):
            for kv in val.split(","):
                kv = kv.strip()
                if not kv:
                    continue
                k, v = kv.split("=", 1)
                config[k.strip()] = int(v.strip(), 0)
        elif flag.startswith("-m"):
            p, m = val.split("=", 1)
            modes[int(p.strip())] = m.strip().lower()
        i += 2
    return config, modes


def extract_playground_js(tmpdir):
    """Extract the embedded peModel JS bundle from docs/playground.html."""
    html = open(os.path.join(ROOT, "docs", "playground.html")).read()
    scripts = re.findall(r"<script>(.*?)</script>", html, re.S)
    js_path = os.path.join(tmpdir, "pe_js.js")
    with open(js_path, "w") as f:
        f.write(scripts[0])
    return js_path


def run_reference_js(js_path, source_text, config_str, modes_list, tx, stimulus, cycles):
    """Assemble and run via the exact JS reference model from docs/playground.html."""
    driver = r"""
const fs = require("fs");
const job = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
const pe = require(job.js_path).peModel;
const asm = pe.assemble(job.source);
if (!asm.ok) { console.error("ASM FAIL:", asm.message); process.exit(1); }
const run = pe.run({
  threads: [{ source: job.source, config: job.config, tx: job.tx }],
  modes: job.modes,
  cycles: job.cycles,
  inputs: "0xFF",
  stimulus: job.stimulus,
  bypass: "0",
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
                "source": source_text,
                "config": config_str,
                "modes": modes_list,
                "tx": tx_text,
                "stimulus": stim_text,
                "cycles": cycles,
                "out_path": job_out,
            }, f)
        r = subprocess.run(["node", "-e", driver, job_in], capture_output=True, text=True)
        if r.returncode != 0:
            raise RuntimeError(f"reference JS failed: {r.stderr.strip()}")
        res = json.load(open(job_out))
        return res["words"], res["output"]


def pins_lines(text):
    return [l.strip() for l in text.splitlines() if l.strip().startswith("pins ")]


def first_diff(a, b):
    for i in range(max(len(a), len(b))):
        la = a[i] if i < len(a) else "<EOF>"
        lb = b[i] if i < len(b) else "<EOF>"
        if la != lb:
            return f"event {i}: model={la!r}, chip={lb!r}"
    return "none"


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--gates", action="store_true", help="run on post-layout gate netlist (GATES=yes)")
    ap.add_argument("--all", action="store_true", help="run all configured census protocols")
    ap.add_argument("protocols", nargs="*", help="specific protocol names to run")
    args = ap.parse_args()

    names = args.protocols or (list(CASES.keys()) if args.all else DEFAULT_BATCH)
    unknown = [n for n in names if n not in CASES]
    if unknown:
        sys.exit(f"unknown protocol(s): {unknown} (available: {list(CASES.keys())})")

    target = "post-layout gate netlist" if args.gates else "Hardcaml RTL"
    print(f"Running {len(names)} blind census programs on {target} (via SPI + packet buffer):")

    failures = 0
    rows = []
    with tempfile.TemporaryDirectory(prefix="census-chip-") as tmp:
        js_path = extract_playground_js(tmp)
        for name in names:
            rel_dir, tx, stimulus, cycles = CASES[name]
            folder = os.path.join(ROOT, rel_dir)
            s_file = os.path.join(folder, f"{name}.s")
            args_file = os.path.join(folder, "run_args.txt")
            source_text = open(s_file).read()
            config, modes = parse_run_args(args_file)
            config_str = ",".join(f"{k}={v}" for k, v in config.items())
            modes_list = [f"{p}={m}" for p, m in sorted(modes.items())]

            words, model_out = run_reference_js(
                js_path, source_text, config_str, modes_list, tx, stimulus, cycles
            )
            model_pins = pins_lines(model_out)

            job_file = os.path.join(tmp, f"{name}.json")
            chip_out_file = os.path.join(tmp, f"{name}.out")
            with open(job_file, "w") as f:
                json.dump({
                    "name": name,
                    "words": words,
                    "config": config,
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
                print(f"  {name:15s} FAIL (cocotb error)")
                for line in msg:
                    print(f"    {line}")
                rows.append((name, len(words), cycles, 0, "ERROR"))
                continue

            chip_pins = pins_lines(open(chip_out_file).read())
            if chip_pins == model_pins:
                print(f"  {name:15s} PASS  {len(words):3d} words  {cycles:6d} cycles  {len(chip_pins):5d} pin events (exact match)")
                rows.append((name, len(words), cycles, len(chip_pins), "PASS"))
            else:
                failures += 1
                diff = first_diff(model_pins, chip_pins)
                print(f"  {name:15s} FAIL  {diff}")
                rows.append((name, len(words), cycles, len(chip_pins), f"MISMATCH ({diff})"))

    summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary_path:
        with open(summary_path, "a") as f:
            f.write(f"### Blind census firmware on {target}\n\n")
            f.write("| Protocol | Words | Cycles | Pin events | Result |\n")
            f.write("|---|---:|---:|---:|---|\n")
            for name, w, cyc, ev, status in rows:
                f.write(f"| `{name}` | {w} | {cyc} | {ev} | {status} |\n")

    print(f"\nSummary: {len(names) - failures}/{len(names)} exact cycle-for-cycle matches on {target}.")
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
