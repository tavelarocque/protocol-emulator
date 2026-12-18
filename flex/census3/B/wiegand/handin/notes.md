# Wiegand Receiver Firmware Notes

## Files Read

All reads were strictly inside `/Users/tavelarocque/census3-kits/wiegand`:
1. `TASK.md` (lines 1 to 213, full file)
2. `isa.md` (lines 1 to 784, read in three parts: 1-300, 301-600, 601-784)
3. Directory listing (`ls -la`) of `/Users/tavelarocque/census3-kits/wiegand`, confirming only `TASK.md`, `isa.md`, and `pe_sim` were present.

No files, directories, repositories, or web resources outside the folder were accessed. No rules were broken.

## Design

### Configuration (`run_args.txt`)
```
-config threshold=16,in_msb_first=1,crc_in=1,crc_poly=1,crc_init=0
```
- Single thread (thread 0 only; no thread 1 needed).
- P0 (DATA0) and P1 (DATA1) remain default inputs; P2..P7 remain default inputs (read 0 after the 2-cycle reset synchroniser settles).
- `in_msb_first=1`, `threshold=16`, `autopush=0`: shifting in bits one at a time puts the first bit highest; `push` right-justifies the exact count shifted in (16 bits for Word 1 and 34-bit Word 2, 8 bits for 26-bit Word 2, 3 bits for Word 3).
- `out_msb_first=0` (default), `autopull=0` (default): `OSR` is used as a 16-bit scratch register whose low bits can be shifted out LSB-first via `out y, 1` without stalling or affecting CRC.
- `crc_in=1, crc_poly=1, crc_init=0`: bit 0 of the CRC register automatically tracks the XOR parity of all bits shifted by `in`, with bits 31..1 always 0.

### Pulse Detection Without Clobbering `Y`
Because both lines idle high and P2..P7 read 0 (after a startup `nop [2]` lets the 2-cycle reset synchroniser settle), `mov x, pins` produces:
- `3` when idle (P0=1, P1=1)
- `2` during a 0-bit pulse (P0=0, P1=1)
- `1` during a 1-bit pulse (P0=1, P1=0)

A 4-cycle polling loop decrements `X` via three `jmp x--` instructions without touching `Y` or `OSR`:
- `X = 3` jumps all three times back to the poll start (4 cycles/iter).
- `X = 1` falls through the second `jmp x--` with `X = 0xFFFF` (bit 0 = 1), executes `wait 1 pin 1` to wait for the pulse to end, and shifts `1` via `in x, 1`.
- `X = 2` falls through the third `jmp x--`, executes `wait 1 pin 0` to wait for the pulse to end, and shifts `0` via `in null, 1`.

Every pulse is at least 20 cycles wide, so 4-cycle and 5-cycle polling loops sample every pulse at least 4 times. Every inter-pulse gap (rise to next fall) is at least 100 cycles (200 us min interval minus 100 us max width), while the worst-case overhead between pulses in firmware is 16 cycles.

