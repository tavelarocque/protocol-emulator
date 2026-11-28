# Notes: ARINC 429 transmitter for the protocol emulator

## What I read

- `TASK.md`, in full, in two parts (lines 1 to 100, 100 to 198).
- `isa.md`, in full, in four parts (lines 1 to 180, 180 to 360, 360 to 530, 530 to 699).
- `./pe_sim run x.s -help` output (run 1).
- Nothing outside this folder. I did not open any of the `model/`, `hw/`, `docs/`
  files `isa.md` mentions.

## Design

Pins: `set pins` with `set_base=0`, `set_count=2`. Value 1 is HI (P0 high), 2 is LO
(P1 high), 0 is NULL. The first instruction is `set pins, 0`, so both pins are low
from cycle 1 of the run (the pins line shows `pins 1 fc`).

Bit order. With the OSR shifting least significant bit first (the default), the
only field in the wrong order is the label. Per ARINC word the firmware builds two
16-bit values whose bit 0 is the first bit on the line:

- V = line bits 1 to 16 = (first host word bits 15..8) << 8 | reverse8(label).
  Built in the ISR with `in_msb_first=1` (ISR shifts left, new bits at the bottom):
  `out y,8` (label), `out x,8` (high byte), `in x,8`, `mov osr,y`, then the 8-step
  loop `out x,1 / in x,1`, which reverses the label (the first bit in ends highest).
- W = line bits 17 to 32 = parity << 15 | second host word bits 14..0. Built with
  `in x,1` (parity) then `in y,15` (second word), so the 16-bit ISR keeps the parity
  at bit 15.

Parity uses the CRC register with `crc_poly=1`, `crc_init=1`. With that polynomial,
each fed bit b makes r = (b != r0) ? (r>>1)^1 : r>>1, so r stays 0 or 1 and equals
1 xor (all bits fed): exactly the odd-parity bit (1 when the 31 bits hold an even
number of 1s). Because every OUT feeds it, the CRC is restarted (`mov crc, null`)
after the label reversal, then fed each host bit once with `out null,1` loops: 16
bits of the second word (bit 15 is 0, which leaves r alone) and 16 bits of V (all of
the first word, permuted; order does not matter for XOR). `mov x, crc` then gives
the parity bit.

Both host words are pulled before the word starts, so nothing can stall mid-word.

Emission loop, every bit exactly 100 cycles (c0 = the bit's `out x,1`):
- c0 `out x,1`, c1 `jmp !x zero`, c2 `set pins,1` + c3 `jmp high`, or c2
  `set pins,2 [1]`: rise shows at c3 on both paths.
- c4 `set x,22 [1]`, c6..c51 `jmp x-- w1 [1]` (23 x 2), c52 `set pins,0`: fall shows
  at c53, so every pulse is 50 cycles.
- c53 `jmp !osre skip`. Normal path: c54 `set x,21`, then `jmp x-- w2 [1]` 22 x 2
  = 44 cycles, c99 `jmp emit`. After 16 bits the OSR is empty: c54 `jmp y-- refill`
  (Y is 1 the first time), c55 `mov osr,isr` (W), c56 `set x,19 [1]`, c58 `jmp w2`,
  then 20 x 2 = 40 cycles, c99 `jmp emit`. After 32 bits Y is 0, the jmp falls
  through and c55 `jmp word` starts the next word.

Gap: `set x,31` + `jmp x-- gap [15]` = 513 cycles, plus 105 cycles of preparation.
Computed and measured: first rise at cycle 622 (limit 500 to 5000) and every gap
574 cycles (limit 400 to 2000). After the last word the thread stalls at `pull` with
both pins low.

Pin timing: each bit's rise is at exactly 100(k-1) after the word's time zero (no
drift, error 0), every pulse 50 cycles wide.

## Test harness

`check.py` (written here) encodes ARINC words into the host's two TX words, writes
`tx_test.txt`, runs `pe_sim run arinc429.s -tx ... -cycles 5000+5200n` with the
arguments from `run_args.txt` (one pe_sim run per call), and checks from the pins
lines: low by cycle 100, first time zero 500 to 5000, P0 and P1 never high
together, pulse count exactly 32 per word (so no stray edges), the pin of each bit
against the expected bit (label MSB first, rest LSB first, odd parity), rise within
+-2 of 100(k-1), widths 48 to 52, gaps 400 to 2000, nothing left high at the end, no
`rx` lines. I checked its encoding against the TASK example by hand: it gives
0x0683, 0x368F and the line bits 10000011 01 1000001111000101101 10 1, which match
the table in TASK.md.

## pe_sim runs (17 in total)

1. `run x.s -help`: printed the flags list (config field names as in isa.md).
2. `asm arinc429.s | wc -l`: 44 words, assembled without errors.
3. `asm arinc429.s | head -3`: c000, c09f, 1e82 (first words, looked sane).
4. `run` on the TASK example (0x0683, 0x368F), 10200 cycles, raw output: `pins 0 ff`,
   `pins 1 fc`, first rise `pins 622 fd`, falls 50 later, last fall at 3772. The
   upper six register bits stay 1 (input pins show their register bit, as isa.md
   says); only P0/P1 move.
5. check.py on the TASK example: PASS, first rise 622.
6. check.py, 8 random words (seed 1): PASS, gaps all 574.
7. check.py, 8 edge words (label 001/377/000/200/252/125, data 0, 7FFFF, 40000,
   00001, 55555, 2AAAA, all SDI and SSM values): PASS.
8. to 11. check.py, random runs of 3, 4, 5, 6 words (seeds 2 to 5): all PASS.
12. Negative test of the checker: same example run, with the expected parity bit
    flipped in the checker: it reported "word 0 bit 32 on P0, want P1", so the
    checker does catch a wrong bit.
13. check.py, 1 random word (seed 7): PASS.
14. to 17. check.py, 8 random words each (seeds 11 to 14): all PASS.

No mistakes were found in testing: the first full run already passed. The timing
was worked out on paper first (listed above in the design).

## Program length

44 instructions (one page; no `set page` needed).

## What in isa.md was confusing or seems wrong

- The CRC section says "`mov` reads it and restarts it (see `mov`)", but the `mov`
  section says reading stops it following the data and only writing restarts it from
  `crc_init`. I wrote it explicitly (`mov crc, null`) to restart, so either reading
  works for this program, but the two sentences disagree.
- It is not stated directly whether `mov crc, ...` (crc as a destination) is allowed;
  it is implied by "Writing `crc`, from any source". It assembled and worked.
- Using the CRC register as a parity generator (polynomial 1) is not mentioned; it
  follows from the stated rule, and worked as derived.
- `out pins, count` does not say whether it writes `count` pins or `out_count` pins.
  I avoided the question by using only `set pins`.
- The `pins` output line shows the whole output register, so unused input pins read
  as 1 (`fc` for NULL). The doc does say this, but it is easy to misread `fc` as
  pins driven high.
- The SRAM "held for one more cycle after a write" rule did not seem to apply in
  `pe_sim`: `set pins, 0` at cycle 0 shows at cycle 1.

## Rules

I read and wrote only inside this folder. Files I wrote: `arinc429.s`,
`run_args.txt`, `notes.md`, `check.py`, `tx_ex.txt`, `out_ex.txt` (the raw output
of run 4); `tx_test.txt` was written by check.py and deleted at the end. No rule was
broken that I know of.
