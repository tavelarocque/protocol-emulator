# Notes: Sony SIRC IR Receiver Firmware (`sirc_rx`)

## 1. Files Read

- `TASK.md` (lines 1-183, in full)
- `isa.md` (lines 1-784, read in three parts: 1-300, 301-600, 601-784)
- Directory listing of `/Users/tavelarocque/census3-kits/sirc_rx` (`TASK.md`, `isa.md`, `pe_sim`)

No files or paths outside `/Users/tavelarocque/census3-kits/sirc_rx` were read, listed, or searched. No rules were broken. Temporary test scripts and stimulus files (`test_runner.py`, `_stim*.txt`) were created inside the directory during testing and removed before hand-in.

## 2. Design

### Timing Analysis

The core runs at 1 MHz (1 cycle = 1 us) with default `clkdiv = 1` and default input synchronizer (2-cycle constant delay on both falling and rising edges, so pulse widths are unchanged).

Measured P0 pulse durations from `TASK.md`:
- Start burst (low): 2060 to 2740 us
- Bit 0 burst (low): 440 to 760 us
- Bit 1 burst (low): 980 to 1420 us
- Intra-frame space (high): 440 to 760 us
- End-of-frame silence (high): >= 5800 us
- Host push deadline: between first fall of frame and 4000 us after last rise

Key observation: the guard band between a 0-bit burst (max 760 us) and a 1-bit burst (min 980 us) is centered at **870 us** (110 us margin on both sides). That exact same 870 us threshold also cleanly separates an intra-frame space (max 760 us, 110+ us margin) from end-of-frame silence (min 5800 us, >4900 us margin), and triggers end-of-frame detection at ~880 us after the last rise (>3100 us before the 4000 us push deadline).

### Architecture (Single Thread, Single Page)

The firmware runs entirely on thread 0 in 59 instructions (addresses 0..58, fitting within page 0 so `PAGE` is never changed) with `-config timeout=868,timeout_vector=34`.

1. **Dual-use hardware timeout (`timeout = 868`, `timeout_vector = 34`):**
   - Before waiting for the next bit's falling edge (`wait 0 pin 0 timeout`), the firmware sets `X = 1`. If the space exceeds the timeout, `timeout_handler` sees `X != 0` and handles end-of-frame.
   - Before measuring a bit burst's rising edge (`wait 1 pin 0 timeout`), the firmware sets `X = 0`. If the burst exceeds the timeout, `timeout_handler` sees `X == 0` (`jmp !x bit_is_one`), shifts a `1` bit into `ISR`, waits for the burst to end (`wait 1 pin 0`), and rejoins the main bit loop at `got_bit`.
   - Because `wait 0 pin 0 timeout` is followed by `set x, 0` (1 cycle) and `wait 1 pin 0 timeout`, a burst of length `L` succeeds iff `L <= timeout + 2` (= 870 us) and times out iff `L >= timeout + 3` (= 871 us), giving 110 us margin above max 0-burst (760 us) and 109 us margin below min 1-burst (980 us).
   - Because P0 is checked exclusively with `wait 0/1 pin 0`, unused pins P1..P7 are never read and cannot affect decoding.

