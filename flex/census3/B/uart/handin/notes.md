# Notes: UART Receiver (8N1) Firmware

## 1. Files Read

1. `TASK.md` (lines 1 to 183, full file): read the 8N1 UART receiver specification, pin assignment (P0 input), bit-time range (`D` from 32 to 10000 cycles at 10 MHz, sender clock `T` within +/-3% of `D`), inter-frame spacing (0 to 20 D), framing error and break rules, host TX/RX FIFO word format, push deadline (`9 T` to `end + 2 D`), and hand-in deliverables.
2. `isa.md` (lines 1 to 400, then lines 401 to 784, full file): read the protocol emulator v2.4 architecture, input synchroniser behavior (2-cycle delay), per-thread registers (`X`, `Y`, `OSR`, `ISR`), shift direction defaults (LSB first, `threshold = 8`), `jmp !isrf`, `wait ... timeout` with `timeout = 0`, `push` right-justification of arbitrary ISR bit counts, and `pe_sim` CLI flags.

No files outside `/Users/tavelarocque/census3-kits/uart` were read, listed, or searched. No rules were broken.

## 2. Design

### Architecture and Register Allocation

The receiver fits in a single thread (thread 0, 27 instructions, all in Page 0) with the default configuration except `-config timeout_vector=22`.

- **Synchroniser:** P0 uses the default two-cycle input synchroniser (no `-bypass`). The constant +2 cycle delay shifts both the start-bit edge and all subsequent bit edges identically, so relative bit timing is unaffected, and the +2 cycle offset on push timing easily stays inside `[9 T, end + 2 D]`.
- **Registers during reception:**
  - `Y`: holds the full-bit delay loop count `F = D - 4`.
  - `OSR`: holds the half-bit delay loop count `H = (D >> 1) - 1`.
  - `X`: used as the inner delay loop counter and scratch for loading bit 8 on framing errors.
  - `ISR`: shifts in the 8 data bits LSB first (default `in_msb_first = 0`) and also acts as the 8-bit loop counter via `jmp !isrf bit_loop` (default `threshold = 8`). Using `!isrf` frees `Y` to permanently store `F`.

### Startup (Instructions 0..9)

At reset, the host has queued `D` (32 to 10000) in the TX FIFO, and the first start bit cannot fall before cycle 1000. Startup runs in cycles 0..9:

1. `pull` loads `D` into `OSR`; `mov y, osr` copies `D` into `Y`.
2. Four `jmp y--` instructions (each targeting the next instruction) decrement `Y` to `D - 4`.
3. `out null, 1` shifts `OSR` right by 1 (`D >> 1 = floor(D / 2)`), `mov x, osr` copies it to `X`, `jmp x--` decrements `X` to `(D >> 1) - 1`, and `mov osr, x` stores `H` in `OSR`.

### Cycle-Exact Bit Timing (Instructions 10..21)

Let `t0` be the wire falling-edge cycle of a start bit and `t0_s = t0 + 2` be the cycle when synchronized P0 falls and `wait 0 pin 0` completes:

- `t0_s + 0`: `wait 0 pin 0`
- `t0_s + 1`: `mov x, osr` (`X = H = floor(D / 2) - 1`)
- `t0_s + 2 .. t0_s + H + 2`: `half_loop: jmp x-- half_loop` (`H + 1` cycles)
- Each iteration of `bit_loop`:
  - `mov x, y` (1 cycle)
  - `full_loop: jmp x-- full_loop` (`F + 1 = D - 3` cycles)
  - `in pins, 1` (1 cycle)
  - `jmp !isrf bit_loop` (1 cycle)
- Data bit 0 (`k = 1`) is sampled at offset `H + F + 5 = floor(D / 2) + D`.
- Subsequent data bits (`k = 2..8`) are sampled every `F + 4 = D` cycles, at offset `floor(D / 2) + k * D`.
- After data bit 7, `jmp !isrf bit_loop` falls through; `mov x, y` and `stop_loop: jmp x-- stop_loop` wait another `D - 2` cycles, placing `wait 1 pin 0 timeout` at offset `floor(D / 2) + 9 * D` (nominal `9.5 * D`, or `9.5 * D - 0.5` for odd `D`).

### Stop Bit, Framing Errors, and Breaks (Instructions 19..26)

At offset `floor(9.5 * D)`, `wait 1 pin 0 timeout` executes with default `timeout = 0` and `timeout_vector = 22` (`err_handler`). This tests only P0 (independent of P1..P7) in 1 cycle without touching `X`, `Y`, `OSR`, or `ISR`:

