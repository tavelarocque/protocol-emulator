# xy2_100 | Round 2B

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 1.6 MHz

BIT stays 25, FRAME is 20 bits (80 kframes/s). HIGH_MIN/MAX and LOW_MIN/MAX = 10/15 encode the explicit 40 to 60% duty range, so scale with BIT.

Keep TOL ±20 ns (zero whole cycles), SETUP/HOLD 100 ns (four cycles). LOW_BY, START_MAX, SETTLE and QUIET are cycle bounds.

No argument or instruction changes.

## Tier 2 | 2 MHz

Not possible.

Fixed 25-cycle bit at full speed, 20 needed. The two host words are positions only.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L24  
> Bit timing. Every bit is exactly 25 cycles. The instruction that raises

> notes.md L25  
> CLK is slot 0; CLK is high for slots 0 to 11 and the instruction at slot

> notes.md L26  
> 12 lowers it, so high 12 cycles and low 13. X, Y and SYNC change only at

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -61 +61 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -65 +65 @@
-TOL = 1                      # cycles a rising edge of CLK may be from its place
+TOL = 0
@@ -68,2 +68,2 @@
-SETUP = 5                    # SYNC, X, Y stable this long before a falling edge (100 ns)
-HOLD = 5                     # and this long after it (100 ns)
+SETUP = 4
+HOLD = 4
```
