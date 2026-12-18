#!/usr/bin/env python3
"""Deterministic tests using an independent classical CAN transmitter."""

import json
import random
import subprocess
import sys
from pathlib import Path

import can_check


RATE = 500000
PERIOD = 2000
START = 24000


def bits(value, size):
    return [int(digit) for digit in format(value, "0%db" % size)]


def remainder(message):
    # Divide the zero-extended message polynomial by x^15 + ... + 1.
    dividend = int("".join(map(str, message)), 2) << 15
    while dividend.bit_length() > 15:
        dividend ^= 0xc599 << (dividend.bit_length() - 16)
    return dividend


class Transmission:
    def __init__(self, identifier, data, ack=True, rtr=0, ide=0, r0=0,
                 dlc=None, crc_xor=0):
        self.identifier = identifier
        self.data = list(data)
        self.dlc = len(data) if dlc is None else dlc
        header = [0] + bits(identifier, 11) + [rtr, ide, r0] + bits(self.dlc, 4)
        message = header + [b for byte in data for b in bits(byte, 8)]
        self.crc = remainder(message)
        self.crc_start = len(message)
        logical = message + bits(self.crc ^ crc_xor, 15)

        # Insert complements into a copy. Keep a parallel coordinate map
        # so expected error positions never come from the receiver.
        self.wire = logical[:]
        self.positions = list(range(len(logical)))
        i = 5
        while i <= len(self.wire):
            if sum(self.wire[i - 5:i]) in (0, 5):
                self.wire.insert(i, 1 - self.wire[i - 1])
                self.positions.insert(i, None)
                i += 5
            else:
                i += 1
        self.delimiter = len(self.wire)
        self.wire.extend([1, int(not ack), 1] + [1] * 7)
        self.positions.extend(range(len(logical), len(logical) + 10))

    def check(self, frame, start=START):
        assert frame["status"] == "decoded" and frame["errors"] == [], frame
        assert frame["start_ns"] == start and frame["id"] == self.identifier, frame
        assert frame["rtr"] == frame["ide"] == frame["r0"] == 0, frame
        assert frame["dlc"] == self.dlc and frame["data"] == self.data, frame
        assert frame["crc_received"] == frame["crc_computed"] == self.crc, frame
        assert frame["ack"] is True, frame

    def field_at(self, index):
        if index >= self.delimiter:
            return {0: "crc_delimiter", 1: "ack", 2: "ack_delimiter"}.get(
                index - self.delimiter, "eof")
        pos = self.positions[index]
        if pos is None:
            pos = self.positions[index - 1]
        for last, name in ((0, "sof"), (11, "id"), (12, "rtr"), (13, "ide"),
                           (14, "r0"), (18, "dlc"), (self.crc_start - 1, "data")):
            if pos <= last:
                return name
        return "crc"

    def error(self, kind, field, index, span=1):
        pos = self.positions[index]
        if pos is None:
            pos = self.positions[index - 1] + 1
        return dict(kind=kind, field=field, bit_index=pos, wire_index=index,
                    time_ns=START + PERIOD * index, span=span)


def trace(wire, offset=0):
    duration = PERIOD / (1 + offset)
    changes = [(0, 1)]
    for i, bit in enumerate(wire):
        if changes[-1][1] != bit:
            changes.append((START + round(i * duration), bit))
    return changes, START + round(len(wire) * duration)


def receive(wire, offset=0, point=0.7):
    changes, end = trace(wire, offset)
    frames = can_check.decode(changes, RATE, point, end)
    assert len(frames) == 1, frames
    return frames[0]


def random_frames():
    check = [b for byte in b"123456789" for b in bits(byte, 8)]
    assert remainder(check) == 0x059e
    rng = random.Random(11898)
    for length in range(9):
        for value in (0, 255, 0x55, 0xaa):
            yield Transmission(value * 8, [value] * length)
        for _ in range(128):
            yield Transmission(rng.randrange(2048),
                               [rng.randrange(256) for _ in range(length)])
    for dlc in range(9, 16):
        yield Transmission(0x7ff, [255] * 8, dlc=dlc)


