#!/usr/bin/env python3
"""An ideal SAE J2716 SENT transmitter, as a waveform: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_wave.py [--fault NAME] run ANY.s -tx FILE -cycles N [ignored ...]

and prints P0's changes in the simulator's format ("pins CYCLE XX"),
starting high at cycle 0 as a push-pull pin does after reset. The words it
takes are the task sheet's: two a frame, word A = status, D1, D2, D3 from
the top nibble down, word B = 0, D4, D5, D6. It reads them back into frames
in its own way (frames_of below, written apart from accept.py's tx_words)
and exits with an error, which the judge counts as a failure, if the
stream is not what the sheet says.

It is written apart from accept.py on purpose, and works differently: its
CRC is the table walk of SAE J2716 (seed, one table step a nibble, then
one step for the zero nibble), built here from polynomial division by
11101, where accept.py shifts bits through a register; and it places edges
by walking a running clock, where accept.py sums ticks from the frame's
first fall. If the two disagree, the self-test fails.

--fault breaks the waveform in one named way (FAULTS below), to show that
the judge fails what it should. A few names are not faults but waveforms at
the very edge of what the task sheet allows, which must still pass."""
import sys

TICK = 30          # cycles a tick: 3 us at 10 MHz

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":        (True,  "ideal: first frame at cycle 3000, pause pulses of 150 ticks"),
    "jitter2":     (True,  "every edge 2 cycles off its ideal place, alternately late and early (the limit)"),
    "pause110":    (True,  "pause pulses of 110 ticks (the shortest allowed)"),
    "pause768":    (True,  "pause pulses of 768 ticks (the longest allowed)"),
    "pausevary":   (True,  "a different pause pulse in every frame, 110 to 768 ticks"),
    "start20000":  (True,  "first frame at cycle 20000 (the limit)"),
    "start1":      (True,  "first frame at cycle 1"),
    "flipnib":     (False, "one data nibble of the last frame one higher (CRC left as it was)"),
    "flipcrc":     (False, "the CRC nibble of the last frame one higher"),
    "legacycrc":   (False, "the legacy CRC (no zero nibble at the end)"),
    "crcstatus":   (False, "the CRC taken over the status nibble too"),
    "swapwords":   (False, "D1 to D3 and D4 to D6 swapped"),
    "status0":     (False, "the status nibble always sent as 0"),
    "late3":       (False, "one falling edge 3 cycles late"),
    "early3":      (False, "one rising edge 3 cycles early"),
    "low4":        (False, "low times of 4 ticks"),
    "low6":        (False, "low times of 6 ticks"),
    "tick31":      (False, "a tick of 31 cycles (3.1 us)"),
    "tick29":      (False, "a tick of 29 cycles"),
    "cal55":       (False, "calibration pulses of 55 ticks"),
    "nib11":       (False, "nibbles of 11 + value ticks"),
    "pause100":    (False, "pause pulses of 100 ticks"),
    "pause109":    (False, "pause pulses of 109 ticks"),
    "pause769":    (False, "pause pulses of 769 ticks"),
    "pausehalf":   (False, "pause pulses of 150.5 ticks (15 cycles off a whole tick)"),
    "nopause":     (False, "no pause pulse: frames back to back"),
    "start20001":  (False, "first frame at cycle 20001"),
    "earlydip":    (False, "a 1-cycle low pulse at cycle 50, before the first frame"),
    "glitch":      (False, "a 1-cycle high glitch in the middle of a pulse's low time"),
    "endlow":      (False, "the line falls again 200 ticks after the last pause pulse and stays low"),
    "tail":        (False, "a whole extra pulse after the last frame's pause pulse"),
    "repeat":      (False, "the last frame sent twice"),
    "drop":        (False, "the last frame not sent"),
    "inverted":    (False, "the line inverted: idles low, pulses high"),
}


def _mod(v, width):
    """v (an int, bits as polynomial coefficients) modulo x^4+x^3+x^2+1."""
    for k in range(width - 1, 3, -1):
        if v >> k & 1:
            v ^= 0x1D << (k - 4)
    return v


TABLE = [_mod(i, 8) for i in range(256)]   # TABLE[16a + b] = (a x^4 + b) mod P


def crc(status, data, fault="none"):
    seq = ([status] if fault == "crcstatus" else []) + list(data)
    c = 5
    for d in seq:
        c = TABLE[16 * c + d]
    if fault != "legacycrc":
        c = TABLE[16 * c]
    return c


