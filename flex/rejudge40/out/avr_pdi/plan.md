# avr_pdi | Round 1

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 800 kHz

SLOT/HIGH_AT = 50/25 or 40/20. T0 anchors the synchronous schedule after 40 slots, so starts at 2000 or 1600. The fixed guard and idle counts are slots.

Keep ±40 ns edge tolerance and 100 ns device delay. The five-cycle setup rule is given in cycles. The first edge at 50 or 40 us is inside the 100 us enable limit.

No argument or instruction changes.

## Tier 2 | 1 MHz

Run with clkdiv 5 to 4.

clkdiv 5 × 40/50 = 4. No timing word in the host bytes.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L14  
> Clock divider 5: one thread tick is 5 cycles, so a 50-cycle PDI slot is 10

> notes.md L15  
> ticks. Ticks 0 to 4 of a slot are its low half and ticks 5 to 9 its high half.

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
@@ -62 +62 @@
-TOL = 2                      # cycles a PDI_CLK edge may be off its place
+TOL = 1
@@ -64 +64 @@
-DEV_DELAY = 5                # the device changes P1 this long after a falling edge
+DEV_DELAY = 4
```

### tier2

```diff
--- 
+++ 
@@ -58,5 +58,5 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
-SLOT = 50                    # PDI_CLK period (1 MHz) in cycles: one bit slot
-HIGH_AT = 25                 # rising edge, cycles after the slot's falling edge
-T0 = 2000                    # ideal falling edge of slot 0
-TOL = 2                      # cycles a PDI_CLK edge may be off its place
+CLOCK_HZ = 40_000_000
+SLOT = 40
+HIGH_AT = 20
+T0 = 1600
+TOL = 1
@@ -64 +64 @@
-DEV_DELAY = 5                # the device changes P1 this long after a falling edge
+DEV_DELAY = 4
--- 
+++ 
@@ -1 +1 @@
--config clkdiv=5,sideset_base=0,sideset_count=1,out_base=1,out_count=1,set_base=1,set_count=1,in_base=1,threshold=8,crc_poly=1,crc_init=0 -mode 0=pp -mode 1=od
+-config clkdiv=4,sideset_base=0,sideset_count=1,out_base=1,out_count=1,set_base=1,set_count=1,in_base=1,threshold=8,crc_poly=1,crc_init=0 -mode 0=pp -mode 1=od
```
