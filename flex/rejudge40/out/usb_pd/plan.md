# usb_pd | Round 3B

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 216 to 264 kbit/s

Scale RATE_MIN/MAX and every explicit nominal 300 kbit/s case to 240 kbit/s. DRIFT stays fractional. VCD uses 25 ns per cycle.

Keep the 150 ns jitter ceiling. On this grid the integer perturbation after rounding is at most five cycles plus up to half a rounding cycle (six plus half would exceed 150 ns). GAP_MIN 25 us, gap cap 500 us and DEADLINE 195 us follow US. EARLY is a cycle guard. SIGROK_TAIL still exceeds 1 ms.

No argument or instruction changes.

## Tier 2 | 270 to 330 kbit/s

Not possible.

The first thread has a fixed sample at +122 and cannot rearm before +127. At 330 kbit/s only 121.21 cycles are available even without jitter. No supplied timing count or faster divider.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L36  
> - `t0 + 122`: `in pins, 1` samples P0 into ISR (with `in_base=0, in_msb_first=1`).

> notes.md L38  
> - `t0 + 127`: next `wait` is armed (9 cycles before the earliest possible next edge at `t0 + 136.1`).

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -51 +51 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -53,2 +53,2 @@
-RATE_MIN, RATE_MAX = 270_000, 330_000   # fBitRate, bit/s
-JITTER = 7                   # integer jitter added to a rounded ideal place:
+RATE_MIN, RATE_MAX = 216_000, 264_000
+JITTER = 5
@@ -253 +253 @@
-    ], r(201), rates=[300_000, 300_000], start=5000, gaps=[50 * US, 0]))
+    ], r(201), rates=[240_000, 240_000], start=5000, gaps=[50 * US, 0]))
@@ -288 +288 @@
-        rates=[RATE_MAX, RATE_MIN, 300_000, RATE_MAX]))
+        rates=[RATE_MAX, RATE_MIN, 240_000, RATE_MAX]))
@@ -306 +306 @@
-        f.write("$timescale 20 ns $end\n")             # one sample per cycle
+        f.write("$timescale 25 ns $end\n")             # one sample per cycle
```
