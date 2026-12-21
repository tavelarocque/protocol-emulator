"""Decode the repro's CAN bus with sigrok's CAN decoder.

Cross-checks the bit-banged frames against an outside decoder: frame 1
must end in a stuff error inside the data field, frame 2 must decode with
ID 0x456, data A1 B2 C3, a correct CRC and an ACK.

    python3 decode.py out/original.vcd

Extracts tb_repro.bus (the wired-AND of the testbench and the controller)
from the simulator's VCD, writes it as a one-signal VCD with a 10 ns step
(one sample per system clock) and runs sigrok-cli -P can on it.
"""
import os
import re
import subprocess
import sys
import tempfile

BITRATE = 2_500_000  # 40 clocks of 10 ns per bit, as in tb_repro.v


def bus_changes(path):
    scope, ident, unit = [], None, None
    changes, now = [], 0
    with open(path) as f:
        header = True
        for line in f:
            if header:
                if line.startswith("$timescale"):
                    unit = line
                    if "$end" not in line:
                        unit += next(f)
                m = re.match(r"\$scope \w+ (\S+)", line)
                if m:
                    scope.append(m.group(1))
                elif line.startswith("$upscope"):
                    scope.pop()
                m = re.match(r"\$var wire 1 (\S+) bus \$end", line)
                if m and scope == ["tb_repro"]:
                    ident = m.group(1)
                if line.startswith("$enddefinitions"):
                    header = False
                continue
            if line.startswith("#"):
                now = int(line[1:])
            elif line[1:].strip() == ident and line[0] in "01":
                changes.append((now, int(line[0])))
    assert ident and "10ps" in unit.replace(" ", ""), (ident, unit)
    return changes  # times in 10 ps


def frames(changes, idle=11 * 40 * 1000):
    """Split at bus idle: each window starts 2 bits before a falling edge that
    follows at least 11 recessive bits. Times in 10 ps."""
    out, level, since = [], 1, 0
    for t, v in changes:
        if v == 0 and level == 1 and t - since >= idle:
            out.append(t - 2 * 40 * 1000)
        if v != level:
            level, since = v, t
    return out


def decode(changes, lo, hi):
    with tempfile.TemporaryDirectory() as d:
        vcd = os.path.join(d, "bus.vcd")
        with open(vcd, "w") as f:
            f.write("$timescale 10 ns $end\n$scope module repro $end\n"
                    "$var wire 1 ! bus $end\n$upscope $end\n$enddefinitions $end\n"
                    "#0\n1!\n")
            for t, v in changes:
                if lo < t < hi:
                    f.write(f"#{(t - lo) // 1000}\n{v}!\n")
            f.write(f"#{(hi - lo) // 1000}\n")
        out = subprocess.run(
            ["sigrok-cli", "-i", vcd, "-I", "vcd:skip=0", "-A", "can=fields:warnings", "-P",
             f"can:can_rx=bus:nominal_bitrate={BITRATE}:sample_point=75",
             "--protocol-decoder-samplenum"],
            capture_output=True, text=True)
    if out.returncode:
        sys.exit(out.stderr)
    for line in out.stdout.splitlines():
        m = re.match(r"(\d+)-(\d+) [^:]+: (.*)", line)
        if m:
            print(f"  {(lo // 1000 + int(m.group(1))) * 10:>9} ns  {m.group(3)}")


def main(path):
    print(subprocess.run(["sigrok-cli", "--version"], capture_output=True,
                         text=True).stdout.splitlines()[0])
    changes = bus_changes(path)
    starts = frames(changes)
    ends = starts[1:] + [changes[-1][0] + 20 * 40 * 1000]
    for k, (lo, hi) in enumerate(zip(starts, ends), 1):
        print(f"frame {k}:")
        decode(changes, lo, hi)


if __name__ == "__main__":
    main(sys.argv[1])
