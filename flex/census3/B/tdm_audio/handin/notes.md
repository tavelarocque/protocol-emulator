# TDM Audio Receiver Firmware Notes

## 1. Files Read

All reads and writes stayed strictly inside `/Users/tavelarocque/census3-kits/tdm_audio`.

- Read `TASK.md` in full (lines 1-239).
- Read `isa.md` in full in three parts (lines 1-300, 301-600, 601-784).
- Listed `/Users/tavelarocque/census3-kits/tdm_audio` (`TASK.md`, `isa.md`, `pe_sim`).
- Created a temporary test harness `_test_tdm.py` (plus temporary `_tmp_tx.txt` and `_tmp_stim.txt`) inside `/Users/tavelarocque/census3-kits/tdm_audio` to run `pe_sim` tests, and deleted them before hand-in.
- No rules were broken.

## 2. Design

### Threading and Configuration

- Uses Thread 0 only (`tdm_audio.s`); Thread 1 is unused.
- Pins P0 (BCLK), P1 (FS), and P2 (DATA) remain inputs (default mode, no `-mode` flag).
- Input synchronisers remain enabled (no `-bypass` flag). All three pins pass through identical 2-cycle synchronisers, so a BCLK rising edge at wire cycle `r` is seen at cycle `r + 2`, and DATA/FS hold their sampled values through at least `r + 7` (even at 3.072 MHz with 40% duty cycle, where high time is at least 6 cycles).
- `run_args.txt`: `-config in_base=2,in_msb_first=1,threshold=16`
  - `in_base=2`: `in pins, 1` samples DATA (P2).
  - `in_msb_first=1`: shifts ISR left, placing the first (MSB) bit in bit 15 and the 16th (LSB) bit in bit 0.
  - `threshold=16` (with `autopush=0`): `jmp !isrf` loops cleanly for exactly 16 bits without consuming X or Y.

### Register Usage and Startup

- On startup (cycles 0-4):
  1. `pull` loads host slot count `N` (1..8) into OSR.
  2. `mov x, osr`, `jmp x-- init_done`, `mov osr, x` stores `N - 1` (0..7) permanently in OSR (reading OSR via `mov y, osr` leaves OSR intact).
  3. `set y, 2` puts the bit mask for P1 (FS = bit 1) into Y.
- Because setup takes 5 cycles (cycles 0-4), the first pin wait (`wait 0 pin 0`) executes at cycle 5, safely past cycles 0-1 where the reset state of the 2-cycle input synchronisers reads high. Since FS stays low for at least 2 rising edges and does not rise before cycle 200, startup always locks cleanly before the first frame.

### Frame Sync State Machine

In TDM format, a frame starts on the bit after FS transitions `0 -> 1` on consecutive BCLK rising edges. FS stays high for `W` bits (`1 <= W <= 16M - 1`). Because `N` may equal `M`, FS can transition `0 -> 1` on bit 15 (the 16th and final bit) of slot `N` itself. Conversely, if `N < M` and `W > 16N`, FS is still high on bit 15 of slot `N` and must fall to 0 before the next frame's rising edge.

Checking FS on the last two bits of slot `N` (bit 14 = `FS_15`, bit 15 = `FS_16`) uniquely determines the next state for all `M in 1..8`, `N in 1..M`, `W in 1..16M-1`:

- `(FS_15=0, FS_16=1)`: FS just rose `0 -> 1` on the last bit of slot `N` (only possible when `N == M` and another frame follows). Jump straight to `frame_start` so the very next BCLK rising edge is slot 1, bit 0 of the next frame.
- `(FS_15=0, FS_16=0)` or `(FS_15=1, FS_16=0)`: FS is already 0 at the end of slot `N`. Jump to `wfh_loop` to wait for a BCLK rising edge with `FS == 1`.
- `(FS_15=1, FS_16=1)`: FS is still high from the current frame (`N < M`). Jump to `wfl_loop` to wait for a BCLK rising edge with `FS == 0`, then proceed to `wfh_loop` to wait for `FS == 1`.

Slots `1 .. N - 1` do not need to inspect FS; they run a 4-cycle bit loop (`wait 0 pin 0`, `wait 1 pin 0`, `in pins, 1`, `jmp !isrf`) followed by `push` and `jmp y-- slot_loop`. Slot `N` (`last_slot`) shifts bits 0..13 with `set x, 13` / `jmp x-- ls_14`, shifts bit 14 while sampling `FS_15` (`mov x, pins`, `and x, y`, `jmp !x bit15_fs0`), and shifts bit 15 while sampling `FS_16` and pushing slot `N`.

If the stream stops mid-slot (or after FS rises with 0 bits into the next frame), BCLK falls once more and stays low, so `wait 1 pin 0` stalls cleanly and no incomplete slot is pushed.

### Timing Margin Analysis

