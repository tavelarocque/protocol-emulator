#!/usr/bin/env python3
"""Check classical CAN base-format data frames in a bus-level trace."""

import argparse
from bisect import bisect_left, bisect_right
from dataclasses import dataclass
import json
import math
import re
import sys
from typing import Optional


def _crc15(bits):
    register = 0
    for bit in bits:
        feedback = (register >> 14) ^ bit
        register = (register << 1) & 0x7fff
        if feedback:
            register ^= 0x4599
    return register


@dataclass
class _Trace:
    origin: int
    times: list
    levels: list
    falls: list
    starts: list
    period: float
    point: float
    end: Optional[float]


def _timeline(changes, end_ns, period, point):
    # At a common timestamp only the last level has nonzero duration.
    times, levels = [], []
    for time, level in changes:
        if not math.isfinite(time) or (times and time < times[-1]):
            raise ValueError("expected finite, non-decreasing times")
        if level not in (0, 1):
            raise ValueError("level must be 0 or 1")
        if times and time == times[-1]:
            levels[-1] = int(level)
        else:
            times.append(time)
            levels.append(int(level))
    if end_ns is not None and (not math.isfinite(end_ns) or
                               (times and end_ns < times[-1])):
        raise ValueError("invalid capture end")
    origin = times[0] if times else 0
    end = None if end_ns is None else end_ns - origin
    # Keep the sampling clock relative to avoid losing nanoseconds when
    # the capture uses a large absolute timestamp.
    times = [time - origin for time in times]
    falls, starts = [], []
    idle = None
    for i, (time, level) in enumerate(zip(times, levels)):
        if i and level == levels[i - 1]:
            continue
        if level:
            if i:
                idle = time
        else:
            falls.append(time)
            # Count to the nearest bit to accommodate clock skew. Assume
            # idle extends before the capture until the first dominant bit.
            if idle is None or time - idle >= 10.5 * period:
                starts.append(time)
    return _Trace(origin, times, levels, falls, starts, period, point, end)


class _StopFrame(Exception):
    """The rest of this frame cannot be interpreted reliably."""


class _Reader:
    def __init__(self, trace, start, errors):
        self.trace = trace
        self.start = start
        self.errors = errors
        self.bits = []
        self.wire = 0
        self.last = None
        self.run = 0
        self.previous_sample = None

    def _sample(self, field):
        # Hard sync at SOF. On subsequent falling edges, move the nearest
        # boundary to the edge, provided the previous sample was recessive.
        trace = self.trace
        if self.last == 1:
            i = bisect_left(trace.falls, self.start - trace.period / 2)
            if i < len(trace.falls):
                edge = trace.falls[i]
                if self.previous_sample < edge < self.start + trace.period / 2:
                    self.start = edge
        self.location = dict(field=field, bit_index=len(self.bits),
                             wire_index=self.wire,
                             time_ns=trace.origin + round(self.start))
        sample = self.start + trace.period * trace.point
        if trace.end is not None and sample >= trace.end:
            self.error("truncated")
            raise _StopFrame
        value = trace.levels[bisect_right(trace.times, sample) - 1]
        self.previous_sample = sample
        self.start += trace.period
        self.wire += 1
        self.run = self.run + 1 if self.last == value else 1
        self.last = value
        return value

    def error(self, kind, location=None, span=1):
        self.errors.append(dict(location or self.location, kind=kind, span=span))

    def stuff(self, field):
        # The last CRC bit can itself complete a run of five.
        if self.run == 5:
            prior = self.last
            if self._sample(field) == prior:
                self.error("stuff")
                raise _StopFrame

    def read(self, field, width=1, stuffed=True, expected=None):
        value = 0
        for i in range(width):
            if stuffed and self.bits:
                self.stuff(self.location["field"])
            bit = self._sample(field)
            if i == 0:
                self.first = self.location
            self.bits.append(bit)
            if expected is not None and bit != expected:
                self.error("form")
            value = (value << 1) | bit
        return value


