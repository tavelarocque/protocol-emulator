#!/usr/bin/env python3
"""Puts the laid-out chip into docs/chip.html: every cell where the tools
placed it, every routed wire, the power grid and the pins.

The inputs are the layout's own files, from the `gds` job's `GDS_logs`
artifact (runs/wokwi/final/), not from this repository:

    gh run download RUN -n GDS_logs -D gds_logs
    python3 docs/chip_layout.py \\
        gds_logs/runs/wokwi/final/def/tt_um_tavelarocque_protocol_emulator.def \\
        gds_logs/runs/wokwi/final/gds/tt_um_tavelarocque_protocol_emulator.gds \\
        --splice docs/chip.html

The DEF gives placements, routing, the power grid and the pins. The GDS
gives each cell's size: the box on its prBoundary layer (189). Coordinates
are stored in steps of 30 nm, so the 8x4 die fits in 16 bits.

Each cell gets a block, for colour:
  - flip-flops by the name of the register they hold, which is the name of
    the net their Q output drives (Hardcaml's names survive synthesis):
    host_* and cfg_* the SPI port and registers (cfg_t2_* and cfg_t3_*
    included: the PAIR register points the host's two register banks at
    threads 2 and 3), t0_* to t3_* the four threads, their tx/rx_mem, rd
    and wr the FIFOs, pins_sync* the synchronisers, smp_* the bit sampler,
    buf_* and cap_* the packet buffer and the pin capture;
  - the four 256-word SRAM macros (sram0 to sram3, one per thread) are the
    program memory, the 1024-word one (sram_buf) the packet buffer; cells
    on the uio pins' nets are the pin logic, on ui_in[0..2] and
    uo_out[0..6] the SPI port, on uo_out[7] the capture's done flag, which
    is the buffer's;
  - the clock tree by instance name (clkbuf*, clkload*); decap, fill and
    antenna cells are filler;
  - every other cell, anonymous flip-flops included, takes the block of the
    nearest of those through the netlist (a breadth-first walk over signal
    nets of at most 64 pins). This is approximate, as any such colouring is.
"""
import argparse
import base64
import collections
import gzip
import json
import re
import struct
import sys

STEP = 30  # nm per stored unit
LAYERS = ["Metal1", "Metal2", "Metal3", "Metal4", "Metal5", "TopMetal1", "TopMetal2"]
# Appended to, never reordered: the page reads each cell's block as an index.
BLOCKS = ["spi", "pmem", "t0", "t1", "fifo", "chain", "pins", "sync", "clock",
          "filler", "other", "buffer", "sampler", "t2", "t3"]
ORIENT = {"N": 0, "S": 1, "FN": 2, "FS": 3, "E": 4, "W": 5, "FE": 6, "FW": 7}
BIG_NET = 64


