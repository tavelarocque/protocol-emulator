#!/bin/sh
# Standalone bit-timing test of the vendored FPGA-CAN core, with round 1's
# OpenCores controller as a reference receiver. No chip, firmware or
# injector. Needs Icarus Verilog (iverilog, vvp) and python3. Writes logs to
# repro/out/ with the tool versions in out/versions.json. Takes a few
# minutes with up to 8 simulations at once. Exits non-zero if any result
# differs from the expected one.
set -e
here=$(cd "$(dirname "$0")" && pwd)
core="$here/.."
ref="$here/../../can"
out="$here/out"
build="$out/build"
mkdir -p "$out" "$build"
python3 "$here/../../../tool_versions.py" "$out/versions.json"

# FPGA-CAN at the scorecard's settings (29, 4, 6) and at the proportions of
# its README's table (27, 4, 8). Both are 40 clocks a bit.
iverilog -g2012 -o "$build/fpgacan.vvp" "$here/tb_timing.v" "$core"/can_*.v
iverilog -g2012 -DPTS=27 -DPBS1=4 -DPBS2=8 -o "$build/fpgacan_readme.vvp" "$here/tb_timing.v" "$core"/can_*.v
# The OpenCores controller, SJW 4 tq and 1 tq (round 1 used 1).
others=$(ls "$ref"/can_*.v)
iverilog -g2005 -I "$ref" -o "$build/ref4.vvp" "$here/tb_reference.v" $others 2>/dev/null
iverilog -g2005 -I "$ref" -DSJW=1 -o "$build/ref1.vvp" "$here/tb_reference.v" $others 2>/dev/null

vvp -n "$build/fpgacan.vvp" +trace +pos=35 +d=24 | grep -v 'finish called' > "$out/trace_hold35.log"
vvp -n "$build/fpgacan.vvp" +trace +frame=1 +ppm=-16000 | grep -v 'finish called' > "$out/trace_offset.log"

edges="0 4 7 12 20 26 29 35 37 43 47 52 55 59"
{
  echo "fpgacan.vvp +sweep fpgacan.log"
  echo "fpgacan_readme.vvp +sweep fpgacan_readme.log"
  echo "ref4.vvp +hold ref4.log"
  for j in 0 1; do echo "ref4.vvp +tol=$j ref4_tol$j.log"; echo "ref1.vvp +tol=$j ref1_tol$j.log"; done
  for p in $edges; do echo "ref4.vvp +late=$p ref4_late$p.log"; done
} | OUT="$out" xargs -P 8 -n 3 sh -c 'vvp -n "$0/$1" "$2" | grep -v "finish called" > "$OUT/$3"' "$build"
cat "$out"/ref4.log "$out"/ref4_tol*.log "$out"/ref1_tol*.log "$out"/ref4_late*.log > "$out/reference.log"
rm -f "$out"/ref4_tol*.log "$out"/ref1_tol*.log "$out"/ref4_late*.log "$out"/ref4.log
rm -r "$build"
grep RESULT "$out/fpgacan.log" "$out/fpgacan_readme.log" "$out/reference.log" | sed "s|$out/||"

