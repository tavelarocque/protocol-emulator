# Task: SMPTE linear timecode (LTC) sender firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of SMPTE linear
  timecode, biphase mark coding and of similar programmable I/O blocks is
  fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that sends SMPTE linear timecode (LTC, SMPTE ST 12-1) at 25
frames a second, the EBU rate, on pin P0 (push-pull), on thread 0, with
the chip's core clock at 1 MHz (one cycle = 1000 ns = 1 us; the thread may
run every cycle). LTC is the timecode recorded on an audio track or sent
down a cable to keep tape machines, cameras and sound recorders in step.
Here P0 is the logic-level timecode signal (a real LTC output would follow
it with a level shifter to audio levels). The chip only transmits: nothing
is received. P1 to P7 are not used and must stay inputs.

The receiver is a logic analyser's LTC decoder (sigrok's `ltc` decoder, set
to 25 frames a second). Everything you need to know about it is here.

### The frame

Every frame is 80 bits, numbered 0 to 79 in the order they are sent. Each
field is sent least significant bit first, and the time is in binary-coded
decimal (BCD), one decimal digit to a field:

| Bits | Field |
|---|---|
| 0 to 3 | frame units (0 to 9) |
| 4 to 7 | user bits, group 1 |
| 8 to 9 | frame tens (0 to 2) |
| 10 | drop frame flag: 0 |
| 11 | colour frame flag: 0 |
| 12 to 15 | user bits, group 2 |
| 16 to 19 | seconds units (0 to 9) |
| 20 to 23 | user bits, group 3 |
| 24 to 26 | seconds tens (0 to 5) |
| 27 | binary group flag BGF0: 0 |
| 28 to 31 | user bits, group 4 |
| 32 to 35 | minutes units (0 to 9) |
| 36 to 39 | user bits, group 5 |
| 40 to 42 | minutes tens (0 to 5) |
| 43 | binary group flag BGF2: 0 |
| 44 to 47 | user bits, group 6 |
| 48 to 51 | hours units (0 to 9) |
| 52 to 55 | user bits, group 7 |
| 56 to 57 | hours tens (0 to 2) |
| 58 | binary group flag BGF1: 0 |
| 59 | polarity correction bit (see below) |
| 60 to 63 | user bits, group 8 |
| 64 to 79 | the sync word: 0011111111111101, bit 64 first |

So bit 0 is the least significant bit of the frame units digit, and the
sync word starts with two 0s, then twelve 1s, then 0, then 1.

At 25 frames a second the four flags are fixed at 0 in this test: drop
frame numbering exists only at 29.97 frames a second, and the colour frame
and binary group flags describe the source and the meaning of the user
bits, which this test leaves unspecified.

**The polarity correction bit**, bit 59, is chosen for each frame so that
the frame's 80 bits hold an even number of 1s (which is the same as an
even number of 0s). Then every frame begins at the same line level.

The frame's time is valid: frames 00 to 24, seconds and minutes 00 to 59,
hours 00 to 23. The user bits are any 32 bits.

### The line code: biphase mark

The bit rate is 25 x 80 = 2000 bit/s. One bit lasts 500 us = 500 cycles,
and half a bit 250 us = 250 cycles.

- The line changes level at the start of every bit.
- A 1 also changes level in the middle of the bit; a 0 does not.

So two neighbouring transitions are 250 or 500 cycles apart, never less
and never more, and the level itself carries nothing: a 0 is one level for
the whole bit, a 1 is one level for the first half and the other for the
second, whichever level the bit starts at.

### The run

- The frames are sent back to back, with no gap: the first bit of each
  frame starts exactly where bit 79 of the frame before it ends. That is
  25 frames a second exactly, one frame every 40 ms = 40000 cycles.
- **Time zero** is the first frame's first transition (the start of its
  bit 0). Counting the run's bits together, frame after frame (bit k of
  frame j is bit 80j + k of the run), bit n of the run lasts from cycle
  500n to cycle 500n + 500 after time zero.
- **The closing transition.** A reader knows that the last bit of a frame
  (a 1) is complete only when it sees the transition that starts the next
  bit. So after the last frame's bit 79 the line makes one more transition
  exactly where the next bit would begin, 40000m cycles after time zero for
  m frames, and then holds that level, with no transition, until the run
  ends.
- **Timing.** Every transition must be within +-2 us (2 cycles) of its
  ideal place counted from time zero: 500n cycles after it for the
  transition at the start of bit n of the run (or for the closing one, at
  n = 80m), and 500n + 250 for one in the middle of bit n. The limit is on
  the place, not on the spacing, so an error must not add up along the run.
  This is stricter than an LTC reader needs: it is set because the chip's
  clock is exact, so a correct sender puts every edge on its 250-cycle grid,
  and it keeps the frame rate at exactly 25 frames a second over the run.
