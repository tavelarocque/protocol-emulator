# Notes: XY2-100 controller firmware

## What I read

- `TASK.md`, in full, in two parts (lines 1 to 100, then 100 to 191).
- `isa.md`, in full, in four parts (lines 1 to 180, 180 to 359, 360 to 529, 530 to 699).
- `pe_sim run x.s -help` (run 1 below) for the exact `-config` field names.

Nothing outside this folder was opened, listed or searched.

## Design

Pin roles and configuration (`run_args.txt`):

- P0 CLK by side-set (`sideset_base=0, sideset_count=1`), so every
  instruction states the clock level and up to 7 delay cycles remain.
- P1 SYNC by `set pins` (`set_base=1, set_count=1`).
- P2 X and P3 Y by `mov pins` (`out_base=2, out_count=2`): bit 0 of the
  source goes to P2, bit 1 to P3.
- `out_msb_first=1, in_msb_first=1, autopull=1, threshold=16`.
- `crc_poly=2, crc_init=0, crc_invert=1` (CRC follows OUT, the default).
- P0 to P3 push-pull; P4 to P7 left as inputs and never written.

Bit timing. Every bit is exactly 25 cycles. The instruction that raises
CLK is slot 0; CLK is high for slots 0 to 11 and the instruction at slot
12 lowers it, so high 12 cycles and low 13. X, Y and SYNC change only at
slot 0 (in the same instruction as the rise) or slot 1 (SYNC), which is 13
or 14 cycles after the previous fall and 11 or 12 before the next. The
grid has no error at all because no instruction in the stream path can
stall (the Y word's `pull` always finds a word, since the FIFO is refilled
at once).

Data path. The two 16-bit words have to be shifted out bit by bit at the
same time, and only the OSR can shift out. X holds the rest of the X word
and Y the rest of the Y word. For every position bit the thread moves Y's
rest into the OSR, takes one bit out into Y (`out y, 1`), shifts it into
the ISR, puts the shifted rest back into Y, then does the same for X. With
`in_msb_first` the ISR's two low bits are then (Y bit, X bit), and one
`mov pins, isr` at the rising edge drives P2 and P3 together. That is 8
instructions of preparation plus the `mov pins` and a loop jump: 10
instructions in 25 cycles.

Loop counting. No register is left for a counter, so the ISR's shift count
is the counter: it rises by 2 per bit and reads full (`!isrf` false) at 16,
after 8 bits. There are two copies of the loop, bits 3 to 10 and bits 11 to
18, with a `mov isr, null` between them to restart the count. The second
copy's jump has one more delay cycle to make room for that instruction on
the way in.

Parity. The CRC register takes the first bit of every OUT. With polynomial
0x2 the rule "b = bit xor reg0; reg >>= 1; if b then reg ^= 2" makes the
register's two low bits a rotating pair of parities: each feed updates the
parity in bit 0 and moves it to bit 1, and brings the other parity down to
bit 0. Feeding Y bit, X bit, Y bit, X bit... keeps the Y parity and the X
parity apart. The `out null, 15` after the last position bit feeds one more
0 (a Y feed that changes nothing) so that bit 0 ends up holding X's parity
and bit 1 Y's. With `crc_invert` the read gives the complement, which
accounts for the single 1 among the control bits 0, 0, 1. So
`mov pins, crc` at the parity bit's rising edge drives both parity bits at
once, and `mov crc, null` restarts the register for the next frame.

Frame boundary and end of stream. That same `out null, 15` empties the OSR
(count 1 + 15 = 16 = threshold), and with autopull it refills from the TX
FIFO in the same cycle if a word waits. In bit 19, `jmp !osre more` decides:
a word came, so the X word goes to the ISR (`mov isr, osr`, which also
zeroes the ISR count), `pull` takes the Y word, `set x, 3` prepares the
control bit 2 value, and the code jumps back to bit 0. No word: the bit is
finished with nops and `halt: jmp halt side 1` makes the closing rising
edge on the grid and holds CLK high for ever. X, Y and SYNC do not change
after it.