def cell_sizes(gds_path):
    """Each structure's prBoundary (layer 189) box, in nm."""
    data = open(gds_path, "rb").read()
    i, cur, layer, inside = 0, None, None, False
    sizes = {}
    while i < len(data):
        ln, rt = struct.unpack(">HB", data[i:i + 3])
        body = data[i + 4:i + ln]
        if ln == 0:
            break
        i += ln
        if rt == 0x06:
            cur = body.rstrip(b"\0").decode()
        elif rt == 0x08:
            inside, layer = True, None
        elif rt == 0x0D:
            layer = struct.unpack(">h", body)[0]
        elif rt == 0x10 and inside and layer == 189:
            xs = struct.unpack(">%di" % (len(body) // 4), body)
            w, h = max(xs[0::2]) - min(xs[0::2]), max(xs[1::2]) - min(xs[1::2])
            sizes[cur] = (w, h)
        elif rt == 0x11:
            inside = False
    return sizes


def section(text, name):
    start = re.search(r"^%s \d+ ;" % name, text, re.M)
    end = text.index("\nEND %s" % name, start.end())
    return text[start.end():end]


def statements(body):
    """The section's '- name ... ;' statements."""
    return [s.strip() for s in re.split(r"(?m)^\s*- ", body) if s.strip()]


def unesc(name):
    return name.replace("\\", "")


def segments(route):
    """(layer, x1, y1, x2, y2) for each wire in a ROUTED/NEW chain."""
    out = []
    for part in re.split(r"\b(?:ROUTED|NEW)\b", route)[1:]:
        toks = part.replace("(", " ( ").replace(")", " ) ").split()
        if not toks or toks[0] not in LAYERS:
            continue
        layer = LAYERS.index(toks[0])
        pts, k = [], 1
        while k < len(toks):
            if toks[k] == "RECT":
                break
            if toks[k] == "(":
                x, y = toks[k + 1], toks[k + 2]
                px, py = (pts[-1] if pts else (None, None))
                pts.append((px if x == "*" else int(x), py if y == "*" else int(y)))
                k = toks.index(")", k) + 1
            else:
                k += 1
        for a, b in zip(pts, pts[1:]):
            if a != b:
                out.append((layer, a[0], a[1], b[0], b[1]))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("def_path")
    ap.add_argument("gds_path")
    ap.add_argument("--splice", help="replace the layout data in this page")
    args = ap.parse_args()
    text = open(args.def_path).read()
    sizes = cell_sizes(args.gds_path)
    u = lambda v: round(v / STEP)

    die = list(map(int, re.search(r"DIEAREA \( 0 0 \) \( (\d+) (\d+) \)", text).groups()))

    # Components.
    comps = []
    for s in statements(section(text, "COMPONENTS")):
        m = re.match(r"(\S+) (\S+) .*?\+ (?:PLACED|FIXED) \( (-?\d+) (-?\d+) \) (\S+)", s, re.S)
        comps.append((unesc(m.group(1)), m.group(2), int(m.group(3)), int(m.group(4)), m.group(5)))
    index = {c[0]: i for i, c in enumerate(comps)}
    types = sorted({c[1] for c in comps})
    missing = [t for t in types if t not in sizes]

    # Nets: connections and wires.
    net_pins, wires, qnet = {}, [], {}
    for s in statements(section(text, "NETS")):
        name = unesc(s.split()[0])
        conns = re.findall(r"\( (\S+) (\S+) \)", s.split("+")[0])
        net_pins[name] = conns
        for c, p in conns:
            if p == "Q" and c in index:
                qnet[index[c]] = name
        if "ROUTED" in s:
            wires.extend(segments(s[s.index("ROUTED") - 2:]))

    # Power grid.
    special = []
    for s in statements(section(text, "SPECIALNETS")):
        for m in re.finditer(r"(Metal\d|TopMetal\d) (\d+) \+ SHAPE \w+ \( (\d+) (\d+) \) \( (\S+) (\S+) \)", s):
            l, w, x1, y1, x2, y2 = m.groups()
            if int(w) == 0:
                continue
            x2 = x1 if x2 == "*" else x2
            y2 = y1 if y2 == "*" else y2
            special.append([u(int(x1)), u(int(y1)), u(int(x2)), u(int(y2)), u(int(w)), LAYERS.index(l)])

    # Pins.
    pins = {}
    for s in statements(section(text, "PINS")):
        m = re.search(r"PLACED \( (-?\d+) (-?\d+) \)", s)
        if m:
            pins[unesc(s.split()[0])] = [u(int(m.group(1))), u(int(m.group(2)))]

    # Registers: flip-flops grouped by the net their Q drives.
    regs = collections.defaultdict(dict)
    for ci, net in qnet.items():
        net = net.replace("u_protocol_emulator.", "")
        m = re.match(r"(.*)\[(\d+)\]$", net)
        base, bit = (m.group(1), int(m.group(2))) if m else (net, 0)
        regs[base][bit] = ci
    regs = {r: [b[k] for k in sorted(b)] for r, b in regs.items()}

    # Blocks.
    block = [None] * len(comps)

    def reg_block(r):
        if re.match(r"(host_|cfg_)", r):
            return "spi"
        if re.match(r"t[0-3]_(tx|rx)_(mem_\d|rd|wr)$", r):
            return "fifo"
        m = re.match(r"(t[0-3])_", r)
        if m:
            return m.group(1)
        if r.startswith("pins_sync"):
            return "sync"
        if r.startswith("smp_"):
            return "sampler"
        if r.startswith(("buf_", "cap_")):
            return "buffer"
        return None

    for r, cis in regs.items():
        b = reg_block(r)
        for ci in cis:
            block[ci] = b
    macros = {}
    for i, (name, typ, *_rest) in enumerate(comps):
        short = typ.replace("sg13cmos5l_", "")
        if re.match(r"(decap|fill|antenna)", short):
            block[i] = "filler"
        elif re.match(r"(clkbuf|clkload|clkinv)", name):
            block[i] = "clock"
        elif typ.startswith("RM_IHPSG13"):
            block[i] = "buffer" if "1024" in typ else "pmem"
            macros[name.replace("u_protocol_emulator.", "")] = i
    for net, conns in net_pins.items():
        pin = [p for c, p in conns if c == "PIN"]
        if not pin:
            continue
        p = pin[0]
        b = ("pins" if p.startswith("uio_") else
             "buffer" if p == "uo_out[7]" else
             "spi" if re.match(r"ui_in\[[0-2]\]|uo_out\[[0-6]\]", p) else None)
        for c, _ in conns:
            if b and c in index and block[index[c]] is None:
                block[index[c]] = b

    comp_nets = collections.defaultdict(list)
    for net, conns in net_pins.items():
        if len(conns) > BIG_NET:
            continue
        for c, _ in conns:
            if c in index:
                comp_nets[index[c]].append(net)
    frontier = collections.deque(i for i, b in enumerate(block) if b not in (None, "filler", "clock"))
    while frontier:
        i = frontier.popleft()
        for net in comp_nets[i]:
            for c, _ in net_pins[net]:
                j = index.get(c)
                if j is not None and block[j] is None:
                    block[j] = block[i]
                    frontier.append(j)
    block = [b or "other" for b in block]

    # Pack.
    n = len(comps)
    tix = {t: k for k, t in enumerate(types)}
    cb = (struct.pack("<%dH" % n, *[u(c[2]) for c in comps])
          + struct.pack("<%dH" % n, *[u(c[3]) for c in comps])
          + bytes(tix[c[1]] for c in comps)
          + bytes(BLOCKS.index(b) for b in block)
          + bytes(ORIENT.get(c[4], 0) for c in comps))
    wires = [(l, u(x1), u(y1), u(x2), u(y2)) for l, x1, y1, x2, y2 in wires]
    wires.sort(key=lambda w: (w[0], w[2], w[1]))
    layer_counts = [sum(1 for w in wires if w[0] == l) for l in range(len(LAYERS))]
    sx, sy, dx, dy = [], [], [], []
    ax = ay = 0
    for _, x1, y1, x2, y2 in wires:
        sx.append((x1 - ax) & 0xFFFF)
        sy.append((y1 - ay) & 0xFFFF)
        ax, ay = x1, y1
        dx.append(x2 - x1)
        dy.append(y2 - y1)
    m = len(wires)
    sb = struct.pack("<%dH" % (2 * m), *(sx + sy)) + struct.pack("<%dh" % (2 * m), *(dx + dy))

    def pack(b):
        return base64.b64encode(gzip.compress(b, 9, mtime=0)).decode()

    meta = {
        "pins": pins,
        "unit_nm": STEP,
        "die": [u(die[0]), u(die[1])],
        "cell_types": [{"name": t, "w": u(sizes.get(t, (0, 0))[0]), "h": u(sizes.get(t, (0, 0))[1])} for t in types],
        "blocks": BLOCKS,
        "layers": LAYERS,
        "counts": {"cells": n, "segs": m, "special": len(special)},
        "block_counts": dict(collections.Counter(block)),
        "regs": regs,
        "macros": macros,
        "missing_sizes": missing,
        "layer_counts": layer_counts,
        "special": special,
    }
    layout = json.dumps({"meta": meta, "cells": pack(cb), "segs": pack(sb)}, separators=(",", ":"))
    # The counts the layout's metrics.json reports: standard cells are all
    # but the fill and decap cells (antenna diodes count) and the macros.
    shorts = [c[1].replace("sg13cmos5l_", "") for c in comps]
    fill = sum(1 for s in shorts if re.match(r"(decap|fill)", s))
    nmac = sum(1 for c in comps if c[1].startswith("RM_IHPSG13"))
    kinds = collections.Counter(
        "flop" if s.startswith("dfrbpq") else "delay" if s.startswith("dlygate") else
        "antenna" if s.startswith("antenna") else "fill" if re.match(r"(decap|fill)", s) else
        "macro" if s.startswith("RM_IHPSG13") else "other" for s in shorts)
    other = collections.Counter(shorts[i] for i, b in enumerate(block) if b == "other")
    summary = (f"{n} cells: {n - fill - nmac} standard cells, {nmac} macros {sorted(macros)}, {fill} fill and decap; "
               f"kinds {dict(sorted(kinds.items()))}; {m} wire segments, "
               f"{len(special)} power shapes, {len(pins)} pins, {len(regs)} registers, "
               f"blocks {dict(sorted(collections.Counter(block).items()))}, unassigned {dict(other)}, missing sizes {missing}")
    print(summary, file=sys.stderr)
    if args.splice:
        page = open(args.splice).read()
        tag = '<script type="application/json" id="layout-data">'
        a = page.index(tag) + len(tag)
        b = page.index("</script>", a)
        open(args.splice, "w").write(page[:a] + layout + page[b:])
    else:
        print(layout)


if __name__ == "__main__":
    main()
