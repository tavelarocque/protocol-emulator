# Task: Wiegand transmitter and receiver firmware for the protocol emulator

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

Firmware for thread 0 that makes the chip both ends of a Wiegand link, one
at a time: the card reader's end, which sends card numbers, and the access
panel's end, which receives them. The host microcontroller tells it which,
with the words below. The chip's core clock is 10 MHz: one cycle is 100 ns,
1 us is 10 cycles and 1 ms is 10,000 cycles, and the thread may run every
cycle. Cycle numbers in this sheet are the ones `pe_sim` prints.

What you send is read by a logic analyser's Wiegand decoder (sigrok's
`wiegand`) together with a test that measures every edge; what you receive
comes from a scripted reader. Everything you need to know is here.

### The line

Wiegand is the wiring between a card reader and an access-control panel:
two signal lines, D0 and D1. Both idle high (the panel pulls them up). The
reader sends one bit as one low pulse: a 0 is a pulse on D0, a 1 is a pulse
on D1, and the other line stays high. The two lines are never low at the
same time. Bits go one after another with both lines high between them; a
frame ends when the pulses stop. The common specification of the interface
(SIA AC-01 and the readers built to it) allows pulses 20 to 100 us long,
falling 200 us to 20 ms apart. This sheet narrows that below, and says why.

### Pins

| Pin | Signal | Mode | Driven by |
|---|---|---|---|
| P0 | D0, the chip's own reader output | push-pull or open-drain, your choice (`-mode 0=pp` or `-mode 0=od`) | chip |
| P1 | D1, the chip's own reader output | push-pull or open-drain, your choice | chip |
| P2 | D0 from the scripted reader | input (the default) | reader |
| P3 | D1 from the scripted reader | input (the default) | reader |
| P4 to P7 | unused | any | nobody |

P0 and P1 must be made push-pull or open-drain; P2 and P3 must stay inputs.
On an open-drain pin a 1 releases the line to the panel's pull-up, so both
modes give a high line for a 1 and a low one for a 0, and the test treats
them the same. Sending happens only on P0 and P1, receiving only on P2 and
P3.

### Frames

Two frame formats, the two most used, and no other:

