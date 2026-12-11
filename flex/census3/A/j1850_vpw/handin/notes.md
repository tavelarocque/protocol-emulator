# Notes: SAE J1850 VPW transmitter firmware

## Files read

1. `TASK.md` (lines 1 to 246, read in full): SAE J1850 VPW 10.4 kbit/s transmitter specification, 10 MHz clock (100 ns/cycle), pin P0 push-pull (1 = active, 0 = passive), symbol timings and limits, frame layout, SAE J1850 CRC-8 (poly 0x1D, init 0xFF, final XOR 0xFF, check vector `"123456789"` -> `0x4B`), startup/IFS rules, example frame (`48 6B 10 41 00` -> CRC `0xBE`), TX FIFO word format (bits 7..0 = byte, bit 8 = last-byte flag, bits 15..9 = 0), and hand-in list.
2. `isa.md` (lines 1 to 784, read in three parts: 1-300, 301-600, 601-784): Protocol emulator ISA v2.4, cycle semantics, `clkdiv`, `out`/`in` shift directions and counts, `autopull`/`autopush`, hardware CRC register (`crc_poly`, `crc_init`, `crc_invert`, `crc_in`), assembler syntax, and `pe_sim` CLI flags.

No files or directories outside `/Users/tavelarocque/census3-kits/j1850_vpw` were opened, listed, or searched. No rules were broken.

## Design

### Clocking and exact symbol timing

The core clock is 10 MHz (10 cycles = 1 us). Setting `clkdiv=10` on thread 0 makes 1 thread tick equal exactly 1 us (10 cycles):

- SOF (active): 200 ticks = 2000 cycles (nominal 200 us, allowed 1980 to 2020)
- Short bit (active or passive): 64 ticks = 640 cycles (nominal 64 us, allowed 620 to 660)
- Long bit (active or passive): 128 ticks = 1280 cycles (nominal 128 us, allowed 1260 to 1300)
- Startup passive wait and inter-frame separation (IFS): 483 ticks = 4830 cycles from `set pins, 0` to `set pins, 1` (first SOF rises at cycle 4831, inside [4000, 20000]; IFS is 4830 cycles, inside [3000, 20000])

Because thread 0's first tick is cycle 0, executing `set pins, 0` as the first instruction drives P0 low at cycle 1 (well before the cycle 100 limit). When all TX words have been sent, the thread loops back to `end_frame`, drives P0 low, waits 480 ticks, and stalls indefinitely on `pull` with P0 passive (0) and no RX FIFO pushes.

### Bit encoding and frame structure

Every byte (header, data, and CRC) has 8 bits sent MSB first. Counting bits from k = 0 after SOF, even bits (7, 5, 3, 1) are always passive and odd bits (6, 4, 2, 0) are always active. So the transmitter loops over 4 (passive, active) bit pairs per byte, without needing a separate parity register:

- Passive bit (k even): `set pins, 0`, shift bit into `X`, feed CRC, hold 64 ticks if `X == 0` or 128 ticks if `X == 1`.
- Active bit (k odd): `set pins, 1`, shift bit into `X`, feed CRC, add 64 ticks if `X == 0`, then converge at `act_dispatch` with exactly 59 ticks remaining before the next `set pins, 0`.

### Register allocation and end-of-byte dispatch

Config: `threshold=16`, `out_msb_first=1`, `in_msb_first=0`, `autopull=0`, `autopush=0`.

