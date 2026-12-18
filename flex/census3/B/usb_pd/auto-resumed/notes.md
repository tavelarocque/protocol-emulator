# Notes: USB Power Delivery Receiver Firmware

## 1. Files Read

Only files inside `/Users/tavelarocque/census3-kits/usb_pd` were accessed:
- `TASK.md` (lines 1-285, read in full)
- `isa.md` (lines 1-784, read in three parts: 1-300, 301-600, 601-784)
- Directory listing of `/Users/tavelarocque/census3-kits/usb_pd`
- `./pe_sim run -help` output

No files, directories, repositories, or web resources outside `/Users/tavelarocque/census3-kits/usb_pd` were opened, listed, or searched. No rules were broken.

## 2. Architecture and Design

### Two-thread split over shared push-pull pins

Because `TASK.md` allows all RX words to come from thread 1 and specifies that P1..P7 are unconnected (with P0 kept strictly as an input), the firmware splits cleanly across both threads:

- **Thread 0 (`usb_pd.s`)**: Dedicated, cycle-exact BMC bit receiver on `P0`. It drives `P1` (decoded bit) and `P2` (strobe) as push-pull outputs (`set_base=1, set_count=2`). Because Thread 0 never executes variable-time protocol logic, its BMC timing is deterministic to the exact clock cycle.
- **Thread 1 (`usb_pd_t1.s`)**: Consumes bits from `P1`/`P2`, synchronizes to the preamble and SOP*, decodes 4b5b symbols, extracts Header NDO, computes IEEE 802.3 CRC-32 using Thread 1's hardware CRC register, consumes EOP, and pushes all host words to Thread 1's RX FIFO. Thread 1 uses `P3..P7` (configured as push-pull, `out_base=3, out_count=5, set_base=3, set_count=5`) as a 5-bit packet state register `S`, completely disjoint from Thread 0's `P1..P2`.

### BMC timing analysis (Thread 0)

At 50 MHz (20 ns/cycle):
- Bit rate range: 270 to 330 kbit/s, with up to +/-0.25% steady drift after preamble:
  - Slowest UI: `50,000 / (270 * 0.9975) = 185.65` cycles; slowest half-UI = `92.83` cycles.
  - Fastest UI: `50,000 / (330 * 1.0025) = 151.14` cycles.
- Edge jitter: +/-150 ns (+/-7.5 cycles), giving up to +/-15 cycles between two consecutive edges:
  - Longest possible half-UI interval (bit `1`): `92.83 + 15.0 = 107.83` cycles.
  - Shortest possible full-UI interval (bit `0` or start-to-start of `1`): `151.14 - 15.0 = 136.14` cycles.

Because `107.83` and `136.14` are separated by a 28.3-cycle gap across the entire USB PD bit-rate, drift, and jitter envelope, a single fixed sample point at **t_edge + 120 cycles** separates half-UI from full-UI with >12 cycles margin after the latest mid-bit edge and >16 cycles margin before the earliest next bit-start edge.

In `usb_pd.s`:
1. At reset, Thread 0 clears `P1=0, P2=0` and executes `wait 0 pin 0` so the input synchroniser (which resets to 1) settles low before waiting for the first rising edge.
2. On every bit-start edge (`wait 1 pin 0` or `wait 0 pin 0`), Thread 0 drops `P2=0` at `t+1`, delays with `set x, 28 [1]` and `jmp x-- [3]` (29 * 4 = 116 cycles), samples `P0` at `t+120`, sets `(P1=bit, P2=1)` at `t+123`, and enters the next `wait` at `t+125` (>11 cycles before the earliest next bit start at `t+136.14`).
3. Regardless of whether the bit started high or low, the next bit's starting edge is always the opposite of `P0`'s level at `t+120`.
4. After EOP's ending edge, if EOP leaves the line high for an extra UI before falling, Thread 0 emits two extra `0` bits and parks at `wait 1 pin 0` (`P2=1`); if EOP ends low, Thread 0 emits one extra `0` bit and parks at `wait 1 pin 0` (`P2=1`). In both cases, the next packet's first rising edge immediately wakes Thread 0 and drops `P2=0`.

### Inter-thread handoff (`P1`, `P2`)

