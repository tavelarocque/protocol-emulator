# Notes: TI SDQ controller firmware for BQ2022A

## 1. Files read

All reading and writing stayed strictly inside `/Users/tavelarocque/census3-kits/sdq`:

1. `TASK.md` (lines 1 to 284, full read): protocol requirements for TI SDQ host reading a BQ2022A, exact cycle schedule and +-3 cycle tolerance, device presence and read-slot timing, host TX/RX FIFO word format, and required deliverables.
2. `isa.md` (lines 1 to 784, read in three chunks: 1-250, 251-520, 521-784): Protocol emulator ISA v2.4, machine state, pin modes, input synchroniser, `clkdiv`, hardware CRC register, encoding, assembler directives (`.align`, `.page`), `pe_sim` CLI flags and output format, and instruction semantics.
3. Directory listing of `/Users/tavelarocque/census3-kits/sdq` (`TASK.md`, `isa.md`, `pe_sim`).
4. Help output of `./pe_sim run -help`.

No files or directories outside `/Users/tavelarocque/census3-kits/sdq` were opened, listed, or searched. Temporary Python test scripts and TX/stimulus files were created inside this directory for simulation verification and deleted before hand-in. No rules were broken.

## 2. Design

### Clocking and cycle-exact timing
- Core clock is 10 MHz (100 ns/cycle). Setting `clkdiv=10` makes 1 tick = 10 cycles = 1 us.
- All required intervals divide cleanly by 10 cycles:
  - Transaction preamble before reset fall: 200 ticks (2000 cycles).
  - Reset pulse low: 500 ticks (5000 cycles).
  - Reset release to slot 0 (or to next transaction's 200-tick preamble when no device answers): 500 ticks (5000 cycles).
  - Bit slot period: 76 ticks (760 cycles).
- A single 2-instruction loop (`set x, N` + `jmp x-- loop [15]`) delays up to `32 * 16 = 512` ticks (5120 cycles), so every delay (200 ticks, 500 ticks, 61 ticks, 48 ticks) fits directly in 5-bit `set` immediates with no nested loops and without using `side_set` (keeping the full 4-bit delay field `[0..15]`).
- Because tick 0 executes at cycle 0 and pin writes take effect at the end of the cycle (`pins c+1`), every falling edge and reset rising edge lands at `target + 1` cycle (+1 cycle error, well inside the +-3 cycle limit, with zero cumulative drift across transactions).
- Pulse widths and sample points:
  - Write 1: P0 low for 4 ticks (40 cycles; limit 10 to 150).
  - Write 0: P0 low for 61 ticks (610 cycles; limit 600 to 700), leaving P0 high for 15 ticks (150 cycles = 15 us >= 5 us) before the next slot.
  - Read strobe: P0 low for 4 ticks (40 cycles; limit 10 to 130, and longer than the device's 5-cycle pull-down delay so wired-AND has no glitch). Sample P0 at tick +20 (200 cycles after slot start, reading synchronised level from +198 cycles, well inside device low `[+5, +400..+600]` and well past chip release `+41`).
  - Presence pulse: sample P0 at tick +81 after reset release (T + 5810 cycles, synchronised level from T + 5808, safely inside the guaranteed low window `[T + 5600, T + 6150]`).

### Pin assignment and register storage
- Thread 0 only (thread 1 is not used).
- P0: open-drain (`-mode 0=od`), driven exclusively by `set pins, 0` / `set pins, 1` (`set_base=0, set_count=1`) and read by `in pins, 1` (`in_base=0`).
- P1 to P7: push-pull (`-mode 1=pp` .. `-mode 7=pp`), used as a 7-bit scratch register written via `out pins, 7` and `mov pins, x` (`out_base=1, out_count=7`, never touching P0) and read back without synchroniser delay via `mov osr, pins` followed by `out null, 1`.
  - At the start of a transaction, `out pins, 7` stores address `A` (bits 6..0 of the host word) directly into P1..P7, while `out null, 1` and `out y, 8` extract the command (`1` for READ ROM, `2` for READ MEMORY).
  - In READ MEMORY, after reading the command CRC byte, `A` is read from P1..P7 to compute the memory byte loop counter `Y = 127 - A` (for `128 - A` iterations of `jmp y--`) using `not y`, `mov osr, y`, `out y, 7` (since `127 - A = (~A) & 0x7F` for 7-bit `A`). P1..P7 is then reused to store the 1-bit command CRC error flag while reading the memory bytes and memory CRC.

### Hardware CRC
- Configured with `crc_poly=0x8c, crc_init=0, crc_invert=0, crc_in=1` (polynomial `X^8 + X^5 + X^4 + 1`, LSB-first, init 0).
- Because `crc_in=1`, `out` never affects the CRC register, while every `in` feeds 1 bit into it.
- During `write_byte`, each shifted-out bit is also fed into the CRC via `in x, 1` (ISR is discarded afterwards). Thus:
  - For READ ROM: CRC is reset (`mov crc, null`) after writing `0x33`, then updated by `in pins, 1` across all 7 data bytes and the ROM CRC byte.
  - For READ MEMORY: CRC is reset after writing `0xCC` (and after constructing `0xF0` via `in`), then updated by `in x, 1` across `0xF0`, `A`, `0x00` and by `in pins, 1` across the command CRC byte. After checking `mov x, crc`, CRC is reset again (`mov crc, null`) and updated by `in pins, 1` across all `128 - A` memory bytes and the memory CRC byte.
- A valid CRC always leaves the 32-bit CRC register equal to 0, checked directly with `mov x, crc` and `jmp !x`.

### Bit/byte loop structure and page layout
- With default `threshold=8` and `autopull=0, autopush=0`:
  - `jmp !osre` loops exactly 8 times per written byte (after `mov osr, osr` resets `osr_count = 0`).
  - `jmp !isrf` loops exactly 8 times per read byte (after `mov isr, null` or `push` clears ISR and resets `isr_count = 0`).
- Status words `0x8000 | flags` are built after all CRCs are checked via `mov isr, null`, `in reg, 15`, `set x, 1`, `in x, 1`, `push`.
- Program is organized cleanly across 4 pages (using `.align` and `.page`):
  - Page 0 (48 instructions): `main`, host word decode, 200-tick preamble, 500-tick reset, presence check, `no_dev` (`0x8004`), and setup/dispatch to READ ROM (Page 1) or READ MEMORY (Page 2).
  - Page 1 (49 instructions): READ ROM (write `0x33`, read and push 7 ROM bytes, read ROM CRC, check CRC, push `0x8000`/`0x8001`, return to `main`).
  - Page 2 (35 instructions): READ MEMORY write phase (`0xCC`, `0xF0`, `A`, `0x00`) in one shared `write_byte` loop dispatched by `Y = 3..0`, then jump to Page 3.
  - Page 3 (60 instructions): READ MEMORY read phase (read/check command CRC, compute `127 - A`, save command CRC error in P1, reset CRC, read and push `128 - A` memory bytes, read/check memory CRC, push `0x8000 | err`, return to `main`).

## 3. Log of every `pe_sim` run

Total `pe_sim` invocations: 17.

1. `./pe_sim run -help`: printed CLI flags and confirmed `-config`, `-mode`, `-tx`, `-stimulus`, `-cycles`, `-lines`.
2. `./pe_sim asm sdq.s | wc -l`: assembled cleanly with exit code 0; output was 252 hex words (within 256-word memory).
3. `./pe_sim asm sdq.s | head -n 5`: verified first 5 assembled instruction words (`8100`, `6007`, `6181`, `6108`, `c68b`).
4. `./pe_sim asm sdq.s | tail -n 5`: verified last 5 assembled instruction words (`1eb7`, `0014`, `c882`, `1eba`, `001c`).
5. `./pe_sim run sdq.s` on the exact `TASK.md` example (READ ROM `09 3B A4 17 60 00 00 EE`, then READ MEMORY from `0x7C` returning `0E 05 30 2F`, cmd CRC `76`, mem CRC `6F`, 143520 cycles): PASS. All 154 P0 pulses matched timing limits with falling-edge error `[+1, +1]` cycles; all 13 RX words matched exactly (`0x0009..0x0000, 0x8000, 0x000E..0x002F, 0x8000`).
6. `./pe_sim run sdq.s` on no-device transitions (READ ROM no-dev, READ MEMORY `0x55` no-dev, READ ROM present with min presence `150`/`1000` and min read-0 `400`, READ MEMORY `0x7F` no-dev; 106720 cycles): PASS. 76 pulses, 11 RX words, `fall_err=[+1,+1]`, sigrok wired-AND decoder matched all wire tokens.
7. `./pe_sim run sdq.s` on presence and read-bit timing extremes (presence `600/1000`, `150/2400`, `600/2400`; alternating read-0 lengths `400`/`600`; addresses `0x7E`, `0x7F`; 185920 cycles): PASS. 195 pulses, 13 RX words, `fall_err=[+1,+1]`, wire decoder exact.
8. `./pe_sim run sdq.s` on all CRC error combinations (READ ROM bad CRC LSB/MSB -> `0x8001`; READ MEMORY bad cmd CRC only -> `0x8001`, bad mem CRC only -> `0x8002`, both bad -> `0x8003`; 355840 cycles): PASS. 389 pulses, 31 RX words (memory bytes still pushed on bad CRCs), `fall_err=[+1,+1]`, wire decoder exact.
9. `./pe_sim run sdq.s` on full 128-byte READ MEMORY from `A = 0x00` with random data and random read-0 lengths in `400..600` (830720 cycles): PASS. 1073 pulses, 129 RX words, `fall_err=[+1,+1]`, wire decoder exact.
10. `./pe_sim run sdq.s` on full 128-byte READ MEMORY `A = 0x00` (all zeros, both CRCs bad -> `0x8003`) followed by `A = 0x7F` (1 byte `0xFF`, valid -> `0x8000`; 885280 cycles): PASS. 1130 pulses, 131 RX words, `fall_err=[+1,+1]`, wire decoder exact.
11. `./pe_sim run sdq.s` on all-zero and all-`0xFF` ROM and memory payloads (428960 cycles): PASS. 500 pulses, 50 RX words, `fall_err=[+1,+1]`, wire decoder exact.
12. `./pe_sim run sdq.s` on 5-transaction random mix (`A = 0x01`, READ ROM no-dev, `A = 0x3F` bad cmd CRC, READ ROM valid, `A = 0x40` bad mem CRC; 1784640 cycles): PASS. 2269 pulses, 268 RX words, `fall_err=[+1,+1]`, zero drift over 1.78M cycles, wire decoder exact.
13. `./pe_sim run sdq.s` on 5-transaction address-bit and edge mix (`A = 0x55`, `A = 0x2A`, READ ROM, `A = 0x7F` bad mem CRC, READ ROM no-dev; 1018560 cycles): PASS. 1261 pulses, 142 RX words, `fall_err=[+1,+1]`, wire decoder exact.
14. `./pe_sim run sdq.s` on single transaction: READ ROM present (70720 cycles): PASS. 73 pulses, 8 RX words, `fall_err=[+1,+1]`.
15. `./pe_sim run sdq.s` on single transaction: READ ROM no-device (16000 cycles): PASS. 1 pulse, 1 RX word (`0x8004`), `fall_err=[+1,+1]`.
16. `./pe_sim run sdq.s` on single transaction: READ MEMORY `A = 0x7F` no-device (16000 cycles): PASS. 1 pulse, 1 RX word (`0x8004`), `fall_err=[+1,+1]`.
17. `./pe_sim run sdq.s -lines` directly on the `TASK.md` example (143520 cycles): PASS. Decoded `pe_sim`'s own wired-AND `-lines` output using sigrok's SDQ thresholds (`> 912` cycles = reset/presence, `> 380` cycles = 0, `<= 380` cycles = 1); all 156 wire pulses decoded cleanly to the exact reset pulses, presence pulses, command bytes (`33`, `CC F0 7C 00`), data bytes, and CRC bytes, and all 13 RX words matched.

No firmware bugs were encountered; the design passed on the first run and across all 13 simulation test cases.

## 4. Program length

- Active instructions in `sdq.s`: **192 instructions** (Page 0: 48, Page 1: 49, Page 2: 35, Page 3: 60).
- Assembled program image (`pe_sim asm sdq.s`): **252 words** (including 60 `nop` words inserted by `.align` between pages; fits within the 256-word memory of thread 0).

## 5. Confusing or potentially wrong items in `isa.md`

Overall `isa.md` is clear and accurate, and everything behaved as documented on the first try. A few small points caused brief hesitation:

1. **CRC polynomial bit-order wording (lines 122, 158, 164-166):** `isa.md` describes `crc_poly` as "written low power first (bit 0 is the coefficient of the highest power)". "Low power first" normally means bit 0 is the X^0 term, which contradicts the parenthetical ("bit 0 is the coefficient of the highest power"). The examples (`0x8005` -> `0xA001`, `0x07` -> `0xE0`) and the shift-right rule make the actual format clear (bit-reversed, i.e., bit 0 is the highest-degree term below X^n and bit n-1 is X^0, giving `0x8C` for `X^8 + X^5 + X^4 + 1`), so replacing "low power first" with "bit-reversed (high power in bit 0)" would avoid confusion.
2. **`push` effect on ISR shift count (line 571):** `isa.md` says `push` "clears the ISR" and later notes "A write of `isr` also sets the count to 0", implying `push` also resets the ISR shift count to 0 ("since the last push"). Stating "clears the ISR and resets its count to 0" explicitly would be slightly clearer.
3. **Cross-page jumps and `.page` directive (lines 490-496):** Because the assembler tracks `PAGE` linearly down the source listing rather than by control flow, placing `set page, n` + `jmp` ahead of other labels in the same page requires a `.page` directive right afterwards. This is documented, though easy to overlook on a first read.
4. **`pe_sim run -help` config defaults:** `isa.md` documents the non-zero defaults (`out_count=1`, `set_count=1`, `threshold=8`), whereas `pe_sim run -help` does not mention them.
