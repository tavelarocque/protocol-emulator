#!/usr/bin/env python3
"""An ideal TLC5620 interface as a waveform generator, with named faults.

Not chip firmware: it writes, directly, the lines pe_sim would print
("pins CYCLE XX") for a program that drives the DAC's four lines the way the
task sheet asks. selftest.py feeds them to accept.judge.

Pins: P0 CLK, P1 DATA, P2 LOAD, P3 LDAC; P4 to P7 stay at the reset level 1.
The schedule, with the default timing (every limit met exactly):
  cycle 0: all pins high (the reset level of a push-pull pin);
  cycle 2: CLK low;
  a write: for each of its 11 bits, DATA takes the bit at cycle t (only if it
  changes; t is one cycle before the rise, or the cycle after the previous
  fall if that is later); CLK rises and falls HIGH cycles later, and the
  next rise is LOW cycles after that fall (HIGH = LOW = 5: 1 MHz exactly);
  after the 11th fall LOAD falls 1 cycle later and is low 3 cycles; if the write asks, LDAC falls in
  the cycle LOAD rises and is low 3 cycles; the next write's first CLK rise
  comes GAP cycles after the write's end."""
import sys

sys.dont_write_bytecode = True
import accept as A  # noqa: E402


class Sched:
    def __init__(self, **kw):
        self.startup = 2
        self.first = 40          # the first write's first CLK rise
        self.high = 5
        self.low = 5
        self.load_delay = 1      # 11th fall to LOAD fall
        self.load_len = 3
        self.ldac_delay = 0      # LOAD rise to LDAC fall
        self.ldac_len = 3
        self.gap = 20            # a write's end to the next first CLK rise
        self.__dict__.update(kw)


