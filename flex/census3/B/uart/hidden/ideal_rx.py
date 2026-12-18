#!/usr/bin/env python3
"""An ideal UART receiver (8N1) in Python, standing in for the simulator so
the judge can be checked before any firmware exists. Not chip firmware, and
it shares no code with accept.py.

Called as the judge calls pe_sim:
    ideal_rx.py [--fault NAME] run PROGRAM.s -tx FILE -stimulus FILE -cycles N [other flags]
It reads the host's word (D, the nominal bit time in cycles) from the -tx
file and the line from the -stimulus file, receives it the way the task
sheet describes, and prints what pe_sim would: "pins 0 ff", then one
"rx CYCLE WORD" line per word pushed. Other flags are ignored.

It sees the line as a thread would: two cycles late (the input
synchroniser). It waits for the line to be high, then for it to fall; it
samples the start bit D//2 cycles after the fall, then every D cycles the 8
data bits (least significant first) and the stop bit, and pushes in the
cycle after the stop bit's sample: the byte, with bit 8 set if the stop bit
read 0. Then it waits for the line to be high again.

Faults (each named for what it does wrong, or, for the ones marked OK, for
a liberty the sheet allows):
  ideal          as above
  sample_40      OK: samples 0.4 D into each bit instead of 0.5 D
  push_late_ok   OK: pushes 11.5 D after the fall it saw, near the deadline
  flip           the third word has bit 0 inverted
  late_sample    samples 0.8 D into each bit: too little margin for 3%
  rearm_late     after a good stop bit, waits to the nominal end of the
                 stop bit (10 D) before looking for the next start bit
  no_fe          never reports a framing error
  level_rearm    after a low stop bit, does not wait for the line to go
                 high: a break gives several words
  too_late       pushes 12.5 D after the fall it saw, after the deadline
  drop_last      leaves out the last word
  extra_word     pushes one word more, 0x0000, after the last
  thread1        also pushes the first word from thread 1 (an rx1 line)
"""
import bisect
import sys

SYNC = 2
FE = 0x100


def load(argv):
    fault = "ideal"
    if argv and argv[0] == "--fault":
        fault, argv = argv[1], argv[2:]
    assert argv[0] == "run", argv
    opts = {}
    i = 2
    while i < len(argv):
        if argv[i].startswith("-") and i + 1 < len(argv):
            opts[argv[i]] = argv[i + 1]
            i += 2
        else:
            i += 1
    with open(opts["-tx"]) as f:
        d = int(f.read().split()[0], 0)
    cyc, lev = [], []
    with open(opts["-stimulus"]) as f:
        for line in f:
            part = line.split()
            if len(part) == 2:
                cyc.append(int(part[0]))
                lev.append(int(part[1], 16) & 1)
    return fault, d, cyc, lev, int(opts["-cycles"])


class Line:
    """The line as the thread sees it: the stimulus delayed by SYNC cycles,
    high before that."""

    def __init__(self, cyc, lev):
        self.cyc, self.lev = cyc, lev

    def seen(self, c):
        s = c - SYNC
        if s < 0:
            return 1
        k = bisect.bisect_right(self.cyc, s) - 1
        return self.lev[k] if k >= 0 else 1

    def next_seen(self, c, level):
        """First cycle at or after c at which the thread sees `level`."""
        if self.seen(c) == level:
            return c
        k = bisect.bisect_right(self.cyc, c - SYNC)
        while k < len(self.cyc):
            if self.lev[k] == level:
                return self.cyc[k] + SYNC
            k += 1
        return None


def receive(fault, d, line, n):
    frac = {"sample_40": 0.4, "late_sample": 0.8}.get(fault)
    first = int(frac * d) if frac else d // 2
    pushes = []
    c = 0
    while True:
        if fault == "level_rearm":
            fall = line.next_seen(c, 0)
        else:
            high = line.next_seen(c, 1)
            fall = None if high is None else line.next_seen(high, 0)
        if fall is None or fall >= n:
            break
        if line.seen(fall + first) != 0:          # not a start bit after all
            c = fall + first + 1
            continue
        value = 0
        for k in range(8):
            value |= line.seen(fall + first + (k + 1) * d) << k
        stop_at = fall + first + 9 * d
        stop = line.seen(stop_at)
        w = value | (0 if (stop or fault == "no_fe") else FE)
        at = stop_at + 1
        if fault == "push_late_ok":
            at = fall + d * 23 // 2
        elif fault == "too_late":
            at = fall + d * 25 // 2
        if at < n:
            pushes.append((at, w))
        c = stop_at + 1
        if fault == "rearm_late" and stop:
            c = fall + 10 * d
    pushes.sort()
    if fault == "flip" and len(pushes) > 2:
        pushes[2] = (pushes[2][0], pushes[2][1] ^ 1)
    if fault == "drop_last" and pushes:
        pushes.pop()
    if fault == "extra_word" and pushes:
        pushes.append((pushes[-1][0] + 1, 0))
    return pushes


def main(argv):
    fault, d, cyc, lev, n = load(argv)
    pushes = receive(fault, d, Line(cyc, lev), n)
    out = ["pins 0 ff"]
    for k, (at, w) in enumerate(pushes):
        out.append("rx %d %d" % (at, w))
        if fault == "thread1" and k == 0:
            out.append("rx1 %d %d" % (at, w))
    print("\n".join(out))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
