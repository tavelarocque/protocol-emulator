# SIRC Transmitter Firmware Notes

## 1. Files Read

- `TASK.md` (lines 1-189, full file): Sony SIRC 12-bit, 15-bit, and 20-bit IR transmitter requirements, 40 kHz carrier (250 cycles, 63-125 cycles high), 600 us unit (6,000 cycles, 24 carrier periods), 45 ms frame period (450,000 cycles, 75 units), host TX FIFO word format, timing accuracy (+-2 cycles from ideal rise), startup and idle requirements, and hand-in format.
- `isa.md` (lines 1-400, then lines 401-784, full file): Protocol emulator ISA v2.4, machine state, pin modes, clock divider, side-set, paging (4 pages of 64 words), OSR/ISR shift semantics and counters, v2.4 bitwise ALU (`xor`, `and`, `or`, `not`), assembler syntax, and `pe_sim` CLI flags.
- Directory listing (`ls -la` inside `/Users/tavelarocque/census3-kits/sirc` only): confirmed only `TASK.md`, `isa.md`, and `pe_sim` were present.
- No files outside `/Users/tavelarocque/census3-kits/sirc` were opened, listed, or searched. No rules were broken.

## 2. Design

### Clocking and Carrier

A single thread (thread 0) drives P0 (`-mode 0=pp`) using 1-bit side-set (`sideset_base=0, sideset_count=1`) with `clkdiv=50` and `threshold=16`:

- 1 tick = 50 cycles (5 us).
- 1 carrier period = 5 ticks = 250 cycles (40 kHz): 2 ticks high (100 cycles, 40% duty cycle, safely within 63-125 cycles) and 3 ticks low (150 cycles).
- 1 SIRC unit = 24 carrier periods = 120 ticks = 6,000 cycles (600 us).
- 1 SIRC frame period = 75 units = 9,000 ticks = 450,000 cycles (45 ms).

Because every instruction carries `side 0` except the two carrier-high instructions (`side 1`), P0 is driven low on cycle 0 (taking effect at cycle 1, well before cycle 100) and stays cleanly low during all gaps, inter-frame idle periods, and indefinitely when `pull` stalls after the last frame.

### Register Allocation and Packing

Since the firmware pushes nothing to the RX FIFO (`autopush=0`), `ISR` is used both to assemble fields at frame start and as a 16-bit scratch register holding the remaining frame-period budget:

1. **Bit packing into `OSR` (using `threshold=16`, LSB-first default for both `in` and `out`):**
   - Pull `len` (12, 15, or 20), `cmd` (7 bits), and `addr` (5 or 8 bits).
   - Shift `cmd` (7 bits) and `addr` (8 bits for 15-bit; 5 bits for 12-bit and 20-bit) into `ISR`, copy `ISR` to `OSR` (resetting OSR shift count to 0), then execute `out null, 1` (15-bit) or `out null, 4` (12-bit and 20-bit).
   - This both right-aligns the packed bits in `OSR` (LSB first) and pre-advances the OSR shift count so `jmp !osre` automatically tracks the exact 12 or 15 bits remaining.
   - For 20-bit frames, after the first 12 bits empty `OSR`, `load_ext` pulls the 4th word (`ext`), shifts its 8 bits into `ISR[15:8]` (saving the remaining-time counter in `X`), moves `ISR` to `OSR`, executes `out null, 8` (aligning `ext[7:0]` with 8 bits remaining in `OSR`), and restores `ISR`.

