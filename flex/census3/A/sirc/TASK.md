# Task: Sony SIRC infrared transmitter firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of Sony SIRC and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that drives the infrared LED of a remote control with Sony's SIRC
code (also called SIRCS), carrier included, on pin P0 (push-pull, required:
`-mode 0=pp`). The chip's core clock is 10 MHz: one cycle is 100 ns, and a
thread may run every cycle. P0 high lights the LED, P0 low turns it off.
The chip only transmits: nothing is received. Thread 0 runs your program;
you may also run a second program on thread 1 (see "What to hand in").

The receiver is an infrared receiver module (the kind in a TV, tuned to
40 kHz) whose output two logic-analyser decoders read: sigrok's SIRC
decoder and IRMP, a library that recognises many remote-control codes.
The test models the module: its output is active from a rise of P0 until
2 carrier periods (500 cycles) after the last rise that follows within
that time. A level held high without a carrier is not light the module
sees. Everything you need to know about the receivers is here.

### The carrier and the unit

- The carrier is 40 kHz: one period is 25 us, 250 cycles. In each period
  the LED is on (P0 high) for 63 to 125 cycles (a duty cycle of 25 % to
  50 %; one third is usual), starting at the start of the period, and off
  for the rest of it.
- SIRC counts time in units of 600 us: 24 carrier periods, 6000 cycles.
- A burst of n units is 24n carrier periods in a row, the first rising at
  the start of the burst and each one 250 cycles after the one before.
  Between bursts the LED is off: P0 low, no carrier.

### The frame

A frame carries 12, 15 or 20 bits:

| Frame | Bits, in the order sent |
|---|---|
| 12-bit | 7 command bits, then 5 address bits |
| 15-bit | 7 command bits, then 8 address bits |
| 20-bit | 7 command bits, then 5 address bits, then 8 extended bits |

Every field is sent least significant bit first. A frame is:

1. A start burst of 4 units (2.4 ms, 96 carrier periods).
2. For each bit, in order: 1 unit with the LED off, then a burst of 2 units
   (1.2 ms) for a 1, or 1 unit (0.6 ms) for a 0.

The frame ends with the last bit's burst; after it the LED stays off. So a
frame with n bits of which m are 1 lasts 4 + 2n + m units: 28 to 64 units
(16.8 ms to 38.4 ms).

### Frames in a row, and timing

- Frames start 45 ms apart, measured from start to start: 75 units,
  450,000 cycles. That is SIRC's frame period. Each frame the host gives is
  sent once, in order, each starting 45 ms after the one before. (A remote
  repeats a frame every 45 ms while a key is held, three times at the
  least; here the host does that by sending the frame again.)
- The start of the run. A push-pull pin is high when the run begins, which
  here would light the LED. P0 must be driven low no later than cycle 100
  of the run, and then stay low until the first frame. The first frame's
  first rise must come no earlier than cycle 1,000 and no later than cycle
  50,000 of the run.
- After the last frame the LED stays off; nothing may move P0. Any stray
  change of P0, between frames or after the last one, is a fault.
