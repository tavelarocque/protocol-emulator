"""Run from the repository root with WORK set. See ../RETIMED40.md."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from copy import deepcopy
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.dont_write_bytecode = True
sys.path.insert(0, str(HERE.parent / "rejudge40"))
import rejudge40 as r

WORK = Path(os.environ["WORK"]).resolve()
CURRENT = ROOT / "_build/default/bin/pe_sim.exe"
CASES = {case[2]: case for case in r.CASES}
PLANS = json.loads((r.HERE / "plans.json").read_text())
BASELINE = {row["name"]: row["tier1"] for row in
            json.loads((r.HERE / "out/results.json").read_text())}
CONTROLS = ("flexray", "qspi", "cjtag")
# Task-rate schedules omitted for hand-ins ineligible for the old Tier 2.
# Keep common physical limits, cycle offsets and decoder settings from the plan.
SCHEDULE = {
    "can_fd": {"NB": "80", "DB": "20", "NSP": "64", "DSP": "16"},
    "fsi": {"PERIOD": "16", "HALF": "8"},
    "mipi_rffe": {"T": "16", "HIGH": "8"},
    "spacewire": {"BIT": "4"},
    "xy2_100": {"BIT": "20", "HIGH_MIN, HIGH_MAX": "8, 12", "LOW_MIN, LOW_MAX": "8, 12"},
    "lfast": {"BIT": "8", "GAP_MIN": "160"},
    "cjtag": {"SLOT": "40", "HALF": "20"},
}
# Replace the first occurrence in executable source, never a judge.
FAULT = {
    "fsi": ("set x, 23 ", "set x, 22 "),
    "spdif": ("set y, 26", "set y, 25"),
    "can_fd": ("jmp W [8]", "jmp W [7]"),
    "cjtag": ("set x, 12", "set x, 13"),
    "mipi_rffe": ("set x, 8 ", "set x, 7 "),
    "spacewire": ("set pins, 2 [3]", "set pins, 2 [2]"),
    "flexray": ("set pins, 1 [7]", "set pins, 1 [6]"),
    "ac97": ("set x, 28", "set x, 27"),
    "qspi": ("set x, 17", "set x, 21"),
    "usb_pd": ("set x, 22", "set x, 28"),
    "lfast": ("set pins, 1 [7]", "set pins, 1 [6]"),
    "xy2_100": ("mov pins, null", "mov pins, x"),
    "dshot": ("nop [8]", "nop [5]"),
}


def redact(s):
    return (s.replace(sys.executable, "$PYTHON").replace(str(r.S), "$WORK")
            .replace(str(WORK), "$WORK").replace(str(ROOT), "$REPO")
            .replace(r.OLD, "$OLD")
            .replace("\u2014", "-"))


def run(name, mode, output):
    case = CASES[name]
    rd, folder, _ = case
    stage = "tier1" if mode == "control" else "tier2"
    plan = deepcopy(PLANS[name])
    if stage == "tier2":
        plan["tier2"].update(SCHEDULE.get(name, {}))
        # DShot's original 2 -> 2 no-op referred to the old run_args.
        if name == "dshot":
            assert plan["config"] == ["clkdiv", 2, 2]
            plan["config"] = None
    source = WORK / "repo/flex" / folder / name
    handin = "full" if rd == "1" else "handin"
    dest = output / name
    dest.mkdir(parents=True, exist_ok=True)
    sim = r.S / "bin" / ("pe_sim_r3" if rd.startswith("3") else "pe_sim_r12")
    with tempfile.TemporaryDirectory(dir=WORK / "tmp") as temp:
        root = Path(temp)
        task = root / "flex" / folder / name
        kit = task / handin
        # Only run acceptance. The old-clock self-test fixtures are separate.
        shutil.copytree(source / "hidden", task / "hidden",
                        ignore=shutil.ignore_patterns("selftest.py"))
        if r.sha(task / "hidden/accept.py") != r.sha(ROOT / "flex" / folder / name / "hidden/accept.py"):
            raise ValueError(f"{name} judge mismatch")
        shutil.copy(source / "TASK.md", task)
        if not rd.startswith("3"):
            isa = root / "flex/census2/isa.md"
            isa.parent.mkdir(exist_ok=True)
            shutil.copy(WORK / "repo/flex/census2/isa.md", isa)
        shutil.copytree(source / handin, kit)
        if mode != "control":
            for path in kit.glob("*.s"):
                path.unlink()
            for path in [*sorted((HERE / name).glob("*.s")), HERE / name / "run_args.txt"]:
                shutil.copy(path, kit)
            if not (kit / (name + ".s")).is_file():
                raise ValueError(f"{name} missing program")
        if mode == "negative":
            path = kit / (name + ".s")
            old, new = FAULT[name]
            lines = path.read_text().splitlines(True)
            for i, line in enumerate(lines):
                if old in line.split(";")[0]:
                    lines[i] = line.replace(old, new, 1)
                    break
            else:
                raise ValueError(f"{name} missing fault site")
            path.write_text("".join(lines))
        images = {}
        sources = [] if mode == "trace" else sorted(kit.glob("*.s"))
        for path in sources:
            words = subprocess.check_output([sim, "asm", path], text=True).splitlines()
            if not 0 < len(words) <= 256:
                raise ValueError(path.name)
            images[path.name] = dict(length=len(words), source=r.sha(path),
                                     image=hashlib.sha256(bytes.fromhex("".join(words))).hexdigest())
        res = r.judge(root, root, case, stage, plan)
        if mode == "trace":
            if res["result"] != "pass":
                raise ValueError(f"{name} trace replay failed")
            digests = (r.S / (name + ".sha256")).read_text().splitlines()
            count = sum((root / name / x["log"]).read_text().count("): PASS")
                        for x in res["runs"])
            if len(digests) != count or not count:
                raise ValueError(f"{name} incomplete trace comparison")
            (dest / "trace.sha256").write_text("\n".join(digests) + "\n")
            return
        for file in (root / name).glob("*.log"):
            log = re.sub(r'\$WORK/tmp/[^/]+/kits/', '$WORK/tmp/$RUN/kits/', redact(file.read_text()))
            (dest / file.name.replace(stage, mode)).write_text(log)
        diff = redact((root / name / res["diff"]).read_text())
        diff = re.sub(r"^ $", "", diff, flags=re.MULTILINE)
        if mode in ("control", "full"):
            (dest / (mode + ".diff")).write_text(diff)
        elif diff != (dest / "full.diff").read_text():
            raise ValueError(f"{name} judge changed")
        if mode == "control" and res["runs"] != BASELINE[name]["runs"]:
            raise SystemExit(f"STOP: {name} Tier 1 mismatch")
        for row in res["runs"]:
            row["log"] = row["log"].replace(stage, mode)
            if row["last_line"] not in ("ACCEPT PASS", "ACCEPT FAIL"):
                raise ValueError(f"{name} invalid run {row}")
        record = dict(simulator=r.sha(sim), images=images, args=r.sha(kit / "run_args.txt"),
                      runs=res["runs"], result=res["result"])
        if mode == "negative":
            record["fault"] = FAULT[name]
            if any(x["last_line"] != "ACCEPT FAIL" or x["exit_status"] != 1 for x in res["runs"]):
                raise ValueError(f"{name} negative was not rejected")
        if mode == "current":
            full = json.loads((dest / "full.json").read_text())
            record["same_output"] = all((dest / x["log"]).read_bytes() ==
                (dest / x["log"].replace("current", "full")).read_bytes() for x in res["runs"])
            if images != full["images"] or not record["same_output"]:
                raise ValueError(f"{name} current mismatch")
        r.save(dest / (mode + ".json"), record)
        return res["result"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("names", nargs="*")
    parser.add_argument("--out", type=Path, default=HERE / "out")
    parser.add_argument("--jobs", type=int, choices=range(1, 7), default=4)
    args = parser.parse_args()
    output = args.out.resolve()
    output.mkdir(exist_ok=True, parents=True)
    subprocess.run([sys.executable, ROOT / "test/tool_versions.py", output / "versions.json"], check=True)
    r.S = WORK
    if r.prepare() != json.loads((r.HERE / "out/simulators.json").read_text()):
        raise SystemExit("Simulator mismatch")
    if r.sha(r.HERE / "plans.json") != json.loads((r.HERE / "out/plan-hashes.json").read_text())["plans.json"]:
        raise SystemExit("Plan mismatch")
    names = args.names or [n for n in CASES if n in FAULT]
    if len(set(names)) != len(names) or set(names) - FAULT.keys():
        parser.error("Choose distinct protocols from " + ", ".join(FAULT))
    for name in CONTROLS:
        run(name, "control", output)
    with ThreadPoolExecutor(args.jobs) as pool:
        results = list(pool.map(lambda n: run(n, "full", output), names))
        if any(result != "pass" for result in results):
            raise SystemExit("Full rate not reached. Check the full logs.")
        list(pool.map(lambda n: run(n, "negative", output), names))
        # Give the unchanged harness its usual bin names in a private view.
        with tempfile.TemporaryDirectory(dir=WORK / "tmp") as temp:
            r.S = Path(temp)
            (r.S / "bin").mkdir()
            (r.S / "tmp").mkdir()
            for binary in ("pe_sim_r12", "pe_sim_r3"):
                (r.S / "bin" / binary).symlink_to(CURRENT)
            for folder in ("decoders", "extra_decoders", "packaged"):
                (r.S / folder).symlink_to(WORK / folder)
            list(pool.map(lambda n: run(n, "current", output), names))

            # Separate diagnostic rerun. Feed the same inputs to both
            # binaries, serially, and compare every byte of simulator stdout.
            os.environ.update(TRACE_DIR=temp, CURRENT_SIM=str(CURRENT), WORK=str(WORK))
            for binary in ("pe_sim_r12", "pe_sim_r3"):
                launcher = r.S / "bin" / binary
                launcher.unlink()
                launcher.write_text(f"#!{sys.executable}\nPINNED = {binary!r}\n"
                                    + (HERE / "compare.py").read_text())
                launcher.chmod(0o755)
            list(pool.map(lambda n: run(n, "trace", output), names))


if __name__ == "__main__":
    main()
