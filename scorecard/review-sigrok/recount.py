"""Reviewer's recount of the sigrok replay tables (docs/review-scorecard-sigrok.md).

Uses only the saved sigrok-cli outputs and its own class, region and group
rules typed from the pre-registration. It does not import the runner.

    python3 review-sigrok/recount.py results-sigrok     # from scorecard/
"""
import json, glob, sys, os
from collections import Counter, defaultdict

R = sys.argv[1]  # path to scorecard/results-sigrok

CAN = ["Start of frame", "Identifier: 291 (0x123)", "Identifier extension bit: standard frame",
       "Reserved bit 0: 0", "Remote transmission request: data frame", "Data length code: 3",
       "Data byte 0: 0x01", "Data byte 1: 0x02", "Data byte 2: 0x03", "CRC-15 sequence: 0x1cb9",
       "CRC delimiter: 1", "ACK slot: NACK", "ACK delimiter: 1", "End of frame"]
UART = "54 68 65 20 71 75 69 63 6B 20 62 72 6F 77 6E 20".split()
I2C = ["Start", "Write", "Address write: 2A", "NACK", "Data write: 5A", "NACK",
       "Data write: A5", "NACK", "Stop"]
USB = ["SYNC: 00000001", "PID: DATA0"] + ["Databyte: " + b for b in "80 06 00 01 00 00 12 00".split()] \
      + ["CRC16: 0xF4E0", "DATA0 [ 80 06 00 01 00 00 12 00 ]"]
SPI = ["5A", "A5", "3C", "C3", "5A A5 3C C3"]
I2CS = ["Start", "Write", "Address write: 3C", "NACK", "Data write: 00", "NACK", "Data write: 5A",
        "NACK", "Data write: A5", "NACK", "Stop"]
ack = lambda l: ["ACK" if t == "NACK" else t.replace("NACK", "ACK") for t in l]
CLEAN = dict(can=CAN, uart=UART, i2c=I2C, usb=USB, spi=SPI, i2cslave=I2CS)
CLEAN["can-bus"] = ack(CAN); CLEAN["i2c-bus"] = ack(I2C); CLEAN["i2cslave-bus"] = ack(I2CS)


def can_positions():
    bits = [0] + [(0x123 >> (10 - k)) & 1 for k in range(11)] + [0, 0, 0] + \
           [(3 >> (3 - k)) & 1 for k in range(4)] + \
           [(b >> (7 - k)) & 1 for b in (1, 2, 3) for k in range(8)] + \
           [(0x1cb9 >> (14 - k)) & 1 for k in range(15)]
    wire, same, last = [], 0, None
    for b in bits:
        wire.append(b)
        same = same + 1 if b == last else 1
        last = b
        if same == 5:
            wire.append(1 - b); last = 1 - b; same = 1
    return wire


CANW = can_positions()
assert len(CANW) == 62, len(CANW)


def region(view, pos):
    base = view.replace("-bus", "")
    if base == "can":
        if pos == 0: return "SOF", 2
        if pos <= 61: return "ID-CRC", 2
        if pos == 63: return "ACK slot", 1
        return "delim/EOF", 3
    if base == "uart":
        j = pos % 10
        return ("start", 3) if j == 0 else ("stop", 3) if j == 9 else ("data", 1)
    if base == "i2c":
        names = ["START"] + ["addr"] * 8 + ["ACK"] + ["data"] * 8 + ["ACK"] + ["data"] * 8 + ["ACK", "STOP"]
        return names[pos], 1
    if base == "i2cslave":
        names = ["START"] + ["addr"] * 8 + ["ACK"] + (["data"] * 8 + ["ACK"]) * 3 + ["STOP"]
        return names[pos], 1
    if base == "spi":
        return "data", 1
    if base == "usb":
        if pos < 8: return "SYNC", 3
        if pos < 16: return "PID", 3
        if pos < 96: return "data/CRC16", 3
        return "EOP", 3


