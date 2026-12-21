# caliper | Round 2B

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 61.53846 kHz

BIT/LOW are 650/325 or 520/260, using the specified 13 us bit before scaling. The first-fall window is a separate time limit on packet spacing, not a fraction of a bit.

Keep TOL ±40 ns, SETUP 2 us, AFTER_FALL 500 ns, FIRST_BY 20 ms, and PERIOD_MIN/MAX 19.8 to 20.2 ms (792000 to 808000). The unmodified packet spacing at 40 MHz is 25 ms.

No argument or instruction changes.

## Tier 2 | 76.92308 kHz

Run with clkdiv 25 to 20.

clkdiv 25 × 40/50 = 20. timeout=39368 counts divided ticks. The tick stays 500 ns after the divider change, so keep this count to preserve the 20 ms packet time. Scaling it again would shorten time twice.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L14  
> With `clkdiv` 25 one tick is 25 cycles (500 ns). Every edge the sheet asks for is a multiple of 25 cycles from the packet's first fall (650 = 26 x 25, 325 = 13 x 25, 1,000,000 = 40,000 x 25), so with every instruction's length counted in ticks the edges land exactly on their places and no error can add up. A bit is 26 ticks: CLK low for 13, high for 13. DATA is written by `out pins, 1` 5 ticks (125 cycles) after the fall, the middle of the allowed 25 to 225 cycle window. CLK is driven only by side-set, and every instruction outside the low halves says `side 1`, which writes the level the pin already has, so CLK never moves outside a packet.

> notes.md L22  
> Tick budget from a packet's first fall (tick 0): bit 23 starts at 598, its `jmp !x gap` runs at 611 for 8 ticks, the wait runs at 619 and lasts T + 1 ticks, the 12 prep instructions take 12 ticks, so the next fall is at 632 + T ticks. T = 39,368 gives 40,000 ticks = 1,000,000 cycles. Measured: exactly 1,000,000. The first fall is at cycle 301 (12 prep ticks plus the one-cycle display offset), well before 1,000,000, and neither line moves before it.

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -58 +58 @@
-CLOCK_HZ = 50_000_000       # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -61,5 +61,5 @@
-TOL = 2                     # cycles an edge may be from its place
-SETUP = 100                 # DATA settled at least this long before a CLK rise
-AFTER_FALL = 25             # DATA changes no sooner than this after a CLK fall
-FIRST_BY = 1_000_000        # first packet's first CLK fall by this cycle (20 ms)
-PERIOD_MIN, PERIOD_MAX = 990_000, 1_010_000   # first fall to first fall (20 ms +-1%)
+TOL = 1
+SETUP = 80
+AFTER_FALL = 20
+FIRST_BY = 800_000
+PERIOD_MIN, PERIOD_MAX = 792_000, 808_000
```

### tier2

```diff
--- 
+++ 
@@ -58,8 +58,8 @@
-CLOCK_HZ = 50_000_000       # core clock: one cycle = 20 ns
-BIT = 650                   # cycles per bit (13.0 us, 76.9 kHz)
-LOW = 325                   # CLK low for the first 325 cycles of a bit, high for the rest
-TOL = 2                     # cycles an edge may be from its place
-SETUP = 100                 # DATA settled at least this long before a CLK rise
-AFTER_FALL = 25             # DATA changes no sooner than this after a CLK fall
-FIRST_BY = 1_000_000        # first packet's first CLK fall by this cycle (20 ms)
-PERIOD_MIN, PERIOD_MAX = 990_000, 1_010_000   # first fall to first fall (20 ms +-1%)
+CLOCK_HZ = 40_000_000
+BIT = 520
+LOW = 260
+TOL = 1
+SETUP = 80
+AFTER_FALL = 20
+FIRST_BY = 800_000
+PERIOD_MIN, PERIOD_MAX = 792_000, 808_000
--- 
+++ 
@@ -1 +1 @@
--config start=0,clkdiv=25,sideset_base=0,sideset_count=1,out_base=1,out_count=1,threshold=16,timeout=39368,timeout_vector=0 -mode 0=pp -mode 1=pp
+-config start=0,clkdiv=20,sideset_base=0,sideset_count=1,out_base=1,out_count=1,threshold=16,timeout=39368,timeout_vector=0 -mode 0=pp -mode 1=pp
```
