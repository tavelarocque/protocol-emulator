# maple_bus | Round 1

Control at 50 MHz. Both tiers use 40 MHz (25 ns per cycle).
The rate multiplier is 40/50. A period in cycles therefore stays constant for the scaled rate. Cycle encodings of absolute times use 25 ns, rounding minima up and maxima down. Only explicit bit fractions track the bit. Cycle-only bounds and simulation budgets stay as written unless derived from a clock or physical time.

## Tier 1 | Variable, no fixed rate

No prescribed bit rate. Both tiers run the same timing-window test. The 160 ns example is explicitly reference only. Encode 25 ns per cycle in the VCD.

Keep CROSS_MIN 140 ns and SAME_MIN 240 ns (6 and 10 cycles), IN_FRAME_MAX and GAP_MIN 2 us (80), GAP_MAX and START_MAX 1 ms (40000). These are the sheet’s edge and idle limits.

No argument or instruction changes.

## Tier 2 | Variable, no fixed rate

Run with unchanged.

No divider above one or host time count. Run unchanged against the task limits. The steps and bit pairs have data-dependent lengths.

The task rate and absolute limits stay fixed. Re-express the clock-dependent schedule in cycles where the judge hard-codes it. No instruction or payload edits. No tuning.

### Programmer evidence

> notes.md L33  
> Timing: consecutive steps are 7 cycles apart (two steps on the same line are

> notes.md L36  
> bits takes 40 cycles (odd bit 0) or 47 (odd bit 1). Extra instructions at word

## Exact replacements in accept.py

Decoder paths follow the original replay scripts. See the generated diffs for the paths.
The common edits encode the clock and preserve absolute limits. Tier-specific entries apply on top of those edits.

### tier1

```diff
--- 
+++ 
@@ -47,7 +47,7 @@
-CLOCK_HZ = 50_000_000      # core clock: one cycle = 20 ns
-CROSS_MIN = 7              # cycles between changes on different lines, at least (140 ns)
-SAME_MIN = 12              # cycles between changes on the same line, at least (240 ns)
-IN_FRAME_MAX = 100         # cycles between neighbouring changes inside a frame, at most (2 us)
-GAP_MIN = 100              # idle cycles between frames, at least (2 us)
-GAP_MAX = 50_000           # and at most (1 ms)
-START_MAX = 50_000         # the first frame's first change by this cycle (1 ms)
+CLOCK_HZ = 40_000_000
+CROSS_MIN = 6
+SAME_MIN = 10
+IN_FRAME_MAX = 80
+GAP_MIN = 80
+GAP_MAX = 40_000
+START_MAX = 40_000
@@ -198 +198 @@
-        f.write("$timescale 10 ns $end\n$scope module pins $end\n")
+        f.write("$timescale 5 ns $end\n$scope module pins $end\n")
@@ -203,2 +203,2 @@
-                f.write("#%d\n%d!\n%d\"\n" % (2 * cycle, a, b))
-        f.write("#%d\n" % (2 * cycles))
+                f.write("#%d\n%d!\n%d\"\n" % (5 * cycle, a, b))
+        f.write("#%d\n" % (5 * cycles))
```

### tier2

```diff
--- 
+++ 
@@ -47,7 +47,7 @@
-CLOCK_HZ = 50_000_000      # core clock: one cycle = 20 ns
-CROSS_MIN = 7              # cycles between changes on different lines, at least (140 ns)
-SAME_MIN = 12              # cycles between changes on the same line, at least (240 ns)
-IN_FRAME_MAX = 100         # cycles between neighbouring changes inside a frame, at most (2 us)
-GAP_MIN = 100              # idle cycles between frames, at least (2 us)
-GAP_MAX = 50_000           # and at most (1 ms)
-START_MAX = 50_000         # the first frame's first change by this cycle (1 ms)
+CLOCK_HZ = 40_000_000
+CROSS_MIN = 6
+SAME_MIN = 10
+IN_FRAME_MAX = 80
+GAP_MIN = 80
+GAP_MAX = 40_000
+START_MAX = 40_000
@@ -198 +198 @@
-        f.write("$timescale 10 ns $end\n$scope module pins $end\n")
+        f.write("$timescale 5 ns $end\n$scope module pins $end\n")
@@ -203,2 +203,2 @@
-                f.write("#%d\n%d!\n%d\"\n" % (2 * cycle, a, b))
-        f.write("#%d\n" % (2 * cycles))
+                f.write("#%d\n%d!\n%d\"\n" % (5 * cycle, a, b))
+        f.write("#%d\n" % (5 * cycles))
```
