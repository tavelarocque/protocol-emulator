#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Damage one chosen bit on the wire, with unchanged firmware, and let the
protocol's own error check find it.

The output injector (INJ_CTRL, INJ_TIME; docs/isa.md) holds back one edge of
one pin by exactly one bit time, so one data bit reaches the wire as its
opposite. The firmware does not see it: the check it sends is the right one
for the data it meant to send, and the wrong one for the data on the wire.

  can    a CAN frame (examples/can_tx.s stuffs the bits and makes the CRC):
         one dominant data bit is sent recessive, so the CRC is wrong.
  sbus   an SBUS message (examples/sbus_tx.s makes each byte's parity): one
         data bit is inverted, so that byte's parity is wrong.

can_plan() and sbus_plan() work out which edge to aim at. can_session() and
sbus_session() are the host's side on a chip.

Run as a script, this does both on the reference model (pe_sim): it prints
the bits on the wire, checks that only the planned bit differs, and hands
the traces to a decoder, flex/can_check for CAN and sigrok's for SBUS (if
sigrok-cli is installed), which must find the error where it was put:

  dune build && python3 examples/glitch/glitch.py [--out DIR]

--out keeps the traces: "time_ns level" lines, as flex/can_check reads, and
VCD files, for a logic analyser's decoder.
"""

import argparse
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "host"))
sys.path.insert(0, os.path.join(ROOT, "flex", "can_check"))
import can_check  # noqa: E402
import i2c2_protocols as i2c2  # noqa: E402
import protocol_emulator as pe  # noqa: E402

CLOCK_HZ = 10_000_000

# --- CAN ----------------------------------------------------------------------

BITRATE = 62_500
IDENT, DATA = 0x123, [1, 2, 3]
TXD = 1
# The bit to damage: bit 2 of data byte 1, so 0x02 reaches the wire as 0x06.
BYTE, BIT = 1, 2
FIRST_DATA_BIT = 19  # in the frame: SOF, 11 of identifier, RTR, IDE, r0, 4 of DLC


def crc15(bits):
    crc = 0
    for b in bits:
        top = (crc >> 14) & 1
        crc = (crc << 1) & 0x7FFF
        if top ^ b:
            crc ^= 0x4599
    return crc


def frame_bits(ident, data):
    """A data frame from its start-of-frame bit to the end of its CRC, before
    stuffing."""
    bits = [0] + [(ident >> (10 - k)) & 1 for k in range(11)] + [0, 0, 0]
    bits += [(len(data) >> (3 - k)) & 1 for k in range(4)]
    for byte in data:
        bits += [(byte >> (7 - k)) & 1 for k in range(8)]
    crc = crc15(bits)
    return bits + [(crc >> (14 - k)) & 1 for k in range(15)]


def stuff(bits):
    """The bits on the wire, and for each the frame bit it is (None for a
    stuff bit)."""
    wire, source, run = [], [], 0
    for n, b in enumerate(bits):
        run = run + 1 if wire and wire[-1] == b else 1
        wire.append(b)
        source.append(n)
        if run == 5:
            wire.append(1 - b)
            source.append(None)
            run = 1
    return wire, source


def destuff(wire):
    """The frame bits, or None at a stuffing error."""
    bits, last, run = [], None, 0
    for b in wire:
        if run == 5:
            if b == last:
                return None
            last, run = b, 1
            continue
        run = run + 1 if b == last else 1
        last = b
        bits.append(b)
    return bits


def can_plan(ident, data, byte, bit, bit_cycles):
    """The injector settings that turn one data bit from 0 to 1 on the wire:
    arguments for Chip.inject_arm, and the bit's place on the wire.

    Only a bit that a falling edge starts can be named by that edge alone. A
    flip that would also change where the stuff bits fall is refused: the
    receiver would then see a stuffing error and not a CRC error."""
    if bit_cycles > 255:
        raise ValueError("a bit time must be at most 255 cycles (INJ_TIME)")
    bits = frame_bits(ident, data)
    wire, source = stuff(bits)
    target = FIRST_DATA_BIT + 8 * byte + (7 - bit)
    at = source.index(target)
    if wire[at] != 0 or wire[at - 1] != 1:
        raise ValueError("the bit is not a 0 that follows a 1 on the wire")
    damaged = list(wire)
    damaged[at] = 1
    seen = destuff(damaged)
    wanted = bits[:target] + [1] + bits[target + 1:]
    if seen != wanted:
        raise ValueError("flipping this bit would move the stuff bits")
    falls = sum(1 for k in range(at + 1) if wire[k] == 0 and (k == 0 or wire[k - 1] == 1))
    return {"pin": TXD, "edge": 2, "count": falls, "offset": 0, "length": bit_cycles}, at


def can_session(chip, image, ident=IDENT, data=DATA, byte=BYTE, bit=BIT,
                clock_hz=CLOCK_HZ, bitrate=BITRATE):
    """On a chip with a CAN node at the other end: send the frame three times
    with the same firmware. Injector off; armed for one bit; and not touched
    again, which shows it fires once. Returns, for each, whether a node
    acknowledged the frame and INJ_STATUS after it."""
    settings, _ = can_plan(ident, data, byte, bit, clock_hz // bitrate)
    can = pe.Can(chip, image, clock_hz=clock_hz, bitrate=bitrate)
    chip.inject_disarm()
    results = []
    for arm in (False, True, False):
        if arm:
            chip.inject_arm(**settings)
        results.append((can.send(ident, data), chip.inject_status()))
    return results


# --- SBUS ---------------------------------------------------------------------

SBUS_BAUD = 100_000
SBUS_CHANNELS = [992, 1500, 172, 992, 1811, 172, 992, 992, 1200, 800] + [992] * 6
# The bit to damage: bit 3 of the message's byte 6, so 0x37 is read as 0x3F.
SBUS_BYTE, SBUS_BIT = 6, 3


def sbus_wire(message):
    """The levels of a message's characters, a bit time each: a start bit
    (high), the 8 bits inverted, least significant first, the even parity
    bit inverted, two stop bits (low)."""
    wire = []
    for byte in message:
        bits = [(byte >> k) & 1 for k in range(8)]
        wire += [1] + [1 - b for b in bits] + [1 - sum(bits) % 2] + [0, 0]
    return wire


def sbus_plan(message, byte, bit, bit_cycles):
    """The injector settings that invert one data bit of one byte, and the
    bit's place on the wire. The bit must start with an edge: held back by
    one bit time, it leaves the line at the level before it for that bit."""
    if bit_cycles > 255:
        raise ValueError("a bit time must be at most 255 cycles (INJ_TIME)")
    wire = sbus_wire(message)
    at = 12 * byte + 1 + bit
    if wire[at] == wire[at - 1]:
        raise ValueError("the bit does not start with an edge")
    edges = sum(1 for k in range(at + 1) if wire[k] != (wire[k - 1] if k else 0))
    if edges > 255:
        raise ValueError("more than 255 edges before the bit (INJ_CTRL)")
    return {"pin": 0, "edge": 0, "count": edges, "offset": 0, "length": bit_cycles}, at


def sbus_session(chip, image, gap, channels=SBUS_CHANNELS, byte=SBUS_BYTE, bit=SBUS_BIT,
                 clock_hz=CLOCK_HZ):
    """On a chip: the same message three times, with the injector off, armed
    for one bit, and left alone. [gap] is called after each, to let the line
    rest. Returns INJ_STATUS after each message."""
    settings, _ = sbus_plan(i2c2.SbusTx.message(channels), byte, bit, clock_hz // SBUS_BAUD)
    sbus = i2c2.SbusTx(chip, image, clock_hz=clock_hz)
    chip.inject_disarm()
    status = []
    for arm in (False, True, False):
        if arm:
            chip.inject_arm(**settings)
        sbus.send(channels)
        gap()
        status.append(chip.inject_status())
    return status


# --- On the reference model ---------------------------------------------------


def simulate(pe_sim, program, pin, config, words, cycles, inject=None):
    """One pin's changes, [(cycle, level)], with every other input high."""
    with tempfile.NamedTemporaryFile("w", suffix=".tx") as tx:
        tx.write("".join("0x%04x\n" % w for w in words))
        tx.flush()
        cmd = [pe_sim, "run", os.path.join(ROOT, "examples", program),
               "-config", ",".join("%s=%s" % kv for kv in config.items()),
               "-mode", "%d=pp" % pin, "-tx", tx.name, "-cycles", str(cycles)]
        if inject:
            cmd += ["-inject", ",".join("%s=%d" % kv for kv in inject.items())]
        out = subprocess.run(cmd, capture_output=True, text=True)
    if out.returncode:
        sys.exit(out.stderr)
    changes = []
    for line in out.stdout.splitlines():
        f = line.split()
        if f and f[0] == "pins":
            level = (int(f[2], 16) >> pin) & 1
            if not changes or changes[-1][1] != level:
                changes.append((int(f[1]), level))
    return changes


