"""Gate, plan, shard, and validate scorecard runs. Smoke by default."""
import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from datetime import datetime, timezone
from time import monotonic

from classify import verdict
from plan import ADDENDUM, BITS, ROUND1, ROUND2, plan, select
from verify import FALLBACK, check_point, results

ROOT = Path(__file__).resolve().parent
BUILD = ROOT / "build"


def load(path):
    return json.loads(path.read_text())


def save(path, obj):
    path.write_text(json.dumps(obj, separators=(",", ":")) + "\n")


def simulate(rx, label, job):
    directory = BUILD / f"{rx}-{label}"
    directory.mkdir(parents=True, exist_ok=True)
    for old in directory.glob("*.json"):
        old.unlink()
    save(directory / "job.json", job)
    log = directory / "sim.log"
    with log.open("w") as out:
        result = subprocess.run(["make", "-s", f"RX={rx}", f"SIM_BUILD={directory}",
                                 f"JOB_DIR={directory}", f"BIT={job['bit']}"], cwd=ROOT, stdout=out, stderr=subprocess.STDOUT)
    if result.returncode:
        raise RuntimeError(f"{rx} simulation failed, see {log}")
    return directory


def gate(rx, reuse):
    target = results(rx) / rx
    target.mkdir(parents=True, exist_ok=True)
    for bit in ([40, 80] if rx in FALLBACK else [BITS[rx]]):
        path = target / f"gate-{bit}.json"
        if not reuse:
            start = monotonic()
            directory = simulate(rx, f"gate-{bit}", dict(bit=bit, gate=True))
            record = load(directory / "gate.json")
            record["seconds"] = round(monotonic() - start, 4)
            save(path, record)
        record = load(path)
        frames = record["frames"]
        if len(frames) == 10 and all(verdict(rx, f, record["expected"]) == "no effect" for f in frames):
            rows = plan(rx, frames[-1], bit)
            save(target / "plan.json", rows)
            print(rx, "clean 10/10", len(rows), "positions", flush=True)
            return bit, rows, record["seconds"]
        print(rx, "failed gate at", bit, "cycles. Record in deviation log.", flush=True)
    raise RuntimeError(f"drop {rx}, failed clean gate")


def batch(rx, bit, rows, points, index):
    start = monotonic()
    times = []
    while points:
        directory = simulate(rx, index, dict(gate=False, bit=bit, plan=rows, points=points))
        for i, (fault, pos) in enumerate(points):
            path = directory / f"{fault}-{pos:03}.json"
            r = load(path)
            assert (r["receiver"], r["position"], r["fault"]) == (rx, pos, fault)
            assert r["bit"] == bit
            shutil.copyfile(path, results(rx) / rx / path.name)
            check_point(r, rows)
            times.append(r["seconds"])
            print(rx, fault, pos, r["outcome"], r["seconds"], flush=True)
            if r["outcome"] == "receiver hung":
                break
        points = points[i + 1:]
    return rx, dict(seconds=round(monotonic() - start, 4), points=len(times), body=sum(times))


def main():
    if not __debug__:
        raise SystemExit("Scorecard runs require Python assertions")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--receivers", nargs="+", choices=BITS, default=list(ROUND1),
                        help="all from round 1 or all from round 2; default round 1")
    parser.add_argument("--jobs", type=int, default=max(1, (os.cpu_count() or 3) - 2))
    parser.add_argument("--batch", type=int, help="default 1 for USB, 4 elsewhere")
    parser.add_argument("--reuse-gate", action="store_true")
    parser.add_argument("--gate-only", action="store_true")
    parser.add_argument("--full", action="store_true", help="all reachable points, including nulls")
    args = parser.parse_args()
    if not 1 <= args.jobs <= max(1, (os.cpu_count() or 3) - 2) or (args.batch is not None and args.batch < 1):
        parser.error("use positive sizes and leave two CPUs free")
    if len(set(args.receivers)) != len(args.receivers):
        parser.error("duplicate receiver")
    if len({rx in ROUND1 for rx in args.receivers}) != 1:
        parser.error("run round 1 and round 2 receivers separately")
    if set(args.receivers) & set(ADDENDUM) and len(args.receivers) > 1:
        parser.error("run a receiver added later on its own")
    # A later addition keeps its own run summary and tool versions.
    suffix = f"-{args.receivers[0]}" if args.receivers[0] in ADDENDUM else ""
    RESULTS = results(args.receivers[0])
    RESULTS.mkdir(exist_ok=True)
    subprocess.run([sys.executable, str(ROOT.parent / "test" / "tool_versions.py"),
                    str(RESULTS / f"versions{suffix}.json")], check=True)
    started, start = datetime.now(timezone.utc), monotonic()
    with ThreadPoolExecutor(args.jobs) as pool:
        gates = {rx: pool.submit(gate, rx, args.reuse_gate) for rx in args.receivers}
        configs = {rx: f.result() for rx, f in gates.items()}
        if args.gate_only:
            return
        tasks, stats = [], {}
        for rx, (bit, rows, seconds) in configs.items():
            points = list(select(rx, rows, args.full))
            stats[rx] = dict(gate=seconds, jobs=args.jobs, full=args.full, batches=[])
            size = args.batch or (1 if rx == "usb" else 4)
            for i in range(0, len(points), size):
                tasks.append(pool.submit(batch, rx, bit, rows, points[i:i + size], i))
        for task in as_completed(tasks):
            rx, info = task.result()
            stats[rx]["batches"].append(info)
        for rx, info in stats.items():
            save(RESULTS / rx / "timing.json", info)
            batches = info["batches"]
            print(rx, "worker seconds per point",
                  round(sum(x["seconds"] for x in batches) / sum(x["points"] for x in batches), 2))
    save(RESULTS / f"run{suffix}.json", dict(
        started=started.isoformat(timespec="seconds"),
        elapsed_seconds=round(monotonic() - start, 1),
        cpus=os.cpu_count(), jobs=args.jobs, full=args.full,
        receivers=args.receivers))


if __name__ == "__main__":
    main()