- Timing: every rise of P0 must be within +-2 cycles (+-200 ns) of its
  ideal place, counted from the first rise of the run. Frame k of the run
  (the first is frame 0) starts 450,000 k cycles after that rise; inside a
  frame, carrier period p of a burst (the burst's first period is p = 0)
  that starts u units after the frame's start rises at 6000 u + 250 p
  cycles after the frame's start. The limit is on the place, not on the
  spacing, so an error must not add up, inside a frame or from one frame
  to the next. Each fall is limited by the 63 to 125 cycles above,
  counted from its own rise.

These limits are stricter than a real receiver needs, which accepts a
carrier and units a few per cent off. The chip's clock is exact, so this
test measures where every rise falls, as it does for every transmitter in
this series; the 45 ms period is fixed so that the test knows where every
frame belongs and how long to run.

### An example

The 12-bit frame with command 0x13 and address 0x04 is the bits
1, 1, 0, 0, 1, 0, 0 (0x13, least significant first) then 0, 0, 1, 0, 0
(0x04). Its bursts, in cycles after the frame's first rise:

| Burst | Bit | Units | Carrier periods | First rise at | Last rise at |
|---|---|---|---|---|---|
| start | | 4 | 96 | 0 | 23,750 |
| command bit 0 | 1 | 2 | 48 | 30,000 | 41,750 |
| command bit 1 | 1 | 2 | 48 | 48,000 | 59,750 |
| command bit 2 | 0 | 1 | 24 | 66,000 | 71,750 |
| command bit 3 | 0 | 1 | 24 | 78,000 | 83,750 |
| command bit 4 | 1 | 2 | 48 | 90,000 | 101,750 |
| command bit 5 | 0 | 1 | 24 | 108,000 | 113,750 |
| command bit 6 | 0 | 1 | 24 | 120,000 | 125,750 |
| address bit 0 | 0 | 1 | 24 | 132,000 | 137,750 |
| address bit 1 | 0 | 1 | 24 | 144,000 | 149,750 |
| address bit 2 | 1 | 2 | 48 | 156,000 | 167,750 |
| address bit 3 | 0 | 1 | 24 | 174,000 | 179,750 |
| address bit 4 | 0 | 1 | 24 | 186,000 | 191,750 |

Inside each burst the rises are 250 cycles apart. The frame takes 32
units and ends at cycle 192,000 after its first rise (the last carrier
period's end); the next frame, if there is one, starts at cycle 450,000.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and can read 16-bit words back from the RX FIFO. What the words
mean is fixed by this sheet. For each frame, in order:

1. The number of bits in the frame: 12, 15 or 20.
2. The command, in bits 6..0.
3. The address, in bits 4..0 (12-bit and 20-bit frames) or bits 7..0
   (15-bit frames).
4. For a 20-bit frame only: the extended byte, in bits 7..0.

All other bits of every word are 0. The words of one frame follow those
of the frame before with nothing between them. The firmware sends nothing
back: it pushes no words to the RX FIFO.

So the 12-bit frame with command 0x13 and address 0x04, the 15-bit frame
with command 0x2A and address 0x97, and the 20-bit frame with command
0x39, address 0x1A and extended byte 0xE2 arrive as the ten words 0x000C,
0x0013, 0x0004, 0x000F, 0x002A, 0x0097, 0x0014, 0x0039, 0x001A, 0x00E2.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The carrier, the start burst, the units off and on for every bit, the
order of the bits, the end of each frame and the 45 ms between frames are
the firmware's: nothing in a word says where P0 changes.

### How the test runs it

A run is 1 to 6 frames, each of any of the three formats with any
command, address and extended byte; a frame may be the same as the one
before it, as when a key is held. The test writes the run's words to a
file, one per line, and runs
`./pe_sim run sirc.s -tx FILE -cycles N -inputs 0xff` followed by the
arguments in `run_args.txt`, from reset, once for each run. N is 50,000
plus 450,000 for each frame. In the simulator, the TX FIFO is refilled as
soon as it has room, so you do not need to worry about the host being
slow. When the words have run out, the chip must leave P0 low. The host's
words all go to thread 0's TX FIFO; thread 1, if you use it, gets none.
P1 to P7 are not connected: the test ignores them, and where they are
inputs they read 1.

## What to hand in (all in this directory)

1. `sirc.s`: the program for thread 0.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`. It
   may hold `-config`, `-mode`, `-sampler`, `-bypass`, `-config1` and
   `-thread1 sirc_t1.s`, each with its value, and no other flag; it must
   hold `-mode 0=pp`. Not `-tx`, `-tx1`, `-cycles`, `-inputs` or
   `-stimulus`: the test gives those.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.
4. Only if you use thread 1: `sirc_t1.s`, its program, named in
   `run_args.txt` as `-thread1 sirc_t1.s`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that demodulates P0 as the receiver module
would, decodes it the way the two decoders above would, and measures where
every rise of P0 falls, on frames you have not seen.
