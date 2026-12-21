# spacewire | Round 2B

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 8 Mbit/s

BIT stays five cycles. END_NEAR follows two bits. The data/strobe decoder reads edges without a bitrate option.

Keep the ±20 ns limit (zero cycles) and 80 ns MIN_SEP (four cycles). The cycle-only start bounds still guarantee more than the minimum 19.2 us quiet interval. LOW_BY and TAIL are cycle counts.

No argument or instruction changes.

## Tier 2 | 10 Mbit/s

Not possible.

Fixed five-cycle bit loop at full speed, four needed. No host timing word.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L44  
> Timing (T = cycle of a character's parity-bit `set`): the bit sets come at

> notes.md L45  
> T, T+5, ... exactly. The data bits b0..b5 run in a loop of (even, odd) pairs,

> notes.md L46  
> 10 cycles a pair, `out x,1; jmp !x; set; jmp` per bit with the delays placed so

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -54 +54 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -56 +56 @@
-TOL = 1                      # cycles a change may be from its place
+TOL = 0
```