def build(writes, fault="ideal", fault_write=0):
    """(sim stdout text, cycles). fault names a deliberate change; see FAULTS."""
    s = Sched()
    if fault == "startup_at_100":
        s.startup = 100
    if fault == "not_low_by_100":
        s.startup = 101
    if fault == "slow_limits":
        s.first, s.high, s.low, s.gap, s.load_len, s.ldac_len = 1000, 40, 40, 1000, 30, 30
    if fault == "first_too_late":
        s.first = 1001
    if fault == "gap_too_long":
        s.gap = 1001
    if fault == "write_too_long":
        s.high, s.low = 50, 50
    if fault == "clk_fast_high":
        s.high = 4     # falls 9 apart
    if fault == "clk_fast_low":
        s.low = 4      # falls 9 apart
    if fault == "clk_short_high":
        s.high, s.low = 1, 9
    if fault == "clk_short_low":
        s.high, s.low = 9, 1
    if fault == "load_short":
        s.load_len = 2
    if fault == "ldac_short":
        s.ldac_len = 2
    if fault == "load_same_cycle":
        s.load_delay = 0
    if fault == "ldac_overlap":
        s.ldac_delay = -1

    ev = {}  # cycle -> {pin: level}

    def put(c, pin, level):
        ev.setdefault(c, {})[pin] = level

    put(s.startup, A.CLK, 0)
    if fault == "data_noise":
        for c in range(5, 35, 3):
            put(c, A.DATA, (c // 3) & 1)
        put(35, A.DATA, 1)
    data = 1
    t_rise = max(s.first, s.startup + s.low)
    ws = list(writes)
    if fault == "missing_write":
        ws = ws[:fault_write] + ws[fault_write + 1:]
    if fault == "repeated_write":
        ws = ws[:fault_write + 1] + [ws[fault_write]] + ws[fault_write + 1:]
    end = None
    last_fall = s.startup
    for i, w in enumerate(ws):
        bits = A.write_bits(w)
        if i == fault_write:
            if fault == "flip_bit":
                bits[5] ^= 1
            if fault == "lsb_first":
                bits = bits[:3] + bits[3:][::-1]
            if fault == "wrong_dac":
                bits[1] ^= 1
            if fault == "twelve_clocks":
                bits = [1 - bits[0]] + bits
            if fault == "ten_clocks":
                bits = bits[1:]
        falls = []
        for b, bit in enumerate(bits):
            t = max(t_rise - 1, last_fall + 1)  # DATA held through the previous fall's cycle
            late = i == fault_write and b == 4 and fault == "data_setup_0"
            fall = t_rise + s.high
            if late:
                # DATA is wrong until the fall's own cycle: no setup time.
                put(t, A.DATA, 1 - bit)
                put(fall, A.DATA, bit)
                data = bit
            elif bit != data:
                put(t, A.DATA, bit)
                data = bit
            put(t_rise, A.CLK, 1)
            put(fall, A.CLK, 0)
            falls.append(fall)
            last_fall = fall
            if i == fault_write and b == 4 and fault == "data_hold_0":
                # The next level (the complement) appears in the fall's own cycle.
                put(fall, A.DATA, 1 - bit)
                data = 1 - bit
            if fault == "data_noise" and b < len(bits) - 1:
                # DATA moves while CLK is high, away from the fall; the next
                # bit's own change (or this restore) puts it back in time.
                put(t_rise + 2, A.DATA, 1 - data)
                put(t_rise + 3, A.DATA, data)
            t_rise = fall + s.low
        lf = falls[-1] + s.load_delay
        load_len = s.load_len
        if i == fault_write and fault == "clk_during_load":
            load_len = 12
        put(lf, A.LOAD, 0)
        lr = lf + load_len
        put(lr, A.LOAD, 1)
        end = lr
        update = w[3]
        if i == fault_write and fault == "ldac_missing":
            update = False
        if i == fault_write and fault == "ldac_extra":
            update = True
        low_mode = i == fault_write and fault == "ldac_held_low"
        if low_mode:
            put(lf - 1, A.LDAC, 0)
            put(lr + 1, A.LDAC, 1)
            end = lr + 1
        elif update:
            g = lr + s.ldac_delay
            put(g, A.LDAC, 0)
            put(g + s.ldac_len, A.LDAC, 1)
            end = max(end, g + s.ldac_len)
        nxt = max(end + s.gap, falls[-1] + s.low)
        if i == fault_write and fault == "clk_during_load":
            nxt = lr - 1
        if i == fault_write and fault == "ldac_late" and update:
            nxt = end - 1
        t_rise = nxt
    after = (end or 100) + 200
    if fault == "stray_load_after":
        put(after, A.LOAD, 0)
        put(after + 5, A.LOAD, 1)
    if fault == "stray_clk_after":
        put(after, A.CLK, 1)
        put(after + 6, A.CLK, 0)
    if fault == "clk_left_high":
        put(after, A.CLK, 1)
    if fault == "glitch_ldac_idle":
        put(after, A.LDAC, 0)
        put(after + 1, A.LDAC, 1)

    cycles = A.run_cycles(writes)
    reg = 0xFF
    lines = ["pins 0 ff"]
    for c in sorted(ev):
        new = reg
        for pin, level in ev[c].items():
            new = (new & ~(1 << pin)) | (level << pin)
        if new != reg and c < cycles:
            lines.append("pins %d %02x" % (c, new))
            reg = new
    return "\n".join(lines) + "\n", cycles


# name: (should the judge pass it?, does the fault need an update on the
# chosen write (True), its absence (False), or neither (None))
FAULTS = {
    "ideal": (True, None),
    "startup_at_100": (True, None),
    "slow_limits": (True, None),
    "data_noise": (True, None),
    "clk_short_high": (True, None),
    "clk_short_low": (True, None),
    "flip_bit": (False, None),
    "lsb_first": (False, None),
    "wrong_dac": (False, None),
    "data_setup_0": (False, None),
    "data_hold_0": (False, None),
    "clk_fast_high": (False, None),
    "clk_fast_low": (False, None),
    "twelve_clocks": (False, None),
    "ten_clocks": (False, None),
    "load_short": (False, None),
    "load_same_cycle": (False, None),
    "clk_during_load": (False, None),
    "ldac_missing": (False, True),
    "ldac_extra": (False, False),
    "ldac_overlap": (False, True),
    "ldac_short": (False, True),
    "ldac_late": (False, True),
    "ldac_held_low": (False, False),
    "not_low_by_100": (False, None),
    "first_too_late": (False, None),
    "gap_too_long": (False, None),
    "write_too_long": (False, None),
    "stray_load_after": (False, None),
    "stray_clk_after": (False, None),
    "clk_left_high": (False, None),
    "glitch_ldac_idle": (False, None),
    "missing_write": (False, None),
    "repeated_write": (False, None),
}


if __name__ == "__main__":
    w = [(1, True, 0xA5, False), (2, False, 0x3C, True)]
    out, cycles = build(w, sys.argv[1] if len(sys.argv) > 1 else "ideal")
    sys.stdout.write(out)
