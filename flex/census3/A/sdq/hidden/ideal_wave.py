#!/usr/bin/env python3
"""An ideal SDQ host for the BQ2022A, written as a generator of pe_sim's
output (`pins CYCLE XX`, `rx CYCLE WORD`), with named faults. NOT chip
firmware: Python that plays the chip's part, to check the judge.

It is given only what the chip would be given: the host's TX words, the
-stimulus file (the device's levels on P0) and the cycle count. It reads the
device's presence and bits from the stimulus at the times a host would, and
computes the CRCs itself, so its rx words are an independent receiver's, not
copies of the judge's expectations. It shares no code with accept.py.

Usage as a stand-in for pe_sim (selftest.py builds a RUN_DIR whose pe_sim
calls this):  ideal_wave.py run FILE.s -tx TX -stimulus ST -cycles N [...]
The fault is taken from the environment variable IDEAL_FAULT."""
import bisect
import os
import sys

FAULTS = (
    "none",
    "flip_write",      # the second written byte goes out with its bit 0 flipped
    "late_fall",       # one slot's falling edge 4 cycles late (limit +-3)
    "drift",           # every slot 761 cycles instead of 760: the error adds up
    "short_w0",        # a write 0 held low 599 cycles (600 to 700 allowed)
    "long_read",       # a read strobe 131 cycles (10 to 130 allowed)
    "reset_rise",      # the reset rises 4 cycles late
    "sample_late",     # reads the device's bit 610 cycles into the slot, after it let go
    "no_crc_check",    # status word never reports a bad CRC
    "crc_forwarded",   # pushes the CRC bytes to the host as well
    "ignore_presence", # carries on with the transaction when no device answered
    "stray_pulse",     # one extra write-1 pulse after the last transaction
    "rx1",             # thread 1 pushes a word
)


def crc_update(crc, bit):
    mix = (crc ^ bit) & 1
    crc >>= 1
    return crc ^ 0x8C if mix else crc


class Host:
    def __init__(self, words, stim, cycles, fault):
        self.words, self.stim, self.cycles, self.fault = words, stim, cycles, fault
        self.stim_at = [c for c, _ in stim]
        self.lows = []          # (fall, rise) of the P0 output
        self.rx, self.rx1 = [], []
        self.slot_count = 0
        self.slot_len = 761 if fault == "drift" else 760

    def device_level(self, c):
        """The device's level on P0 at cycle c, from the stimulus."""
        k = bisect.bisect_right(self.stim_at, c) - 1
        return self.stim[k][1] & 1 if k >= 0 else 1

    def pulse(self, fall, length):
        self.lows.append((fall, fall + length))

    def write_bit(self, place, b):
        if self.fault == "late_fall" and self.slot_count == 5:
            place += 4
        if b:
            self.pulse(place, 60)
        else:
            self.pulse(place, 599 if self.fault == "short_w0" and self.slot_count == 3 else 650)
        self.slot_count += 1

    def read_bit(self, place):
        length = 131 if self.fault == "long_read" and self.slot_count == 40 else 30
        if self.fault == "late_fall" and self.slot_count == 5:
            place += 4
        self.pulse(place, length)
        self.slot_count += 1
        at = 610 if self.fault == "sample_late" else 150
        return self.device_level(place + at)

    def run(self):
        t = 2000
        first_written = []
        for w in self.words:
            kind, addr = w >> 8, w & 0xFF
            self.pulse(t, 5004 if self.fault == "reset_rise" else 5000)
            rise = t + 5000
            present = self.device_level(rise + 800) == 0
            if not present and self.fault != "ignore_presence":
                self.rx.append((rise + 900, 0x8004))
                t += 12000
                continue
            place = t + 10000
            out = [0x33] if kind == 1 else [0xCC, 0xF0, addr, 0x00]
            for i, byte in enumerate(out):
                if self.fault == "flip_write" and i == 1 and not first_written:
                    byte ^= 1
                    first_written.append(1)
                for k in range(8):
                    self.write_bit(place, (byte >> k) & 1)
                    place += self.slot_len
            nread = 8 if kind == 1 else 1 + (128 - addr) + 1
            got, flags, crc = [], 0, 0
            if kind == 2:
                for byte in (0xF0, addr, 0x00):
                    for k in range(8):
                        crc = crc_update(crc, (byte >> k) & 1)
            for i in range(nread):
                byte = 0
                for k in range(8):
                    b = self.read_bit(place)
                    byte |= b << k
                    crc = crc_update(crc, b)
                    place += self.slot_len
                got.append((place, byte))
                if kind == 1 and i == 7 and crc:
                    flags |= 1
                if kind == 2 and i == 0:
                    if crc:
                        flags |= 1
                    crc = 0
                if kind == 2 and i == nread - 1 and crc:
                    flags |= 2
            if kind == 1:
                data = got[:7] if self.fault != "crc_forwarded" else got
            else:
                data = got[1:-1] if self.fault != "crc_forwarded" else got
            self.rx += data
            if self.fault == "no_crc_check":
                flags = 0
            self.rx.append((place, 0x8000 | flags))
            n = len(out) * 8 + nread * 8
            t = t + 10000 + 760 * n + 2000
        if self.fault == "stray_pulse":
            self.pulse(t - 1000, 60)
        if self.fault == "rx1":
            self.rx1.append((t - 500, 1))

    def output(self):
        lines = ["pins 0 ff"]
        events = []
        for a, b in self.lows:
            events.append((a, "pins %d fe" % a))
            events.append((b, "pins %d ff" % b))
        events += [(c, "rx %d %d" % (c, w)) for c, w in self.rx]
        events += [(c, "rx1 %d %d" % (c, w)) for c, w in self.rx1]
        events = [e for e in events if e[0] < self.cycles]
        events.sort(key=lambda e: e[0])
        return "\n".join(lines + [e[1] for e in events]) + "\n"


def read_words(path):
    with open(path) as f:
        return [int(x, 0) for x in f.read().split()]


def read_stim(path):
    out = []
    with open(path) as f:
        for line in f:
            if line.strip():
                c, v = line.split()
                out.append((int(c), int(v, 16)))
    return out


def simulate(words, stim, cycles, fault="none"):
    assert fault in FAULTS, fault
    h = Host(words, stim, cycles, fault)
    h.run()
    return h.output()


def main(argv):
    """Stand-in for `pe_sim run FILE.s ...`: takes -tx, -stimulus, -cycles,
    ignores every other flag and its value."""
    args = argv[2:] if len(argv) > 1 and argv[1] == "run" else argv[1:]
    tx = st = None
    cycles = 100000
    i = 1  # args[0] is the program
    while i < len(args):
        if args[i] == "-tx":
            tx = args[i + 1]
        elif args[i] == "-stimulus":
            st = args[i + 1]
        elif args[i] == "-cycles":
            cycles = int(args[i + 1])
        i += 2
    sys.stdout.write(simulate(read_words(tx), read_stim(st), cycles,
                              os.environ.get("IDEAL_FAULT", "none")))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