- **26 bits** (HID's H10301, the standard 26-bit format): a leading parity
  bit, an 8-bit facility code, a 16-bit card number, a trailing parity bit.
- **34 bits** (HID's H10306): a leading parity bit, a 16-bit facility code,
  a 16-bit card number, a trailing parity bit.

The facility code and the card number go most significant bit first, the
facility code before the card number. The data bits (24 or 32 of them)
split into two halves, 12 and 12 or 16 and 16:

- the leading parity bit is even parity over the first half: it makes the
  number of ones in itself and the first half even;
- the trailing parity bit is odd parity over the second half: it makes the
  number of ones in the second half and itself odd.

An example. Facility code 0x7A (122) and card number 0x3039 (12345) as a
26-bit frame. The data bits are `01111010` (0x7A) then `0011000000111001`
(0x3039). The first half, `011110100011`, has seven ones, so the leading
parity bit is 1; the second half, `000000111001`, has four, so the trailing
parity bit is 1. The frame, in the order sent, is

    1  01111010  0011000000111001  1

that is `10111101000110000001110011`: 26 pulses, the first on D1, the
second on D0, the third on D1, and so on.

As a 34-bit frame, facility code 0x1234 and card number 0xABCD are
`1  0001001000110100  1010101111001101  1`: the first half (0x1234) has
five ones, so the leading bit is 1; the second (0xABCD) has ten, so the
trailing bit is 1.

### Sending

When the host asks for a frame, the chip sends it on P0 and P1 on this
schedule. It is stricter than the specification, which allows a wide range
of pulse lengths and spacings: the sheet fixes one so that the test can
measure the firmware's timing exactly and the scripted reader below can be
placed after the chip's last frame.

- Every pulse is low for 80 us (800 cycles).
- The pulses of a frame fall 2 ms (20,000 cycles) apart. If a frame's
  first pulse falls at cycle S, its pulse k (k = 0 is the leading parity
  bit) falls at S + 20000k and rises at S + 20000k + 800.
- The run's first frame starts at S = 20000.
- Each later frame starts 30 ms after the fall of the last pulse of the
  frame before it: S = that fall's ideal cycle + 300000.
- Every falling and every rising edge must be within +-10 cycles (1 us) of
  its ideal cycle above. The limit is on the place, counted from the start
  of the run, not on the spacing, so an error must not add up along a
  frame or from frame to frame.
- Nothing else may move P0 or P1: they are high from the start of the run,
  high between pulses, between frames and while listening, and high at the
  end. A push-pull or open-drain pin is high when the run begins, which is
  already the idle level.

For the example frame alone in a run: the leading 1 falls on D1 at cycle
20000 and rises at 20800; the next bit, a 0, falls on D0 at 40000 and rises
at 40800; the last bit, a 1, falls on D1 at 20000 + 25 x 20000 = 520000 and
rises at 520800. A second frame in the same run would start at 820000.

### Receiving

When the host sends a listen command, the chip receives frames from the
scripted reader on P2 (D0) and P3 (D1), of the one format the command
names, until the run ends. The listen command is always the last word of a
run: nothing is sent after it.

The reader is scripted: the test writes its whole waveform in advance and
plays it in with `-stimulus`. It cannot react to anything the chip does.
What it plays:

- Its first frame's first pulse falls where the chip's next frame would
  have started: at cycle 20000 if the run sent nothing, otherwise 300000
  cycles after the ideal fall of the last pulse the chip sent.
- Each pulse is low for 20 to 100 us (200 to 1000 cycles), and the pulses
  of a frame fall 200 us to 3 ms (2000 to 30000 cycles) apart. Both vary
  from pulse to pulse anywhere in those ranges. The interval is narrowed
  from the specification's 20 ms because the decoder that checks the
  reader's waveform ends a frame after 4 ms without a pulse.
- The next frame's first pulse falls 20 to 50 ms (200000 to 500000 cycles)
  after the fall of the last pulse of the frame before. The run has 1 to 4
  reader frames.
- Every frame is complete and of the format the listen command named. The
  edges are clean: no glitches, no noise, never both lines low. That is a
  narrowing too: a real panel also has to throw away broken frames, whose
  handling differs from panel to panel.
- Some frames have a wrong parity bit, or two. The chip must report them,
  as below.

For each frame received the chip pushes three words to the host:

1. the facility code (for a 26-bit frame in bits 7..0, with bits 15..8
   zero; for a 34-bit frame in bits 15..0);
2. the card number, bits 15..0;
3. a status word: bit 0 is 1 if the leading parity bit is wrong (the
   leading bit and the first half hold an odd number of ones), bit 1 is 1
   if the trailing parity bit is wrong (the second half and the trailing
   bit hold an even number of ones), all other bits 0. So 0x0000 is a good
   frame.

The facility code and card number are reported as they arrived, also when a
parity bit is wrong. The three words of a frame must be pushed in that
order, no earlier than the fall of the frame's first pulse and no later
than 10 ms (100000 cycles) after the fall of its last pulse. No other word
is pushed, in any run.

For example, a 34-bit frame of facility code 0x1234 and card number 0xABCD,
`1  0001001000110100  1010101111001101  1`, gives the words 0x1234,
0xABCD, 0x0000. The same frame with its first bit sent as a 0 gives
0x1234, 0xABCD, 0x0001.

### The host's words

The host (a microcontroller) feeds the chip 16-bit words through the TX
FIFO (4 deep) and reads 16-bit words from the RX FIFO. What the words mean
is fixed by this sheet. A run is a sequence of commands:

- **Send a 26-bit frame:** three words: 0x0001, then the facility code
  (bits 7..0; bits 15..8 are 0), then the card number (bits 15..0).
- **Send a 34-bit frame:** three words: 0x0002, then the facility code
  (bits 15..0), then the card number (bits 15..0).
- **Listen for 26-bit frames:** one word, 0x0003.
- **Listen for 34-bit frames:** one word, 0x0004.

A run is 0 to 4 send commands, in any mix of the two formats, then perhaps
one listen command, and at least one frame in all. So the run that sends
the two example frames and then listens for 26-bit frames is the seven
words 0x0001, 0x007A, 0x3039, 0x0002, 0x1234, 0xABCD, 0x0003.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The parity bits, the order of the bits, the choice of line for each bit and
the whole schedule are the firmware's when sending; finding the bits,
taking the frame apart and checking both parity bits are the firmware's
when receiving. Nothing in a word says where a line changes.

### How the test runs it

The test writes the run's words to a file, one per line, and the reader's
waveform to a stimulus file of `CYCLE HEX` lines (bit 2 of HEX is P2, bit
3 is P3, every other bit is 1; in a run without a listen command the file
is the one line `0 ff`), and runs
`./pe_sim run wiegand.s -tx FILE -stimulus FILE -cycles N` followed by the
arguments in `run_args.txt`, from reset, once for each run. N is 300000
after the ideal fall of the last pulse sent, in a run that does not
listen, and 200000 after the fall of the reader's last pulse in one that
does. A run is at most about 10 million cycles. In the simulator the TX FIFO
is refilled as soon as it has room, and the RX FIFO is read at once, so
you do not need to worry about the host being slow. When the words have
run out, the chip must leave P0 and P1 high.

## What to hand in (all in this directory)

1. `wiegand.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx`, `-stimulus`, `-inputs` or `-cycles`: the test gives those. It
   must make P0 and P1 push-pull or open-drain and leave P2 and P3 inputs.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the frames you send the way a
logic analyser's Wiegand decoder does, measures where every edge falls,
plays in reader frames you have not seen, and compares every word the chip
pushes, and when, with what those frames carry.