def test_random():
    count = 0
    for tx in random_frames():
        tx.check(receive(tx.wire))
        count += 1
    return count


def test_offset():
    count = 0
    for tx in random_frames():
        for offset in (-0.005, 0.005):
            tx.check(receive(tx.wire, offset))
            count += 1
    return count


def test_flips():
    tx = Transmission(0x123, [0, 255, 0, 0x55, 0x80, 0xaa, 31, 0])
    counts = [0, 0]
    for i in range(1, tx.delimiter):
        wire = tx.wire[:]
        counts[wire[i]] += 1
        wire[i] ^= 1
        changes, end = trace(wire)
        frames = can_check.decode(changes, RATE, end_ns=end)
        assert frames and frames[0]["start_ns"] == START, i
        for frame in frames:
            clean = frame["status"] == "decoded" and not any(
                e["kind"] != "ack_missing" for e in frame["errors"])
            assert not clean, (i, frame)
    assert min(counts) > 0
    return "%d (%d rising, %d falling)" % (sum(counts), *counts)


def test_stuff():
    count = 0
    tx = next(t for t in random_frames()
              if t.positions[t.delimiter - 1] is None and t.dlc == 8)
    tx.check(receive(tx.wire))
    for packet in (tx, Transmission(0, [0] * 8), Transmission(2047, [255] * 8)):
        for i, pos in enumerate(packet.positions):
            if pos is not None:
                continue
            field = packet.field_at(i)
            wire = packet.wire[:]
            wire[i] ^= 1
            changes, end = trace(wire)
            frames = can_check.decode(changes, RATE, end_ns=end)
            # A flipped dominant stuff bit can join two recessive runs
            # into eleven idle bits, qualifying a fresh start after it.
            if wire[i - 5:i + 6] == [1] * 11 and wire[i + 6] == 0:
                assert [f["start_ns"] for f in frames] == [START, START + (i + 6) * PERIOD]
            else:
                assert len(frames) == 1, frames
            frame = frames[0]
            assert frame["errors"] == [packet.error("stuff", field, i)], frame
            count += 1
    return count


def test_crc():
    for i in range(15):
        tx = Transmission(3, [0, 255, 0xa5], crc_xor=1 << i)
        frame = receive(tx.wire)
        assert frame["crc_computed"] == tx.crc, frame
        assert frame["crc_received"] == tx.crc ^ (1 << i), frame
        start = tx.positions.index(tx.crc_start)
        assert frame["errors"] == [tx.error("crc", "crc", start, 15)], frame
    return 15


def test_form():
    tx = Transmission(0, [0, 255, 0x11])
    for delta in [0] + list(range(2, 10)):
        wire = tx.wire[:]
        i = tx.delimiter + delta
        wire[i] = 0
        field = {0: "crc_delimiter", 2: "ack_delimiter"}.get(delta, "eof")
        assert receive(wire)["errors"] == [tx.error("form", field, i)]
    tx = Transmission(0, [], r0=1)
    assert receive(tx.wire)["errors"] == [tx.error("form", "r0", tx.positions.index(14))]
    return 10


def test_ack():
    for length in range(9):
        tx = Transmission(0x42, [0x22] * length, ack=False)
        frame = receive(tx.wire)
        assert frame["ack"] is False and frame["status"] == "decoded", frame
        assert frame["errors"] == [tx.error("ack_missing", "ack", tx.delimiter + 1)]
    return 9


def test_truncated():
    tx = Transmission(0, [0, 255])
    changes, end = trace(tx.wire)
    for i in range(len(tx.wire)):
        cutoff = START + i * PERIOD + PERIOD // 2
        partial = [(t, b) for t, b in changes if t < cutoff]
        frame, = can_check.decode(partial, RATE, end_ns=cutoff)
        assert frame["status"] == "incomplete"
        error, = frame["errors"]
        assert error == tx.error("truncated", tx.field_at(i), i), frame
    assert error["field"] == "eof"
    return len(tx.wire)