2. **Exact 75-unit (45 ms) frame accounting in `ISR`:**
   - Start burst is always 4 units, and each of the `N` bits always takes at least 2 units (1 off + 1 on), plus 1 extra unit per `1`-bit.
   - Remaining idle units at frame end are `R = 75 - 4 - 2*N - m`, where `m` is the number of `1`-bits:
     - 12-bit: `R = 47 - m`
     - 15-bit: `R = 41 - m`
     - 20-bit: `R = 31 - m`
   - `ISR` is initialized to `(2 * R_init - 2) | has_ext`, where `has_ext` is bit 0 (`0` for 12-bit and 15-bit, `1` for 20-bit):
     - 12-bit: `92` (`lo5=28, hi2=2`)
     - 15-bit: `80` (`lo5=16, hi2=2`)
     - 20-bit: `61` (`lo5=29, hi2=1`)
   - Every `1`-bit subtracts 2 from `ISR` (leaving bit 0 untouched). Because `R >= 11` even for a 20-bit all-ones frame, `ISR` stays >= 20 and never underflows.
   - When `OSR` empties, bit 0 of `ISR` is tested with `and x, y` (`Y=1`). If 1, bit 0 is cleared with `xor x, y` and `ext` is loaded. If 0, `frame_done` executes `ISR + 1 = 2*R - 1` iterations of a 60-tick half-unit loop, plus exact padding so that the loop returns to `frame_loop` exactly 21 ticks before the next frame's start burst.

3. **Zero-drift cycle equalization:**
   - All three format setup paths take exactly 21 ticks from `frame_loop` (`pull` of `len`) to the first rise of `burst_outer`.
   - `burst_outer` / `burst_inner` (6 instructions) generates `(X+1) * 24` carrier periods in exactly `(X+1) * 120` ticks with zero drift across unit boundaries (`X=3` for start burst, `X=0` for 0-bit, `X=1` for 1-bit).
   - Every inter-bit off gap (both normal bits and the 12-to-13 transition in 20-bit frames where `ext` is pulled, and both 0-bits and 1-bits) is equalized to exactly 120 ticks (6,000 cycles).
   - At frame end, `(2*R - 1) * 60 + 39` ticks elapse before returning to `frame_loop`, giving `120 * R - 21` ticks plus 21 setup ticks = `120 * R` ticks, so Frame `k` rises at `t0 + 450,000 * k` cycles with 0 cycles of error.

4. **Paging layout (zero NOP padding):**
   - Words 0-63 (Page 0): `frame_loop` through `go_done` (`set page, 1` at word 63, falling straight into word 64).
   - Words 64-75 (Page 1): `frame_done` (words 64-71) and `init` (words 72-75, set via `start=72` in `-config`).
   - `init` drives P0 low at cycle 0 (effective at cycle 1), waits 103 ticks, and jumps to `frame_loop`; the first frame's first rise occurs at cycle 6,201 (within 1,000-50,000).

### Mistakes Considered During Design (Caught Before Coding)

- Early idea to use a `0b10` sentinel in `OSR` to mark the 12-bit split of a 20-bit frame was discarded during design because `0b10` collides with a single remaining `0`-bit above a `0b1` sentinel. Using `threshold=16`, `out null, k`, and bit 0 of `ISR` as `has_ext` avoided any collision.
- No bugs occurred after assembling `sirc.s`; the first assembled version passed every timing and decoding check with 0-cycle error.

## 3. `pe_sim` Runs

Total `pe_sim` invocations: **15** (1 help check, 1 assembly, 13 simulations).

1. `./pe_sim run dummy.s -help`
   - Showed all CLI flags for `pe_sim run` and confirmed `-config` parameter names and syntax.
2. `./pe_sim asm sirc.s | nl -v 0`
   - Assembled cleanly with 0 errors into 76 words (addresses 0-75), confirming `frame_done` at word 64 and `init` at word 72.
3. `./pe_sim run sirc.s -tx tx_test.txt -cycles 1400000 -inputs 0xff -mode 0=pp -config start=72,sideset_base=0,sideset_count=1,clkdiv=50,threshold=16` (3-frame `TASK.md` example: 12-bit 0x13/0x04, 15-bit 0x2A/0x97, 20-bit 0x39/0x1A/0xE2)
   - Initial drop at cycle 1, first rise `t0=6201`, 1,968 rises matched ideal timestamps with max error 0 cycles, all high widths 100 cycles, Frame 0 start burst rises 0..23,750 and bit 0 rises 30,000..41,750 matching `TASK.md` table, zero RX output.
4. Same command, `single_12_all0` (1 frame: 12-bit 0x00/0x00, 500,000 cycles)
   - Passed: 384 rises, `t0=6201`, max error 0, width 100, last fall at 174,051, P0 stayed low to 500,000; independent IR demodulator + SIRC decoder recovered exact frame.
