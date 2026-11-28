# Notes: SpaceWire sender on the protocol emulator

## What I read

- `TASK.md`, in full (one read of 196 lines).
- `isa.md`, in full, in four parts (lines 1-180, 180-360, 360-540, 540-699).
- `./pe_sim run x.s -help` (run 1 below) for the exact flag and config names.
- Nothing outside this folder. I wrote only in this folder.

## Design

The key observation is that every SpaceWire character has an even number of
bits (10 or 4), and Data xor Strobe flips on every bit and starts at 0. So at
the start of every character the bit index is even, and the Strobe level of a
bit is fixed by its bit and by whether its position inside its character is
even or odd:

- even position: bit 1 gives pins (D=1,S=0) = value 1, bit 0 gives (0,1) = 2
- odd position: bit 1 gives (1,1) = 3, bit 0 gives (0,0) = 0

So no line state has to be carried: each bit is one `set pins, v` (set_base 0,
set_count 2, so bit 0 of v is Data on P0 and bit 1 is Strobe on P1) at its
grid cycle, and the program flow only knows the position parity. I checked this
against the table in TASK.md by hand (ESC 2 3 1 3, FCT 2 3 2 0, ESC after EOP
1 3 1 3).

Parity. The parity of a control character's two bits is 0 for ESC and FCT and
1 for EOP and EEP, so only a data byte's parity has to be computed. For that I
use the CRC register as a 1-bit accumulator: `crc_poly=1`, `crc_init=0`. By
the rule in isa.md (if the bit differs from bit 0, shift right and add the
polynomial, else shift right) a register that holds 0 or 1 becomes `r xor bit`.
Each data bit is taken with `out x, 1`, which also feeds the CRC; after bit 7,
`mov y, crc` gives the byte's parity q in y, and `mov crc, null` at the next
data character restarts it. Next parity bit: after data, data P = !q and
EOP/EEP P = q; after EOP/EEP, data P = 0 and ESC P = 1; in NULLs every P is 0.

Words. `threshold=10`, `autopull=1`, plus one explicit `pull` at reset (so no
`out` ever finds the OSR empty and loses a tick). After the 8 data bits,
`out x, 2` takes word bits 8 and 9 (x = 1 for EOP, 2 for EEP, 0 for neither)
and empties the OSR, which autopull refills in the same cycle if the FIFO has
a word. After an end marker, `jmp !osre` tells whether another word came: yes
gives a data character, no gives NULLs forever.

