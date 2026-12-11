# SLE 4442 Reader Firmware Notes

## Files Read
- `TASK.md` (lines 1-299, read in two parts): protocol specification, pin modes, exact slot timing, limits 1-4, host word format, example stimulus, and hand-in requirements.
- `isa.md` (lines 1-784, read in four parts): Protocol Emulator ISA v2.4, machine state, pin levels, input synchroniser, per-thread configuration, cycle semantics, encoding, assembler syntax, `pe_sim` CLI flags, and instruction semantics.

No files or directories outside `/Users/tavelarocque/census3-kits/sle4442` were opened, listed, or searched. No rules were broken.

## Design

### Clock Divider and Pin Mapping
Every scheduled edge in `TASK.md` falls on a multiple of 5 cycles:
- Slot 0 starts at cycle 2000 = 400 * 5.
- Slot length is 250 cycles = 50 * 5 (25 ticks high, 25 ticks low).
- Reset pulse edges are at `t + 0` (0 ticks), `t + 60` (12 ticks), `t + 185` (37 ticks), and `t + 250` (50 ticks).

Using a single thread (thread 0) with `clkdiv=5`, each tick is 5 cycles (0.5 us) and the first tick runs at cycle 0. Because a pin write executed in cycle `c` appears as `pins c+1`, every RST and CLK edge lands at `exact_place + 1` cycle with zero cumulative drift, well within the +-5 cycle tolerance (Limit 1). Using `clkdiv=5` also eliminates inner delay loops inside bit pulses because the maximum instruction delay `[15]` covers 16 ticks (80 cycles), leaving both `X` and `Y` free for byte and bit counting.

Pin configuration (`run_args.txt`):
```
-config clkdiv=5,set_base=0,set_count=2,out_base=2,out_count=1,in_base=2 -mode 0=pp -mode 1=pp -mode 2=od
```
- `set pins` controls only P0 (RST) and P1 (CLK), never disturbing P2 (I/O):
  - `set pins, 0`: RST=0, CLK=0
  - `set pins, 1`: RST=1, CLK=0
  - `set pins, 2`: RST=0, CLK=1
  - `set pins, 3`: RST=1, CLK=1
- `out pins, 1` and `mov pins, src` control only P2 (I/O):
  - `mov pins, null` drives I/O low (0).
  - `mov pins, x` with `x = 0xFFFF` (after `jmp x--` wraps from 0) releases I/O (1).
  - `out pins, 1` drives command bits LSB-first onto I/O.
- `in pins, 1` samples P2 (I/O) through the default 2-cycle input synchroniser (no bypass needed) at `+13` ticks (+65 cycles) after CLK rises. With card output delay `d` in `[10, 20]` cycles, the sampled level is from `+63` cycles after CLK rise, giving >70 cycles of margin from both ends of the valid window.

### Control Flow and Tick Accounting
1. **Startup (`start`, 3 instructions)**: At tick 0 (cycle 0), `set pins, 0 [4]` drives RST=0 and CLK=0 at cycle 1 (well before cycle 100, Limit 2) while leaving I/O released (1). A 26-iteration loop (`set x, 25`; `jmp x-- init_wait [14]`) completes at tick 396 (`400 - 4`).
2. **Command dispatch (`cmd_loop`, 4 instructions, entered at `slot_start - 4`)**:
   - `pull` fetches Word 1 (and stalls cleanly with RST=0, CLK=0, I/O=1 after the last operation).
   - `out y, 8` puts the low byte into `y` (`0x00` for Reset `0x0100`, or `0x30`/`0x31`/`0x34` for Read commands). Notice this leaves `OSR = 0x0001` for Reset.
   - `jmp !y do_reset` branches to Reset at `t = -1`; otherwise `mov osr, y` reloads the control byte into `OSR` while keeping `y != 0` as both the control byte and a flag marking the first transmit pass.
