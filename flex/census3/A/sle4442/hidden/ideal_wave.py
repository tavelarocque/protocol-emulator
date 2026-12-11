#!/usr/bin/env python3
"""An ideal SLE 4442 reader as a generator of pe_sim's output: the `pins`
lines (the output register) and the `rx` lines an ideal hand-in would make,
with named variants that must pass and named faults that must fail.

This is NOT chip firmware: it writes the simulator's output directly, from
the task sheet's rules, to check the judge. It shares no code with
accept.py: the schedule, the card's bytes and the bit order are worked out
here again from TASK.md."""
import random

SLOT, HIGH, T0 = 250, 125, 2000
P_RST, P_CLK, P_IO = 0, 1, 2


def card_bytes(card, op):
    if op[0] == "reset":
        return card["mem"][:4]
    ctrl, addr = op[1], op[2]
    if ctrl == 0x30:
        return card["mem"][addr:]
    if ctrl == 0x34:
        return card["prot"][:]
    return [card["ec"], 0x00, 0x00, 0x00]


def ideal_events(card, ops, opts):
    """[(cycle, pin, level)] of an ideal reader, the rx bytes, and the
    cycle at which each byte is complete. opts change the reader (see
    VARIANTS and FAULTS)."""
    ev = [(opts.get("rst_low_at", 1), P_RST, 0), (opts.get("clk_low_at", 1), P_CLK, 0)]
    rx = []
    slot_len = opts.get("slot", SLOT)
    shift = opts.get("shift", lambda kind, k: 0)    # offset of the k-th CLK/RST edge
    counter = {"clk": 0, "rst": 0}

    def edge(kind, place, pin, level):
        k = counter[kind]
        counter[kind] += 1
        ev.append((place + shift(kind, k), pin, level))
        return place + shift(kind, k)

    def at(slot):
        return T0 + slot_len * slot

    s = 0
    flipped = []
    bit_at = opts.get("bit_at", 30)                 # after the fall before (or "late": R - 11)
    start_at = opts.get("start_at", 62)
    stop_at = opts.get("stop_at", 62)
    for n, op in enumerate(ops):
        data = list(card_bytes(card, op))
        if op[0] == "reset":
            t = at(s)
            edge("rst", t, P_RST, 1)
            if not opts.get("no_reset_clock"):
                edge("clk", t + 60, P_CLK, 1)
                edge("clk", t + 185, P_CLK, 0)
            edge("rst", t + opts.get("rst_fall", 250), P_RST, 0)
            for k in range(32):
                r = edge("clk", at(s + 2 + k), P_CLK, 1)
                edge("clk", at(s + 2 + k) + HIGH, P_CLK, 0)
            done = [at(s + 2 + 8 * i + 7) + HIGH + 3 for i in range(4)]
            s += 35
        else:
            _, ctrl, addr, dat = op
            cmd = [ctrl, addr, dat]
            if opts.get("msb_first"):
                bits = [(b >> (7 - k)) & 1 for b in cmd for k in range(8)]
            else:
                bits = [(b >> k) & 1 for b in cmd for k in range(8)]
            if opts.get("flip_bit") is not None and not flipped:
                bits[opts["flip_bit"]] ^= 1
                flipped.append(n)
            r = edge("clk", at(s), P_CLK, 1)
            ev.append((r + start_at, P_IO, 0) if not opts.get("start_in_low") else (r - 20, P_IO, 0))
            f = edge("clk", at(s) + HIGH, P_CLK, 0)
            for k, b in enumerate(bits):
                rr = at(s + 1 + k) + shift("clk", counter["clk"])
                when = f + bit_at if bit_at != "late" else rr - 11
                ev.append((when, P_IO, b))
                edge("clk", at(s + 1 + k), P_CLK, 1)
                f = edge("clk", at(s + 1 + k) + HIGH, P_CLK, 0)
            rr = at(s + 25) + shift("clk", counter["clk"])
            ev.append((f + bit_at if bit_at != "late" else rr - 11, P_IO, 0))
            r = edge("clk", at(s + 25), P_CLK, 1)
            if not opts.get("no_stop"):
                ev.append((r + stop_at, P_IO, 1))
            if opts.get("hold_io_low"):
                ev.append((r + HIGH + 60, P_IO, 0))
                ev.append((r + HIGH + 300, P_IO, 1))
            edge("clk", at(s + 25) + HIGH, P_CLK, 0)
            nb = len(data)
            if opts.get("short_read") and ctrl == 0x30:
                nb -= 1
                data = data[:nb]
            pulses = 8 * nb + (0 if opts.get("no_extra") else 1)
            for j in range(pulses):
                edge("clk", at(s + 26 + j), P_CLK, 1)
                edge("clk", at(s + 26 + j) + HIGH, P_CLK, 0)
            done = [at(s + 26 + 8 * i + 7) + HIGH + 3 for i in range(nb)]
            s += 28 + 8 * nb - (1 if opts.get("no_idle") else 0)
        if opts.get("read_late"):
            # a reader that samples one bit late: every byte shifted by one bit
            bits = [(b >> k) & 1 for b in data for k in range(8)][1:] + [1]
            data = [sum(bits[8 * i + k] << k for k in range(8)) for i in range(len(data))]
        rx += list(zip(done, data))
    if opts.get("clk_glitch"):
        ev += [(T0 - 500, P_CLK, 1), (T0 - 499, P_CLK, 0)]
    if opts.get("io_glitch"):
        ev += [(T0 - 500, P_IO, 0), (T0 - 499, P_IO, 1)]
    if opts.get("clk_high_at_end"):
        end = T0 + SLOT * s + 100
        ev.append((end, P_CLK, 1))
    return ev, rx, s


