"""Make the five position maps and print the Markdown summary, offline."""
from collections import Counter
from html import escape
from pathlib import Path

import sys

from plan import ADDENDUM, ROUND1, ROUND2
from verify import audit, read, results

# python plot.py: round 1, into docs/img/scorecard. python plot.py 2: round 2,
# into docs/img/scorecard2. python plot.py wbuart: round 2's later addition,
# into docs/img/scorecard2, with its own table.
ROUND = {(): ROUND1, ("2",): ROUND2, ("wbuart",): ADDENDUM}[tuple(sys.argv[1:])]
OUT = Path(__file__).resolve().parents[1] / ("docs/img/scorecard" if ROUND is ROUND1 else "docs/img/scorecard2")
# Reader-facing names. The records keep the pre-registered outcome names.
LABELS = {"receiver hung": "failed follow-up"}
COLORS = {
    "caught": "#147769",
    "missed": "#7458ac",
    "silently accepted": "#ed9f22",
    "receiver hung": "#bb3450",
    "no effect": "#90c3e9",
    "unreachable": "url(#hatch)",
    "no edge": "#e8edf2",
}
# Lengths on the clean wire. CAN includes the stuff positions in their
# surrounding fields. The DATA0 for this request needs no stuffed bits.
REGIONS = {
    "can": [(1, "SOF"), (11, "ID 0x123"), (1, "RTR"), (1, "IDE"), (1, "r0"),
            (5, "DLC"), (9, "Data 01"), (9, "Data 02"), (9, "Data 03"),
            (15, "CRC"), (1, "CRC del."), (1, "ACK"), (1, "ACK del."), (7, "EOF")],
    "usb": [(8, "SYNC"), (8, "PID"), (64, "GET_DESCRIPTOR request"), (16, "CRC16"), (3, "EOP")],
    "i2c": [(1, "Start"), (7, "Address 0x2A"), (1, "R/W"), (1, "ACK"),
            (8, "Data 5A"), (1, "ACK"), (8, "Data A5"), (1, "ACK"), (1, "Stop")],
    "uart": [(10, c if c != " " else "space") for c in "The quick brown "],
    "sbus": [(12, "Header")] + [(12, f"Byte {i}") for i in range(1, 8)],
}
REGIONS.update(
    u16550=REGIONS["sbus"], ueuart=REGIONS["uart"], fpgacan=REGIONS["can"], wbuart=REGIONS["sbus"],
    spi=[(8, f"Data {b}") for b in ("5A", "A5", "3C", "C3")],
    i2cslave=[(1, "Start"), (7, "Address 0x3C"), (1, "R/W"), (1, "ACK"),
              (8, "Pointer 00"), (1, "ACK"), (8, "Data 5A"), (1, "ACK"),
              (8, "Data A5"), (1, "ACK"), (1, "Stop")],
    lin=[(11, "Sync 55"), (11, "PID A3"), (11, "Data 11"), (11, "Data 22"),
         (11, "Data 33"), (11, "Data 44"), (11, "Checksum B1")],
    dmx=[(11, "Start code 00")] + [(11, f"Slot {b}") for b in ("5A", "A5", "3C", "C3")],
)
TICKS = dict(can=5, usb=8, i2c=1, uart=10, sbus=6,
             u16550=6, ueuart=10, fpgacan=5, spi=4, i2cslave=2, lin=11, dmx=11,
             wbuart=6)
NAMES = dict(can="CAN", usb="USB", i2c="I2C", uart="UART", sbus="SBUS",
             u16550="UART 16550 (SBUS stream)", ueuart="ultraembedded UART",
             fpgacan="FPGA-CAN", spi="SPI slave (MOSI)", i2cslave="i2cSlave",
             lin="LIN (sigrok)", dmx="DMX512 (sigrok)",
             wbuart="ZipCPU rxuart (SBUS stream)")
LEFT, SPAN = 94, 1080


def cells(rx):
    root = results(rx) / rx
    rows = read(root / "plan.json")
    return {fault: [row[fault] if isinstance(row[fault], str) else
                    read(root / f"{fault}-{row['position']:03}.json")["outcome"]
                    for row in rows] for fault in ("flip", "hold")}


