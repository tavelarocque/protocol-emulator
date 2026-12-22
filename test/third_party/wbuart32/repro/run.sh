#!/bin/sh
# Standalone test of the vendored ZipCPU rxuart.v, and of the author's
# wbuart.v around it, all unmodified. No chip, firmware or injector. Needs
# Icarus Verilog (iverilog, vvp) and python3. Writes logs to repro/out/ with
# the tool versions in out/versions.json. Takes a few seconds. Exits
# non-zero if any result differs from the expected one.
set -e
here=$(cd "$(dirname "$0")" && pwd)
core="$here/.."
out="$here/out"
build="$out/build"
mkdir -p "$out" "$build"
python3 "$here/../../../tool_versions.py" "$out/versions.json"

iverilog -g2012 -o "$build/rx.vvp" "$here/tb_rxuart.v" "$core/rxuart.v"
wrapper="$core/wbuart.v $core/ufifo.v $core/txuart.v $core/rxuart.v"
iverilog -g2012 -o "$build/wb_e2.vvp" "$here/tb_wbuart.v" $wrapper
iverilog -g2012 -DE1 -o "$build/wb_e1.vvp" "$here/tb_wbuart.v" $wrapper

: > "$out/rxuart.log"
for c in e2_clean e2_parity e2_stop1 e2_stop2 n1_clean n1_stop e1_clean e1_parity; do
  vvp -n "$build/rx.vvp" +case=$c | grep -v 'finish called' >> "$out/rxuart.log"
done
: > "$out/wbuart.log"
for p in 1 7; do
  for c in clean parity stop1 stop2; do
    vvp -n "$build/wb_e2.vvp" +case=$c +poll=$p | grep -v 'finish called' >> "$out/wbuart.log"
  done
  for c in clean parity stop1; do
    vvp -n "$build/wb_e1.vvp" +case=$c +poll=$p | grep -v 'finish called' >> "$out/wbuart.log"
  done
done
rm -r "$build"

bad=0
# section LOG HEADER: the lines of one case, from its CASE line to its END line
section() { awk -v h="$2" '$0 == h {on = 1} on {print} on && /^END/ {exit}' "$1"; }
has() { # has LABEL LOG HEADER LINE
  if ! section "$2" "$3" | grep -qxF "$4"; then echo "CHECK FAILED: $1: no line '$4'"; bad=1; fi
}
count() { # count LABEL LOG HEADER PATTERN EXPECTED
  n=$(section "$2" "$3" | grep -c "$4" || true)
  if [ "$n" != "$5" ]; then echo "CHECK FAILED: $1: $n lines match '$4', expected $5"; bad=1; fi
}
r="$out/rxuart.log"; w="$out/wbuart.log"
E2="setup=4d000064"; N1="setup=40000064"; E1="setup=45000064"

# rxuart alone. Three characters 3A C5 5A back to back; C5 is the faulted one.
for c in e2_clean n1_clean e1_clean; do
  s=$E2; case $c in n1*) s=$N1;; e1*) s=$E1;; esac
  count "$c: three bytes, no flags" "$r" "CASE $c $s" "^WR .*perr=0 ferr=0 break=0" 3
  count "$c: no flag raised" "$r" "CASE $c $s" "^FLAG" 0
done
h="CASE e2_parity $E2"
has "8E2 bad parity: flag high with o_wr" "$r" "$h" "WR t=2355 data=c5 perr=1 ferr=0 break=0 since_last_edge=455"
count "8E2 bad parity: all three bytes" "$r" "$h" "^WR" 3
h="CASE e2_stop2 $E2"
has "8E2 second stop low: flag high with o_wr" "$r" "$h" "WR t=2355 data=c5 perr=0 ferr=1 break=0 since_last_edge=55"
count "8E2 second stop low: next byte lost" "$r" "$h" "^WR" 2
h="CASE e2_stop1 $E2"
has "8E2 first stop low: flag pulse without o_wr" "$r" "$h" "FLAG frame t=2255 wr=0"
has "8E2 first stop low: byte delivered 16 bit times after the last edge, no flag" "$r" "$h" \
  "WR t=5007 data=c5 perr=0 ferr=0 break=0 since_last_edge=1607"