Control bits: bit 0 is `mov pins, null` (X=Y=0) at the rise plus
`set pins, 1` (SYNC high) one cycle later; bit 1 changes nothing; bit 2 is
`mov pins, x` with X = 3 (X=Y=1), followed by `mov x, isr` to bring the X
word back from the ISR before the loop.

Start: `pull` with side 0 drives CLK low in cycle 0 (seen at cycle 1) and
the first pair is loaded with CLK low; the first rising edge is at cycle 41.

## pe_sim runs

1. `pe_sim run x.s -help`: printed the flags and the config field names.
2. `pe_sim asm xy2_100.s | wc -l`: 54 words, assembled without error.
3. `pe_sim asm xy2_100.s | head -5`: first words 8f00, aee0, 8f00, ae60,
   ce83 (same command run a second time, so I count it as a run).
4. `run` with the example words 0x2A3C, 0xC0DE, 0x8000, 0x7FFF, 2550
   cycles: CLK low at 1, first rise at 41, bit 0 shows f3, bit 2 ff, bit 3
   fb (X 0, Y 1, as in TASK.md), parity of frame 0 X 0 / Y 1, closing rise
   at 1041 then nothing. A checker script (see below) found 0 errors; fed
   deliberately wrong expected words it reported the 2 bits that differ, so
   it does detect errors.
5. to 16. Twelve runs, each with `-cycles` 1550 + 500 per pair as the test
   will use: (0xFFFF, 0x0000); (0x0000, 0xFFFF), (0xFFFF, 0xFFFF), (0, 0);
   and random runs of 1, 2, 3, 5, 8, 17, 33, 64, 64 and 40 pairs. All 12
   passed with 0 errors: first rise 41, closing rise at 41 + 500 x pairs.

Total: 16 runs of pe_sim.

The checker (a Python script I wrote in a `work/` subfolder of this folder,
with the test word files) checks: CLK low by cycle 100 and at least 10
cycles before the first rise, first rise by 1000, every rise within +-1 of
the 25-cycle grid, every high and low phase 10 to 15 cycles, exactly 20 x
pairs + 1 rising edges with CLK ending high, SYNC/X/Y each changing at most
once between falls and never within 5 cycles of a fall, no change later
than 10 cycles after the closing rise, P4 to P7 never changing, no `rx`
lines, and the level of SYNC, X and Y at every falling edge against the
expected frame (control bits, MSB-first position, even parity). I deleted
the `work/` folder before handing in, so only the three files asked for
remain.

## Mistakes found

None showed up in testing. While designing I first planned SYNC on a second
side-set bit, then saw that it would cut the delay field to 0 to 3 and need
many filler instructions, and moved SYNC to `set pins`. I also first had
`set_count=3` (SYNC, X, Y in one `set`), but then the parity bit would need a
`set` and a `mov pins` on the same data lines, which could change a line
twice in one bit, so X and Y went to `mov pins` only.

## Program length

54 instructions (54 words from `pe_sim asm`), all in page 0.

## Confusing or possibly wrong in isa.md

- After a `mov` reads `crc`, the register "stops following the data". It
  does not say outright that a later write of `crc` makes it follow the
  data again; I assumed so and the runs bear it out.
- For `out` with autopull it says "an out that empties the OSR refills it";
  it does not say what happens when an `out` would take the count past the
  threshold (does the count stop at 16, is "empty" count >= threshold?). I
  avoided the question with `out null, 15` from a count of 1, landing
  exactly on 16.
- `out pins, n` says the bits are "written from out_base up" but not
  whether exactly n pins or `out_count` pins are written. I did not need
  it (only `mov pins`, which is stated to write `out_count` pins).
- The ISR count "stops at 16" whatever the threshold; combined with
  `!isrf`, this makes the ISR usable as a small loop counter, which is not
  mentioned but works.
- The bit sampler section mixes 40 MHz and 50 MHz examples; not relevant
  here, only slightly confusing to read.

No rule was broken that I know of.
