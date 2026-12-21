# mipi_dsi | Round 2A

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | Variable, no fixed rate

No single state or bit rate is specified. LP states may differ. Test both tiers unchanged in physical units.

STATE_MIN and GAP_MIN use D-PHY TLPX 50 ns rounded up, two cycles. STATE_MAX is 1 us. INIT_MIN is 100 us. INIT_MAX is cycle-only. GAP_MAX is 20 us.

No argument or instruction changes.

## Tier 2 | Variable, no fixed rate

Run with unchanged.

No host timing value or divider above one. Test the unmodified transmitter against the same LP limits.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L29  
> Start: a nested delay loop of about 6200 cycles in LP-11, then the packet loop. The first change comes at about cycle 6700 to 6930 (the ECC work of the first packet follows the delay).

> notes.md L37  
> Transmission (all byte sends use one 7-instruction bit loop, copied per phase: `out x, 1`; Mark-1 `set pins, 1 [4]` or Mark-0 `set pins, 2 [5]`; space `set pins, 0 [2]`; `jmp !osre`): marks last 6 cycles and spaces 6 cycles inside a byte, a little longer between phases (all observed states are 3 to 50 cycles). Escape entry plus the first six command bits are one byte, 29 = bits 1,0,1,1,1,0,0,0 (escape entry LP-10, LP-00, LP-01, LP-00 is exactly a 1 then a 0 in spaced-one-hot code), the last two command bits (0, 1) are four explicit `set` instructions. Then DI (ISR >> 6), word 2 low and high byte (from Y; the second half after `mov osr, osr` resets the shift count), the ECC byte (`out x, 6` from the ISR into X, then `mov osr, x`, so bits 6 and 7 are 0), then the flag (ISR bit 14). Short: exit. Long: `mov crc, null`, then WC times `pull` and 8 bits (each `out x, 1` feeds the CRC register with exactly the payload bits, LSB first), then `mov osr, crc` and its two bytes. Exit: `set pins, 1 [4]` (Mark-1), `set pins, 3` (Stop), back to the packet loop. Between two transmissions the lane is in LP-11 about 670 to 725 cycles (mostly the ECC rounds), under the 1000 maximum.

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -58,4 +58,4 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
-STATE_MIN = 3                # cycles: every LP state of a transmission, at least (60 ns >= TLPX 50 ns)
-STATE_MAX = 50               # and at most (1 us), the sheet's own limit
-INIT_MIN = 5_000             # T_INIT, 100 us of Stop state before the first transmission
+CLOCK_HZ = 40_000_000
+STATE_MIN = 2
+STATE_MAX = 40
+INIT_MIN = 4_000
@@ -63,2 +63,2 @@
-GAP_MIN = 3                  # Stop state between transmissions, at least (TLPX, as every LP state)
-GAP_MAX = 1_000              # and at most (20 us)
+GAP_MIN = 2
+GAP_MAX = 800
```

### tier2

```diff
--- 
+++ 
@@ -58,4 +58,4 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
-STATE_MIN = 3                # cycles: every LP state of a transmission, at least (60 ns >= TLPX 50 ns)
-STATE_MAX = 50               # and at most (1 us), the sheet's own limit
-INIT_MIN = 5_000             # T_INIT, 100 us of Stop state before the first transmission
+CLOCK_HZ = 40_000_000
+STATE_MIN = 2
+STATE_MAX = 40
+INIT_MIN = 4_000
@@ -63,2 +63,2 @@
-GAP_MIN = 3                  # Stop state between transmissions, at least (TLPX, as every LP state)
-GAP_MAX = 1_000              # and at most (20 us)
+GAP_MIN = 2
+GAP_MAX = 800
```