def pulses(frames, fault):
    """[(ticks, ...)] for each frame: the ten pulse lengths in ticks."""
    out = []
    for k, (s, d) in enumerate(frames):
        if fault == "status0":
            s = 0
        if fault == "swapwords":
            d = d[3:] + d[:3]
        c = crc(s, d, fault)
        last = k == len(frames) - 1
        if fault == "flipcrc" and last:
            c = (c + 1) % 16
        if fault == "flipnib" and last:
            d = [(d[0] + 1) % 16] + d[1:]
        nib = 11 if fault == "nib11" else 12
        cal = 55 if fault == "cal55" else 56
        pause = {"pause110": 110, "pause768": 768, "pause100": 100, "pause109": 109,
                 "pause769": 769, "pausehalf": 150.5}.get(fault, 150)
        if fault == "pausevary":
            pause = [110, 768, 300, 111, 767, 200, 555, 123][k % 8]
        row = [cal, nib + s] + [nib + x for x in d] + [nib + c]
        if fault != "nopause":
            row.append(pause)
        out.append(row)
    return out


def edges(frames, fault="none"):
    """[(cycle, level)] of P0 after cycle 0."""
    tick = {"tick31": 31, "tick29": 29}.get(fault, TICK)
    low = {"low4": 4, "low6": 6}.get(fault, 5) * tick
    t = {"start20000": 20000, "start1": 1, "start20001": 20001}.get(fault, 3000)
    if fault == "repeat":
        frames = frames + frames[-1:]
    if fault == "drop":
        frames = frames[:-1]
    out, firsts = [], set()
    if fault == "earlydip":
        out += [(50, 0), (51, 1)]
    rows = pulses(frames, fault)
    for k, row in enumerate(rows):
        firsts.add(len(out))
        for i, n in enumerate(row):
            out += [(t, 0), (t + low, 1)]
            if fault == "glitch" and k == 0 and i == 3:
                out[-1:-1] = [(t + 70, 1), (t + 71, 0)]
            t += int(round(n * tick))
    if fault == "tail":
        out += [(t, 0), (t + low, 1)]
    if fault == "endlow":
        out += [(out[-1][0] - low + 200 * tick, 0)]
    if fault == "late3":
        i = len(out) // 2 - (len(out) // 2) % 2      # a fall
        out[i] = (out[i][0] + 3, 0)
    if fault == "early3":
        i = len(out) // 2 + 1 - (len(out) // 2) % 2  # a rise
        out[i] = (out[i][0] - 3, 1)
    if fault == "jitter2":
        # frames' first falls stay where they are, since every place is
        # counted from them; every other edge moves 2 cycles
        out = [(c if n in firsts else c + (2 if n % 4 in (1, 2) else -2), v)
               for n, (c, v) in enumerate(out)]
    return out


def pins_text(frames, cycles, fault="none"):
    """What pe_sim would print: P0 high at cycle 0, then every change."""
    inv = fault == "inverted"
    lines = ["pins 0 %02x" % (0xFE if inv else 0xFF)]
    for c, v in edges(frames, fault):
        if c < cycles:
            lines.append("pins %d %02x" % (c, 0xFE | (v ^ inv)))
    return "\n".join(lines) + "\n"


def frames_of(words):
    """The frames a word stream asks for, by the task sheet's rules."""
    if not words or len(words) % 2:
        raise ValueError("%d words: not two a frame" % len(words))
    out = []
    for a, b in zip(words[0::2], words[1::2]):
        if not 0 <= a < 65536 or not 0 <= b < 4096:
            raise ValueError("words 0x%x 0x%x are not the sheet's" % (a, b))
        out.append((a >> 12, [(a >> 8) & 15, (a >> 4) & 15, a & 15,
                              (b >> 8) & 15, (b >> 4) & 15, b & 15]))
    return out


def main(argv):
    fault = "none"
    if argv[:1] == ["--fault"]:
        fault, argv = argv[1], argv[2:]
    if fault not in FAULTS or argv[:1] != ["run"] or "-tx" not in argv or "-cycles" not in argv:
        sys.stderr.write(__doc__)
        return 2
    with open(argv[argv.index("-tx") + 1]) as f:
        words = [int(line, 0) for line in f if line.strip()]
    cycles = int(argv[argv.index("-cycles") + 1])
    try:
        frames = frames_of(words)
    except ValueError as e:
        sys.stderr.write("ideal_wave: the TX words are not the task sheet's: %s\n" % e)
        return 3
    sys.stdout.write(pins_text(frames, cycles, fault))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
