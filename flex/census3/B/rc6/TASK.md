# Task: RC-6 infrared receiver firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of RC-6 and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that receives Philips RC-6 infrared remote control frames, mode 0,
with the chip's core clock at 1 MHz (one cycle = 1000 ns = 1 us; a thread
may run every cycle). Thread 0 must hand the words to the host; thread 1
may be used too. The chip only receives: it drives no pin, and the host
sends it nothing.

### The pin

| Pin | Signal | Mode |
|---|---|---|
| P0 | the output of a 36 kHz demodulating infrared receiver module | input, required |
| P1 to P7 | not connected; they read 1 | input, required |

Every pin stays an input: `run_args.txt` must not make any pin push-pull
or open-drain.

The module is active low. P0 is high while the module sees no infrared
carrier, which is the idle state, and low while it sees the remote's 36 kHz
carrier. A stretch of carrier is a **mark** (P0 low); a stretch without it
is a **space** (P0 high). The carrier itself never reaches the chip.

### The frame

RC-6 counts time in **units** of 16 periods of its 36 kHz carrier, 444.444
us nominally. The remote's oscillator is within 1 % of nominal, so here a
unit T is anything from 440.0 to 448.9 us (cycles), one value for a whole
run, not known to the firmware in advance.

A mode 0 frame is 52 units long. Its **time zero** is the fall of P0 that
begins the leader. In order:

| Field | Units | Content |
|---|---|---|
| Leader | 8 | a mark of 6 units, then a space of 2 |
| Start bit | 2 | always 1 |
| Mode bits mb2, mb1, mb0 | 6 | 0, 0, 0 (mode 0) |
| Trailer bit (the toggle bit) | 4 | 0 or 1, double width |
| Address (control field) | 16 | 8 bits, most significant bit first |
| Command (information field) | 16 | 8 bits, most significant bit first |

Every bit after the leader is Manchester coded, in two equal halves of
opposite level: a **1 is a mark then a space**, a **0 is a space then a
mark** (the opposite of RC-5). The halves are 1 unit each, except in the
trailer bit, where they are 2 units each. So there is always an edge in the
middle of a bit, and an edge between two bits only where the half that
ends the one and the half that begins the next differ in level. Where two
neighbouring halves have the same level they make one longer mark or
space. Before the module's distortion (below)
every mark inside a frame is 1, 2, 3 or 6 units long and every space 1, 2
or 3 units.

The frame ends 52 units after time zero. After it P0 stays high: if the
last command bit is a 1, P0 is already high from the middle of that bit; if
it is a 0, P0 rises at the end of the frame.

The trailer bit changes each time a key is pressed anew; while a key is
held, the remote repeats the same frame, trailer bit included. The
firmware reports it as it comes and does not interpret it. RC-6 mode 0 has
no parity and no checksum, so there is nothing to check: every frame the
test sends is a well-formed mode 0 frame.

### What the module does to the timing

The test presents the signal a real receiver module gives, as its data
sheet allows (a burst of carrier of length t gives a low output pulse of
length t - 5 to t + 6 carrier periods):

- Every mark **starts** exactly on the remote's grid: a mark that begins k
  units into the frame makes P0 fall at time zero + k T, rounded to the
  nearest cycle. (The module's delay is the same for every mark and is
  left out.)
- Every mark **ends** anywhere from 138 cycles early to 166 cycles late
  (from 5 to 6 periods of 36 kHz), independently for each mark: P0 rises at
  time zero + j T + e, rounded, for a mark that ends j units into the
  frame, with e from -138 to +166.

So, with T from 440.0 to 448.9 cycles, what P0 shows inside a frame is
(one cycle wider each way for the rounding):

| Stretch | Units | Length on P0, cycles |
|---|---|---|
| mark | 1 | 301 to 616 |
| mark | 2 | 741 to 1065 |
| mark | 3 | 1181 to 1514 |
| mark (leader) | 6 | 2501 to 2860 |
| space | 1 | 273 to 588 |
| space | 2 | 713 to 1037 |
| space | 3 | 1153 to 1486 |

The edge in the middle of a bit is a mark's start (a 0) or a mark's end (a
1), so it may be off its grid place by -138 to +166 cycles for a 1 and is
exact for a 0.

### The run

The test is scripted: it writes the whole signal in advance and plays it in
with `-stimulus`. It cannot react to anything the chip does.

- At cycle 0, P0 is high, and stays high until the first frame's time
  zero, which comes between cycle 2000 and cycle 20000.
- A run is 1 to 6 frames, all with the same T. Each has any trailer bit,
  any address and any command; some runs hold a key down, repeating one
  frame several times.
