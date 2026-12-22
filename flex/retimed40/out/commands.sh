#!/bin/sh
# Run from the checkout root. Set WORK and select the Python environment first.
set -eu
eval "$(opam env)"
dune build --root . -j 4
PYTHONDONTWRITEBYTECODE=1 "${PYTHON:-python3}" flex/retimed40/replay.py --jobs 4 "$@"
