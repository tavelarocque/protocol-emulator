"""Independent recount of the wbuart row from its raw records.

Imports nothing from scorecard/. Reads JSON records only, rebuilds the plan
from the clean gate's wire, classifies each cell by the addendum's rules,
and prints every number the report gives for the row.

    python scorecard/review-wbuart/recount.py [records_dir]

records_dir defaults to scorecard/results2/wbuart.
"""
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REC = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "scorecard/results2/wbuart"
U16 = ROOT / "scorecard/results2/u16550"
BIT = 100
KIND = ["start"] + ["data"] * 8 + ["parity", "first stop", "second stop"]
# Wire bits (sample >> 6): 0 line, 1 parity, 2 frame, 3 break, 8 pad, 9 pin register.
PERR, FERR, BRK, FLAGS = 2, 4, 8, 14


def load(p):
    return json.loads(Path(p).read_text())


def toggles(wire, mask):
    return [t for (_, a), (t, b) in zip(wire, wire[1:]) if (a ^ b) & mask]


def my_plan(clean):
    """Rebuild K/O/D per position from a clean wire, as the addendum states."""
    wire = clean["wire"]
    reg = toggles(wire, 512)          # pin register edges
    line = set(toggles(wire, 1))      # edges of the line itself
    rows = []
    for p in range(96):
        t = reg[0] + p * BIT
        before = [e for e in reg if e <= t]
        k, o = len(before), (t - before[-1] if before else None)
        row = {"position": p, "start": t}
        for fault, d in (("null", 0), ("flip", BIT), ("hold", 60)):
            if fault == "hold" and t not in line:
                row[fault] = "no edge"
            elif k == 0 or k > 255 or o > 255 or d > 255 or (fault == "hold" and o):
                row[fault] = "unreachable"
            else:
                row[fault] = dict(pin=0, edge=0, count=k, offset=o, length=d)
        rows.append(row)
    return rows


def delivered(frame):
    return [v & 255 for _, v in frame["events"] if v]


def flagged_anywhere(frame):
    return any(v & FLAGS for _, v in frame["wire"])


def classify(rec):
    exp = rec["expected"]
    fu = rec["followup"]
    if delivered(fu) != exp or flagged_anywhere(fu):
        return "failed follow-up"
    a = rec["armed"]
    if flagged_anywhere(a):
        return "caught"
    d = delivered(a)
    if d == exp:
        return "no effect"
    return "missed" if not d else "silently accepted"


def u16_classify(rec):
    exp = rec["expected"]
    fu = rec["followup"]
    if fu["delivered"] != exp or any(l & 0x1E for _, l in fu["lsr"]):
        return "failed follow-up"
    a = rec["armed"]
    if any(l & 0x1E for _, l in a["lsr"]):
        return "caught"
    if a["delivered"] == exp:
        return "no effect"
    return "missed" if not a["delivered"] else "silently accepted"