5. Same command, `single_15_all1` (1 frame: 15-bit 0x7F/0xFF, 500,000 cycles)
   - Passed: 816 rises, `t0=6201`, max error 0, width 100, last fall at 300,051, decoded exact frame.
6. Same command, `single_20_all1` (1 frame: 20-bit 0x7F/0x1F/0xFF, max-length 64-unit frame, 500,000 cycles)
   - Passed: 1,056 rises, `t0=6201`, max error 0, width 100, last fall at 390,051, decoded exact frame.
7. Same command, `extreme_6_mixed` (6 frames alternating all-1s and all-0s across 20/12/15/20/12/15 bits, 2,750,000 cycles)
   - Passed: 3,960 rises, `t0=6201`, max error 0 across all 6 frames, width 100, decoded all 6 frames accurately.
8. Same command, `repeat_6_20bit` (6 identical 20-bit frames 0x55/0x15/0xAA, 2,750,000 cycles)
   - Passed: 5,040 rises, `t0=6201`, max error 0, width 100, decoded all 6 frames at exact 450,000-cycle intervals.
9. Same command, `repeat_6_12bit` (6 identical 12-bit frames 0x13/0x04, 2,750,000 cycles)
   - Passed: 2,880 rises, `t0=6201`, max error 0, width 100, decoded all 6 frames at exact 450,000-cycle intervals.
10. Same command, `bit_positions_6` (6 frames testing LSB and MSB isolation in cmd, addr, and ext across 12/15/20 bits, 2,750,000 cycles)
    - Passed: 3,168 rises, `t0=6201`, max error 0, width 100, decoded all 6 frames accurately (verified bit order and field widths).
11. Same command, `random_6_0` (6 random mixed-format frames, 2,750,000 cycles)
    - Passed: 3,936 rises, `t0=6201`, max error 0, width 100, P1-P7 untouched (`0xfe`/`0xff` only).
12. Same command, `random_6_1` (6 random mixed-format frames, 2,750,000 cycles)
    - Passed: 4,368 rises, `t0=6201`, max error 0, width 100, P1-P7 untouched.
13. Same command, `random_6_2` (6 random mixed-format frames, 2,750,000 cycles)
    - Passed: 4,272 rises, `t0=6201`, max error 0, width 100, P1-P7 untouched.
14. Same command, `single_20_all0_long_tail` (1 frame: 20-bit 0x00/0x00/0x00, 1,000,000 cycles)
    - Passed: 576 rises, `t0=6201`, max error 0, width 100, P0 remained low for the entire extended tail with no stray transitions.
15. Same command with `-lines`, `lines_check_mixed_3` (3-frame `TASK.md` example, 1,400,000 cycles)
    - Passed: wire levels on P0 matched output register exactly (1,968 rises, max error 0, width 100, P1-P7 steady high).

## 4. Program Length

- **76 instructions** (`sirc.s`, words 0-75, single thread, zero alignment NOPs).

## 5. Confusing or Seemingly Wrong Points in `isa.md`

- Nothing in `isa.md` contradicted `pe_sim`; the spec was clear, accurate, and matched the simulator on every feature used.
- A few minor documentation rough edges:
  - **Assembler `PAGE` tracking across page boundaries:** `isa.md` says the assembler follows `PAGE` sequentially down the listing rather than control flow and explains `.page n` and `.align`, but does not explicitly mention whether placing `set page, 1` at word 63 automatically updates the assembler's expected page for word 64 (it did, cleanly avoiding `.align` padding) or give a short example of placing `init` at a non-zero `start` address on page 1 with `.page 1`.
  - **Default `threshold` value:** The default `threshold=8` is only noted in the `pe_sim run` section (line 434) rather than in the per-thread configuration table (line 115), which could surprise someone expecting 16-bit words by default.
  - **External link:** Line 449 links to `playground.html`, which does not exist in this standalone directory.
  - **No dedicated decrement or add-immediate:** Decrementing a register without branching requires a dummy `jmp x-- next_line` idiom, which is legal and clean once you notice that `jmp` always decrements and always takes 1 + delay ticks, but is not called out as a pattern in `isa.md`.
