# Task: PS/2 host receiver firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of PS/2 and of similar
  programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that makes the chip the host end of a PS/2 keyboard port, and
receives the bytes (scan codes) the keyboard sends. The chip's core clock
is 10 MHz: one cycle is 100 ns, 1 us is 10 cycles, and the thread may run
every cycle. The chip only listens: the keyboard drives both lines, the
chip drives neither, and the host sends the chip nothing.

The receiver of record is a logic analyser's PS/2 decoder (sigrok's `ps2`)
reading the same two lines. Everything you need to know is here.

### The lines and the pins

- P0 is the PS/2 CLOCK line, P1 is the PS/2 DATA line. Both are inputs:
  `run_args.txt` must not make P0 or P1 push-pull or open-drain (they are
  inputs by default). P2 to P7 are not connected and read 0.
- Both lines are open-collector with pull-ups, so they idle high. Only the
  keyboard pulls them low here. The host never inhibits the keyboard
  (never holds CLOCK low) and never sends it a command.

### A frame

The keyboard sends one byte per frame. A frame is 11 bits, each read by
the host while CLOCK is low, that is at a falling edge of CLOCK:

1. a start bit, always 0;
2. the 8 data bits, least significant bit first;
3. a parity bit, chosen by the keyboard so that the 8 data bits and the
   parity bit together hold an odd number of ones (odd parity);
4. a stop bit, always 1.

So a frame has exactly 11 falling edges of CLOCK, one per bit, and the
keyboard generates every clock pulse. The byte 0x5A is sent as the bits
0 (start), 0 1 0 1 1 0 1 0 (0x5A, bit 0 first), 1 (parity: 0x5A has four
ones, and the parity bit makes five), 1 (stop).

### Timing, as the PS/2 specification gives it (all of it is used)

Times are in us; one us is 10 cycles.

- CLOCK runs at 10 to 16.7 kHz while a frame is sent. Every low phase of
  CLOCK lasts 30 to 50 us (300 to 500 cycles), and every high phase between
  two falling edges of one frame lasts 30 to 50 us. Each phase is
  independently anywhere in that range: the clock need not be steady from
  bit to bit, and may be asymmetric (30 low, 50 high, or the other way).
- DATA changes only while CLOCK is high: at least 5 us after CLOCK rises,
  and 5 to 25 us before CLOCK next falls. It is therefore stable from 5 us
  before each falling edge of CLOCK to 5 us after the following rising
  edge. A bit equal to the one before it has no DATA change.
- The start of a frame: with both lines high, DATA falls (the start bit),
  and CLOCK makes its first falling edge 5 to 25 us later.
- The end of a frame: CLOCK rises after the eleventh low phase, and both
  lines are then high (the stop bit leaves DATA high).
- Between frames: both lines stay high for at least 50 us, from the last
  rising edge of CLOCK of one frame to the falling edge of DATA that
  starts the next. There is no upper limit in the specification; in this
  test the idle time between frames is 50 us to 20 ms, so that runs stay
  short. Do not rely on that upper limit.

### What the test plays in

The keyboard is scripted: the test writes both lines' levels in advance
and plays them in with `-stimulus`. It cannot react to anything the chip
does. A run:

- From cycle 0 both lines are high. The first frame's falling edge of DATA
  comes 100 us to 2 ms (1000 to 20000 cycles) into the run.
- Then 1 to 24 frames follow, each a byte of any value (real scan code
  sequences such as 0x5A, 0xF0 0x5A or 0xE0 0x75 in some runs, arbitrary
  bytes in others), with all the timing above varied inside its limits,
  including runs at the fastest and the slowest clock, the earliest and
  the latest DATA changes, and the shortest idle time between frames.
- Some frames carry a wrong parity bit (the 8 data bits and the parity bit
  hold an even number of ones). Nothing else is ever wrong: the start bit
  is always 0, the stop bit is always 1, every frame has its 11 clock
  pulses, and there are no glitches.
- After the last frame both lines stay high until the end of the run.

A real host answers a parity error by sending the keyboard a Resend
command (0xFE). That is host-to-device transmission, which this task
leaves out (the chip only receives), and a scripted keyboard could not
answer it anyway. So the chip only reports the error to the host, as
below, and the run goes on.

### What the chip sends to the host

The host reads 16-bit words from thread 0's RX FIFO, as soon as each
arrives. The words are fixed by this sheet:

- One word per frame, in the order the frames come, and no other word.
- Bits 7..0 of the word are the frame's 8 data bits as received (bit 0 is
  the first data bit on the line), whether the parity is right or wrong.
- Bit 8 is 0 if the parity is right (an odd number of ones in the 8 data
  bits and the parity bit) and 1 if it is wrong.
- All other bits (15..9) are 0.

So the Enter key pressed and released, 0x5A then 0xF0 0x5A, gives the
three words 0x005A, 0x00F0, 0x005A. If the frame of 0xF0 arrived with its
parity bit inverted, the words would be 0x005A, 0x01F0, 0x005A.

Timing: each word must be pushed no earlier than its frame's tenth falling
edge of CLOCK (the parity bit) and no later than 100 us (1000 cycles) after
its frame's eleventh falling edge of CLOCK (the stop bit). A word pushed
later, or a word for the wrong frame, fails. The PS/2 specification sets no
such limit; this one is the test's, so that each word belongs to its frame
and the host hears of each byte before the next frame can end. Thread 1, if
you use it, must push no words.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

Here the host sends nothing at all, and does nothing with the words but
record them: finding each frame, taking its bits on the keyboard's clock,
putting the byte together and checking the parity are the firmware's.

### How the test runs it

The test writes the two lines to a file of `CYCLE HEX` lines (bit 0 of HEX
is P0, CLOCK; bit 1 is P1, DATA; bits 2 to 7 are 0) and runs, in the
hand-in folder, `./pe_sim run ps2.s -stimulus FILE -cycles N` followed by
the arguments in `run_args.txt`, from reset, once for each run. N is the
cycle of the last frame's last rising edge of CLOCK plus 2 ms (20000
cycles). A run is at most about half a second, 5 million cycles. To build
your own test signals, write such a file yourself.

## What to hand in (all in this directory)

1. `ps2.s`: the program for thread 0.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`. It
   may hold any of `-config`, `-mode`, `-sampler`, `-bypass`, `-config1`,
   and `-thread1 ps2_t1.s`, each with its value, and no other flag. Each
   `-mode` value is written `P=pp`, `P=od` or `P=in`, P one digit 0 to 7. Not
   `-stimulus`, `-cycles`, `-inputs`, `-tx` or `-tx1`: the test gives the
   run's inputs and length itself (and no TX words). The line may be empty
   if you need no flag.
3. `ps2_t1.s`, only if you use thread 1: its program, named in
   `run_args.txt` as `-thread1 ps2_t1.s`.
4. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that plays in keyboard signals you have not
seen, checks that a logic analyser's PS/2 decoder reads those signals as
the same bytes and parity results, and compares every word the chip
pushes, and when, with what the signal carries.
