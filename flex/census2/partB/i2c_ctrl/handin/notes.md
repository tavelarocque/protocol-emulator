# Notes: I2C controller firmware

## What I read
- TASK.md, in full, in three parts (lines 1-120, 120-240, 240-343).
- isa.md, in full, in four parts (lines 1-180, 180-360, 360-530, 530-699).
- The help text of `pe_sim run` and of bare `pe_sim` (runs 1 and 2 below).

Nothing else on the machine was opened. See "Rules" at the end for two
borderline things I did.

## Design

The thread runs with `clkdiv=4`, so one tick is 4 cycles. That choice does
two jobs at once. The bit grid becomes whole ticks (a clock is 26 ticks: 14
low, 12 high; START to first fall is 12 ticks), and the wait timeout, which
counts ticks, reaches 65535 ticks = 262,140 cycles, inside the 250,000 to
350,000 window for the SMBus timeout. With `clkdiv=1` the longest timed wait
would be 6.5 ms and the 25 ms timeout would need chained waits.

SCL is the side-set pin (P1, one side-set bit), SDA (P0) is written by
`set pins` for constants and `out pins, 1` for data bits, with
`out_msb_first` and `in_msb_first` so bytes go and come MSB first, and
`threshold=16`. The OSR count is the bit counter of a byte the chip sends
(`out null, 8` then 8 bits brings it to 16, so `jmp !osre` ends the loop),
and the ISR count is the bit counter of a byte it reads (`in null, 8` then
8 bits).

Every clock follows one template. The instruction that makes SCL fall runs
at tick f; SDA changes at f+1 (4 cycles after the fall, inside the 3 to 34
window); at f+14 a `wait 1 pin 1 timeout side 1` lets SCL go and waits for it
to be high; it completes at tick T (f+15 without a stretch); the next fall is
at T+11. Because every clock is timed from the tick at which the chip saw
SCL high, a stretch shifts everything after it with no error adding up:
the chip sees a rise at R two cycles later (synchroniser) plus up to 3 for
the tick, so its later edges land 1 cycle early to 2 late of their places.
Without a stretch every edge is exactly 1 cycle after its place.

Registers by phase:
- address phase: ISR holds the header with count 0 (so `!isrf` holds), Y is
  n for a write and 0 for a read (the number of words to throw away if the
  address is not acknowledged).
- write data: OSR the byte, Y the data bytes not yet acknowledged (current
  one included), ISR holds rs with count 16, written by `in x, 16`, so
  `!isrf` is false: that is how the shared acknowledge code tells the
  address byte from a data byte.
- read data: X the bytes left, Y 0, ISR the byte coming in, OSR the header.
- end: Y = rs.

The acknowledge of a byte the chip sent is read early, at f+11 of the
acknowledge clock (44 cycles after the fall, after the 3.45 us data-valid
time and after the scripted target's change at +10), with
`mov osr, pins; out null, 15; out x, 1`. That leaves the high phase free for
the branch.

The hard part was a NACK. The words the failed write still has in the
host's stream (up to 15) must be thrown away between the NACK and the next
START, whose place is fixed, and every SCL and SDA edge in between must be
an instruction at an exact tick, so no loop can run across one. The NACK
code (page 2) therefore throws the words away in constant time, split by
bit 3 of the count: 8 unrolled `pull`s (or a delay of the same length) in the
high phase of the end clock, then the count & 7 in the 24 ticks between the
STOP and the START by a loop that compares X (counting down from 7) with Y:
it idles until X = Y and pulls from then on, 2 ticks a pass either way, so
it always takes 17 ticks. The status word is pushed before the STOP.

A timeout is the wait's own: the vector (address 110) pulls SDA low, pushes
0x0400 (about G + 262,170), throws away the unsent words of a write (Y - 1,
or none if Y is 0), waits without a timeout for SCL to rise and joins the
STOP code, so the STOP is at R + 48 and the next START at R + 152.

A transaction that runs to its end pushes 0x0100 after the last SCL rise
(so a timeout in that last low phase replaces it), then makes a STOP or a
repeated START from rs. The header is decoded in `begin`, whose `pull` is 4
ticks before the START; when the words run out that `pull` stalls with both
lines released.

The program is longer than one 64-word page, so it is in three: page 0 the
header, the bit loop for bytes the chip sends, the acknowledge and the
dispatch; page 1 reading, the end of a transaction, the STOP tail and the
timeout vector; page 2 the NACK code. Each crossing is `set page, n` then
`jmp`, and I put `.page n` after each crossing so the assembler checks the
following lines against the right page.

Configuration (`run_args.txt`): `clkdiv=4, sideset_base=1, sideset_count=1,
set_base=0, set_count=1, out_base=0, out_count=1, in_base=0, threshold=16,
out_msb_first=1, in_msb_first=1, timeout=65535, timeout_vector=110`, pins 0
and 1 open-drain.

## Testing method

I wrote a small Python model of TASK.md's timing (in a scratch subfolder of
this folder, deleted before handing in). From a list of transactions (address,
direction, bytes, rs, which byte the target NACKs, stretches, timeout) it
writes the TX file and the target's stimulus, and checks pe_sim's output:
every SCL output edge in order and within 2 (8 after the first stretch)
cycles of its place, START/STOP edges in their windows, every SDA change
inside F+3..F+34 of the actual fall (or the one timeout change), the chip's
bit at every rise, SDA released through every target clock, lines released
at the end, the RX words, and the 0x0400 push window. I checked the model
against the example first: it rebuilds the example's stimulus file exactly
and its N of 8022. I also fed it hand-damaged copies of the example output
to see that it reports the faults.

