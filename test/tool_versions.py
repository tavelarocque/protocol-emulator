#!/usr/bin/env python3
"""Record the versions of the tools a run used, as JSON.

    python3 test/tool_versions.py OUT.json

Writes Python, cocotb, Icarus Verilog, sigrok-cli (with the libsigrok and
libsigrokdecode it reports), OCaml and the OS. A tool that is not on the
PATH is recorded as null. The scorecard, the standalone CAN reproduction
and the 40 MHz re-judge each save this file beside their outputs.
"""
import datetime
import json
import platform
import re
import subprocess
import sys


def first_line(cmd):
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=30)
    except (OSError, subprocess.TimeoutExpired):
        return None
    text = (p.stdout or p.stderr).strip()
    return text.splitlines()[0] if text else None


def sigrok():
    try:
        out = subprocess.run(["sigrok-cli", "-V"], capture_output=True,
                             text=True, timeout=30).stdout
    except (OSError, subprocess.TimeoutExpired):
        return None
    libs = dict(re.findall(r"^- (libsigrok(?:decode)?) (\S+)", out, re.M))
    return {"sigrok-cli": out.splitlines()[0] if out else None,
            "libsigrok": libs.get("libsigrok"),
            "libsigrokdecode": libs.get("libsigrokdecode")}


def cocotb():
    try:
        from importlib.metadata import version
        return version("cocotb")
    except Exception:
        return None


def main():
    data = {
        "recorded": datetime.datetime.now(datetime.timezone.utc)
                    .isoformat(timespec="seconds"),
        "os": platform.platform(),
        "machine": platform.machine(),
        "python": sys.version.split()[0],
        "cocotb": cocotb(),
        "iverilog": first_line(["iverilog", "-V"]),
        "ocaml": first_line(["ocaml", "-version"]),
        "sigrok": sigrok(),
    }
    text = json.dumps(data, indent=2) + "\n"
    if len(sys.argv) > 1:
        with open(sys.argv[1], "w") as f:
            f.write(text)
    else:
        sys.stdout.write(text)


if __name__ == "__main__":
    main()
