#!/usr/bin/env python3
"""An ideal SMPTE LTC sender (25 fps, biphase mark code) as a stand-in for
pe_sim: NOT chip firmware. It takes pe_sim's command line
(run FILE -tx WORDS -cycles N ...), reads the TX words back into frames by
the task sheet's rules, in its own code (it does not use accept.py), and
prints the "pins CYCLE XX" lines an ideal program would make, or a broken
one, chosen with --fault NAME.

Usage: ideal_wave.py --fault NAME run FILE -tx WORDS -cycles N [...]"""
import sys

BIT, HALF, FPS = 500, 250, 25


def nib(w, k):
    return (w >> (4 * k)) & 15


def frames_from_words(words):
    """[(digits of bits 0-63 in send order as 16 nibbles)] per frame: time
    nibbles from the words' BCD, user groups between them."""
    assert len(words) % 4 == 0, "words come four to a frame"
    out = []
    for i in range(0, len(words), 4):
        t_lo, u_lo, t_hi, u_hi = words[i:i + 4]
        time_nibbles = [nib(t_lo, k) for k in range(4)] + [nib(t_hi, k) for k in range(4)]
        user = [nib(u_lo, k) for k in range(4)] + [nib(u_hi, k) for k in range(4)]
        out.append((time_nibbles, user))
    return out


def bits_of(time_nibbles, user, fault):
    bits = []
    for t, u in zip(time_nibbles, user):
        for n in (t, u):
            if fault == "msb_first":
                bits += [(n >> k) & 1 for k in (3, 2, 1, 0)]
            else:
                bits += [(n >> k) & 1 for k in range(4)]
    sync = [0, 0] + [1] * 12 + [0, 1]
    if fault == "bad_sync":
        sync[7] = 0
    bits += sync
    # polarity correction: bit 59 makes the 1s even (bit 59 is 0 from the hours tens nibble).
    if fault != "no_polarity":
        bits[59] = sum(bits) % 2
    return bits


def main(argv):
    fault = argv[argv.index("--fault") + 1]
    tx = argv[argv.index("-tx") + 1]
    cycles = int(argv[argv.index("-cycles") + 1])
    with open(tx) as f:
        words = [int(l, 0) for l in f.read().split()]
    frames = frames_from_words(words)
    if fault == "swap_words":  # user groups where the time belongs
        frames = [(u, t) for t, u in frames]
    if fault == "seconds_for_frames":
        frames = [(t[2:4] + t[0:2] + t[4:], u) for t, u in frames]
    allbits = []
    for k, (t, u) in enumerate(frames):
        if fault == "wrong_bit" and k == len(frames) - 1:
            u = list(u)
            u[5] ^= 2
        b = bits_of(t, u, fault)
        allbits += b
        if fault == "gap" and k == 0:
            allbits.append(0)  # one bit too many between frames
    t0 = {"early_start": 1500, "late_start": 20500}.get(fault, 5000)
    bit = BIT + (1 if fault == "drift" else 0)
    level, edges = 1, []
    if fault in ("start_low", "two_setup"):
        edges.append(1)
    if fault == "two_setup":
        edges += [50]
    if fault == "glitch_before":
        edges += [2500, 2510]
    for k, b in enumerate(allbits):
        edges.append(t0 + k * bit)
        if b:
            edges.append(t0 + k * bit + HALF)
    if fault != "no_close":
        edges.append(t0 + len(allbits) * bit)
    if fault == "jitter2":  # every transition up to 2 cycles off, both ways: must pass
        edges = edges[:1] + [e + (2, -2, 1, 0, -1)[i % 5] for i, e in enumerate(edges[1:])]
    if fault == "late_mid":
        mids = [i for i in range(1, len(edges) - 1) if (edges[i] - t0) % bit == HALF]
        edges[mids[len(mids) // 2]] += 3
    if fault == "stray_after":
        edges += [edges[-1] + 3000, edges[-1] + 3250]
    print("pins 0 ff")
    for e in edges:
        if e < cycles:
            level ^= 1
            print("pins %d %02x" % (e, 0xFE | level))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
