# jtag | Round 2B

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 800 kHz

SLOT/HIGH = 50/25 or 40/20. R0 anchors the scheduled grid at 40 periods (2000 or 1600). Idle slots count TCK periods.

Keep TOL ±40 ns (one cycle) and SETUP 40 ns (two cycles). LOW_BY and DEV_DELAY are cycle-only offsets. No other absolute limit.

No argument or instruction changes.

## Tier 2 | 1 MHz

Run with clkdiv 5 to 4.

clkdiv 5 × 40/50 = 4. No timing words.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L14  
> With clkdiv 5 one tick is 5 cycles, a slot is 10 ticks and the high phase of

> notes.md L15  
> TCK is 5 ticks, so every pulse is built from a handful of instructions with

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -57 +57 @@
-CLOCK_HZ = 50_000_000      # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -61 +61 @@
-TOL = 2                    # cycles an edge may be from its place
+TOL = 1
```

### tier2

```diff
--- 
+++ 
@@ -57,5 +57,5 @@
-CLOCK_HZ = 50_000_000      # core clock: one cycle = 20 ns
-SLOT = 50                  # cycles per TCK slot (1 us, TCK at 1 MHz)
-R0 = 2000                  # ideal cycle of the rising edge of slot 0
-HIGH = 25                  # the falling edge belongs this long after the rising one
-TOL = 2                    # cycles an edge may be from its place
+CLOCK_HZ = 40_000_000
+SLOT = 40
+R0 = 1600
+HIGH = 20
+TOL = 1
--- 
+++ 
@@ -1 +1 @@
--config clkdiv=5,sideset_base=0,sideset_count=1,set_base=1,set_count=1,out_base=2,out_count=1,in_base=3,threshold=16 -mode 0=pp -mode 1=pp -mode 2=pp
+-config clkdiv=4,sideset_base=0,sideset_count=1,set_base=1,set_count=1,out_base=2,out_count=1,in_base=3,threshold=16 -mode 0=pp -mode 1=pp -mode 2=pp
```
