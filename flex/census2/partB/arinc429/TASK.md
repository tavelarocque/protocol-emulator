# Task: ARINC 429 transmitter firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of ARINC 429 and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that makes the chip an ARINC 429 transmitter: the
one-way avionics data bus on which one unit (an air data computer, a
navigation receiver) sends 32-bit words to up to 20 listeners. It sends at
high speed, 100 kbit/s. The chip's core clock is 10 MHz: one cycle is
100 ns, and the thread may run every cycle. The chip only transmits:
nothing is received, and the firmware pushes nothing to the RX FIFO.

The receiver is two logic analysers' ARINC 429 decoders together with a
test that checks the timing below. Everything you need to know is here.

### Pins and line states

ARINC 429 is a bipolar return-to-zero line with three states: HI (about
+10 V between its two wires), NULL (0 V) and LO (about -10 V). The chip
does not make those voltages. It drives the two logic inputs of an
ARINC 429 line driver, which does:

| Pin | Signal | Mode |
|---|---|---|
| P0 | HI: the driver's input for the HI state | push-pull (`-mode 0=pp`) |
| P1 | LO: the driver's input for the LO state | push-pull (`-mode 1=pp`) |
| P2 to P7 | unused | input (the default; do not make them outputs) |

The modes in the table are required. P0 high and P1 low puts the line in
HI; P0 low and P1 high puts it in LO; both low is NULL. Both high is not a
state of the line and is not allowed, apart from the start of the run (see
below).

### Bits

At 100 kbit/s a bit lasts 10 us = 100 cycles, and half a bit 5 us = 50
cycles.

- A 1 is HI for the first half of the bit, then NULL for the second half:
  P0 high for 50 cycles, then both low.
- A 0 is LO for the first half of the bit, then NULL for the second half:
  P1 high for 50 cycles, then both low.

So every bit is one pulse, on P0 for a 1 or on P1 for a 0, and the line
returns to NULL in the middle of every bit, also between two equal bits.
The pulse starts at the start of its bit.

### The word

A word is 32 bits, sent without a break: bit 1 first, bit 32 last. The
standard numbers them 1 to 32 in the order they are sent:

| Bits | Field | Order on the line |
|---|---|---|
| 1 to 8 | label, 8 bits, written in octal (three octal digits, 000 to 377) | most significant bit first: bit 1 is the label's bit 7 |
| 9 to 10 | SDI, source/destination identifier, 2 bits | least significant bit first: bit 9 is the SDI's bit 0 |
| 11 to 29 | data, 19 bits | least significant bit first: bit 11 is the data's bit 0, bit 29 its bit 18 |
| 30 to 31 | SSM, sign/status matrix, 2 bits | least significant bit first: bit 30 is the SSM's bit 0 |
| 32 | parity | odd parity: bit 32 is 1 if bits 1 to 31 hold an even number of 1s, so the 32 bits hold an odd number of 1s |

Note that the label is the one field sent most significant bit first.

The parity bit is the firmware's: the host never sends it.

### Words on the line, and the timing limits

Between two words the line is NULL for at least 4 bit times. Every limit
below is checked, from the pins, by the test.

1. Each word's first rise (the start of its bit 1, on P0 or P1) is that
   word's time zero. Bit k of the word (k = 1 to 32) starts with the rise
   of its pulse at cycle 100(k - 1) after the word's time zero, within
   +-2 cycles. The limit is on the place, counted from the word's time
   zero, not on the spacing between pulses, so an error must not add up
   along a word. This is stricter than the specification, which allows the
   bit rate to be 1 percent off and so lets the places drift by up to about
   31 cycles across a word: at this clock a bit is exactly 100 cycles, so
   there is no reason for the rate to be off at all.
2. Each pulse is high for 48 to 52 cycles: from the cycle its pin first
   shows high to the cycle it first shows low again (`pins` lines of
   `pe_sim`), that difference is 48 to 52. This is the specification's
   5 us +-5 percent, in whole cycles.
