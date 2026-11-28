#!/usr/bin/env python3
"""An ideal I2C target as pe_sim output (pins and rx lines), with named
faults, for checking the judge. Not chip firmware: it computes what a
correct chip's outputs would be from the judge's own schedule, and breaks
them on purpose.

    ideal_wave.py FAULT [case number] [seed]

prints the simulated stdout for that fault on that case of accept.py's
cases_for(seed). FAULTS lists the faults; GOOD are those that must pass."""
import os
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import accept as A  # noqa: E402


def sda_changes(falls, delay):
    """[(cycle, level)] of the chip's SDA output: the wanted level of each
    fall set delay(k, f) cycles after it."""
    out, level = [(0, 1)], 1
    for k, (f, want) in enumerate(falls):
        if want != level:
            level = want
            out.append((f + delay(k, f), level))
    return out


def overlay(changes, start, stop, level):
    """The output held at level from cycle start to stop - 1."""
    def at(c):
        return A.level_at(changes, c)
    after = at(stop)
    pts = sorted({c for c, _ in changes} | {start, stop})
    out = []
    for c in pts:
        v = level if start <= c < stop else (after if c == stop else at(c))
        if not out or out[-1][1] != v:
            out.append((c, v))
    return out


def stdout_of(sda, scl, rx):
    cycles = sorted({c for c, _ in sda} | {c for c, _ in scl})
    lines = []
    for c in cycles:
        v = 0xFC | A.level_at(sda, c) | (A.level_at(scl, c) << 1)
        if not lines or lines[-1][1] != v:
            lines.append((c, v))
    ev = [(c, 0, "pins %d %02x" % (c, v)) for c, v in lines]
    ev += [(int(l.split()[1]), 1, l) for l in rx]
    return "\n".join(l for _, _, l in sorted(ev, key=lambda e: e[:2])) + "\n"


def rx_list(transfers, sched):
    return A.ideal_rx_lines(transfers, sched)


def clock_index(sched, pred):
    """The first clock satisfying pred(clock, transfer index), or None."""
    for k, c in enumerate(sched["clocks"]):
        if pred(c):
            return k
    return None


def fall_index(sched, clock_k):
    f = sched["clocks"][clock_k]["fall"]
    return [g for g, _ in sched["falls"]].index(f)


# Each fault: (transfers, sched) -> (stdout, scl_od) or None when the case
# has nothing for that fault to break.

def f_ideal(t, s, delay=4, scl_od=True):
    return stdout_of(sda_changes(s["falls"], lambda k, f: delay), [(0, 1)], rx_list(t, s)), scl_od


def f_changed_falls(t, s, falls):
    return stdout_of(sda_changes(falls, lambda k, f: 4), [(0, 1)], rx_list(t, s)), True


def chip_clocks(s, want_chip, kind=None):
    return [k for k, c in enumerate(s["clocks"]) if c["chip"] == want_chip]


def with_fall(s, fk, want):
    falls = list(s["falls"])
    falls[fk] = (falls[fk][0], want)
    return falls


def read_data_clocks(t, s):
    """Clock indices of the chip's data bits in reads."""
    out, k = [], 0
    for n, tr in enumerate(t):
        nclk = 9 + 9 * len(tr["data"])
        if tr["addr"] == A.OWN and tr["rw"] == "r":
            for j in range(len(tr["data"])):
                out += list(range(k + 9 + 9 * j, k + 9 + 9 * j + 8))
        k += nclk
    return out


def ack_clocks(t, s, of="own address"):
    out, k = [], 0
    for tr in t:
        nclk = 9 + 9 * len(tr["data"])
        if of == "own address" and tr["addr"] == A.OWN:
            out.append(k + 8)
        if of == "other address" and tr["addr"] != A.OWN:
            out.append(k + 8)
        if of == "written byte" and tr["addr"] == A.OWN and tr["rw"] == "w":
            out += [k + 17 + 9 * j for j in range(len(tr["data"]))]
        if of == "controller ack" and tr["addr"] == A.OWN and tr["rw"] == "r":
            out += [k + 17 + 9 * j for j in range(len(tr["data"]))]
        k += nclk
    return out


