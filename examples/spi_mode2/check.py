#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""examples/spi_mode2.s on the reference model, judged as SPI mode 2.

Mode 2 is CPOL=1, CPHA=0: the clock idles high, both ends sample on its
falling edge, and both change their data on its rising edge.

Two judges read the recorded pins. One is below, written from that sentence.
The other is sigrok's SPI decoder with cpol=1 and cpha=0, which this project
did not write. Each run is a full-duplex exchange with a device that is
simulated here and answers a set time after the edge it sees.

Then eight planted bugs, each of which must be caught. sigrok's decoder sees
seven; the eighth is a wrong bit rate, which the decoder does not judge.

    dune build && python3 examples/spi_mode2/check.py

Without sigrok-cli the first judge runs alone, unless REQUIRE_SIGROK is set.
"""

import argparse
import os
import random
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
CLOCK_HZ = 10_000_000
SCK, MOSI, MISO, CS_N = 0, 1, 2, 3
CONFIG = {"set_base": SCK, "set_count": 1, "out_base": MOSI, "out_count": 3,
          "in_base": MISO, "threshold": 8}
SETTLED = 5  # the program's first writes are done, and the device is not yet selected


def rev8(b):
    return int(f"{b:08b}"[::-1], 2)


def words(half, transfers):
    """The host's FIFO words: the half-period, then a word to a byte."""
    out = [half]
    for sent in transfers:
        out += [rev8(b) | (k == len(sent) - 1) << 8 for k, b in enumerate(sent)]
    return out


def run(pe_sim, program, half, transfers, cycles, config, stimulus):
    """The program's pin changes [(cycle, levels)] and the words it returns."""
    with tempfile.TemporaryDirectory() as d:
        paths = [os.path.join(d, name) for name in ("p.s", "tx", "stimulus")]
        for path, text in zip(paths, (
                program,
                "".join("%d\n" % w for w in words(half, transfers)),
                "".join("%d %02x\n" % s for s in stimulus))):
            with open(path, "w") as f:
                f.write(text)
        cmd = [pe_sim, "run", paths[0], "-tx", paths[1], "-stimulus", paths[2],
               "-cycles", str(cycles), "-config", ",".join("%s=%d" % kv for kv in config.items())]
        for pin in (SCK, MOSI, CS_N):
            cmd += ["-mode", "%d=pp" % pin]
        out = subprocess.run(cmd, capture_output=True, text=True)
    if out.returncode:
        sys.exit(out.stderr)
    rows = [line.split() for line in out.stdout.splitlines()]
    return ([(int(r[1]), int(r[2], 16)) for r in rows if r[0] == "pins"],
            [rev8(int(r[2]) & 0xFF) for r in rows if r[0] == "rx"])


def device(pins, responses, delay):
    """What a mode 2 device puts on MISO, [(cycle, level)]: the first bit when
    it is selected and the next at each rising edge of SCK, [delay] cycles
    after the edge. It has responses[k] for the k-th time it is selected, and
    answers 1 when it has run out."""
    out, k, sampled, last = [(0, 1)], -1, 0, pins[0][1]
    for cycle, now in pins[1:]:
        if cycle > SETTLED and not now >> CS_N & 1:
            select = last >> CS_N & 1
            if select:
                k, sampled = k + 1, 0
            elif last >> SCK & 1 and not now >> SCK & 1:
                sampled += 1
            if select or now >> SCK & 1 and not last >> SCK & 1:
                bits = "".join(f"{b:08b}" for b in responses[k]) if k < len(responses) else ""
                out.append((cycle + delay, int(bits[sampled]) if sampled < len(bits) else 1))
        last = now
    return out


def exchange(pe_sim, program, half, transfers, responses, delay=2, config=CONFIG):
    """One session. The clock does not depend on MISO, so a first run gives
    the edges the device answers and a second gives it the answers."""
    n = sum(map(len, transfers))
    cycles = 100 + (n + len(transfers)) * 8 * (2 * half + 14)
    first, _ = run(pe_sim, program, half, transfers, cycles, config, [(0, 0xFF)])
    miso = device(first, responses, delay)
    pins, received = run(pe_sim, program, half, transfers, cycles, config,
                         [(c, 0xFB | v << MISO) for c, v in miso])
    if pins != first:
        sys.exit("the pins moved with MISO")
    changes, out, answer = {c: v for c, v in pins}, [], dict(miso)
    level, m = 0xFF, 1
    for cycle in sorted(set(changes) | set(answer)):
        level, m = changes.get(cycle, level), answer.get(cycle, m)
        if cycle >= SETTLED:
            out.append((cycle, level & ~(1 << MISO) | m << MISO))
    return out, received, cycles


