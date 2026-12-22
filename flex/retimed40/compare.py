"""Extra trace check only. The acceptance runs use the binaries directly."""
import hashlib
import os
from pathlib import Path
import subprocess
import sys

name = Path(sys.argv[0]).parent.name
folder = Path(os.environ["TRACE_DIR"])
# The launcher sets PINNED before the harness copies it into the kit.
pinned = Path(os.environ["WORK"]) / "bin" / PINNED
old, new = [subprocess.run([binary, *sys.argv[1:]], capture_output=True, check=True)
            for binary in (pinned, os.environ["CURRENT_SIM"])]
if old.stdout != new.stdout:
    raise SystemExit(f"{name} simulator output differs")
with (folder / (name + ".sha256")).open("a") as log:
    print(hashlib.sha256(old.stdout).hexdigest(), file=log)
sys.stdout.buffer.write(old.stdout)
sys.stderr.buffer.write(old.stderr)
