# Notes: Wiegand firmware for the protocol emulator

## What I read
- `TASK.md`, in full (lines 1 to 235), in two parts.
- `isa.md`, in full (lines 1 to 699), in four parts.
- Nothing outside this folder.

## Design (first version, before any run)

Clock divider 20: one tick is 20 cycles (2 us). Every ideal edge of the send
schedule is a multiple of 20 cycles (800, 20000, 300000), so with ticks on
cycles 0, 20, 40, ... an edge written in a tick lands 1 cycle after its ideal
cycle. In ticks: a pulse is 40 low, bits are 1000 apart, the first frame
starts at tick 1000, the next frame 15000 after the last fall. For receive, the
bit loop samples the pins every 3 ticks (60 cycles) and takes the bit 2 ticks
(40 cycles) after it saw a pulse, well inside the shortest 200-cycle pulse.

Parity uses the CRC register with polynomial 1 and init 0: the register is
then 0 or 1 and each bit fed XORs into it. `crc_in=1`, so it follows IN.

Sending. `pre` (page 0) waits, pulls the command and dispatches. For a frame
it pulls the facility code (and for 26 bits the card number), feeds the first
half through `out x,1 / in x,1` to get the leading parity p1, restarts the
CRC, and leaves the first half's bits in the OSR (26: the 12 bits FC + top 4
of CN, rebuilt from the ISR; 34: FC). Every bit sent, p1 included, is fed to
the CRC. Since p1 plus the first half has even ones, at the end the CRC holds
the parity of the second half alone, for both formats, with no reset in the
middle. The trailing bit is its inverse.

One shared slot in page 1: feed X, pulse on D1 or D0 for 40 ticks, a fixed
tail delay, then a dispatcher. OSR not empty: next bit. OSR empty: the ISR
count says 26-bit first half ended (only then is it below 16), Y (2, 1, 0)
says 34-bit first half ended, second half ended (send trailing bit) or frame
done (gap, then `pre`). Every dispatcher path takes 11 ticks to the next fall,
padded with delay fields.

Receiving (pages 2 and 3, one per format, no flag needed): Y holds the idle
pin value, a bit is `mov x,pins / jmp x!=y`, then `in pins,1` with in_base 2
(P2 is the bit: high during a D1 pulse, low during a D0 pulse), then wait for
both lines high. Bit counts come from the ISR count (`!isrf`, with `in null,8`
prefill for the 8-bit FC) and, for the 4 bits of the 26-bit card number that
belong to the first half, an OSR count. The first-half parity is read into
the OSR (err1) and the CRC restarted; the end gives q, err2 = not q.

## Checker

I wrote a small Python script, `check.py`, in this folder. For one run it
writes the TX words and a stimulus file, calls `pe_sim run` once with the
arguments in `run_args.txt`, and compares every P0/P1 edge with the ideal
schedule (offset, pin, level, count, never both low) and every `rx` word
with the expected value and its time window. The reader frames it plays have
random facility codes, card numbers, wrong-parity cases (none, leading,
trailing, both) and timing, or with `ext` only the extremes (pulses 200 or
1000 cycles, spacing 2000 or 30000, frame gap 200000 or 500000). I checked
its own frame encoding against both examples in TASK.md without pe_sim (it
matched). Each call of the script is one pe_sim run and is counted below. I
deleted the script and its temporary files at the end so that the folder
holds only what TASK.md asks for.

## pe_sim runs
1. `pe_sim run wiegand.s -help`: the flag list. Config names are as in
   isa.md (clkdiv, set_base, in_base, out_msb_first, crc_poly, crc_in, ...).
2. `pe_sim asm wiegand.s`: assembled without errors, 235 words (pages 0 to 2
   padded by `.align`, 43 words in page 3).
3. Example 26-bit frame (0x7A, 0x3039) alone: 52 edges, every one exactly 1
   cycle after its ideal cycle. PASS.
4. The TASK.md example run (both example frames, then listen 26, 3 random
   reader frames): 120 send edges all +1; 9 words all correct, statuses 3, 0,
   2; each status about 500 to 1100 cycles after the last fall. PASS.
5. Listen 34 only, 4 frames: 12 words correct (statuses 2, 1, 0, 0). PASS.
6. Listen 26 only, 4 frames: 12 words correct (statuses 2, 3, 2, 0). PASS.
7. Four sends (34 ffff/ffff, 26 ff/ffff, 34 0/0, 26 0/0), then listen 34 with
   extreme timing: 240 edges all +1, 12 words correct. PASS.
8. Raw `pe_sim run` of the example frame, to look at the output myself: first
   change `pins 20001 fd`, rise `20801 ff`, last fall `520001 fd`, last line
   `520801 ff`; only the values ff, fd, fe appear, no `rx` lines.