### Frame Partitioning and Parity
A 26-bit or 34-bit frame is partitioned into five segments so parity is tracked incrementally before the frame length is known:
- Segment A (bits 1..13, 13 bits): shifted into ISR and CRC. At bit 13, `pA = XOR(bits 1..13)` is read from `crc` into `osr`, and `crc` is reset.
- Segment B (bits 14..17, 4 bits): shifted into ISR and CRC. Because 17 total bits have entered the 16-bit ISR with `autopush=0`, bit 1 shifts off the top and ISR holds exact bits 2..17 (count = 16). `push` immediately emits Word 1 (valid because it is after the first pulse and well before the 40 ms deadline). `pB = XOR(bits 14..17)` is read from `crc` (also freezing CRC).
- Packing into `OSR`: with ISR now empty, we shift `(19 << 8) | (pA << 2) | (pB << 1) | 0` into ISR, copy it to `OSR`, clear ISR, and reset CRC. The upper constant `19 << 8 = 4864` serves as the ~24.3 ms timeout counter for bit 27 while bits 2..0 hold `(pA, pB, b26)`.
- Segment C (bits 18..25, 8 bits): shifted into ISR (count = 8) and CRC (`pC = XOR(bits 18..25)`).
- Bit 26: received without calling `in` (so ISR still holds bits 18..25 and CRC still holds `pC`), then ORed into bit 0 of `Y = OSR` and written back to `OSR`. `Y` now holds `4864..4871`.
- Bit 27 timed poll (Page 1, reached via `set page, 1` and `jmp b27_poll` before `.align`): each idle iteration takes 5 cycles, so `Y = 4864..4871` expires after 24,325 to 24,360 cycles (24.345 to 24.460 ms after bit 26 began). This exceeds the 20 ms maximum intra-frame interval by >4.3 ms and stays >15.5 ms inside the 40 ms push deadline and >25.5 ms before the earliest 50 ms next frame.
  - On timeout (26-bit frame): `push` emits Word 2 (bits 18..25 right-justified in bits 7..0). Then `trail_err = 1 ^ pC ^ b26 ^ pB` and `lead_err = pA` are computed from `crc` and LSB-first `out` of `OSR`, shifted into ISR with format bit `0`, and pushed as Word 3.
  - On pulse (34-bit frame): `b26` is extracted from `OSR` bit 0 and both `b26` and `b27` are shifted into ISR (count = 10) and CRC. Segment E receives bits 28..33 (6 bits, count = 16) and pushes Word 2 (bits 18..33). Bit 34 is shifted into CRC, ISR is cleared, and `trail_err = 1 ^ XOR(bits 18..34)` and `lead_err = pA ^ pB` are shifted into ISR with format bit `1` and pushed as Word 3.
- Shared `finish_frame` pushes Word 3, executes `set page, 0`, and jumps back to `frame_start`.

### Design-Time Mistake Caught Before Coding
While tracing the OSR packing step after Word 1 on paper, I initially placed `in y, 5` / `in null, 5` before `mov x, crc`. With `crc_in=1`, those `in` instructions would have corrupted `pB` in the CRC register. Moving `mov x, crc` to the start of the packing sequence fixed this (and froze the CRC until `mov crc, null` at the end of packing). No bugs occurred during simulation.

## `pe_sim` Runs

Temporary Python scripts (`_test_wiegand.py`, `_test_wiegand2.py`) and stimulus file (`_stim.txt`) were created inside the folder to run the test suite and removed after testing finished.