Thread 0 holds `P2=0` from `t_edge+1` to `t_edge+123` and `P2=1` from `t_edge+123` to `t_next_edge+1`. Thread 1 reads each bit with `wait 0 pin 2` followed by `wait 1 pin 2`. As long as Thread 1 finishes processing a bit within 135 cycles, it is guaranteed to observe `P2=0` and then the next rising edge of `P2=1`. Thread 1's worst-case path (4th nibble of Header decoding `0x1`/`0x2`/`0x3`, pushing Header, extracting NDO, and feeding 16 bits into CRC-32) takes 98 cycles, leaving >36 cycles of margin even at 330 kbit/s + 0.25% drift with -15 cycles edge compression.

### Preamble and SOP* detection (Thread 1, Page 0)

- `wait_preamble` ignores any `0` bits (post-EOP extra zeros and the first `0` of the preamble) until it sees a `1` bit, entering the alternating `0, 1` preamble.
- Once inside the preamble, the first occurrence of two consecutive `0` bits (`1, 0, 0`) is guaranteed to be bits 0 and 1 of `Sync-1` (`0 0 0 1 1`), which starts all five SOP* kinds.
- Thread 1 skips the remaining 3 bits of `Sync-1`, shifts the 15 bits of `(K2, K3, K4)` into `ISR` LSB-first, and distinguishes all 5 SOP* kinds using just 3 bits (`K2[0]`, `K2[1]`, `K3[1]`):
  - `K2[0]=0, K2[1]=0, K3[1]=0` -> 0 (SOP)
  - `K2[0]=0, K2[1]=0, K3[1]=1` -> 1 (SOP')
  - `K2[0]=0, K2[1]=1` -> 2 (SOP'')
  - `K2[0]=1, K3[1]=0` -> 3 (SOP'_Debug)
  - `K2[0]=1, K3[1]=1` -> 4 (SOP''_Debug)
- Thread 1 pushes the SOP* kind word, resets CRC-32 (`mov crc, null`), sets `S = 31` on `P3..P7`, and jumps to `read_word` (Page 1).

### 4b5b decoding and 16-bit word assembly without `out` (Thread 1, Page 1)

Because `crc_in=0`, any `out` instruction feeds the CRC register, so 4b5b decoding and word assembly must not use `out`.

1. **4b5b algebraic formula**: Letting `S_lsb = (b4, b3, b2, b1, b0)` be the 5 line bits shifted LSB-first into `ISR` (with `b0` sent first):
   - For 12 of the 16 nibbles (`0x4..0xF`), `approx = (b4, b3, b2, b0)` equals the nibble directly.
   - For `0x0` (`S_lsb = 30 = 0b11110`), the nibble is `0`.
   - For `0x1`, `0x2`, `0x3`, `b1 = 0` and `not (b4 and b3)`, so clearing `b4` and `b3` yields `(0, 0, b2, b0)` which equals the nibble.
   - Packing `(b4, b3, b2, b0)` is done purely with `in`, `mov`, `and`, `not`, `set`, and `jmp`, leaving `OSR`, `CRC`, and `P3..P7` completely untouched.
2. **Sentinel-bit 4-nibble accumulator in `OSR`**:
   - Each 16-bit word begins with `OSR = 0x8000`.
   - After each decoded nibble `X`, Thread 1 computes `OSR = (OSR >> 4) | (X << 12)` via `in y, 16; in x, 4` (with `in_msb_first=0`, shifting the oldest 4 bits out the bottom).
   - Testing `old_OSR & 0xF` is `0` on nibbles 0, 1, 2 and `8` (nonzero) on nibble 3, regardless of data nibble values (including `0x0`, `0x8`, `0xF`). On nibble 3, the sentinel shifts off the bottom, leaving the exact 16-bit word in `OSR`.

### Packet state machine, CRC-32, and EOP (Thread 1, Page 2)

Thread 1 uses `crc_poly=0xEDB88320`, `crc_init=0xFFFFFFFF`, `crc_invert=1`, `crc_in=0`, `out_msb_first=0`, `in_msb_first=0`, `threshold=16`.

State `S` stored in `P3..P7`:
- `S = 31`: Header. Pushes Header, extracts `NDO = (Header >> 12) & 7`, stores `S = 2 * NDO`, feeds 16 bits of `OSR` into CRC-32 via 16x `out null, 1`.
- `S = 1..14`: Data Object half-word. Decrements `S` (to `0` after the last half-word), pushes the half-word, feeds 16 bits of `OSR` into CRC-32.
- `S = 0`: `CRC_low`. Compares `OSR` with first `mov y, crc` (which returns low 16 bits, freezes CRC, and shifts high 16 bits down). Sets `S = 16` if equal, `S = 17` if mismatch.
- `S = 16`: `CRC_high` (low matched). Compares `OSR` with second `mov y, crc`. Sets verdict `X = 0` if equal, else `X = 1`.
- `S = 17`: `CRC_high` (low already failed). Sets verdict `X = 1`.
- `consume_eop`: Consumes the 5 bits of EOP, waits for `wait 0 pin 2` (EOP's ending edge, where Thread 0 drops strobe), pushes the CRC verdict (`0x0000` or `0x0001`) at `eop_end + 7` cycles (well within the 9750-cycle tTransmit limit), and returns to `wait_preamble` on Page 0.

## 3. Log of `pe_sim` Runs

Total `pe_sim` runs: **26** (within the ~80 run limit).

1. `./pe_sim run -help`: Checked supported CLI flags (`-bypass`, `-config`, `-config1`, `-cycles`, `-inputs`, `-lines`, `-mode`, `-sampler`, `-stimulus`, `-thread1`, `-tx`, `-tx1`).
2. `./pe_sim asm usb_pd.s`: Assembled cleanly, 25 words.
3. `./pe_sim asm usb_pd_t1.s`: Assembled cleanly on first draft, 189 words (across Pages 0-2).
4. `examples_nominal` (3 packets: `TASK.md` Example 1 `0x0161`, Example 2 `0x1082`/`0x1304B12C`, damaged Example 2 `0x1344B12C`): PASS, 13 words exact, max latency vs EOP = -36 cycles (pushed on 5th EOP bit).
5. `all_sop_nibbles_ndo` (5 packets covering all 5 SOP* kinds 0..4, NDO 0/1/2/3/7, ext=0/1, all 16 nibble values, sentinel edge values `0x0000`/`0x8888`/`0xFFFF`, gaps 1250 and 25000): PASS, 41 words.
6. `slow_270_drift_stretch1` (2 packets at 270 kbps, -0.25% drift, adversarial `stretch_1` jitter making every `1` half-UI +15 cycles): PASS, 28 words, EOP end levels `[1, 0]`.
7. `fast_330_drift_maxalt` (2 packets at 330 kbps, +0.25% drift, alternating +7.5/-7.5 jitter): PASS, 30 words, EOP end levels `[1, 0]`.
8. `fast_330_drift_maxalt_neg` (2 packets at 330 kbps, +0.25% drift, alternating -7.5/+7.5 jitter): PASS, 30 words, EOP end levels `[1, 0]`.
9. `damaged_all_kinds_then_valid` (5 packets: damaged header nibble, damaged CRC low only, damaged CRC high only, damaged data object nibble, followed by valid NDO=6 packet): PASS, 37 words, EOP end levels `[0, 1, 1, 0, 1]`.
10. `random_stress_0` (6 random packets, random bitrates 270..330 kbps, random drift, random +/-7.5 cycle jitter, random damage): PASS, 48 words.
11. `random_stress_1` (5 random packets): PASS, 55 words.
12. `random_stress_2` (5 random packets): PASS, 43 words.
13. `random_stress_3` (3 random packets): PASS, 23 words.
14. `random_stress_4` (6 random packets): PASS, 60 words.
15. `./pe_sim asm usb_pd_t1.s`: Added `wait 0 pin 2` before pushing the CRC verdict so the verdict is pushed right after EOP's ending edge (`eop_end + 7` cycles) instead of on the 5th bit of EOP (`eop_end - 36`). Assembled cleanly, 190 words.
16. `task_examples_exact` (exact `TASK.md` Examples 1 and 2, verifying Example 1 ends at cycle 29833 and exact 8 words `0x0000, 0x0161, 0x0000, 0x0000, 0x1082, 0xB12C, 0x1304, 0x0000`): PASS, verdict latency `[7, 7]` cycles after EOP end.
17. `fast_330_compress_bit_alt` (3 packets with header nibble 3 = `0x1`, `0x2`, `0x3` to hit Thread 1's worst-case 98-cycle path at 330 kbps + 0.25% drift with bit-alternating +/-7.5 cycle full-UI compression): PASS, 21 words, verdict latency `[7, 7, 7]` cycles.
18. `fast_330_compress_bit_alt_neg` (opposite polarity of bit-alternating +/-7.5 cycle jitter at 330 kbps + 0.25% drift): PASS, 21 words, verdict latency `[7, 7, 7]` cycles.
19. `slow_270_stretch1_extremes` (3 packets at 270 kbps - 0.25% drift with `stretch_1` jitter, NDO=0 and NDO=7 all-0s and all-1s): PASS, 37 words, verdict latency `[7, 7, 7]` cycles.
20. `max_6x7ndo_alt_rates` (6 max-length packets of 7 data objects each = 102 RX words, alternating 270/-0.25% and 330/+0.25% with random jitter and damaged CRC low/high): PASS, 102 words, verdict latency `[7, 7, 7, 7, 7, 7]` cycles.
21. `single_pkt_eop1_late_start` (1 packet, NDO=0, start at cycle 20000, 270 kbps, EOP end level 1): PASS, 3 words, verdict latency `[7]` cycles.
22. `six_pkts_all_eop1_mingap` (6 consecutive packets all ending with EOP level 1 and extra high UI, minimum 1250-cycle inter-frame gap, varying bit rates and random jitter): PASS, 48 words, verdict latency `[7, 7, 7, 7, 7, 7]` cycles.
23. `random_seed_999` (6 random packets): PASS, 70 words, verdict latency `[7, 7, 7, 7, 7, 7]` cycles.
24. `random_seed_2026` (4 random packets): PASS, 30 words, verdict latency `[7, 7, 7, 7]` cycles.
25. `random_seed_7777` (4 random packets): PASS, 48 words, verdict latency `[7, 7, 7, 7]` cycles.
26. `all_nibbles_all_positions_extremes` (2 NDO=7 packets placing every nibble `0x0..0xF` in every nibble position at 270/-0.25% and 330/+0.25% with `compress_bit_alt` jitter): PASS, 34 words, verdict latency `[7, 7]` cycles.

## 4. Program Length

- `usb_pd.s` (Thread 0): **25 instructions** (25 assembled words, Page 0).
- `usb_pd_t1.s` (Thread 1): **168 instructions** (190 assembled words across Pages 0-2, including 22 `.align` padding NOPs: Page 0 has 58 instructions + 6 NOPs, Page 1 has 48 instructions + 16 NOPs, Page 2 has 62 instructions).
- **Combined total**: **193 instructions** (215 assembled words).

## 5. Confusing or Seemingly Inconsistent Points in `isa.md`

1. **`CHAIN` not exposed in `pe_sim run`**: `isa.md` documents thread chaining (`CHAIN`, connecting Thread 0's RX FIFO to Thread 1's TX FIFO) under "Chaining threads", but `pe_sim run` has no flag to enable `CHAIN` (and `TASK.md` restricts `run_args.txt` to `-config`, `-mode`, `-sampler`, `-bypass`, `-config1`, `-thread1`). Mentioning this in the `pe_sim` CLI section of `isa.md` would avoid false starts when designing two-thread pipelines.
2. **Cross-thread visibility of push-pull outputs**: Under "Input synchroniser", `isa.md` says "A thread's own output is read back without delay on a push-pull pin", and under "Machine state" it says "A single shared output register drives them". It took cross-referencing both sections to be sure that Thread 1 also reads Thread 0's push-pull writes on the next cycle without passing through the 2-cycle input synchroniser. Stating "Any push-pull pin's output bit is read back by both threads without the synchroniser delay" would make this immediately clear.
3. **`count = 16` syntax for `in`/`out`**: The encoding table says `[3:0] count (0 means 16)`, and the prose uses `in x, 16`, which works cleanly, though explicitly noting whether `0` is accepted or rejected by the assembler would clarify the syntax.
4. **Assembler `.page N` tracking**: `isa.md` explains that the assembler tracks `PAGE` linearly down the listing rather than following control flow, so after a cross-page jump (`set page, 1; jmp target`) inside Page 2, a `.page 2` directive is needed before any subsequent code in Page 2. The description in `isa.md` is accurate, though a short two-line example of a cross-page jump followed by `.page` would make it even easier to get right on the first try.