## pe_sim runs (44)

1. `./pe_sim run x.s -help`: the run flags.
2. `./pe_sim` alone: the subcommand list.
3. `./pe_sim asm i2c_ctrl.s`: assembled with no errors, 161 words.
4. The example from TASK.md (4 words, its stimulus, 8022 cycles): START at
   1001, SCL falls 1049, the stretch at 5038 followed by a fall at 5085, STOP
   at 6021, rx 0x009E, 0x0100, 0x0100. Later checked by the model: OK.
5. tA: 15-byte write, address NACK (15 words thrown away), then a write: OK.
6. tB: 15-byte write with a stretch, NACK on byte 1 (14 thrown away): OK.
7. tC: 9-byte write, NACK on byte 1 (8 thrown away, the unrolled block alone): OK.
8. tD: 7-byte write, timeout after byte 2, then a write: OK.
9. tE: 4-byte read, stretch, timeout after byte 2: the model reported SDA
   changes in a target clock. They were the timeout's SDA fall and the STOP,
   which TASK.md allows; the model was wrong, not the program. Fixed the
   model and re-checked the same output (no new run): OK.
10. tF: 2-byte write with rs, timeout in its last low phase: OK.
11. tG: read with an address NACK, then a write: OK.
12-31. Twenty random runs (seeds 1 to 20: 1 to 6 transactions, random
   kinds, sizes, rs, NACKs, stretches of 20 to 5000 cycles, some timeouts):
   all OK. Over these and tA-tG: 81 transactions, 34 reads, 23 with rs, 15
   address NACKs, 10 data NACKs, 108 stretches, 9 timeouts. Largest SCL
   edge error 1 cycle in the 2-cycle window, -1 to +2 in the 8-cycle one.
32. tH: write with two 240,000-cycle stretches (one in the last low phase
   before a repeated START), then a 15-byte read with stretches up to
   240,000: OK (no false timeout).
33. tI: 15-byte write timing out right after the address (14 thrown away,
   target holding 700,000 cycles), a read with address NACK, a write with a
   data NACK: OK.
34. tJ: six transactions joined by repeated STARTs, one with a data NACK: OK.
35-44. Ten more random runs (seeds 101 to 1001): all OK.

## Mistakes found
- In the model only (run 9, above). No fault was found in the program by
  any run. Before writing code I also caught on paper that a discard loop
  after a NACK could not fit between the fixed edges, which led to the
  constant-time split above.

## Program length
154 instructions, in a 161-word image (7 `nop` words are `.align` filler at
the ends of pages 0 and 1).

## Things in isa.md that were confusing or seem wrong
- The v1 history says the dedicated timeout counter allows the millisecond
  stretches of real I2C devices, but `timeout` is at most 65535 cycles, 6.5
  ms at 10 MHz, below SMBus's 25 ms. It only works with a clock divider (as
  here) or by chaining waits through the single vector, which is awkward.
- There is no conditional jump on a pin, so testing one input bit costs
  three instructions (`mov osr, pins; out null, 15; out x, 1`) and a
  register. There is no arithmetic either; throwing away a variable number
  of words in fixed time took most of a page.
- It is not said whether `mov x, pins` gives the 8 pin levels in the low
  byte with zeros above; I did not rely on it.
- The assembler follows `set page` down the listing, so
  after a `set page, n; jmp` pair in the middle of a page the lines after it
  are checked against page n unless a `.page` line follows. The text says
  this, but it is easy to miss.
- isa.md does not say whether `pe_sim run` drains the RX FIFO; it does
  (pushes never stalled).
- Whether the synchroniser delays the line as a whole or only the other
  device's drive, for an open-drain pin the chip itself releases, is not
  fully clear ("a thread's own output ... is never delayed"). It did not
  matter here, because the chip waits one tick after letting SCL go.

## Rules
- I used `python3` (and ran `which python3` once, which printed its path
  outside this folder) to run my own checker. I opened nothing outside the
  folder, but that lookup was a search of the system path, which may count
  against the rule.
- No em-dashes were used.
