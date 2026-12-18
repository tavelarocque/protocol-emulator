# Notes: PS/2 host receiver firmware

## Files read

All files read were strictly inside `/Users/tavelarocque/census3-kits/ps2`:
- `TASK.md` (lines 1-170, full file)
- `isa.md` (read in three parts: lines 1-300, 301-600, 601-784, full file)

No files, directories, repositories, or external resources outside this folder were accessed. No rules were broken.

## Design

### Protocol and timing overview
- P0 is PS/2 CLOCK (input), P1 is PS/2 DATA (input), and P2..P7 read 0. Both P0 and P1 remain in default input mode (nothing in `run_args.txt` changes pin modes, and the firmware never writes any pins).
- Both inputs pass through the default 2-cycle input synchroniser. Since both P0 and P1 experience the same 2-cycle delay and DATA is stable from 5 us (50 cycles) before each falling edge of CLOCK to 5 us (50 cycles) after the rising edge, no `-bypass` is needed.
- Every PS/2 frame has 11 falling edges of CLOCK:
  1. Edge 1: start bit (always 0).
  2. Edges 2..9: 8 data bits `d0..d7`, LSB first.
  3. Edge 10: odd parity bit `p`.
  4. Edge 11: stop bit (always 1).
- Each CLOCK high or low phase lasts 30 to 50 us (300 to 500 cycles), and inter-frame idle is at least 50 us (500 cycles) with no upper bound. Because the firmware synchronises strictly on `wait 0 pin 0` and `wait 1 pin 0` with no cycle-count assumptions, it handles any clock speed, asymmetry, per-bit jitter, and arbitrarily long idle periods.

### Register, ISR, and CRC strategy
- Thread 0 config (`run_args.txt`): `-config in_base=1,crc_in=1,crc_poly=1,crc_init=1`.
- With `in_base=1` and default LSB-first shift (`in_msb_first=0`), each `in pins, 1` shifts P1 into bit 15 of the ISR (shifting previous bits right). After 8 data bits, ISR bits 15..8 hold `d7..d0` and the ISR bit count is 8.
- With `crc_in=1`, `crc_poly=1`, and `crc_init=1`, the CRC register starts at 1 on `mov crc, null` and updates on every `in` instruction (and never on `out`). Because `crc <= 1`, shifting right always yields 0, so each input bit `b` simply computes `crc = crc ^ b`. After the 8 data bits, `crc` holds `1 ^ d0 ^ d1 ^ ... ^ d7` (bits 31..1 remain 0).
- On the 10th falling edge (parity bit `p`), rather than shifting `p` into the ISR (which would put the raw parity bit in bit 8 instead of the error flag), the firmware reads P1 cleanly via `mov osr, pins`, `out null, 1`, `out x, 1` (leaving `x = p` in bit 0 with bits 15..1 zeroed, independent of P0 and P2..P7). It then reads `mov y, crc` (which freezes CRC), computes `xor x, y` (`x = 1 ^ d0 ^ ... ^ d7 ^ p`, which is 0 for valid odd parity and 1 for a parity error), and shifts `err` into the ISR as bit 8 using `in x, 1` (ISR count becomes 9).
- On the 11th falling edge (stop bit), `push` right-justifies the 9 bits in the ISR into `{7'b0, parity_err, d7..d0}`, pushes the word to thread 0's RX FIFO, and clears the ISR. Because `push` happens 3 cycles after the 11th falling edge of CLOCK (2 cycles synchroniser + 1 cycle after `wait 0 pin 0`), it is always strictly after the 10th falling edge and well within the 1000-cycle window after the 11th falling edge.
- Finally, the firmware waits for the 11th rising edge of CLOCK and jumps back to `frame`.

### Mistakes found
None during simulation; the first assembled implementation passed every test case. During initial mental line counting before assembly I estimated 18-19 instructions, and `pe_sim asm` showed the exact length is 20 instructions.

## pe_sim runs

Total `pe_sim` invocations: 17. (Temporary test scripts and stimulus files used inside this folder were removed after testing.)