3. In each bit exactly one of P0 and P1 pulses, once; the other stays low
   for the whole bit. Both lines are low (NULL) outside the pulses. P0 and
   P1 are never high in the same cycle after the start of the run.
4. The gap between two words, from the end of the first word's bit 32
   (cycle 3200 after its time zero) to the next word's time zero, is at
   least 400 cycles (4 bit times, the specification's minimum) and at most
   2000 cycles (20 bit times). The upper limit is not in the
   specification: it is there so that the test knows how long to run.
5. The start of the run. A push-pull pin is high when the run begins, so
   both pins start high. Both must be low no later than cycle 100 of the
   run, and then stay low (NULL) until the first word. The first word's
   time zero must come no earlier than cycle 500 and no later than cycle
   5000 of the run.
6. After the last word both pins stay low until the run ends; nothing may
   move them. Any stray edge, between words or after the last one, is a
   fault.

The specification's rise and fall times of the line (1.5 us +-0.5 us) are
the line driver's business, not the chip's, and are not checked.

### An example

The word with label 203 (octal), SDI 2, data 0x5A3C1 and SSM 1. Its 32
bits, in the order they are sent:

| Bits | Field | Value | Bits on the line |
|---|---|---|---|
| 1 to 8 | label | 203 octal = 10 000 011 binary | 1 0 0 0 0 0 1 1 |
| 9 to 10 | SDI | 2 = 10 binary | 0 1 |
| 11 to 29 | data | 0x5A3C1 = 101 1010 0011 1100 0001 binary | 1 0 0 0 0 0 1 1 1 1 0 0 0 1 0 1 1 0 1 |
| 30 to 31 | SSM | 1 = 01 binary | 1 0 |
| 32 | parity | bits 1 to 31 hold fourteen 1s, an even number | 1 |

So bit k is a pulse on P0 if its bit is 1 and on P1 if it is 0, rising at
cycle 100(k - 1) after the word's time zero and falling 50 cycles later:
bit 1 is a P0 pulse from 0 to 50, bit 2 a P1 pulse from 100 to 150, and so
on, up to bit 32, a P0 pulse from 3100 to 3150. The word's bit 32 ends at
cycle 3200, so the next word's time zero is at cycle 3600 at the earliest
and 5200 at the latest.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and can read 16-bit words back from the RX FIFO. What the words
mean is fixed by this sheet. Each ARINC 429 word is two TX words, in this
order:

- The first word:
  - bits 7..0: the label, as its number: label 203 octal is 0x83. Bit 7
    of this word is the label's most significant bit, the first bit on the
    line.
  - bits 9..8: the SDI.
  - bits 15..10: the data's bits 5..0.
- The second word:
  - bits 12..0: the data's bits 18..6.
  - bits 14..13: the SSM.
  - bit 15: 0. (It stands where the parity bit would; the firmware makes
    the parity.)

The two words of one ARINC 429 word are followed by the two of the next,
with nothing between them. So the example above is the two words 0x0683,
0x368F. A word with label 001, SDI 0, data 0 and SSM 0 is the two words
0x0001, 0x0000.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The order of the bits on the line (the label most significant bit first,
the rest least significant bit first), the parity, every pulse, the NULL
halves, the gap between words and the levels at the start are the
firmware's: nothing in a word says where the line changes.

A run is 1 to 8 ARINC 429 words, each with any label, SDI, data and SSM.
The test writes the run's TX words to a file, one per line, and runs
`./pe_sim run arinc429.s -tx FILE -cycles N` followed by the arguments in
`run_args.txt`, from reset, once for each run. N is 5000 plus 5200 for
each ARINC 429 word: 10200 for a run of one word. In the simulator, the TX
FIFO is refilled as soon as it has room, so you do not need to worry about
the host being slow. When the words have run out, the chip must leave
both pins low.

## What to hand in (all in this directory)

1. `arinc429.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx` or `-cycles`: the test gives those.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the two pins the way the receivers
above would, and measures where every pulse falls, on words you have not
seen.