def judge(trace, half):
    """The transfers on the wires, [[(mosi, miso), ...], ...], and what breaks
    mode 2 or the program's documented timing."""
    transfers, errors, bits, fall, rise = [], [], [], None, None
    last = trace[0][1]
    if not last >> SCK & 1:
        errors.append("SCK idles low")
    for cycle, now in trace[1:]:
        was = [last >> p & 1 for p in range(4)]
        sck, mosi, miso, cs_n = (now >> p & 1 for p in range(4))
        if cs_n != was[CS_N]:
            if not (sck and was[SCK]):
                errors.append("chip select changed while SCK was low")
            if not cs_n:
                transfers.append([])
            elif bits:
                errors.append("deselected after %d bits" % len(bits))
            bits, fall, rise = [], None, None
        elif not cs_n:
            if mosi != was[MOSI] and not (sck and was[SCK]):
                errors.append("MOSI changed while SCK was low")
            if was[SCK] and not sck:  # the leading edge: both ends sample
                bits.append((was[MOSI], was[MISO]))
                if rise is not None and len(bits) > 1 and cycle - rise != half + 5:
                    errors.append("SCK high for %d cycles" % (cycle - rise))
                fall = cycle
                if len(bits) == 8:
                    transfers[-1].append(tuple(
                        int("".join(str(b[k]) for b in bits), 2) for k in (0, 1)))
                    bits = []
            elif sck and not was[SCK]:
                if fall is not None and cycle - fall != half + 4:
                    errors.append("SCK low for %d cycles" % (cycle - fall))
                rise = cycle
        last = now
    return transfers, sorted(set(errors))