- **Stop bit high (valid frame):** `wait 1 pin 0 timeout` succeeds in 1 cycle. `push` runs at `t0_s + floor(9.5 * D) + 1`, right-justifying the 8 bits in `ISR` to `0x0000 | data` and clearing `ISR`. `jmp frame` returns to `wait 0 pin 0` at offset `floor(9.5 * D) + 3`.
  - Worst-case back-to-back fast sender (`D = 32`, `T = 0.97 * 32 = 31.04`): next start bit falls at offset `round(10 * T) = 310`; `wait 0 pin 0` is already active at offset `304 + 3 = 307` (3 cycles of margin).
  - Worst-case slow sender (`D = 32`, `T = 1.03 * 32 = 32.96`): stop bit begins at offset `round(9 * T) = 297`; stop bit is sampled at `304` (7 cycles of margin).
- **Stop bit low (framing error or break):** `wait 1 pin 0 timeout` immediately jumps to `err_handler` (address 22):
  - `set x, 1` and `in x, 1` shift a `1` bit into bit 15 of `ISR`, increasing the ISR bit count from 8 to 9 (`{1, d7..d0}` in bits 15..7).
  - `wait 1 pin 0` waits until the low stop bit (at `10 T`) or break (at `12 D..40 D`) ends and the line returns high.
  - `push` right-justifies all 9 bits from `ISR`, producing `0x0100 | data` (which is `0x0100` for a break since all 8 sampled data bits were 0), and clears `ISR`. This occurs about 3 cycles after the line goes high, well within `[9 T, end + 2 D]`.
  - `jmp frame` returns to `wait 0 pin 0` well within the guaranteed `>= D` idle-high period after any framing error or break.

### Mistakes Found During Design

None in simulation; every assembled test passed on the first try. During pre-coding analysis, checking back-to-back fast-sender timing at `D = 32` (`T = 31.04`) showed that sampling at `9.5 * D` leaves only 6 cycles before the next start bit at offset 310, which motivated using `wait 1 pin 0 timeout` (with `timeout = 0`) so stop-bit sampling and branching takes only 1 cycle and reaches `wait 0 pin 0` by offset 307.

## 3. `pe_sim` Runs (31 Total)

