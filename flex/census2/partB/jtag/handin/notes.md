# Notes: JTAG controller firmware

## What I read
- TASK.md, in full (two parts: lines 1 to 139 and 140 to 272).
- isa.md, in full (four parts: lines 1 to 179, 180 to 359, 360 to 529, 530 to 699).
- `pe_sim run x.s -help` (run 1).
Nothing outside this folder was opened, listed or searched.

## Design
Configuration (run_args.txt): clkdiv=5, side-set 1 bit on P0 (TCK), `set pins`
on P1 (TMS), `out pins` on P2 (TDI), `in pins` from P3 (TDO), threshold 16,
no autopull or autopush, P0 to P2 push-pull.

With clkdiv 5 one tick is 5 cycles, a slot is 10 ticks and the high phase of
TCK is 5 ticks, so every pulse is built from a handful of instructions with
delays and the timing can be counted by reading the program. The thread's
first tick is cycle 0 and a write shows one cycle later, so every edge lands
exactly 1 cycle after its place (inside the +-2 limit), and because every
slot is exactly 10 ticks the error never adds up.

Every command is expressed as pulses of three loops, each pulse exactly 10
ticks, with TCK rising at tick R and falling at R+5:
- A: Y+1 pulses with TMS 1. On exit it sets TMS 0 at the fall and chooses
  the number of B pulses: 2 when a scan is pending (X = n, not 0), else 1.
- B: Y+1 pulses with TMS 0. On exit (`jmp x--` at the fall) it either starts
  the shift with X = n-1, or falls into the decoder D when X = 0.
- S: the shift. X counts the bits left after the current one. At the rise
  it samples TDO (`in pins,1`); a bit that is not the last decrements X,
  pushes and pulls when 16 bits are in (the ISR is then full and the OSR
  empty), puts the next TDI bit out after the fall, and sets TMS 1 at R+9
  when the next bit is the last. After the last bit it pushes the ISR and
  goes to A with Y = 0 and X = 0, giving TMS 1 (Update) and TMS 0 (Idle).
- D, the decoder, runs from R+6 of a command's last pulse (in its idle slot)
  and reaches the next command's first rise at exactly R+20 on every path:
  pull, TMS 1, `out x,12` (n or m), then bits 12 and 13 select the command.
  Reset: Y = 4, X = 0. IR: pull data, Y = 1. DR: pull data, Y = 0. Idle:
  TMS 0, Y = m-1, X = 0, straight into B.
So reset is A(5) B(1), IR is A(2) B(2) S(n) A(1) B(1), DR is A(1) B(2) S(n)
A(1) B(1), idle is B(m). A start-up delay loop drives TCK low at cycle 1 and
enters D at tick 386 so that slot 0 rises at cycle 2001. When the words run
out, the `pull` in D stalls with side-set 0, so TCK stays low.

TDO is read at the rise tick, which sees the line as it was 3 cycles before
the rising edge's place (synchroniser delay 2), well inside the window in
which the TAP holds the bit. TDI changes at R+6 and TMS at R+5 (with the
fall), R+7 to R+9 or in D, never between E-1 and F-1.

The 16-bit packing: the ISR shifts right by default, so `push` gives the
first bit in bit 0. For n of 16 or 32 the last-bit path is checked before the
"ISR full" path, so no empty extra word is ever pushed.

## Testing
I wrote a checker (check.py, in this folder while I worked) that builds a run,
makes the TAP's TDO stimulus exactly as TASK.md describes (checked against the
example stimulus in TASK.md, without pe_sim), runs pe_sim, and checks: the first
fall by cycle 100, the exact list of TCK edges (+-2), TMS at every rise, TDI at
every shift rise, no TMS change (and no TDI change on shift pulses) in pins lines
from E-1 to F-1, the rx words, and TCK low at the end. I also checked that it
reports errors by feeding it mutated copies of a saved output (no pe_sim runs).

## pe_sim runs (21 in total)
1. `run x.s -help`: printed the flags.
2. `asm jtag.s | wc -l`: 46 words.
3. `asm jtag.s | head -3`: cf1f, 0f01, c10e; assembles.
4. The TASK.md example (words and stimulus as given), N 3700: pins 1 fe (TCK
   low), rises at 2001, 2051, ..., falls 25 later; rx 5 and rx 60 (0x3C).
   Every edge is +1 cycle from its place.
5. Checker on the example's shape (random data): no errors, offset +1.
6. Checker, 12 edge-case commands: R, DR 1, IR 2, DR 16, IR 17, DR 32,
   idle 1, IR 32, DR 15, idle 255, R, DR 17 (24 words, N 24850): no errors.
7 to 21. Checker, random runs of 1 to 12 commands, seeds 101 to 115 (reset,
   IR 2 to 32, DR 1 to 32, idles 1 to 255): no errors in any, offset always +1.

## Mistakes
None found in the program by the tests. The first version passed every run.
The helper files I made (check.py, the example tx and stimulus files, a saved
output and the checker's temporary tx and stimulus files) were deleted at the
end so that the folder holds only what TASK.md asks for besides the kit.
No rule was broken that I know of.

## Things in isa.md that were confusing or seem wrong
- It does not say in which cycle the thread's first instruction runs in
  pe_sim; run 4 showed cycle 0 (its write shows as `pins 1`). The "held one
  more cycle after a memory write" rule did not show up in pe_sim.
- `out pins, count`: "written from out_base up" does not say whether it
  writes `count` pins or `out_count` pins (mov pins says out_count). I used
  count 1 and out_count 1, so it did not matter.
- Design goal 1 says every instruction takes one clock cycle plus its delay;
  with clkdiv above 1 that is ticks, not cycles (said later, in the clkdiv
  row).
- The bit sampler section mixes a 40 MHz and a 50 MHz core clock; not used.
- It refers to files that are not in the kit (model/isa.ml, model/firmware.ml,
  bin/pe_sim.ml, docs/info.md, hw/top.ml).
Nothing I used behaved differently from isa.md.

## Program length
46 instructions (one page, start 0).
