# Task: S/PDIF receiver firmware for the protocol emulator

You are writing firmware for a small programmable I/O chip, the protocol
emulator. You have never seen its source. Everything you may use is in this
directory:

- `isa.md`: the instruction set, its timing and the assembler syntax. It
  mentions files elsewhere in a repository (`model/...`, `hw/...`,
  `docs/info.md`); you do not have them and must not look for them.
- `pe_sim`: the assembler and a simulator of the chip (the reference model
  the hardware is checked against every cycle). `./pe_sim asm FILE.s`
  assembles; `./pe_sim run FILE.s -help` explains how to run a program on
  thread 0 with a configuration, pin modes and words pushed to the TX FIFO,
  and prints every change of the pins' outputs, with the cycle number.

Rules for this test, which is measuring how easy the chip is to program:
- Read only the files in this directory, and write only here. Do not open
  anything elsewhere on the machine (no repository, no other firmware, no
  searching the filesystem). Your general knowledge of S/PDIF and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that makes the chip an S/PDIF receiver: it reads the biphase-mark
coded digital audio stream of IEC 60958 (consumer S/PDIF, as sent by a CD
player or a sound card) on pin P0 and hands the host every subframe it
carries. The chip's core clock is 50 MHz: one cycle is 20 ns, and a thread
may run every cycle. P0 is an input and must stay one; the chip drives no
pin, and the host sends it no words. The other pins read 0.

### The stream

- The sample rate is 48 kHz: 48,000 frames a second. A frame is two
  subframes, and a subframe is 32 time slots, numbered 0 to 31. A time slot
  carries one bit and is two unit intervals (UI) long. So one UI is
  1 / (48,000 x 64 x 2) s = 162.76 ns = 8.138 cycles, a time slot is 16.28
  cycles, a subframe 520.8 cycles and a frame 1041.7 cycles.
- Biphase-mark code, in time slots 4 to 31: every time slot begins with a
  transition. A 1 has a second transition in its middle (after 1 UI); a 0
  has none. The level itself carries nothing: a stream and its inverse are
  the same stream. So, inside a subframe's data, the line holds a level for
  1 UI (half of a 1) or 2 UI (a 0), never longer.
- Time slots 0 to 3 are the preamble, 8 UI that break the code on purpose
  so that a receiver can find the start of a subframe. There are three, each
  beginning with a transition; written as the levels of their 8 UI after a
  line that was low:

  | Preamble | Also called | Levels, UI 0 to 7 | Held for (UI) | Starts |
  |---|---|---|---|---|
  | B | Z | 1110 1000 | 3, 1, 1, 3 | subframe 1 of frame 0 of a block |
  | M | X | 1110 0010 | 3, 3, 1, 1 | subframe 1 of any other frame |
  | W | Y | 1110 0100 | 3, 2, 1, 2 | subframe 2 of every frame |

  After a line that was high, every level is inverted. Each preamble ends
  with the transition that begins time slot 4. A level held for 3 UI occurs
  only in preambles.
- Time slots 4 to 27 are the audio sample, 24 bits, least significant bit
  first: slot 4 is bit 0 of the sample and slot 27 is bit 23. (A 20-bit
  source puts 4 auxiliary bits in slots 4 to 7; to this task they are simply
  the low 4 bits of a 24-bit sample.)
- Slot 28 is V (validity), slot 29 U (user data), slot 30 C (channel
  status), slot 31 P (parity): P makes the number of ones in slots 4 to 31
  even.
- A frame is subframe 1 then subframe 2. 192 frames make a block; frame 0
  of a block begins with B, the others with M. The C bits of a block carry
  the channel status (a 192-bit block per subframe), and the U bits user
  data. Neither is the firmware's business: it passes V, U and C on and
  never relies on any value of theirs, or of the samples.

### Timing limits of the stream

- The rate is 48 kHz within 1000 ppm, fast or slow (IEC 60958-3 Level II
  clock accuracy), and steady over a run. Some runs are at each extreme.
- Edge jitter: each edge falls on the cycle nearest to its exact place on
  the stream's grid after that place is moved by up to 1 cycle (20 ns,
  0.12 UI) earlier or later, independently for each edge: so every edge is
  within 1.5 cycles of its exact place. That is about 0.25 UI peak to peak,
  the high-frequency end of the jitter an S/PDIF receiver is expected to
  tolerate. Some runs move the edges by the whole cycle, early and late in
  turn.
- As a result a level held for 1 UI lasts 6 to 11 cycles, for 2 UI 14 to 19
  cycles, and for 3 UI 22 to 27 cycles. No level lasts any other time while
  the stream runs.