1. `./pe_sim -help`: Listed subcommands (`asm`, `run`, `timing`, `version`, `help`).
2. `./pe_sim help run`: Confirmed exact `-config` field names and CLI flags.
3. `./pe_sim asm ps2.s`: Assembled `ps2.s` with exit code 0 into 20 16-bit hex words, verified word-by-word against `isa.md`.
4. `pe_sim run` (`spec_examples`): 6 frames (`0x5A, 0xF0, 0x5A` good parity; `0x5A, 0xF0, 0x5A` with `0xF0` parity inverted), nominal timing, 78,000 cycles. PASS: 6/6 words matched, `pins 0 ff` only, `min(cyc-t10)=803`, `max(cyc-t11)=3`.
5. `pe_sim run` (`fastest_min_idle`): 8 frames (`0x00, 0xFF, 0x55, 0xAA, 0xE0, 0x75`, mixed parity), 30 us low / 30 us high clock, 100 us initial idle, 50 us inter-frame idle, 75,700 cycles. PASS: 8/8 matched, `min(cyc-t10)=603`, `max(cyc-t11)=3`.
6. `pe_sim run` (`slowest_max_init`): 6 frames (`0x01, 0x80, 0x7F, 0xFE`, mixed parity), 50 us low / 50 us high clock, 2 ms initial idle, 108,600 cycles. PASS: 6/6 matched, `min(cyc-t10)=1003`, `max(cyc-t11)=3`.
7. `pe_sim run` (`asym_30_50`): 8 frames, 30 us low / 50 us high asymmetric clock, mixed parity, 95,700 cycles. PASS: 8/8 matched, `min(cyc-t10)=803`, `max(cyc-t11)=3`.
8. `pe_sim run` (`asym_50_30`): 8 frames, 50 us low / 30 us high asymmetric clock, mixed parity, 97,300 cycles. PASS: 8/8 matched, `min(cyc-t10)=803`, `max(cyc-t11)=3`.
9. `pe_sim run` (`earliest_data`): 6 frames, earliest allowed DATA changes (5 us after CLOCK rise / 25 us before CLOCK fall), 77,900 cycles. PASS: 6/6 matched, `min(cyc-t10)=803`, `max(cyc-t11)=3`.
10. `pe_sim run` (`latest_data`): 6 frames, latest allowed DATA changes (5 us before CLOCK fall), 76,700 cycles. PASS: 6/6 matched, `min(cyc-t10)=803`, `max(cyc-t11)=3`.
11. `pe_sim run` (`long_idle_20ms`): 3 frames with 2 ms initial idle and 20 ms inter-frame idle, 465,500 cycles. PASS: 3/3 matched, `min(cyc-t10)=803`, `max(cyc-t11)=3`.
12. `pe_sim run` (`all_256_good_parity`): All 256 byte values (`0x00..0xFF`) with valid odd parity and per-bit randomized timing, 3,387,188 cycles. PASS: 256/256 matched, `min(cyc-t10)=604`, `max(cyc-t11)=3`.
13. `pe_sim run` (`all_256_bad_parity`): All 256 byte values (`0x00..0xFF`) with inverted parity and per-bit randomized timing, 3,388,296 cycles. PASS: 256/256 matched, `min(cyc-t10)=617`, `max(cyc-t11)=3`.
14. `./pe_sim timing ps2.s`: Exited 0 with empty output (no statically bounded delay-only loops, as all loops wait on P0).
15. `./pe_sim run ps2.s -stimulus _tmp_spec.stim -cycles 78000 -config in_base=1,crc_in=1,crc_poly=1,crc_init=1`: Direct inspection of raw output confirmed `pins 0 ff` and exact `rx` decimal values `90, 240, 90, 90, 496, 90` (`0x005A, 0x00F0, 0x005A, 0x005A, 0x01F0, 0x005A`).
16. `pe_sim run` (`single_frame_bad_parity`): 1 frame (`0x5A` with bad parity -> `0x015A`), fastest clock, 100 us initial idle, 27,400 cycles. PASS: 1/1 matched, `min(cyc-t10)=603`, `max(cyc-t11)=3`.
17. `pe_sim run` (`stress_24_mixed_with_p2_p7_noise`): 24 frames with random bytes, mixed good/bad parity, per-bit randomized timing, and random non-zero values on P2..P7 to verify P1 isolation, 373,269 cycles. PASS: 24/24 matched value and timing, `pins 0 ff`.

## Program length

20 instructions (single thread, thread 0 only; no `ps2_t1.s` needed).

## Feedback on the chip and `isa.md`

Overall `isa.md` is clear, concise, and matched `pe_sim` behavior completely. A few minor points stood out:
- **CRC polynomial "added" wording:** `isa.md` says "the register shifts right and the polynomial is added". Writing "XORed" (or "added modulo 2 (XOR)") would make the bitwise operation immediately explicit.
- **Pin-base asymmetry across instructions:** `in pins` uses `in_base`, whereas `wait pol pin n` and `mov dst, pins` use absolute pin numbers (P0..P7). This is documented in each instruction entry, though a short summary line noting which instructions honor `in_base` would help prevent subtle bugs.
- **Undocumented `pe_sim timing` subcommand:** `pe_sim -help` shows a `timing` subcommand that is not mentioned in `isa.md`'s CLI description.
