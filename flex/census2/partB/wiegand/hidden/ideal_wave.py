#!/usr/bin/env python3
"""An ideal Wiegand reader and panel, as simulator output: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_wave.py [--fault NAME] run ANY.s -tx FILE -stimulus FILE -cycles N [ignored ...]

and prints what correct firmware would make the simulator print: the output
register ("pins CYCLE XX", P0 = D0 and P1 = D1 out, every other bit 1,
starting from "pins 0 ff") and the words pushed ("rx CYCLE WORD", decimal).

It is written apart from accept.py and works differently. It reads the TX
words back into commands by the task sheet's rules (and exits with an error,
which the judge counts as a failure, if they break them). It makes each
frame's parity bits by building the frame as one integer and counting its
ones with bin(), where accept.py sums lists. For a listen command it reads
the stimulus file alone, never the judge's frames: it finds the reader's
pulses from the edges of P2 and P3, splits them into frames at silences of
more than 10 ms, and takes the frame apart by the sheet's layout. So the
ideal result passes only if the judge's words, schedule and stimulus, this
reading of the sheet and sigrok's decoder all agree.

--fault breaks the result in one named way (FAULTS below), to show that the
judge fails what it should. A few names are not faults but results at the
very edge of what the task sheet allows, which must still pass."""
import sys

US = 10                 # cycles a microsecond at 10 MHz
MS = 10_000
PULSE, PERIOD, FIRST, GAP = 80 * US, 2 * MS, 2 * MS, 30 * MS
DEADLINE = 10 * MS

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":        (True,  "ideal: every edge on its place, each frame's words 2 cycles after its last pulse ends"),
    "late10":      (True,  "every edge 10 cycles late (the limit)"),
    "early10":     (True,  "every edge 10 cycles early (the limit)"),
    "jitter10":    (True,  "pulses alternately 10 cycles early and 10 late"),
    "wide":        (True,  "every pulse falls 10 early and rises 10 late (820 cycles low)"),
    "narrow":      (True,  "every pulse falls 10 late and rises 10 early (780 low)"),
    "deadline":    (True,  "each frame's words pushed 10 ms after the fall of its last pulse (the latest allowed)"),
    "atfall":      (True,  "each frame's words pushed in the cycle its last pulse falls"),
    "flipbit":     (False, "one card number bit of the last frame sent inverted, parity left as it was"),
    "bad_e":       (False, "the first frame's leading parity bit inverted"),
    "bad_o":       (False, "the last frame's trailing parity bit inverted"),
    "parity_all":  (False, "parity bits over all the data, not over each half"),
    "lsbfirst":    (False, "facility code and card number sent least significant bit first"),
    "swaplines":   (False, "D0 and D1 swapped: a 0 sent on D1"),
    "as34":        (False, "26-bit frames sent as 34-bit frames, the facility code widened"),
    "late11":      (False, "one pulse falls and rises 11 cycles late"),
    "short11":     (False, "one pulse rises 11 cycles early"),
    "long11":      (False, "one pulse rises 11 cycles late"),
    "slow1":       (False, "pulses 20001 cycles apart: the error adds up along a frame"),
    "first11":     (False, "the first frame 11 cycles late"),
    "gap11":       (False, "the second frame 11 cycles late"),
    "overlap":     (False, "D1 also low for 10 us inside one D0 pulse"),
    "glitch":      (False, "a one-cycle low pulse on D1 5 ms after the first frame"),
    "dropframe":   (False, "the last frame to send not sent"),
    "dupframe":    (False, "the last frame to send sent twice"),
    "stuck":       (False, "the last pulse never rises"),
    "rxflip":      (False, "the facility code of the last frame received with its low bit wrong"),
    "nocheck":     (False, "status always 0: parity not checked"),
    "swapstatus":  (False, "status bits 0 and 1 swapped"),
    "rxdrop":      (False, "the last word not pushed"),
    "rxextra":     (False, "one word too many, after the last"),
    "rxlate":      (False, "the last frame's words pushed 10 ms and 1 cycle after its last fall"),
    "rxearly":     (False, "the first frame's words pushed 1 cycle before its first pulse falls"),
    "rxorder":     (False, "card number before facility code in the first frame received"),
    "rxinsend":    (False, "a word 0 pushed at the end of every run that does not listen"),
    "txecho":      (False, "a pulse on D0 while listening, 5 ms after the reader's last frame"),
}