def can_case(pe_sim):
    """Nothing else is on the bus, so no node acknowledges either frame."""
    bit_cycles = CLOCK_HZ // BITRATE
    config = {
        "out_base": TXD, "out_count": 1, "set_base": TXD, "set_count": 1, "in_base": 0,
        "threshold": 15, "timeout": 0, "timeout_vector": pe.Can.TX_LOST,
        "clkdiv": bit_cycles // 20, "autopull": 1, "crc_poly": pe.Can.CRC15, "crc_init": 0,
    }
    settings, at = can_plan(IDENT, DATA, BYTE, BIT, bit_cycles)
    wire, _ = stuff(frame_bits(IDENT, DATA))
    cycles = 24_000

    def run(inject):
        return simulate(pe_sim, "can_tx.s", TXD, config, pe.Can.tx_words(IDENT, DATA),
                        cycles, inject)

    return run, settings, at, wire, bit_cycles, 0, cycles


def sbus_case(pe_sim):
    bit_cycles = CLOCK_HZ // SBUS_BAUD
    message = i2c2.SbusTx.message(SBUS_CHANNELS)
    settings, at = sbus_plan(message, SBUS_BYTE, SBUS_BIT, bit_cycles)
    config = {"threshold": 8, "crc_poly": 1, "crc_init": 0, "crc_invert": 1}
    cycles = 12 * bit_cycles * (len(message) + 2)

    def run(inject):
        if inject:
            # pe_sim arms at cycle 0, so the first instruction, which takes
            # the line from its reset level to its resting one, counts too.
            inject = dict(inject, count=inject["count"] + 1)
        changes = simulate(pe_sim, "sbus_tx.s", 0, config, [bit_cycles - 6] + message,
                           cycles, inject)
        return changes[1:]  # from the resting level on

    return run, settings, at, sbus_wire(message), bit_cycles, 1, cycles


