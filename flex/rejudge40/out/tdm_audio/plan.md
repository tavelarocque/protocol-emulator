# tdm_audio | Round 3B

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 409.6 kHz to 2.4576 MHz

Scale F_MIN/MAX, the fixed mhz() examples and therefore all random BCLKs. DUTY stays 40 to 60% and the word deadline remains 16 periods. Tier 2 restores all external frequencies.

Keep the 40 ns maximum source delay (1.6 cycles before existing edge rounding), including all fixed examples in cycles. FIRST_RISE_MIN remains 4 us. TAIL is a simulation budget.

No argument or instruction changes.

## Tier 2 | 512 kHz to 3.072 MHz

Run with unchanged.

The waits track external BCLK. The TX word selects a slot count, not a delay. Run unchanged.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L52  
> - Let `c = r + 2` be the cycle `wait 1 pin 0` completes.

> notes.md L53  
>   - Sampling (`in pins, 1` and `mov x, pins`) runs at `c + 1` and `c + 2`. DATA and FS are guaranteed stable from `t_fall + 4 <= c - 2` until `t_fall_next + 1 >= c + 5`, giving at least 3 cycles of hold margin.

> notes.md L54  
>   - Every path has `wait 0 pin 0` immediately followed by `wait 1 pin 0`, with at most `m = 9` work cycles between `wait 1 pin 0` and `wait 0 pin 0` (worst case: `bit15_fs0` -> `frame_start` -> `last_slot` -> `ls_14` when `N = 1`). Since a 16-cycle period allows up to `m = 14`, every path has at least 5 cycles of period margin.

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -47,2 +47,2 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
-F_MIN, F_MAX = 512_000, 3_072_000   # bit clock (BCLK) range
+CLOCK_HZ = 40_000_000
+F_MIN, F_MAX = 409_600, 2_457_600
@@ -50 +50 @@
-DELAY_MAX = 2.0              # DATA and FS change 0 to 2 cycles after BCLK falls
+DELAY_MAX = 1.6
@@ -53 +53 @@
-FIRST_RISE_MIN = 200         # FS's first rise is seen no earlier than this cycle
+FIRST_RISE_MIN = 160
@@ -164 +164 @@
-    return x * 1_000_000
+    return x * 800_000
@@ -196 +196 @@
-             F_MAX, 0.40, 2.0, 8, 8, 1, lead_min(F_MAX, 0.40),
+             F_MAX, 0.40, 1.6, 8, 8, 1, lead_min(F_MAX, 0.40),
@@ -202 +202 @@
-             F_MIN, 0.50, 1.0, 1, 8, 64, 3,
+             F_MIN, 0.50, 0.8, 1, 8, 64, 3,
@@ -205 +205 @@
-             F_MAX, 0.40, 2.0, 1, 1, 15, 30,
+             F_MAX, 0.40, 1.6, 1, 1, 15, 30,
@@ -208 +208 @@
-             mhz(2.4), 0.45, 0.5, 3, 6, 95, 20,
+             mhz(2.4), 0.45, 0.4, 3, 6, 95, 20,
@@ -215 +215 @@
-             mhz(1.0), 0.55, 1.5, 2, 5, 16, 50,
+             mhz(1.0), 0.55, 1.2, 2, 5, 16, 50,
```

### tier2

```diff
--- 
+++ 
@@ -47 +47 @@
-CLOCK_HZ = 50_000_000        # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -50 +50 @@
-DELAY_MAX = 2.0              # DATA and FS change 0 to 2 cycles after BCLK falls
+DELAY_MAX = 1.6
@@ -53 +53 @@
-FIRST_RISE_MIN = 200         # FS's first rise is seen no earlier than this cycle
+FIRST_RISE_MIN = 160
@@ -196 +196 @@
-             F_MAX, 0.40, 2.0, 8, 8, 1, lead_min(F_MAX, 0.40),
+             F_MAX, 0.40, 1.6, 8, 8, 1, lead_min(F_MAX, 0.40),
@@ -202 +202 @@
-             F_MIN, 0.50, 1.0, 1, 8, 64, 3,
+             F_MIN, 0.50, 0.8, 1, 8, 64, 3,
@@ -205 +205 @@
-             F_MAX, 0.40, 2.0, 1, 1, 15, 30,
+             F_MAX, 0.40, 1.6, 1, 1, 15, 30,
@@ -208 +208 @@
-             mhz(2.4), 0.45, 0.5, 3, 6, 95, 20,
+             mhz(2.4), 0.45, 0.4, 3, 6, 95, 20,
@@ -215 +215 @@
-             mhz(1.0), 0.55, 1.5, 2, 5, 16, 50,
+             mhz(1.0), 0.55, 1.2, 2, 5, 16, 50,
```
