# c2 | Round 2A

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 800 kstrobes/s

SLOT=50 or 40. R0 starts the strobe grid after 40 slot times, at 2000 or 1600. DEV_DELAY and READ_AT are cycle offsets for the scripted peer and decoder.

Keep TOL ±40 ns, LOW_MIN/MAX 80 to 800 ns, HIGH_MIN 120 ns and RESET_LOW_MIN 22 us. RESET_FALL_BY and RESET_RISE_BY are cycle-only bounds. The ideal reset waveform is a stimulus check, independent of program timing.

No argument or instruction changes.

## Tier 2 | 1 Mstrobe/s

Run with clkdiv 5 to 4.

clkdiv 5 × 40/50 = 4. The host supplies transactions, not timing.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L12  
> Clock and pins. `clkdiv=5`, so the thread has one tick every 5 cycles and 10 ticks per 50-cycle slot. C2CK (P0, push-pull) is driven only by side-set (`sideset_base=0`, `sideset_count=1`, so every instruction states the clock level and the delay field keeps 3 bits, up to [7]). C2D (P1, open-drain) is written by `out pins, 1` and `set pins, 1` (`out_base=1`, `set_base=1`, counts 1) and read by `in pins, 1` (`in_base=1`). Threshold stays at its default of 8. The thread's first tick is cycle 0 and a write in tick n shows at cycle 5n+1, so the rising edge of slot s is the instruction executed at tick 400 + 10s and appears at cycle 2000 + 50s + 1, one cycle after its place, with no drift because every path is counted exactly.

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -61 +61 @@
-CLOCK_HZ = 50_000_000      # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -64 +64 @@
-TOL = 2                    # cycles a rising edge may be from its place
+TOL = 1
@@ -67,2 +67,2 @@
-LOW_MIN, LOW_MAX = 4, 40   # C2CK low time of a strobe, cycles (80 ns to 800 ns)
-HIGH_MIN = 6               # C2CK high time between two strobes, cycles (120 ns)
+LOW_MIN, LOW_MAX = 4, 32
+HIGH_MIN = 5
@@ -70 +70 @@
-RESET_LOW_MIN = 1100       # and stay low at least this long (22 us)
+RESET_LOW_MIN = 880
```

### tier2

```diff
--- 
+++ 
@@ -61,4 +61,4 @@
-CLOCK_HZ = 50_000_000      # core clock: one cycle = 20 ns
-SLOT = 50                  # cycles per strobe slot (1 us)
-R0 = 2000                  # ideal cycle of the rising edge of slot 0
-TOL = 2                    # cycles a rising edge may be from its place
+CLOCK_HZ = 40_000_000
+SLOT = 40
+R0 = 1600
+TOL = 1
@@ -67,2 +67,2 @@
-LOW_MIN, LOW_MAX = 4, 40   # C2CK low time of a strobe, cycles (80 ns to 800 ns)
-HIGH_MIN = 6               # C2CK high time between two strobes, cycles (120 ns)
+LOW_MIN, LOW_MAX = 4, 32
+HIGH_MIN = 5
@@ -70 +70 @@
-RESET_LOW_MIN = 1100       # and stay low at least this long (22 us)
+RESET_LOW_MIN = 880
--- 
+++ 
@@ -1 +1 @@
--config clkdiv=5,sideset_base=0,sideset_count=1,set_base=1,out_base=1,in_base=1 -mode 0=pp -mode 1=od
+-config clkdiv=4,sideset_base=0,sideset_count=1,set_base=1,out_base=1,in_base=1 -mode 0=pp -mode 1=od
```
