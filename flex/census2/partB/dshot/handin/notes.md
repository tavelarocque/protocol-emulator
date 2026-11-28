# Notes: DShot600 transmitter

## What I read
- TASK.md, in full (161 lines).
- isa.md, in full, in four parts (lines 1-180, 180-360, 360-540, 540-699).
- `./pe_sim run dshot.s -help` (the flags list).
Nothing outside this folder was opened, listed or searched.

## Design
Configuration (run_args.txt):
`-config clkdiv=2,threshold=16,in_msb_first=1,crc_poly=0x8,crc_init=0,out_base=0,out_count=1,set_base=0,set_count=1 -mode 0=pp`

- clkdiv=2: one tick is 2 cycles. Every DShot600 time is even (80, 30, 60, 240),
  so a bit is 40 ticks: rise at 0, data level at 15 ticks (30 cycles), low at
  30 ticks (60 cycles). Each of those segments then fits in one instruction
  with a delay of at most 15, so the bit loop is 4 instructions:
  `set pins,1 [14]`, `out pins,1 [14]`, `set pins,0 [8]`, `jmp y-- [0]`
  (15 + 15 + 9 + 1 = 40 ticks). A 0 bit's `out` drives the line low at 30
  cycles, a 1 bit's keeps it high until the `set pins,0` at 60 cycles.
- Checksum by the CRC register. The checksum is V mod (x^4 + 1), because
  x^4 = 1 modulo x^4 + 1, so V's three nibbles XOR together. With crc_poly 0x8
  (x^4 + 1 written low power first, as CRC-8 0x07 is 0xE0), crc_init 0, and
  V's 12 bits fed MSB first, the register's low nibble is the checksum with
  its MSB (the first bit to send) in bit 0. The CRC takes one bit per OUT, so
  the 12 `out pins,1` of the data bits compute it as they are sent. Then
  `mov osr, crc` and four more LSB-first `out pins,1` send c3, c2, c1, c0
  with no reversal.
- OUT is LSB first (default), so the 12 data bits must sit in the OSR as
  bit 0 = v10 ... bit 10 = v0, bit 11 = T. Pre-pass in the gap: pull, copy the
  word to Y, `out null,15` + `out x,1` gives T, reload the word, then with the
  ISR shifting left (in_msb_first, first bit in ends highest) `in x,1` (T)
  and 11 times `out x,1` / `in x,1` (v0..v10). `mov osr, isr`, then
  `mov crc, null` restarts the CRC (the pre-pass OUTs had fed it).
- After the 12th data bit the loop falls through into the rise of the first
  checksum bit; `mov osr, crc`, `set y,3 [11]` and `jmp cout` fill exactly the
  15 ticks before its `out`. The checksum loop is the same 40-tick loop.
- Frame start/idle: the loop top is `set pins,0`, then a delay of 16 x 16 = 256
  ticks, then the pre-pass. At the start of the run P0 goes low at cycle 1;
  the first rise is at cycle 603. Between frames the pause is 604 cycles
  (from 1280 after a frame's first rise to the next first rise). When the
  words run out, `pull` stalls with the line low.

Program length: 29 instructions (one page, addresses 0 to 28).

## pe_sim runs (13 in total)
1. `./pe_sim run dshot.s -help`: printed the flag list.
2. `./pe_sim asm dshot.s`: assembled, 29 words.
3. Run of the two examples (0x05DC, 0x800A), 16960 cycles: P0 low at cycle 1,
   frame 0 rises at 603, frame 1 at 2487. Every edge of frame 0 matches the
   TASK.md table exactly (e.g. falls at +60, +110, +220); both frames decoded
   correct by my checker, error 0 cycles, pause 604.
4. 1 frame, 0x0000: correct, error 0.
5. 8 frames, edge values 0x07FF 0x87FF 0x8000 0x0001 0x0030 0x0555 0x82AA
   0x0000: all correct, error 0, every pause 604, line low afterwards.
6. to 13. Eight runs of 1 to 8 random words (random values and telemetry
   bits, seed 7): all frames correct, error 0, pauses 604, first rise 603,
   no stray transition after the last frame (transition count exact).

For runs 3 to 13 I wrote a small Python checker (in this folder, deleted
before hand-in) that took the `pins` lines, extracted P0's transitions,
computed each word's expected 16 bits with the checksum formula from TASK.md,
and checked: P0 low by cycle 100, first rise in 480..4800, every rise and fall
within +-2 cycles of its ideal place from the frame's first rise, pauses in
240..4800, exactly 32 transitions per frame and none other, no `rx` lines.

## Mistakes found
None showed in simulation; the first version passed every test. Before
running I caught on paper that a plain fall-through from the data loop into a
checksum loop would put the checksum's first rise one or more ticks late,
which is why the first checksum bit has its own rise and jumps into the
middle of the loop.

## Confusing or possibly wrong in isa.md
- The CRC section says "`mov` reads it and restarts it", but the `mov`
  section says reading leaves the high half in the low half and stops it
  following the data, and only writing restarts it from crc_init. I relied
  only on writing it (`mov crc, null`) to restart it.
- How `in src, n` with n > 1 orders the bits is not stated outright (I only
  used 1-bit IN, so it did not matter).
- The defaults for -config in pe_sim (threshold 8, out_count 1, set_count 1)
  are only in the pe_sim part, not in the configuration table; I set them
  explicitly.
- The examples talk of 40 MHz and 50 MHz clocks while this chip runs at
  48 MHz; not wrong, but worth noting. The CRC orientation (register bit 0
  is the first bit to send for an MSB-first CRC) took careful reading, and
  the CRC-8 example made it clear.

No rule was broken that I know of.