- Each host word is `0x00BB` (non-last byte) or `0x01BB` (last byte of frame). After `pull`, `out null, 7` skips bits 15..9 and `out y, 1` loads bit 8 (the end-of-frame flag) into `Y`, leaving the 8 data bits at OSR[15..8] with OSR shift count = 8.
- Each bit pair shifts 2 bits out of OSR; after 4 pairs (8 bits), the OSR shift count reaches 16 (`threshold`), so `jmp !osre` automatically tracks the 8 bits of each byte without using a register.
- `X` holds the current bit for branching and then serves as the delay loop counter.
- `Y` tracks byte state across the 4 dispatch paths at `act_dispatch` (each padded to take exactly 59 ticks to the next `set pins, 0`):
  1. `!osre` true (`same_byte`): more bits left in current byte; delay and jump to `pair_loop`.
  2. `!osre` false, `Y == 0` (`fetch_next_byte`): `pull` next host word, unpack bits 15..9 and bit 8 into `Y`, delay, and jump to `pair_loop`.
  3. `!osre` false, `Y == 1` (`build_crc`): last data byte finished; read and bit-reverse the hardware CRC register into OSR (with OSR count = 8) and leave `Y = 0xFFFF`, then jump to `pair_loop` to transmit the CRC byte with the same loop.
  4. `!osre` false, `Y == 0xFFFF` (`end_frame`): CRC byte finished; delay and jump to `end_frame` (`set pins, 0`).

### Hardware CRC-8 setup

SAE J1850 CRC-8 uses polynomial `0x1D`, init `0xFF`, MSB-first input, and final XOR `0xFF`. Because the chip's 32-bit CRC register shifts right with bit 0 as the highest power coefficient:

- `crc_poly=0xB8` (8-bit reversal of `0x1D`)
- `crc_init=0xFF` (8-bit reversal of `0xFF`; bits 31..8 stay 0 because `crc_poly` is 8-bit)
- `crc_invert=1` (applies final XOR `0xFF` to the low 8 bits on read, giving `0xFF<rev_crc>`)
- `crc_in=1` (critical: feeds the CRC register from `in` instructions rather than `out`, so unpacking host words with `out null, 7` and `out y, 1` never corrupts the CRC; only the `in x, 1` executed once per header/data bit updates the CRC)

During SOF, `mov crc, null` resets and unfreezes the CRC register to `0xFF`. In `build_crc`, `mov osr, crc` reads `0xFF<rev_crc>` and freezes the CRC register (so subsequent `in` instructions during bit-reversal and CRC transmission have no effect on it). Shifting out the top 8 bits (`out null, 8`), reversing the 8 bits through ISR (`in_msb_first=0`), right-justifying with `in null, 8`, moving `isr` to `osr`, and shifting left with `out null, 8` places the MSB-first CRC byte in OSR[15..8] with OSR shift count = 8, all within the 55-tick budget of the last data bit's active pulse.

### `run_args.txt`

```
-mode 0=pp -config clkdiv=10,set_base=0,set_count=1,threshold=16,out_msb_first=1,crc_poly=0xB8,crc_init=0xFF,crc_invert=1,crc_in=1
```

Thread 1 is not used.

## `pe_sim` runs

Total `pe_sim` runs: 14.