def txt(line):
    return line.split(": ", 1)[1]


def cls(view, run):
    c = run["calls"]
    for k in ("content", "errors", "full"):
        x = c[k]
        if x["timed_out"] or x["exit"] != 0 or "Traceback" in x["stderr"] or \
                any(l.startswith("srd:") for l in x["stderr"].splitlines()):
            return "crash"
    if c["errors"]["lines"]:
        return "error"
    content = [txt(l) for l in c["content"]["lines"]]
    if content != CLEAN[view]:
        return "silent"
    return "nochange"


def vanished(view, run):
    content = [txt(l) for l in run["calls"]["content"]["lines"]]
    base = view.replace("-bus", "")
    if base == "can": return not any(t.startswith("Identifier: ") for t in content)
    if base == "uart": return not content
    if base in ("i2c", "i2cslave"): return not any(t.startswith("Address") for t in content)
    if base == "spi": return not any(len(t) == 2 for t in content)
    if base == "usb":
        return not any(t.startswith(("DATA0 [", "DATA1 [", "SETUP", "OUT", "IN", "ACK", "NAK",
                                     "STALL", "SOF", "DATA", "PRE", "ERR", "SPLIT", "PING",
                                     "NYET", "Reserved", "MDATA")) and not t.startswith(
            ("SYNC:", "PID:", "Databyte:", "CRC16:", "CRC5:", "Address:", "Endpoint:", "Frame:"))
                       for t in content)


def main():
    out = {}
    for view in ["can", "uart", "i2c", "usb", "can-bus", "i2c-bus", "spi", "i2cslave", "i2cslave-bus"]:
        fs = sorted(glob.glob(os.path.join(R, view, "*.json")))
        t = Counter(); g = Counter(); reg = Counter(); ctl = Counter(); mism = []
        stderr_any = 0; repeat_bad = 0
        for f in fs:
            n = os.path.basename(f)
            if n == "view.json": continue
            r = json.load(open(f))
            runs = [("frame", r["run"])] if n.startswith("gate") else list(r["runs"].items())
            for w, e in runs:
                stderr_any += any(e["calls"][k]["stderr"] for k in e["calls"])
                repeat_bad += not e["repeat_identical"]
                if w in ("frame", "clean", "followup"):
                    c = cls(view, e)
                    ctl[(w, c)] += 1
            if n.startswith("gate"): continue
            kind = n.split("-")[0]
            pos = int(n.split("-")[1].split(".")[0])
            assert pos == r["position"]
            c = cls(view, r["runs"]["armed"]); v = c == "silent" and vanished(view, r["runs"]["armed"])
            if c != {"crash or exception": "crash", "error annotation": "error",
                     "silent misdecode": "silent", "no change": "nochange"}[r["cls"]] or v != r["vanished"]:
                mism.append((n, c, v, r["cls"], r["vanished"]))
            rg, grp = region(view, pos)
            if (grp != r["group"]): mism.append((n, "group", grp, r["group"]))
            if kind == "null":
                ctl[("null", c)] += 1; continue
            t[(kind, c)] += 1; t[(kind, "vanished")] += v
            if c == "silent": g[(kind, grp)] += 1
            reg[(kind, rg, c)] += 1
        print("==", view)
        for kind in ("flip", "hold"):
            n = sum(t[(kind, c)] for c in ("crash", "error", "silent", "nochange"))
            print("  %s counted %d crash %d error %d silent %d vanished %d nochange %d | groups 1/2/3 %d/%d/%d" % (
                kind, n, t[(kind, "crash")], t[(kind, "error")], t[(kind, "silent")], t[(kind, "vanished")],
                t[(kind, "nochange")], g[(kind, 1)], g[(kind, 2)], g[(kind, 3)]))
        for k in sorted(reg): print("   ", k, reg[k])
        print("  controls", dict(ctl), "stderr", stderr_any, "repeat_bad", repeat_bad)
        print("  mismatches", mism[:10], len(mism))


main()
