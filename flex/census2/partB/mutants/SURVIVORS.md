# Round 2, Part B: the mutants the hidden tests let through

`run.py` is Part A's mutation script ([`../../mutants/run.py`](../../mutants/run.py), itself round 1's) with two changes: it reads the names from the Part B judging log (published here as `partB-log.md`; in the workspace it was `RESULTSB-log.md`), Part B passes only, and it takes one protocol per process so two judges could run side by side on the two cores (no more, so that no mutant would time out for want of a core; none did). As before, each of the 19 passing programs got up to 5 mutants, each changing one number in one instruction line by one (seeded by the protocol's name, so reproducible), kept only if the program still assembled. The hidden tests rejected 78 of the 95 (82 percent; Part A 88, round 1 86). One survivor repeats another (dshot, line 8), so of 94 distinct mutants 78 were rejected (83 percent). usb_ls failed, so it has no mutants.

Each survivor was traced with round 1's tools (`classify/`, three paths changed to Part B's folders): the survivor and its original were run through every case the hidden test judges, with every simulator output saved, and the outputs compared edge by edge.

| Protocol | Line | Change | What it does on the wire | Within the task sheet? |
|---|---|---|---|---|
| caliper | 11 | `in null, 4` to `in null, 3` | Nothing, in any of the 14 judged runs. | Yes: no change |
| i2c_ctrl | 117 | `in x, 3` to `in x, 4` | Nothing, in any of the 16 judged runs. | Yes: no change |
| i2c_target | 35 | `wait 0 pin 0` to `wait 0 pin 1` | Nothing, in any of the 19 judged runs. | Yes: no change |
| ltc | 11 | `wait 0 pin 0 timeout` to `wait 0 pin 1 timeout` | Nothing, in any of the 14 judged runs. | Yes: no change |
| spacewire | 33 | delay `[4]` to `[3]` | One 5-cycle interval per run becomes 4; one change moves by 1 cycle. | Yes: every change within +-1 cycle, neighbouring changes at least 4 cycles apart (TASK.md lines 114-117) |
| xy2_100 | 12 | delay `[7]` to `[6]` | One 40-cycle interval per run becomes 39; one edge moves by 1 cycle. | Yes: rising edges within +-1 cycle of their place (line 61) |
| xy2_100 | 18 | `mov pins, null side 1` to `side 0` | Once per run, at the very start: the first CLK rise comes 1 cycle later (42, not 41), and X, Y and SYNC change 1 cycle before it, with CLK still low. | Yes: the first rise anchors the grid (line 61), and before it SYNC, X and Y may be at any level (lines 111-115) |
| tlc5620 | 12 | delay `[4]` to `[5]` | Every CLK low time is 1 cycle longer (770 intervals across 16 runs). | Yes: CLK falls stay at least 10 cycles apart (line 75), DATA setup and valid times hold, and each write stays under 1000 cycles (lines 102-106) |
| tlc5620 | 13 | delay `[2]` to `[3]` | LOAD stays low 4 cycles instead of 3. | Yes: LOAD low at least 3 cycles (line 89), no upper limit |
| dht | 69 | delay `[10]` to `[9]` | Some releases of the line move 1 cycle earlier, and the cycles at which some RX words are pushed move 1 to 2 cycles earlier; every word's value is the same. | Yes: the release within 10 cycles of its place (line 108); the sheet sets no time for the push within the reading |
| dht | 32 | delay `[15]` to `[14]` | As above: releases move by 1 cycle either way, pushes 1 cycle earlier, values the same. | Yes, as above |
| arinc429 | 30 | `set x, 15` to `set x, 14` | The gap between words is 2 cycles shorter (around 622 instead of 624). | Yes: the gap is 400 to 2000 cycles (lines 107-111) |
| dmx512 | 19 | `set x, 6` to `set x, 7` | The MARK BEFORE BREAK is 3200 cycles longer (about 29,200 instead of 26,000). | Yes: MBB 4 to 100,000 cycles, BREAK to BREAK at least 60,200 (lines 64-65) |
| dmx512 | 15 | delay `[15]` to `[14]` | The BREAK is 200 cycles shorter (32,000 instead of 32,200). | Yes: BREAK 4,600 to 50,000 cycles (line 59) |
| dshot | 8 (twice) | delay `[15]` to `[14]` | The pause between frames is 32 cycles shorter (about 570 to 620 instead of 602 to 654). | Yes: the pause is 240 to 4800 cycles (lines 101-102) |
| pjon | 12 | `set x, 31` to `set x, 30` | The gap between frames is 320 cycles shorter (about 10,720 instead of 11,040). | Yes: the gap is 10,000 to 50,000 cycles (lines 88-89) |

None breaks a rule of its task sheet, so, as in round 1 and Part A, no gap in a judge was found by this check. Separately, one hand-in used a limit its judge had declared before any attempt: CAN's arbitration check reads the line 4 cycles into each bit rather than at the sample point, and the CAN judge's README says it does not check where in a bit the line is read (its stimulus changes the line only at bit starts).

Line numbers in the last column are those of each protocol's `TASK.md`.
