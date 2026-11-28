# Task: XY2-100 controller firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of XY2-100 and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for the controller end of an XY2-100 link, the serial interface
that laser systems use to steer a pair of galvanometer scanners (one mirror
for X, one for Y). The chip sends position frames to both axes at once, on
one thread (thread 0), with the chip's core clock at 50 MHz (one cycle =
20 ns; the thread may run every cycle). The chip only transmits: nothing is
received, and the scanners' status lines are not connected.

The pins, all push-pull, one pin per line (a real cable carries each line
as an RS-422 pair; that is outside the chip):

| Pin | Line | Driven by |
|---|---|---|
| P0 | CLK, the bit clock, shared by both axes | the chip |
| P1 | SYNC, the frame marker, shared by both axes | the chip |
| P2 | X data, to the X scanner | the chip |
| P3 | Y data, to the Y scanner | the chip |

P4 to P7 are not used and stay inputs. The receiver is a logic analyser's
XY2-100 decoder (sigrok's `xy2-100`), run once reading X as its data line
and once reading Y. Everything you need to know about it is here.

### The bit clock

- CLK runs at 2 MHz: one bit lasts 25 cycles (500 ns).
- The scanner reads SYNC and its data line on the falling edge of CLK. The
  controller changes them once per bit, conventionally on the rising edge.
  Here that means, for SYNC, X and Y alike:
  - each changes at most once between two falling edges of CLK;
  - none changes within 5 cycles (100 ns) of a falling edge, before it or
    after it: a change at cycle c is allowed only if c is at least 5 cycles
    after the last falling edge before it and at least 5 cycles before the
    next one. (A change made in the same cycle as a rising edge, or a few
    cycles after it, meets this.)
- The rising edges of CLK are on a 25-cycle grid counted from the first:
  rising edge k must come within +-1 cycle (20 ns) of 25k cycles after
  rising edge 0. The limit is on the place, not on the spacing, so an error
  must not add up along the stream.
- CLK is high for 10 to 15 cycles (200 to 300 ns) and low for 10 to 15
  cycles in every bit, so its duty cycle stays between 40 and 60 percent.

Bit k of the stream is the time from rising edge k to rising edge k + 1;
its value on SYNC, X and Y is the level of each line at the falling edge
inside it.

### The frame

Every frame is 20 bits, sent on X and on Y at the same time, bit for bit,
with one CLK and one SYNC for both. This sheet uses the 16-bit position
frame of XY2-100, and only that:

| Bit of the frame | 0 | 1 | 2 | 3 to 18 | 19 |
|---|---|---|---|---|---|
| X and Y | 0 | 0 | 1 | the axis's 16-bit position, most significant bit first | parity |
| SYNC | 1 | 1 | 1 | 1 | 0 |

- Bits 0 to 2 are the control bits 0, 0, 1, which mark a 16-bit position
  frame.
- The parity bit is even parity: it is the exclusive-or of bits 0 to 18 of
  that axis's frame, so the 20 bits on each data line always hold an even
  number of ones. X's and Y's parity bits are separate; each follows its own
  axis's bits.
- SYNC is high for bits 0 to 18 and low for bit 19. Its fall marks the
  parity bit, and its rise the first bit of the next frame.
- Frames follow each other with no gap: bit 0 of the next frame is the bit
  after bit 19. A frame lasts 20 bits = 500 cycles = 10 us, so frames go out
  at 100 kHz, and CLK runs without a break from the first frame to the end
  of the run.

The example used below: X = 0x2A3C and Y = 0xC0DE. Their frames, bits 0 to
19 as control, position, parity:

- X: `0 0 1 0010101000111100 0` (the 19 bits hold eight ones, so parity 0)
- Y: `0 0 1 1100000011011110 1` (the 19 bits hold nine ones, so parity 1)
- SYNC: nineteen 1s, then 0.

If the first rising edge of CLK is at cycle 400, this frame's bit 3 (the
first position bit: 0 on X, 1 on Y) begins with the rising edge at cycle
475, X and Y must hold those levels at that bit's falling edge (between
cycles 485 and 490, plus or minus the rising edge's own cycle of slack), the
parity bit begins at cycle 875 with SYNC low, and the next frame begins at
cycle 900 with SYNC high again.

