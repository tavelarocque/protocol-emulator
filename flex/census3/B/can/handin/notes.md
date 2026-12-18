# Notes: CAN Receiver Firmware

## Files Read
1. `TASK.md` (lines 1-424, full): Classic CAN receiver specification at 62.5 kbit/s on a 10 MHz clock (160 cycles nominal per bit). P0 is open-drain (`-mode 0=od`), P1..P7 are unconnected (external level 1). Must receive base (11-bit ID) and extended (29-bit ID) data frames with DLC 0..8, remove stuff bits, check CRC-15/CAN (poly 0x4599), assert ACK on P0 in `[A-24, A+40]` with low pulse duration `[144, 176]` cycles when CRC is valid, leave P0 released on CRC error (skipping T's 6-bit error flag, 8-bit error delimiter, and 3-bit intermission), handle +/-1% clock error (`Tb` in 158.4..161.6 cycles) and +/-2 cycle edge jitter, and push the specified 16-bit words to the RX FIFO between SOF and end of intermission.
2. `isa.md` (lines 1-784, full): Protocol emulator ISA v2.4. Reviewed machine state, pin modes, input synchroniser, hardware CRC register (`crc_poly`, `crc_init`, `crc_in`), hardware bit sampler (`prescale`, `shift`, `stuff`, `blank`, `sample`, `wrap`, `misses`), instruction encodings, page rules (`set page`, `.page`, `.align`), and `pe_sim` CLI flags.

## Design
- **Single thread (thread 0)** at full 10 MHz (`clkdiv=1` default) for 1-cycle ACK timing control and generous per-bit instruction budget (~160 cycles/bit).
- **Hardware bit sampler** (`-sampler enable=1,pin=0,prescale=5,blank=0,sample=16,wrap=31,misses=7,shift=1,stuff=5`):
  - `prescale=5`, `wrap=31`: 32 samples per nominal bit (32 * 5 = 160 cycles).
  - `blank=0`: resynchronises phase to 0 on every bus edge (no mid-bit glitches exist on the CAN waveform; necessary so a late edge on a slow clock that arrives 1-3 samples after a wrap is still accepted).
  - `sample=16`: 50% sample point. Over a 5-bit run at +/-1% clock error and +/-2.5 cycle edge/rounding jitter plus 1-sample quantization, the next edge arrives at sample >= 29 (fast T) and wraps by at most 3 samples before the edge (slow T), leaving ~13 samples (~65 cycles) of margin on both sides.
  - `misses=7`: carrier is never lost across EOF/intermission/idle.
  - `shift=1`: recovered bit appears on P1 (`in_base=1`) and 5-cycle pulse on P2, leaving P0 unaffected for open-drain ACK output (`set_base=0, set_count=1`).
  - `stuff=5`: hardware unstuffing removes every stuff bit from SOF through CRC, including a trailing stuff bit after CRC bit 0 when the last 5 CRC bits are equal (`00000` or `11111`). Because a trailing stuff bit is always present after 5 equal CRC bits, the very next emitted bit after CRC bit 0 is guaranteed to be the CRC delimiter (`1`) in 100% of frames.
- **Hardware CRC-15/CAN** (`crc_poly=0x4CD1,crc_init=0,crc_in=1`):
  - `0x4CD1` is the 15-bit reversal of `0x4599` (low-power-first register order).
  - `in_msb_first=1` shifts frame bits MSB-first into ISR and feeds every `in` instruction's bit into the CRC register.
  - No non-pin `in` instruction is executed between `mov crc, null` (at SOF) and `mov x, crc` (after the 15 received CRC bits). Feeding the 15 received CRC bits into the CRC register leaves residue `0x0000` if and only if the CRC is valid.
- **Field extraction and RX FIFO words**:
  - `wait_sof` resets CRC and ISR on every idle `1` pulse; when a `0` pulse arrives (SOF), it is already fed into CRC, then ISR is cleared.
  - 11 ID bits are shifted and pushed (Word 1).
  - RTR/SRR is shifted into CRC and discarded (`mov isr, null`).
  - IDE is shifted into ISR (count=1) and checked via `mov x, isr`. For base (`IDE=0`), `push` emits `0x0000` (Word 2). For extended (`IDE=1`), ISR is kept untouched so shifting ID[17] and ID[16] yields `0x0004 | ID[17:16]` (count=3) directly without any extra `in` instruction, then `push` emits Word 2, followed by 16-bit `ID[15:0]` (Word 3), discarding RTR/r1/r0.
  - 4-bit DLC is shifted, saved in `Y`, and pushed. If `DLC > 0`, `Y` bytes (8 bits each) are shifted and pushed.
  - 15 CRC bits are shifted (feeding CRC), then `mov x, crc` reads and freezes CRC and `mov isr, null` clears ISR.
- **ACK timing and error handling**:
  - After waiting for the CRC delimiter pulse (`wait 0 pin 2; wait 1 pin 2`), if `X == 0` (CRC valid), `do_ack` waits 80 cycles (`set y, 4 [4]` + `jmp y-- ack_wait [14]`), centering the P0 falling edge at `A + 8` cycles (midpoint of `[A-24, A+40]`). Measured range across all +/-1% clock, +/-2 cycle jitter, and 5-bit run extremes is `[A - 3.6, A + 18.6]` (>20 cycles margin on both sides).
  - While P0 is held low for exactly 160 cycles (midpoint of `[144, 176]`), status word `0x0001` is pushed (`set y, 1; in y, 1; push`). After releasing P0 (`set pins, 1`), `eof_wait` delays 320 cycles (2 bits into ACK delimiter + EOF) before returning to `wait_sof`.
  - If `X != 0` (CRC error), P0 stays released, `push` emits `0x0000` (ISR is empty), and a nested loop delays ~1543 cycles to pass T's 6-bit error flag and land well inside the 11-bit error delimiter + intermission (~400 cycles after the error flag, ~1450 cycles before the earliest retransmission SOF) before returning to `wait_sof`.
- **Two-page layout**: Page 0 holds SOF through DLC (instructions 0..57), `.align` pads 58..63 with `nop`, and page 1 holds data bytes, CRC check, error wait, and ACK (`64..100`).

## Mistakes Found and Fixed
1. **Assembler PAGE tracking across `jmp wait_sof`**: On the first assembly attempt (Runs #2-#3), `pe_sim asm` rejected `jmp y-- ack_wait` inside `do_ack:` because the preceding unreachable instruction (`set page, 0; jmp wait_sof` at the end of the CRC error path) left the assembler's linear PAGE tracker at 0. Fixed by adding `.page 1` before `do_ack:`.
2. **ACK falling edge centering**: Run #5 showed ACK falling at `A + 10` on a `t_edge % 5 == 0` alignment (where quantization delay is 1 cycle above average), corresponding to an average of `A + 9`. Reduced `ack_wait` by 1 cycle (from 81 to 80 cycles: `set y, 4 [4]` + `jmp y-- ack_wait [14]`), centering ACK at `A + 8.0` (exact midpoint of `[-24, +40]`).
3. **Rule compliance**: No rules were broken. (In Runs #2-#3, one shell command ran `pe_sim asm` twice via `&&`; both invocations are counted separately below.)

## pe_sim Runs
1. `./pe_sim run dummy.s -help`: Printed CLI flags and confirmed syntax for `-mode`, `-config`, `-sampler`, `-stimulus`, `-tx`, `-cycles`.
2. `./pe_sim asm can.s`: Failed at line 131 (`ack_wait` in page 1 while assembler PAGE was 0 after `set page, 0`).
3. `./pe_sim asm can.s`: Same error (second half of `&&` pipeline in the same command; counted separately).
4. `./pe_sim asm can.s`: Succeeded after adding `.page 1` before `do_ack:`; assembled 101 words.
5. `./pe_sim run can.s` on `TASK.md` example frame (`0x2C5`, DLC 3, `0x1F 0x80 0x7E`, `Tb=160`): Passed all 7 RX words (`0x02C5, 0x0000, 0x0003, 0x001F, 0x0080, 0x007E, 0x0001`), ACK fell at 12090 (`A+10`) and rose at 12250 (width 160). Used to calibrate `ack_wait` down by 1 cycle.
6. `task_examples` (`Tb=160.0`, 3 frames: `TASK.md` good example, `TASK.md` damaged example with `0xC0`, retransmission): PASS, 21 words, ACK off `[+9.0, +9.0]`, width 160.
7. `formats_and_extremes` (`Tb=160.0`, 9 back-to-back frames: `ID=0x000` DLC 0, `TASK.md` ext example `0x1ABCDE01` DLC 1, ext `0x00000000` DLC 0 & 8x`0x00`, base `0x7DF` 8x`0xFF`, ext `0x1F7FFFFF`, and all `ID[17:16]` values `00..11`): PASS, 79 words, ACK off `[+9.0, +9.0]`, width 160.
8. `crc_trailing_runs` (`Tb=160.0`, 15 back-to-back frames: CRC suffixes `00000`, `11111`, `01111`, `0111`, `10000`, each good, damaged with data flip, and retransmitted): PASS, 90 words, ACK off `[+7.0, +7.0]`, width 160.
9. `fast_158.4_rand_jitter` (`Tb=158.4`, 18 mixed base/ext frames with random +/-2 jitter, DLC 0..8, errors + retransmissions): PASS, 176 words, ACK off `[+7.8, +12.8]`, width 160.
10. `slow_161.6_rand_jitter` (`Tb=161.6`, 18 mixed base/ext frames with random +/-2 jitter): PASS, 143 words, ACK off `[-2.8, +7.8]`, width 160.
11. `fast_158.4_crc_torture_early` (`Tb=158.4`, 15 CRC trailing-run torture frames, -2 jitter): PASS, 90 words, ACK off `[+5.4, +14.6]`, width 160.
12. `fast_158.4_crc_torture_late` (`Tb=158.4`, 15 CRC trailing-run torture frames, +2 jitter): PASS, 90 words, ACK off `[+9.4, +18.6]`, width 160.
13. `slow_161.6_crc_torture_early` (`Tb=161.6`, 15 CRC trailing-run torture frames, -2 jitter): PASS, 90 words, ACK off `[-3.6, +6.0]`, width 160.
14. `slow_161.6_crc_torture_late` (`Tb=161.6`, 15 CRC trailing-run torture frames, +2 jitter): PASS, 90 words, ACK off `[+0.4, +10.0]`, width 160.
15. `fast_158.4_multi_err_compress` (`Tb=158.4`, `t0=3999`, alternating +/-2 jitter, 3 consecutive errors on ext `0x00000000` 8x`0x00`, 6400-cycle idle gap, base `0x000` error + retransmit): PASS, 60 words, ACK off `[+9.4, +16.2]`, width 160.
16. `slow_161.6_multi_err_compress` (`Tb=161.6`, `t0=2000`, same multi-error + compress jitter test): PASS, 60 words, ACK off `[+2.8, +4.6]`, width 160.
17. `mid_159.2_rand` (`Tb=159.2`, 18 random frames + random +/-2 jitter): PASS, 156 words, ACK off `[+5.0, +12.2]`, width 160.
18. `mid_160.8_rand` (`Tb=160.8`, 18 random frames + random +/-2 jitter): PASS, 165 words, ACK off `[+2.4, +11.4]`, width 160.
19. `fast_158.4_arb_idle_decode` (`Tb=158.4`, 18 frames with arbitrary non-grid idle gaps 0..5000 cycles, verified with full independent sigrok-style CAN bus decoder): PASS, 145 words, ACK off `[+6.0, +14.6]`.
20. `slow_161.6_arb_idle_decode` (`Tb=161.6`, 18 frames with arbitrary non-grid idle gaps, full bus decoder check): PASS, 134 words, ACK off `[-1.8, +9.8]`.
21. `fast_158.4_ext_crc_flips` (`Tb=158.4`, 16 extended frames with CRC bit-0 and bit-14 flips on `00000`, `11111`, `01111`, `0111` suffixes + retransmissions, full bus decoder check): PASS, 112 words, ACK off `[+6.6, +17.2]`.
22. `slow_161.6_ext_crc_flips` (`Tb=161.6`, same 16 extended CRC-flip torture frames, full bus decoder check): PASS, 112 words, ACK off `[-2.6, +6.4]`.
23. `single_ext_dlc0_slow` (`Tb=161.6`, `t0=3997`, single extended frame DLC 0, full bus decoder check): PASS, 5 words, ACK off `[+6.2, +6.2]`.
24. `single_base_id0_dlc0_fast` (`Tb=158.4`, `t0=2000`, single base frame `ID=0x000` DLC 0, full bus decoder check): PASS, 4 words, ACK off `[+9.6, +9.6]`.
25. `./pe_sim asm can.s`: Final assembly check; confirmed 101 words.

## Program Length
- **101 words** assembled (95 instructions plus 6 `nop` padding words inserted by `.align` at the end of page 0). Single thread (`can.s` only).

## Notes on the Chip and `isa.md`
- Overall `isa.md` was very clear and matched `pe_sim` accurately; the bit sampler (`prescale`, `shift`, `stuff`) and hardware CRC (`crc_poly`, `crc_in`) made CAN reception straightforward to implement.
- Minor points that could be clarified in `isa.md`:
  1. **Bit sampler end-to-end latency**: `isa.md` does not state the exact cycle pipeline delay from an external edge on the input pin to the pulse appearing on `pin + shift + 1` (empirically 83..87 cycles for `prescale=5, sample=16`, matching 2-cycle synchroniser + 0..4 prescale alignment + `sample*prescale` + 1-cycle output register). Stating this explicitly would help when budgeting tight response windows like CAN ACK.
  2. **Bit sampler reset state**: `isa.md` does not explicitly state whether `carrier` and the `stuff` run counter start cleared at reset (before the first edge on the line).
  3. **`.page n` after unconditional jumps**: Although `isa.md` notes that the assembler tracks PAGE linearly down the listing rather than by control flow, a brief example showing `.page 1` needed after a `set page, 0; jmp ...` block before a subsequent page-1 label would save an assembly error.
