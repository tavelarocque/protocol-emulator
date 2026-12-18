# Notes: SAE J1850 VPW Receiver Firmware

## Files Read
- `TASK.md` (lines 1-254, full)
- `isa.md` (lines 1-350, 351-650, 651-784, full)
- Listed directory `/Users/tavelarocque/census3-kits/j1850_vpw_rx` (contains `TASK.md`, `isa.md`, `pe_sim`).

## Design

### Architecture
Single-thread firmware on thread 0 (`j1850_vpw_rx.s`), running at full core clock (`clkdiv=0`, 10 MHz, 10 cycles/us), with P0 left as an input and its default two-stage input synchroniser enabled. Thread 1 is not used.

### Key Ideas
1. **Constant-offset symbol width discrimination using `wait ... timeout`**:
   - Short symbol: 350 to 960 cycles. Long symbol: 970 to 1630 cycles. SOF (active): 1640 to 2390 cycles. EOD: passive > 1630 cycles (IFS >= 2800 cycles).
   - Every path from an edge (`t_e`) to the next timed `wait` is equalized to exactly `K = 34` cycles (meaning the timed `wait` begins at `t_e + 34`).
   - With `timeout = 929`, a timed wait succeeds for edges up to `t_e + 963` (covering 350..960 with 3 cycles margin at the top and 316 cycles at the bottom), and jumps to `timeout_handler` (executing at `t_e + 964`) for edges >= `t_e + 964`.
   - `X` encodes which timed wait was active (`0` = passive short, `1` = active short, `2` = passive long), so `timeout_handler` dispatches without relying on P1..P7 or clobbering `ISR` or `Y`:
     - `X = 0` -> `passive_long`: sets `X = 2` and starts a second `wait 1 pin 0 timeout` at `t_e + 966` (4 cycles before earliest long symbol at 970). A long passive symbol (970..1630) completes well before the second timeout (`t_e + 1895`). EOD (>= 2800) times out at `t_e + 1895`, well after 1630 and well before 2800.
     - `X = 1` -> `active_long`: starts an untimed `wait 0 pin 0` at `t_e + 967` (3 cycles before earliest long symbol at 970).
     - `X = 2` -> `frame_end`: EOD detected.

2. **Byte assembly, 1-byte delay buffer, and hardware CRC**:
   - Config (`run_args.txt`): `-config in_msb_first=1,out_msb_first=1,threshold=9,crc_poly=0xB8,crc_init=0xFF,timeout=929,timeout_vector=2`.
   - Each byte starts with `ISR` seeded with a 1-bit sentinel `1` (`count = 1`). After 8 data bits are shifted in MSB-first, `ISR` holds `0x01BB` and `count = 9`, making `!isrf` false (giving a free 8-bit counter and guaranteeing a nonzero value even when `BB = 0x00`).
   - `Y` holds the previous byte (`0x01PP`, or `0` before byte 0). Because `crc_in=0`, pushing the previous byte via `in y, 8; push` does not disturb the CRC register.
   - At the end of each byte (`byte_done`), `0x01BB` is saved in `X`, shifted left 8 (`in null, 8`) to `0xBB00`, copied to `OSR`, previous byte `Y` is pushed (if `Y != 0`, matched in cycle count by `byte_no_push`), `Y` becomes `0x01BB`, and 8 `out null, 1` instructions feed all 8 bits of `BB` MSB-first into the hardware CRC register.
   - SAE J1850 CRC-8 polynomial `0x1D` reversed to 8-bit hardware order is `0xB8`; init `0xFF` reversed is `0xFF`; expected residue `0xC4` reversed is `0x23` (with `crc_invert=0`, upper bits stay 0, so `mov x, crc` yields `0x0023` on a valid frame).
   - At `frame_end`, the held CRC byte in `Y` is discarded, `X = crc` is compared to `0x0023`, and `0x0100` (valid) or `0x0101` (invalid) is pushed to the RX FIFO around `t_e + 1916` (within the 2800-cycle IFS limit).

