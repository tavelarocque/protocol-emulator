#!/usr/bin/env bash
# Builds the IRMP library that sigrok's ir_irmp decoder loads, into this
# folder, on macOS, from the source test/extra_decoders.sh fetched
# (libsigrokdecode at 71f451443029322d57376214c330b518efd84f88, its irmp/
# folder), the way that script builds libirmp.so on Linux: one C file,
# against glib and the Python that sigrok-cli's libsigrokdecode runs its
# decoders in. Nothing in the source is changed. On Linux, extra_decoders.sh
# already puts libirmp.so in test/extra_decoders/, where accept.py looks
# next.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../../../.." && pwd)"
SRC="$REPO/test/extra_decoders.src/libsigrokdecode/irmp"
lib=$(otool -L "$(brew --prefix libsigrokdecode)/lib/libsigrokdecode.dylib" \
      | grep -o '/[^ ]*Python.framework/Versions/[0-9.]*' | head -n 1)
ver=${lib##*/}
cc -shared -fPIC -O2 -undefined dynamic_lookup -o "$HERE/libirmp.dylib" \
   "$SRC/irmp-main-sharedlib.c" -I"$lib/include/python$ver" \
   $(pkg-config --cflags --libs glib-2.0)
echo "libirmp.dylib built for Python $ver"
