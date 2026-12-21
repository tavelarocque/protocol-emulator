#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Pre-render the pictures for the two-minute video into docs/video/assets/.

Every frame comes from evidence already in the repository:

  glitch-terminal   one run of docs/video/glitch_take.py (needs dune build
                    and sigrok-cli); its text is kept beside the picture
  glitch            docs/img/glitch.svg
  scorecard-*       docs/img/scorecard/*.svg, the injector scorecard heatmaps
  can-buffer        drawn from test/third_party/can/repro/out/{original,patched}.log
  can-repro         the same two logs, as a terminal

  python3 docs/video/make_assets.py [--chrome PATH] [--skip-glitch]

Each picture is a 1920x1080 PNG rendered by headless Chrome from an HTML
page that is kept beside it, so a frame can be re-rendered or restyled.
"""

import argparse
import html
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "docs", "video", "assets")
REPRO = os.path.join(ROOT, "test", "third_party", "can", "repro", "out")
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

SANS = "'IBM Plex Sans', 'Helvetica Neue', Arial, sans-serif"
MONO = "'IBM Plex Mono', Menlo, Consolas, monospace"
INK, PAPER, RED, GREEN, DIM = "#1d3143", "#ffffff", "#bb3450", "#147769", "#64778a"
TERM_BG, TERM_FG = "#0f1720", "#e6edf3"
TERM_COLOURS = {"1;31": "#ff6b81", "31": "#ff6b81", "32": "#5bd6a7", "2": "#7d8b99"}


def page(body, background=PAPER):
    return f"""<!DOCTYPE html><html><head><meta charset="utf-8"><style>
html,body{{margin:0;width:1920px;height:1080px;overflow:hidden;background:{background};
  font-family:{SANS};color:{INK}}}
.frame{{box-sizing:border-box;width:1920px;height:1080px;padding:72px 96px;
  display:flex;flex-direction:column;justify-content:center}}
h1{{font-size:44px;margin:0 0 12px;font-weight:700}}
.sub{{font-size:26px;color:{DIM};margin:0 0 40px}}
.foot{{font-size:20px;color:{DIM};margin-top:32px}}
pre{{font-family:{MONO};font-size:30px;line-height:1.45;margin:0;color:{TERM_FG};white-space:pre}}
img{{width:100%}}
</style></head><body>{body}</body></html>"""


def ansi_to_html(text):
    out, open_span = [], False
    for part in re.split(r"(\x1b\[[0-9;]*m)", text):
        m = re.fullmatch(r"\x1b\[([0-9;]*)m", part)
        if not m:
            out.append(html.escape(part))
            continue
        if open_span:
            out.append("</span>")
            open_span = False
        colour = TERM_COLOURS.get(m.group(1))
        if colour:
            out.append(f'<span style="color:{colour}">')
            open_span = True
    if open_span:
        out.append("</span>")
    return "".join(out)


def render(chrome, name, document):
    src = os.path.join(OUT, name + ".html")
    with open(src, "w") as f:
        f.write(document)
    png = os.path.join(OUT, name + ".png")
    subprocess.run([chrome, "--headless=new", "--disable-gpu", "--hide-scrollbars",
                    "--force-device-scale-factor=1", "--window-size=1920,1080",
                    f"--screenshot={png}", "file://" + src],
                   check=True, capture_output=True)
    print("wrote", os.path.relpath(png, ROOT))


def svg_frame(chrome, name, svg, title, sub, foot, width=100):
    rel = os.path.relpath(svg, OUT)
    head = f'<h1>{title}</h1><p class="sub">{sub}</p>' if title else ""
    body = (f'<div class="frame">{head}'
            f'<img style="width:{width}%" src="{html.escape(rel)}"><p class="foot">{foot}</p></div>')
    render(chrome, name, page(body))


def glitch_terminal(chrome):
    take = os.path.join(ROOT, "docs", "video", "glitch_take.py")
    # script(1) gives the take a terminal, so it prints its colours.
    with tempfile.TemporaryDirectory() as d:
        log = os.path.join(d, "take.txt")
        subprocess.run(["script", "-q", log, sys.executable, take], check=True,
                       capture_output=True, cwd=ROOT)
        with open(log, encoding="utf-8", errors="replace") as f:
            raw = f.read().replace("\r\n", "\n").replace("\x04", "").replace("\x08", "")
    raw = re.sub(r"^\^D", "", raw)
    with open(os.path.join(OUT, "glitch-terminal.txt"), "w") as f:
        f.write(re.sub(r"\x1b\[[0-9;]*m", "", raw).strip() + "\n")
    body = (f'<div class="frame"><pre>$ python3 docs/video/glitch_take.py\n\n'
            f'{ansi_to_html(raw.strip())}</pre></div>')
    render(chrome, "glitch-terminal", page(body, TERM_BG))


def repro_log(name):
    with open(os.path.join(REPRO, name + ".log")) as f:
        text = f.read()
    frames, current = {}, None
    for line in text.splitlines():
        m = re.match(r"frame (\d):", line)
        if m:
            current = int(m.group(1))
            frames[current] = []
        m = re.search(r"tmp_fifo\[(\d)\] <= ([0-9a-f]{2})", line)
        if m:
            frames[current].append((int(m.group(1)), m.group(2).upper()))
    stored = re.search(r"stored: .* data=([0-9a-f ]+)", text).group(1).upper().split()
    acked = "acknowledged by the controller: yes" in text
    return text, frames, stored, acked


def slots_svg(x, y, filled, highlight=(), stale=(), label=""):
    cell, gap = 120, 12
    parts = [f'<text x="{x}" y="{y - 22}" font-size="26" fill="{DIM}">{label}</text>']
    for k in range(8):
        cx = x + k * (cell + gap)
        value = filled.get(k, "")
        stroke = RED if k in stale else GREEN if k in highlight else "#c4cdd6"
        width = 6 if k in stale or k in highlight else 2
        fill = "#fbe9ed" if k in stale else "#e6f3f1" if k in highlight else "#f4f6f8"
        parts.append(f'<rect x="{cx}" y="{y}" width="{cell}" height="{cell}" rx="10" '
                     f'fill="{fill}" stroke="{stroke}" stroke-width="{width}"/>')
        parts.append(f'<text x="{cx + cell / 2}" y="{y + 78}" text-anchor="middle" '
                     f'font-family="{MONO}" font-size="44" font-weight="700">{value}</text>')
        parts.append(f'<text x="{cx + cell / 2}" y="{y + cell + 34}" text-anchor="middle" '
                     f'font-size="22" fill="{DIM}">slot {k}</text>')
    return "".join(parts)


def can_buffer(chrome):
    _, frames, stored, acked = repro_log("original")
    _, pframes, pstored, packed = repro_log("patched")
    assert acked and packed
    first = dict(frames[1])
    after = dict(first)
    after.update(dict(frames[2]))
    new = {k for k, _ in frames[2]}
    stale_read = {k for k in range(3) if k not in new}
    wire = [v for _, v in frames[2]]
    w, h = 1728, 860
    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" '
           f'font-family="{SANS}" fill="{INK}">',
           f'<rect width="{w}" height="{h}" fill="{PAPER}"/>']
    svg.append(slots_svg(40, 70, first, label=(
        "Frame 1, ID 0x123: stuff error in data byte 1. Rejected, nothing stored.")))
    svg.append(f'<text x="1110" y="150" font-size="28" fill="{RED}" font-weight="700">'
               f'byte index left at {max(first) + 1}</text>')
    svg.append(slots_svg(40, 330, after, highlight=new, stale=stale_read, label=(
        f"Frame 2, ID 0x456, data {' '.join(wire)}: clean, acknowledged on the bus.")))
    svg.append(f'<text x="1110" y="410" font-size="28" fill="{DIM}">written from slot '
               f'{min(new)}, read from slot 0</text>')
    y = 620
    svg.append(f'<text x="40" y="{y}" font-size="34">Wire carried</text>'
               f'<text x="420" y="{y}" font-family="{MONO}" font-size="44" '
               f'font-weight="700">{" ".join(wire)}</text>')
    svg.append(f'<text x="40" y="{y + 80}" font-size="34">Host was given</text>'
               f'<text x="420" y="{y + 80}" font-family="{MONO}" font-size="44" '
               f'font-weight="700" fill="{RED}">{" ".join(stored)}</text>')
    svg.append(f'<text x="40" y="{y + 160}" font-size="34">One-line patch</text>'
               f'<text x="420" y="{y + 160}" font-family="{MONO}" font-size="44" '
               f'font-weight="700" fill="{GREEN}">{" ".join(pstored)}</text>')
    svg.append(f'<text x="780" y="{y + 158}" font-size="26" fill="{DIM}">clear the byte '
               f'index on error</text>')
    svg.append("</svg>")
    path = os.path.join(OUT, "can-buffer.svg")
    with open(path, "w") as f:
        f.write("".join(svg))
    print("wrote", os.path.relpath(path, ROOT))
    svg_frame(chrome, "can-buffer", path,
              "A clean frame, stored wrong",
              "OpenCores CAN controller, freecores/can 470f0e7, in RTL simulation",
              "No chip, firmware or injector: frames bit-banged from the CAN spec onto the "
              "controller's RX pin. test/third_party/can/repro", width=86)


def can_repro(chrome):
    keep = re.compile(r"^(===|frame|  after|  acknowledged|  stored|RESULT|\s+\d+ ns  tmp_fifo)")
    blocks = []
    for name in ("original", "patched"):
        text, *_ = repro_log(name)
        lines = [l for l in text.splitlines() if keep.match(l)]
        lines = [l.replace("(stuff bit in data byte 1) inverted", "inverted") for l in lines]
        lines = [re.sub(r"^frame 1: ID 123, DLC 8, data \w+;", "frame 1: ID 123, DLC 8,", l)
                 for l in lines]
        out = []
        for l in lines:
            e = html.escape(l)
            if l.startswith("RESULT"):
                ok = "matches" in l
                e = f'<span style="color:{"#5bd6a7" if ok else "#ff6b81"}">{e}</span>'
            elif l.startswith("==="):
                e = f'<span style="color:#7d8b99">{e}</span>'
            out.append(e)
        blocks.append("\n".join(out))
    body = ('<div class="frame"><pre style="font-size:23px">$ test/third_party/can/repro/run.sh\n\n'
            + "\n\n".join(blocks) + "</pre></div>")
    render(chrome, "can-repro", page(body, TERM_BG))


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--chrome", default=os.environ.get("CHROME", CHROME))
    ap.add_argument("--skip-glitch", action="store_true",
                    help="keep the existing glitch-terminal frame")
    a = ap.parse_args()
    if not os.path.exists(a.chrome) and not shutil.which(a.chrome):
        sys.exit("headless Chrome not found; pass --chrome")
    os.makedirs(OUT, exist_ok=True)
    if not a.skip_glitch:
        glitch_terminal(a.chrome)
    svg_frame(a.chrome, "glitch", os.path.join(ROOT, "docs", "img", "glitch.svg"), "", "",
              "Reference model and RTL simulation. sigrok's UART decoder reports the parity error.")
    names = dict(can="CAN, OpenCores controller", usb="Low-speed USB, usbhostslave device",
                 uart="UART, verilog-uart", i2c="I2C, verilog-i2c slave",
                 sbus="SBUS, sigrok's decoders")
    for rx, label in names.items():
        svg_frame(a.chrome, f"scorecard-{rx}",
                  os.path.join(ROOT, "docs", "img", "scorecard", f"{rx}.svg"),
                  f"Injector scorecard: {label}",
                  "Every bit position, flipped once and held once. Third-party receiver decides.",
                  "Pre-registered in docs/scorecard-prereg.md. RTL simulation. docs/scorecard.md")
    can_buffer(a.chrome)
    can_repro(a.chrome)


if __name__ == "__main__":
    main()
