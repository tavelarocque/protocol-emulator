"""Audit saved runs without starting a simulator. Report only complete sets."""
import argparse
from collections import Counter
from pathlib import Path
import json

from classify import classify, verdict
from plan import BITS, FAULTS, check_window, edges, plan, select

RESULTS = Path(__file__).resolve().parent / "results"
FIRED = dict(armed=False, active=False, fired=True, overlap=False, remaining=0)


def read(path):
    return json.loads(path.read_text())


def check_point(record, rows):
    rx, pos, fault = record["receiver"], record["position"], record["fault"]
    settings = record["settings"]
    assert record["status"] == FIRED
    assert settings == rows[pos][fault]
    assert classify(record) == record["outcome"]
    if fault == "null":
        assert record["outcome"] == "no effect"
    for frame in (record["clean"], record["followup"]):
        assert all(v >> 9 == (v >> 8 & 1) for _, v in frame["wire"])
    armed = record["armed"]
    t = check_window(armed, settings)
    wire = armed["wire"]
    origin = edges(wire, 4, True)[1] if rx == "usb" else edges(wire, 512)[0]
    assert t - origin == rows[pos]["start"] - rows[0]["start"]
    if rx == "usb":
        # Check both rails during the driven DATA0 interval, including EOP.
        reference = record["clean"]["wire"]
        base = edges(reference, 4, True)[1]
        for i in range(len(rows) * record["bit"]):
            expected = next(v for u, v in reversed(reference) if u <= base + i)
            actual = next(v for u, v in reversed(wire) if u <= origin + i)
            inversion = t <= origin + i < t + settings["length"]
            assert ((expected ^ actual) & 3) == int(inversion)


def audit(rx, full):
    root = RESULTS / rx
    timing = read(root / "timing.json")
    assert timing["full"] == full, f"{rx}: wrong run type"
    bit = BITS[rx]
    gate = read(root / f"gate-{bit}.json")
    if len(gate["frames"]) < 10 or gate["frames"][-1]["outcome"] != "no effect":
        assert rx in ("can", "uart")
        bit = 80
        gate = read(root / "gate-80.json")
    assert gate["receiver"] == rx and gate["bit"] == bit
    assert len(gate["frames"]) == 10
    for f in gate["frames"]:
        assert verdict(rx, f, gate["expected"]) == f["outcome"] == "no effect"
        if rx == "usb":
            assert f["host"]["descriptor"] == gate["expected"]["descriptor"]
        if rx == "sbus":
            channels = [992, 1500, 172, 992, 1811, 172, 992, 992, 1200, 800] + [992] * 6
            assert f["channels"] == ["0x0f", *map(str, channels), "0", "0", "0", "0", "0x00"]
    rows = plan(rx, gate["frames"][-1], bit)
    assert rows == read(root / "plan.json")
    outcomes = {key: Counter() for key in FAULTS}
    points = list(select(rx, rows, full))
    for fault, pos in points:
        record = read(root / f"{fault}-{pos:03}.json")
        assert (record["receiver"], record["bit"], record["fault"], record["position"]) == (rx, bit, fault, pos)
        assert record["expected"] == gate["expected"]
        check_point(record, rows)
        outcomes[fault][record["outcome"]] += 1
    batches = timing["batches"]
    assert sum(b["points"] for b in batches) == len(points)
    cost = sum(b["seconds"] for b in batches) / len(points)
    count = len(list(select(rx, rows, True)))
    print(rx, len(points), "points verified", outcomes, f"{cost:.2f} worker s/point, {count} planned")
    return cost * count, timing["gate"]


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Verification requires Python assertions")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true")
    parser.add_argument("--receivers", nargs="+", choices=BITS, default=list(BITS))
    parser.add_argument("--jobs", type=int, default=16)
    args = parser.parse_args()
    work, gates = zip(*(audit(rx, args.full) for rx in args.receivers))
    print(f"Ideal scheduling estimate including concurrent gates: {(sum(work) / args.jobs + max(gates)) / 60:.1f} min")
