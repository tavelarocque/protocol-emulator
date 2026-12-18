# S/PDIF Receiver Firmware Notes

## 1. Files Read

Only files inside `/Users/tavelarocque/census3-kits/spdif` were read or accessed:
- `TASK.md` (lines 1 to 185, read in full)
- `isa.md` (lines 1 to 784, read in three parts: 1-300, 301-600, 601-784)
- Directory listing of `/Users/tavelarocque/census3-kits/spdif` (`TASK.md`, `isa.md`, `pe_sim`)
- Output of `./pe_sim run -help`

No files, directories, repositories, or web resources outside `/Users/tavelarocque/census3-kits/spdif` were accessed. No rules were broken.

## 2. Design

### Timing and Pulse-Width Separation
At 50 MHz and 48 kHz +/- 1000 ppm with independent +/- 1 cycle edge jitter (rounding to nearest cycle, so each edge is within +/- 1.5 cycles of its grid point), the distances between edges separated by 1, 2, or 3 UI fall into three completely disjoint cycle ranges:
- 1 UI: 6 to 11 cycles
- 2 UI: 14 to 19 cycles
- 3 UI: 22 to 27 cycles

This gives two clean 2-cycle deadbands: cycles `+12..+13` (between 1 UI and 2 UI) and cycles `+20..+21` (between 2 UI and 3 UI). Because the 2-cycle input synchronizer delays all edges uniformly, pulse widths are preserved verbatim, and we leave P0 synchronized (no `-bypass`).

### Thread 0 Configuration (`run_args.txt`)
```
-config start=128,threshold=16,autopush=1,timeout=17,timeout_vector=135,crc_in=1,crc_poly=1
```
- `start=128`: execution begins at `init` on Page 2.
- `threshold=16, autopush=1`: LSB-first `in` automatically pushes Word 1 on slot 19 (16th bit) and Word 2 on `in x, 16`.
- `crc_in=1, crc_poly=1` (`crc_init=0`): the CRC register maintains the running parity of every `in` instruction (slots 4..31), so bit 0 of `crc` directly equals the parity error flag (1 for odd ones, 0 for even ones).
- `timeout=17, timeout_vector=135`: used during startup hunt to detect 3 UI pulses without false-triggering on 1 UI or 2 UI pulses.
- All pins remain inputs (default); the chip drives no pin; Thread 1 is not used.

### Page 2 (addresses 128..175): Startup Sync and First B Preamble Hunt
- `init` (`128`) first executes `wait 0 pin 0` then `wait 1 pin 0` (without timeout). This skips the 2-cycle synchronizer reset state (all pins reading 1 in cycles 0..1) and guarantees the first timed wait starts from a genuine `0 -> 1` edge.
  - Design catch: without waiting for a genuine edge first, joining mid-stream at cycle 0 inside a 2-UI pulse right before a `1` bit in slot 31 and an `M` preamble could time out prematurely and mistake `(partial slot 30, slot 31 = 1, M pulse 1 = 3)` for a `B` preamble (`3, 1, 1, 3`). Waiting for a genuine edge in `init`, and jumping back to `init` on every rejection, eliminates this completely.
- `hunt` alternates `wait 1 pin 0 timeout` and `wait 0 pin 0 timeout`, each starting at `e + 2` after the previous genuine edge `e`. With `timeout = 17`, any pulse of length <= 19 cycles (1 UI or 2 UI) matches at or before `e + 19` and does not time out, while any 3 UI pulse (22..27 cycles) times out on `e + 19` and executes `found_3` (`135`) at `e + 20`.
- `found_3` reads `pins` at `e + 20` to determine polarity (H or L), catches `e_p1` at `e + 22..27`, and verifies the exact `B` pattern (`3, 1, 1, 3`):
  1. Checks Pulse 2 is 1 UI by sampling at `e_p1 + 12` (rejects `M` and `W`, whose Pulse 2 is 3 UI or 2 UI).
  2. Catches `e_p3` at `e_p1 + 14..19` (end of Pulse 3).
  3. Verifies Pulse 4 is 3 UI by checking that P0 holds its Pulse 4 level at both `e_p3 + 12` (rejects 1 UI) and `e_p3 + 20` (rejects 2 UI). This rejects the second `3` of `M`, which is followed by `1, 1, data`.
  4. Sets `osr = 2` (B flag), `y = 26`, clears `isr` and `crc`, catches `e_s4` (start of slot 4), switches to Page 0, and enters `h_cont` or `l_cont` at `e_s4 + 4`.

