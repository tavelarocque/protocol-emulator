"""Audit saved runs without starting a simulator. Report only complete sets."""
import argparse
from collections import Counter
from pathlib import Path
import json

from classify import classify, verdict
from plan import ADDENDUM, BITS, FAULTS, ROUND1, ROUND2, check_window, edges, plan, select

RESULTS = Path(__file__).resolve().parent / "results"
RESULTS2 = Path(__file__).resolve().parent / "results2"
FIRED = dict(armed=False, active=False, fired=True, overlap=False, remaining=0)
# Receivers with a pre-registered fallback at 80 clocks a bit.
FALLBACK = ("can", "uart", "ueuart", "fpgacan", "spi")


def results(rx):
    """Round 1's records stay in results/, round 2's (and its addition's) go to results2/."""
    return RESULTS2 if rx in ROUND2 + ADDENDUM else RESULTS


def read(path):
    return json.loads(path.read_text())


def check_frame(rx, frame):
    """Keep deliveries tied to evidence inside this frame's capture."""
    wire = frame["wire"]
    assert wire[0][0] == 0 and wire[-1][0] < frame["cycles"]
    data = frame["delivered"]
    if rx == "can":
        assert frame["rmc"] == len(data)
        assert frame["rmc_history"] == list(range(len(data), -1, -1))
        assert bool(frame["sr"] & 1) == bool(data)
        assert all(0 <= t < frame["cycles"] for t, _, _ in frame["tmp_writes"])
    elif rx in ("uart", "i2c"):
        events = frame["events"]
        assert data == [v & 255 for _, v in events]
        assert all(0 <= t < frame["cycles"] for t, _ in events)
        if rx == "uart":
            assert frame["frame_error"] == any(v & 2 for _, v in wire)
            assert frame["overrun_error"] == any(v & 4 for _, v in wire)
        else:
            assert frame["addressed"] == any(v & 16 for _, v in wire)
    elif rx == "usb":
        assert data["request"] == [v for _, v in frame["fifo"]]
        assert data["handshake"] == (frame["pids"][0][1] if frame["pids"] else None)
        assert data["descriptor"] == frame["host"]["descriptor"]
        for key in ("status", "pids", "fifo"):
            assert all(0 <= t < frame["cycles"] for t, _ in frame[key])
    elif rx in ("sbus", "lin", "dmx"):
        assert all(0 <= start <= end <= frame["cycles"] for start, end, _ in frame["errors"])
    elif rx in ("ueuart", "spi"):
        events = frame["events"]
        assert data == [v & 255 for _, v in events]
        assert all(0 <= t < frame["cycles"] for t, _ in events)
        if rx == "ueuart":
            assert frame["rx_error"] == any(v & 2 for _, v in wire)
    elif rx == "i2cslave":
        events = frame["events"]
        assert data == [[v >> 8 & 255, v & 255] for _, v in events]
        assert all(0 <= t < frame["cycles"] for t, _ in events)
    elif rx == "fpgacan":
        events = frame["events"]
        assert [b for f in data for b in f[1:]] == [v & 255 for _, v in events]
        assert frame["acked"] == any(not v & 2 for _, v in wire)
        assert all(0 <= t < frame["cycles"] for t, _ in events)
    elif rx == "u16550":
        assert sum(v & 1 for _, v in frame["lsr"]) == len(data)
        assert all(0 <= t < frame["cycles"] for t, _ in frame["lsr"])
    elif rx == "wbuart":
        events = frame["events"]
        assert data == [v & 255 for _, v in events]
        assert all(0 <= t < frame["cycles"] for t, _ in events)
        assert frame["rx_error"] == any(v & 14 for _, v in wire)
        # The flags kept with each o_wr are the error lines in that clock.
        for t, v in events:
            line = next(w for u, w in reversed(wire) if u <= t)
            assert (v >> 8 & 7) << 1 == line & 14, (t, v, line)


def check_point(record, rows):
    rx, pos, fault = record["receiver"], record["position"], record["fault"]
    settings = record["settings"]
    for name in ("clean", "armed", "followup"):
        check_frame(rx, record[name])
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
    if rx == "usb":
        origin = edges(wire, 4, True)[1]
    elif rx == "spi":  # SCK is not injected; the first bit is set half a period before it rises
        origin = edges(wire, 2, True)[0] - record["bit"] // 2
    elif rx in ("lin", "dmx"):  # after the break and the mark
        origin = edges(wire, 512)[2]
    else:
        origin = edges(wire, 512)[0]
    assert t - origin == rows[pos]["start"] - rows[0]["start"]
    if rx == "usb":
        # Check both rails during the driven DATA0 interval, including EOP.
        reference = record["clean"]["wire"]
        base = edges(reference, 4, True)[1]
        for i in range(len(rows) * record["bit"]):
            expected = next(v for u, v in reversed(reference) if u <= base + i)
            actual = next(v for u, v in reversed(wire) if u <= origin + i)
            inversion = t <= origin + i < t + settings["length"]
            assert actual & 4 and not actual & 8
            assert ((expected ^ actual) & (512 | 16)) == 0
            rails = 0 if actual & 16 else (1 if actual & 256 else 2)
            assert actual & 3 == rails
            assert ((expected ^ actual) & 3) == (3 if inversion and not actual & 16 else 0)


def audit(rx, full):
    root = results(rx) / rx
    timing = read(root / "timing.json")
    assert timing["full"] == full, f"{rx}: wrong run type"
    bit = BITS[rx]
    gate = read(root / f"gate-{bit}.json")
    if len(gate["frames"]) < 10 or gate["frames"][-1]["outcome"] != "no effect":
        assert rx in FALLBACK
        bit = 80
        gate = read(root / "gate-80.json")
    assert gate["receiver"] == rx and gate["bit"] == bit
    assert len(gate["frames"]) == 10
    for f in gate["frames"]:
        check_frame(rx, f)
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
    if full:
        saved = {p.name for fault in FAULTS for p in root.glob(f"{fault}-*.json")}
        assert saved == {f"{fault}-{pos:03}.json" for fault, pos in points}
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
    parser.add_argument("--receivers", nargs="+", choices=BITS, default=list(ROUND1))
    parser.add_argument("--jobs", type=int, default=16)
    args = parser.parse_args()
    work, gates = zip(*(audit(rx, args.full) for rx in args.receivers))
    print(f"Ideal scheduling estimate including concurrent gates: {(sum(work) / args.jobs + max(gates)) / 60:.1f} min")
