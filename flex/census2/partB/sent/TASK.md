# Task: SAE J2716 SENT transmitter firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of SAE J2716 SENT and
  of similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that makes the chip the transmitting side of a SAE
J2716 SENT link (Single Edge Nibble Transmission): what a sensor in a car
(a throttle position sensor, a pressure sensor) does to send its readings
to an engine controller over one wire. The chip only transmits: nothing is
received. The chip's core clock is 10 MHz: one cycle is 100 ns, and the
thread may run every cycle.

The receiver is a logic analyser's SENT decoder together with a test that
checks the timing below. Everything you need to know is here.

### The line

- One pin, P0, push-pull (`-mode 0=pp`; the test refuses a hand-in
  without it). P1 to P7 are unused.
- The line idles high. A push-pull pin is high from the start of the run,
  which is the idle level, so the line is already right before the first
  frame.
- The unit of time is the tick. Here the tick is the specification's
  nominal 3 us: exactly 30 cycles.

### Pulses

Everything SENT sends is a pulse, measured from one falling edge to the
next falling edge. Every pulse begins with a falling edge, stays low for 5
ticks (150 cycles), rises, and stays high until the falling edge that
begins the next pulse. (SAE J2716 asks for a low time of at least 4 ticks
and names 5 as the usual one; this sheet fixes 5, so that every rising
edge, like every falling one, has one place the test can check.) A pulse
of n ticks is
therefore low for 150 cycles and high for 30n - 150 cycles. The information
is in the length of the pulse alone.

### The frame

A frame is 10 pulses, sent back to back with no gap between them:

1. The calibration (synchronisation) pulse: 56 ticks.
2. The status and communication nibble: 12 + S ticks, where S (0 to 15) is
   the status nibble.
3. to 8. Six data nibbles D1, D2, D3, D4, D5, D6, in that order, each
   12 + D ticks (so 12 to 27 ticks).
9. The CRC nibble: 12 + C ticks, where C is the CRC below.
10. The pause pulse: P ticks, any whole number of ticks from 110 to 768,
    which you choose. It may be the same for every frame or not.

The next frame's calibration pulse begins at the falling edge that ends the
pause pulse. So, while frames keep coming, the line never rests: every
falling edge ends one pulse and begins the next.

SAE J2716 allows a pause pulse of 12 to 768 ticks, or none. This sheet
requires one, of at least 110 ticks, because the receiver used here finds
the end of a frame only at a pulse longer than 100 ticks; 110 leaves a
margin.

### The CRC

The CRC nibble is SAE J2716's recommended 4-bit CRC (the one of its 2010
revision, not the older "legacy" one): the polynomial x^4 + x^3 + x^2 + 1,
the seed 0101, over the six data nibbles D1 to D6 (not the status nibble),
each most significant bit first, followed by one nibble of 0000. Written as
a division: C is the remainder when the bit string

    0101, D1, D2, D3, D4, D5, D6, 0000   (32 bits, each nibble MSB first)

is divided, modulo 2, by 11101. Check values: data 0, 0, 0, 0, 0, 0 gives
C = 5; data 5, 3, 14, 5, 3, 14 gives C = 15; the example below gives C = 8.

### Timing limits

- Every falling and rising edge of a frame must be within +-2 cycles of
  its ideal place, counted from that frame's first falling edge (the start
  of its calibration pulse): the k-th pulse of the frame falls 30 x (the
  ticks of the pulses before it) cycles after that edge, and rises 150
  cycles after its own ideal fall. The limit is on the place, not on the
  spacing, so an error must not add up along a frame.
- The pause pulse: the distance from a frame's first falling edge to the
  next frame's first falling edge must be within +-2 cycles of a whole
  number of ticks (30 cycles each), and the pause pulse it gives must be
  from 110 to 768 ticks.
- SAE J2716 lets a sensor's tick be off from nominal by up to 20 percent,
  since a sensor's clock is not exact, and the receiver measures it from
  the calibration pulse. The chip's clock is exact, so this sheet holds the
  tick to exactly 30 cycles: the test measures the firmware's timing, not a
  receiver's tolerance.

### The start and the end of a run

- P0 stays high, with no transition, from the start of the run until the
  first frame's first falling edge, which must come no later than cycle
  20000 of the run.
- When the words have run out, the last frame's pause pulse falls and
  rises like any other and then the line stays high until the end of the
  run: no falling edge comes after it, because no frame follows. Any other
  transition is a fault.

### An example

The frame with status 0x6 and data nibbles 0x1, 0x2, 0x3, 0xA, 0xB, 0xC has
CRC 0x8. Its pulses, with the cycle of each falling edge counted from the
frame's first falling edge (each rising edge is 150 cycles after its fall):

| Pulse | Value | Ticks | Falls at cycle |
|---|---|---|---|
| calibration | | 56 | 0 |
| status | 0x6 | 18 | 1680 |
| D1 | 0x1 | 13 | 2220 |
| D2 | 0x2 | 14 | 2610 |
| D3 | 0x3 | 15 | 3030 |
| D4 | 0xA | 22 | 3480 |
| D5 | 0xB | 23 | 4140 |
| D6 | 0xC | 24 | 4830 |
| CRC | 0x8 | 20 | 5550 |
| pause | | P | 6150 |

The next frame, if there is one, begins at cycle 6150 + 30P.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX
FIFO (4 deep). What the words mean is fixed by this sheet. Each frame is
two words, in this order:

- Word A: bits 15..12 the status nibble S, bits 11..8 D1, bits 7..4 D2,
  bits 3..0 D3.
- Word B: bits 15..12 zero, bits 11..8 D4, bits 7..4 D5, bits 3..0 D6.

Frames follow one another with nothing between them. So the frame of the
example is the two words 0x6123, 0x0ABC, and the two frames (status 0x6,
data 1, 2, 3, A, B, C) then (status 0x9, data 4, 0, D, 2, 7, F) are the
four words 0x6123, 0x0ABC, 0x940D, 0x027F.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The calibration pulse, the 12-tick offset of every nibble, the CRC, the
pause pulse and every edge are the firmware's: nothing in a word says where
the line changes.

### What is left out

SENT has options this sheet does not use, and a run never asks for them:
frames with fewer than six data nibbles (the receiver here is set for six,
the common format of two 12-bit values), the legacy CRC, Short PWM Code
(SPC) triggering, and the serial message channel that real sensors build
across many frames in two bits of the status nibble (here the status
nibble is just four bits from the host, sent as given).

### A run

A run is 1 to 8 frames, each with any status nibble and any data nibbles.
The test writes the run's words to a file, one per line, and runs
`./pe_sim run sent.s -tx FILE -cycles N` followed by the arguments in
`run_args.txt`, from reset, once for each run. N is 30000 plus 32000 for
each frame. In the simulator, the TX FIFO is refilled as soon as it has
room, so you do not need to worry about the host being slow.

## What to hand in (all in this directory)

1. `sent.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx` or `-cycles`: the test gives those.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the pin waveform the way the
receiver above would, and measures where every edge falls, on frames you
have not seen.
