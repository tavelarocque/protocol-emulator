"""Break down the wbuart row (round 2's later addition) without changing any
verdict: by bit kind, which error lines fired, whether a flag was high in an
o_wr clock (the second count in docs/scorecard2-addendum.md), when bytes were
delivered, and the cell-by-cell comparison with u16550."""
from collections import Counter, defaultdict

from plan import edges, select
from verify import RESULTS2, audit, read

KINDS = ["start"] + ["data"] * 8 + ["parity", "first stop", "second stop"]
LINES = {2: "parity", 4: "frame", 8: "break"}


def kind(position):
    return KINDS[position % 12]


def evidence(frame):
    """Error lines seen, flags in o_wr clocks, and o_wr times from the first edge."""
    wire = frame["wire"]
    seen = {name for _, v in wire for bit, name in LINES.items() if v & bit}
    flagged = any(v >> 8 & 7 for _, v in frame["events"])
    start = edges(wire, 512)[0]
    return seen, flagged, [t - start for t, _ in frame["events"]]


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Verification requires Python assertions")
    audit("wbuart", True)
    audit("u16550", True)
    root, other = RESULTS2 / "wbuart", RESULTS2 / "u16550"
    rows = read(root / "plan.json")
    assert rows == read(other / "plan.json"), "the two rows must share a plan"
    for frame in read(root / "gate-100.json")["frames"]:
        assert not frame["rx_error"] and len(frame["delivered"]) == 25
    # The message is 25 back-to-back characters of 1,200 clocks.
    end = 25 * 1200
    table = defaultdict(Counter)
    same, differ = 0, []
    breaks = 0
    for fault, position in select("wbuart", rows, True):
        record = read(root / f"{fault}-{position:03}.json")
        for name in ("clean", "armed", "followup"):
            breaks += any(v & 8 for _, v in record[name]["wire"])
        if fault == "null":
            continue
        seen, flagged, times = evidence(record["armed"])
        late = sum(t > end for t in times)
        key = (fault, kind(position))
        table[key]["cells"] += 1
        table[key][record["outcome"]] += 1
        table[key]["+".join(sorted(seen)) or "none"] += 1
        table[key]["flag with o_wr"] += flagged
        table[key]["byte after the message"] += late > 0
        table[key]["all 25 bytes"] += len(times) == 25
        theirs = read(other / f"{fault}-{position:03}.json")["outcome"]
        if theirs == record["outcome"]:
            same += 1
        else:
            differ.append((fault, position, record["outcome"], theirs))
    print("o_break high in", breaks, "captures")
    for (fault, name), counts in sorted(table.items()):
        print(f"{fault:5} {name:12}", dict(counts))
    print("cells matching u16550:", same, "differing:", differ)
