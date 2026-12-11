# Compact JTAG (IEEE 1149.7) Probe Firmware Notes

## Files Read
1. `/Users/tavelarocque/census3-kits/cjtag/TASK.md` (lines 1 to 314, read in full first)
2. `/Users/tavelarocque/census3-kits/cjtag/isa.md` (lines 1 to 400, then lines 401 to 784, read in full)
3. Listed directory contents of `/Users/tavelarocque/census3-kits/cjtag` (`TASK.md`, `isa.md`, `pe_sim`). Nothing outside this directory was opened, listed, or searched.

No rules were broken. Temporary test input/output files (`_test_tx.txt`, `_test_stim.txt`, `_test_out.txt`) were created only inside this directory during testing and removed before hand-in.

## Design

### Threading, Clocking, and Pin Configuration
- Single thread (thread 0 only, no `cjtag_t1.s` needed).
- `clkdiv = 1` (default, 50 MHz, 1 tick per cycle): each 1 us TCKC period is exactly 50 cycles (25 cycles low, 25 cycles high). Running at full clock rate allows exact 0-cycle edge alignment and gives 25 cycles per half-period for FIFO pulls, header decoding, bit-count arithmetic, TDI inversion, and RX pushes with zero cumulative drift.
- Side-set: `.side_set 1` with `sideset_base=0, sideset_count=1` drives TCKC (P0, push-pull). With 1 side-set bit, each instruction keeps a 3-bit delay field (`[0]` to `[7]`, i.e., 1 to 8 cycles).
- Data pin TMSC (P1, open-drain): `out_base=1, set_base=1, in_base=1` (with default `out_count=1, set_count=1`). TMSC is never modified in the same cycle as a TCKC edge: during ordinary periods, TCKC falls on cycle `F` (executed at `F - 1`), TMSC is updated at `F + 1` or `F + 2` (well inside `F + 1 .. R - 1`, and well within `F + 10` for TDO release), and TCKC rises on cycle `R = F + 25`.
- Input synchroniser: no `-bypass` is needed. In TDO periods, TMSC is released at `F + 1`; the target drives TMSC from `F + 12` to `F + 53`, which passes through the 2-cycle synchroniser to be valid at the thread from `F + 14` to `F + 55`. Sampling with `in pins, 1` at `F + 24` (the rising-edge cycle `t = 0`) has 10 cycles of setup margin and 31 cycles of hold margin.
- `run_args.txt`:
  `-mode 0=pp -mode 1=od -config sideset_base=0,sideset_count=1,out_base=1,set_base=1,in_base=1,threshold=16`

### Program Structure Across Pages
The firmware uses 4 pages (256-word SRAM) separated by `.align`:

1. **Page 0 (Fixed Start: Startup Wait, Escapes, OAC/EC/CP)**
   - During the initial 999-cycle wait (`cycles 0..998`, `side 1`, keeping TCKC=1 and TMSC=1), preloads `0x008C` (LSB-first bits of OAC `1100b`, EC `1000b`, CP `0000b`) into OSR via `set`/`in`/`mov osr, isr`/`mov isr, null`.
   - At cycle 999 (`pins 1000 fe`), begins Period 0 (Reset escape: 1 TCKC pulse + 8 TMSC edges at 1050..1400).
   - Periods 9..13: five 1s (JScan0 JTAG reset).
   - Period 14: one 0 (to Run-Test/Idle).
   - Periods 15..21: Selection escape (1 TCKC pulse with TMSC=0 + 6 TMSC edges at 1800..2050).
   - Periods 22..33: shifts the 12 preloaded bits from OSR (`0x008C`).
   - At cycle 2699 (`pins 2700`), starts Period 34 (OScan1 Packet 0), sets `page = 1`, releases TMSC to 1, and jumps to Page 1.