count "8E2 first stop low: next byte lost" "$r" "$h" "^WR" 2
h="CASE n1_stop $N1"
has "8N1 stop low: flag pulse without o_wr" "$r" "$h" "FLAG frame t=1955 wr=0"
has "8N1 stop low: byte delivered 16 bit times after the last edge, no flag" "$r" "$h" \
  "WR t=4507 data=c5 perr=0 ferr=0 break=0 since_last_edge=1607"
count "8N1 stop low: next byte lost" "$r" "$h" "^WR" 2
h="CASE e1_parity $E1"
has "8E1 bad parity: flag raised" "$r" "$h" "FLAG parity t=2055 wr=0"
has "8E1 bad parity: o_wr with the flag low" "$r" "$h" "WR t=2156 data=c5 perr=0 ferr=0 break=0 since_last_edge=356"
has "8E1 bad parity: flag clears in the o_wr clock" "$r" "$h" "CLEAR parity t=2156 wr=1"
count "8E1 bad parity: all three bytes" "$r" "$h" "^WR" 3
if grep -q "FLAG break" "$r"; then echo "CHECK FAILED: a break was flagged"; bad=1; fi

# wbuart.v: what a reader of RXDATA sees, reading every clock and every 7.
for p in 1 7; do
  h="CASE clean $E2 poll=$p"
  count "wbuart 8E2 clean, poll $p" "$w" "$h" "^BYTE .* P=0 F=0 B=0" 3
  h="CASE parity $E2 poll=$p"
  count "wbuart 8E2 bad parity, poll $p: P kept" "$w" "$h" "^BYTE .*data=c5 P=1 F=0" 1
  h="CASE stop2 $E2 poll=$p"
  count "wbuart 8E2 second stop low, poll $p: byte read without F" "$w" "$h" "^BYTE .*data=c5 P=0 F=0" 1
  h="CASE stop1 $E2 poll=$p"
  count "wbuart 8E2 first stop low, poll $p: byte read without F" "$w" "$h" "^BYTE .*data=c5 P=0 F=0" 1
  h="CASE parity $E1 poll=$p"
  count "wbuart 8E1 bad parity, poll $p: byte read without P" "$w" "$h" "^BYTE .*data=c5 P=0 F=0" 1
  has "wbuart 8E1 bad parity, poll $p: no read shows P" "$w" "$h" "END reads with P set: 0, with F set: 0"
done
# F is the live one-clock flag: only a read in that clock sees it.
has "wbuart 8E2 second stop low, every clock: one read shows F" "$w" "CASE stop2 $E2 poll=1" "END reads with P set: 0, with F set: 1"
has "wbuart 8E2 second stop low, every 7 clocks: no read shows F" "$w" "CASE stop2 $E2 poll=7" "END reads with P set: 0, with F set: 0"
has "wbuart 8E2 first stop low, every clock: one read shows F" "$w" "CASE stop1 $E2 poll=1" "END reads with P set: 0, with F set: 1"
has "wbuart 8E2 first stop low, every 7 clocks: no read shows F" "$w" "CASE stop1 $E2 poll=7" "END reads with P set: 0, with F set: 0"
has "wbuart 8E1 stop low, every clock: one read shows F" "$w" "CASE stop1 $E1 poll=1" "END reads with P set: 0, with F set: 1"
has "wbuart 8E1 stop low, every 7 clocks: no read shows F" "$w" "CASE stop1 $E1 poll=7" "END reads with P set: 0, with F set: 0"

# The scorecard records (scorecard/results2/wbuart/): the caught cells with
# no error flag in any o_wr clock are the first-stop cells and the start
# cells whose only failure was a first stop bit.
cells=$(python3 -I -c '
import json, sys, pathlib
root = pathlib.Path(sys.argv[1])
print(" ".join(p.stem for p in sorted(root.glob("[fh]*-*.json"))
               if not any(v >> 8 & 7 for _, v in json.loads(p.read_text())["armed"]["events"])))' \
  "$here/../../../../scorecard/results2/wbuart")
expected="flip-000 flip-010 flip-024 flip-046 flip-048 flip-058 flip-070 flip-072 flip-082 flip-084 flip-094 hold-000 hold-010 hold-024 hold-046 hold-048 hold-058 hold-070 hold-072 hold-084 hold-094"
if [ "$cells" != "$expected" ]; then echo "CHECK FAILED: scorecard cells without a flag at o_wr: $cells"; bad=1; fi

if [ $bad -ne 0 ]; then exit 1; fi
echo "All expected results seen."
