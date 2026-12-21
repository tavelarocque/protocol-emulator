#!/bin/sh
# Reproduce the OpenCores CAN byte_cnt defect with no chip in the loop.
# Runs the vendored controller unmodified, then with the one-line patch,
# for an abort inside each data byte 0..7 of the damaged frame.
# Needs Icarus Verilog (iverilog, vvp). Writes VCDs and logs to repro/out/,
# with the tool versions in out/versions.json. Exits non-zero if any run
# prints FAIL or TIMEOUT, or if any result differs from the expected one.
set -e
here=$(cd "$(dirname "$0")" && pwd)
core="$here/.."
out="$here/out"
mkdir -p "$out"
python3 "$here/../../../tool_versions.py" "$out/versions.json"
others=$(ls "$core"/can_*.v | grep -v '/can_bsp.v$')
for v in original patched; do
  if [ $v = original ]; then bsp="$core/can_bsp.v"; def=; else bsp="$here/can_bsp_patched.v"; def=-DPATCHED; fi
  iverilog -g2005 -I "$core" $def -DVCD="\"$out/$v.vcd\"" -o "$out/$v.vvp" \
    "$here/tb_repro.v" $others "$bsp"
done
for v in original patched; do
  vvp -n "$out/$v.vvp" +abort=1 | grep -v -e '^VCD info' -e 'finish called' | tee "$out/$v.log"
  echo
done
echo "Sweep: damaged frame aborted inside data byte K, then the clean frame A1 B2 C3"
for v in original patched; do
  for k in 0 1 2 3 4 5 6 7; do
    printf '%-9s ' $v
    vvp -n "$out/$v.vvp" +abort=$k +novcd | grep -e '^RESULT' -e FAIL -e TIMEOUT
  done
done | tee "$out/sweep.log"
echo
echo "Transmitter falls silent at the start of the CRC sequence of a 4-byte frame"
for v in original patched; do
  echo "--- $v"
  vvp -n "$out/$v.vvp" +crc +novcd | grep -v 'finish called'
done | tee "$out/crc.log"
echo
echo "The patches proposed on the OpenCores tracker, each on a temporary copy:"
tmp=$(mktemp -d)
sed '1023s/.*/  else if ((sample_point \& go_rx_crc_lim) || rx_dlc)/' "$core/can_bsp.v" > "$tmp/issue18.v"
sed '1023s/.*/  else if (go_rx_data)/' "$core/can_bsp.v" > "$tmp/issue29.v"
for v in issue18 issue29; do
  iverilog -g2005 -I "$core" -DPATCHED -DVCD="\"$tmp/$v.vcd\"" -o "$tmp/$v.vvp" \
    "$here/tb_repro.v" $others "$tmp/$v.v"
  for k in 0 1 2 3 4 5 6 7; do
    printf '%-9s ' $v
    vvp -n "$tmp/$v.vvp" +abort=$k +novcd | grep -e '^RESULT' -e FAIL -e TIMEOUT
  done
  printf '%-9s ' $v
  vvp -n "$tmp/$v.vvp" +crc +novcd | grep -e '^RESULT' -e FAIL -e TIMEOUT
done | tee "$out/upstream.log"
rm -r "$tmp"
if command -v sigrok-cli >/dev/null; then
  echo
  echo "sigrok's CAN decoder on the bus of the abort=1 run:"
  python3 "$here/decode.py" "$out/original.vcd" | tee "$out/sigrok.log"
fi

# Expected results, checked from the saved logs.
bad=0
check() { # check LABEL EXPECTED ACTUAL
  if [ "$2" != "$3" ]; then echo "CHECK FAILED: $1: expected $2, got $3"; bad=1; fi
}
logs="$out/original.log $out/patched.log $out/sweep.log $out/crc.log $out/upstream.log"
check "lines with FAIL or TIMEOUT" 0 "$(cat $logs | grep -c -e FAIL -e TIMEOUT)"
check "original, abort=0 stored correctly" 1 "$(grep -c '^original  RESULT abort=0: stored A1 B2 C3, matches the wire' "$out/sweep.log")"
check "original, aborts 1 to 7 stored wrong" 7 "$(grep '^original  RESULT abort=[1-7]:' "$out/sweep.log" | grep -c 'wire carried A1 B2 C3')"
check "patched, all 8 stored correctly" 8 "$(grep '^patched   RESULT abort=[0-7]:' "$out/sweep.log" | grep -c 'matches the wire')"
check "original, CRC case stored wrong" 1 "$(grep -c '^RESULT crc: stored 11 22 33, wire carried A1 B2 C3' "$out/crc.log")"
check "patched, CRC case stored correctly" 1 "$(grep -c '^RESULT crc: stored A1 B2 C3, matches the wire' "$out/crc.log")"
check "upstream patches, all 18 stored correctly" 18 "$(grep -c 'RESULT .*matches the wire' "$out/upstream.log")"
check "clean frame raised only the receive interrupt (IR=01)" 4 "$(cat "$out/original.log" "$out/patched.log" "$out/crc.log" | grep -c 'after frame 2: IR=01 ')"
check "upstream patch results" 18 "$(grep -c 'RESULT' "$out/upstream.log")"
if [ $bad -ne 0 ]; then exit 1; fi
echo
echo "All expected results seen."
