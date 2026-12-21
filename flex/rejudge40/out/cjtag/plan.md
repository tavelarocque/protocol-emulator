# cjtag | Round 3A

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 800 kHz

SLOT/HALF stay 50/25. BASE and escape positions are defined on the cycle grid.

Keep ±40 ns TOL (one cycle). TS_START, TS_END, RELEASE_BY and TAIL are cycle-only offsets.

No argument or instruction changes.

## Tier 2 | 1 MHz

Not possible.

Full speed, 50 cycles per period with fixed delay fields. Only 40 cycles available. No host time count.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L14  
> - `clkdiv = 1` (default, 50 MHz, 1 tick per cycle): each 1 us TCKC period is exactly 50 cycles (25 cycles low, 25 cycles high). Running at full clock rate allows exact 0-cycle edge alignment and gives 25 cycles per half-period for FIFO pulls, header decoding, bit-count arithmetic, TDI inversion, and RX pushes with zero cumulative drift.

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -66 +66 @@
-CLOCK_HZ = 50_000_000      # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -70 +70 @@
-TOL = 2                    # cycles an edge may be from its place
+TOL = 1
```
