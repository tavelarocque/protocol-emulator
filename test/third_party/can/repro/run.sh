#!/bin/sh
# Reproduce the OpenCores CAN byte_cnt defect with no chip in the loop.
# Runs the vendored controller unmodified, then with the one-line patch,
# for an abort inside each data byte 0..7 of the damaged frame.
# Needs Icarus Verilog (iverilog, vvp). Writes VCDs and logs to repro/out/.
set -e
here=$(cd "$(dirname "$0")" && pwd)
core="$here/.."
out="$here/out"
mkdir -p "$out"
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
