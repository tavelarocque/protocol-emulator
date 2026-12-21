# fsi | Round 2A

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 2 MHz

PERIOD/HALF stay 20/10 cycles, giving 2 MHz. F0 starts the grid and FIRST and GAP count clocks.

Keep TOL ±40 ns. DEV_DELAY is a four-cycle peer offset. No independent absolute gap.

No argument or instruction changes.

## Tier 2 | 2.5 MHz

Not possible.

The fixed 20-cycle block at divider one would need 16. There is no timing count.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L95  
> push-pull. The clock divider is left at 1, so one FSI clock is 20 instructions'

> notes.md L96  
> worth of cycles.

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
