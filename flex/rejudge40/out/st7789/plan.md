# st7789 | Round 2A

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | Variable, no fixed rate

NS is the core period, 20 to 25 ns. SCL has a minimum period but no fixed rate. Both tiers apply the same timing limits.

All T_* constants stay in ns. T_CSS/T_CS_SCL/T_SHW/T_SLW are 15, T_CHW 40, T_SCYC 66 and data and D/C setup and hold 10. The cycle budget is unchanged.

No argument or instruction changes.

## Tier 2 | Variable, no fixed rate

Run with unchanged.

No host timing parameter or divider above one. Run unchanged. Four cycles gives 100 ns for the inner bit loop.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L17  
> Bit timing (4 cycles = 80 ns per bit, the minimum since TSCYCW is 66 ns and 3 cycles would be 60 ns):

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

The validation-only decoder integrity check uses diff -r against the pinned source because Git operations are forbidden. No waveform or verdict change.

### tier1

```diff
--- 
+++ 
@@ -40 +40 @@
-NS = 20                       # one cycle at 50 MHz
+NS = 25
```

### tier2

```diff
--- 
+++ 
@@ -40 +40 @@
-NS = 20                       # one cycle at 50 MHz
+NS = 25
```