9. Send 34 example then listen 34, 2 frames. PASS.
10. Two 26-bit sends (01/8000, 80/0001) then listen 26, extreme timing. PASS.
11. Sends 34, 34, 26, then listen 26, 1 frame. PASS.
12. Listen 26 only, 1 frame, extreme timing. PASS.
13. Four sends, no listen (26 ff/0, 34 ffff/0, 26 0/ffff, 34 0/ffff): 240
    edges all +1. PASS.
14. Send 26 then listen 34, 4 frames, extreme timing. PASS.
15. Sends 34, 26, 34 then listen 26, 4 frames, extreme timing. PASS.

15 runs in all. No run failed, so I found no mistakes by simulation; the
timing constants worked out by hand were right the first time.

## Final design, with the tick budget

Configuration (`run_args.txt`): `clkdiv=20, set_base=0, set_count=2,
in_base=2, threshold=16, out_msb_first=1, in_msb_first=1, crc_poly=1,
crc_init=0, crc_in=1`, P0 and P1 push-pull, P2 to P7 left as inputs.

Send, all times in ticks of 20 cycles:
- `pre` is exactly 1000 ticks from its first instruction to the fall of the
  frame's leading bit: two delay loops, `pull` of the command, a `jmp x--`
  chain on the command, then the format's preparation, padded so 26 and 34
  take the same time (the 26-bit path has 14 ticks of padding). The program
  starts at `pre` in tick 0, so the first fall is at tick 1000, cycle 20001.
- Slot: the fall `set pins` (1 = D1 low, 2 = D0 low) is followed 40 ticks
  later by `set pins, 3`, then a fixed tail to `next` at 989 ticks; every
  dispatcher path (next bit; 26 or 34 change of half; trailing bit) takes 11
  ticks to the next fall, so bits are 1000 ticks apart.
- Dispatcher state: OSR not empty means another bit; else ISR count below 16
  means the 26-bit first half ended (that path loads CN from Y and skips its
  top 4 bits), else Y = 2 means the 34-bit first half ended (pull the CN),
  Y = 1 means the second half ended (trailing bit = not CRC), Y = 0 means the
  frame is done.
- Gap: from `next` after the trailing bit to the next `pre` is 13008 ticks
  (a 25 by 520 tick nested loop), so the next leading bit falls 15000 ticks
  (300000 cycles) after the last one. Errors cannot add up: every edge is the
  same 1 cycle late. When the words run out, the `pull` in `pre` stalls with
  both lines high.
- A listen command jumps to page 2 (26) or page 3 (34). It is reached about
  930 ticks into `pre`, before the reader's first pulse at tick 1000 after
  the point where the next frame would have started.

Receive, per bit: `mov x, pins / jmp x!=y / jmp back` (a sample every 60
cycles), then `in pins, 1` (P2, the bit, fed to the ISR and the CRC) 40 cycles
after the detecting sample, then `wait 1 pin 2`, `wait 1 pin 3`. The frame is
parsed as leading bit (dropped from the ISR with `mov isr, null`), FC (26: 8
bits after `in null, 8`, 34: 16), for 26 the first 4 CN bits counted by the
OSR, err1 = CRC into the OSR, CRC restarted, rest of CN until the ISR is
full, trailing bit, then status = (not CRC) << 1 | err1 built with `in` and
pushed. Words go out within about 1200 cycles of the last fall.

## Program length
186 instructions (page 0: 52, page 1: 37, page 2: 54, page 3: 43). The
assembled image is 235 words because `.align` pads pages 0 to 2 with `nop`.

## Rules
I read and wrote only inside the folder. I used 15 pe_sim runs. I broke no
rule that I know of. My checker script lived in the folder and was deleted
at the end.

## Confusing or possibly wrong in isa.md
- `jmp` conditions test only X, Y and the FIFOs' counts, never a pin, and a
  `wait` watches a single pin. Waiting for a pulse on either of two lines
  therefore needs a register holding the idle pin value (`jmp x!=y`). With
  only X and Y as scratch this was the hardest part of the design.
- The CRC section does not say plainly what one read does to a register that
  is still being fed: "it stops following the data" after `mov x, crc`. I
  relied on that (and on `mov crc, null` restarting it) and the runs agree.
  A one-bit parity use (poly 1) is not mentioned, but it works.
- It is not stated that `mov x, pins` gives zeros in bits 15..8; my compare
  of two such reads does not depend on it.
- `in`, `out` and `push` with `in_msb_first`: "push right-justifies either
  way" while the ISR count stops at 16 and older bits fall out. That is what
  let a 17th bit (the leading parity bit) drop off the top, but I avoided
  depending on it and cleared the ISR instead.
- The assembler's page tracking follows the listing, so after `set page, n`
  and a jump the following lines are assumed to be in page n; I needed
  `.page 0` after each cross-page jump. isa.md says this, but it is easy to
  miss.
- Minor: the `run -help` text lists config names but not their defaults;
  isa.md does (out_count 1, set_count 1, threshold 8).

