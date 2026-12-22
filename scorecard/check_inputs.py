"""Checks behind batch 2 of the sigrok replay, from the saved records only.

No decoder runs. Exits non-zero if anything differs from what
docs/scorecard-sigrok.md says.

1. Round 2's UART, CAN and 16550 captures repeat round 1's: the chip's pad
   (bit 8), aligned at its first edge, is the same in the clean, armed and
   follow-up captures. The one exception is CAN flip 12's armed capture.
2. In every SPI and i2cSlave capture the clock lines match the point's
   clean capture.
3. The line relations: SPI's MOSI line equals the pad; the i2cSlave's bus
   SDA is the pad AND NOT the slave's pull, except in flip 8's armed capture.
"""
import json
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
CAPTURES = ("clean", "armed", "followup")
bad = []


def edges(wire, mask):
    out, last = [], None
    for t, v in wire:
        if v & mask != last:
            out.append((t, v & mask))
            last = v & mask
    return out


def aligned(wire, mask, origin=None):
    e = edges(wire, mask)
    if origin is None:
        origin = e[1][0] if len(e) > 1 else 0
    return [e[0][1]] + [(t - origin, v) for t, v in e[1:]]


def points(folder):
    return sorted(p for p in folder.glob("*.json")
                  if p.name.split("-")[0] in ("flip", "hold", "null"))


def expect(label, got, want):
    print("%s: %s" % (label, got))
    if got != want:
        bad.append("%s: expected %s" % (label, want))


for old, new, want in (("uart", "ueuart", []), ("can", "fpgacan", ["flip-012 armed"]),
                       ("sbus", "u16550", [])):
    a, b = points(HERE / "results" / old), points(HERE / "results2" / new)
    expect("%s and %s have the same points" % (old, new),
           [p.name for p in a] == [p.name for p in b], True)
    diff = []
    for p, q in zip(a, b):
        x, y = json.loads(p.read_text()), json.loads(q.read_text())
        diff += ["%s %s" % (p.stem, c) for c in CAPTURES
                 if aligned(x[c]["wire"], 1 << 8) != aligned(y[c]["wire"], 1 << 8)]
    expect("%s: pads that differ from %s, of %d points" % (new, old, len(b)), diff, want)

for rx, lines, origin_of in (
        ("spi", (1 << 1) | (1 << 2),
         lambda w: next(t for t, v in edges(w, 1 << 1) if v)),   # first SCK rise
        ("i2cslave", 1 << 1, lambda w: edges(w, 1 << 9)[1][0])):  # first register edge
    clocks, relation = [], []
    files = points(HERE / "results2" / rx)
    for p in files:
        d = json.loads(p.read_text())
        ref = aligned(d["clean"]["wire"], lines, origin_of(d["clean"]["wire"]))
        for c in CAPTURES:
            w = d[c]["wire"]
            if aligned(w, lines, origin_of(w)) != ref:
                clocks.append("%s %s" % (p.stem, c))
            for _, v in w:
                pad, line, pull = v >> 8 & 1, v & 1, v >> 2 & 1
                if line != (pad if rx == "spi" else pad & (1 - pull)):
                    relation.append("%s %s" % (p.stem, c))
                    break
    expect("%s: captures whose clock lines differ, of %d points" % (rx, len(files)), clocks, [])
    expect("%s: captures that break the line relation" % rx, relation,
           [] if rx == "spi" else ["flip-008 armed"])

for b in bad:
    print("FAIL", b)
sys.exit(1 if bad else 0)
