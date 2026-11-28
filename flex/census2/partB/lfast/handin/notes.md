# Notes: LFAST/SIPI sender for the protocol emulator

## What I read

- `TASK.md`, in full, in two parts (lines 1 to 120, then 120 to the end).
- `isa.md`, in full, in four parts (lines 1 to 180, 180 to 360, 360 to 530,
  530 to the end).
- The output of `./pe_sim run x.s -help` (run 1).
- Nothing outside this folder. A directory listing of this folder showed its
  parent (`..`) as an entry; I did not follow it.

## Design

Clock divider 1 (every cycle), so a bit is 10 cycles, timed with delay
fields. The program has two parts: an untimed preparation in the idle gap,
and a timed frame in which every pin write executes exactly 10k cycles after
the frame's first `set pins, 1`.

Preparation. `pull` takes the command word. Since the command word's low byte
(tag in bits 7..5, command in 4..0) is exactly the SIPI header's top byte,
the header H is built in the ISR (which shifts right, new bits on top, so it
is built lowest bit first): `in null,1`, `in y,2` (channel), `in null,5`,
`in x,8` (tag and command). The command is then classified by shifting its
bits out of the OSR (c4, then c3 or c2) into four classes. Each class sets X
to the number K of further 16-bit words (read 2, write 4, trigger or JTAG ID
0, stream 16) and Y to the top five bits of the LFAST header (sss01: 9, 13,
5, 29). The header's last three bits are zeros, which the OSR shifts in for
free.

Frame. The sync pattern is unrolled `set pins` with delays (no registers
needed); two of its padding slots load the OSR with Y and shift it left by
11, so the header byte is on top. The LFAST header goes out with `out pins,1`
(7 in a loop, the 8th followed by `mov crc, null`, `mov osr, isr` and a jump,
inside the same 10 cycles). The SIPI header and the data words go out
through one loop: 15 bits in an inner loop on Y, the 16th bit followed by
`jmp x-- word`, then either `pull` (next word) or `mov isr, crc`, each path
exactly 10 cycles. So the CRC register (polynomial 0x8408, that is 0x1021
written low power first, init 0xFFFF) sees exactly the SIPI bits, MSB first.
Its read value has the first bit to send in bit 0, so instead of reversing
it I put it in the ISR and send `mov pins, isr` then `in null, 1` (shift
right) per bit. The loop runs 17 times: after 16 shifts the ISR is 0, so the
17th iteration is the sleep bit.

Gap. After the sleep bit, `wait 1 pin 0 timeout` waits for P0 (our own
push-pull output, read back with no delay) to be high, which it never is, so
it stalls 300 cycles and jumps to `timeout_vector` = 0 = `main`. That is a
one-instruction delay. The gap from the end of the sleep bit to the next
rise comes out at 318 to 320 cycles (limits 200 to 2000).

Start. `start` = 59 = the CRC loop `cb`: at reset Y = 0 and the ISR is 0, so
it writes P0 = 0 once (the pin is low from cycle 1), falls into the wait,
and the first frame's first rise is at cycle 331 (limits 200 to 5000). When
the words run out, `pull` stalls with P0 low.

Configuration (`run_args.txt`):
`-config out_msb_first=1,threshold=16,crc_poly=0x8408,crc_init=0xFFFF,start=59,timeout_vector=0,timeout=300 -mode 0=pp`.
out_base, out_count, set_base and set_count are left at their defaults (P0,
one pin).

## pe_sim runs (20 in all)

1. `pe_sim run x.s -help`: the flag list (config field names as in isa.md).
2. `pe_sim asm lfast.s`: assembled with no errors; I looked at the last words
   (`mov pins, isr [4]` is 0xA898, the wait is 0x2110) to find `cb`'s
   address, 59.
3. `pe_sim asm lfast.s | wc -l`: 63 words. (I put two runs in one command
   here; both counted.)
4. The task's example (words 0x02A6, 0x0003, 0x4A5C, 0x1357, 0x9BDF,
   0x0312), 9000 cycles: P0 low at cycle 1, frame 0 at 331 (121 bits, 56
   changes), frame 1 at 1860 (57 bits, 28 changes, exactly the list in
   TASK.md), gap 319. Every change exactly on its ideal cycle.
5. to 20. Sixteen runs from a generator (with -cycles set by the task's rule
   N = 5000 + sum of frame length + 2000): all six reads and writes with tag
   7 channel 3 and data 0xFFFF; writes, trigger, JTAG ID and four streams
   with tag 1 or 0 channel 0 (9 frames); six streams of all-ones data (the
   longest run); six triggers with tag 0; one JTAG ID; and eleven random runs
   of 1 to 6 frames with random commands, tags, channels, addresses and data
   (reads 0x00/0x01 with tag 0 excluded, as in the test). All 16 PASS: every
   change of every frame at exactly its ideal cycle (0 cycles off, not just
   within 1), first bit exactly 10 cycles, gaps 318 to 320, no stray change
   before, between or after frames.

I checked the waveforms with a small Python script I wrote in this folder
(`check.py`). It built the ideal bit stream from the words (its CRC-16/CCITT-
FALSE gives 0x29B1 for `123456789`, 0xDC7F and 0x18D8 for the example, and
its change list for the JTAG ID frame equals TASK.md's), compared it with
the `pins` lines, and checked the start, gap and stray-change rules. I
deleted it and the test word files before handing in, so the folder holds
only what TASK.md asks for.

## Mistakes found

None showed in simulation: the first full run already matched. While
designing, I dropped two ideas on paper before writing code. Autopull would
have fetched the next frame's command word into the OSR at the end of every
frame (and in the middle of the preparation), and `mov osr, isr` would then
have overwritten a word. And reversing the CRC through the ISR as in isa.md's
example takes about 48 cycles, far more than the 10 available between the
last data bit and the first CRC bit; sending it from the ISR's bit 0 with
`mov pins, isr` avoids the reversal.

## Program length

63 instructions (one page, addresses 0 to 62).

## Confusing or possibly wrong in isa.md

- "When a thread is started ... the ISR is empty" does not say what value it
  holds. My start path writes the ISR's bit 0 to P0, so it relies on that
  value being 0; the simulator shows it is (P0 goes low at cycle 1 and
  stays low). The frames themselves do not rely on it (`in null, 1` is
  there).
- "crc_poly ... written low power first" took a moment: it means the
  bit-reversed polynomial (0x8408 for 0x1021), which the Ethernet and USB
  examples confirm.
- The CRC section says a read "stops following the data" until `crc` is
  written; it is not said whether a later write restarts it following data
  at once. The simulator shows it does (the CRCs are right in every frame).
- Using a `wait ... timeout` on a thread's own output pin as a long delay
  works, but isa.md never says a timeout jump is meant for that; it reads as
  an error path.
- Not wrong, but easy to trip on: `out` without autopull past the threshold
  keeps shifting (zeros), which I relied on for the LFAST header's last
  three bits.

No rule broken that I know of.
