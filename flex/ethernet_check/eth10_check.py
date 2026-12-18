#!/usr/bin/env python3
"""Check digital 10BASE-T transmissions from VCD or time_ns,TD+[,TD-] changes."""

import argparse
import json
import math
import re
import sys


HALF_NS = 50
INTERVAL_TOL_NS = 8  # Two edges displaced in opposite directions by 4 ns.
PREAMBLE = "10" * 28
SFD = "10101011"  # Time order, first bit at left.


def crc32(data):
    """IEEE 802.3 FCS, reflected representation of polynomial 0x04c11db7."""
    crc = 0xffffffff
    for byte in data:
        crc ^= byte
        for _ in range(8):
            crc = (crc >> 1) ^ (0xedb88320 if crc & 1 else 0)
    return crc ^ 0xffffffff


def line_level(plus, minus=None, oe_plus="1", oe_minus="1"):
    if oe_plus == "0" and (minus is None or oe_minus == "0"):
        return "idle"
    if plus == "z" and minus in (None, "z"):
        return "idle"
    if oe_plus != "1" or oe_minus != "1" or plus not in "01":
        return "unknown"
    if minus is None:
        return plus
    if minus not in "01":
        return "unknown"
    return "idle" if plus == minus else plus


def read_text(stream):
    changes = []
    width = None
    for number, line in enumerate(stream, 1):
        fields = line.partition("#")[0].replace(",", " ").lower().split()
        if not fields:
            continue
        width = width or len(fields)
        if (width not in (2, 3) or len(fields) != width
                or any(x not in ("0", "1", "x", "z") for x in fields[1:])):
            raise ValueError(f"line {number}: expected time_ns,TD+[,TD-]")
        t = float(fields[0])
        if not math.isfinite(t) or t < 0 or (changes and t <= changes[-1][0]):
            raise ValueError(f"line {number}: expected increasing times in ns")
        changes.append((t, line_level(*fields[1:])))
    return changes, width == 3


def vcd_header(stream, names):
    """Map exact hierarchical bit names to VCD identifiers and LSB offsets."""
    scope = []
    selected = {}
    scale = None
    for line in stream:
        statement = line.strip()
        if not statement.startswith("$"):
            continue
        while not statement.endswith("$end"):
            part = stream.readline()
            if not part:
                raise ValueError("incomplete VCD header")
            statement += " " + part.strip()
        words = statement.split()
        if words[0] == "$timescale":
            match = re.fullmatch(r"(1|10|100)([munpf]?s)", "".join(words[1:-1]))
            if not match:
                raise ValueError("bad VCD timescale")
            units = dict(s=1e9, ms=1e6, us=1e3, ns=1, ps=1e-3, fs=1e-6)
            scale = int(match[1]) * units[match[2]]
        elif words[0] == "$scope":
            scope.append(words[2])
        elif words[0] == "$upscope":
            scope.pop()
        elif words[0] == "$var":
            width, code = int(words[2]), words[3]
            path = ".".join(scope + ["".join(words[4:-1])])
            bus = re.fullmatch(r"(.+)\[(\d+):(\d+)\]", path)
            for key, name in names.items():
                if width == 1 and name == path:
                    selected[key] = (code, 0)
                elif bus and name:
                    bit = re.fullmatch(re.escape(bus[1]) + r"\[(\d+)\]", name)
                    left, right = int(bus[2]), int(bus[3])
                    if bit and min(left, right) <= int(bit[1]) <= max(left, right):
                        selected[key] = (code, abs(int(bit[1]) - right))
        elif words[0] == "$enddefinitions":
            break
    if scale is None:
        raise ValueError("missing VCD timescale")
    for key, name in names.items():
        if name and key not in selected:
            raise ValueError(f"VCD bit not found: {name}")
    return scale, selected


def read_vcd(stream, **names):
    scale, selected = vcd_header(stream, names)
    values = {code: "x" for code, _ in selected.values()}
    changes = []

    def sample():
        levels = {}
        for key, (code, offset) in selected.items():
            value = values[code]
            # A shortened vector has implicit zeroes, or extends leading X/Z.
            fill = value[0] if value[0] in "xz" else "0"
            levels[key] = value[-1-offset] if offset < len(value) else fill
        level = line_level(**levels)
        if not changes or changes[-1][1] != level:
            changes.append((tick * scale, level))

    # Sample only after all updates at a timestamp, including both sides of a pair.
    tick, dirty = 0, False
    for line in stream:
        line = line.strip()
        if not line:
            continue
        if line[0] == "#":
            new_tick = int(line[1:])
            if new_tick < tick:
                raise ValueError("non-monotonic VCD time")
            if new_tick != tick and dirty:
                sample()
                dirty = False
            tick = new_tick
            continue
        if line[0] in "bB":
            value, code = line[1:].split()
        elif line[0] in "01xXzZ":
            value, code = line[0], line[1:]
        else:
            continue
        if code in values:
            values[code] = value.lower()
            dirty = True
    if dirty:
        sample()
    return changes, "minus" in selected


def bursts(changes, differential):
    """Separate packets using quiet gaps well below the 9.6 us interframe gap."""
    group = []
    previous = None
    for t, level in changes:
        if level == previous:
            continue
        previous = level
        if group and t - group[-1][0] > 1000:
            yield group
            group = []
        if not group and (level in ("idle", "unknown") or (not differential and level == "0")):
            continue
        group.append((t, level))
    if group:
        yield group


