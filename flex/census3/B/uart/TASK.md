# Task: UART receiver (8N1) firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of UARTs and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that makes the chip the receiving side of a UART: it reads
asynchronous serial data, 8N1, from one line and hands each byte to the
host. The bit rate is set by the host at run time, and the sender's clock
may be up to 3% off that rate. The chip's core clock is 10 MHz: one cycle
is 100 ns, and a thread may run every cycle. The chip only receives: it
drives no pin.

The receiver is judged against a logic analyser's UART decoder (sigrok's
`uart`), which reads the same line. Everything you need to know is here.

### The pin

| Pin | Signal | Mode |
|---|---|---|
| P0 | the UART line from the sender (its TX) | input, required (the default) |
| P1 to P7 | not connected | anything; the test ignores them |

P1 to P7 read 1 where they are inputs.

### The line

- The line idles high. A frame is 10 bits, each lasting one bit time:
  1. a start bit, low;
  2. 8 data bits, least significant bit first, high for a 1 and low for a 0;
  3. a stop bit, high.
  There is no parity bit, and one stop bit (8N1).
- **The bit time.** The host gives the nominal bit time D, in cycles, from
  32 to 10000 (312,500 baud down to 1,000 baud at 10 MHz; for example
  D = 87 for 115,200 baud and D = 1042 for 9,600 baud). The sender's clock
  is not the chip's: each of its bits lasts T cycles, where T is anywhere
  from 0.97 D to 1.03 D (the sender is up to 3% fast or slow), the same T
  for every bit of a run, and T need not be a whole number. Measured from
  the falling edge that begins a frame's start bit, bit k of the frame
  (the start bit is bit 0, the stop bit bit 9) lasts from k T to (k + 1) T.
  The line can only change at whole cycles, so every edge falls at the
  whole cycle nearest to where the sender's clock puts it, which may be up
  to half a cycle from it either way.
- **Between frames.** After a frame the line stays high (the stop bit, then
  idle) for any time from 0 to 20 D cycles, not necessarily a whole number
  of bits, before the next start bit. With 0, the frames are back to back:
  the next start bit begins where the stop bit ends, 10 T after the
  previous frame began.
- **Framing errors.** Some frames have a stop bit that is low: the line is
  low for the whole of the stop bit's time (9 T to 10 T), then goes high at
  10 T and stays high for at least D cycles before the next start bit. The
  data byte of such a frame is never 0x00.
- **Breaks.** Sometimes the line goes low and stays low for 12 D to 40 D
  cycles (any length in that range), then goes high and stays high for at
  least D cycles before the next start bit.
- **The start of a run.** The line is high from cycle 0. The first start
  bit begins (the line falls) no earlier than cycle 1000 and no later than
  cycle 1000 + 3 D.
- Nothing else happens on the line: no noise, no glitches, no frame cut
  short. Every low stretch of the line is part of a frame or a break. After
  the last frame or break the line stays high to the end of the run.

The line is scripted: the test writes the whole waveform in advance and
plays it in with `-stimulus`. It cannot react to anything the chip does.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and reads 16-bit words back from the RX FIFO. What the words mean
is fixed by this sheet.

**TX: one word, D.** Before anything else, and only once, the host pushes
one word: the nominal bit time D in cycles, an unsigned number from 32 to
10000. It pushes nothing more.

**RX: one word per frame.** For each frame on the line, in order, the
firmware pushes one word to thread 0's RX FIFO:

- bits 7..0: the data byte (the first data bit on the line in bit 0);
- bit 8: 1 if the stop bit was low (a framing error), 0 if it was high;
- bits 15..9: 0.

A break is one word, 0x0100 (a byte of 0 with a framing error), however
long it lasts: after it, nothing is reported until the line has gone high
and a new start bit begins.

Each word must be pushed no earlier than the cycle at which its frame's
stop bit begins (9 T after the frame's falling edge), and no later than
2 D cycles after the frame ends: the end is 10 T after the falling edge
for a frame (with a low stop bit or not), and the cycle at which the line
goes high again for a break. No other word may be pushed. If you use
thread 1, it must push nothing.

So, at any rate, the bytes 'H' and 'i' (0x48, 0x69), then a break, then a
frame carrying 0x80 whose stop bit is low, then '!' (0x21) give the five
words 0x0048, 0x0069, 0x0100, 0x0180, 0x0021.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

Here the host only sets the bit time and records the words: finding each
start bit, timing every bit from D, assembling the byte, checking the stop
bit and recognising a break are the firmware's. Nothing in a word says
where the line changes.

### What this test leaves out, and why

- Only 8N1, as the task names: no parity, no 5, 6, 7 or 9 data bits, no
  second stop bit.
- The rate is set once per run, by D, from 32 to 10000 cycles. That covers
  the standard rates from 1,200 to 230,400 baud at this clock; the fastest
  rate, 312,500 baud, is chosen here as the top of the range.
- The 3% is the sender's whole error. The line is otherwise clean (no
  noise, glitches or slow edges), so a receiver need not vote on several
  samples or reject false start bits, though doing so is not wrong.
- The deadline for a word (2 D cycles after its frame ends) is the test's
  choice, so that the host can rely on getting each byte promptly; the
  earliest time is the earliest at which the stop bit can be known.

### How the test runs it

A run is 1 to 14 frames and breaks, of any byte values, at one D and one T,
with any spacing allowed above. The test writes D to a file (one line,
decimal), the line to another, and runs
`./pe_sim run uart.s -tx FILE -stimulus FILE2 -cycles N` followed by the
arguments in `run_args.txt`, from reset, once for each run; if
`run_args.txt` names a thread-1 program, it also gives `-tx1 FILE`, so
thread 1's TX FIFO gets the same one word, D. N is the end of the last
frame or break plus 4 D + 2000 cycles. The stimulus file has lines
`CYCLE HEX`; bit 0 of HEX is P0, and bits 1 to 7 are always 1. For a run
with D = 100, a sender exactly on time (T = 100) and the one byte 0x48 it
is

    0 ff
    1000 fe
    1400 ff
    1500 fe
    1700 ff
    1800 fe
    1900 ff

N is 4400, and the one word, 0x0048, is due between cycles 1900 and 2200.
In the simulator, the RX FIFO is emptied as soon as a word arrives, so you
do not need to worry about the host being slow.

## What to hand in (all in this directory)

1. `uart.s`: the program for thread 0.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: any
   of `-config`, `-mode`, `-sampler`, `-bypass`, `-config1` and
   `-thread1 uart_t1.s`, as your program needs, and no other flag. Not
   `-tx`, `-tx1`, `-stimulus`, `-inputs` or `-cycles`: the test gives those.
   P0 must stay an input. The line may be empty if you need no flag.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.
4. Optionally `uart_t1.s`, a program for thread 1, if you use it.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that plays in lines you have not seen, at rates
you have not seen, with the sender fast and slow, checks that a logic
analyser's UART decoder reads those lines as the same bytes, and compares
every word the chip pushes, and when, with what the line carries.
