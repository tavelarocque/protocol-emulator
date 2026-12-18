# USB PD Receiver Firmware Notes

## 1. Files Read

All reading and writing stayed strictly inside `/Users/tavelarocque/census3-kits/usb_pd`:

- `TASK.md` (lines 1 to 285, read in full): USB PD BMC specification, 270 to 330 kbit/s bit rate, 0.25% drift, 150 ns (7.5 cycle) edge jitter, 64-bit preamble, 5 SOP* kinds, 4b5b table, header NDO field, IEEE 802.3 CRC-32, EOP and trailing high UI rule, damaged packet rules, RX FIFO word format, timing bounds (no earlier than field start minus 8 cycles, no later than EOP end plus 9750 cycles), and hand-in rules.
- `isa.md` (lines 1 to 784, read in three parts: 1-300, 301-600, 601-784): Protocol emulator ISA v2.4, machine state, pin modes, input synchronizer reset behavior (reads 1 on cycles 0-1), hardware 32-bit CRC register, bit sampler, thread chaining, instruction encoding, assembler syntax (`.page`, `.align`), `pe_sim` CLI flags, and instruction semantics.
- Directory listing of `/Users/tavelarocque/census3-kits/usb_pd`: confirmed `TASK.md`, `isa.md`, `pe_sim`.

No files, directories, repositories, or external resources outside this folder were accessed. No rules were broken.

## 2. Design

### Architecture: Two Threads Communicating over Unused Push-Pull Pins

Because P0 must stay an input and P1 to P7 are unconnected (inputs held at 0, outputs ignored by the test), splitting the receiver across both threads decouples exact BMC edge timing from USB PD framing and CRC processing:

- **Thread 0 (`usb_pd.s`)**: Dedicated, cycle-exact BMC bit decoder listening on P0. Emits each decoded bit to Thread 1 over push-pull pins P1 (data bit) and P2 (strobe).
- **Thread 1 (`usb_pd_t1.s`)**: Reads bits from P1/P2, locks onto the Preamble + Sync-1 boundary, decodes SOP*, decodes 4b5b symbols into 16-bit words, pushes SOP* kind / header / data objects to Thread 1's RX FIFO (`rx1`), feeds header and data objects into the hardware CRC-32 register, compares the received CRC-32 against the hardware CRC-32, consumes EOP, and pushes the CRC verdict (`0x0000` or `0x0001`).

### Thread 0: Fixed-Threshold BMC Sampling

At 50 MHz (20 ns/cycle):
- Worst-case slowest half-bit (`1` bit at 270 kbit/s, -0.25% drift, +7.5 cycles on both edges): `92.59 * 1.0025 + 15 = 107.8` cycles.
- Worst-case fastest full-bit (`0` bit at 330 kbit/s, +0.25% drift, -7.5 cycles on both edges): `151.52 * 0.9975 - 15 = 136.1` cycles.

A single fixed sample point at `t0 + 122` cycles after each start-of-bit edge sits at the exact midpoint between 107.8 and 136.1 cycles, giving 14 cycles of margin on both sides across the entire 270 to 330 kbit/s range, drift, and jitter without needing adaptive bit-rate tracking:
- If P0 at `t0 + 122` still equals the post-edge level, no mid-bit edge occurred: the bit is `0`, and the next start-of-bit edge will be in the opposite direction.
- If P0 at `t0 + 122` has flipped, the mid-bit edge already occurred: the bit is `1`, and the next start-of-bit edge will be in the same direction as `t0`.

Thread 0 timing per bit:
- `t0`: `wait 1 pin 0` or `wait 0 pin 0` unblocks on the start-of-bit edge.
- `t0 + 1`: `set pins, 0` clears strobe P2 (visible at `t0 + 2`).
- `t0 + 2 .. t0 + 121`: fixed delay loop (`set x, 28 [2]`, `jmp x-- delay [3]`, `mov isr, null`).
- `t0 + 122`: `in pins, 1` samples P0 into ISR (with `in_base=0, in_msb_first=1`).
- `t0 + 125`: `set pins, 2` (bit 0, P2=1) or `set pins, 3` (bit 1, P2=1), visible at `t0 + 126`.
- `t0 + 127`: next `wait` is armed (9 cycles before the earliest possible next edge at `t0 + 136.1`).

