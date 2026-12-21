# spdif | Round 3B

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | 38.4 kframes/s

FS scales to 38400, UI follows. PPM stays 1000 and JITTER stays one cycle because it is specified as about 0.12 UI. Five 5 ns samples give a 25 ns VCD cycle. Channel-status bits stay payload.

Keep DEADLINE at 12 us. CLEAN and TAIL are cycle guards, not rate settings.

No argument or instruction changes.

## Tier 2 | 48 kframes/s

Not possible.

The 28-slot loop needs at least 14 cycles per bit. At 48 kHz × 64 only 13.02083 are available. timeout=17 could round to 14 but affects startup only.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L30  
> - `timeout=17, timeout_vector=135`: used during startup hunt to detect 3 UI pulses without false-triggering on 1 UI or 2 UI pulses.

> notes.md L46  
> - At `e0 + 12` (strictly after the latest possible mid-bit edge at `e0 + 11` and strictly before the earliest end-of-slot edge at `e0 + 14`), `mov x, pins` samples P0 to decide the current bit (`0` vs `1`) and next polarity (`H` vs `L`), and `jmp !x` at `e0 + 13` lands on the next `wait` at exactly `e0 + 14` with zero cycle drift.

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -53,2 +53,2 @@
-CLOCK_HZ = 50_000_000            # core clock: one cycle = 20 ns
-FS = 48_000                      # sample rate: frames a second
+CLOCK_HZ = 40_000_000
+FS = 38_400
@@ -59 +59 @@
-DEADLINE = 600                   # cycles after a subframe's end edge its words are due by
+DEADLINE = 480
@@ -61,2 +61,2 @@
-VCD_NS = 10                      # VCD timescale: two samples a cycle (20 ns is no VCD unit)
-SAMPLES_PER_CYCLE = 20 // VCD_NS
+VCD_NS = 5
+SAMPLES_PER_CYCLE = 25 // VCD_NS
```
