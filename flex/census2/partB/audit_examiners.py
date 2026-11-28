# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Round 2, Part B: did any examiner read the repository's firmware?

Usage: python3 audit_examiners.py TRANSCRIPTS_DIR

Reads every examiner transcript (its brief names EXAMINER_B.md), and lists
each tool call that touches the repository (names /home/claude/pe,
origin/main or a git command) and also names a place the brief forbids:
examples/, host/, bin/, hw/, src/, model/, fpga/, or a .s or .hex file.
The text a shell command writes into a file (a heredoc body) is left out.
"""
import json, os, re, sys

BAD = re.compile(r"(examples/|host/|(?<![a-z_])bin/|(?<![a-z])hw/|(?<![a-z_])src/"
                 r"|model/|fpga/|\.hex\b|\b\w+\.s\b)")


def main():
    sub = sys.argv[1]
    for f in sorted(os.listdir(sub)):
        if not f.endswith(".jsonl"):
            continue
        lines = open(os.path.join(sub, f), encoding="utf-8").read().splitlines()
        d0 = json.loads(lines[0])
        if "message" not in d0:
            continue
        c0 = d0["message"]["content"]
        t = c0 if isinstance(c0, str) else " ".join(x.get("text", "") for x in c0)
        if "EXAMINER_B.md" not in t[:400]:
            continue
        name = re.search(r"(?:kits|hidden)/([a-z0-9_]+)", "\n".join(lines[:400]))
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
                if "/home/claude/pe" in s or "origin/main" in s or "git " in s:
                    for m in BAD.finditer(s):
                        hits.append((x["name"], m.group(0), s[:240].replace("\n", " ")))
        print(f"## {name.group(1) if name else '?'} ({f}): {n} tool calls, {len(hits)} hits")
        for h in hits:
            print("HIT", *h)


if __name__ == "__main__":
    main()