def generate(card, ops, cycles, opts=None):
    """pe_sim's stdout for an ideal (or faulty) reader."""
    opts = opts or {}
    ev, rx, _ = ideal_events(card, ops, opts)
    ev.sort()
    reg, lines = 0xFF, ["pins 0 ff"]
    i = 0
    changes = {}
    for c, p, v in ev:
        changes.setdefault(c, []).append((p, v))
    for c in sorted(changes):
        if c >= cycles:
            break
        new = reg
        for p, v in changes[c]:
            new = (new & ~(1 << p)) | (v << p)
        if new != reg:
            lines.append("pins %d %02x" % (c, new))
            reg = new
    words = [b for _, b in rx]
    times = [t for t, _ in rx]
    if opts.get("rx_wrong") is not None:
        words[opts["rx_wrong"]] ^= 0x10
    if opts.get("rx_missing"):
        words, times = words[:-1], times[:-1]
    if opts.get("rx_extra"):
        words, times = words + [0x00], times + [times[-1] + 5]
    if opts.get("rx_high_bits"):
        words = [w | 0x0100 for w in words]
    if opts.get("rx_at_end"):
        times = [cycles - 10 - len(times) + k for k in range(len(times))]
    tag = "rx1" if opts.get("thread1") else "rx"
    rx_lines = []
    for k, (t, w) in enumerate(zip(times, words)):
        use = tag
        if opts.get("mixed_threads") and k % 2:
            use = "rx1"
        rx_lines.append((t, "%s %d %d" % (use, t, w)))
    out = [(int(l.split()[1]), l) for l in lines] + rx_lines
    out.sort(key=lambda x: x[0])
    return "\n".join(l for _, l in out) + "\n"


def alt(kind, k):
    return 5 if k % 2 else -5


# Waveforms that keep every rule of the sheet: the judge must pass them.
VARIANTS = {
    "ideal": {},
    "every edge 5 late": {"shift": lambda kind, k: 5},
    "every edge 5 early": {"shift": lambda kind, k: -5},
    "edges alternately 5 early and 5 late": {"shift": alt},
    "bits put out 11 after the fall": {"bit_at": 11},
    "bits put out 11 before the rise": {"bit_at": "late"},
    "start and stop at the earliest (R + 40)": {"start_at": 40, "stop_at": 40},
    "start and stop at the latest (F - 40)": {"start_at": 85, "stop_at": 85},
    "RST low first, CLK low at cycle 100": {"rst_low_at": 1, "clk_low_at": 100},
    "CLK low first, RST low at cycle 100": {"clk_low_at": 1, "rst_low_at": 100},
    "rx words from thread 1": {"thread1": True},
    "rx words pushed only at the end": {"rx_at_end": True},
}

# Each breaks one rule: the judge must fail every one.
FAULTS = {
    "one command bit flipped": {"flip_bit": 5},
    "command bytes MSB first": {"msb_first": True},
    "one rx byte wrong": {"rx_wrong": 2},
    "an rx word missing": {"rx_missing": True},
    "an extra rx word": {"rx_extra": True},
    "bits 15..8 set in rx words": {"rx_high_bits": True},
    "rx words from both threads": {"mixed_threads": True},
    "card's bits read one bit late": {"read_late": True},
    "one CLK edge 6 late": {"shift": lambda kind, k: 6 if (kind, k) == ("clk", 40) else 0},
    "one CLK edge 6 early": {"shift": lambda kind, k: -6 if (kind, k) == ("clk", 41) else 0},
    "one RST edge 6 late": {"shift": lambda kind, k: 6 if (kind, k) == ("rst", 1) else 0},
    "slots of 251 cycles": {"slot": 251},
    "RST falls 6 early (RST high 24.4 us)": {"rst_fall": 244},
    "start condition at R + 39 (t2)": {"start_at": 39},
    "start condition at F - 39 (t3)": {"start_at": 86},
    "stop condition at R + 39 (t6)": {"stop_at": 39},
    "stop condition at F - 39": {"stop_at": 86},
    "bit changed 10 after the fall (hold)": {"bit_at": 10},
    "start set up while CLK is low": {"start_in_low": True},
    "no stop condition": {"no_stop": True},
    "I/O pulled low after the stop": {"hold_io_low": True},
    "no pulse after the card's bytes": {"no_extra": True},
    "Read Main Memory one byte short": {"short_read": True},
    "no idle slot": {"no_idle": True},
    "reset pulse without its clock pulse": {"no_reset_clock": True},
    "RST still high at cycle 100": {"rst_low_at": 101},
    "CLK still high at cycle 100": {"clk_low_at": 101},
    "a one-cycle CLK glitch before slot 0": {"clk_glitch": True},
    "a one-cycle I/O glitch before slot 0": {"io_glitch": True},
    "CLK left high at the end": {"clk_high_at_end": True},
}


if __name__ == "__main__":
    import sys
    card = {"mem": [random.Random(1).randrange(256) for _ in range(256)], "prot": [1, 2, 3, 4], "ec": 3}
    sys.stdout.write(generate(card, [("reset",), ("cmd", 0x30, 0xFC, 0)], 26750))
