# Task: digital caliper data port firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of digital calipers'
  data ports and of similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that makes the chip the caliper: the chip plays the
part of a cheap digital caliper (the common kind sold under many names) and
sends its readings out of the caliper's data port, the two-wire serial
output next to the battery that a computer or a digital readout reads. The
chip's core clock is 50 MHz: one cycle is 20 ns, and the thread may run
every cycle. The chip only transmits: nothing is received, and nothing is
pushed to the host.

The receiver is a logic analyser's caliper decoder (sigrok's `caliper`,
with its default options) together with a test that checks the timing
below. Everything you need to know is here.

### Pins

- P0 is CLK, push-pull.
- P1 is DATA, push-pull.

Both are high at reset (a push-pull pin is high until the firmware first
writes it), and high is CLK's idle level. The levels here are the ones a
logic analyser reads after the inverting level shifter that is usually put
between a caliper's 1.5 V port and a 3.3 V input, which is the form the
decoder expects: CLK idles high, every bit is one low pulse of CLK, and the
receiver reads DATA as CLK rises at the end of that pulse. A high DATA at
that moment is a 1.

### A packet

A caliper sends its reading as a packet of 24 bits, least significant bit
first. This sheet fixes the layout the decoder reads (calipers differ in
what they put in the upper bits):

| Bits, in the order sent | Meaning |
|---|---|
| 0 to 15 | the magnitude of the reading in counts, bit 0 (least significant) first |
| 16 to 19 | 0 |
| 20 | the sign: 1 if the reading is negative, 0 if not |
| 21, 22 | 0 |
| 23 | the unit: 1 for inches, 0 for millimetres |

A count is 0.01 mm in millimetres and 0.0005 in in inches. So the reading
-25.40 mm is the magnitude 2540 (0x09EC) with the sign set, and the reading
1.2345 in is the magnitude 2469 (0x09A5) with the unit set. The
magnitude is 0 to 65535. Some calipers use bits 16 to 19 for a longer
magnitude, but the decoder reads only 16 bits of it, so in this sheet they
are always 0, as are bits 21 and 22. A magnitude of 0 may come with the
sign set; send it as given.

### Timing

- One bit lasts 650 cycles (13.0 us, a bit clock of 76.9 kHz, close to what
  real calipers of this kind use). Counting from the packet's first CLK
  fall (its time zero), bit k (k = 0 to 23) begins with CLK falling at
  cycle 650k, and CLK rises at cycle 650k + 325: low for the first half of
  the bit, high for the second. After the rise of bit 23 CLK stays high
  until the next packet.
- Every CLK edge must be within +-2 cycles (40 ns) of its place, counted
  from the packet's first fall. The limit is on the place, not on the
  spacing, so an error must not add up along a packet.
- DATA may change only while CLK is low, and only between 25 cycles
  (500 ns) after the CLK fall and 100 cycles (2 us) before the CLK rise,
  measured from the edges as they actually fall: for bit k, ideally from
  cycle 650k + 25 to 650k + 225 of the packet. It changes at most once in
  one low half, to that bit's value, and it holds that value until the next
  low half in which it changes. It never changes while CLK is high, between
  packets, before the first packet or after the last. A real caliper's
  data line likewise changes only in one half of the clock. The 2 us of
  settling before the edge DATA is read on, and the 500 ns clear of the
  other edge, are this sheet's own limits, stricter than the decoder
  needs, so that a receiver reading at either edge gets the same bit.
- A caliper in its fast mode sends a packet every 20 ms. Here a packet's
  first CLK fall must come 990,000 to 1,010,000 cycles (19.8 to 20.2 ms)
  after the previous packet's first CLK fall. The silence between packets
  is how the receiver finds where a packet starts (it gives up on a packet
  after 10 ms without a clock edge). The window is there so that the test
  knows how long to run.
- The start of the run. The first packet's first CLK fall must come no
  later than cycle 1,000,000 of the run. Until then neither line changes:
  CLK and DATA stay high, as at reset.
- After the last packet both lines keep their levels; nothing may move
  them. Any stray edge of CLK, any extra or missing bit, is a fault.

An example. The reading -25.40 mm is the 24 bits, in the order sent,

    001101111001 0000 0000 1 0 0 0
    bits 0 to 11 (2540, least significant first), 12 to 15, 16 to 19,
    20 (negative), 21, 22, 23 (millimetres)

that is, 0, 0, 1, 1, 0, 1, 1, 1, 1, 0, 0, 1, then twelve 0s except bit 20,
which is 1. DATA is high before the packet, so it falls in the low half of
bit 0 (between cycles 25 and 225 after the packet's first fall), rises in
that of bit 2, falls in bit 4, rises in bit 5, falls in bit 9, rises in
bit 11, falls in bit 12, rises in bit 20 and falls in bit 21, and is then
low at the start of the next packet. CLK has 24 low pulses, falling at
cycles 0, 650, ..., 14950 and rising at 325, 975, ..., 15275. The decoder
shows this packet as `-25.4mm`.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX
FIFO (4 deep). What the words mean is fixed by this sheet. For each
reading, two words, readings one after another, with nothing between them:

1. The magnitude in counts, 0 to 65535: all 16 bits of the word.
2. The flags: bit 0 is 1 if the reading is negative, bit 1 is 1 if it is in
   inches. All other bits (15..2) are 0.

So the two readings -25.40 mm and 1.2345 in arrive as the four words
0x09EC, 0x0001, 0x09A5, 0x0002.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The clock, the order of the bits, the places of the sign and unit bits, the
zero bits, every edge and the 20 ms between packets are the firmware's:
nothing in a word says where a line changes. Each reading is sent as one
packet, once, in the order the words give.

A run is 1 to 6 readings, each with any magnitude, sign and unit. The test
writes the run's words to a file, one per line, and runs
`./pe_sim run caliper.s -tx FILE -cycles N` followed by the arguments in
`run_args.txt`, from reset, once for each run. For n readings N is
1,100,000 + 1,010,000 x (n - 1). In the simulator, the TX FIFO is refilled
as soon as it has room, so you do not need to worry about the host being
slow. When the words have run out, the chip must send nothing more and
leave both lines as they are, CLK high.

## What to hand in (all in this directory)

1. `caliper.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx` or `-cycles`: the test gives those.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the pin waveform the way the
receiver above would, and measures where every edge falls, on readings you
have not seen.