def wire_bits(changes, n, bit_cycles, start_level):
    """The first n bits on the wire, each read in its middle."""
    start = next(t for t, v in changes if v == start_level)
    bits, level, k = [], None, 0
    for b in range(n):
        while k < len(changes) and changes[k][0] <= start + b * bit_cycles + bit_cycles // 2:
            level = changes[k][1]
            k += 1
        bits.append(level)
    return bits


def write_trace(path, changes, cycles):
    ns = 1_000_000_000 // CLOCK_HZ
    with open(path + ".txt", "w") as f:
        f.write("".join("%d %d\n" % (t * ns, v) for t, v in changes))
        f.write("%d\n" % (cycles * ns))  # the end of the trace
    with open(path + ".vcd", "w") as f:
        f.write("$timescale %d ns $end\n$scope module pins $end\n" % ns)
        f.write("$var wire 1 ! line $end\n$upscope $end\n$enddefinitions $end\n")
        f.write("".join("#%d\n%d!\n" % (t, v) for t, v in changes))
        f.write("#%d\n" % cycles)


def check_can(out, at):
    """flex/can_check on both traces: no error but the missing acknowledge
    when clean, a CRC error as well when damaged."""
    for name in ("clean", "damaged"):
        with open(os.path.join(out, "can_%s.txt" % name)) as f:
            changes, end = can_check._parse(f)
        frames = can_check.decode(changes, BITRATE, end_ns=end)
        errors = [e["kind"] for f in frames for e in f["errors"] if e["kind"] != "ack_missing"]
        for f in frames:
            print("  can_check, %s: data %s, CRC received 0x%04X, computed 0x%04X: %s"
                  % (name, bytes(f["data"]).hex(" "), f["crc_received"], f["crc_computed"],
                     "CRC error" if errors else "CRC right"))
        if len(frames) != 1 or errors != (["crc"] if name == "damaged" else []):
            sys.exit("can_check did not find what was planned")


