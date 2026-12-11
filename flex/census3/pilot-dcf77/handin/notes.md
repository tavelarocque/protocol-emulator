# DCF77 Firmware Notes

## Files Read

All reads stayed strictly inside `/Users/tavelarocque/census3-kits/pilot-dcf77`:

1. `TASK.md` (lines 1-141, in full): DCF77 signal timing, startup and end-of-run rules, 16-bit RX FIFO word format, timing deadline (0 to 500 ms after rising edge), simulator invocation format, and hand-in deliverables.
2. `isa.md` (lines 1-300, 301-600, 601-784, in full): Protocol emulator ISA v2.4, machine state, pin modes, 2-cycle input synchroniser (resets high), per-thread config (`clkdiv`, `timeout`, `timeout_vector`, `in_base`, `threshold`), instruction encodings, assembler syntax, and `pe_sim` CLI flags.

No files outside this directory were accessed, listed, or searched, and no rules were broken.

## Design

### Clocking and Timing Budget

The core clock is 100 kHz (1 cycle = 0.01 ms, 1 ms = 100 cycles). Setting `clkdiv=100` gives 1 tick = 1 ms (100 cycles), so delays and `wait ... timeout` values are directly in milliseconds.

- **Pulse width discrimination:** A 0-pulse lasts 70 to 130 ms; a 1-pulse lasts 170 to 230 ms. Sampling P0 at ~150 ms after the rising edge separates them cleanly:
  - Synchroniser latency (2 cycles = 0.02 ms) plus `clkdiv=100` polling latency (0 to 1.00 ms) means a rising edge is detected at `t_rise + [0.02, 1.02] ms`.
  - After `wait 1 pin 0` completes on tick `T`, `got_pulse` runs `set x, 9 [7]` (8 ticks) followed by `delay: jmp x-- delay [13]` (10 * 14 = 140 ticks).
  - Entering from `on_gap` (`wait 1 pin 0` falls through), `in pins, 1` executes at `T + 149` (`t_rise + [149.02, 150.02] ms`).
  - Entering from the normal loop (`wait 1 pin 0 timeout` then `jmp got_pulse`), `in pins, 1` executes at `T + 150` (`t_rise + [150.02, 151.02] ms`).
  - This gives at least 19.0 ms margin after the longest 0-pulse (130.02 ms) and at least 18.9 ms margin before the shortest 1-pulse ends (170.02 ms).
  - `push` runs 2 ticks later, at `t_rise + [151.02, 153.02] ms`, well within the `[0, 500] ms` requirement.

- **Gap (minute marker / missed pulse) detection:**
  - Normal rising-to-rising interval is 960 to 1040 ms; pulse width is 70 to 230 ms.
  - Waiting for low (`wait 0 pin 0`) before `wait 1 pin 0 timeout`:
    - In the unsynced loop, the timed wait starts at `t_rise + [70, 230] ms`, so normal wait time is at most `1040 - 70 = 970 ms` (plus ~1 tick), while a gap wait time is at least `1960 - 230 = 1730 ms`.
    - In the synced loop, the timed wait starts at `max(t_rise + ~155 ms, t_fall)`, so normal wait time is at most ~885 ms and gap wait time is at least ~1730 ms.
  - Setting `timeout=1350` (1350 ms) leaves ~380 ms of margin on both sides.
  - On timeout, hardware jumps to `timeout_vector=5` (`on_gap`), which sets `y = 1` and waits (without timeout) for the next rising edge. It never pushes on timeout alone, so at the end of a run (1500 ms low after the last pulse) no spurious word is ever pushed.

- **Startup handling:**
  - At reset, the 2-cycle input synchroniser holds 1 for cycles 0 and 1, and P0 may also start high in a cut-short pulse.
  - `init` begins with `wait 0 pin 0` (no timeout) to wait past both the reset synchroniser ones and any cut-short pulse, followed by `wait 1 pin 0` (no timeout) to lock onto a pre-marker rising edge.
  - Even if external P0 starts low at cycle 0 and rises within the first tick (before cycle 100), swallowing that first pulse still leaves at least 2 of the guaranteed 3+ pre-marker pulses before the first minute marker, so `unsync` still catches a pre-marker pulse and times out cleanly on the first marker gap.
  - Nothing is pushed until after `on_gap` is reached for the first time.

- **Word packing:**
  - With default `in_msb_first=0` (LSB-first) and `in_base=0`, `in pins, 1` puts the pulse bit into the ISR first, `in y, 1` puts the minute-marker flag in second, and `push` right-justifies the 2 shifted bits into bits `[1:0]` with bits `[15:2]` = 0:
    - `0x0000`: normal short pulse
    - `0x0001`: normal long pulse
    - `0x0002`: short pulse after gap
    - `0x0003`: long pulse after gap (e.g., after a missed pulse mid-minute)

- **Configuration (`run_args.txt`):**
  `-config clkdiv=100,timeout=1350,timeout_vector=5`
  Pin P0 defaults to input mode (`in`) and no pins are driven.

### Adjustments Made

In the first draft of `dcf77.s`, `set x, 9 [8]` put the sampling point at `T + 150` / `T + 151` (`150.02..152.02 ms`). Changing the delay from `[8]` to `[7]` centered the two paths symmetrically around `150.0 ms` (`149.02..151.02 ms`). No functional bugs were encountered during testing.