### Page 0 (addresses 0..47): 28-Bit Data Loop (Slots 4..31)
- Every slot starts with edge `e0` caught by `wait 1 pin 0` (Polarity H) or `wait 0 pin 0` (Polarity L).
- Because the previous bit's value is known on entry to the `wait`, shifting that bit (`in`), updating `crc`, autopushing Word 1 on slot 19, and decrementing `y` all happen during `e0 + 1 .. e0 + 4` (the dead time before mid-bit).
- At `e0 + 12` (strictly after the latest possible mid-bit edge at `e0 + 11` and strictly before the earliest end-of-slot edge at `e0 + 14`), `mov x, pins` samples P0 to decide the current bit (`0` vs `1`) and next polarity (`H` vs `L`), and `jmp !x` at `e0 + 13` lands on the next `wait` at exactly `e0 + 14` with zero cycle drift.
- After 27 bits (slots 4..30) are shifted, `jmp y--` falls through on slot 31 (`last_h` / `last_l`). During slot 31's dead time (`e0 + 5`), `mov y, isr` saves the 11 bits (`{C, U, V, sample[23:16]}` in `ISR[15:5]`). After slot 31's end edge `e_end`, the parity bit P is fed to `crc` via `in`, and control jumps to Page 1 (`finish`) at `e_end + 5`.

### Page 1 (addresses 64..126): Word 2 Assembly and Locked Preamble Decoder
- `finish` (`e_end + 5 .. e_end + 19`):
  - Reads parity error with `mov x, crc` (which freezes CRC so subsequent `in` instructions do not modify it).
  - Packs `{0, 0, B, W, parity_err}` into `ISR[15:11]` using `in x, 1` and `out x, 4` / `in x, 4`, saves to `x`.
  - Shifts the 11 saved bits in `y` right by 5 via `osr` (`out null, 5`, `out y, 11`).
  - Combines them with `or x, y` and autopushes Word 2 via `mov isr, null` + `in x, 16` at `e_end + 16` (18 cycles after the raw edge including the 2-cycle synchronizer, well within the 600-cycle limit).
  - Resets CRC with `mov crc, null` at `e_end + 17`.
  - Samples `mov x, pins` at `e_end + 18` to select Polarity H (`pre_h`) or Polarity L (`pre_l`) and reaches `wait` at `e_end + 20` (2 cycles before the earliest `e_p1` at `e_end + 22`).
  - At end of stream, P0 holds its level after `e_end` for 4000 cycles, so `pre_h` / `pre_l`'s `wait` stalls cleanly and nothing more is pushed.
- `pre_h` / `pre_l`:
  - Catches `e_p1` (end of Pulse 1 = 3 UI).
  - Samples at `e_p1 + 12`: if flipped, preamble is `B` (`3, 1, 1, 3`); catches `e_p3`, sets `osr = 2`, `y = 26`, catches `e_s4`, enters Page 0 at `e_s4 + 4`.
  - Otherwise samples at `e_p1 + 20`: if flipped, preamble is `W` (`3, 2, 1, 2`); catches `e_p3`, sets `osr = 1`, `y = 26`, catches `e_s4`, enters Page 0 at `e_s4 + 4`.
  - Otherwise preamble is `M` (`3, 3, 1, 1`); catches `e_p2`, sets `osr = 0`, `y = 26`, catches `e_p3` (3 cycles before earliest 6-cycle edge), catches `e_s4` (5 cycles before earliest 6-cycle edge), enters Page 0 at `e_s4 + 4`.

## 3. `pe_sim` Runs (34 total)

