"""Cross-check CAN follow-up attribution without changing any verdicts."""
from collections import Counter

from plan import edges, select
from verify import RESULTS, audit, read


def aligned(frame):
    """Compare bus, receiver TX, chip TX and pad together from SOF."""
    start = edges(frame["wire"], 512)[0]
    return [(t - start, v) for t, v in frame["wire"] if t >= start]


def inspect(record):
    clean, armed, follow = (record[k] for k in ("clean", "armed", "followup"))
    assert aligned(clean) == aligned(follow)
    assert follow["ir"] == 1 and follow["ecc"] == 0
    assert follow["rmc_history"] == [1, 0]
    assert armed["byte_cnt_after"] == follow["byte_cnt_before"]
    # Replay only observed temporary writes. Compare slots 0..2 with
    # the registered output, independently of the classifier.
    slots = {}
    for frame in (clean, armed, follow):
        for _, index, value in frame["tmp_writes"]:
            slots[index] = value
    message, = follow["delivered"]
    assert message[:3] == record["expected"][0][:3]
    assert message[3:] == [slots[i] for i in range(3)]
    if follow["byte_cnt_before"]:
        assert armed["rmc_history"] == [0] and armed["ir"] & 128
        print(record["fault"], record["position"], record["outcome"],
              f'ECC {armed["ecc"]:02X}', "start index", follow["byte_cnt_before"],
              "follow-up", bytes(message[3:]).hex(" ").upper())


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Verification requires Python assertions")
    audit("can", True)
    root = RESULTS / "can"
    counts = Counter()
    for fault, position in select("can", read(root / "plan.json"), True):
        point = read(root / f"{fault}-{position:03}.json")
        inspect(point)
        counts[point["outcome"]] += 1
    print(sum(counts.values()), "follow-ups matched the baseline wire and the temporary writes")
