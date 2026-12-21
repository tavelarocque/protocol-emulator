# flexray | Round 1

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 8 Mbit/s

BITRATE 10 to 8 Mbit/s drives both decoder and judge. BIT remains five cycles. TSS, CID, minimum gap and frame splitting follow BIT. Five 5 ns VCD samples make a cycle.

Keep 200 us GAP_MAX and START_MAX. The ±20 ns edge limit permits zero whole cycles of displacement at 25 ns.

No argument or instruction changes.

## Tier 2 | 10 Mbit/s

Not possible.

Five fixed cycles per data bit at full speed. Four are available. No host timing parameter.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L14  
> Timing. A bit is 5 cycles. Every byte is BSS high, BSS low, 8 data bits. Data bits use a 2-instruction loop, `out pins,1 [3]` then `jmp !osre`, which is exactly 5 cycles per bit and ends after 8 bits because the threshold is 8. The loop's fall-through lands exactly on the next bit time, so the instruction after every byte loop is the next BSS high (or FES low). The 4 + 4 spare cycles of the two BSS bits are where all bookkeeping happens (pulls, building header pieces, dispatch). Every pin write is placed by counting cycles, so edges sit exactly at 5k cycles after the FSS edge with no drift (measured error 0 on every edge).

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -46,2 +46,2 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
-BITRATE = 10_000_000         # FlexRay at 10 Mbit/s
+CLOCK_HZ = 40_000_000
+BITRATE = 8_000_000
@@ -49 +49 @@
-TOL = 1                      # cycles an edge may be from its ideal place
+TOL = 0
@@ -54,2 +54,2 @@
-GAP_MAX = 10_000             # and at most this
-START_MAX = 10_000           # the first TSS begins by this cycle
+GAP_MAX = 8_000
+START_MAX = 8_000
@@ -60 +60 @@
-VCD_PER_CYCLE = 2            # VCD timescale 10 ns, two samples a cycle
+VCD_PER_CYCLE = 5
@@ -189 +189 @@
-        f.write("$timescale 10 ns $end\n")
+        f.write("$timescale 5 ns $end\n")
```
