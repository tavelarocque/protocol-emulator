# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Round 2, Part B: what each programmer touched.

Usage: python3 audit_paths.py SUBAGENTS_DIR FLEXB_DIR

Reads every programmer transcript (first message starts "You are a
programmer"), and for every tool call lists each absolute path it names
that is not inside that programmer's own kit folder. System paths a shell
needs to run (/usr, /bin, /dev/null, /proc/self) are listed separately so
nothing is silently dropped. Prints one block per protocol.
"""
import json, os, re, sys

SYSTEM = ("/usr/", "/bin/", "/dev/null", "/proc/self", "/lib", "/etc/")


def main():
    sub, flex = sys.argv[1], sys.argv[2]
    for f in sorted(os.listdir(sub)):
        if not f.endswith(".jsonl"):
            continue
        lines = open(os.path.join(sub, f), encoding="utf-8").read().splitlines()
        d0 = json.loads(lines[0])
        if "message" not in d0:
            continue
        first = d0["message"]["content"]
        first = first if isinstance(first, str) else " ".join(x.get("text", "") for x in first)
        if not first.startswith("You are a programmer"):
            continue
        m = re.search(r"flexB/kits/([a-z0-9_]+)", first)
        if not m:
            continue  # a Part A programmer
        name = m.group(1); kit = os.path.join(flex, "kits", name)
        calls, outside, system = 0, [], set()
        for l in lines:
            d = json.loads(l)
            c = d.get("message", {}).get("content")
            if not isinstance(c, list):
                continue
            for x in c:
                if x.get("type") != "tool_use":
                    continue
                calls += 1
                inp = x.get("input") or {}
                if x.get("name") == "Bash":
                    cmd = inp.get("command", "")
                    # drop heredoc bodies and quoted file contents written by cat > f <<EOF
                    cmd = re.split(r"<<-?\s*'?\"?\w+", cmd)[0]
                    paths = re.findall(r"(?:^|[\s=\"'(<>|;])(~[^\s\"';)]*|/[^\s\"';)|]+)", cmd)
                    flags = [w for w in ("..", "find ", "locate ", "grep -r", "ls /", "cd ~", "$HOME") if w in cmd]
                else:
                    paths = [v for k, v in inp.items() if k in ("file_path", "path", "notebook_path") and isinstance(v, str)]
                    flags = []
                for q in paths:
                    if q.startswith(kit) or q in ("/", "/n"):
                        continue
                    if q.startswith(SYSTEM):
                        system.add(q); continue
                    outside.append((x.get("name"), q, json.dumps(inp)[:200]))
                for w in flags:
                    outside.append((x.get("name"), "FLAG " + w, json.dumps(inp)[:300]))
        print(f"## {name} ({f}): {calls} tool calls")
        print(f"system paths: {', '.join(sorted(system)) or '-'}")
        for t, p, s in outside:
            print(f"OUTSIDE {t} {p} :: {s}")
        print()


if __name__ == "__main__":
    main()
