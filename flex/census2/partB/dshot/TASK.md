# Task: DShot600 transmitter firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of DShot and of similar
  programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that makes the chip a DShot600 transmitter: the job a
flight controller does when it sets the speed of a brushless motor's
electronic speed controller (ESC). DShot is a one-wire digital protocol in
which every bit is a pulse of fixed period whose width says 0 or 1. The
signal goes out on pin P0, push-pull (`-mode 0=pp`). The chip only
transmits: nothing is received, and pins P1 to P7 are not used.

The chip's core clock is 48 MHz: one cycle is 1/48 us, about 20.83 ns, and
the thread may run every cycle. At this clock every DShot600 time below is
a whole number of cycles.

The receiver is a logic analyser's DShot decoder, set to DShot600 and not
bidirectional, together with a test that checks the timing below.
Everything you need to know about it is here.

### The bits

- DShot600 sends 600 kbit/s: one bit period is 1.6667 us = 80 cycles.
- Every bit starts with a rise of P0 at the start of its period. The line
  is then high for:
  - a 0: 625 ns = 30 cycles (37.5% of the period);
  - a 1: 1250 ns = 60 cycles (75% of the period),
  and low for the rest of the period (50 cycles for a 0, 20 for a 1).
- So inside a frame the bits follow each other with no space: a bit's
  period ends exactly where the next bit's rise is.
- The line is low when idle (this is plain DShot, not bidirectional DShot,
  whose levels are inverted).

### The frame

A frame is 16 bits, sent most significant bit first:

1. 11 bits of value, 0 to 2047, most significant bit first. (In DShot, 0
   is disarm, 1 to 47 are special commands, 48 to 2047 are throttle. For
   this test every value is sent the same way; the firmware does not treat
   commands differently.)
2. 1 telemetry request bit.
3. A 4-bit checksum, most significant bit first. With V the 12 bits above
   as a number (V = value x 2 + telemetry bit), the checksum is
   (V XOR (V >> 4) XOR (V >> 8)) AND 0xF: the exclusive or of V's three
   nibbles.

The first rise of a frame is the frame's time zero. Bit k of the frame
(k = 0 for the value's most significant bit, k = 15 for the checksum's
least significant bit) rises at cycle 80k after it and falls at 80k + 30
(a 0) or 80k + 60 (a 1). The frame's last bit period ends at cycle 1280;
the line is already low from that bit's fall.

An example. Value 1500 with the telemetry bit 0: V = 3000 = 0xBB8, and the
checksum is 0x8 XOR 0xB XOR 0xB = 0x8. The frame is the 16 bits

    10111011100  0  1000
    value 1500   T  checksum 8

so its 32 transitions, in cycles after its first rise, are:

| Bit k | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Sent | 1 | 0 | 1 | 1 | 1 | 0 | 1 | 1 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 0 |
| Rise | 0 | 80 | 160 | 240 | 320 | 400 | 480 | 560 | 640 | 720 | 800 | 880 | 960 | 1040 | 1120 | 1200 |
| Fall | 60 | 110 | 220 | 300 | 380 | 430 | 540 | 620 | 700 | 750 | 830 | 910 | 1020 | 1070 | 1150 | 1230 |

A second example: value 10 with the telemetry bit 1 gives V = 21 = 0x015,
checksum 0x5 XOR 0x1 XOR 0x0 = 0x4, and the bits 00000001010 1 0100.

### Timing limits

- Every rise and every fall of a frame must be within +-2 cycles (about
  42 ns) of its ideal place, counted from that frame's first rise: 80k for
  the rise of bit k, 80k + 30 or 80k + 60 for its fall. The limit is on the
  place, not on the spacing, so an error must not add up along a frame.
  The public descriptions of DShot give the nominal times and no tolerance;
  this sheet fixes one so the test is definite, and at this clock the
  nominal times can be met exactly.
- Between frames the line stays low, with no transition, for at least 240
  cycles (5 us, three bit periods) and at most 4800 cycles (100 us),
  measured from the end of one frame's last bit period (1280 cycles after
  its first rise) to the next frame's first rise. DShot itself fixes no
  pause; a receiver finds the end of a frame by the line staying low for
  longer than a bit, and this sheet fixes three bit periods so the frames
  are unambiguous. The maximum is so the test knows how long to run.
- The start of the run. A push-pull pin is high when the run begins, which
  here would look like the start of a bit. P0 must be driven low no later
  than cycle 100 of the run, and then stay low until the first frame. The
  first frame's first rise must come no earlier than cycle 480 (10 us) and
  no later than cycle 4800 (100 us) of the run.
- After the last frame the line stays low; nothing may move it. Any stray
  transition, between frames or after the last one, is a fault.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and can read 16-bit words back from the RX FIFO. What the words
mean is fixed by this sheet:

- One word per frame, in the order the frames are to be sent.
- Bits 10..0 of the word are the 11-bit value (0 to 2047).
- Bit 15 is the telemetry request bit.
- Bits 14..11 are 0.

So the two examples above, value 1500 without telemetry and then value 10
with telemetry, arrive as the two words 0x05DC, 0x800A. The firmware pushes
nothing to the RX FIFO.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The checksum, every pulse width, the bit periods, the idle line and the
pause between frames are the firmware's: nothing in a word says where the
line changes, and no word carries the checksum.

A run is 1 to 8 frames, each of any value and either telemetry bit. The
test writes the run's words to a file, one per line, and runs
`./pe_sim run dshot.s -tx FILE -cycles N` followed by the arguments in
`run_args.txt`, from reset, once for each run. N is 4800 plus 6080 for each
frame (its 1280 cycles and the longest pause, 4800). In the simulator, the
TX FIFO is refilled as soon as it has room, so you do not need to worry
about the host being slow. When the words have run out, the chip must leave
the line low.

## What to hand in (all in this directory)

1. `dshot.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx` or `-cycles`: the test gives those. It must make P0 push-pull
   (`-mode 0=pp`).
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the pin waveform the way the
receiver above would, and measures where every transition falls, on frames
you have not seen.
