# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Round 2, Part B: the brief each programmer got, and what the simulator showed it.

Usage: python3 audit_briefs.py TRANSCRIPTS_DIR PROGRAMMER_MD

For every Part B programmer transcript: (1) the brief it was sent, with its
own folder replaced by <KIT>, compared with the brief published in
PROGRAMMER_MD (flex/census2/PROGRAMMER.md, Part A's, between its ``` fences);
(2) whether any
tool result it saw holds the simulator's internal stack trace (a source
file `model/asm.ml` or an OCaml "Raised at" line), the exposure Part A
warned of.
"""
import json, os, re, sys


def main():
    sub = sys.argv[1]
    md = open(sys.argv[2], encoding="utf-8").read()
    ref = md.split("```\n", 1)[1].split("```", 1)[0].rstrip()
    rows = []
    for f in sorted(os.listdir(sub)):
        if not f.endswith(".jsonl"):
            continue
        lines = open(os.path.join(sub, f), encoding="utf-8").read().splitlines()
        d0 = json.loads(lines[0])
        if "message" not in d0:
            continue
        c0 = d0["message"]["content"]
        t = c0 if isinstance(c0, str) else "".join(x.get("text", "") for x in c0 if x.get("type") == "text")
        m = re.search(r"flexB/kits/([a-z0-9_]+)", t)
        if not (t.startswith("You are a programmer") and m):
            continue
        kit = re.search(r"\S*flexB/kits/[a-z0-9_]+", t).group(0)
        brief = t.replace(kit, "<KIT>").rstrip()
        trace = 0
        for l in lines[1:]:
            c = json.loads(l).get("message", {}).get("content")
            if not isinstance(c, list):
                continue
            for x in c:
                if x.get("type") == "tool_result":
                    s = json.dumps(x.get("content"))
                    trace += bool(re.search(r"model/asm\.ml|Raised at", s))
        rows.append((m.group(1), f, brief == ref, trace))
    for n, f, same, trace in rows:
        print(f"{n:11} {f}  brief as published: {same}  tool results with a stack trace: {trace}")
    print(f"{len(rows)} transcripts; all briefs as published in PROGRAMMER.md: {all(r[2] for r in rows)}; "
          f"stack traces seen: {sum(r[3] for r in rows)}")


if __name__ == "__main__":
    main()