3. **Startup idle synchronization (`find_idle`)**:
   - Placed in page 1 along with `frame_end`; page 0 holds the entire hot receive loop (addresses 0..53, padded by `.align` to 64) with `PAGE = 0` throughout frame reception so `timeout_handler` always runs with `PAGE = 0`.
   - At startup, `find_idle` waits for P0 to be low (`wait 0 pin 0`) and samples P0 every 66 cycles across 32 iterations (2112 cycles total: > 1630 max passive symbol, < 2800 min IFS, and 66 << 350 min active symbol). Any active pulse restarts `find_idle`, so partial frames in progress at cycle 0 are cleanly ignored.
   - After `frame_end`, the line has already been passive for ~1900 cycles (> 1630), so it returns directly to `wait_sof`.

## pe_sim Runs (30 total)
1. `./pe_sim asm j1850_vpw_rx.s | wc -l`: assembled cleanly on first try; 95 words total (85 instructions plus 10 `.align` padding NOPs).
2. `./pe_sim asm j1850_vpw_rx.s | head -n 10`: verified first 10 encoded words and jump targets (`find_idle` at 64, `timeout_handler` at 2, `passive_long` at 25, `active_long` at 30, `frame_end` at 76, `wait_sof` at 7).
3. `pe_sim run` (`example_ok`): `TASK.md` nominal example `48 6B 10 41 0D 32 BA`. Passed: pushed `0x0048..0x0032` and `0x0100` at cycle 68318 (frame end 66400); only 1 `pins` line (`pins 0 ff`).
4. `pe_sim run` (`example_bad`): same frame with CRC `BB`. Passed: pushed `0x0048..0x0032` and `0x0101` at cycle 67677 (frame end 65760).
5. `pe_sim run` (`threshold`, `probe_w=963`): all 7 entry paths classified 963 cycles as short (`0x55` x4 in Frame 1; `0x46, 0x1D, 0x54, 0x55` in Frame 2).
6. `pe_sim run` (`threshold`, `probe_w=964`): Frame 2 (all 7 paths after nominal predecessors) classified 964 cycles as long (`0xEE, 0x89, 0xD4, 0xD5`), proving exact 1-cycle alignment across all paths. Frame 1 (consecutive 964-cycle symbols) read `0xFF` because `passive_long`'s second wait begins at `t_e + 966`, 2 cycles after a 964-cycle edge, shifting the next 964-cycle symbol to 962 (short). That 964..966 handler window lies safely inside the forbidden 961..969 gap.
7. `pe_sim run` (`threshold`, `probe_w=963` re-check): passed (same result as Run 5).
8. `pe_sim run` (`threshold`, `probe_w=967`): passed; consecutive 967-cycle symbols in Frame 1 all read as long (`0xAA` x4) and Frame 2 read `0xEE, 0x89, 0xD4, 0xD5`, confirming zero lateness for all valid long symbols (>= 970).
9. `pe_sim run` (`extremes`): 5 frames (34 words) with 5000-cycle idle start, 2800-cycle min IFS, 960/970, 350/1630, 1640/2390 SOF, 5-byte min and 12-byte max frames, `0x00`/`0xFF`/`0x55`/`0xAA` bytes, CRC=`0x00`, and bad CRC. Passed.
10. `pe_sim run` (`midframe:mid_sof_1000`): mid-SOF start (1000 cycles remaining) + partial frame + 2800 IFS + 2 frames. Passed (14 words).
11. `pe_sim run` (`midframe:mid_sof_10`): mid-SOF start (10 cycles remaining) + partial frame + 2800 IFS + 2 frames. Passed (14 words).
12. `pe_sim run` (`midframe:mid_passive_1630`): mid-passive start (1630 cycles remaining) + partial frame + 2800 IFS + 2 frames. Passed (14 words).
13. `pe_sim run` (`midframe:mid_passive_10`): mid-passive start (10 cycles remaining) + partial frame + 2800 IFS + 2 frames. Passed (14 words).
14. `pe_sim run` (`midframe:mid_passive_1`): mid-passive start (1 cycle remaining) + partial frame + 2800 IFS + 2 frames. Passed (14 words).
15. `pe_sim run` (`midframe:mid_last_active_50`): starts on final active bit (50 cycles remaining) + 2800 IFS + 2 frames. Passed (14 words).
16. `pe_sim run` (`midframe:mid_last_active_1`): starts on final active bit (1 cycle remaining) + 2800 IFS + 2 frames. Passed (14 words).
17. `pe_sim run` (`midframe:mid_worst_case_passive`): starts mid-frame with 12 alternating 1630-cycle passive / 350-cycle active symbols + 2800 IFS + 2 frames. Passed (14 words).
18. `pe_sim run` (`corner`): 5 frames (48 words, 550440 cycles) with 20000-cycle idle start, 30000-cycle IFS, all-`0x00` 12-byte frame, all-`0xFF` 12-byte frame, valid CRC=`0xFF`, single-bit error at bit 7 of byte 0, and single-bit error at bit 0 of last data byte. Passed.
19. `pe_sim run` (`random seed=100`): mid=True, 1 frame, 7 words, 102749 cycles. Passed.
20. `pe_sim run` (`random seed=101`): mid=True, 1 frame, 10 words, 127688 cycles. Passed.
21. `pe_sim run` (`random seed=102`): mid=True, 5 frames, 44 words, 471321 cycles. Passed.
22. `pe_sim run` (`random seed=103`): mid=False, 2 frames, 12 words, 152241 cycles. Passed.
23. `pe_sim run` (`random seed=104`): mid=True, 3 frames, 31 words, 327441 cycles. Passed.
24. `pe_sim run` (`random seed=105`): mid=False, 1 frame, 5 words, 68433 cycles. Passed.
25. `pe_sim run` (`random seed=106`): mid=False, 5 frames, 44 words, 422914 cycles. Passed.
26. `pe_sim run` (`random seed=107`): mid=True, 4 frames, 35 words, 404461 cycles. Passed.
27. `pe_sim run` (`random seed=108`): mid=True, 3 frames, 30 words, 321271 cycles. Passed.
28. `pe_sim run` (`random seed=109`): mid=False, 4 frames, 37 words, 332691 cycles. Passed.
29. `pe_sim run` (`max_duration`): 5x 12-byte frames of `0xAA` (all long 1630-cycle symbols, 2390 SOF, 30000 IFS, 1 bad CRC), 60 words, 933630 cycles. Passed.
30. Direct CLI `./pe_sim run j1850_vpw_rx.s -stimulus _stim.txt -cycles 76400 $(cat run_args.txt)` on the `TASK.md` example frame: verified exact output `pins 0 ff` and `rx` lines `72, 107, 16, 65, 13, 50, 256` at cycles `28012..68318`.