At the maximum bit clock `f = 3.072 MHz` (`T = 16.276` cycles):
- Minimum BCLK period between rising edges: `floor(16.276) = 16` cycles.
- Minimum high or low phase (40% to 60% duty): `floor(0.4 * 16.276) = 6` cycles.
- Let `c = r + 2` be the cycle `wait 1 pin 0` completes.
  - Sampling (`in pins, 1` and `mov x, pins`) runs at `c + 1` and `c + 2`. DATA and FS are guaranteed stable from `t_fall + 4 <= c - 2` until `t_fall_next + 1 >= c + 5`, giving at least 3 cycles of hold margin.
  - Every path has `wait 0 pin 0` immediately followed by `wait 1 pin 0`, with at most `m = 9` work cycles between `wait 1 pin 0` and `wait 0 pin 0` (worst case: `bit15_fs0` -> `frame_start` -> `last_slot` -> `ls_14` when `N = 1`). Since a 16-cycle period allows up to `m = 14`, every path has at least 5 cycles of period margin.
  - Every `push` executes at `c + 3 = r + 5` (5 cycles after the slot's last rising edge, well inside `[0, floor(16T)]`).

## 3. `pe_sim` Runs (40 Total)

Every simulation run below passed `-tx`, `-tx1`, `-stimulus`, `-cycles` (matching `TASK.md`), and `-config in_base=2,in_msb_first=1,threshold=16`, and checked output words and latencies against an independent rising-edge TDM reference decoder plus verified `pins` only emitted `pins 0 ff`.

1. `./pe_sim asm tdm_audio.s | wc -l`: assembled cleanly with 52 instructions.
2. `./pe_sim asm tdm_audio.s | head -n 5`: printed first 5 words (`8100`, `a020`, `0083`, `a100`, `c102`).
3. `./pe_sim run tdm_audio.s -help`: verified CLI flag names and config key names.
4. `TASK example N=1` (2 MHz, 60% duty, delay 0, M=2, N=1, W=1, 2 frames): PASS, 2 words (`0xA501`, `0x8000`), latency 5..5 / 400, 2625 cycles.
5. `TASK example N=2` (2 MHz, 60% duty, delay 0, M=2, N=2, W=1, 2 frames): PASS, 4 words (`0xA501`, `0x3C69`, `0x8000`, `0x0FFF`), latency 5..5 / 400, 2625 cycles.
6. `3.072MHz 40% d0 M1 N1 W1` (6 frames): PASS, 6 words, latency 5..5 / 260, 2451 cycles.
7. `3.072MHz 40% d2 M1 N1 W15` (max FS width `16M-1`, 6 frames): PASS, 6 words, latency 5..5 / 260, 2451 cycles.
8. `3.072MHz 60% d0 M1 N1 W1` (shortest low phase, 6 frames): PASS, 6 words, latency 5..5 / 260, 2451 cycles.
9. `3.072MHz 60% d2 M1 N1 W15` (6 frames): PASS, 6 words, latency 5..5 / 260, 2451 cycles.
10. `3.072MHz 40% d0 M2 N1 W16` (FS falls on bit 15 of slot 1, 6 frames): PASS, 6 words, latency 5..5 / 260, 4046 cycles.
11. `3.072MHz 40% d2 M2 N1 W17` (FS stays high past slot 1, 6 frames): PASS, 6 words, latency 5..5 / 260, 4048 cycles.
12. `3.072MHz 60% d0 M2 N1 W31` (FS falls on bit 30, rises on bit 31, 6 frames): PASS, 6 words, latency 5..5 / 260, 4046 cycles.
13. `3.072MHz 40% d2 M8 N8 W1` (max slots, 6 frames): PASS, 48 words, latency 5..5 / 260, 13423 cycles.
14. `3.072MHz 60% d0 M8 N8 W127` (max slots and max W, 6 frames): PASS, 48 words, latency 5..5 / 260, 13421 cycles.
15. `3.072MHz 50% d1 M8 N4 W64` (square wave FS, `W == 16N`, 6 frames): PASS, 24 words, latency 5..5 / 260, 13504 cycles.
16. `3.072MHz 50% d1 M8 N4 W65` (`W == 16N + 1`, 6 frames): PASS, 24 words, latency 5..5 / 260, 13504 cycles.
17. `512kHz 40% d2 M4 N3 W1 pre2` (min frequency, early first rising edge): PASS, 9 words, latency 5..5 / 1562, 21049 cycles.
18. `512kHz 60% d0 M8 N8 W127` (min frequency, max slots and W): PASS, 24 words, latency 5..5 / 1562, 39854 cycles.
19. `Partial 0 bits M2 N2 W1` (FS rises then stream stops before bit 0): PASS, 4 words, latency 5..5 / 260, 1963 cycles.
20. `Partial 15 bits M4 N2 W1` (stops 1 bit short of slot 1): PASS, 4 words, latency 5..5 / 260, 3251 cycles.
21. `Partial 16 bits M4 N2 W32` (slot 1 complete, slot 2 empty): PASS, 5 words, latency 5..5 / 260, 3266 cycles.
22. `Partial 31 bits M4 N2 W40` (slot 1 complete, slot 2 15 bits): PASS, 5 words, latency 5..5 / 260, 3511 cycles.
23. `Partial 32 bits M4 N2 W40` (slots 1-2 complete, FS still high on stop): PASS, 6 words, latency 5..5 / 260, 3526 cycles.
24. `Partial 47 bits M4 N2 W63` (stops mid-slot 3, N=2): PASS, 6 words, latency 5..5 / 260, 3772 cycles.
25. `2.8224MHz pre159 M5 N3 W20` (159 pre-bits, 1 whole + 17-bit partial frame): PASS, 4 words, latency 5..5 / 283, 5239 cycles.
26. `3.072MHz rise@1 60% d2 M3 N3` (first BCLK rise at cycle 1, 4 whole + 33-bit partial): PASS, 14 words, latency 5..5 / 260, 4578 cycles.
27. `3.072MHz rand-d noisy-pre M6 N5 W80` (random pre-frame DATA and independent 0..2 cycle FS/DATA delays): PASS, 30 words, latency 5..5 / 260, 10296 cycles.
28. `Partial 14 bits M1 N1 W1` (stops right after `ls_14` loop): PASS, 3 words, latency 5..5 / 260, 1931 cycles.
29. `Partial 15 bits M1 N1 W1` (stops after bit 14 of `last_slot`, `FS_15=0`): PASS, 3 words, latency 5..5 / 260, 1947 cycles.
30. `Partial 15 bits M2 N1 W20` (stops after bit 14 of `last_slot`, `FS_15=1`): PASS, 3 words, latency 5..5 / 260, 2728 cycles.
31. `Partial 16 bits M2 N1 W16` (stops after bit 15 of `last_slot`, `FS_15=1, FS_16=0`): PASS, 4 words, latency 5..5 / 260, 2744 cycles.
32. `Partial 16 bits M2 N1 W25` (stops after bit 15 of `last_slot`, `FS_15=1, FS_16=1`): PASS, 4 words, latency 5..5 / 260, 2744 cycles.
33. `Partial 1 bit M3 N3 W10` (1.536 MHz, stops after 1 bit into next frame): PASS, 6 words, latency 5..5 / 520, 4437 cycles.
34. `Partial 47 bits M3 N3 W47` (2.048 MHz, stops at `16M-1` bits): PASS, 8 words, latency 5..5 / 390, 4600 cycles.
35. `Partial 0 bits M5 N2 W79` (N < M, FS rises at end of frame then stops): PASS, 8 words, latency 5..5 / 260, 6130 cycles.
36. `512kHz pre=2 FS@~201 M7 N7 W50` (minimum 2 FS=0 rising edges before FS=1): PASS, 14 words, latency 5..5 / 1562, 24078 cycles.
37. `512kHz ~92k cyc M8 N6 W97` (6 frames + 100-bit partial, 150 pre-bits, 101475 cycles): PASS, 42 words, latency 5..5 / 1562, 101475 cycles.
38. `1 frame M1 N1 W1 0xFFFF` (768 kHz, single frame): PASS, 1 word, latency 5..5 / 1041, 2874 cycles.
39. `1 frame M8 N8 W127 edge-vals` (3.072 MHz, `0x0000`, `0xFFFF`, `0x8000`, `0x0001`, `0x7FFF`, `0xFFFE`, `0x5555`, `0xAAAA`): PASS, 8 words, latency 5..5 / 260, 3005 cycles.
40. `3.072MHz 60% d2 M7 N7 W111 p111` (6 frames + 111-bit partial): PASS, 48 words, latency 5..5 / 260, 13828 cycles.

## 4. Program Length

- `tdm_audio.s`: **52 instructions** (fits in a single 64-word page, Thread 0 only).

## 5. Feedback on the Chip and `isa.md`

- Nothing in `isa.md` appeared wrong or disagreed with `pe_sim`; all 40 runs matched the documented cycle semantics to the exact cycle.
- Minor points that could be clearer in `isa.md`:
  1. **No `jmp pin` instruction**: The top comparison table contrasts the core with RP2040 PIO but does not note the absence of `jmp pin`. Branching on a pin takes `mov x, pins` + `and x, y` (v2.4) + `jmp !x`, which is clean and fast, so noting it in the comparison table would help PIO-familiar programmers.
  2. **Synchroniser reset state vs `pe_sim run` cycle 0**: `isa.md` documents that synchronised inputs read high during cycles 0 and 1 after reset, and separately documents that `pe_sim run` starts threads at cycle 0. A brief reminder in the `pe_sim run` section would make that startup hazard harder to overlook.
  3. **`push` clearing the ISR**: Line 571 states `push` "clears the ISR" without explicitly stating whether both the 16-bit value and the shift count are zeroed (whereas lines 599-600 explicitly specify the shift count behavior for `mov` to `isr`).