3. **Start condition and shared transmit loop (`tx_bit`/`tx_clk`)**:
   - Start pulse raises CLK at `t = 0`, drives I/O=0 at `t = 12` (`R + 60`), lowers CLK at `t = 25`, and enters `tx_bit` at `t = 38` (`F + 65`, `R_next - 60`) with `x = 7`.
   - `tx_bit` shifts out 8 control bits (50 ticks per bit). On fall-through (`x == 0`, `y != 0`), `jmp !y stop_cond` is not taken.
   - Between control bit 7 and address bit 0 (`t = 34..49`), the firmware masks `y & 15` (0 only for `0x30` Read Main, nonzero for `0x31`/`0x34`), pulls Word 2 (`data<<8 | addr`), saves Word 2 in `x`, immediately outputs address bit 0 at `t = 38` (`F + 65` / `R - 60`), and computes `n - 1` into `ISR`:
     - For `0x31`/`0x34`: `n = 4`, so `n - 1 = 3`.
     - For `0x30`: `n = 256 - N`, so `n - 1 = 255 - N = (~N) & 0xFF`, computed in two cycles via `not x [1]` (equalizing both branch lengths to 2 ticks) followed by `in x, 8` and `in null, 8` to isolate bits 7..0 into `ISR[7:0]`.
   - It then sets `y = 0` (marking the Word 2 pass), sets `x = 15`, and jumps to `tx_clk` at `t = 0` of slot `s + 9`. After clocking bit 0 and shifting/clocking the remaining 15 bits, `OSR` is `0x0000`, `x` wraps to `0xFFFF`, and `jmp !y stop_cond` jumps to `stop_cond` at `t = 34`.
4. **Stop condition (`stop_cond`)**:
   - Drives I/O=0 at `t = 34` (`F_23 + 45`, `R_stop - 80`), raises CLK at `t = 0`, releases I/O=1 at `t = 12` (`R_stop + 60`) using `mov pins, x` (bit 0 of `0xFFFF` is 1), lowers CLK at `t = 25`, loads `y = isr` (`n - 1`), clears `ISR` (`mov isr, null`), and enters `read_byte` at `t = 48`.
5. **Reset pulse (`do_reset`)**:
   - Sets `y = 3` (4 ATR bytes) at `t = -1`, raises RST at `t = 0`, raises CLK at `t = 12` (`+60` cycles), lowers CLK at `t = 37` (`+185` cycles), lowers RST at `t = 50` (`+250` cycles), waits to `t = 98`, and falls directly into `read_byte`.
6. **Shared byte reader (`read_byte`), release pulse (`rel_pulse`), and idle slot (`idle_slot`)**:
   - Reads `y + 1` bytes of 8 bits each (50 ticks per bit across all branches: mid-byte via `bit_wait`, byte boundary via `push` + `jmp y-- read_byte` + `set x, 7 [1]`, and end-of-read via `push` + `jmp y--` + `mov x, osr` + `jmp !x rel_pulse`).
   - At the end of `read_byte`, `OSR` is `0x0000` for Read commands (all 16 bits of Word 2 shifted out) and `0x0001` for Reset (high byte of `0x0100` remains in `OSR`). `jmp !x rel_pulse` gives the extra `(8n + 1)`-th release pulse only for Read commands, then both paths execute `idle_slot` (46 ticks) and jump to `cmd_loop` at `t = 46` (`50 - 4`).

### Program Size Evolution
The initial draft had 71 instructions (separate control and Word 2 transmit loops). Sharing `tx_bit` using `y` as the pass flag, removing a redundant `mov isr, null`, folding startup into 3 instructions, and reusing `x = 0xFFFF` for the Stop I/O release trimmed the firmware to exactly 64 instructions (`0` to `63`), fitting completely inside Page 0 with no page switching required.

## `pe_sim` Runs

