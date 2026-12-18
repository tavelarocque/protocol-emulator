#!/usr/bin/env python3
"""Independent synthetic stimulus for eth10_check, including command-line tests."""

import io
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
import zlib

import eth10_check as checker


SYNC = b"\x55" * 7 + b"\xd5"
ADDRESSES = bytes.fromhex("001122334455 02abcdef9876")


def packet(size=46, field=0x0800):
    body = ADDRESSES + field.to_bytes(2, "big") + bytes(i % 256 for i in range(size))
    # Independent oracle for test stimulus only.
    return SYNC + body + zlib.crc32(body).to_bytes(4, "little")


def wave(data, start=5000, hold=300, violation=False):
    # Generate half-cell levels, then keep only changes. Zero differential
    # is represented by 'idle' here and by 00 in the text/VCD fixtures.
    halves = []
    for octet in data:
        for shift in range(8):
            halves.extend("01" if octet & (1 << shift) else "10")
    if violation:
        # Two successive zero bits lose their center transitions. All
        # individual edge intervals are still exactly 50 or 100 ns.
        index = (8 + 14) * 16 + 2
        halves[index:index+4] = "1100"
    halves.append("1")
    edges = [(start + i * 50, level) for i, level in enumerate(halves)
             if not i or halves[i-1] != level]
    edges.append((edges[-1][0] + hold, "idle"))
    return edges


def text_trace(edges, pair=False):
    rows = ["0,0,0" if pair else "0,0"]
    for t, level in edges:
        row = f"{t},{int(level == '1')}"
        if pair:
            row += f",{int(level == '0')}"
        rows.append(row)
    return "\n".join(rows) + "\n"


def vcd_trace(edges):
    lines = ["""$timescale
  1ps
$end
$scope module dut $end
$var wire 4 ! data [3:0] $end
$var wire 1 a neg $end
$var wire 2 b enable [0:1] $end
$upscope $end
$enddefinitions $end
#0
$dumpvars
b0 !
0a
b0 b
$end
#100
b11 b"""]
    for t, level in edges:
        lines.extend([f"#{t * 1000}", f"b{2 if level == '1' else 0:b} !",
                      f"{int(level == '0')}a"])
    return "\n".join(lines) + "\n"