def frames_of(words):
    """(sends [(fmt, fc, cn)], listen fmt or None) by the task sheet's rules."""
    sends, listen, i = [], None, 0
    while i < len(words):
        w = words[i]
        if listen is not None:
            raise ValueError("a word after the listen command")
        if w in (1, 2):
            if i + 2 >= len(words):
                raise ValueError("a send command without its two words")
            fc, cn = words[i + 1], words[i + 2]
            if cn >> 16 or (w == 1 and fc >> 8) or fc >> 16:
                raise ValueError("a facility code or card number out of range")
            sends.append((26 if w == 1 else 34, fc, cn))
            i += 3
        elif w in (3, 4):
            listen = 26 if w == 3 else 34
            i += 1
        else:
            raise ValueError("word 0x%04x is not a command" % w)
    if not sends and listen is None:
        raise ValueError("no words")
    return sends, listen


def line_bits(fmt, fc, cn, fault):
    w = 8 if fmt == 26 else 16
    if fault == "as34" and fmt == 26:
        fmt, w = 34, 16
    data = (fc << 16) | cn                       # w + 16 data bits, the first sent highest
    n = w + 16
    if fault == "lsbfirst":
        data = (int(format(fc, "0%db" % w)[::-1], 2) << 16) | int(format(cn, "016b")[::-1], 2)
    h = n // 2
    top, low = data >> (n - h), data & ((1 << (n - h)) - 1)
    if fault == "parity_all":
        e = bin(data).count("1") & 1
        o = 1 ^ e
    else:
        e = bin(top).count("1") & 1              # makes top half plus E even
        o = 1 ^ (bin(low).count("1") & 1)        # makes low half plus O odd
    word = (e << (n + 1)) | (data << 1) | o
    return [(word >> k) & 1 for k in range(n + 1, -1, -1)]


def tx_events(sends, fault):
    """[(cycle, pin, level)] of D0 and D1 out."""
    sends = list(sends)
    if fault == "dropframe":
        sends = sends[:-1]
    if fault == "dupframe" and sends:
        sends = sends + [sends[-1]]
    ev, t, pulse_no = [], FIRST + (11 if fault == "first11" else 0), 0
    total = sum(len(line_bits(*s, fault)) for s in sends)
    period = PERIOD + (1 if fault == "slow1" else 0)
    for k, s in enumerate(sends):
        bits = line_bits(*s, fault)
        if fault == "flipbit" and k == len(sends) - 1:
            bits[-2] ^= 1
        if fault == "bad_e" and k == 0:
            bits[0] ^= 1
        if fault == "bad_o" and k == len(sends) - 1:
            bits[-1] ^= 1
        if fault == "gap11" and k == 1:
            t += 11
        for i, b in enumerate(bits):
            fall = t + i * period
            pin = (0 if b else 1) if fault == "swaplines" else (1 if b else 0)
            f, r = fall, fall + PULSE
            if fault == "late10":
                f, r = f + 10, r + 10
            elif fault == "early10":
                f, r = f - 10, r - 10
            elif fault == "jitter10":
                d = 10 if pulse_no % 2 else -10
                f, r = f + d, r + d
            elif fault == "wide":
                f, r = f - 10, r + 10
            elif fault == "narrow":
                f, r = f + 10, r - 10
            middle = pulse_no == total // 2
            if fault == "late11" and middle:
                f, r = f + 11, r + 11
            if fault == "short11" and middle:
                r -= 11
            if fault == "long11" and middle:
                r += 11
            ev.append((f, pin, 0))
            if not (fault == "stuck" and pulse_no == total - 1):
                ev.append((r, pin, 1))
            if fault == "overlap" and middle and pin == 0:
                ev += [(f + 100, 1, 0), (f + 200, 1, 1)]
            pulse_no += 1
        last = t + (len(bits) - 1) * period
        if fault == "glitch" and k == 0:
            ev += [(last + 5 * MS, 1, 0), (last + 5 * MS + 1, 1, 1)]
        t = last + GAP
    return ev