Startup and end-of-packet handling:
- At reset, the input synchronizer reads P0=1 on cycles 0-1 and falls on cycle 2. Thread 0 runs `set pins, 0` then `wait 0 pin 0` before entering `expect_rise`, avoiding a false trigger at cycle 0.
- After EOP's final edge `t_end`: if the line ends low, Thread 0 emits 1 trailing `0` bit and blocks on `wait 1 pin 0` until the next packet's preamble rises. If the line ends high, the line stays high for 1 UI (136 to 201 cycles > 122) and then falls; Thread 0 emits 2 trailing `0` bits and then blocks on `wait 1 pin 0` until the next packet's preamble rises.

### Thread 1: Framing, 4b5b Decoding, Hardware CRC-32, and State Storage

- **Preamble + Sync-1 detection (Page 0)**: Shifts incoming bits LSB-first into ISR and waits for the 16-bit pattern `0xC555` (the last 11 bits of the alternating `0,1` preamble ending in `1`, followed by `Sync-1 = 0 0 0 1 1`). Neither trailing `0` bits after EOP nor the alternating preamble can ever produce `0xC555`.
- **SOP* decode (Page 0)**: Reads K2 (5 bits) and K3 (5 bits), consumes K4 (5 bits), and maps `(K2, K3)` uniquely to kind `0..4`:
  - `K2 == 6 (Sync-3)` -> 2 (`SOP''`)
  - `K2 == 24 (Sync-1)`: `K3 == 24` -> 0 (`SOP`), else 1 (`SOP'`)
  - `K2 == 25 (RST-2)`: `K3 == 25` -> 3 (`SOP'_Debug`), else 4 (`SOP''_Debug`)
  Pushes the kind word, resets the hardware CRC-32 (`mov crc, null`), and sets `STATE = 15`.
- **Unified 16-bit word reader and compact 4b5b decoder (Page 1)**:
  - Uses a sentinel bit in `OSR` (initialized to `0x1000`) to track 4 nibbles per 16-bit word without consuming an extra register: after shifting 4 nibbles into the top of ISR (right-shifting by 4 each time), bit 0 of the prior OSR is `1` on exactly the 4th nibble, and the sentinel shifts out cleanly.
  - With LSB-first 5-bit symbol `S = b0 + 2*b1 + 4*b2 + 8*b3 + 16*b4`, 12 of the 16 data nibbles (`0x4..0xF`) satisfy `N = {S[4:2], S[0]}` (simply dropping bit 1 of `S`), computed in 8 instructions via ISR shifts without touching OSR or the CRC register. Only 4 nibbles (`0x0: 30`, `0x1: 9`, `0x2: 20`, `0x3: 21`) are checked explicitly.
- **State scratchpad on P3..P7 and word dispatch (Page 2)**:
  - Stores a 5-bit `STATE` value on unused push-pull pins P3..P7 (`out_base=3, out_count=5, set_base=3, set_count=5`): `15` = Header, `1..14` = remaining Data Object half-words, `0` = CRC low 16 bits, `16` = CRC high 16 bits (low matched), `17` = CRC high 16 bits (low failed).
  - For Header and Data Objects: pushes the 16-bit word, then feeds all 16 bits (LSB-first) into the hardware CRC-32 (`crc_poly=0xEDB88320, crc_init=0xFFFFFFFF, crc_invert=1, crc_in=0`) via an 8x-unrolled `out null, 1` loop. Because `crc_in=0`, `in` instructions never pollute the CRC register.
  - For Header (`STATE == 15`), extracts `NDO = (header >> 12) & 7` and sets `STATE = 2 * NDO`.
- **CRC check and EOP (Page 3)**:
  - Compares received CRC low 16 bits and high 16 bits against two successive `mov y, crc` reads.
  - Consumes the 5 bits of EOP (syncing past the final EOP edge) and pushes `0x0000` (pass) or `0x0001` (fail) at `t_end + 8` cycles (well within the 9750-cycle limit), then returns to Page 0 for the next packet.
- **Inter-thread timing margin**: Thread 0 holds P2 low for a constant 124 cycles (`t0 + 2` to `t0 + 126`) on every bit regardless of wire bit rate or jitter. Thread 1's worst-case inter-bit path (finishing Header, pushing, feeding 16-bit CRC, extracting NDO, starting next word) is 87 cycles, leaving 36 cycles of margin on every bit.

