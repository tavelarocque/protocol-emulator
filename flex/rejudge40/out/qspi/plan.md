# qspi | Round 2A

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | Variable, no fixed rate

SCK is variable. The sheet allows any clock within its timing limits. No nominal rate constant. The fastest possible two-cycle SCK becomes 20 MHz.

Keep PAGE_GAP_MIN/MAX at 3 to 4 ms. Keep SCK_SLOW at 400 ns and CS_HIGH_MIN at the flash minimum 50 ns rounded up. The same-cycle setup exclusions cover 2/5 ns. FIRST_CS_BY, SCK_LOW_BY and CS_HIGH_MAX are cycle-only limits.

No argument or instruction changes.

## Tier 2 | Variable, no fixed rate

Run with unchanged.

No host timing value or divider above one. Run unchanged against the same bounds. The page delay is encoded in instructions.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L52  
>    `jmp x-- wait [3]` with X = 43008 takes 43009 x 4 = 172036 cycles; with

> notes.md L53  
>    the instructions around it the measured CS# high time from the QPP's

> notes.md L54  
>    rise to the next WREN's fall is 172044 cycles (limits 150000 to 200000).

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -57 +57 @@
-CLOCK_HZ = 50_000_000         # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -65 +65 @@
-CS_HIGH_MIN = 3               # CS# high between WREN and QPP: tSHSL 50 ns -> 3 cycles
+CS_HIGH_MIN = 2
@@ -67,3 +67,3 @@
-PAGE_GAP_MIN = 150_000        # QPP CS# rise to next WREN CS# fall: tPP max 3 ms
-PAGE_GAP_MAX = 200_000        # and at most 4 ms
-SCK_SLOW = 20                 # CS# fall -> first rise, rise -> rise, last rise -> CS# rise
+PAGE_GAP_MIN = 120_000
+PAGE_GAP_MAX = 160_000
+SCK_SLOW = 16
```

### tier2

```diff
--- 
+++ 
@@ -57 +57 @@
-CLOCK_HZ = 50_000_000         # core clock: one cycle = 20 ns
+CLOCK_HZ = 40_000_000
@@ -65 +65 @@
-CS_HIGH_MIN = 3               # CS# high between WREN and QPP: tSHSL 50 ns -> 3 cycles
+CS_HIGH_MIN = 2
@@ -67,3 +67,3 @@
-PAGE_GAP_MIN = 150_000        # QPP CS# rise to next WREN CS# fall: tPP max 3 ms
-PAGE_GAP_MAX = 200_000        # and at most 4 ms
-SCK_SLOW = 20                 # CS# fall -> first rise, rise -> rise, last rise -> CS# rise
+PAGE_GAP_MIN = 120_000
+PAGE_GAP_MAX = 160_000
+SCK_SLOW = 16
```