def reader_frames(stimulus):
    """[[(fall, rise, bit)]] of the reader's frames, from P2 (D0) and P3 (D1)."""
    pulses, prev, fell = [], 0xFF, {}
    for line in stimulus:
        part = line.split()
        if len(part) != 2:
            continue
        c, v = int(part[0]), int(part[1], 16)
        for pin, bit in ((2, 0), (3, 1)):
            was, now = (prev >> pin) & 1, (v >> pin) & 1
            if was and not now:
                fell[pin] = c
            elif now and not was and pin in fell:
                pulses.append((fell.pop(pin), c, bit))
        prev = v
    pulses.sort()
    frames = []
    for p in pulses:
        if frames and p[0] - frames[-1][-1][0] <= 10 * MS:
            frames[-1].append(p)
        else:
            frames.append([p])
    return frames


def panel_words(bits, fmt):
    """fc, cn, status from one frame's bits, by the sheet's layout."""
    w = 8 if fmt == 26 else 16
    value = 0
    for b in bits:
        value = value * 2 + b
    n = len(bits)
    if n != fmt:
        return None
    fc = (value >> (n - 1 - w)) & ((1 << w) - 1)
    cn = (value >> 1) & 0xFFFF
    h = (n - 2) // 2
    first = value >> (n - 1 - h)                  # E and the first half
    second = value & ((1 << (h + 1)) - 1)         # the second half and O
    status = (bin(first).count("1") & 1) | ((1 - (bin(second).count("1") & 1)) << 1)
    return fc, cn, status


def rx_events(stimulus, listen, fault):
    out = []
    frames = reader_frames(stimulus)
    for k, fr in enumerate(frames):
        got = panel_words([b for _, _, b in fr], listen)
        if got is None:
            continue
        fc, cn, status = got
        when = {"deadline": fr[-1][0] + DEADLINE, "atfall": fr[-1][0],
                "rxlate": fr[-1][0] + DEADLINE + 1}.get(fault, fr[-1][1] + 2)
        if fault == "rxlate" and k != len(frames) - 1:
            when = fr[-1][1] + 2
        if fault == "rxearly" and k == 0:
            when = fr[0][0] - 1
        if fault == "rxflip" and k == len(frames) - 1:
            fc ^= 1
        if fault == "nocheck":
            status = 0
        if fault == "swapstatus":
            status = ((status & 1) << 1) | (status >> 1)
        words = [fc, cn, status]
        if fault == "rxorder" and k == 0:
            words = [cn, fc, status]
        out += [(when, w) for w in words]
    if fault == "rxdrop" and out:
        out = out[:-1]
    if fault == "rxextra" and out:
        out.append((out[-1][0] + 1, 0))
    return out, frames


def main(argv):
    fault = "none"
    if argv[:1] == ["--fault"]:
        fault, argv = argv[1], argv[2:]
    if fault not in FAULTS or argv[:1] != ["run"] or "-tx" not in argv or "-cycles" not in argv \
            or "-stimulus" not in argv:
        sys.stderr.write(__doc__)
        return 2
    with open(argv[argv.index("-tx") + 1]) as f:
        words = [int(line, 0) for line in f if line.strip()]
    with open(argv[argv.index("-stimulus") + 1]) as f:
        stimulus = f.read().splitlines()
    cycles = int(argv[argv.index("-cycles") + 1])
    try:
        sends, listen = frames_of(words)
    except ValueError as e:
        sys.stderr.write("ideal_wave: the TX words are not the task sheet's: %s\n" % e)
        return 3
    ev = tx_events(sends, fault)
    rx = []
    if listen:
        rx, frames = rx_events(stimulus, listen, fault)
        if fault == "txecho" and frames:
            t = frames[-1][-1][0] + 5 * MS
            ev += [(t, 0, 0), (t + PULSE, 0, 1)]
    elif fault == "rxinsend":
        rx = [(cycles - 1, 0)]
    lines = [(0, 0, "pins 0 ff")]
    reg = 0xFF
    for c in sorted(set(c for c, _, _ in ev)):
        for cc, pin, v in ev:
            if cc == c:
                reg = (reg & ~(1 << pin)) | (v << pin)
        if 0 < c < cycles:
            lines.append((c, 0, "pins %d %02x" % (c, reg)))
    lines += [(c, 1, "rx %d %d" % (c, w)) for c, w in rx if c < cycles]
    lines.sort(key=lambda x: (x[0], x[1]))
    sys.stdout.write("\n".join(l for _, _, l in lines) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
