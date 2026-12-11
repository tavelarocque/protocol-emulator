# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Round 3: did any examiner or the reviewer read the repository's firmware?

Usage: python3 audit3.py TRANSCRIPTS_DIR

Round 2's audit (census2/partB/audit_examiners.py), changed for round 3:
it reads every transcript whose brief names EXAMINER3.md or REVIEWER3.md,
and since round 3's examiners worked inside the repository, often with
relative paths, it lists every tool call, whatever its path, that names a
place the brief forbids: examples/, host/, bin/, hw/, src/, model/, fpga/,
or a .s or .hex file. The text a shell command writes into a file (a
heredoc body) is left out. A hit is a call to read by hand, not a verdict:
a task sheet naming the hand-in "<name>.s" is a hit too.
"""
import json, os, re, sys

BAD = re.compile(r"(examples/|host/|(?<![a-z_])bin/|(?<![a-z])hw/|(?<![a-z_])src/"
                 r"|model/|fpga/|\.hex\b|\b\w+\.s\b)")


def brief_of(first):
    c0 = first.get("message", {}).get("content")
    t = c0 if isinstance(c0, str) else " ".join(x.get("text", "") for x in (c0 or []))
    for b in ("EXAMINER3.md", "REVIEWER3.md"):
        if b in t[:3000]:
            return b, t
    return None, t


def main():
    sub = sys.argv[1]
    for f in sorted(os.listdir(sub)):
        if not f.endswith(".jsonl"):
            continue
        lines = open(os.path.join(sub, f), encoding="utf-8").read().splitlines()
        brief, t = brief_of(json.loads(lines[0]))
        if not brief:
            continue
        name = re.search(r"short name[^`]*`([a-z0-9_]+)`", t) or re.search(r"census3/A/([a-z0-9_]+)", t)
        label = "reviewer" if brief == "REVIEWER3.md" else (name.group(1) if name else "?")
        hits, n = [], 0
        for l in lines:
            c = json.loads(l).get("message", {}).get("content")
            if not isinstance(c, list):
                continue
            for x in c:
                if x.get("type") != "tool_use":
                    continue
                n += 1
                inp = x.get("input") or {}
                if x["name"] == "Bash":
                    s = re.split(r"<<-?\s*'?\"?\w+", inp.get("command", ""))[0]
                else:
                    s = " ".join(str(v) for k, v in inp.items()
                                 if k in ("file_path", "path", "pattern", "glob"))
                for m in BAD.finditer(s):
                    hits.append((x["name"], m.group(0), s[:240].replace("\n", " ")))
        print(f"## {label} ({f}): {n} tool calls, {len(hits)} hits")
        for h in hits:
            print("HIT", *h)


if __name__ == "__main__":
    main()