## Rules Check
No rules were broken. Only files inside `/Users/tavelarocque/census3-kits/j1850_vpw_rx` were read or written; temporary test helper `test_vpw.py` and `_stim.txt` were removed before hand-in.

## Program Length
- Assembled image length: **95 words** (85 instructions + 10 padding NOPs inserted by `.align` between page 0 and page 1).
- Thread 1: not used.

## Feedback on the Chip and `isa.md`
`isa.md` was clear and accurate; nothing in `isa.md` contradicted `pe_sim`. A few minor points that took extra care:
1. **`timeout_vector` numeric address in `-config`**: `pe_sim run -config` requires a raw numeric address for `timeout_vector` rather than a label name, so placing `timeout_handler` at a fixed address near 0 was necessary to keep `run_args.txt` stable while editing.
2. **Exact `wait ... timeout` boundary wording**: The phrasing "stalls for T ticks at most and jumps on tick T + 1 (with T = 0, at once), so when the pin never matches, the first instruction at `timeout_vector` executes T + 1 + delay ticks after the wait began" is accurate, though "tick T + 1" is 1-indexed (tick 1 is the cycle the `wait` starts) while the result "T + 1 + delay ticks after" is a 0-indexed delta. Testing confirmed that starting at cycle `c` with `timeout = T`, matching on `c + T` succeeds and still-wrong on `c + T` jumps so `timeout_vector` runs on `c + T + 1`.
3. **Narrow CRC register upper bits**: `isa.md` nicely documents the reversed polynomial for MSB-first CRCs, and confirms `crc_poly` and `crc_init` use the low bits for CRCs narrower than 32 bits. Explicitly mentioning that bits 31..8 remain 0 (when `crc_invert=0`) for an 8-bit CRC would make checking against a constant slightly faster to confirm.
4. **No register-to-ISR push without `in`**: `isa.md` helpfully calls out that `mov isr, x` resets the ISR shift count to 0 so `push` sends 0 instead of `x`. That subtle rule interacted directly with `crc_in=1` (since `in y, 8` would feed CRC), leading cleanly to the `crc_in=0` + `OSR` design instead.
