# mipi_rffe | Round 2A

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 2 MHz

T/HIGH stay 20/10 cycles, including SSC and idle periods. Encode a 25 ns VCD cycle as five 5 ns samples.

TOL, SETUP, FIRST, LOW_BY, HOLD_AT, SLAVE_AT, LET_GO_AT and TAIL are sheet-defined cycle offsets. No absolute specification window changes.

No argument or instruction changes.

## Tier 2 | 2.5 MHz

Not possible.

20 cycles of instructions and delays at divider one would need 16. No host timing word.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L86  
> out_msb_first=1, in_msb_first=1, crc_poly=1, crc_init=1, clkdiv left at 1;

> notes.md L92  
> block of exactly 20 cycles: the instruction that raises SCLK and puts the

> notes.md L93  
> bit on SDATA runs at r-1 (so both show at r), the one that lowers SCLK

> notes.md L94  
> runs 10 cycles later. Since a delay is at most 7 with one side-set bit,

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -54 +54 @@
-CLOCK_HZ = 50_000_000   # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -304 +304 @@
-        f.write("$timescale 10 ns $end\n$scope module rffe $end\n")
+        f.write("$timescale 5 ns $end\n$scope module rffe $end\n")
@@ -309 +309 @@
-                f.write("#%d\n" % (2 * c))
+                f.write("#%d\n" % (5 * c))
@@ -314 +314 @@
-        f.write("#%d\n" % (2 * len(sclk)))
+        f.write("#%d\n" % (5 * len(sclk)))
```
