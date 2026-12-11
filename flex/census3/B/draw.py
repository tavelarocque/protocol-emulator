# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Round 3, Part B: the draw, as PREREG3 fixes it.

Usage:
  python3 draw.py round                                   # the round to use
  python3 draw.py PREREG3.md ROUND RANDOMNESS SIGNATURE > ORDER3.md

Written and committed before the round below was published.

The randomness is drand's default mainnet chain at the first round
published at or after 2026-12-14 00:00 UTC (genesis 1595431050, one round
every 30 s; round r is published at genesis + (r - 1) * 30). The script
refuses any other round, checks that the SHA-256 of the signature equals
the randomness, as drand's scheme requires, reads the 20 lines of
PREREG3's Part B list exactly as written after their numbers, sorts them
by the SHA-256 of "<randomness hex>:<line>", and prints the order with
every hash, the first 10 marked as attempted.
"""
import hashlib, re, sys

GENESIS, PERIOD = 1595431050, 30
CUTOFF = 1797206400  # 2026-12-14 00:00:00 UTC
N_LINES, N_DRAWN = 20, 10


def first_round():
    # Smallest r with GENESIS + (r - 1) * PERIOD >= CUTOFF.
    return -(-(CUTOFF - GENESIS) // PERIOD) + 1


def part_b_lines(text):
    sec = text.split("## Part B", 1)[1].split("\n## ", 1)[0]
    found = re.findall(r"^(\d+)\. (.+)$", sec, re.M)
    assert [int(n) for n, _ in found] == list(range(1, N_LINES + 1)), found
    return [l for _, l in found]


def main():
    if sys.argv[1:] == ["round"]:
        r = first_round()
        print(f"round {r}, published at Unix time {GENESIS + (r - 1) * PERIOD}")
        return
    path, rnd, rand, sig = sys.argv[1], int(sys.argv[2]), sys.argv[3].lower(), sys.argv[4].lower()
    if rnd != first_round():
        sys.exit(f"round {rnd} is not the first at or after the cutoff ({first_round()})")
    if hashlib.sha256(bytes.fromhex(sig)).hexdigest() != rand:
        sys.exit("SHA-256 of the signature is not the randomness")
    lines = part_b_lines(open(path, encoding="utf-8").read())
    keyed = sorted((hashlib.sha256(f"{rand}:{l}".encode()).hexdigest(), i + 1, l)
                   for i, l in enumerate(lines))
    print("# Round 3, Part B: the order\n")
    print(f"drand default mainnet chain, round {rnd} (published at Unix time "
          f"{GENESIS + (rnd - 1) * PERIOD}, the first at or after "
          f"2026-12-14 00:00 UTC).\n")
    print(f"Randomness: `{rand}`\n")
    print(f"Signature: `{sig}`\n")
    print("SHA-256 of the signature equals the randomness: checked.\n")
    print("Each line of PREREG3's Part B list, exactly as written after its number, "
          "was hashed as `<randomness>:<line>`; the lines are sorted by that hash. "
          f"The first {N_DRAWN} are attempted, in this order.\n")
    print("| Order | List no. | Line | SHA-256 prefix | Attempted |")
    print("|---|---|---|---|---|")
    for k, (h, n, l) in enumerate(keyed, 1):
        print(f"| {k} | {n} | {l} | `{h[:16]}` | {'yes' if k <= N_DRAWN else 'no'} |")


if __name__ == "__main__":
    main()