### Start and end of a run

- A push-pull pin is high when the run begins. CLK must be driven low no
  later than cycle 100 of the run, and stay low, with no edge, until the
  first frame's first rising edge, which must come at least 10 cycles after
  CLK went low and no later than cycle 1000. Before that first rising edge
  SYNC, X and Y may be at any level.
- One frame per pair the host sends, and no other frame. The stream runs
  without a break as long as the host keeps it fed, and in this test it
  always does until its last pair (see below).
- The end of the stream. The parity bit of the last frame, like every bit,
  ends at the next rising edge of CLK, so after the last pair's frame CLK
  rises once more, on the grid (25 cycles after the parity bit's rising
  edge, +-1), and then stays high, with no edge, until the run ends. SYNC,
  X and Y may each change once more, no later than 10 cycles after that
  closing rising edge (for example to the levels of bit 0 of a next frame),
  and then must not change either. A controller that stops with CLK low
  after the parity bit, or that sends anything after the last pair, fails.

### Narrowed, and stricter than the specification

- Only the 16-bit position frame. The 18-bit position frames of XY2-100-E,
  command frames, a third (Z) axis and the scanners' status lines are left
  out, so the host interface stays one position per axis per frame.
- XY2-100 gives a nominal 2 MHz clock, with data and SYNC changed on the
  rising edge and read on the falling edge; it does not give numbers for
  jitter, duty cycle, setup or hold. The +-1 cycle grid, the 10 to 15 cycle
  high and low times and the 5 cycle (100 ns) setup and hold above are this
  sheet's way of making that exact at a 50 MHz core clock, with one cycle of
  slack on each edge and room for line drivers on a real cable.
- Starting with CLK low and ending on one closing rising edge are this
  sheet's choices for a run that starts and ends, as said above. A real
  controller is fed without a break and never reaches the end.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and can read 16-bit words back from the RX FIFO. What the words
mean is fixed by this sheet:

- Two words per pair of positions, one pair per frame, in the order the
  frames are to be sent: first X's position, then Y's.
- Each word is the 16-bit position, bits 15..0, sent most significant bit
  first (bit 15 in bit 3 of the frame, bit 0 in bit 18). Positions are
  0 to 65535, 0x8000 the centre of the field (the decoder shows them as
  signed numbers, 0x8000 as -32768; that changes nothing on the wire).
- Nothing else is ever sent.

So the pairs (X 0x2A3C, Y 0xC0DE) and (X 0x8000, Y 0x7FFF) arrive as the
four words 0x2A3C, 0xC0DE, 0x8000, 0x7FFF.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The control bits, the parity bits, SYNC, the clock, the closing rising
edge and all timing are the firmware's: nothing in a word says where a
line changes.

A run is 1 to 64 pairs of any values. The test writes the run's words to a
file, one per line, and runs `./pe_sim run xy2_100.s -tx FILE -cycles N`
followed by the arguments in `run_args.txt`, from reset, once for each run.
N is 1550 plus 500 for each pair, so the run goes on for at least 500
cycles after the closing rising edge, wherever in the allowed window the
first frame starts. In the simulator, the TX FIFO is refilled as soon as it
has room, so you do not need to worry about the host being slow; the FIFO
runs dry only after the last pair, and when it does the chip must end the
stream as said above.

## What to hand in (all in this directory)

1. `xy2_100.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx` or `-cycles`: the test gives those. It must make P0 to P3
   push-pull (`-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp`) and leave P4
   to P7 as inputs.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes both axes the way the scanners
would, and measures where every edge falls, on positions you have not seen.