def check_mac(bits, result, errors):
    # Locate a shortened preamble too. Never accept a shifted SFD as valid.
    pos = bits.rfind(SFD, 0, 64)
    if pos < 0:
        errors.append("missing or damaged SFD")
        return
    result["preamble_bits"] = pos
    result["sfd"] = "d5"
    if bits[:pos] != PREAMBLE:
        errors.append("short or damaged preamble")
    data = bits[pos+8:]
    if len(data) % 8:
        errors.append("partial octet")
        return
    frame = bytes(int(data[i:i+8][::-1], 2) for i in range(0, len(data), 8))
    result["frame_bytes"] = len(frame)
    if len(frame) < 64:
        errors.append("runt frame")
    if len(frame) < 18:
        return
    field = int.from_bytes(frame[12:14], "big")
    payload = frame[14:-4]
    expected = crc32(frame[:-4])
    received = int.from_bytes(frame[-4:], "little")
    result.update(destination=frame[:6].hex(":"), source=frame[6:12].hex(":"),
                  type_length=field, payload_hex=payload.hex(),
                  fcs=f"{received:08x}", computed_fcs=f"{expected:08x}")
    if field <= 1500:
        if len(payload) != max(46, field):
            errors.append("length field disagrees with data and padding")
        result.update(payload_hex=payload[:field].hex(), pad_hex=payload[field:].hex())
    if expected != received:
        errors.append("FCS mismatch")


def check_frame(edges, differential):
    errors = []
    result = dict(kind="frame", start_ns=edges[0][0], errors=errors)
    # TD+ alone is assumed low at idle. A pair must return to zero differential.
    if edges[-1][1] == "idle" or (not differential and edges[-1][1] == "0"):
        hold = edges[-1][0] - edges[-2][0]
        result["tp_idl_ns"] = round(hold, 6)
        if hold < 200 - 1e-6:
            errors.append("TP_IDL shorter than 200 ns")
        edges = edges[:-1]
    else:
        errors.append("missing return to idle")
    if edges[-1][1] != "1":
        errors.append("TP_IDL must start positive")
    if any(level not in ("0", "1") for _, level in edges):
        errors.append("unknown or non-complementary drive inside frame")
    else:
        decode_manchester(edges, differential, result, errors)
    result["valid"] = not errors
    return result


def decode_manchester(edges, differential, result, errors):
    # With both pins, the first negative half-cell is observable. On TD+
    # alone it can merge with idle, leaving the first rising midpoint.
    boundary = differential
    centers = [] if boundary else ["1"]
    steps, worst = 0, 0
    missing = False
    for (a, _), (b, level) in zip(edges, edges[1:]):
        dt = b - a
        count = 1 if dt < 75 else 2
        worst = max(worst, abs(dt - count * HALF_NS))
        if boundary and count == 2:
            missing = True  # Every bit MUST have a transition at its center.
        steps += count
        if count == 1:
            boundary = not boundary
        if not boundary:
            centers.append(level)  # Rising = one, falling = zero.
    elapsed = edges[-1][0] - edges[0][0]
    result.update(bit_period_ns=round(2 * elapsed / steps, 6),
                  worst_half_bit_deviation_ns=round(worst, 6))
    if worst > INTERVAL_TOL_NS + 1e-6:
        errors.append("edge interval outside tolerance")
    # Allow 100 ppm plus uncertainty at the two measurement endpoints.
    if abs(elapsed - steps * HALF_NS) > steps * HALF_NS * 1e-4 + INTERVAL_TOL_NS:
        errors.append("bit rate outside tolerance")
    if missing or (differential and edges[0][1] != "0"):
        errors.append("Manchester violation")
    # A final zero needs a rising boundary to begin TP_IDL. A final one
    # already has a positive midpoint. Only midpoints contributed data.
    check_mac("".join(centers), result, errors)


def analyze(changes, differential=False, pulses=False):
    previous = None
    for group in bursts(changes, differential):
        if (len(group) == 2 and group[0][1] == "1"
                and (group[1][1] == "idle" or (not differential and group[1][1] == "0"))):
            t = group[0][0]
            width = group[1][0] - t
            if pulses and 60 <= width <= 150:
                spacing = None if previous is None else t - previous
                yield dict(kind="link_pulse", start_ns=t, width_ns=width,
                           spacing_ns=spacing, spacing_ok=None if spacing is None
                           else 8e6 <= spacing <= 24e6)
                previous = t
        elif len(group) >= 3:
            previous = None
            yield check_frame(group, differential)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input")
    parser.add_argument("--plus", help="VCD TD+ bit, e.g. tb.uio_out[0]")
    parser.add_argument("--minus", help="VCD TD- bit")
    parser.add_argument("--oe-plus", help="VCD active-high enable for TD+")
    parser.add_argument("--oe-minus", help="VCD active-high enable for TD-")
    parser.add_argument("--pulses", action="store_true", help="include link pulse candidates")
    args = parser.parse_args()
    if args.oe_minus and not args.minus:
        parser.error("--oe-minus requires --minus")
    if not args.plus and (args.minus or args.oe_plus):
        parser.error("VCD requires --plus")
    try:
        with open(args.input, encoding="ascii") as stream:
            if args.plus:
                trace = read_vcd(stream, plus=args.plus, minus=args.minus,
                                 oe_plus=args.oe_plus, oe_minus=args.oe_minus)
            else:
                trace = read_text(stream)
    except (ValueError, OSError) as exc:
        parser.error(str(exc))
    found, valid = False, True
    for item in analyze(*trace, pulses=args.pulses):
        print(json.dumps(item))
        if item["kind"] == "frame":
            found = True
            valid &= item["valid"]
    if not found:
        print("no frames found", file=sys.stderr)
    return 0 if found and valid else 1


if __name__ == "__main__":
    sys.exit(main())