def summary(rx, fault, values):
    counts = Counter(values)
    n = len(values) - counts["unreachable"] - counts["no edge"]
    columns = [NAMES[rx], fault, str(n)]
    for key in COLORS:
        c = counts[key]
        columns.append(str(c) if key in ("unreachable", "no edge") else f"{c} ({100*c/n:.1f}%)")
    return "| " + " | ".join(columns) + " |"


def draw(rx, matrix):
    n = len(matrix["flip"])
    step = SPAN / n
    title = f"{NAMES[rx]} / {n} positions"
    svg = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 292" width="100%" '
        'font-family="Arial, Helvetica, sans-serif" font-size="16" fill="#1d3143">',
        f'<title>{title}</title>',
        '<defs><pattern id="hatch" width="6" height="6" patternUnits="userSpaceOnUse">'
        '<rect width="6" height="6" fill="#c4cdd6"/>'
        '<path d="M-1 1L1 -1M0 6L6 0M5 7L7 5" stroke="#526374" stroke-width="2"/>'
        '</pattern></defs>',
        '<rect width="100%" height="100%" fill="#ffffff"/>',
    ]

    def text(x, y, label, anchor="middle", size=16, weight=400):
        svg.append(f'<text x="{x:.2f}" y="{y}" text-anchor="{anchor}" font-size="{size}" '
                   f'font-weight="{weight}">{escape(str(label))}</text>')

    def line(x1, y1, x2, y2, color="#64778a"):
        svg.append(f'<path d="M{x1:.2f} {y1}L{x2:.2f} {y2}" stroke="{color}"/>')

    def swatch(x, y, w, h, outcome):
        svg.append(f'<rect x="{x:.2f}" y="{y}" width="{w:.2f}" height="{h}" fill="{COLORS[outcome]}"/>')
        if outcome == "no edge":
            line(x + w * .24, y + h / 2, x + w * .76, y + h / 2, "#65778a")

    text(22, 30, title, "start", 22, 700)
    text(1174, 30, "Bit position, starting at 0", "end")
    # Offset labels for adjacent one-bit fields, keeping the leader lines ordered.
    shifts = {"can": {1: -17, 12: -35, 13: -7, 14: 14, 15: 12,
                      47: -25, 62: -76, 63: -25, 64: 26, 65: 30},
              "i2c": {8: -8, 9: 8, 27: -6, 28: 3},
              "i2cslave": {8: -10, 9: 8, 18: 0, 27: 0, 36: -8, 37: 6}}
    shifts["fpgacan"] = shifts["can"]
    start = 0
    for length, label in REGIONS[rx]:
        x = LEFT + step * start
        mid = x + step * length / 2
        offset = shifts.get(rx, {}).get(start, 0)
        text(mid + offset, 68, label, size=15, weight=600)
        line(mid + offset, 74, mid, 91)
        line(x + 1, 91, x + step * length - 1, 91)
        if start:
            line(x, 92, x, 180, "#293e54")
        start += length
    assert start == n
    for y, (fault, values) in zip((100, 143), matrix.items()):
        text(75, y + 24, fault.capitalize(), "end", 18, 600)
        for i, outcome in enumerate(values):
            svg.append(f'<g><title>{fault} {i} / {outcome}</title>')
            swatch(LEFT + i * step + .6, y, step - 1.2, 36, outcome)
            svg.append("</g>")
    ticks = [i for i in range(0, n, TICKS[rx]) if (n - 1 - i) * step > 32]
    for i in [*ticks, n - 1]:
        x = LEFT + (i + .5) * step
        line(x, 183, x, 190)
        text(x, 209, i, size=15)
    line(22, 229, 1174, 229, "#c3ced9")
    for x, key in zip((26, 167, 314, 551, 754, 907, 1072), COLORS):
        swatch(x, 251, 21, 20, key)
        text(x + 29, 267, LABELS.get(key, key).capitalize(), "start")
    return "\n".join([*svg, "</svg>", ""])


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Verification requires Python assertions")
    for rx in ROUND:
        audit(rx, True)
    OUT.mkdir(parents=True, exist_ok=True)
    print("\n| Receiver | Fault | Counted | Caught | Missed | Silently accepted | Failed follow-up | No effect | Unreachable | No edge |")
    print("|---|---|---:|---:|---:|---:|---:|---:|---:|---:|")
    for rx in ROUND:
        matrix = cells(rx)
        (OUT / f"{rx}.svg").write_text(draw(rx, matrix))
        for fault, values in matrix.items():
            print(summary(rx, fault, values))