def check_sbus(out, at):
    """sigrok's UART decoder on both traces: no parity error when clean, one
    when damaged, on the parity bit of the byte that holds wire bit [at]."""
    if not shutil.which("sigrok-cli"):
        print("  sigrok-cli is not installed: not decoded")
        return
    bit_cycles = CLOCK_HZ // SBUS_BAUD
    for name in ("clean", "damaged"):
        path = os.path.join(out, "sbus_%s" % name)
        text = subprocess.run(
            ["sigrok-cli", "-I", "vcd", "-i", path + ".vcd", "-P",
             "uart:rx=line:baudrate=%d:parity=even:stop_bits=2.0:invert_rx=yes" % SBUS_BAUD,
             "-A", "uart=rx-parity-err", "--protocol-decoder-samplenum"],
            capture_output=True, text=True, check=True).stdout
        found = [int(line.split("-")[0]) for line in text.splitlines()]
        with open(path + ".txt") as f:
            rows = [line.split() for line in f]
        ns = 1_000_000_000 // CLOCK_HZ
        # The VCD's samples count from its first change.
        start = (int(next(r[0] for r in rows if r[1:] == ["1"])) - int(rows[0][0])) // ns
        bits = [round((t - start) / bit_cycles) for t in found]
        print("  sigrok, %s: parity errors at wire bits %s" % (name, bits))
        if bits != ([at - at % 12 + 9] if name == "damaged" else []):
            sys.exit("sigrok did not find what was planned")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--pe-sim", default=os.path.join(ROOT, "_build", "default", "bin", "pe_sim.exe"))
    ap.add_argument("--out", help="write the traces here")
    a = ap.parse_args()
    with tempfile.TemporaryDirectory() as scratch:
        if a.out:
            os.makedirs(a.out, exist_ok=True)
        run_cases(a.pe_sim, a.out or scratch)


def run_cases(pe_sim, out):
    for case, make, check in (("can", can_case, check_can), ("sbus", sbus_case, check_sbus)):
        run, settings, at, wire, bit_cycles, start_level, cycles = make(pe_sim)
        print("%s: injector %s" % (case, ", ".join("%s %d" % kv for kv in settings.items())))
        read = {}
        for name, inject in (("clean", None), ("damaged", settings)):
            changes = run(inject)
            read[name] = wire_bits(changes, len(wire), bit_cycles, start_level)
            print("  %-8s %s" % (name, "".join(map(str, read[name][max(0, at - 30):at + 31]))))
            write_trace(os.path.join(out, "%s_%s" % (case, name)), changes, cycles)
        differ = [k for k in range(len(wire)) if read["clean"][k] != read["damaged"][k]]
        print("  bits that differ, of %d: %s" % (len(wire), differ))
        if read["clean"] != wire or differ != [at]:
            sys.exit("not the one bit that was planned")
        check(out, at)


if __name__ == "__main__":
    main()