### What a run looks like

The source is scripted: the test writes the whole stream in advance and
plays it in with `-stimulus`. It cannot react to anything the chip does.

- At cycle 0 the run joins a stream that is already running, at an
  arbitrary point of a frame (in the middle of a bit or of a preamble, but
  never in a B preamble), with P0 high or low.
- Then 2 to 190 whole frames follow, none of them frame 0 of a block. The
  chip reports nothing of them, nor of the frame the run joined.
- Then comes frame 0 of a block, with the run's first B preamble. From that
  subframe on, the chip reports every subframe, in order. The run goes on
  for at most 200 frames from there, and may cross into the next block (and
  so carry a second B).
- The stream ends after subframe 2 of its last frame: the line makes the
  one transition that ends that subframe's slot 31 (the one that would
  begin the next preamble), then holds its level, with no edge, until the
  run ends 4000 cycles later. Nothing more is reported.
- Some subframes carry a wrong parity bit (an odd number of ones in slots 4
  to 31). They are reported like any other, with the flag below set.
- Nothing else: no glitches, no other breaks in the stream, no other rate.

This narrows S/PDIF in three ways, for the reasons given: one sample rate,
not a receiver that finds the rate itself (the clock and the rate are fixed
for this test, and 48 kHz is the fastest of the three common rates, 32, 44.1
and 48 kHz, so the hardest of them for the chip); Level II accuracy, not the
12.5% of variable-pitch Level III sources, which receivers need not follow;
and a clean signal from start to end, as from a short cable.

### What the chip sends to the host

The host reads 16-bit words from thread 0's RX FIFO, as soon as each
arrives. The words are fixed by this sheet. For each subframe to report
(the run's first B preamble's subframe and every one after it, in order),
two words, and no other word:

- Word 1: bits 15..0 of the 24-bit sample (time slots 19 down to 4).
- Word 2:
  - bits 7..0: bits 23..16 of the sample (time slots 27 down to 20);
  - bit 8: V; bit 9: U; bit 10: C, each as received;
  - bit 11: 1 if the subframe's parity is wrong (slots 4 to 31 hold an odd
    number of ones), 0 if it is right;
  - bit 12: 1 in subframe 2 of a frame (preamble W), 0 in subframe 1;
  - bit 13: 1 if the subframe began with a B preamble, 0 otherwise;
  - bits 15..14: 0.

A subframe with a wrong parity is still reported in full, with bit 11 set:
what to do with it is the host's choice. The parity bit itself is not
reported.

An example. A frame 0 whose subframe 1 carries the sample 0x123456 with
V = 0, U = 1, C = 0 and a right parity, and whose subframe 2 carries
0xFEDCBA with V = 1, U = 0, C = 1 and a wrong parity, gives the four words
0x3456, 0x2212, 0xDCBA, 0x1DFE.

Timing: each word must be pushed no earlier than the first edge of its
subframe's preamble and no later than 600 cycles (12 us) after the edge
that ends its subframe's slot 31 (the first edge of the next preamble, or,
for the last subframe, the stream's last edge). A word pushed later, or a
word for the wrong subframe, fails. If you use thread 1, it must push
nothing: only thread 0's words are read.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

Here the host sends nothing at all and only records the words: finding the
preambles, telling the bits apart, assembling the sample and the flags,
checking the parity and keeping quiet until the first B are the
firmware's.

### How the test runs it

The test writes the stream to a file of `CYCLE HEX` lines (bit 0 of HEX is
P0; all other inputs are 0) and runs
`./pe_sim run spdif.s -stimulus FILE -cycles N` followed by the arguments
in `run_args.txt`, from reset, once for each run. N is the cycle of the
stream's last edge plus 4000. A run is up to about 400 frames, some 420,000
cycles. To build your own test streams, write such a file yourself.

## What to hand in (all in this directory)

1. `spdif.s`: the program for thread 0.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run` your
   program needs, from these and no other: `-config`, `-mode`, `-sampler`,
   `-bypass`, `-config1`, and `-thread1 spdif_t1.s`. Not `-stimulus`,
   `-inputs`, `-tx`, `-tx1` or `-cycles`: the test gives those. P0 must not
   be made push-pull or open-drain. The line may be empty if you need no
   flag.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.
4. Only if you use thread 1: `spdif_t1.s`, its program.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that plays in streams you have not seen, checks
that a logic analyser's S/PDIF decoder reads those streams as the same
subframes, and compares every word the chip pushes, and when, with what the
stream carries.