2. **Page 1 (OScan1 Packets 0..5, Scan Dispatcher, Shared Header/Trailer Emitter)**
   - Packets 0..5: 16 periods of TMSC=1 (Packets 0..4 plus Packet 5 nTDI), then Period 50 (Packet 5 TMS=0), then Period 51 (Packet 5 TDO release).
   - `next_scan` (entered at `t = 2` of the previous TDO high half): executes `pull side 1`. When all host scans are finished, the TX FIFO is empty, so `pull side 1` stalls indefinitely while keeping TCKC high (1) and TMSC released (1).
   - Header decode: `out x, 6` extracts `n` (1..32); `out null, 7` skips bits 6..12; `out y, 1` extracts bit 13 (`0` for DR `0x1000+n`, `1` for IR `0x2000+n`).
   - Shared header/trailer emitter (`hdr_loop`):
     - IR header (`TMS = 1,1,0,0`, `nTDI = 1`): 12 TCKC periods encoded in OSR as `0x0B7F` (`Y = 11`).
     - DR header (`TMS = 1,0,0`, `nTDI = 1`): 9 TCKC periods encoded in OSR as `0x016F` (`Y = 8`).
     - Scan trailer (`TMS = 1,0,0`, `nTDI = 1`): reuses `dr_build` and `hdr_loop` with `X = 0`!
   - When `hdr_loop` finishes: if `X == 0` (trailer finished), it jumps back to `next_scan` at `t = 2`; otherwise (`X = n >= 1`, header finished), it switches to Page 2 (`shift_setup`) at `t = 4`.

3. **Page 2 (Shift-DR / Shift-IR Engine, TMS = 0 Packets)**
   - Computes `m = n - 1` (`0..31`) via `jmp x-- dec_m`. Bit 4 of `m` (`and y, x` with `Y = 16`) cleanly splits `n <= 16` (1 chunk) from `17 <= n <= 32` (2 chunks).
   - Every TDI word is inverted in place right after `pull` using the v2.4 `not` instruction (`mov y, osr; not y; mov osr, y`), so `out pins, 1` emits `nTDI` directly in 1 instruction without clobbering registers.
   - For `n >= 17`, Chunk 1 runs 16 iterations of `shift_tms0_loop` (`Y = 15`) while `X` retains `m` (`16..31`, nonzero). After bit 15, it executes `push` (sending Word 1 of 16 TDO bits), clears bit 4 of `X` (`xor x, y`), and jumps to `one_chunk` for the remaining `n - 16` bits.
   - `one_chunk` pulls and inverts the final TDI word, moves `X` (`0..15`, count of TMS=0 bits) into `Y`, sets `X = 0` (marking final chunk), skips `shift_tms0_loop` if `Y == 0` (`n = 1` or `n = 17`), otherwise runs `Y` TMS=0 shift packets and transitions to Page 3 (`last_bit`).

4. **Page 3 (Final Shift Packet, TMS = 1 to Exit1, Final Push)**
   - Emits the final shift packet (`nTDI` from OSR, `TMS = 1`, `TDO` released at `F + 1` and sampled at `t = 0`).
   - Executes `push side 1` at `t = 1` (right-justifying the remaining 1..16 TDO bits into the final RX word with upper bits 0, and clearing ISR).
   - Switches to Page 1 and jumps to `dr_build` at `t = 7` with `X = 0`, which emits the 3 trailer packets and returns to `next_scan`.

### Timing Alignment Summary
All branch paths between consecutive TCKC edges are padded to exact 25-cycle half-periods, so every TCKC edge and every escape TMSC edge lands at 0 cycles of error relative to the `1000 + 50u` grid.

## `pe_sim` Runs (15 Total)

1. `./pe_sim run -help`
   - Confirmed exact CLI flags (`-bypass`, `-config`, `-config1`, `-cycles`, `-inputs`, `-lines`, `-mode`, `-sampler`, `-stimulus`, `-thread1`, `-tx`, `-tx1`).
2. `./pe_sim asm cjtag.s | wc -l`
   - Assembled cleanly on the first attempt with 0 errors; produced 217 16-bit words (including 22 `nop` padding words from `.align`).
3. `./pe_sim run cjtag.s` on the `TASK.md` example (`IR 4` `0x000E` -> `0x0001`, `DR 32` `0x00000000` -> `0x4BA00477`, 11950 cycles)
   - Output RX words: `rx 4775 1` (`0x0001`), `rx 8077 1143` (`0x0477`), `rx 10475 19360` (`0x4BA0`).
   - Independent Python decoder/timing checker verified all 185 TCKC periods, both escapes, all TMS/nTDI/TDO bits, Rules 1 to 5, and end-of-run idle state with `max_tckc_err = 0`, `max_esc_err = 0`.
4. Test 1: single DR 1-bit (`TDI=0`, `TDO=0`, `N=5650`, `U=73`)
   - PASS (`max_tckc_err=0`, `max_esc_err=0`, 1 RX word exact).