def sigrok(trace, cycles):
    """The same, as sigrok's SPI decoder in mode 2 reads it."""
    with tempfile.NamedTemporaryFile("w", suffix=".vcd") as f:
        f.write("$timescale %d ns $end\n$scope module pins $end\n" % (1_000_000_000 // CLOCK_HZ))
        for p, name in enumerate(("sck", "mosi", "miso", "cs")):
            f.write("$var wire 1 %s %s $end\n" % (chr(33 + p), name))
        f.write("$upscope $end\n$enddefinitions $end\n")
        for cycle, now in trace:
            f.write("#%d\n" % cycle + "".join("%d%s\n" % (now >> p & 1, chr(33 + p)) for p in range(4)))
        f.write("#%d\n" % cycles)
        f.flush()
        found = []
        for line in ("mosi", "miso"):
            text = subprocess.run(
                ["sigrok-cli", "-I", "vcd", "-i", f.name, "-P",
                 "spi:clk=sck:mosi=mosi:miso=miso:cs=cs:cpol=1:cpha=0", "-A", "spi=%s-transfer" % line],
                capture_output=True, text=True, check=True).stdout
            found.append([[int(b, 16) for b in row.split(": ", 1)[1].split()]
                          for row in text.splitlines()])
    if [len(t) for t in found[0]] != [len(t) for t in found[1]]:
        return found
    return [list(zip(a, b)) for a, b in zip(*found)]


def swap(text, *pairs):
    for a, b in pairs:
        if text.count(a) != 1:
            sys.exit("the program has changed: %r is not in it once" % a)
        text = text.replace(a, b)
    return text


def bugs(program, mode0):
    """name, program, configuration, and whether sigrok's decoder sees it."""
    fall = "        set pins, 0         ; SCK falls: leading edge, both sides sample\n"
    out = "bit:    out pins, 1         ; MOSI = next bit, while SCK is high\n"
    rise = "        set pins, 1         ; SCK rises: the slave shifts its next bit out\n"
    sample = "        in pins, 1          ; MISO\n"
    return [
        ("the mode 0 program", mode0, CONFIG, True),
        ("SCK starts low", swap(program, ("set pins, 1         ; SCK idles high", "set pins, 0         ;")), CONFIG, True),
        ("MOSI changes on the falling edge", swap(
            program, (out, "bit:    nop\n"), (fall, fall + "        out pins, 1\n")), CONFIG, True),
        ("MISO read before the device has answered", swap(
            program, (sample, ""), (out, out.replace("bit:    ", "bit:    in pins, 1\n        "))), CONFIG, True),
        ("MISO read after the rising edge", swap(
            program, (sample, ""), (rise, rise.replace("set pins, 1 ", "set pins, 1 [5]") + sample)), CONFIG, True),
        ("seven bits to a byte", program, dict(CONFIG, threshold=7), True),
        ("chip select held between transfers", swap(program, ("jmp !x next", "jmp next")), CONFIG, True),
        ("the host's bit time ignored", swap(program, ("mov y, osr", "set y, 0")), CONFIG, False),
    ]


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--pe-sim", default=os.path.join(ROOT, "_build", "default", "bin", "pe_sim.exe"))
    a = ap.parse_args()
    with_sigrok = shutil.which("sigrok-cli") is not None
    if not with_sigrok:
        if os.environ.get("REQUIRE_SIGROK"):
            sys.exit("sigrok-cli is not installed")
        print("sigrok-cli is not installed: judged by the checker here alone")
    with open(os.path.join(ROOT, "examples", "spi_mode2.s")) as f:
        program = f.read()
    with open(os.path.join(ROOT, "examples", "spi_controller.s")) as f:
        mode0 = f.read()

    rng, bytes_ = random.Random(2), 0
    sessions = [([[0x9F, 0x00, 0xA5], [0x3C]], h) for h in (0, 1, 4)]
    sessions += [([[rng.randrange(256) for _ in range(rng.randint(1, 5))]
                   for _ in range(rng.randint(1, 3))], rng.randint(0, 9)) for _ in range(20)]
    for sent, half in sessions:
        responses = [[rng.randrange(256) for _ in t] for t in sent]
        want = [list(zip(s, r)) for s, r in zip(sent, responses)]
        trace, received, cycles = exchange(a.pe_sim, program, half, sent, responses)
        got, errors = judge(trace, half)
        if errors or got != want or received != sum(responses, []):
            sys.exit("H=%d: %s, %s for %s, host read %s" % (half, errors, got, want, received))
        if with_sigrok and sigrok(trace, cycles) != want:
            sys.exit("H=%d: sigrok reads %s for %s" % (half, sigrok(trace, cycles), want))
        bytes_ += len(received)
    print("%d sessions, %d bytes each way, H from 0 to 9: every byte right%s"
          % (len(sessions), bytes_, ", and to sigrok's SPI decoder in mode 2" if with_sigrok else ""))

    # The decoder's verdict follows the wires: one MOSI bit inverted between
    # two rising edges changes that byte and no other.
    sent, responses, half = [[0x9F, 0x00, 0xA5], [0x3C]], [[0x11, 0xEF, 0x5A], [0xC3]], 2
    want = [list(zip(s, r)) for s, r in zip(sent, responses)]
    trace, _, cycles = exchange(a.pe_sim, program, half, sent, responses)
    if with_sigrok:
        rises = [c for (_, x), (c, y) in zip(trace, trace[1:]) if y >> SCK & 1 and not x >> SCK & 1]
        flat = [(c, v ^ (1 << MOSI) if rises[9] <= c < rises[10] else v) for c, v in trace]
        if sigrok(flat, cycles) != [[(0x9F, 0x11), (0x20, 0xEF), (0xA5, 0x5A)], [(0x3C, 0xC3)]]:
            sys.exit("one damaged bit: sigrok reads %s" % sigrok(flat, cycles))
        print("one MOSI bit damaged on the wire: sigrok reads 20 for 00 and the rest as sent")

    for name, text, config, seen in bugs(program, mode0):
        trace, received, cycles = exchange(a.pe_sim, text, half, sent, responses, config=config)
        got, errors = judge(trace, half)
        here = bool(errors) or got != want or received != sum(responses, [])
        by = ["the checker here"] if here else []
        if with_sigrok:
            read = sigrok(trace, cycles)
            if read != want or received != sum(responses, []):
                by.append("sigrok")
            if ("sigrok" in by) != seen:
                sys.exit("%s: sigrok %s it" % (name, "caught" if "sigrok" in by else "missed"))
        if not here:
            sys.exit("%s: not caught" % name)
        print("  planted: %-42s caught by %s" % (name, " and ".join(by)))


if __name__ == "__main__":
    main()