### Design Issues Caught Before First Run

1. Input synchronizer reset state: caught from `isa.md` that P0 reads 1 on cycles 0-1, so added `wait 0 pin 0` at Thread 0 startup.
2. Thread 1 inter-bit processing budget: noticed during cycle counting that a non-unrolled 16-bit CRC feed loop (33 cycles) plus Header NDO extraction would take ~101 cycles after `wait 0 pin 2` (out of 123 available). Unrolling `out null, 1` 8x reduced the worst-case path to 87 cycles (36 cycles of margin).

## 3. Log of Every `pe_sim` Run

Total `pe_sim` runs: 26.

1. `./pe_sim run -help`: Checked supported simulator flags (`-bypass`, `-config`, `-config1`, `-cycles`, `-inputs`, `-lines`, `-mode`, `-sampler`, `-stimulus`, `-thread1`, `-tx`, `-tx1`). Noted `-chain` is not a CLI flag.
2. `./pe_sim asm usb_pd.s`: Assembled cleanly with exit code 0, 26 words.
3. `./pe_sim asm usb_pd_t1.s`: Assembled cleanly with exit code 0, 216 words (including `.align` NOP padding across pages 0 to 3).
4. `./pe_sim run` (`examples_good_and_damaged`): 3 packets (TASK.md GoodCRC `0x0161`, Request `0x1082` + `0x1304B12C`, and damaged Request with `0x1344B12C`), 13 words. PASS (`min_early_margin=3359`, `min_late_margin=9742`).
5. `./pe_sim run` (`all_5_sops`): 6 packets covering all 5 SOP* kinds (0 to 4), all 16 nibbles (`0x0..0xF`), NDO = 0, 1, 2, 3, 7, and extended bit 15 (`0xF000`), 58 words. PASS (`min_early_margin=3355`, `min_late_margin=9742`).
6. `./pe_sim run` (`slow_270_adv_max_half_drift_neg`): 3 packets at 270 kbit/s, -0.25% drift, adversarial max-width half-bit jitter, 1250 and 25000 cycle gaps, initial idle 20000, 29 words. PASS (`min_early_margin=3731`, `min_late_margin=9742`).
7. `./pe_sim run` (`fast_330_adv_min_full_drift_pos`): 3 packets at 330 kbit/s, +0.25% drift, adversarial min-width full-bit jitter, 1250 cycle gaps, initial idle 2000, 27 words. PASS (`min_early_margin=3052`, `min_late_margin=9742`).
8. `./pe_sim run` (`mixed_rates_and_damage`): 6 packets mixing 270 to 330 kbit/s, +/-0.25% drift, and damage in header nibbles 0 and 2, CRC low nibbles 0 and 3, and CRC high nibbles 4 and 7, 26 words. PASS (`min_early_margin=3056`, `min_late_margin=9742`).
9. `./pe_sim run` (`eop_polarities_and_ext_ndo0`): 6 packets verifying both EOP ending polarities (3 high + 1 UI hold + fall, 3 low), `ext=1` with `NDO=0` (`0x8000`, `0x8001`, `0x8FFF`, `0x8123`), exact +/-7.5 cycle adversarial jitter, and 1250 cycle gaps, 18 words. PASS (`min_early_margin=3041`, `min_late_margin=9742`).
10. `./pe_sim run` (`six_max_len_330_and_270`): 6 back-to-back 7-data-object packets alternating 330 and 270 kbit/s with exact +/-7.5 cycle adversarial jitter, +/-0.25% drift, and damaged first/last data nibbles, 102 words. PASS (`min_early_margin=3053`, `min_late_margin=9742`).
11. `./pe_sim run` (`fuzz_00`): 4 random packets, 46 words. PASS (`min_early_margin=3058`, `min_late_margin=9742`).
12. `./pe_sim run` (`fuzz_01`): 1 random packet, 5 words. PASS (`min_early_margin=3688`, `min_late_margin=9742`).
13. `./pe_sim run` (`fuzz_02`): 5 random packets, 47 words. PASS (`min_early_margin=3148`, `min_late_margin=9742`).
14. `./pe_sim run` (`fuzz_03`): 4 random packets, 54 words. PASS (`min_early_margin=3118`, `min_late_margin=9742`).
15. `./pe_sim run` (`fuzz_04`): 4 random packets, 42 words. PASS (`min_early_margin=3210`, `min_late_margin=9742`).
16. `./pe_sim run` (`fuzz_05`): 4 random packets, 36 words. PASS (`min_early_margin=3378`, `min_late_margin=9742`).
17. `./pe_sim run` (`fuzz_06`): 3 random packets, 39 words. PASS (`min_early_margin=3116`, `min_late_margin=9742`).
18. `./pe_sim run` (`fuzz_07`): 1 random packet, 7 words. PASS (`min_early_margin=3387`, `min_late_margin=9742`).
19. `./pe_sim run` (`fuzz_08`): 5 random packets, 49 words. PASS (`min_early_margin=3085`, `min_late_margin=9742`).
20. `./pe_sim run` (`fuzz_09`): 2 random packets, 24 words. PASS (`min_early_margin=3471`, `min_late_margin=9742`).
21. `./pe_sim run` (`fuzz_10`): 6 random packets, 54 words. PASS (`min_early_margin=3283`, `min_late_margin=9742`).
22. `./pe_sim run` (`fuzz_11`): 3 random packets, 27 words. PASS (`min_early_margin=3131`, `min_late_margin=9742`).
23. `./pe_sim run` (`fuzz_12`): 3 random packets, 17 words. PASS (`min_early_margin=3142`, `min_late_margin=9742`).
24. `./pe_sim run` (`fuzz_13`): 4 random packets, 40 words. PASS (`min_early_margin=3221`, `min_late_margin=9742`).
25. `./pe_sim run` (`fuzz_14`): 5 random packets, 55 words. PASS (`min_early_margin=3203`, `min_late_margin=9742`).
26. `./pe_sim run` (raw inspection on TASK.md's two-packet example starting at cycle 5000): Confirmed raw `rx1` output matches TASK.md verbatim (`rx1 19018 0`, `rx1 22368 353`, `rx1 29841 0`, `rx1 46851 0`, `rx1 50203 4226`, `rx1 53547 45356`, `rx1 56870 4868`, `rx1 64341 0`; packet 1 EOP ends at cycle 29833, verdict pushed at cycle 29841 = EOP + 8 cycles).

## 4. Program Length

- Thread 0 (`usb_pd.s`): **26 instructions** (26 assembled words, Page 0).
- Thread 1 (`usb_pd_t1.s`): **186 instructions** (216 assembled words including 30 `.align` NOP padding words across Pages 0 to 3: Page 0 = 63, Page 1 = 46, Page 2 = 53, Page 3 = 24).
- Combined: **212 instructions** (242 assembled words).

## 5. Confusing Points or Apparent Gaps in `isa.md`

Overall `isa.md` was clear and accurate; nothing we tested disagreed with `pe_sim`. A few minor documentation gaps noticed while programming:

1. **Simulator CLI vs host features**: `isa.md` documents `CHAIN` (thread 0 RX FIFO feeding thread 1 TX FIFO) in the main ISA section, but `pe_sim run` has no `-chain` flag. Noting in the `pe_sim run` flag list which host features (`CHAIN`, packet buffer) are unavailable in `pe_sim run` would avoid checking for them.
2. **Cross-thread reads of push-pull pins**: `isa.md` says "A thread's own output is read back without delay on a push-pull pin", leaving slightly open whether the *other* thread also reads a push-pull pin without the two-cycle input synchronizer delay (in practice it does, since push-pull pins read the output register directly for both threads).
3. **`in` after `mov isr, src`**: `isa.md` states that writing `isr` resets its shift count to 0, and that `in` shifts bits into `isr`, but does not explicitly confirm that `in` still shifts the pre-existing 16 bits loaded by `mov isr, src` (rather than masking them out using the count). It does preserve and shift all 16 bits, which is very handy for bit manipulation and worth stating explicitly.
4. **Linear `.page` tracking after conditional cross-page jumps**: After an inline `set page, k; jmp target_on_page_k` inside a conditional block, the assembler's linear PAGE tracker stays at `k` for the following lines on the current page unless `.page` resets it. A brief example of this pattern in the `jmp` section would make multi-page programs easier to write on the first try.