1. `./pe_sim run -help`: Verified all supported CLI flags (`-config`, `-mode`, `-tx`, `-stimulus`, `-cycles`, `-lines`, `-bypass`, `-sampler`, `-thread1`, `-config1`, `-tx1`).
2. `./pe_sim asm sle4442.s`: Assembled cleanly on the first attempt to 64 words (addresses 0 through 63).
3. `./pe_sim run sle4442.s` on `TASK.md` example (`0x0100`, `0x0230`, `0x00FC`, 26750 cycles, verbatim stimulus from `TASK.md` lines 246-276): Every RST and CLK edge landed at `exact_place + 1` cycle with zero drift (`pins 1 fc`, `2001 fd`, `2061 ff`, `2186 fd`, `2251 fc`, `2501 fe`, ..., `25251 fe`, `25376 fc`). RX words were `162 (0xA2), 19 (0x13), 16 (0x10), 144 (0x90), 26 (0x1A), 15 (0x0F), 195 (0xC3), 129 (0x81)`. Investigating the two single-bit differences (`0x90` vs `0x91`, `0x1A` vs `0x5A`) showed two typos in `TASK.md`'s printed stimulus (`8395 fb` instead of `8395 ff`, and `18645 fb` instead of `18645 ff`, each creating duplicate consecutive `fb` lines).
4. `./pe_sim run` Test T1 (`TASK.md` example with corrected stimulus, `d = 20`): PASS, 2 ops, 92 CLK pulses, 8 RX bytes (`0xA2, 0x13, 0x10, 0x91, 0x5A, 0x0F, 0xC3, 0x81`), `max_edge_err = 1` cycle, all limits 1-4 verified.
5. `./pe_sim run` Test T2 (Read Main from `0x00`, all 256 bytes, `data = 0xA5`, `d = 10`): PASS, 1 op, 2075 CLK pulses, 256 RX bytes, `max_edge_err = 1` cycle.
6. `./pe_sim run` Test T3 (No leading reset: Read Main `0xFF` for 1 byte with `data = 0xFF`, Read Protection `0x34`, Read Security `0x31`, `d = 15`): PASS, 3 ops, 153 CLK pulses, 9 RX bytes, `max_edge_err = 1` cycle.
7. `./pe_sim run` Test T4 (6 mixed operations with extreme byte values `0x00`, `0xFF`, `0x01`, `0x80`, `d = 10`): PASS, 6 ops, 302 CLK pulses, 24 RX bytes, `max_edge_err = 1` cycle.
8. `./pe_sim run` Test T5 (Long run: Read Main `0x01` = 255 bytes, Reset, Read Main `0x00` = 256 bytes, `d = 20`, >1M cycles): PASS, 3 ops, 4175 CLK pulses, 515 RX bytes, `max_edge_err = 1` cycle (confirming zero drift).
9. `./pe_sim run` Test T6 (Single Reset only, `d = 10`, strict glitch-free I/O verifier): PASS, 1 op, 33 CLK pulses, 4 RX bytes, `max_edge_err = 1` cycle.
10. `./pe_sim run` Test T7 (Single Read Security `0x31` with `addr = 0x81`, `data = 0xFF`, testing Start-to-1 and 1-to-Stop transitions, `d = 20`, strict glitch-free verifier): PASS, 1 op, 59 CLK pulses, 4 RX bytes, `max_edge_err = 1` cycle.
11. `./pe_sim run` Test T8 (Single Read Protection `0x34` with `addr = 0x00`, `data = 0x00`, `d = 10`, strict glitch-free verifier): PASS, 1 op, 59 CLK pulses, 4 RX bytes, `max_edge_err = 1` cycle.
12. `./pe_sim run` Test T9 (6 consecutive Resets, `d = 17`, strict glitch-free verifier): PASS, 6 ops, 198 CLK pulses, 24 RX bytes, `max_edge_err = 1` cycle.
13. `./pe_sim run` Test T10 (6 randomized mixed operations ending with Reset, `d = 13`, strict glitch-free verifier): PASS, 6 ops, 878 CLK pulses, 96 RX bytes, `max_edge_err = 1` cycle.
14. `./pe_sim run` with `-lines` on corrected `TASK.md` example (`d = 20`): Verified actual open-drain wire transitions (`lines 2270 f8`, `2501 fa`, `2645 fc`, etc.) and exact RX output `162, 19, 16, 145, 90, 15, 195, 129`.

## Program Length
64 instructions on thread 0 (thread 1 not used).

## Confusing or Potentially Wrong Items in `isa.md` (and Chip Notes)
- Nothing in `isa.md` contradicted `pe_sim`; every instruction, delay, pin-mapping rule, shift direction, and `clkdiv` tick behaved exactly as described.
- Two minor points that required careful reading in `isa.md`:
  - `out_count` applies only to `mov pins` and not to `out pins, count` (documented accurately, just easy to confuse on a first pass).
  - The lack of a `sub` or 8-bit immediate instruction meant computing `256 - N` required noticing `255 - N = (~N) & 0xFF` and masking via `in x, 8` + `in null, 8`. The v2.4 bitwise ALU (`and`, `not`) was very helpful here.
- Note on `TASK.md` (outside `isa.md`): the example stimulus listing (lines 257-269) contains two typos (`8395 fb` instead of `8395 ff`, and `18645 fb` instead of `18645 ff`), which flipped bit 0 of ATR byte 3 (`0x91` -> `0x90`) and bit 6 of data byte 0 (`0x5A` -> `0x1A`).
