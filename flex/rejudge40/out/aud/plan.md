# aud | Round 1

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 800 kHz

PERIOD/HIGH = 50/25 cycles generates 800 kHz at 40 MHz. At 1 MHz use 40/20. DEADLINE is four AUDCK periods (200 or 160 cycles).

No absolute wire bound. The phase, trailing run budget, lead and gap counts are specified in cycles or AUDCK periods.

No argument or instruction changes.

## Tier 2 | 1 MHz

Run with unchanged.

Read on external edges unchanged. timeout=0 is an immediate branch, not a bit timer.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L15  
> Thread 0, every cycle (clkdiv 0). All pins stay inputs (no `-mode` needed).

> notes.md L27  
> cycle after it sees AUDCK high is the data of that rising edge, which on the

> notes.md L28  
> pins is stable 25 cycles either side of it. The first `wait 0 pin 0` also

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -45 +45 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
```

### tier2

```diff
--- 
+++ 
@@ -45,4 +45,4 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
-PERIOD = 50                  # AUDCK period in cycles (1 MHz)
-HIGH = 25                    # AUDCK high for 25 cycles, low for 25
-DEADLINE = 200               # cycles after the last nibble's rising edge
+CLOCK_HZ = 40_000_000
+PERIOD = 40
+HIGH = 20
+DEADLINE = 160
```