2. **Start burst and single unified bit loop:**
   - `frame_start` waits for the start burst (`wait 0 pin 0`, `wait 1 pin 0`), clears `ISR`, and sets `Y = 20` (remaining-bit countdown).
   - Each received bit shifts into `ISR` LSB-first (default `in_msb_first = 0`) and decrements `Y` (`jmp y-- check_y`).
   - When `Y == 13` (after 7 bits = command): `in null, 9` right-justifies `cmd[6:0]` into `ISR[6:0]`, `mov osr, isr` saves `0x0000 | cmd[6:0]` in `OSR`, and `mov isr, null` clears `ISR` for the remaining bits.
   - When `Y == 0` (after 20 bits): the loop exits immediately to `done_20` without waiting for an end-of-frame timeout (pushing both words within 22 us of bit 19's rising edge).

3. **Word assembly for 12, 15, and 20 bits:**
   - **12-bit frame** (space timeout with `Y == 8`): `ISR` holds `{addr[4:0], 11'b0}`. `in null, 11` right-justifies it to `0x0000 | addr[4:0]`, saved in `Y`. Word 1 is built from `OSR` (`cmd`) and `set x, 12` (`in x, 8` twice) and pushed, then `in y, 16; push` sends Word 2.
   - **15-bit frame** (space timeout with `Y == 5`): `ISR` holds `{addr[7:0], 8'b0}`. `in null, 8` right-justifies it to `0x0000 | addr[7:0]`, saved in `Y`. Word 1 uses `set x, 15` and shares `finish_push` with the 12-bit path.
   - **20-bit frame** (`Y == 0` at `done_20`): `ISR` holds `{ext[7:0], addr[4:0], 3'b0}`. This is saved in `Y`, Word 1 (`{20, 0, cmd[6:0]}`) is built from `OSR` and pushed (freeing `OSR`), and then `Y` is loaded into `OSR` and repacked into `ISR` via `out null, 3; out x, 5; in x, 5; in null, 3; out x, 8; in x, 8; push`, producing `{ext[7:0], 3'b0, addr[4:0]}` as required.

## 3. `pe_sim` Runs (19 total)

1. `./pe_sim run -help`
   Checked exact CLI flags and syntax; matched `isa.md`.
2. `./pe_sim asm sirc_rx.s | nl -v 0`
   Assembled cleanly on first attempt: 59 instructions (addresses 0..58). Verified `timeout_handler` is at address 34 (`0077`, `jmp !x 55`).
3. `task_examples` (3 frames: `TASK.md` 12-bit `0x0C2C/0x001A`, 15-bit `0x0F0B/0x0097`, 20-bit `0x1439/0xE51A`, nominal `u = 600`, 134,600 cycles)
   PASS. All 6 words exact, no `rx1` or pin changes, max push after rise = 892 us (3108 us before 4000 us deadline).
4. `extreme_patterns` (12 frames: all-0, all-1, alternating `0x55/0x2A` across 12, 15, and 20 bits, 541,800 cycles)
   PASS. All 24 words exact, max push after rise = 892 us.
5. `u540_short_burst_long_space` (7 frames, `u = 540`, every burst 100 us short and every space 100 us long, 75u repeat including back-to-back all-1 20-bit frames, 277,710 cycles)
   PASS. All 14 words exact, max push after rise = 892 us.
6. `u540_long_burst_short_space` (7 frames, `u = 540`, every burst 100 us long and every space 100 us short, 75u repeat, 277,810 cycles)
   PASS. All 14 words exact, max push after rise = 892 us.
7. `u660_long_burst_short_space` (7 frames, `u = 660`, bursts 100 us long: 0-burst = 760 us, 1-burst = 1420 us, start = 2740 us, first fall at cycle 20000, 356,090 cycles)
   PASS. All 14 words exact, max push after rise = 892 us.
8. `u660_short_burst_long_space` (7 frames, `u = 660`, spaces 100 us long: space = 760 us, first fall at cycle 20000, 355,990 cycles)
   PASS. All 14 words exact, max push after rise = 892 us.
9. `walking1_12bit` (12 frames with single `1` bit in each position 0..11, 523,900 cycles)
   PASS. All 24 words exact, max push after rise = 892 us.
10. `walking1_15bit` (15 frames with single `1` bit in each position 0..14, 662,500 cycles)
    PASS. All 30 words exact, max push after rise = 891 us.
11. `walking1_20bit` (20 frames with single `1` bit in each position 0..19, 893,500 cycles)
    PASS. All 40 words exact, max push after rise = 22 us (3978 us margin).
12. `long_gaps_and_repeats` (5 frames with 200 ms inter-frame gaps, 75u repeats, mixed `u` and lengths, 683,300 cycles)
    PASS. All 10 words exact, max push after rise = 892 us.
13. `fuzz_50_frames_extreme_jitter` (50 randomized frames across 12/15/20 bits, varying `u` in 540..660, adversarial +/-50 us per-edge jitter, varying gaps, 3,526,550 cycles)
    PASS. All 100 words exact, max push after rise = 892 us.
14. `direct_table_extremes_5800_silence` (6 frames combining exact min/max piece durations from `TASK.md`'s table independently, e.g. 440 us burst + 440 us space and 760 us burst + 760 us space, with exact 5800 us silence, 197,000 cycles)
    PASS. All 12 words exact, max push after rise = 892 us.
15. Exact burst-threshold check (`L = 870` us on bit 0 of a 12-bit frame)
    Decoded as bit 0 (`0x0c00`, `0x0000`), confirming exact calculated threshold.
16. Exact burst-threshold check (`L = 871` us on bit 0 of a 12-bit frame)
    Decoded as bit 1 (`0x0c01`, `0x0000`), confirming 1-cycle sharp crossover at 870/871 us.
17. `./pe_sim run sirc_rx.s -stimulus _stim17.txt -cycles 31400 $(cat run_args.txt)` (exact `TASK.md` 12-bit example table shifted by +1000)
    Output: `rx 22290 3116` (`0x0C2C`) and `rx 22292 26` (`0x001A`), 890 and 892 us after last rise (21400).
18. `./pe_sim run sirc_rx.s -stimulus _stim18.txt -cycles 56800 $(cat run_args.txt)` (single 15-bit frame `0x0B/0x97` at cycle 20000 with P1..P7 held high = `0xff`/`0xfe`)
    Output: `rx 46089 3851` (`0x0F0B`) and `rx 46091 151` (`0x0097`), confirming immunity to P1..P7 levels.
19. `./pe_sim run sirc_rx.s -stimulus _stim19.txt -cycles 43600 $(cat run_args.txt)` (single 20-bit frame `0x39/0x1A/0xE5` at cycle 1000)
    Output: `rx 34614 5177` (`0x1439`) and `rx 34622 58650` (`0xE51A`), 14 and 22 us after last rise (34600).

## 4. Program Length

- Thread 0 (`sirc_rx.s`): **59 instructions** (addresses 0..58, single page).
- Thread 1: not used.

## 5. Feedback on the Chip and `isa.md`

Overall `isa.md` was clear, accurate, and matched `pe_sim` to the single cycle (every timing calculation and shift-register behavior worked on the first try). A few small observations:

- **No `jmp pin` condition:** Unlike RP2040 PIO (which `isa.md` compares against in the opening table), `jmp` has no `pin` condition. Noting this in the RP2040 comparison table would be helpful for programmers familiar with PIO. In this task, `wait ... timeout` with a flag in `X` turned out to be cleaner anyway.
- **Numeric `timeout_vector` in `-config`:** `timeout_vector` must be passed as a raw numeric instruction address in `run_args.txt` rather than a label name, so any edit before `timeout_handler` requires updating `run_args.txt` manually after checking `pe_sim asm`.
- **Single-cycle `wait ... timeout` precision:** The prose in `isa.md` explaining that a wait with `timeout = T` stalls for at most `T` ticks and jumps on tick `T + 1` (plus the 2-cycle synchronizer) is accurate and unambiguous; testing verified the exact 870/871 us boundary.
- **Relative link in `isa.md`:** Line 449 links to `playground.html`, which is absent in this standalone directory (expected given `TASK.md`'s note).
