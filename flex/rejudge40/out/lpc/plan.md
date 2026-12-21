# lpc | Round 1

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 2 MHz

PERIOD = 20 cycles for Tier 1, 16 for Tier 2. R0 starts the synchronous grid at five periods. Capture uses two samples per LCLK, hence 4 or 5 MS/s.

Keep ±40 ns TOL (one whole cycle). MIN_PHASE=6, DEV_DELAY=4 and the two forbidden setup cycles are specified in cycles. No independent absolute gap.

No argument or instruction changes.

## Tier 2 | 2.5 MHz

Run with clkdiv 10 to 8.

clkdiv 10 × 40/50 = 8. The preamble and half-clock ticks scale together.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L16  
> The key choice is `clkdiv=10`: one thread tick is 10 cycles, half an LCLK

> notes.md L17  
> period. Every instruction then takes exactly one tick and side-sets LCLK, so the

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -51 +51 @@
-CLOCK_HZ = 50_000_000      # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -54 +54 @@
-TOL = 2                    # cycles a rising edge may be from its place
+TOL = 1
@@ -355 +355 @@
-        cmd = ["sigrok-cli", "-i", path, "-I", "binary:numchannels=8:samplerate=5000000",
+        cmd = ["sigrok-cli", "-i", path, "-I", "binary:numchannels=8:samplerate=4000000",
```

### tier2

```diff
--- 
+++ 
@@ -51,4 +51,4 @@
-CLOCK_HZ = 50_000_000      # core clock: one cycle = 20 ns
-PERIOD = 20                # cycles per LCLK period (2.5 MHz)
-R0 = 100                   # ideal cycle of LCLK rising edge 0
-TOL = 2                    # cycles a rising edge may be from its place
+CLOCK_HZ = 40_000_000
+PERIOD = 16
+R0 = 80
+TOL = 1
--- 
+++ 
@@ -1 +1 @@
--config clkdiv=10,out_base=0,out_count=4,set_base=0,set_count=4,in_base=0,threshold=16,sideset_base=4,sideset_count=2,out_msb_first=1,autopull=1 -mode 0=od -mode 1=od -mode 2=od -mode 3=od -mode 4=pp -mode 5=pp
+-config clkdiv=8,out_base=0,out_count=4,set_base=0,set_count=4,in_base=0,threshold=16,sideset_base=4,sideset_count=2,out_msb_first=1,autopull=1 -mode 0=od -mode 1=od -mode 2=od -mode 3=od -mode 4=pp -mode 5=pp
```