5. Test 2: single IR 1-bit (`TDI=1`, `TDO=1`, `N=5800`, `U=76`)
   - PASS (`max_tckc_err=0`, `max_esc_err=0`, 1 RX word exact).
6. Test 3: 8 boundary scans forward (`DR 1`, `IR 2`, `DR 15`, `IR 16`, `DR 17`, `IR 18`, `DR 31`, `IR 32`; `N=32200`, `U=604`)
   - PASS (`max_tckc_err=0`, `max_esc_err=0`, 12 RX words exact).
7. Test 4: 8 boundary scans reverse with all-0/all-1 patterns (`DR 32`, `IR 31`, `DR 18`, `IR 17`, `DR 16`, `IR 15`, `DR 2`, `IR 1`; `N=32200`, `U=604`)
   - PASS (`max_tckc_err=0`, `max_esc_err=0`, 12 RX words exact).
8. Test 5: bus-turnaround edge cases (`DR 16` all-1 TDI / all-0 TDO, `IR 17` all-1 TDI / all-0 TDO, `DR 32` all-0 TDI / all-1 TDO, `IR 1` 1/0; `N=18400`, `U=328`)
   - PASS (`max_tckc_err=0`, `max_esc_err=0`, 6 RX words exact).
9. Test 6: 8 random IR scans (`n = 3, 5, 7, 9, 13, 19, 25, 30`; `N=29650`, `U=553`)
   - PASS (`max_tckc_err=0`, `max_esc_err=0`, 11 RX words exact).
10. Test 7: 8 random DR scans (`n = 4, 6, 8, 12, 14, 20, 24, 29`; `N=29350`, `U=547`)
    - PASS (`max_tckc_err=0`, `max_esc_err=0`, 11 RX words exact).
11. Test 8: single DR 17-bit (`TDI=0x1FFFF`, `TDO=0x10001`; `N=8050`, `U=121`)
    - PASS (`max_tckc_err=0`, `max_esc_err=0`, 2 RX words exact).
12. Test 9: single IR 16-bit (`TDI=0xAAAA`, `TDO=0x5555`; `N=8050`, `U=121`)
    - PASS (`max_tckc_err=0`, `max_esc_err=0`, 1 RX word exact, confirmed no spurious second zero word).
13. Test 10: two 32-bit scans (`IR 32` + `DR 32`; `N=16150`, `U=283`)
    - PASS (`max_tckc_err=0`, `max_esc_err=0`, 4 RX words exact).
14. Test 11: remaining 8 untested bit lengths (`n = 10, 11, 21, 22, 23, 26, 27, 28`, mixing DR and IR; `N=37600`, `U=712`)
    - PASS (all 14 RX words exact, final TCKC rising edge at cycle 36575). Every bit length from 1 to 32 has been verified.
15. Test 12: `-lines` mode on the `TASK.md` example (`N=11950`)
    - PASS: confirmed on the physical wired-AND bus that TMSC changes while TCKC is high ONLY on the 14 intended escape edges (8 reset escape + 6 selection escape), with zero stray glitches and exact RX words (`0x0001`, `0x0477`, `0x4BA0`).

## Program Length
- Thread 0 (`cjtag.s`): **195 instructions** (217 assembled words in program memory, including 22 `nop` padding words inserted by `.align` across 4 pages).
- Thread 1: not used (0 instructions).

## Feedback on the Chip and `isa.md`
- Overall, `isa.md` was clear, self-contained, and matched `pe_sim` on every single feature used. The v2.4 bitwise ALU (`and`, `xor`, `not`) and `push` right-justification by ISR bit count made splitting 1..32-bit scans and inverting TDI words very clean.
- Minor points that required extra care while reading `isa.md`:
  1. **`.page` after a cross-page `set page` + `jmp`**: Because the assembler tracks `PAGE` linearly down the listing rather than following control flow, placing a same-page branch target (`hdr_hi`) below a cross-page `set page, 2; jmp ...` requires an explicit `.page 1` directive. `isa.md` states this accurately, though a short multi-page example in the `jmp` section would make it easier to spot on a first read.
  2. **Output cycle offset in `pe_sim`**: An instruction executed in cycle `c` shows its pin write at `pins c+1`. This is stated clearly in `isa.md` (lines 468 to 470), and is worth keeping prominent since it shifts the initial delay count from 1000 to 999.
- Nothing in `isa.md` appeared to be wrong or inconsistent with `pe_sim`.
