#!/usr/bin/env python3
"""An ideal SAE J1850 VPW transmitter as a waveform generator: what a
correct hand-in's `pe_sim run` would print for a run of frames, as
"pins CYCLE XX" lines. NOT chip firmware: it writes the simulator's output
format directly, so the judge can be checked before any firmware exists.

It shares no code with accept.py and computes differently: the CRC by
polynomial division of the whole message as one integer, the symbols from
a table keyed by (level, bit), the line as a list of (level, length)
segments.

wave(frames, **opts) -> pe_sim stdout text. Options (cycles at 10 MHz):
  start       cycle of the first SOF's rise (default 6000)
  low_at      cycle P0 is first driven low (default 1); None leaves the
              reset level (high) on until just before the first SOF
  gap         passive cycles from the end of a frame to the next SOF (4000)
  sof         SOF length (2000)
  short, long symbol lengths (640, 1280)
  jitter      (rng, d): each symbol's length moved by a random amount in
              -d..d
  fault       a named fault, or None; see FAULTS
"""
import random

CYCLES_PER_US = 10
FAULTS = (
    "flip_bit",          # one header bit sent inverted (the CRC is the right one's)
    "lsb_first",         # every byte least significant bit first
    "crc_not_inverted",  # the CRC's remainder sent without its complement
    "crc_init_zero",     # the CRC register started from 0
    "no_crc",            # the CRC byte left out
    "extra_byte",        # one more byte, 0x00, before the CRC
    "inverted",          # the whole line inverted (active low)
    "short_too_short",   # one short symbol 61 us
    "short_too_long",    # one short symbol 67 us
    "long_too_short",    # one long symbol 125 us
    "long_too_long",     # one long symbol 131 us
    "sof_short",         # the SOF 197 us
    "sof_long",          # the SOF 203 us
    "drop_frame",        # the second frame (or the only one) not sent
    "repeat_frame",      # the first frame sent twice
    "stray_pulse",       # a 64 us active pulse 5 ms after the last frame
    "glitch_in_gap",     # a one-cycle active glitch in the gap after the first frame
    "end_high",          # the line left active at the end of the run
    "rx_word",           # a word pushed to the host
    "missing_last_symbol",  # the frame ends one symbol early
)


def crc_j1850(data):
    """CRC-8/SAE-J1850 by long division: message * x^8, with the first 8
    message bits complemented (the register starting from all ones), the
    remainder complemented."""
    n = len(data) * 8
    msg = int.from_bytes(bytes(data), "big") ^ (0xFF << (n - 8))
    rem = msg << 8
    poly = 0x11D
    for shift in range(n + 8 - 9, -1, -1):
        if rem >> (shift + 8) & 1:
            rem ^= poly << shift
    return (rem & 0xFF) ^ 0xFF


def crc_variant(data, init, out_xor):
    reg = init
    for b in data:
        reg ^= b
        for _ in range(8):
            reg = ((reg << 1) ^ 0x1D) & 0xFF if reg & 0x80 else (reg << 1) & 0xFF
    return reg ^ out_xor


# (level of the symbol, bit) -> short or long
TABLE = {(0, 0): "short", (0, 1): "long", (1, 0): "long", (1, 1): "short"}


def frame_segments(frame, opts, rng):
    """[(level, length)] of one frame, the SOF first, ending with the last
    symbol (the line goes passive after it)."""
    fault = opts.get("fault")
    data = list(frame)
    if fault == "crc_not_inverted":
        crc = crc_variant(data, 0xFF, 0x00)
    elif fault == "crc_init_zero":
        crc = crc_variant(data, 0x00, 0xFF)
    else:
        crc = crc_j1850(data)
    if fault == "extra_byte":
        data = data + [0x00]
    if fault != "no_crc":
        data = data + [crc]
    bits = []
    for b in data:
        order = range(8) if fault == "lsb_first" else range(7, -1, -1)
        bits += [(b >> k) & 1 for k in order]
    if fault == "flip_bit":
        bits[3] ^= 1
    if fault == "missing_last_symbol":
        bits = bits[:-1]
    sof = opts.get("sof", 2000)
    if fault == "sof_short":
        sof = 1970
    if fault == "sof_long":
        sof = 2030
    lengths = {"short": opts.get("short", 640), "long": opts.get("long", 1280)}
    segs = [(1, sof)]
    level = 0
    bad_done = False
    for b in bits:
        kind = TABLE[(level, b)]
        n = lengths[kind]
        if opts.get("jitter"):
            jr, d = opts["jitter"]
            n += jr.randint(-d, d)
        if not bad_done:
            if fault == "short_too_short" and kind == "short":
                n, bad_done = 610, True
            elif fault == "short_too_long" and kind == "short":
                n, bad_done = 670, True
            elif fault == "long_too_short" and kind == "long":
                n, bad_done = 1250, True
            elif fault == "long_too_long" and kind == "long":
                n, bad_done = 1310, True
        segs.append((level, n))
        level ^= 1
    return segs


def wave(frames, start=6000, low_at=1, gap=4000, cycles=None, seed=0, **opts):
    fault = opts.get("fault")
    rng = random.Random(seed)
    frames = [list(f) for f in frames]
    if fault == "drop_frame":
        frames = [frames[0]] + frames[2:] if len(frames) > 1 else []
    if fault == "repeat_frame":
        frames = [frames[0]] + frames
    events = []  # (cycle, level)
    if low_at is None:
        events.append((start - 50, 0))
    else:
        events.append((low_at, 0))
    t = start
    for i, f in enumerate(frames):
        for level, n in frame_segments(f, opts, rng):
            events.append((t, level))
            t += n
        events.append((t, 0))
        end = t
        if fault == "glitch_in_gap" and i == 0:
            events.append((end + gap // 2, 1))
            events.append((end + gap // 2 + 1, 0))
        t = end + gap
    last_end = t - gap
    if fault == "stray_pulse":
        events.append((last_end + 50_000, 1))
        events.append((last_end + 50_640, 0))
    if fault == "end_high":
        events.append((last_end + 10_000, 1))
    if fault == "inverted":
        events = [(c, 1 - v) for c, v in events]
    lines = ["pins 0 ff"]
    level = 1
    for c, v in sorted(events, key=lambda e: e[0]):
        if cycles is not None and c >= cycles:
            break
        if v != level:
            lines.append("pins %d %02x" % (c, 0xFE | v))
            level = v
    if fault == "rx_word":
        lines.append("rx %d 0" % (last_end + 100))
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    print(wave([[0x48, 0x6B, 0x10, 0x41, 0x00]]), end="")