def main():
    gate = load(REC / "gate-100.json")
    assert len(gate["frames"]) == 10
    gate_ok = sum(delivered(f) == gate["expected"] and not flagged_anywhere(f) for f in gate["frames"])
    print("clean gate:", gate_ok, "of 10")
    plan = my_plan(gate["frames"][0])
    theirs = load(REC / "plan.json")
    print("plan rebuilt here == plan.json:", plan == theirs,
          "| == u16550 plan.json:", theirs == load(U16 / "plan.json"))
    cells = Counter()
    for row in plan:
        for f in ("null", "flip", "hold"):
            c = row[f]
            cells[(f, c if isinstance(c, str) else "reachable")] += 1
    print("plan cells:", dict(cells))

    files = sorted(p.name for p in REC.glob("*-*.json") if not p.name.startswith(("gate", "plan")))
    expected_files = sorted(f"{f}-{r['position']:03}.json" for r in plan for f in ("null", "flip", "hold")
                            if isinstance(r[f], dict))
    print("record files match plan:", files == expected_files, len(files))

    table = defaultdict(Counter)
    kinds = defaultdict(Counter)
    oddities = []
    breaks = 0
    second = Counter()
    cells21 = []
    ferr_cells = []
    late_gaps = []
    u16_same, u16_diff = 0, []
    u16_frame_err_delivered = Counter()
    fired_ok = 0
    for name in files:
        rec = load(REC / name)
        fault, pos = rec["fault"], rec["position"]
        row = plan[pos]
        assert rec["settings"] == row[fault], name
        st = rec["status"]
        fired_ok += st["fired"] and not st["overlap"] and not st["armed"]
        # injector window: pad/logical deltas in armed wire
        w = rec["armed"]["wire"]
        reg = toggles(rec["clean"]["wire"], 512)
        s = row[fault]
        start = reg[s["count"] - 1] + s["offset"]
        delta = [t for (_, a), (t, b) in zip(w, w[1:]) if ((a ^ b) >> 8) in (1, 2)]
        if delta != ([start, start + s["length"]] if s["length"] else []):
            oddities.append(("window", name, delta))
        for part in ("clean", "armed", "followup"):
            breaks += any(v & BRK for _, v in rec[part]["wire"])
        for part in ("clean",):
            if delivered(rec[part]) != rec["expected"] or flagged_anywhere(rec[part]):
                oddities.append(("clean frame not clean", name))
        # event flags agree with the wire in that clock
        for t, v in rec["armed"]["events"]:
            lvl = [x for u, x in w if u <= t][-1]
            if ((v >> 8) & 7) << 1 != lvl & FLAGS:
                oddities.append(("event flags vs wire", name, t))
        out = classify(rec)
        if out != rec["outcome"]:
            oddities.append(("outcome differs from record", name, out, rec["outcome"]))
        table[fault][out] += 1
        if fault == "null":
            continue
        k = KIND[pos % 12]
        a = rec["armed"]
        seen = "+".join(n for b, n in ((PERR, "parity"), (FERR, "frame"), (BRK, "break"))
                        if any(v & b for _, v in a["wire"])) or "none"
        with_wr = any((v >> 8) & 7 for _, v in a["events"])
        d = delivered(a)
        first = toggles(a["wire"], 512)[0]
        times = [t - first for t, _ in a["events"]]
        kinds[(fault, k)]["cells"] += 1
        kinds[(fault, k)][seen] += 1
        kinds[(fault, k)]["flag at o_wr"] += with_wr
        kinds[(fault, k)][f"n={len(d)}"] += 1
        exp = rec["expected"]
        if d == exp:
            shape = "all 25 right"
        elif len(d) == 25 and sum(x != y for x, y in zip(d, exp)) == 1:
            shape = "all 25, one wrong"
        elif d == exp[:len(d)]:
            shape = "a correct prefix"
        elif d[:-1] == exp[:len(d) - 1]:
            shape = "a correct prefix, then one wrong byte"
        else:
            shape = "other"
        kinds[(fault, k)][shape] += 1
        kinds[(fault, k)]["byte after msg"] += any(t > 25 * 1200 for t in times)
        second[fault] += with_wr
        if out == "caught" and not with_wr:
            prefix = d == rec["expected"][:len(d)]
            cells21.append((fault, pos, k, len(d), "prefix" if prefix else "last differs"))
        if "frame" in seen:
            ferr_cells.append((fault, pos, k, len(d)))
        # timing of a late delivery after the last line edge
        line_edges = toggles(a["wire"], 1)
        late = [t for t, _ in a["events"] if t > line_edges[-1]]
        if late:
            late_gaps.append((fault, pos, k, late[0] - line_edges[-1]))
        u = u16_classify(load(U16 / name))
        if u == out:
            u16_same += 1
        else:
            u16_diff.append((name, out, u))
        if "frame" in seen:
            u16_frame_err_delivered[len(load(U16 / name)["armed"]["delivered"])] += 1
    print("fired, overlap clear, disarmed:", fired_ok, "of", len(files))
    print("o_break high in captures:", breaks)
    for f in ("null", "flip", "hold"):
        n = sum(table[f].values())
        print(f, n, {k: f"{v} ({100*v/n:.1f}%)" for k, v in table[f].items()})
    for key in sorted(kinds):
        print(key, dict(kinds[key]))
    print("second count (flag high in an o_wr clock):", dict(second))
    print("caught with no flag at any o_wr:", len(cells21))
    for c in cells21:
        print("  ", c)
    print("cells with o_frame_err:", len(ferr_cells), Counter(f for f, *_ in ferr_cells))
    print("  most bytes delivered in a frame-error cell:", max(n for *_, n in ferr_cells))
    print("  u16550 bytes delivered in the same cells:", dict(u16_frame_err_delivered))
    print("late deliveries after the line's last edge (clocks):", Counter(g for *_, g in late_gaps), len(late_gaps))
    print("same outcome as u16550:", u16_same, "differ:", u16_diff)
    print("oddities:", oddities[:20], len(oddities))


main()
