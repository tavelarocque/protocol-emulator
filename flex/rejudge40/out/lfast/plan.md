# lfast | Round 2B

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 4 Mbit/s

BIT remains ten cycles. GAP_MIN follows the 20-bit detection rule. The decoder learns timing from the first bit.

Keep TOL ±20 ns and GAP_MAX 40 us. LOW_BY and START_MIN/MAX are cycle-only bounds.

No argument or instruction changes.

## Tier 2 | 5 Mbit/s

Not possible.

The ten-cycle loop at divider one cannot run in eight. timeout=300 could become 240 but changes only the idle gap.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L14  
> Clock divider 1 (every cycle), so a bit is 10 cycles, timed with delay

> notes.md L15  
> fields. The program has two parts: an untimed preparation in the idle gap,

> notes.md L44  
> Gap. After the sleep bit, `wait 1 pin 0 timeout` waits for P0 (our own

> notes.md L46  
> it stalls 300 cycles and jumps to `timeout_vector` = 0 = `main`. That is a

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -58 +58 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -60 +60 @@
-TOL = 1                      # cycles a change may be from its ideal place
+TOL = 0
@@ -62 +62 @@
-GAP_MAX = 2000               # and at most (40 us)
+GAP_MAX = 1600
```