1. `./pe_sim run -help`: verified CLI flags (`-config`, `-tx`, `-stimulus`, `-cycles`, etc.).
2. `./pe_sim asm uart.s`: assembled cleanly into 27 16-bit words (addresses 0..26, `err_handler` at address 22).
3. `TASK.md` single-frame example (`D=100`, `T=100`, byte `0x48`, `N=4400`): output `pins 0 ff` and `rx 1953 72` (`0x0048`, within `[1900, 2200]`, matching hand calculation `1002 + 950 + 1 = 1953`).
4. `TASK_multi_example` (`D=100`, `T=100`, `'H'`, `'i'`, break `15D`, FE `0x80`, `'!'`): PASS, 5/5 words (`0x0048, 0x0069, 0x0100, 0x0180, 0x0021`), margins early +53, late +197.
5. `D32_exact_14_b2b` (`D=32`, `T=32.0`, 14 back-to-back varied bytes): PASS, margins early +19, late +77.
6. `D32_fast3pct_14_b2b` (`D=32`, `T=31.04`, 14 back-to-back varied bytes): PASS, margins early +28, late +68.
7. `D32_slow3pct_14_b2b` (`D=32`, `T=32.96`, 14 back-to-back varied bytes): PASS, margins early +11, late +87.
8. `D32_fast3pct_14_zeros` (`D=32`, `T=31.04`, 14 back-to-back `0x00` frames): PASS, margins early +28, late +68.
9. `D32_slow3pct_14_zeros` (`D=32`, `T=32.96`, 14 back-to-back `0x00` frames): PASS, margins early +11, late +87.
10. `D32_fast3pct_FE_breaks` (`D=32`, `T=31.04`, 11 events mixing normal, 0-gap into `12D`/`40D` breaks, and framing errors with `D` idle): PASS, margins early +28, late +61.
11. `D32_slow3pct_FE_breaks` (`D=32`, `T=32.96`, 11 events mixing normal, breaks, and framing errors): PASS, margins early +11, late +61.
12. `D33_fast3pct_14_b2b` (`D=33`, `T=32.01`, min odd `D`, 14 back-to-back frames): PASS, margins early +28, late +71.
13. `D33_slow3pct_14_b2b` (`D=33`, `T=33.99`, min odd `D`, 14 back-to-back frames): PASS, margins early +11, late +90.
14. `D33_slow3pct_FE_breaks_latest` (`D=33`, `T=33.99`, start at `1000 + 3*D`, starting with a break, FE, `40D` break): PASS, margins early +11, late +63.
15. `D87_fast3pct_mixed` (`D=87`, `T=84.39`, 14 mixed frames/FE/breaks with fractional gaps `0..20D`): PASS, margins early +70, late +171.
16. `D87_slow3pct_mixed` (`D=87`, `T=89.61`, 14 mixed frames/FE/breaks with fractional gaps `0..20D`): PASS, margins early +23, late +171.
17. `D43_fast3pct_consec_breaks_FE` (`D=43`, `T=41.71`, consecutive breaks and consecutive FEs): PASS, margins early +36, late +83.
18. `D1042_fast3pct_mixed` (`D=1042`, `T=1010.74`, start at `1000 + 3*D`, 6 mixed events): PASS, margins early +806, late +2081.
19. `D1042_slow3pct_mixed` (`D=1042`, `T=1073.26`, 6 mixed events including `40D` break): PASS, margins early +243, late +2081.
20. `D32_P1to7_low` (`D=32`, `T=31.04`, stimulus bits 1..7 set to 0 instead of 1, 6 mixed events): PASS, confirming P1..P7 are completely ignored; margins early +28, late +61.
21. `D10000_fast3pct_mixed` (`D=10000`, `T=9700.0`, max `D`, 5 mixed events): PASS, margins early +7703, late +19997.
22. `D10000_slow3pct_mixed` (`D=10000`, `T=10300.0`, max `D`, start at `1000 + 3*D`, `40D` break): PASS, margins early +2303, late +19997.
23. `D9999_slow3pct_mixed` (`D=9999`, `T=10298.97`, max odd `D`, 5 mixed events): PASS, margins early +2303, late +19995.
24. `D100_walking_bits_normal` (`D=100`, `T=100.0`, walking-1 and walking-0 bytes `0x01..0x80`, `0xFE..0xDF`): PASS, margins early +53, late +247.
25. `D32_fast3pct_walking_FE` (`D=32`, `T=31.04`, 14 framing-error frames covering all walking-1 bit positions and remaining walking-0 bytes): PASS, margins early +34, late +62.
26. `D32_slow3pct_single_frame` (`D=32`, `T=32.96`, single `0x00` frame starting at `1000 + 3*D`): PASS, margins early +11, late +87.
27. `D32_fast3pct_single_FE` (`D=32`, `T=31.04`, single framing error `0x01`): PASS, margins early +34, late +62.
28. `D32_slow3pct_single_break_40D` (`D=32`, `T=32.96`, single `40D` break): PASS, margins early +987, late +61.
29. `D32_fast3pct_14_0xFF_b2b` (`D=32`, `T=31.04`, 14 back-to-back `0xFF` frames): PASS, margins early +28, late +68.
30. `D32_slow3pct_14_0xFF_b2b` (`D=32`, `T=32.96`, 14 back-to-back `0xFF` frames): PASS, margins early +11, late +87.
31. `D4096_fast3pct_mixed` (`D=4096`, `T=3973.12`, power-of-2 `D`, 6 mixed events): PASS, margins early +3157, late +8189.

Every test also verified that `pins 0 ff` was the only pin-output line (no pins driven).

## 4. Program Length and Observations on the Chip / `isa.md`

- **Program length:** 27 instructions (`uart.s`, thread 0 only; no thread 1 program).
- **Confusing or minor issues in `isa.md`:**
  1. `out` shift fill behavior is only implied: `isa.md` says "Without `autopull`, an `out` past that point still shifts: it gives what is left of the 16-bit word, then zeros", which implies zeros shift into the vacated high bits of `OSR` (on right shift), but it would be clearer to state explicitly that `OSR` zero-fills on shift (important when using `out null, 1` + `mov x, osr` as a logical right shift).
  2. `timeout_vector` must be supplied as a numeric instruction address in `-config timeout_vector=22`, and `pe_sim asm` outputs raw hex words without addresses or symbol offsets. Counting instruction addresses by hand whenever a program is edited is error-prone; printing addresses in `pe_sim asm` (or allowing label names in `-config timeout_vector=...`) would make timed waits much nicer to use.
  3. Number bases in `pe_sim` are slightly inconsistent across options/outputs: `-inputs` requires a `0x` prefix for hex, `-stimulus` assumes hex without `0x`, `pins` prints hex, and `rx` prints decimal. All of this is accurately documented in `isa.md`, so nothing was wrong, just easy to trip over.
  4. In the `mov` section of `isa.md`, the last two bullet points repeat the same statement about writing `isr` or `osr` resetting the shift count (first specifically for `mov isr, isr` / `mov osr, osr`, then generally for any write to `isr` or `osr`).
  5. Otherwise, `isa.md` was clear, accurate, and matched `pe_sim` to the exact clock cycle on every feature used (`wait ... timeout` with `timeout = 0`, 2-cycle input synchroniser, `jmp !isrf`, `out null, 1`, and `push` right-justifying 9 bits from `ISR`).