def _frame(trace, start):
    frame = dict(start_ns=trace.origin + start, status="incomplete", id=None, rtr=None,
                 ide=None, r0=None, dlc=None, data=[], crc_received=None,
                 crc_computed=None, ack=None, errors=[])
    reader = _Reader(trace, start, frame["errors"])
    read = reader.read
    try:
        read("sof", expected=0)
        frame["id"] = read("id", 11)
        frame["rtr"] = read("rtr")
        frame["ide"] = read("ide")
        if frame["ide"] or frame["rtr"]:
            frame["status"] = "unsupported"
            frame["unsupported"] = "extended" if frame["ide"] else "remote"
            if frame["ide"]:
                # Only the base identifier and SRR have been observed.
                frame["id"] = frame["rtr"] = None
            return frame
        frame["r0"] = read("r0", expected=0)
        frame["dlc"] = read("dlc", 4)
        for _ in range(min(frame["dlc"], 8)):
            frame["data"].append(read("data", 8))
        frame["crc_computed"] = _crc15(reader.bits)
        frame["crc_received"] = read("crc", 15)
        if frame["crc_received"] != frame["crc_computed"]:
            reader.error("crc", reader.first, 15)
        reader.stuff("crc")
        read("crc_delimiter", stuffed=False, expected=1)
        frame["ack"] = read("ack", stuffed=False) == 0
        if not frame["ack"]:
            reader.error("ack_missing")
        read("ack_delimiter", stuffed=False, expected=1)
        read("eof", 7, stuffed=False, expected=1)
        frame["status"] = "decoded"
    except _StopFrame:
        pass
    return frame


def decode(changes, bitrate, sample_point=0.7, end_ns=None):
    """Return a list of frame dictionaries from (time_ns, level) pairs."""
    if not math.isfinite(bitrate) or bitrate <= 0:
        raise ValueError("bitrate must be positive and finite")
    if not 0 < sample_point < 1:
        raise ValueError("sample point must be between 0 and 1, exclusive")
    period = 1e9 / bitrate
    if not math.isfinite(period):
        raise ValueError("bit period out of range")
    trace = _timeline(changes, end_ns, period, sample_point)
    return [_frame(trace, start) for start in trace.starts]


def _parse(lines):
    changes = []
    end = None
    for number, line in enumerate(lines, 1):
        line = line.partition("#")[0].strip()
        if not line:
            continue
        if end is not None:
            raise ValueError("line %d follows the capture end" % number)
        match = re.fullmatch(r"([+-]?[0-9]+)(?:(?:\s*,\s*|\s+)([01]))?", line)
        if not match:
            raise ValueError("invalid input on line %d" % number)
        time = int(match[1])
        if match[2] is None:
            end = time
        else:
            changes.append((time, int(match[2])))
    return changes, end


def _hex(value, width):
    return "?" if value is None else "0x%0*X" % (width, value)


def _print_frame(frame):
    data = " ".join("%02X" % b for b in frame["data"])
    ack = {True: "yes", False: "no", None: "?"}[frame["ack"]]
    status = frame["status"]
    if status == "unsupported":
        status += " " + frame["unsupported"]
    print("%s ns %s id=%s data=[%s] crc_received=%s crc_computed=%s ack=%s" %
          (frame["start_ns"], status, _hex(frame["id"], 3), data,
           _hex(frame["crc_received"], 4), _hex(frame["crc_computed"], 4), ack))
    for error in frame["errors"]:
        print("  {kind} {field} bit={bit_index} wire={wire_index} "
              "time={time_ns} ns span={span}".format(**error))


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("file", nargs="?", default="-", help="trace file or - for stdin")
    parser.add_argument("--bitrate", type=float, required=True, help="bits per second")
    parser.add_argument("--sample-point", type=float, default=0.7)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args(argv)
    try:
        if args.file == "-":
            changes, end = _parse(sys.stdin)
        else:
            with open(args.file, encoding="utf-8") as stream:
                changes, end = _parse(stream)
        frames = decode(changes, args.bitrate, args.sample_point, end)
    except (OSError, ValueError, OverflowError) as exc:
        parser.error(str(exc))
    if args.json:
        print(json.dumps(frames))
    else:
        for frame in frames:
            _print_frame(frame)
    if not frames or any(f["status"] != "decoded" or
                         any(e["kind"] != "ack_missing" for e in f["errors"])
                         for f in frames):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
