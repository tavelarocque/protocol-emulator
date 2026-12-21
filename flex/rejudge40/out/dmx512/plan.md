# dmx512 | Round 2B

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 200 kbit/s

BIT = 200 or 160, SLOT = 11 bits. The packaged decoder hard-codes 4 us and has no rate setting. Present the true 40 MHz capture unchanged to that decoder.

Keep BREAK 92 us to 1 ms, MAB 12 us to 1 ms, MARK_MIN 80 ns, MTBF_MAX 100 us, MBB_MAX 2 ms, B2B_MIN 1204 us and DECODER_BREAK 88 us. TOL is ±80 ns (three cycles). START_MAX is the sheet’s startup cycle bound.

No argument or instruction changes.

## Tier 2 | 250 kbit/s

Run with clkdiv 200 to 160.

clkdiv 200 × 40/50 = 160. No other runtime count.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L12  
> The key choice is `clkdiv=200`. The thread then takes one tick every 200 cycles, which is exactly one DMX bit (4 us at 50 MHz), and every instruction costs one tick plus its delay ticks. All pin writes happen in a tick, so every edge lands on a multiple of 200 cycles from every other edge (plus the same 1-cycle offset of the write for all of them). Within a slot each bit is one instruction in consecutive ticks, so every edge sits exactly at 200k from its start-bit fall: zero error, nothing can add up. The 4 cycles of slack are never used.

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -52 +52 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -55,3 +55,3 @@
-TOL = 4                      # cycles an edge in a slot may be from its ideal place
-BREAK_MIN, BREAK_MAX = 4_600, 50_000      # 92 us to 1 ms
-MAB_MIN, MAB_MAX = 600, 50_000            # 12 us to 1 ms
+TOL = 3
+BREAK_MIN, BREAK_MAX = 3_680, 40_000
+MAB_MIN, MAB_MAX = 480, 40_000
@@ -59,3 +59,3 @@
-MTBF_MAX = 5_000                          # 100 us
-MBB_MAX = 100_000                         # 2 ms
-B2B_MIN = 60_200                          # 1204 us, BREAK fall to BREAK fall
+MTBF_MAX = 4_000
+MBB_MAX = 80_000
+B2B_MIN = 48_160
```

### tier2

```diff
--- 
+++ 
@@ -52,2 +52,2 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
-BIT = 200                    # 4 us a bit at 250 kbit/s
+CLOCK_HZ = 40_000_000
+BIT = 160
@@ -55,3 +55,3 @@
-TOL = 4                      # cycles an edge in a slot may be from its ideal place
-BREAK_MIN, BREAK_MAX = 4_600, 50_000      # 92 us to 1 ms
-MAB_MIN, MAB_MAX = 600, 50_000            # 12 us to 1 ms
+TOL = 3
+BREAK_MIN, BREAK_MAX = 3_680, 40_000
+MAB_MIN, MAB_MAX = 480, 40_000
@@ -59,3 +59,3 @@
-MTBF_MAX = 5_000                          # 100 us
-MBB_MAX = 100_000                         # 2 ms
-B2B_MIN = 60_200                          # 1204 us, BREAK fall to BREAK fall
+MTBF_MAX = 4_000
+MBB_MAX = 80_000
+B2B_MIN = 48_160
--- 
+++ 
@@ -1 +1 @@
--config clkdiv=200,out_base=0,out_count=1,set_base=0,set_count=1 -mode 0=pp
+-config clkdiv=160,out_base=0,out_count=1,set_base=0,set_count=1 -mode 0=pp
```
