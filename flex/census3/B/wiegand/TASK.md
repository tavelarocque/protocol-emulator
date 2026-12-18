# Task: Wiegand receiver firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of Wiegand and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that makes the chip the receiving side of a Wiegand interface: it
reads the frames an access-control card reader sends when a card is
presented, checks their parity bits and hands the host the card data. The
chip's core clock is 1 MHz: one cycle is 1000 ns = 1 us, and a thread may
run every cycle. The firmware runs on thread 0; it may also use thread 1.
The chip only receives: it never needs to drive a pin, and the host sends
it nothing.

The receiver of record is a logic analyser's Wiegand decoder (sigrok's
`wiegand`): the test checks that it reads every signal the test plays in
as the frames the test means. Everything you need to know is here.

### The lines

| Pin | Signal | Mode |
|---|---|---|
| P0 | DATA0 (D0), from the reader | input, required (the default) |
| P1 | DATA1 (D1), from the reader | input, required (the default) |
| P2 to P7 | not connected | anything; the test ignores them. As inputs they read 0 |

Both lines idle high (the reader's open-collector outputs, pulled up). The
reader sends one bit as one pulse: it pulls one line low for a short time
and lets it go.

- A 0 is a low pulse on DATA0 (P0). A 1 is a low pulse on DATA1 (P1).
- The two lines are never low at the same time.
- **Pulse width**: from the line falling to it rising again, 20 to 100 us
  (20 to 100 cycles).
- **Pulse interval**: from the start (the fall) of one pulse to the start
  of the next pulse of the same frame, on either line, 200 us to 20 ms
  (200 to 20000 cycles).

These are the limits of the Wiegand interface standard (SIA AC-01): readers
commonly send pulses of about 50 us, 1 or 2 ms apart, but any width and any
interval within the limits may come, and they need not be the same from one
bit to the next. A reader sends no clock and no start or stop mark: a frame
is a burst of pulses, and the silence after it ends it.

### The frames

A frame is 26 or 34 bits, sent first bit first. Two formats, the two most
widely used:

| Format | Bit 1 | Data | Last bit |
|---|---|---|---|
| 26 bits | even parity over bits 1 to 13 | bits 2 to 25: 24 data bits (commonly an 8-bit facility code, then a 16-bit card number) | bit 26: odd parity over bits 14 to 26 |
| 34 bits | even parity over bits 1 to 17 | bits 2 to 33: 32 data bits (commonly a 16-bit facility code, then a 16-bit card number) | bit 34: odd parity over bits 18 to 34 |

So the leading parity bit covers the first half of the data bits and the
trailing one the second half (12 and 12 data bits, or 16 and 16). "Even
parity over bits 1 to 13" means the reader sets bit 1 so that bits 1 to 13
hold an even number of 1s; "odd parity over bits 14 to 26" means it sets bit
26 so that bits 14 to 26 hold an odd number of 1s. In the data, the first
bit sent is the most significant.

**The end of a frame.** No frame is longer than 34 bits. A frame is over
when 20 ms have gone by since its last pulse began without another pulse
beginning (no interval inside a frame is longer than 20 ms). Between frames
the lines stay high: the next frame's first pulse begins 50 to 150 ms
(50000 to 150000 cycles) after the start of the previous frame's last
pulse.

An example: facility code 0x41 and card number 0x3039 make the 24 data bits
0x413039. The first 12 data bits, 0100 0001 0011, hold four 1s, so bit 1 is
0. The last 12, 0000 0011 1001, hold four 1s, so bit 26 is 1. The frame is
the 26 bits 0 010000010011000000111001 1: pulses on DATA0, DATA0, DATA1,
DATA0, and so on, the last one on DATA1.

A 34-bit example: the data 0x12345678. Its first 16 bits, 0x1234, hold five
1s, so bit 1 is 1; its last 16, 0x5678, hold eight 1s, so bit 34 is 1. The
frame is 1 00010010001101000101011001111000 1.

### What the chip sends to the host

The host reads 16-bit words from thread 0's RX FIFO, as soon as each
arrives. (Thread 1's RX FIFO is not read: anything thread 1 pushes is
ignored.) The words are fixed by this sheet. For every frame, three words,
in this order:

1. **The first 16 data bits**: frame bits 2 to 17, the first of them (bit 2)
   in bit 15 of the word and bit 17 in bit 0.
2. **The remaining data bits**, right-justified, the first of them most
   significant: for a 26-bit frame, frame bits 18 to 25 in bits 7..0 of the
   word, bits 15..8 being 0; for a 34-bit frame, frame bits 18 to 33 in
   bits 15..0.
3. **A status word**:
   - bit 0: 0 for a 26-bit frame, 1 for a 34-bit frame;
   - bit 1: 1 if the leading parity bit (bit 1) is wrong, 0 if it is right;
   - bit 2: 1 if the trailing parity bit (the last bit) is wrong, 0 if it
     is right;
   - bits 15..3: 0.

The parity bits themselves are not reported: only whether each is right.
Some frames in the test have one or both parity bits wrong, on purpose. For
those the chip still sends all three words, with the data bits exactly as
they came, and sets the status bit of each wrong parity bit. So the words
always carry the 24 or 32 data bits as a number, the first 16 bits in the
first word and the rest in the second: for a 26-bit frame the facility
code is the top byte of the first word, and the card number is the low byte
of the first word followed by the second word.

The examples above arrive as 0x4130, 0x0039, 0x0000 (the 26-bit frame) and
0x1234, 0x5678, 0x0001 (the 34-bit frame). If the 26-bit frame came with
its last bit 0 instead of 1, its trailing parity bit would be wrong, and the
words would be 0x4130, 0x0039, 0x0004.

Timing: every word of a frame must be pushed no earlier than the start of
that frame's first pulse and no later than 40 ms (40000 cycles) after the
start of that frame's last pulse. The words of one frame come before those
of the next, and no other word may be pushed at all.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

Here the host sends nothing at all, and does nothing with the words but
record them: telling a 0 from a 1, finding the end of each frame, telling
26 bits from 34, checking both parity bits and taking the data out of the
frame are the firmware's.

### What this test leaves out, and why

- Only frames of 26 and 34 bits are sent, never a frame of another length,
  a frame cut short, or pulses on both lines at once: this test is about
  those two formats, and a chip's answer to a broken length is not fixed by
  any standard.
- The gap between frames, 50 to 150 ms, is this sheet's: the standard fixes
  the pulses and their intervals but not the pause between two frames. It
  is long enough that the end of a frame can never be mistaken for a slow
  bit.
- The lines are clean: no contact bounce, noise or glitches.

### The signal the test plays in

The reader is scripted: the test writes the whole signal in advance and
plays it in with `-stimulus`. It cannot react to anything the chip does.

- At cycle 0 both lines are high. The first pulse of the run begins 2 to
  50 ms after cycle 0.
- A run is 1 to 6 frames, each of 26 or 34 bits in any mix, with any data.
  Within a frame, the widths and intervals may all be the same or each
  different, anywhere within the limits above; there are runs at each end
  of every limit (20 and 100 us pulses, 200 us and 20 ms intervals, 50 and
  150 ms between frames).
- After the last pulse the lines stay high until the end of the run.

### How the test runs it

The test writes the signal to a file of `CYCLE HEX` lines (bit 0 of HEX is
P0, DATA0; bit 1 is P1, DATA1; bits 2 to 7 are 0), and runs
`./pe_sim run wiegand.s -stimulus FILE -cycles N` followed by the arguments
in `run_args.txt`, from reset, once for each run, in this directory. N is
the cycle at which the last pulse begins, plus 60 ms (60000 cycles). A run
with only the 26-bit example, its pulses 50 us long and 2 ms apart, the
first one at 10 ms, is the file

    0 03
    10000 02
    10050 03
    12000 02
    12050 03
    14000 01
    14050 03

and so on, ending with `60000 01` and `60050 03` (the 26th pulse, on
DATA1), and N is 120000. A run is up to a few million cycles; the simulator
does several million cycles a second. To build your own test signals, write
such a file yourself.

## What to hand in (all in this directory)

1. `wiegand.s`: the program for thread 0.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: any
   of `-config`, `-mode`, `-sampler`, `-bypass`, `-config1` and
   `-thread1 wiegand_t1.s`, as your program needs, and no other flag. Not
   `-tx`, `-tx1`, `-cycles`, `-inputs` or `-stimulus`: the test gives
   those. P0 and P1 must stay inputs. The line may be empty if you need no
   flag.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.
4. Optionally `wiegand_t1.s`, a program for thread 1, if you use it.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that plays in signals you have not seen, checks
that a logic analyser's Wiegand decoder reads those signals as the frames
the test means, and compares every word the chip pushes, and when, with
what the frames carry.
