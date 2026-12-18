#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""The glitch shot of docs/video/script.md, for a terminal.

One run of the reference model: the same firmware (examples/sbus_tx.s) sends
the same SBUS message three times, and the output injector, armed once,
inverts one data bit of byte 6 in the second. sigrok's UART decoder reads the
whole recording. What is printed is what sigrok says; the script exits with an
error if that is not clean, one parity error, clean.

  dune build && python3 docs/video/glitch_take.py [--pause SECONDS]

--vcd FILE keeps the recording, for PulseView (decoder: UART, 100000 baud,
even parity, 2 stop bits, RX inverted).
"""

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "examples", "glitch"))
import glitch as g  # noqa: E402

BIT = g.CLOCK_HZ // g.SBUS_BAUD
RED, GREEN, DIM, OFF = ("\033[1;31m", "\033[32m", "\033[2m", "\033[0m") if sys.stdout.isatty() else ("",) * 4


def sigrok(vcd, what):
    """[(sample, text)] of one kind of annotation."""
    out = subprocess.run(
        ["sigrok-cli", "-I", "vcd", "-i", vcd, "-P",
         "uart:rx=line:baudrate=%d:parity=even:stop_bits=2.0:invert_rx=yes" % g.SBUS_BAUD,
         "-A", "uart=" + what, "--protocol-decoder-samplenum"],
        capture_output=True, text=True, check=True).stdout
    rows = [line.split(None, 2) for line in out.splitlines()]
    return [(int(r[0].split("-")[0]), r[2]) for r in rows]


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--pause", type=float, default=0, help="seconds between messages")
    ap.add_argument("--pe-sim", default=os.path.join(ROOT, "_build", "default", "bin", "pe_sim.exe"))
    ap.add_argument("--vcd", help="keep the recording here")
    a = ap.parse_args()
    if not shutil.which("sigrok-cli"):
        sys.exit("sigrok-cli is not installed")

    message = g.i2c2.SbusTx.message(g.SBUS_CHANNELS)
    wire = g.sbus_wire(message)
    settings, at = g.sbus_plan(message, g.SBUS_BYTE, g.SBUS_BIT, BIT)
    edges = sum(1 for k, v in enumerate(wire) if v != (wire[k - 1] if k else 0))
    # Past the whole first message, and the edge that takes the line to rest.
    inject = dict(settings, count=1 + edges + settings["count"])
    cycles = 12 * BIT * (3 * len(message) + 2)
    changes = g.simulate(
        a.pe_sim, "sbus_tx.s", 0, {"threshold": 8, "crc_poly": 1, "crc_init": 0, "crc_invert": 1},
        [BIT - 6] + 3 * message, cycles, inject)[1:]

    with tempfile.TemporaryDirectory() as scratch:
        base = os.path.join(scratch, "sbus")
        g.write_trace(base, changes, cycles)
        got = [int(text.split()[-1], 16) for _, text in sigrok(base + ".vcd", "rx-data")]
        errors = [t for t, _ in sigrok(base + ".vcd", "rx-parity-err")]
        if a.vcd:
            shutil.copy(base + ".vcd", a.vcd)

    n = len(message)
    if len(got) != 3 * n:
        sys.exit("sigrok read %d bytes of %d" % (len(got), 3 * n))
    # The VCD's samples count from its first change, the line coming to rest.
    start = next(t for t, v in changes if v == 1)
    each = [(t - (start - changes[0][0])) // (12 * BIT) for t in errors]  # the byte, of all 75

    print("examples/sbus_tx.s, loaded once. The same 25 bytes, three times.\n")
    found = []
    for k, name in enumerate(("injector off", "injector armed: one bit", "left alone")):
        time.sleep(a.pause)
        data = got[k * n:(k + 1) * n]
        bad = [b - k * n for b in each if b // n == k]
        found.append(([i for i in range(n) if data[i] != message[i]], bad))
        t0 = start + (k * n + g.SBUS_BYTE) * 12 * BIT
        bits = [[v for t, v in changes if t <= t0 + b * BIT + BIT // 2][-1] for b in range(12)]
        draw = "".join("▔▔▔" if b else "▁▁▁" for b in bits)
        colour = RED if bad else GREEN
        print("  %d. %-24s byte 6 on the wire  %s%s%s  0x%02X" % (k + 1, name, colour, draw, OFF,
                                                              data[g.SBUS_BYTE]))
        print("     %ssigrok: %s%s\n" % (colour, "PARITY ERROR, byte %d" % bad[0] if bad
                                        else "25 bytes, no error", OFF), flush=True)
    if found != [([], []), ([g.SBUS_BYTE], [g.SBUS_BYTE]), ([], [])]:
        sys.exit("not clean, one error, clean: %s" % found)
    print("%sReference model, in simulation. On the chip's RTL: test_glitch_sbus.%s" % (DIM, OFF))


if __name__ == "__main__":
    main()
