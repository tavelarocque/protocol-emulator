# Task: SBUS transmitter firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of SBUS, UARTs and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that makes the chip the SBUS output of a radio control receiver:
it sends SBUS frames, Futaba's serial bus from a receiver to a flight
controller or servo hub, on pin P0 (push-pull), on thread 0, with the
chip's core clock at 10 MHz (one cycle = 100 ns; the thread may run every
cycle). The chip only transmits: nothing is received. No other pin is used;
leave P1 to P7 as inputs (the default).

The receiver is a logic analyser's UART decoder (sigrok's `uart`, at
100000 baud, 8 data bits, even parity, 2 stop bits, its input inverted)
with sigrok's SBUS decoder (`sbus_futaba`) on top. Everything you need to
know about them is here.

### The line

SBUS is a UART line, inverted.

- 100000 bit/s. One bit lasts 10 us = 100 cycles.
- Every byte is 12 bits: a start bit (logical 0), the 8 data bits least
  significant bit first, an even parity bit, and two stop bits (logical 1).
  Even parity: the parity bit is chosen so that the 8 data bits and the
  parity bit hold an even number of 1s together (so it is 0 for 0x0F, which
  has four 1s, and 1 for 0x01).
- Inverted: on the wire, logical 1 is LOW and logical 0 is HIGH. So the idle
  line and the stop bits are low, a start bit is high, a data or parity bit
  1 is low and a 0 is high.

### The frame

A frame is 25 bytes, sent back to back (each byte's start bit begins
exactly where the previous byte's second stop bit ends), so 300 bits, 3 ms,
30000 cycles:

| Byte | Content |
|---|---|
| 0 | the header, 0x0F |
| 1 to 22 | the 16 proportional channels, 11 bits each, packed (below) |
| 23 | the flags: bit 0 digital channel 17, bit 1 digital channel 18, bit 2 frame lost, bit 3 failsafe, bits 7 to 4 zero |
| 24 | the footer, 0x00 |

The packing of bytes 1 to 22: the channels' 176 bits form one field, channel
1 first, each channel least significant bit first. Bit j of channel k (k
from 1 to 16, j from 0 to 10) is bit number n = 11(k - 1) + j of the field,
and bit n of the field is bit (n mod 8) of byte 1 + (n div 8). So byte 1 is
bits 7..0 of channel 1, byte 2 holds bits 10..8 of channel 1 in its bits
2..0 and bits 4..0 of channel 2 in its bits 7..3, and so on. Every channel
may take any value from 0 to 2047.

This is SBUS as a receiver sends it to a flight controller. SBUS2, which
adds telemetry slots after the frame and uses other footer values, is not
part of this task: the footer is always 0x00.

### Timing

- The line is low before a frame, so the frame's first start bit begins
  with a rise. That rise is the frame's time zero: bit k of the frame (k
  from 0 to 299, the start bit of byte 0 being bit 0, byte b occupying bits
  12b to 12b + 11) lasts from cycle 100k to cycle 100k + 100 after it. The
  frame ends at cycle 30000 after its time zero, and its last two bits are
  stop bits, so the line is low there and stays low until the next frame.
- Every transition of a frame must be within +-2 cycles of its ideal place,
  counted from that frame's first rise: a transition between bit k - 1 and
  bit k belongs 100k cycles after it. The limit is on the place, not on the
  spacing, so an error must not add up along a frame. This limit and the
  rule that the bytes are back to back are both stricter than a UART
  receiver needs, which accepts an edge a few percent of a bit off and a gap
  between bytes. SBUS receivers do send a frame's bytes back to back; the
  sheet fixes both so that every edge has one place the test can check.
- Frame rate. SBUS receivers send a frame every 14 ms, or every 7 ms in
  their high-speed mode. Here the time from one frame's first rise to the
  next frame's first rise must be at least 7 ms and at most 14 ms (70000 to
  140000 cycles); it need not be the same every time.
- The start of the run. A push-pull pin is high when the run begins, which
  on this inverted line is a start bit or a break. P0 must be driven low no
  later than cycle 100 of the run, and then stay low until the first frame.
  The first frame's first rise must come no earlier than cycle 5000 (so the
  flight controller sees an idle line first) and no later than cycle 70000
  of the run (so that the test knows how long to run).
- Nothing else moves the line: no transition outside the frames, between
  frames or after the last one. After the last frame the line stays low.

### An example

The channels 172, 992, 1811, 1000 (channels 1 to 4) and 1024 (channels 5
to 16), with digital channel 17 on, channel 18 off, frame lost off and
failsafe on, make the 25 bytes

    0F AC 00 DF C4 D1 07 40 00 02 10 80 00 04 20 00 01 08 40 00 02 10 80 09 00

The first three bytes on the wire, in cycles after the frame's first rise:

| Byte | Bits on the line (start, data bits 0 to 7, parity, stop, stop) | Transitions at |
|---|---|---|
| 0x0F | 0, 1 1 1 1 0 0 0 0, 0, 1 1 | 0 (rise), 100 (fall), 500 (rise), 1000 (fall) |
| 0xAC | 0, 0 0 1 1 0 1 0 1, 0, 1 1 | 1200 (rise), 1500 (fall), 1700 (rise), 1800 (fall), 1900 (rise), 2000 (fall), 2100 (rise), 2200 (fall) |
| 0x00 | 0, 0 0 0 0 0 0 0 0, 0, 1 1 | 2400 (rise), 3400 (fall) |

(the bits are logical; on the wire each 0 is high and each 1 is low). The
whole frame has 94 transitions.

## The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and can read 16-bit words back from the RX FIFO. What the words
mean is fixed by this sheet. Each frame is exactly 17 words, in this order:

- Words 1 to 16: proportional channels 1 to 16. Bits 10..0 of the word are
  the channel's value (0 to 2047); bits 15..11 are 0.
- Word 17: the flags. Bit 0 is digital channel 17, bit 1 digital channel
  18, bit 2 frame lost, bit 3 failsafe; bits 15..4 are 0.

Frame after frame, with nothing between frames. So the example frame above
arrives as the 17 words 0x00AC, 0x03E0, 0x0713, 0x03E8, then 0x0400 twelve
times, then 0x0009.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The header, the packing of the channels into bytes, the flags byte, the
footer, the start, parity and stop bits, the inversion and the time between
frames are the firmware's: nothing in a word says where the line changes.

A run is 1 to 5 frames, each with any values. The test writes the run's
words to a file, one per line, and runs
`./pe_sim run sbus.s -tx FILE -cycles N` followed by the arguments in
`run_args.txt`, from reset, once for each run. N is 70000 plus 140000 for
each frame. In the simulator, the TX FIFO is refilled as soon as it has
room, so you do not need to worry about the host being slow. When the words
have run out, the chip must leave the line low.

## What to hand in (all in this directory)

1. `sbus.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx` or `-cycles`: the test gives those. P0 must be made push-pull, and
   no other pin may be made an output.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the pin waveform the way the
receiver above would, and measures where every transition falls, on frames
you have not seen.