## Log of `pe_sim` Runs

1. `./pe_sim run -help`
   Showed all simulator flags (`-bypass`, `-config`, `-cycles`, `-inputs`, `-lines`, `-mode`, `-sampler`, `-stimulus`, `-thread1`, `-tx`, etc.).
2. `./pe_sim asm dcf77.s` (initial draft with `set x, 9 [8]`)
   Assembled cleanly into 16 words; verified `on_gap` is at address 5 (`c101` = `set y, 1`) and all opcodes/delays match `isa.md`.
3. `./pe_sim run dcf77.s -stimulus stim_test1.txt -cycles 1060000 -config clkdiv=100,timeout=1350,timeout_vector=5`
   Basic signal: 3 pre-marker pulses, gap, 4 pulses (0, 1, 0, 0), gap, 1 long pulse (1), then 1500 ms low. Output: `pins 0 ff` and exact expected RX words `2, 1, 0, 0, 3` at cycles `425300, 525400, 625400, 725400, 925300` (153 to 154 ms after each rising edge). No pre-marker or trailing spurious words.
4. `./pe_sim asm dcf77.s` (after tuning `set x, 9 [8]` to `set x, 9 [7]`)
   Assembled cleanly into 16 words; word 7 changed from `d089` to `ce89`, all addresses unchanged (`on_gap` still at 5).
5. Test A (`stim_a.txt`, 1,248,000 cycles): P0 starts high for 230 ms (max cut-short pulse), 3 pre-marker pulses, then reported pulses with min/max widths and intervals. Passed: 5 words, latency `[15200, 15300]` cycles, `pins 0 ff`.
6. Test B (`stim_b.txt`, 745,900 cycles): 1-cycle cut-short high pulse at cycle 0, first rising edge at 999 ms, 3 pre-marker pulses, then gap and reported pulses. Passed: 2 words, latency `[15200, 15300]` cycles, `pins 0 ff`.
7. Test C (`stim_c.txt`, 750,001 cycles): P0 starts low at cycle 0 and rises at cycle 1, 3 pre-marker pulses, gap, reported pulses. Passed: 3 words, latency `[15199, 15299]` cycles, `pins 0 ff`.
8. Test D (`stim_d.txt`, 650,050 cycles): P0 starts low at cycle 0 and rises at cycle 50 (within tick 0..1), 3 pre-marker pulses, gap, reported pulses. Passed: 2 words, latency `[15150, 15250]` cycles, `pins 0 ff`.
9. Test E (`stim_e.txt`, 3,600,099 cycles): Extreme timing corners (70/130/170/230 ms widths; 960/1040/1960/2040 ms intervals; worst-case 730 ms and 970 ms normal lows and 1730 ms gap lows both pre-marker and post-marker; sub-tick rising edge phases mod 100 = 0, 1, 97, 98, 99; ending on a 70 ms 0-pulse). Passed: 21 words, latency `[15102, 15301]` cycles, `pins 0 ff`.
10. Test F (`stim_f.txt`, 1,400,000 cycles): Missed pulses mid-minute producing `0x0003` and `0x0002`, back-to-back gaps, and ending with a single 230 ms pulse right after a gap (`0x0003`) plus 1500 ms low. Passed: 6 words, latency `[15200, 15300]` cycles, `pins 0 ff`.
11. Test G (`stim_g.txt`, 20,198,100 cycles): Full-scale ~202 s realistic DCF77 signal with cut-short pulse, 10 pre-marker pulses, 3 whole minutes, a missed pulse mid-minute followed by a 1-pulse (`0x0003`), 10 trailing pulses, randomized +/- 20 ms jitter and randomized valid widths. Passed: 186 words, latency `[15107, 15301]` cycles, `pins 0 ff` (sim time 1.96 s).
12. Test H (`stim_h.txt`, 23,292,000 cycles): Full-scale ~233 s signal with cut-short pulse, 50 pre-marker pulses, 3 whole minutes, and 1 trailing 230 ms pulse. Passed: 178 words, latency `[15115, 15301]` cycles, `pins 0 ff` (sim time 2.23 s).

All temporary test scripts and stimulus files were deleted after verification.

## Program Length

16 instructions (16 words, all within page 0).

## Notes on `isa.md` and the Chip

Nothing in `isa.md` contradicted `pe_sim` during any test; every timing detail (2-cycle input synchroniser, `clkdiv` tick cadence, `wait ... timeout` reload and jump timing, `[delay]` on `set` and `jmp x--`, and LSB-first `in` + `push` right-justification) matched the simulator to the exact cycle.

Two minor points that were slightly rough or underspecified:

1. `timeout_vector` must be passed as a numeric instruction address in `-config` rather than a symbolic label name, so editing instructions before the timeout handler requires manually recounting addresses (or checking `pe_sim asm` output) and updating `run_args.txt`.
2. In `isa.md` (section "Assembler syntax"), `-stimulus FILE` does not explicitly state what pin level is used before the first line's cycle if the first line is not at cycle 0 (presumably `-inputs`, default `0xFF`). Also, `pe_sim run -help` does not mention the output format (`pins` in hex, `rx` word in decimal), though `isa.md` documents it clearly.
