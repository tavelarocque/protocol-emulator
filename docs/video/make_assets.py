#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Pre-render the pictures for the two-minute video into docs/video/assets/.

Every frame comes from evidence already in the repository:

  glitch-terminal   one run of docs/video/glitch_take.py (needs dune build
                    and sigrok-cli); its text is kept as glitch-terminal.txt
  glitch            docs/img/glitch.svg
  architecture      docs/img/architecture.svg
  layout-3d         docs/chip.html, the 3D view only (the v2.5 layout)
  census            docs/tour.html, section 2 only
  scorecard-*       docs/img/scorecard/*.svg, the injector scorecard heatmaps
  can-buffer        drawn from test/third_party/can/repro/out/{original,patched}.log
  can-repro         the same two logs, as a terminal
  upstream          OpenCores issues #18 and #29, quoted (checked 2026-12-20)
  end-card          the claim and the repository's address

  python3 docs/video/make_assets.py [--chrome PATH] [--skip-glitch] [--only NAME ...]

Each frame is a 1920x1080 PNG, rendered by headless Chrome twice: on a light
background into assets/light/ and on a dark one into assets/dark/. Figures
with a white background of their own sit on a white card in the dark set.
The HTML behind each PNG is kept in assets/html/, so a frame can be
re-rendered or restyled. Page captures are kept in assets/captures/.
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
THEMES = {
    "light": dict(bg="#fbfbf9", fg="#16181a", sub="#5b6166", rule="#d4d7da",
                  red="#bb3450", green="#147769", dim="#5b6166", card=False),
    "dark": dict(bg="#0f1720", fg="#e6edf3", sub="#9fb0c0", rule="#2b3a48",
                 red="#ff6b81", green="#5bd6a7", dim="#7d8b99", card=True),
}
ANSI = {"1;31": "r", "31": "r", "32": "g", "2": "d"}


def page(theme, body):
    t = THEMES[theme]
    card = ("background:#fff;border-radius:18px;padding:28px;box-sizing:border-box;"
            if t["card"] else "")
    return f"""<!DOCTYPE html><html><head><meta charset="utf-8"><style>
html,body{{margin:0;width:1920px;height:1080px;overflow:hidden;background:{t['bg']};
  font-family:{SANS};color:{t['fg']}}}
.frame{{box-sizing:border-box;width:1920px;height:1080px;padding:64px 96px;
  display:flex;flex-direction:column;justify-content:center}}
h1{{font-size:48px;margin:0 0 12px;font-weight:700}}
.sub{{font-size:28px;color:{t['sub']};margin:0 0 36px}}
.foot{{font-size:22px;color:{t['sub']};margin-top:28px}}
.fig{{display:block;margin:0 auto;{card}}}
.fig img{{display:block;width:100%}}
pre{{font-family:{MONO};font-size:30px;line-height:1.45;margin:0;color:{t['fg']};white-space:pre}}
.r{{color:{t['red']}}} .g{{color:{t['green']}}} .d{{color:{t['dim']}}}
blockquote{{margin:0 0 44px;padding:0 0 0 32px;border-left:6px solid {t['red']};
  font-size:34px;line-height:1.4}}
blockquote cite{{display:block;font-style:normal;font-size:24px;color:{t['sub']};margin-top:12px}}
.big{{font-size:84px;font-weight:700;line-height:1.15;margin:0 0 48px}}
.url{{font-family:{MONO};font-size:44px;margin:0}}
.end .foot{{font-size:30px;margin-top:40px}}
</style></head><body>{body}</body></html>"""


def render(chrome, name, make_body):
    """make_body(theme, rel) -> HTML body; rel is the path prefix from
    assets/html/ back to assets/."""
    for theme in THEMES:
        src = os.path.join(OUT, "html", f"{name}-{theme}.html")
        with open(src, "w") as f:
            f.write(page(theme, make_body(theme, "..")))
        png = os.path.join(OUT, theme, name + ".png")
        subprocess.run([chrome, "--headless=new", "--disable-gpu", "--hide-scrollbars",
                        "--force-device-scale-factor=1", "--window-size=1920,1080",
                        f"--screenshot={png}", "file://" + src],
                       check=True, capture_output=True)
    print("wrote", name, "(light, dark)")


def figure(chrome, name, path, title="", sub="", foot="", width=100):
    def body(theme, rel):
        src = html.escape(os.path.relpath(path, os.path.join(OUT, "html")))
        head = f"<h1>{title}</h1><p class=\"sub\">{sub}</p>" if title else ""
        tail = f'<p class="foot">{foot}</p>' if foot else ""
        return (f'<div class="frame">{head}<div class="fig" style="width:{width}%">'
                f'<img src="{src}"></div>{tail}</div>')
    render(chrome, name, body)


def terminal(chrome, name, text_html, size=30):
    render(chrome, name, lambda theme, rel:
           f'<div class="frame"><pre style="font-size:{size}px">{text_html}</pre></div>')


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
        cls = ANSI.get(m.group(1))
        if cls:
            out.append(f'<span class="{cls}">')
            open_span = True
    if open_span:
        out.append("</span>")
    return "".join(out)


def capture(chrome, url, png, scale=1, extra=()):
    subprocess.run([chrome, "--headless=new", "--hide-scrollbars", "--window-size=1920,1080",
                    f"--force-device-scale-factor={scale}", "--virtual-time-budget=8000",
                    f"--screenshot={png}", url, *extra], check=True, capture_output=True)


def crop(png, out, x, y, w, h):
    subprocess.run(["sips", "--cropToHeightWidth", str(h), str(w), "--cropOffset",
                    str(y), str(x), png, "--out", out], check=True, capture_output=True)


# ---------------------------------------------------------------------------

def glitch_terminal(chrome, skip):
    ans = os.path.join(OUT, "captures", "glitch-terminal.ans")
    if not skip:
        take = os.path.join(ROOT, "docs", "video", "glitch_take.py")
        # script(1) gives the take a terminal, so it prints its colours.
        with tempfile.TemporaryDirectory() as d:
            log = os.path.join(d, "take.txt")
            subprocess.run(["script", "-q", log, sys.executable, take], check=True,
                           capture_output=True, cwd=ROOT)
            with open(log, encoding="utf-8", errors="replace") as f:
                raw = f.read().replace("\r\n", "\n").replace("\x04", "").replace("\x08", "")
        raw = re.sub(r"^\^D", "", raw).strip()
        with open(ans, "w") as f:
            f.write(raw + "\n")
        with open(os.path.join(OUT, "glitch-terminal.txt"), "w") as f:
            f.write(re.sub(r"\x1b\[[0-9;]*m", "", raw) + "\n")
    with open(ans) as f:
        raw = f.read().strip()
    terminal(chrome, "glitch-terminal",
             "$ python3 docs/video/glitch_take.py\n\n" + ansi_to_html(raw))


def layout_3d(chrome):
    with tempfile.TemporaryDirectory() as d:
        full = os.path.join(d, "chip.png")
        capture(chrome, "file://" + os.path.join(ROOT, "docs", "chip.html"), full, scale=2,
                extra=("--use-angle=swiftshader", "--enable-unsafe-swiftshader"))
        # The 3D panel only: the page's own figures are v2.5's.
        out = os.path.join(OUT, "captures", "layout-3d.png")
        crop(full, out, 512, 432, 1732, 900)
    figure(chrome, "layout-3d", out, "The layout",
           "Tiny Tapeout flow, IHP 130 nm, 8x4 tiles. This view is the v2.5 layout.",
           "docs/chip.html. Designed for tapeout; timing closes at 40 MHz.", width=84)


def census(chrome):
    with tempfile.TemporaryDirectory() as d:
        page_copy = os.path.join(d, "tour.html")
        with open(os.path.join(ROOT, "docs", "tour.html")) as f:
            text = f.read()
        style = ("<style>.sheet > *:not(#census){display:none !important}"
                 "#census .tiles ~ *{display:none !important}body{zoom:1.5}</style>")
        with open(page_copy, "w") as f:
            f.write(text.replace("</body>", style + "</body>"))
        out = os.path.join(OUT, "captures", "census.png")
        capture(chrome, "file://" + page_copy, out)
    figure(chrome, "census", out, width=92)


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
    _, _, pstored, packed = repro_log("patched")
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
           f'<title>A clean CAN frame stored with a stale byte</title>',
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
    figure(chrome, "can-buffer", path,
           "A clean frame, stored wrong",
           "OpenCores CAN controller, freecores/can 470f0e7, in RTL simulation",
           "No chip, firmware or injector: frames bit-banged from the CAN spec onto the "
           "controller's RX pin. test/third_party/can/repro", width=86)


def can_repro(chrome):
    keep = re.compile(r"^(===|frame|  after|  acknowledged|  stored|RESULT|\s+\d+ ns  tmp_fifo)")
    blocks = []
    for name in ("original", "patched"):
        text, *_ = repro_log(name)
        out = []
        for line in text.splitlines():
            if not keep.match(line):
                continue
            line = line.replace("(stuff bit in data byte 1) inverted", "inverted")
            line = re.sub(r"^frame 1: ID 123, DLC 8, data \w+;", "frame 1: ID 123, DLC 8,", line)
            e = html.escape(line)
            if line.startswith("RESULT"):
                e = f'<span class="{"g" if "matches" in line else "r"}">{e}</span>'
            elif line.startswith("==="):
                e = f'<span class="d">{e}</span>'
            out.append(e)
        blocks.append("\n".join(out))
    terminal(chrome, "can-repro", "$ test/third_party/can/repro/run.sh\n\n" + "\n\n".join(blocks),
             size=23)


def upstream(chrome):
    # Quoted verbatim from the OpenCores tracker, read 2026-12-20.
    quotes = [
        ("After an error frame, the trnasmitting node sends the packet again, but at the "
         "receiving nodes, the byte_cnt is not reset. This gives wrong data in the received "
         "message.",
         "OpenCores CAN issue #18, opened 2009-01-20, still open. "
         "opencores.org/projects/can/issues/18"),
        ("In case a frame started correctly and in the middle of the data an error happens, "
         "the byte_cnt is not reset and the next frame starts to write the data at the wrong "
         "index.",
         "OpenCores CAN issue #29, opened 2013-03-07, still open. "
         "opencores.org/projects/can/issues/29"),
    ]
    def body(theme, rel):
        qs = "".join(f"<blockquote>{html.escape(q)}<cite>{html.escape(c)}</cite></blockquote>"
                     for q, c in quotes)
        return (f'<div class="frame"><h1>Reported upstream, never fixed</h1>'
                f'<p class="sub">Neither proposed patch was applied. Both also fix the '
                f'reproduction.</p>{qs}</div>')
    render(chrome, "upstream", body)


def end_card(chrome):
    def body(theme, rel):
        return ('<div class="frame end"><p class="big">A protocol emulator that can also act as the faulty part.</p>'
                '<p class="url">github.com/tavelarocque/protocol-emulator</p>'
                '<p class="foot">RTL simulation, formal proof and a finished layout. '
                'Designed for tapeout; timing closes at 40 MHz.</p></div>')
    render(chrome, "end-card", body)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--chrome", default=os.environ.get("CHROME", CHROME))
    ap.add_argument("--skip-glitch", action="store_true",
                    help="reuse captures/glitch-terminal.ans instead of a new take")
    ap.add_argument("--only", nargs="+", help="render only these frames")
    a = ap.parse_args()
    if not os.path.exists(a.chrome) and not shutil.which(a.chrome):
        sys.exit("headless Chrome not found; pass --chrome")
    for sub in ("light", "dark", "html", "captures"):
        os.makedirs(os.path.join(OUT, sub), exist_ok=True)
    c = a.chrome
    names = dict(can="CAN, OpenCores controller", usb="Low-speed USB, usbhostslave device",
                 uart="UART, verilog-uart", i2c="I2C, verilog-i2c slave",
                 sbus="SBUS, sigrok's decoders")
    frames = [
        ("glitch-terminal", lambda: glitch_terminal(c, a.skip_glitch)),
        ("glitch", lambda: figure(c, "glitch", os.path.join(ROOT, "docs", "img", "glitch.svg"))),
        ("architecture", lambda: figure(c, "architecture",
                                        os.path.join(ROOT, "docs", "img", "architecture.svg"),
                                        width=66)),
        ("layout-3d", lambda: layout_3d(c)),
        ("census", lambda: census(c)),
    ]
    for rx, label in names.items():
        frames.append((f"scorecard-{rx}", lambda rx=rx, label=label: figure(
            c, f"scorecard-{rx}", os.path.join(ROOT, "docs", "img", "scorecard", f"{rx}.svg"),
            f"Injector scorecard: {label}",
            "Every reachable position of one test frame, flipped once and held once. "
            "A third-party receiver decides.",
            "Pre-registered in docs/scorecard-prereg.md. RTL simulation. docs/scorecard.md")))
    frames += [("can-buffer", lambda: can_buffer(c)), ("can-repro", lambda: can_repro(c)),
               ("upstream", lambda: upstream(c)), ("end-card", lambda: end_card(c))]
    unknown = set(a.only or ()) - {n for n, _ in frames}
    if unknown:
        sys.exit("no such frame: " + ", ".join(sorted(unknown)))
    for name, make in frames:
        if not a.only or name in a.only:
            make()

if __name__ == "__main__":
    main()
