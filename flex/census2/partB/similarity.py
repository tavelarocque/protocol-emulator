# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Round 2, Part B: blind program vs the repository's firmware.

Usage: python3 similarity.py FLEXB_DIR REPO_EXAMPLES_DIR > SIMILARITY.md

For each protocol, the blind hand-in is compared with the repository's
firmware for it (one or two files). Three measures, each also computed for
the blind program against every OTHER protocol's firmware, so a score can be
read against what unrelated programs on the same instruction set share:

  ops     difflib ratio on the mnemonic sequence (jmp kept with its condition)
  full    difflib ratio on whole normalised instructions (mnemonic, operands,
          side-set value; delays dropped; jump targets replaced by L)
  run     longest run of consecutive identical normalised instructions

Plus shared label names and shared 4-word comment phrases, the signs a copy
would leave that the code alone would not.
"""
import difflib, os, re, sys

PAIRS = {
    "tlc5620": ["tlc5620.s"], "dmx512": ["dmx_tx.s"], "caliper": ["caliper.s"],
    "pjon": ["pjdl.s"], "dshot": ["dshot.s"], "cec": ["cec.s"],
    "sbus": ["sbus_tx.s"], "arinc429": ["arinc429_tx.s"], "sent": ["sent_tx.s"],
    "dht": ["dht.s"], "spacewire": ["spacewire_ds.s", "spacewire_chars.s"],
    "jtag": ["jtag.s"], "xy2_100": ["xy2_x.s", "xy2_y.s"],
    "i2c_target": ["i2c_target.s"], "lfast": ["lfast.s"], "ltc": ["ltc.s"],
    "wiegand": ["wiegand_tx.s", "wiegand_rx.s"],
    "i2c_ctrl": ["i2c.s"], "can": ["can_tx.s"], "usb_ls": ["usb.s"],
}


def parse(text):
    labels, instrs, comments = set(), [], []
    for raw in text.splitlines():
        code, _, com = raw.partition(";")
        if com.strip():
            comments.append(com.strip().lower())
        code = code.strip()
        while True:
            m = re.match(r"^([A-Za-z_][\w.]*):\s*(.*)$", code)
            if not m:
                break
            labels.add(m.group(1).lower()); code = m.group(2).strip()
        if not code or code.startswith("."):
            continue
        instrs.append(code)
    return labels, instrs, comments


def norm(ins, labels):
    s = re.sub(r"\[[^\]]*\]", "", ins.lower())          # delays
    s = re.sub(r"\s+", " ", s).strip()
    toks = s.replace(",", " , ").split()
    out = []
    for t in toks:
        out.append("L" if t in labels else t)
    full = " ".join(out).replace(" , ", ", ")
    head = toks[0]
    if head == "jmp" and len(toks) > 2:
        head = "jmp " + toks[1]
    return head, full


def load(path):
    labels, instrs, comments = parse(open(path, encoding="utf-8").read())
    ops, full = zip(*[norm(i, labels) for i in instrs]) if instrs else ((), ())
    words = set()
    for c in comments:
        w = re.findall(r"[a-z0-9]+", c)
        words |= {" ".join(w[i:i + 4]) for i in range(len(w) - 3)}
    return dict(labels=labels, ops=list(ops), full=list(full), phrases=words, n=len(instrs))


def merge(ds):
    return dict(labels=set().union(*[d["labels"] for d in ds]),
                ops=sum([d["ops"] for d in ds], []), full=sum([d["full"] for d in ds], []),
                phrases=set().union(*[d["phrases"] for d in ds]), n=sum(d["n"] for d in ds))


def measures(a, b):
    ops = difflib.SequenceMatcher(None, a["ops"], b["ops"], autojunk=False).ratio()
    sm = difflib.SequenceMatcher(None, a["full"], b["full"], autojunk=False)
    full = sm.ratio()
    run = sm.find_longest_match(0, len(a["full"]), 0, len(b["full"])).size
    return ops, full, run


def main():
    flex, ex = sys.argv[1], sys.argv[2]
    repo = {p: merge([load(os.path.join(ex, f)) for f in fs]) for p, fs in PAIRS.items()}
    blind = {}
    for p in PAIRS:
        f = os.path.join(flex, "kits", p, p + ".s")
        if os.path.exists(f):
            blind[p] = load(f)
    print("| Protocol | Blind n | Repo n | ops | ops, others max | full | full, others max | run | run, others max | shared labels | shared 4-word comment phrases |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    for p, b in blind.items():
        r = repo[p]
        o, f, run = measures(b, r)
        others = [measures(b, repo[q]) for q in PAIRS if q != p]
        lab = sorted(b["labels"] & r["labels"])
        ph = sorted(b["phrases"] & r["phrases"])
        print(f"| {p} | {b['n']} | {r['n']} | {o:.2f} | {max(x[0] for x in others):.2f} | "
              f"{f:.2f} | {max(x[1] for x in others):.2f} | {run} | {max(x[2] for x in others)} | "
              f"{', '.join(lab) or '-'} | {'; '.join(ph) or '-'} |")


if __name__ == "__main__":
    main()
