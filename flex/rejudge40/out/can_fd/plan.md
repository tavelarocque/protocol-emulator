# can_fd | Round 2A

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 400 kbit/s / 1.6 Mbit/s

Scale nominal_bitrate and fast_bitrate in DECODER. NB/DB remain 100/25 cycles. NSP/DSP remain 80/20 at 80%. BRS_LEN, DEL_LEN and IFS inherit those timings.

Keep ±20 ns TOL (zero whole cycles). FIRST_SOF and TAIL are explicit cycle positions. No other absolute bound.

No argument or instruction changes.

## Tier 2 | 500 kbit/s / 2 Mbit/s

Not possible.

The 25-cycle data loop already runs every cycle and would need 20. timeout=75 could scale to 60 but only adds nominal-phase cycles. It cannot shorten the fast loop.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L43  
> - **One bit loop for every dynamically stuffed bit**, header and data, at both rates. A slot writes the line at offset 5 and lasts 25 cycles. At its end, `wait 0 pin 1 timeout` (W) passes at once at the data rate, or adds exactly 75 cycles at the nominal rate. Its timeout vector is LOOP, the instruction after it.

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -68 +68 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -78 +78 @@
-TOL = 1                      # cycles a chip edge may be from its ideal place
+TOL = 0
@@ -85 +85 @@
-DECODER = "can-fd:can_rx=P0:nominal_bitrate=500000:fast_bitrate=2000000"
+DECODER = "can-fd:can_rx=P0:nominal_bitrate=400000:fast_bitrate=1600000"
```