# The 14 holds the scorecard records as caught, from scorecard/results2/.
caught=$(python3 -I -c '
import json, sys, pathlib
root = pathlib.Path(sys.argv[1])
print(" ".join(str(int(p.stem[5:])) for p in sorted(root.glob("hold-*.json"))
               if json.loads(p.read_text())["outcome"] == "caught"))' "$here/../../../../scorecard/results2/fpgacan")

bad=0
check() { # check LABEL EXPECTED ACTUAL
  if [ "$2" != "$3" ]; then echo "CHECK FAILED: $1: expected '$2', got '$3'"; bad=1; fi
}
f="$out/fpgacan.log"; r="$out/fpgacan_readme.log"; ref="$out/reference.log"
check "scorecard caught holds are the falling edges" "$edges" "$caught"
check "falling edges in the frame" "$edges" "$(grep '^LATE_FALL' "$f" | awk '{printf "%s%s", sep, $3; sep=" "}' | tr -d :)"
check "clean frames" 2 "$(grep -c 'clean: PASS' "$f")"
check "late falling edge" "14 edges before the ACK slot, smallest losing delay 10 clocks (25% of a bit), largest 10" \
  "$(grep 'RESULT late falling edge' "$f" | sed 's/.*edge: //')"
check "late rising edge" "smallest losing delay 31 clocks" "$(grep 'RESULT late rising' "$f" | sed 's/.*edge: //')"
check "early falling edge" "smallest losing advance 10 clocks" "$(grep 'RESULT early falling' "$f" | sed 's/.*edge: //')"
check "long-gap frame clock offset" "up to 1.55%, first loss at 1.60%" "$(grep 'RESULT frame 1 clock' "$f" | sed 's/.*for |df| //')"
check "scorecard frame clock offset" "up to 2.00%, first loss at 2.05%" "$(grep 'RESULT frame 0 clock' "$f" | sed 's/.*for |df| //')"
check "one edge moved up to 6 clocks, no offset" "0 0 0 0 0 0" "$(grep 'RESULT offset 0.00%' "$f" | awk '{printf "%s%s", sep, $(NF-4); sep=" "}')"
check "0.5% offset, one edge moved 5 clocks" "4 of 216" "$(grep 'RESULT offset 0.50% .* 5 clocks' "$f" | sed 's/.*: //; s/ frames lost//')"
check "README proportions, clean" 2 "$(grep -c 'clean: PASS' "$r")"
check "README proportions, late falling edge" "smallest losing delay 12 clocks" "$(grep 'RESULT late falling edge' "$r" | sed 's/.*before the ACK slot, //; s/ (.*//')"
check "README proportions, long-gap frame clock offset" "up to 2.00%, first loss at 2.05%" "$(grep 'RESULT frame 1 clock' "$r" | sed 's/.*for |df| //')"
check "reference, clean frames" 2 "$(grep -c 'clean: PASS' "$ref")"
check "reference, 24-clock holds" "13 of 14 positions pass" "$(grep 'RESULT falling edge late by 24' "$ref" | sed 's/.*clocks: //')"
check "reference, 24-clock hold lost" "HOLD24 pos 0: lost" "$(grep '^HOLD24' "$ref")"
check "reference, SOF late" "11" "$(grep 'falling edge at 0 late' "$ref" | sed 's/.*at //; s/ clocks//')"
check "reference, other edges late" "29 29 29 29 29 29 29 29 29 29 29 29 29" \
  "$(grep 'falling edge at [1-9][0-9]* late' "$ref" | sed 's/.*at //; s/ clocks//' | tr '\n' ' ' | sed 's/ $//')"
check "reference SJW 4, long-gap frame clock offset" "up to 2.50%, first loss at 2.55%" "$(grep 'SJW 4 tq, frame 1 clock' "$ref" | sed 's/.*for |df| //')"
check "reference SJW 4, scorecard frame clock offset" "up to 3.15%, first loss at 3.20%" "$(grep 'SJW 4 tq, frame 0 clock' "$ref" | sed 's/.*for |df| //')"
check "reference SJW 1, long-gap frame clock offset" "up to 0.75%, first loss at 0.80%" "$(grep 'SJW 1 tq, frame 1 clock' "$ref" | sed 's/.*for |df| //')"
check "reference SJW 1, scorecard frame clock offset" "up to 0.65%, first loss at 0.70%" "$(grep 'SJW 1 tq, frame 0 clock' "$ref" | sed 's/.*for |df| //')"
check "trace, hold 35" "1" "$(grep -c 'TRACE ppm=0 pos=35 d=24: delivered 0 bytes, id 000, acked 0: LOST' "$out/trace_hold35.log")"
check "trace, skipped bit" "SAMPLE 36 at 1494.5 clocks from SOF = wire bit 37 + 36%, line 0, wire bit 36 is 1  <-- not this bit" \
  "$(grep '^SAMPLE 36 ' "$out/trace_hold35.log")"
check "trace, offset" "1" "$(grep -c 'TRACE ppm=-16000 pos=-1 d=0: delivered 0 bytes, id 000, acked 0: LOST' "$out/trace_offset.log")"
if [ $bad -ne 0 ]; then exit 1; fi
echo
echo "All expected results seen."