Timing (T = cycle of a character's parity-bit `set`): the bit sets come at
T, T+5, ... exactly. The data bits b0..b5 run in a loop of (even, odd) pairs,
10 cycles a pair, `out x,1; jmp !x; set; jmp` per bit with the delays placed so
both branches land on the same cycle. b6 and b7 are unrolled (b6's head is
duplicated, since the two loop exits cannot both fall into it). After b7's set
(T+45) there are exactly four cycles: `mov y, crc`, `out x, 2`, `jmp !x`
(end marker or not), and a `jmp` on y that picks P. That makes four leaves
(data P=1, data P=0, marker P=1, marker P=0), each a `set` at T+50, and each
leaf is the fall-through of exactly one of the four last jumps, using `jmp !y`
in some places and `jmp y--` (jumps when y != 0) in others so the fall-throughs
land on different leaves. In the end-marker code `jmp x-- next` is a decrement
used as a filler, turning EOP 1 / EEP 2 into 0 / 1 for `jmp !x`.

Start: `set pins, 0` in cycle 0 (both lines low from cycle 1), a wait of
3 x 514 cycles, then two NULLs (first bit change at cycle 1547, on Strobe),
then the first data character with P = 1. Then packets back to back, then
NULLs forever (one change every 5 cycles, so the last change is within 5
cycles of the end of the run).

Pages. The link code is 63 words; the reset code is 24. The link code is in
page 1 (after `.align`), the reset code in page 0 with `start` 0. The reset
code does `set page, 1` before the NULLs (which have no jumps) and then
`jmp dp1` into page 1.

`run_args.txt`:
`-config set_base=0,set_count=2,threshold=10,autopull=1,crc_poly=1,crc_init=0 -mode 0=pp -mode 1=pp`

## Testing

I wrote a checker script (check.py, in this folder while I worked, deleted
before hand-in since TASK.md asks only for three files) that builds the word
file for a list of packets, runs pe_sim with `-cycles` as TASK.md defines N
and the flags from run_args.txt, and then independently: checks both lines go
low by cycle 100 and stay low, the first change is in [1100, 3000], every
change is on the grid t0 + 5k within +-1 with no bit missing or extra,
neighbouring changes are at least 4 cycles apart, exactly one line changes per
bit, the last change is within 10 cycles of the end, decodes characters from
the Data levels, checks every parity bit by the sheet's rule, counts leading
NULLs (1 to 16), compares the packets with the expected bytes and markers, and
checks that only NULLs follow. I checked the checker itself by comparing the
example run's raw trace by hand with the table in TASK.md, and with a negative
test (run 27).

## pe_sim runs

1. `pe_sim run x.s -help`: printed the flags and the config field names.
2. `pe_sim asm spacewire.s`: assembled without error, 127 words (64 for page 0
   including 40 padding nops from `.align`, 63 for page 1). The assembler
   accepted `jmp dp1` to a page 1 label after `set page, 1` in page 0 code.
3. Checker, the sheet's example (0xA5, EOP): OK. t0 = 1547, 2 leading NULLs.
4. Raw run of the example, first 50 lines: pins fc at cycle 1, then fe ff fd ff
   fe ff fe fc (two NULLs), fd fc fd fc fd fc fe ff fe ff (0xA5 with P=1), fe ff
   fe ff (EOP, P=0), fd ff fd ff (ESC, P=1), fe ff fe fc (FCT): matches the
   table in TASK.md bit for bit.
5. Checker, the sheet's words 0x0012 0x0134 0x0256: OK.
6. Checker, edge set (6 packets: 0x00 EEP, 64 x 0xFF EOP, 01 80 7F FE EEP,
   0x55 EOP, AA 00 EOP, 0xFF EEP): OK.
7. to 26. Checker, 20 random runs (seeds 1 to 20, 1 to 6 packets of 1 to 64
   random bytes, random EOP/EEP, including runs of six packets and 64-byte
   packets): all OK, all with the edges exactly on the grid.
27. Negative test of the checker on the sheet's words: it reported the
   content mismatch when I gave it a wrong expected byte, and an off-grid and
   too-close edge when I moved one edge by 2 cycles in the trace.

27 runs in all. No mistakes were found in the program; it passed on the first
run. My only design corrections happened on paper before writing code (first
attempt looped over all 8 data bits and had only 3 free cycles after bit 7;
then I found the end-marker bits could not be read in time and unrolled b6/b7
and built the four-leaf jump tree).

## Program length

87 instructions (24 in page 0, 63 in page 1). The assembled image is 127 words
because `.align` pads page 0 with 40 nops.

## Confusing or possibly wrong in isa.md

- The CRC section says "`mov` reads it and restarts it", but the `mov`
  section says a read leaves the high half in the low half and the register
  "stops following the data", and only a write restarts it from `crc_init`.
  These read differently. My program does not depend on which is right: it
  reads once after the last data bit and always writes `crc` before the next
  data bit.
- It is easy to miss that the CRC takes only the first bit of each `out`, so
  `out x, 2` feeds it one bit. I made sure the CRC is read before that `out`.
- The assembler section says it follows PAGE down the listing and that `.page`
  covers what it cannot see, but does not say whether it follows `set page`.
  It does (run 2 accepted a jump to a page 1 label after `set page, 1`).
- With `autopull`, an `out` that finds the OSR empty "spends that tick
  fetching" and runs on the next, which would shift a bit by one cycle. A
  thread starts with the OSR empty, so the first `out` of a program that relies
  only on autopull would be one cycle late. I used one explicit `pull` at reset.
- No instruction tests a single bit of a register, and `jmp` conditions only
  look at X, Y, the OSR count and the ISR count, so the parity has to go
  through Y and the end-marker bits through X; this, not the cycle budget, was
  the hardest part.
- The bit-sampler section's numbers are for 40 MHz while this task is at
  50 MHz; not relevant here, only noting that the doc mixes clock rates.

No rule was broken as far as I know: I read and wrote only inside this folder,
used no web, and ran pe_sim 27 times.