- Between frames P0 is high. The next frame's time zero comes at least 20
  units after the previous frame's end (8.8 ms or more) and at most 125 ms
  after it. RC-6 itself only asks for 6 units of silence after a frame;
  this test keeps 20 because the logic analyser's decoder that checks its
  signals (sigrok's `ir_rc6`) misreads frames that follow closer than that.
  A remote holding a key down repeats its frame every 106.7 ms, 188 units
  after the end of the one before.
- After the last frame P0 stays high to the end of the run.

### What the chip sends to the host

The host reads 16-bit words from thread 0's RX FIFO. The words are fixed by
this sheet. For each frame, in the order the frames come, two words:

1. The trailer bit: bit 0 is the trailer (toggle) bit, bits 15..1 are 0.
2. The address and the command: bits 15..8 are the address, bits 7..0 the
   command.

No other words, and none from thread 1. A frame repeated three times gives
its two words three times.

Timing, with time zero and T those of the word's own frame:

- Word 1 is pushed no earlier than the start of the trailer bit, time
  zero + 16 T, and word 2 no earlier than the start of the last command
  bit, time zero + 50 T (each rounded to the nearest cycle): the earliest
  moment from which the bit that completes the word can be read.
- Both are pushed no later than 2000 cycles after the frame's end, time
  zero + 52 T.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

Here the host sends nothing at all, and does nothing with the words but
record them: finding the leader, following the unit, telling the double
width trailer bit from the others, decoding the Manchester bits, and
knowing when a frame is over are the firmware's.

### An example

The frame with trailer bit 0, address 0x2A and command 0x5C, at the nominal
unit (T = 444.444) and with no distortion from the module. Its marks, in
units and in cycles after time zero (each rounded to the nearest cycle):

| Mark from unit | to unit | P0 falls at | P0 rises at | Why |
|---|---|---|---|---|
| 0 | 6 | 0 | 2667 | leader |
| 8 | 9 | 3556 | 4000 | start bit 1: mark, space |
| 11 | 12 | 4889 | 5333 | mb2 = 0: space, mark |
| 13 | 14 | 5778 | 6222 | mb1 = 0 |
| 15 | 16 | 6667 | 7111 | mb0 = 0 |
| 18 | 20 | 8000 | 8889 | trailer 0: space 2 units, mark 2 units |
| 21 | 22 | 9333 | 9778 | address bit 7 = 0 |
| 23 | 25 | 10222 | 11111 | bits 6 = 0 and 5 = 1: one mark of 2 units |
| 27 | 29 | 12000 | 12889 | bits 4 = 0 and 3 = 1 |
| 31 | 33 | 13778 | 14667 | bits 2 = 0 and 1 = 1 |
| 35 | 36 | 15556 | 16000 | bit 0 = 0 |
| 37 | 39 | 16444 | 17333 | command bits 7 = 0 and 6 = 1 |
| 41 | 43 | 18222 | 19111 | bits 5 = 0 and 4 = 1 |
| 44 | 45 | 19556 | 20000 | bit 3 = 1 |
| 46 | 47 | 20444 | 20889 | bit 2 = 1 |
| 49 | 50 | 21778 | 22222 | bit 1 = 0 |
| 51 | 52 | 22667 | 23111 | bit 0 = 0: P0 rises at the frame's end |

The firmware pushes 0x0000 (the trailer bit), no earlier than cycle 7111
after time zero, and 0x2A5C, no earlier than cycle 22222; both no later
than cycle 25111 after time zero.

### How the test runs it

The test writes the signal to a file of `CYCLE HEX` lines (bit 0 of HEX is
P0; bits 1 to 7 are always 1, so the lines read `ff` or `fe`) and runs
`./pe_sim run rc6.s -stimulus FILE -cycles N` followed by the arguments in
`run_args.txt`, from reset, once for each run. N is the last frame's end
plus 10000 cycles. For a run that is only the example frame, with time zero
at cycle 5000, the file begins

    0 ff
    5000 fe
    7667 ff
    8556 fe
    9000 ff

and N is 38111. A run is at most about 0.8 s, 800,000 cycles. To build your
own test signals, write such a file yourself.

## What to hand in (all in this directory)

1. `rc6.s`: the program for thread 0.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`. It
   may hold `-config`, `-mode` (only `=in`), `-sampler`, `-bypass`,
   `-config1` and `-thread1 rc6_t1.s`, and no other flag. Not `-tx`,
   `-tx1`, `-cycles`, `-inputs` or `-stimulus`: the test gives those it
   needs (here only `-stimulus` and `-cycles`, as the host sends no words).
   The line may be empty if you need no flag.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.
4. Only if you use thread 1: `rc6_t1.s`, its program.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that plays in signals you have not seen, checks
that a logic analyser's RC-6 decoder reads those signals as the same
frames, and compares every word the chip pushes, and when, with what the
signal carries.