def test_stream():
    packets = list(random_frames())[::11]
    count = 0
    for offset in (-0.005, 0, 0.005):
        wire, starts = [], []
        for tx in packets:
            starts.append(START + round(len(wire) * (PERIOD / (1 + offset))))
            wire.extend(tx.wire + [1] * 3)
        changes, end = trace(wire, offset)
        frames = can_check.decode(changes, RATE, end_ns=end)
        assert len(frames) == len(packets)
        for tx, frame, start in zip(packets, frames, starts):
            tx.check(frame, start)
            count += 1
    return count


def test_timing():
    tx = Transmission(0x456, [0x11, 0x22])
    changes, end = trace(tx.wire)
    # The first edge can follow a partial idle interval. Equal timestamps
    # collapse to the last level and an unchanged level is not an edge.
    shortened = [(START - 1, 1), (START, 1)] + changes[1:]
    epoch = 10**18
    shifted = [(t + epoch, b) for t, b in shortened]
    frame, = can_check.decode(shifted, RATE, end_ns=epoch + end)
    tx.check(frame, epoch + START)

    # A short recessive pulse crosses the early sample in the SOF bit.
    pulse = changes[:2] + [(START + 400, 1), (START + 800, 0)] + changes[2:]
    early, = can_check.decode(pulse, RATE, 0.3, end)
    late, = can_check.decode(pulse, RATE, 0.7, end)
    assert early["errors"][0] == tx.error("form", "sof", 0)
    tx.check(late)

    # Only the longer gap after the first frame qualifies for another SOF.
    for gap in (2, 3):
        wire = tx.wire + [1] * gap + tx.wire
        edges, stop = trace(wire)
        frames = can_check.decode(edges, RATE, end_ns=stop)
        assert len(frames) == gap - 1
        tx.check(frames[0])
        if gap == 3:
            tx.check(frames[1], START + PERIOD * (len(tx.wire) + gap))
    return 5


def test_unsupported():
    for ide, reason in enumerate(("remote", "extended")):
        tx = Transmission(0x51, [], rtr=1, ide=ide)
        frame = receive(tx.wire)
        assert frame["status"] == "unsupported" and frame["unsupported"] == reason
        assert frame["dlc"] is None and frame["crc_received"] is None
    return 2


def test_cli():
    def run(source, code):
        result = subprocess.run(
            [sys.executable, "-B", str(Path(__file__).with_name("can_check.py")),
             "--bitrate", str(RATE), "--json"], text=True, input=source,
            capture_output=True)
        assert result.returncode == code, result
        if code != 2:
            return json.loads(result.stdout)

    for tx, code in [(Transmission(7, [255]), 0), (Transmission(0, [], ack=False), 0),
                     (Transmission(1, [], crc_xor=2), 1), (Transmission(1, [], rtr=1), 1)]:
        changes, end = trace(tx.wire)
        source = "# bus\n" + "".join("%d, %d # edge\n" % pair for pair in changes)
        assert run(source + str(end), code) == [receive(tx.wire)]
        assert run(source, code) == [receive(tx.wire)]
    assert run("0 1\n90000\n", 1) == []
    bad = ["1 1\n0 0", "0 2", "0 0\n-1", "0\n1 0", "bad", "0,,1"]
    for source in bad:
        run(source, 2)
    return 9 + len(bad)


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Run without optimization to enable assertions")
    for test in (test_random, test_offset, test_flips, test_stuff, test_crc,
                 test_form, test_ack, test_truncated, test_stream, test_timing,
                 test_unsupported,
                 test_cli):
        print("%s: %s passed" % (test.__name__[5:], test()))
