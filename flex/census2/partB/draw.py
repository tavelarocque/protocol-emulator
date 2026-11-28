# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Round 2, Part B: the draw, as PREREG2 fixes it.

Usage: python3 draw.py PREREG2.md ROUND RANDOMNESS SIGNATURE > ORDER2.md

The randomness is drand's default mainnet chain at the first round
published at or after 2026-11-28 00:00 UTC (round 6679766: genesis
1595431050, one round every 30 s). The script checks that the SHA-256 of
the signature equals the randomness, as drand's scheme requires, reads the
46 lines of PREREG2's Part B list exactly as written after their numbers,
sorts them by the SHA-256 of "<randomness hex>:<line>", and prints the
order with every hash, the first 20 marked as attempted.
"""
import hashlib, re, sys

GENESIS, PERIOD = 1595431050, 30


def part_b_lines(text):
    sec = text.split("## Part B", 1)[1].split("\n## ", 1)[0]
    lines = [m.group(2) for m in re.finditer(r"^(\d+)\. (.+)$", sec, re.M)]
    nums = [int(m.group(1)) for m in re.finditer(r"^(\d+)\. ", sec, re.M)]
    assert nums == list(range(1, 47)), nums
    return lines


def main():
    path, rnd, rand, sig = sys.argv[1], int(sys.argv[2]), sys.argv[3].lower(), sys.argv[4].lower()
    if hashlib.sha256(bytes.fromhex(sig)).hexdigest() != rand:
        sys.exit("SHA-256 of the signature is not the randomness")
    lines = part_b_lines(open(path, encoding="utf-8").read())
    keyed = sorted((hashlib.sha256(f"{rand}:{l}".encode()).hexdigest(), i + 1, l)
                   for i, l in enumerate(lines))
    print("# Round 2, Part B: the order\n")
    print(f"drand default mainnet chain, round {rnd} (published at Unix time "
          f"{GENESIS + (rnd - 1) * PERIOD}).\n")
    print(f"Randomness: `{rand}`\n")
    print(f"Signature: `{sig}`\n")
    print("SHA-256 of the signature equals the randomness: checked.\n")
    print("Each line of PREREG2's Part B list, exactly as written after its number, "
          "was hashed as `<randomness>:<line>`; the lines are sorted by that hash. "
          "The first 20 are attempted, in this order.\n")
    print("| Order | List no. | Line | SHA-256 prefix | Attempted |")
    print("|---|---|---|---|---|")
    for k, (h, n, l) in enumerate(keyed, 1):
        print(f"| {k} | {n} | {l} | `{h[:16]}` | {'yes' if k <= 20 else 'no'} |")


if __name__ == "__main__":
    main()
