#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Check the board images, FIFO signatures and pulse lengths with pe_sim."""
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "host"))
import selftest as st

SIM = sys.argv[1] if len(sys.argv) > 1 else ROOT / "_build/default/bin/pe_sim.exe"


def model(name, *args):
    text = subprocess.check_output([SIM, "run", HERE / (name + ".s"), *args], text=True)
    pins, rx = [], []
    for line in text.splitlines():
        kind, cycle, value = line.split()
        if kind == "rx":
            rx.append(int(value))
        else:
            pins.append((int(cycle), int(value, 16)))
    return pins, tuple(rx)


def check():
    for name in ("pad", "thread", "memory"):
        assembled = subprocess.check_output([SIM, "asm", HERE / (name + ".s")])
        assert assembled == (HERE / (name + ".hex")).read_bytes(), name
    assert len(st._image("memory")) == 256
    pins, rx = model("memory", "-cycles", "1000")
    assert pins == [(0, 255), (1, 254), (1 + st.MEMORY_CYCLES, 255)] and not rx, pins

    with tempfile.TemporaryDirectory() as tmp:
        tx = Path(tmp) / "tx"
        for direction, signatures in enumerate(st.SIGNATURES):
            for t in st.THREADS:
                tx.write_text("".join("%d\n" % word for word in st._tx(t)))
                cfg = ("threshold=16,clkdiv=%d,out_msb_first=%d,in_msb_first=%d,"
                       "autopull=1,autopush=1,crc_invert=1,crc_init=0xffffffff,crc_poly=%d"
                       % (t + 2, direction, 1 - direction, st.CRC_POLY))
                pins, rx = model("thread", "-cycles", "500", "-config", cfg, "-tx", tx)
                assert rx == signatures[t], (t, direction, rx)
                assert pins == [(0, 255), (1, 254), (1 + st.THREAD_TICKS * (t + 2), 255)], pins

        # pe_sim keeps external input separate from output. Replay the
        # open-drain pad waveform at the input, just as pullups do in RTL.
        stimulus = Path(tmp) / "input"
        args = ["-cycles", "180", "-mode", "0=od", "-config", "threshold=16,autopush=1"]
        for inject in (False, True):
            if inject:
                args += ["-inject", "pin=0,edge=1,count=1,offset=128,length=5"]
            pins, _ = model("pad", *args, "-lines")
            stimulus.write_text("".join("%d %02x\n" % event for event in pins))
            _, rx = model("pad", *args, "-stimulus", stimulus)
            assert rx == (st.PAD_SAMPLE if inject else 0xFFFF,), rx
    print("selftest: images, signatures, pulse lengths and pad samples match pe_sim")


if __name__ == "__main__":
    check()