class EthernetTests(unittest.TestCase):
    def decode(self, edges, pair=True):
        result, = checker.analyze(edges, pair)
        return result

    def reject(self, edges, message):
        result = self.decode(edges)
        self.assertFalse(result["valid"])
        self.assertIn(message, result["errors"])

    def test_crc(self):
        self.assertEqual(checker.crc32(b"123456789"), 0xcbf43926)

    def test_sizes_fields_and_both_endings(self):
        endings = set()
        for size in (46, 47, 49, 51, 1499, 1500):
            with self.subTest(size=size):
                data = packet(size)
                endings.add(data[-1] >> 7)
                result = self.decode(wave(data))
                self.assertTrue(result["valid"], result["errors"])
                self.assertEqual(result["frame_bytes"], size + 18)
                self.assertEqual(result["preamble_bits"], 56)
                self.assertEqual(result["sfd"], "d5")
                self.assertEqual(result["destination"], "00:11:22:33:44:55")
                self.assertEqual(result["source"], "02:ab:cd:ef:98:76")
                self.assertEqual(result["type_length"], 0x0800)
                self.assertEqual(result["payload_hex"], data[22:-4].hex())
                self.assertEqual(result["fcs"], data[-4:][::-1].hex())
                self.assertEqual(result["bit_period_ns"], 100)
                self.assertEqual(result["worst_half_bit_deviation_ns"], 0)
                self.assertEqual(result["tp_idl_ns"], 300)
        self.assertEqual(endings, {0, 1})

    def test_length_and_padding(self):
        result = self.decode(wave(packet(field=39)))
        self.assertTrue(result["valid"])
        self.assertEqual(len(bytes.fromhex(result["payload_hex"])), 39)
        self.assertEqual(len(bytes.fromhex(result["pad_hex"])), 7)
        self.reject(wave(packet(field=47)), "length field disagrees with data and padding")

    def test_payload_bit_flip(self):
        data = bytearray(packet())
        data[28] ^= 0x10
        self.reject(wave(data), "FCS mismatch")

    def test_bad_fcs(self):
        data = bytearray(packet())
        data[-1] ^= 0x80
        self.reject(wave(data), "FCS mismatch")

    def test_missing_sfd(self):
        data = packet()
        self.reject(wave(data[:7] + data[8:]), "missing or damaged SFD")

    def test_short_or_damaged_preamble(self):
        data = bytearray(packet())
        self.reject(wave(data[1:]), "short or damaged preamble")
        data[1] ^= 0x80
        self.reject(wave(data), "short or damaged preamble")

    def test_manchester_violation(self):
        edges = wave(packet(), violation=True)
        self.reject(edges, "Manchester violation")
        self.assertEqual(self.decode(edges)["worst_half_bit_deviation_ns"], 0)

    def test_runt_with_correct_crc(self):
        self.reject(wave(packet(45)), "runt frame")

    def test_endpoint_and_interval_jitter(self):
        edges = wave(packet())
        jittered = [(t + (4 if i % 2 else -4), v) for i, (t, v) in enumerate(edges)]
        result = self.decode(jittered)
        self.assertTrue(result["valid"], result["errors"])
        self.assertEqual(result["worst_half_bit_deviation_ns"], 8)
        t, level = edges[12]
        edges[12] = (t + 14, level)
        self.reject(edges, "edge interval outside tolerance")

    def test_wrong_clock(self):
        self.reject([(t * 1.01, v) for t, v in wave(packet())], "bit rate outside tolerance")

    def test_tp_idl(self):
        self.assertTrue(self.decode(wave(packet(), hold=200))["valid"])
        self.reject(wave(packet(), hold=199), "TP_IDL shorter than 200 ns")
        self.reject(wave(packet())[:-1], "missing return to idle")
        self.reject(wave(packet())[:-2] + [wave(packet())[-1]], "TP_IDL must start positive")

    def test_differential_glitch(self):
        edges = wave(packet())
        edges.insert(5, (edges[4][0] + 10, "idle"))
        self.reject(edges, "unknown or non-complementary drive inside frame")

    def test_single_and_paired_text(self):
        for pair in (True, False):
            for start in (10, 5000):
                text = text_trace(wave(packet(), start=start), pair)
                result = self.decode(*checker.read_text(io.StringIO(text)))
                self.assertTrue(result["valid"], result["errors"])

    def test_vcd(self):
        def read(vcd):
            return self.decode(*checker.read_vcd(io.StringIO(vcd), plus="dut.data[1]",
                               minus="dut.neg", oe_plus="dut.enable[0]", oe_minus="dut.enable[1]"))
        vcd = vcd_trace(wave(packet()))
        self.assertTrue(read(vcd)["valid"])
        bad = vcd.replace("#5050000\n", "#5050000\nb1 b\n#5051000\nb11 b\n")
        self.assertFalse(read(bad)["valid"])

    def test_link_pulses(self):
        edges = [(t + offset, v) for t in (1000, 16001000, 16101000)
                 for offset, v in ((0, "1"), (100, "idle"))]
        pulses = list(checker.analyze(edges, True, pulses=True))
        self.assertEqual([p["spacing_ok"] for p in pulses], [None, True, False])
        self.assertEqual(pulses[1]["spacing_ns"], 16000000)
        self.assertEqual(pulses[1]["width_ns"], 100)

    def test_cli(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "tx.txt"
            def run(edges):
                path.write_text(text_trace(edges))
                proc = subprocess.run([sys.executable, checker.__file__, str(path)],
                                      text=True, capture_output=True)
                return proc.returncode, [json.loads(s)["valid"] for s in proc.stdout.splitlines()]
            good = wave(packet())
            self.assertEqual(run(good), (0, [True]))
            self.assertEqual(run(good + wave(packet(45), start=100000)), (1, [True, False]))
            self.assertEqual(run([]), (1, []))


if __name__ == "__main__":
    unittest.main(verbosity=2)
