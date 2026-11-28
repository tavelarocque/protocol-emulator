#!/usr/bin/env python3
"""Measures which ideal frames sigrok's lfast + sipi decoders read back, for
every command and every tag, with and without +-1 cycle jitter. Not part of
the judge; it backs the one exclusion in accept.decodable (README.md).

Usage: decoder_limits.py [frames per command and tag]   (default 3)"""
import random
import sys

sys.dont_write_bytecode = True
import accept      # noqa: E402
import ideal_wave  # noqa: E402


def capture(frames, fault):
    text = ideal_wave.pins_text(ideal_wave.frames_of(accept.tx_words(frames)), 10 ** 7, fault)
    return accept.p0_changes(text)


def main(argv):
    per = int(argv[0]) if argv else 3
    rng = random.Random(5)
    lost = {}
    for fault in ("none", "jitter1"):
        for command in sorted(accept.COMMANDS):
            for tag in range(8):
                frames = []
                for _ in range(per):
                    f = accept.random_frame(rng, command)
                    frames.append(f[:1] + (tag,) + f[2:])
                ch = capture(frames, fault)
                cycles = ch[-1][0] + 3000
                bad = accept.check_decoder(frames, ch, cycles)
                if bad:
                    lost.setdefault((command, tag), []).append(fault)
    for (command, tag), faults in sorted(lost.items()):
        print("lost: command 0x%02x tag %d (%s)" % (command, tag, ", ".join(faults)))
    print("every other command and tag decoded, %d frames each, ideal and jittered" % per)
    expected = {(c, 0) for c in (0x00, 0x01)}
    ok = set(lost) == expected
    print("DECODER LIMITS AS accept.decodable SAYS" if ok else "DECODER LIMITS DIFFER FROM accept.decodable")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