1. `./pe_sim run -help`: verified exact CLI flags (`-config`, `-stimulus`, `-cycles`, etc.).
2. `./pe_sim asm wiegand.s`: assembled cleanly on the first attempt to 125 words (addresses 0..124; word 63 is the `.align` padding `nop`).
3. `./pe_sim run wiegand.s` (`task_examples`): 3 frames (26-bit `0x413039` good parity, 26-bit `0x413039` bad trailing parity, 34-bit `0x12345678` good parity), 356,000 cycles. PASS; last words at +24403 us, +24397 us, +66 us after last pulse.
4. `./pe_sim run wiegand.s` (`parity_26`): 4 frames of 26-bit covering all 4 parity error combinations (`0x000000`, `0xFFFFFF`, `0xAAAAAA`, `0x555555`), 312,000 cycles. PASS.
5. `./pe_sim run wiegand.s` (`parity_34`): 4 frames of 34-bit covering all 4 parity error combinations (`0x00000000`, `0xFFFFFFFF`, `0xAAAAAAAA`, `0x55555555`), 392,000 cycles. PASS.
6. `./pe_sim run wiegand.s` (`fast_20us_200us`): 4 mixed frames at minimum pulse width (20 us), minimum interval (200 us), minimum gap (50 ms), minimum initial delay (2 ms), 235,200 cycles. PASS.
7. `./pe_sim run wiegand.s` (`tight_100us_200us`): 4 mixed frames at maximum pulse width (100 us) and minimum interval (200 us, only 100 us high between pulses), 235,200 cycles. PASS.
8. `./pe_sim run wiegand.s` (`slow_20us_20ms`): 2 frames (34-bit then 26-bit) at 20 us width and maximum 20 ms interval, 1,320,000 cycles. PASS (confirmed 34-bit frame does not time out at 20 ms between bits 26 and 27).
9. `./pe_sim run wiegand.s` (`slow_100us_20ms_150ms`): 2 frames at 100 us width, 20 ms interval, 150 ms inter-frame gap, 1,420,000 cycles. PASS.
10. `./pe_sim run wiegand.s` (`random_mixed_6frames`): 6 frames (26/34 mix) with per-bit randomized widths (20..100 us), intervals (200..20000 us), and parity flips, 1,998,539 cycles. PASS.
11. `./pe_sim run wiegand.s` (`boundary_bits_26`): 6 frames of 26-bit testing single-bit patterns at boundaries (bits 2, 13, 14, 17, 18, 25), 390,000 cycles. PASS.
12. `./pe_sim run wiegand.s` (`boundary_bits_34`): 6 frames of 34-bit testing single-bit patterns at boundaries (bits 2, 13, 14, 17, 18, 26), 414,000 cycles. PASS.
13. `./pe_sim run wiegand.s` (`boundary_bits_34_part2`): 5 frames of 34-bit at 20 us / 20 ms testing bits 25, 27, 28, 33, and (26+27), 3,565,000 cycles. PASS.
14. `./pe_sim run wiegand.s` (`single_26_example`): single 26-bit `0x413039` frame, 120,000 cycles. PASS.
15. `./pe_sim run wiegand.s` (`single_34_example`): single 34-bit `0x12345678` frame, 136,000 cycles. PASS.
16. `./pe_sim run wiegand.s` (`phase_sweep_20us`): 4 mixed frames sweeping pulse intervals mod 4 and mod 5 (200..204 us and 19996..20000 us) with 20 us pulses and odd start offset 2003, 1,383,603 cycles. PASS.
17. `./pe_sim run wiegand.s` (`all_pA_pB_b26_26bit_part1`): 4 of 8 combinations of `(pA, pB, b26)` at 100 us / 20 ms verifying `Y = 4864..4867`, 2,212,000 cycles. PASS.
18. `./pe_sim run wiegand.s` (`all_pA_pB_b26_26bit_part2`): remaining 4 of 8 combinations of `(pA, pB, b26)` at 100 us / 20 ms verifying `Y = 4868..4871`, 2,212,000 cycles. PASS.
19. `./pe_sim run wiegand.s` (`random_stress_1`): 6 randomized mixed frames with extreme timing corners and random parity errors, 2,346,618 cycles. PASS.
20. `./pe_sim run wiegand.s` (`random_stress_2`): 6 more randomized mixed frames, 2,199,340 cycles. PASS.
21. Direct CLI run (`./pe_sim run wiegand.s -stimulus _stim.txt -cycles 120000 $(cat run_args.txt)`) on the exact 26-bit `0x413039` example from `TASK.md`: printed `pins 0 ff`, `rx 42055 16688` (0x4130), `rx 84390 57` (0x0039), `rx 84403 0` (0x0000).

Total `pe_sim` runs: 21 (all tests passed, zero failures).

## Program Length

125 words assembled (124 instructions plus 1 padding `nop` inserted by `.align` at word 63).

## Notes on the Chip and `isa.md`

- Nothing in `isa.md` appeared wrong or disagreed with `pe_sim`. Every subtle feature we relied on (17-bit shift overflow in ISR with `in_msb_first=1`, right-justified `push` for 3/8/16 bits, `crc_poly=1` parity mode with `crc_in=1`, freeze-on-read of `crc`, v2.4 `xor`/`or`, and `.align` page tracking) matched the prose specification exactly.
- Minor points that took extra care when reading `isa.md`:
  - `.align` updates the assembler's assumed `PAGE` to the new page, whereas falling through the padding `nop`s in hardware does not change `PAGE`. Emitting `set page, 1` before `.align` is required, and it is easy at first glance to conflate the assembler directive with a hardware page change.
  - Because `wait` only watches a single pin and there is no `call`/`ret` or immediate wider than 5 bits, detecting pulses on either of two pins (DATA0/DATA1) required polling `mov x, pins` in duplicated loops and building the ~24.3 ms timeout constant via ISR shifts into `OSR`. The chip still handled the protocol cleanly in a single thread.