- There are no other transitions: every transition is one of the above.
- **The start of the run.** A push-pull pin is high when the run begins. P0
  may change at most once at or before cycle 100 of the run (to set the
  level it will idle at), or not at all, and then must not change until
  time zero. Time zero must come no earlier than cycle 2000 and no later
  than cycle 20000 of the run. The first frame begins with a transition
  from that idle level, whichever level it is.

### An example

The time 01:23:45:12 with user bit groups 1 to 8 equal to E, 1, 5, 0, C, 7,
3, A (hex). Its 80 bits, in the order sent, four at a time:

| Bits | Field | Value | Sent |
|---|---|---|---|
| 0 to 3 | frame units | 2 | 0100 |
| 4 to 7 | group 1 | E | 0111 |
| 8 to 11 | frame tens, drop frame, colour frame | 1, 0, 0 | 1000 |
| 12 to 15 | group 2 | 1 | 1000 |
| 16 to 19 | seconds units | 5 | 1010 |
| 20 to 23 | group 3 | 5 | 1010 |
| 24 to 27 | seconds tens, BGF0 | 4, 0 | 0010 |
| 28 to 31 | group 4 | 0 | 0000 |
| 32 to 35 | minutes units | 3 | 1100 |
| 36 to 39 | group 5 | C | 0011 |
| 40 to 43 | minutes tens, BGF2 | 2, 0 | 0100 |
| 44 to 47 | group 6 | 7 | 1110 |
| 48 to 51 | hours units | 1 | 1000 |
| 52 to 55 | group 7 | 3 | 1100 |
| 56 to 59 | hours tens, BGF1, polarity | 0, 0, 1 | 0001 |
| 60 to 63 | group 8 | A | 0101 |
| 64 to 79 | sync word | | 0011 1111 1111 1101 |

Without bit 59 the frame holds 37 ones, so bit 59 is 1 and the frame holds
38. Its transitions are 80 (one at the start of every bit) plus 38 (one in
the middle of every 1) = 118. If time zero is cycle 5000, the transitions
are at 5000 (bit 0 starts), 5500 (bit 1 starts), 5750 (bit 1 is a 1), 6000
(bit 2), 6500, 7000, 7500, 7750 (bit 5 is a 1), ... , 44000 (bit 78
starts), 44500 (bit 79 starts) and 44750 (bit 79 is a 1). If this is the
last frame, the closing transition comes at 45000; if another frame
follows, 45000 is the start of its bit 0.

### The host words

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and can read 16-bit words back from the RX FIFO. What the words
mean is fixed by this sheet. Each frame is four words, in this order:

1. The seconds and the frame number, in BCD: bits 15..12 seconds tens,
   11..8 seconds units, 7..4 frame tens, 3..0 frame units.
2. User bit groups 1 to 4: bits 3..0 group 1, 7..4 group 2, 11..8 group 3,
   15..12 group 4.
3. The hours and the minutes, in BCD: bits 15..12 hours tens, 11..8 hours
   units, 7..4 minutes tens, 3..0 minutes units.
4. User bit groups 5 to 8: bits 3..0 group 5, 7..4 group 6, 11..8 group 7,
   15..12 group 8.

So the example frame is the four words 0x4512, 0x051E, 0x0123, 0xA37C. The
words of a run are the frames' words one frame after another, with nothing
between frames. The BCD digits are always valid (the ranges above); the
firmware need not check them. The chip never sends anything to the host.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The flags, the polarity correction bit, the sync word, the order of the
bits on the line, the biphase mark code and every transition's time are the
firmware's: nothing in a word says where the line changes.

A run is 1 to 6 frames. The test writes the run's words to a file, one per
line, and runs `./pe_sim run ltc.s -tx FILE -cycles N` followed by the
arguments in `run_args.txt`, from reset, once for each run. N is 20000,
plus 40000 for each frame, plus 10000. In the simulator, the TX FIFO is
refilled as soon as it has room, so you do not need to worry about the host
being slow. When the words have run out, the chip makes the closing
transition and then must leave the line alone.

## What to hand in (all in this directory)

1. `ltc.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx` or `-cycles`: the test gives those. P0 must be made push-pull
   (`-mode 0=pp`); no other pin may be made an output.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the pin waveform the way the
receiver above would, and measures where every transition falls, on runs
you have not seen.