def flip_one_read_bit(t, s):
    ks = read_data_clocks(t, s)
    if not ks:
        return None
    k = ks[len(ks) // 2]
    fk = fall_index(s, k)
    return f_changed_falls(t, s, with_fall(s, fk, 1 - s["falls"][fk][1]))


def no_ack_of_address(t, s):
    ks = ack_clocks(t, s, "own address")
    if not ks:
        return None
    return f_changed_falls(t, s, with_fall(s, fall_index(s, ks[0]), 1))


def ack_other_address(t, s):
    ks = ack_clocks(t, s, "other address")
    if not ks:
        return None
    return f_changed_falls(t, s, with_fall(s, fall_index(s, ks[0]), 0))


def no_ack_of_byte(t, s):
    ks = ack_clocks(t, s, "written byte")
    if not ks:
        return None
    return f_changed_falls(t, s, with_fall(s, fall_index(s, ks[-1]), 1))


def drives_controller_ack(t, s):
    """The chip pulls SDA low in the controller's ACK/NACK clock of a read."""
    ks = ack_clocks(t, s, "controller ack")
    if not ks:
        return None
    return f_changed_falls(t, s, with_fall(s, fall_index(s, ks[-1]), 0))


def ack_held_a_clock_long(t, s):
    """An ACK of a written byte kept through the next clock."""
    ks = ack_clocks(t, s, "written byte") + ack_clocks(t, s, "own address")
    ks = [k for k in ks if k + 1 < len(s["clocks"])
          and s["clocks"][k + 1]["fall"] - s["clocks"][k]["fall"] == A.PERIOD
          and s["clocks"][k + 1]["chip"] == 1]
    if not ks:
        return None
    fk = fall_index(s, ks[0]) + 1
    return f_changed_falls(t, s, with_fall(s, fk, 0))


def sda_stuck_at_end(t, s):
    """The last ACK of the run is never released."""
    ks = [k for k, c in enumerate(s["clocks"]) if c["chip"] == 0]
    if not ks:
        return None
    fk = fall_index(s, ks[-1])
    falls = [(f, 0 if i > fk else w) for i, (f, w) in enumerate(s["falls"])]
    return f_changed_falls(t, s, falls)


def delay_fault(d):
    def fault(t, s):
        if not any(w == 0 for _, w in s["falls"]):
            return None
        return f_ideal(t, s, delay=d)
    return fault


def one_late_change(t, s):
    """Every change on time but one, 10 cycles after its fall."""
    falls = s["falls"]
    changes = [k for k in range(len(falls)) if falls[k][1] != (falls[k - 1][1] if k else 1)]
    if not changes:
        return None
    late = changes[len(changes) // 2]
    return stdout_of(sda_changes(falls, lambda k, f: 10 if k == late else 4), [(0, 1)], rx_list(t, s)), True


def glitch_while_scl_high(t, s):
    """One cycle of SDA pulled low in the high phase of a controller clock
    whose bit is 1."""
    for c in s["clocks"]:
        if c["chip"] == 1 and c["ctl"] == 1:
            base = sda_changes(s["falls"], lambda k, f: 4)
            if A.level_at(base, c["rise"] + 3) != 1:
                continue
            return stdout_of(overlay(base, c["rise"] + 3, c["rise"] + 4, 0), [(0, 1)], rx_list(t, s)), True
    return None


def low_in_start_hold(t, s):
    """SDA pulled low by the chip between a START and its first clock."""
    first = s["falls"][0][0]
    base = sda_changes(s["falls"], lambda k, f: 4)
    return stdout_of(overlay(base, first - 6, first - 4, 0), [(0, 1)], rx_list(t, s)), True


def stretches_scl(t, s):
    """The chip holds SCL low for 20 cycles after the first fall."""
    f = s["falls"][0][0]
    sda = sda_changes(s["falls"], lambda k, f: 4)
    return stdout_of(sda, [(0, 1), (f + 3, 0), (f + 23, 1)], rx_list(t, s)), True


def reads_lsb_first(t, s):
    rd = [tr for tr in t if tr["addr"] == A.OWN and tr["rw"] == "r"]
    if not any(b != int("{:08b}".format(b)[::-1], 2) for tr in rd for b in tr["data"]):
        return None
    t2 = [dict(tr, data=[int("{:08b}".format(b)[::-1], 2) for b in tr["data"]])
          if tr["addr"] == A.OWN and tr["rw"] == "r" else tr for tr in t]
    s2 = A.schedule(t2)
    return stdout_of(sda_changes(s2["falls"], lambda k, f: 4), [(0, 1)], rx_list(t, s)), True


def takes_word_after_nack(t, s):
    """After each read the chip takes one TX word too many, so each later
    read sends bytes one word on."""
    words = A.tx_words(t)
    reads = [k for k, tr in enumerate(t) if tr["addr"] == A.OWN and tr["rw"] == "r"]
    if len(reads) < 2:
        return None
    t2, pos, extra = [], 0, 0
    for tr in t:
        if tr["addr"] == A.OWN and tr["rw"] == "r":
            n = len(tr["data"])
            got = [(words[pos + extra + i] if pos + extra + i < len(words) else 0xFF) for i in range(n)]
            t2.append(dict(tr, data=got))
            pos += n
            extra += 1
        else:
            t2.append(tr)
    if t2 == t:
        return None
    s2 = A.schedule(t2)
    return stdout_of(sda_changes(s2["falls"], lambda k, f: 4), [(0, 1)], rx_list(t, s)), True


def acks_nothing(t, s):
    """A sniffer: it never drives SDA but pushes the right words."""
    if all(tr["addr"] != A.OWN for tr in t):
        return None     # then never driving SDA is right
    return stdout_of([(0, 1)], [(0, 1)], rx_list(t, s)), True


def rx_fault(edit):
    def fault(t, s):
        lines = rx_list(t, s)
        new = edit(t, lines)
        if new is None or new == lines:
            return None
        return stdout_of(sda_changes(s["falls"], lambda k, f: 4), [(0, 1)], new), True
    return fault


def _rx(lines):
    return [(int(l.split()[1]), int(l.split()[2])) for l in lines]


def _lines(pairs):
    return ["rx %d %d" % p for p in pairs]


def rx_no_stop_word(t, lines):
    p = _rx(lines)
    k = next((i for i, (_, w) in enumerate(p) if w == A.RX_STOP), None)
    return None if k is None else _lines(p[:k] + p[k + 1:])


def rx_stop_word_after_sr(t, lines):
    own_sr = [tr for tr in t if tr["addr"] == A.OWN and tr["end"] == "Sr"]
    if not own_sr:
        return None
    t2 = [dict(tr, end="P") if tr is own_sr[0] else tr for tr in t]
    want = A.rx_words(t2)
    p = _rx(lines)
    return _lines([(p[min(i, len(p) - 1)][0] if p else 0, w) for i, w in enumerate(want)])


def rx_stop_word_for_other(t, lines):
    if not any(tr["addr"] != A.OWN and tr["end"] == "P" for tr in t):
        return None
    return lines + ["rx 999999 %d" % A.RX_STOP]


def rx_missing_address_word(t, lines):
    p = _rx(lines)
    k = next((i for i, (_, w) in enumerate(p) if w in (A.RX_ADDR_W, A.RX_ADDR_R)), None)
    return None if k is None else _lines(p[:k] + p[k + 1:])


def rx_read_marked_write(t, lines):
    p = _rx(lines)
    k = next((i for i, (_, w) in enumerate(p) if w == A.RX_ADDR_R), None)
    if k is None:
        return None
    p[k] = (p[k][0], A.RX_ADDR_W)
    return _lines(p)


def rx_wrong_byte(t, lines):
    p = _rx(lines)
    k = next((i for i, (_, w) in enumerate(p) if w < 0x100), None)
    if k is None:
        return None
    p[k] = (p[k][0], p[k][1] ^ 0x10)
    return _lines(p)


def rx_high_bits_set(t, lines):
    p = _rx(lines)
    k = next((i for i, (_, w) in enumerate(p) if w < 0x100), None)
    if k is None:
        return None
    p[k] = (p[k][0], p[k][1] | 0x8000)
    return _lines(p)


def rx_extra_word(t, lines):
    return lines + ["rx 999999 0"]


def rx_other_address_reported(t, lines):
    if all(tr["addr"] == A.OWN for tr in t):
        return None
    return ["rx 1 %d" % A.RX_ADDR_W] + lines


def rx_all_at_end(t, s):
    lines = rx_list(t, s)
    end = s["end"] - 1
    return stdout_of(sda_changes(s["falls"], lambda k, f: 4), [(0, 1)],
                     ["rx %d %s" % (end, l.split()[2]) for l in lines]), True


GOOD = {
    "ideal": lambda t, s: f_ideal(t, s),
    "ideal, changes 3 cycles after each fall": lambda t, s: f_ideal(t, s, delay=3),
    "ideal, changes 9 cycles after each fall": lambda t, s: f_ideal(t, s, delay=9),
    "ideal, changes alternately 3 and 9 cycles after": lambda t, s: (
        stdout_of(sda_changes(s["falls"], lambda k, f: 3 if k % 2 else 9), [(0, 1)], rx_list(t, s)), True),
    "ideal, SCL left as an input": lambda t, s: f_ideal(t, s, scl_od=False),
    "ideal, every rx word pushed at the end": rx_all_at_end,
}

BAD = {
    "one bit of a byte sent flipped": flip_one_read_bit,
    "the chip's address not ACKed": no_ack_of_address,
    "another address ACKed": ack_other_address,
    "a written byte not ACKed": no_ack_of_byte,
    "SDA pulled low in the controller's ACK clock": drives_controller_ack,
    "an ACK held one clock too long": ack_held_a_clock_long,
    "SDA left low at the end": sda_stuck_at_end,
    "every change 2 cycles after SCL falls": delay_fault(2),
    "every change 10 cycles after SCL falls": delay_fault(10),
    "one change 10 cycles after SCL falls": one_late_change,
    "a one-cycle SDA glitch while SCL is high": glitch_while_scl_high,
    "SDA pulled low in a START's hold": low_in_start_hold,
    "SCL stretched": stretches_scl,
    "bytes sent least significant bit first": reads_lsb_first,
    "a TX word taken after each NACK": takes_word_after_nack,
    "never drives SDA (a sniffer)": acks_nothing,
    "rx: a STOP word missing": rx_fault(rx_no_stop_word),
    "rx: a STOP word for a transfer ended by repeated START": rx_fault(rx_stop_word_after_sr),
    "rx: a STOP word after another address": rx_fault(rx_stop_word_for_other),
    "rx: an address word missing": rx_fault(rx_missing_address_word),
    "rx: a read marked as a write": rx_fault(rx_read_marked_write),
    "rx: one byte wrong": rx_fault(rx_wrong_byte),
    "rx: bit 15 set on a byte": rx_fault(rx_high_bits_set),
    "rx: one word too many": rx_fault(rx_extra_word),
    "rx: another address reported": rx_fault(rx_other_address_reported),
}

FAULTS = dict(GOOD, **BAD)


def main(argv):
    if len(argv) < 2 or argv[1] not in FAULTS:
        print(__doc__)
        print("faults:\n  " + "\n  ".join(FAULTS))
        return 2
    case = int(argv[2]) if len(argv) > 2 else 2
    seed = int(argv[3]) if len(argv) > 3 else 1
    name, t = A.cases_for(seed)[case]
    got = FAULTS[argv[1]](t, A.schedule(t))
    if got is None:
        print("fault does not apply to case %d (%s)" % (case, name), file=sys.stderr)
        return 1
    sys.stdout.write(got[0])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