1. `./pe_sim run -help`: printed available simulator CLI flags and config key names.
2. `./pe_sim asm j1850_vpw.s | wc -l`: assembled `j1850_vpw.s` cleanly; confirmed 51 instructions (fits in page 0).
3. `./pe_sim asm j1850_vpw.s`: printed the 51 assembled 16-bit instruction words in hex.
4. `./pe_sim run j1850_vpw.s -tx test_ex.tx -cycles 160000 $(cat run_args.txt)`: simulated the 2-frame example from `TASK.md` (`48 6B 10 41 00` and `6C 10 F1 22 11 9A`). Output showed `pins 1 fe`, first SOF rise at cycle 4831, frame 1 matching every timestamp in `TASK.md` to the exact cycle (CRC `0xBE`, fall at 52911 = 4831 + 48080), IFS of 4830 cycles (next SOF at 57741), frame 2 ending cleanly at 114141, passive thereafter, 0 RX words. Independent Python decoder confirmed 0 cycle error on all pulses.
5. `./pe_sim run` via `verify.py` (`crc_123456789`): 1 frame with bytes `"123456789"`. Passed: decoded CRC `0x4B`, 0 cycle error on every pulse, low at cycle 1, SOF at 4831, last fall at 81711 / 116880.
6. `./pe_sim run` via `verify.py` (`all_bit0_combos`): 4 frames covering all four combinations of `(last_data_byte bit 0, CRC bit 0)` in `{(0,0), (0,1), (1,0), (1,1)}` to exercise both short and long active pulses on `build_crc` and `end_frame`. Passed: 0 cycle error, last fall at 184761 / 265440.
7. `./pe_sim run` via `verify.py` (`max_len_extremes`): 3 max-length (11 host bytes, 12 bytes with CRC) frames using all-1s (`0xE8, 0xFF...`), all-0s (`0x08, 0x00...`), and alternating `0xAA`/`0x55` bytes. Passed: 0 cycle error, last fall at 301451 / 366960.
8. `./pe_sim run` via `verify.py` (`six_mixed_1`): 6 back-to-back random valid frames of lengths 4, 11, 5, 10, 6, 11 host bytes. Passed: 0 cycle error, last fall at 450581 / 561600.
9. `./pe_sim run` via `verify.py` (`six_mixed_2`): 6 back-to-back random valid frames of lengths 11, 4, 4, 11, 7, 9 host bytes. Passed: 0 cycle error, last fall at 450581 / 561600.
10. `./pe_sim run` via `verify.py` (`six_mixed_3`): 6 back-to-back random valid frames of lengths 8, 9, 10, 11, 4, 5 host bytes. Passed: 0 cycle error, last fall at 454421 / 565440.
11. `./pe_sim run` via `verify.py` (`lines_check`, with `-lines`): 2-frame example run checking wire levels (`lines CYCLE XX`) instead of output register. Passed: 0 cycle error, identical edges on P0.
12. `./pe_sim run` via `verify.py` (`crc_edges`): 6 frames crafted to produce boundary CRC values `0x00`, `0xFF`, `0x80`, `0x01`, `0xAA`, and `0x55`. Passed: 0 cycle error, last fall at 332181 / 443200.
13. `./pe_sim run` via `verify.py` (`single_min`): single minimum-length frame (4 host bytes, 5 with CRC). Passed: 0 cycle error, last fall at 45871 / 81040.
14. `./pe_sim run` via `verify.py` (`single_max`): single maximum-length frame (11 host bytes, 12 with CRC). Passed: 0 cycle error, last fall at 97071 / 132240.

Temporary test files (`test_ex.tx`, `test_ex.out`, `tmp_*.tx`, `verify.py`) were deleted after verification so only the original kit files and required hand-in files remain.

## Program length

51 instructions (single page, page 0, thread 0 only).

## Feedback on the chip and `isa.md`

Overall, the chip was straightforward and pleasant to program, and nothing in `isa.md` contradicted `pe_sim` during testing. A few small points in `isa.md` required extra care:

1. **Unpacking host control bits with CRC enabled**: The CRC section (lines 154-156) notes that unpacking a host word with `out` while a CRC is running feeds those bits into the CRC register and advises unpacking before the CRC starts. When per-word control flags (like end-of-frame in bit 8) arrive mid-frame, using `crc_in=1` and feeding each data bit explicitly with `in x, 1` neatly decouples `out` unpacking from the CRC, which is not immediately obvious from that paragraph.
2. **Reversing an MSB-first CRC for transmission vs `push`**: The bit-reversal snippet in `isa.md` (lines 191-199) ends with `push`, which right-justifies the 8 bits in the ISR. Adapting it to transmit the CRC via `mov osr, isr` requires noticing that `mov` reads the ISR in-place (bits 15..8) and resets the OSR shift count to 0, so an extra `in null, 8` and `out null, 8` are needed if you want `jmp !osre` to count 8 bits with `threshold=16`.
3. **`crc_invert` on an 8-bit CRC**: Reading `crc` with `crc_invert=1` inverts all 16 low bits, so bits 15..8 read `0xFF` rather than `0x00`. This is consistent with the doc ("low 16 bits, inverted"), just worth keeping in mind when shifting the CRC into position.