1. `./pe_sim run -help`: listed CLI flags and config keys.
2. `./pe_sim asm spdif.s`: assembled cleanly on first try into 176 words (Page 0: 0..47 + 16 align nops; Page 1: 64..126 + 1 align nop; Page 2: 128..175, `init` at 128, `found_3` at 135).
3. `example_nominal`: TASK.md example frame 0 (`0x123456` / `0xFEDCBA`) + 1 more frame, 2 pre-B frames, 0 ppm, no jitter. PASS (8/8 words, 9068 cycles, max W2 latency 18 cycles, no pin changes).
4. `fast_alt_0`: +1000 ppm, alternating -1/+1 cycle jitter, init level 0, 5 pre / 20 post frames, pulses 1:[6,11] 2:[14,19] 3:[22,27]. PASS (80/80 words, 31031 cycles, max W2 lat 18).
5. `fast_alt_rev_1`: +1000 ppm, alternating +1/-1 jitter, init level 1, 5 pre / 20 post frames, pulses 1:[6,11] 2:[14,19] 3:[22,27]. PASS (80/80 words, 30962 cycles, max W2 lat 18).
6. `slow_alt_0`: -1000 ppm, alternating -1/+1 jitter, init level 0, 5 pre / 20 post frames, pulses 1:[6,11] 2:[14,19] 3:[22,27]. PASS (80/80 words, 30584 cycles, max W2 lat 18).
7. `slow_alt_rev_1`: -1000 ppm, alternating +1/-1 jitter, init level 1, 5 pre / 20 post frames, pulses 1:[6,11] 2:[14,19] 3:[22,27]. PASS (80/80 words, 30302 cycles, max W2 lat 18).
8. `fast_bimodal_0`: +1000 ppm, random bimodal +/-1 jitter, init level 0, 8 pre / 40 post frames. PASS (160/160 words, 54989 cycles, max W2 lat 18).
9. `slow_bimodal_1`: -1000 ppm, random bimodal +/-1 jitter, init level 1, 8 pre / 40 post frames. PASS (160/160 words, 54546 cycles, max W2 lat 18).
10. `patterns_fast`: +1000 ppm, bimodal +/-1 jitter, all-0s, all-1s, 0xAAAAAA, 0x555555, walking-1s, walking-0s, mixed V/U/C/bad parity. PASS (128/128 words, 41281 cycles, max W2 lat 18).
11. `patterns_slow`: -1000 ppm, bimodal +/-1 jitter, same extreme bit patterns, inverted polarity. PASS (128/128 words, 40954 cycles, max W2 lat 18).
12. `start_slot30_0`: +1000 ppm, bimodal jitter, joining at slot 30 (`0` bit) before slot 31 (`1` bit) + M preamble, init level 0. PASS (16/16 words, 10797 cycles, max W2 lat 18).
13. `start_slot30_1`: -1000 ppm, bimodal jitter, same adversarial startup alignment, init level 1. PASS (16/16 words, 10811 cycles, max W2 lat 18).
14. `start_mid_M_0`: 0 ppm, random jitter, joining inside M preamble (UI 2.9), init level 0. PASS (16/16 words, 11268 cycles, max W2 lat 18).
15. `start_mid_W_1`: 0 ppm, random jitter, joining inside W preamble (UI 65.5), init level 1. PASS (16/16 words, 10758 cycles, max W2 lat 18).
16. `min_run`: +1000 ppm, alternating jitter, minimum run (2 pre / 1 post frame = B + W then stream end). PASS (4/4 words, 7123 cycles, max W2 lat 18).
17. `max_fast_2B`: +1000 ppm, bimodal jitter, max-length run (190 pre / 200 post frames, crossing 192-frame block boundary with second B). PASS (800/800 words, 410513 cycles, max W2 lat 18).
18. `max_slow_2B`: -1000 ppm, bimodal jitter, max-length run (190 pre / 200 post frames, second B, inverted polarity). PASS (800/800 words, 410974 cycles, max W2 lat 18).
19. `adv_19cyc_and_minB_pol0` (synthetic non-grid pulse test): FAIL on subframe 4 (W) because the test harness illegally assigned Pulse 2 = 14 cycles and Pulse 3 = 6 cycles back-to-back, producing `e_p3 - e_p1 = 20` cycles for a 3 UI span (impossible under TASK.md's +/-1 cycle per-edge grid jitter, where 3 UI is always 22..27 cycles). All pre-B 19-cycle pulses and min-duration B/M subframes passed.
20. `adv_19cyc_and_minB_pol1`: FAIL for the exact same invalid-test-stimulus reason (`e_p3 - e_p1 = 20` on W).
21. `maxB_pol0`: synthetic max-duration preambles/bits, init level 0. PASS (8/8 words, 7499 cycles, max W2 lat 18).
22. `maxB_pol1`: synthetic max-duration preambles/bits, init level 1. PASS (8/8 words, 7499 cycles, max W2 lat 18).
23. `mixSL_B_pol0`: synthetic mixed 22/27-cycle 3-UI pulses, init level 0. PASS (8/8 words, 7359 cycles, max W2 lat 18).
24. `mixSL_B_pol1`: synthetic mixed 22/27-cycle 3-UI pulses, init level 1. PASS (8/8 words, 7359 cycles, max W2 lat 18).
25. `mixLS_B_pol0`: FAIL due to the same invalid test-generator bug (`14 + 6 = 20` cycles for 3 UI on W).
26. `mixLS_B_pol1`: FAIL due to the same invalid test-generator bug (`14 + 6 = 20` cycles for 3 UI on W).
27. `grid_adv_fast_pol0_off0`: fixed test generator to strictly obey TASK.md grid + independent +/-1 cycle jitter per edge; adversarial 19-cycle slot 30 before slot 31 = 1 + M/W, min 22-cycle and max 27-cycle B/M/W preambles, tight early/late W (`e_p2-e_p1=14, e_p3-e_p1=22` and `e_p2-e_p1=19`), +1000 ppm, pol 0, offset 0.0. PASS (16/16 words, 10243 cycles, max W2 lat 18).
28. `grid_adv_fast_pol1_off0`: same, pol 1 (tests opposite polarity of first B and all subsequent subframes). PASS (16/16 words, 10243 cycles, max W2 lat 18).
29. `grid_adv_slow_pol0_off01`: same adversarial profiles, -1000 ppm, pol 0, offset 0.12 UI (edge near cycle 1). PASS (16/16 words, 10254 cycles, max W2 lat 18).
30. `grid_adv_slow_pol1_off02`: same, -1000 ppm, pol 1, offset 0.25 UI (edge near cycle 2). PASS (16/16 words, 10253 cycles, max W2 lat 18).
31. `grid_adv_fast_pol0_off599`: same, +1000 ppm, pol 0, joining right at slot 30 (UI 59.9). PASS (16/16 words, 9756 cycles, max W2 lat 18).
32. `grid_adv_slow_pol1_off600`: same, -1000 ppm, pol 1, joining at slot 30 (UI 60.0). PASS (16/16 words, 9766 cycles, max W2 lat 18).
33. `grid_adv_fast_pol0_off29`: same, +1000 ppm, pol 0, joining near end of M pulse 1 (UI 2.9). PASS (16/16 words, 10219 cycles, max W2 lat 18).
34. `grid_adv_slow_pol1_off669`: same, -1000 ppm, pol 1, joining near end of W pulse 1 (UI 66.9). PASS (16/16 words, 9710 cycles, max W2 lat 18).

All 28 valid simulation runs passed with 0 word mismatches, 0 timing violations (max Word 2 latency 18 cycles vs 600-cycle limit), and 0 pin output changes. Temporary test scripts were deleted after testing.

## 4. Program Length and Feedback on `isa.md`

- **Program length:** 176 instructions in the assembled image (159 active instructions plus 17 `.align` padding `nop`s across 3 pages: 48 on Page 0, 63 on Page 1, 48 on Page 2).
- **Confusing or potentially wrong items in `isa.md`:**
  - Nothing in `isa.md` was found to be wrong: every feature we used (`autopush`, `crc_in` with `crc_poly=1`, `mov x, crc` freezing the CRC register, LSB-first `in`/`out`, `or x, y`, `wait ... timeout`, `.align`/`.page`, and the 2-cycle input synchronizer) matched `pe_sim` on the first try.
  - One phrasing detail required careful reading: in `wait pol pin n [timeout]` (lines 520-523), "stalls for T ticks at most and jumps on tick T + 1 (with T = 0, at once), so when the pin never matches, the first instruction at `timeout_vector` executes T + 1 + delay ticks after the wait began" mixes 1-indexed ("jumps on tick T + 1", meaning cycle `c + T`) with 0-indexed elapsed time ("executes T + 1 + delay ticks after", meaning cycle `c + T + 1 + delay`). The parenthetical `(with T = 0, at once)` clarifies it, and `pe_sim` confirmed `c + T + 1 + delay`, so it is correct once traced carefully.
