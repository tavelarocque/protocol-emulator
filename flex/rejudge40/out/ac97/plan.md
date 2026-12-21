# ac97 | Round 1

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 9.8304 MHz

BIT_CLK_HZ drives the codec. Scale 12,288,000 to 9,830,400. PERIOD follows, HIGH remains the specified two cycles, and 256 edges still make one frame.

Keep the 10 ns setup and hold test (no simultaneous change on a 25 ns grid). LOW_BY is the 40-cycle startup guard against a 1 us warm reset, kept at its original 800 ns. The codec phase and first-frame index are cycle and edge choices.

No argument or instruction changes.

## Tier 2 | 12.288 MHz

Run with unchanged.

Waits track external BIT_CLK. No host interval or divider above one. Try unchanged even though the input can now have three-cycle periods.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L23  
> Timing. A rising edge of BIT_CLK at cycle r is seen by the thread at r+2,

> notes.md L25  
> is always 2 cycles). So every bit slot is `wait 1 pin 0` followed by 1 to 3

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -48,2 +48,2 @@
-CLOCK_HZ = 50_000_000          # core clock: one cycle = 20 ns
-BIT_CLK_HZ = 12_288_000        # AC '97 BIT_CLK
+CLOCK_HZ = 40_000_000
+BIT_CLK_HZ = 9_830_400
@@ -53 +53 @@
-LOW_BY = 40                    # SYNC and SDATA_OUT low from this cycle on
+LOW_BY = 32
```

### tier2

```diff
--- 
+++ 
@@ -48 +48 @@
-CLOCK_HZ = 50_000_000          # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -53 +53 @@
-LOW_BY = 40                    # SYNC and SDATA_OUT low from this cycle on
+LOW_BY = 32
```
