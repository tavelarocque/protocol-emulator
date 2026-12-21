# dshot | Round 2B

Control at 48 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/48. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 500 kbit/s

BIT/HIGH remain 80 and 30/60 for 500 kbit/s. Request dshot_rate=500 literally even though the pinned decoder only lists 150/300/600/1200. Tier 2 uses exact 200/3 cycles per bit with 25/50 high. FRAME and SPLIT derive from BIT. GAP_MIN is explicitly three bits. Round only the simulator run budget up.

Keep the two original ticks of edge tolerance in time (1/24 us). Keep GAP_MAX at 100 us, START_MIN/MAX at 10/100 us and LOW_BY as the explicit startup cycle.

No argument or instruction changes.

## Tier 2 | 600 kbit/s

Run with clkdiv 2 to 2 (rounded, unchanged).

clkdiv 2 × 40/48 = 5/3 rounds to 2. Test that single allowed value. Its 40 ticks still take 80 cycles, so the resulting output is 500 kbit/s. Do not try another divider.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L13  
> - clkdiv=2: one tick is 2 cycles. Every DShot600 time is even (80, 30, 60, 240),

> notes.md L14  
>   so a bit is 40 ticks: rise at 0, data level at 15 ticks (30 cycles), low at

> notes.md L18  
>   (15 + 15 + 9 + 1 = 40 ticks). A 0 bit's `out` drives the line low at 30

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -55 +55 @@
-CLOCK_HZ = 48_000_000        # core clock: one cycle = 1/48 us
+CLOCK_HZ = 40_000_000
@@ -59 +59 @@
-TOL = 2                      # cycles an edge may be from its ideal place
+TOL = 5 / 3
@@ -61 +61 @@
-GAP_MAX = 4800               # and at most
+GAP_MAX = 4000
@@ -63,2 +63,2 @@
-START_MIN = 480              # the first frame's first rise, not before this cycle
-START_MAX = 4800             # and not after this one
+START_MIN = 400
+START_MAX = 4000
@@ -71 +71 @@
-DECODER = "dshot:din=P0:dshot_rate=600:bidir=False"
+DECODER = "dshot:din=P0:dshot_rate=500:bidir=False"
```

### tier2

```diff
--- 
+++ 
@@ -55,3 +55,3 @@
-CLOCK_HZ = 48_000_000        # core clock: one cycle = 1/48 us
-BIT = 80                     # cycles a bit period (600 kbit/s)
-HIGH = {0: 30, 1: 60}        # cycles high for a 0 (625 ns) and a 1 (1250 ns)
+CLOCK_HZ = 40_000_000
+BIT = 200 / 3
+HIGH = {0: 25, 1: 50}
@@ -59,3 +59,3 @@
-TOL = 2                      # cycles an edge may be from its ideal place
-GAP_MIN = 240                # pause after a frame's last bit period, at least
-GAP_MAX = 4800               # and at most
+TOL = 5 / 3
+GAP_MIN = 200
+GAP_MAX = 4000
@@ -63,2 +63,2 @@
-START_MIN = 480              # the first frame's first rise, not before this cycle
-START_MAX = 4800             # and not after this one
+START_MIN = 400
+START_MAX = 4000
@@ -288 +288 @@
-    return START_MAX + len(frames) * (FRAME + GAP_MAX)
+    return __import__("math").ceil(START_MAX + len(frames) * (FRAME + GAP_MAX))
```
