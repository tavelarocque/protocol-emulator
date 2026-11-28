# Task: TLC5620 DAC interface firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of the TLC5620 DAC, of
  serial DAC interfaces and of similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that drives the serial interface of a Texas
Instruments TLC5620, a quad 8-bit digital-to-analog converter, the way a
microcontroller would: it clocks each 11-bit command into the DAC, latches
it with LOAD, and pulses LDAC when the host asks, so that the outputs change
together. The chip's core clock is 10 MHz: one cycle = 100 ns (the thread
may run every cycle). The chip only drives the DAC: nothing is read back.

### Pins

All four are push-pull (`-mode P=pp`), and all four idle as stated:

| Pin | TLC5620 input | Idle level |
|---|---|---|
| P0 | CLK, serial clock | low |
| P1 | DATA, serial data | any |
| P2 | LOAD, latches a command into the selected DAC | high |
| P3 | LDAC, updates the outputs | high |

P4 to P7 are not used and are not looked at.

### The command

One write sends one 11-bit command, first bit first:

1. A1, A0: the DAC. 00 = DAC A, 01 = DAC B, 10 = DAC C, 11 = DAC D.
2. RNG: the range. 0 = x1 (output 0 to REF), 1 = x2 (output 0 to twice REF).
3. D7 to D0: the 8-bit code, most significant bit first.

The DAC shifts in DATA on each falling edge of CLK. After the 11th falling
edge, a low pulse on LOAD copies the command into the selected DAC's
register. LDAC is held high while commands are loaded (the datasheet's
"LDAC-controlled update"), so a write changes no output by itself; a low
pulse on LDAC then makes all four outputs take their registers' values at
once.

### Timing, in cycles of 100 ns

These are the TLC5620 datasheet's timing requirements, rounded up to whole
cycles, plus a few limits of this test (marked "test"), whose reasons are
given. The pin levels are as `pe_sim` prints them: a line `pins c XX` means
the pins have those levels during cycle c, and an edge "at cycle c" is the
change into cycle c.

- Start-up. A push-pull pin is high when the run begins, so CLK starts
  high. CLK must be driven low no later than cycle 100 of the run (test: a
  bound on the start-up) and then stays low until the first write. That
  first fall is the only CLK fall that is not part of a write. LOAD and
  LDAC are high from the start, as they should be.
- CLK frequency at most 1 MHz: any two falling edges of CLK are at least
  10 cycles (1 us) apart, the start-up fall included, and so are any two
  rising edges. The datasheet sets no high or low time of its own, so
  either may be as short as one cycle, as long as the DATA limits below
  are met.
- Each write has exactly 11 falling edges of CLK, one per bit, and no
  more (test: the DAC itself keeps only the last 11 bits before LOAD, but
  this test wants each command sent exactly once).
- DATA setup and valid time, 50 ns each. For each falling edge of CLK at
  cycle f, DATA must have that bit's level in cycle f - 1 and in cycle f.
  So DATA may change, at the latest, at cycle f - 1 and, at the earliest,
  at cycle f + 1. At other times DATA may do anything.
- CLK to LOAD, 50 ns: LOAD falls at least 1 cycle after the write's 11th
  falling edge of CLK.
- LOAD pulse at least 250 ns: LOAD stays low at least 3 cycles.
- CLK stays low while LOAD is low. CLK may rise again (for the next write)
  no earlier than the cycle in which LOAD rises.
- LDAC pulse at least 250 ns: LDAC stays low at least 3 cycles.
- LOAD to LDAC, 0 ns: LDAC falls no earlier than the cycle in which LOAD
  rises. LOAD and LDAC are never low at the same time.
- A write that asks for an update (bit 11 of its word, below) is followed
  by exactly one LDAC pulse, after its LOAD pulse and over before the next
  write's first CLK rise: LDAC must be high again no later than the cycle
  of that rise (test: one place for the pulse keeps each update tied to
  its write). A write that does not ask for one is followed by none. LDAC
  never pulses anywhere else.
- Time limits (test, so the test knows how long to run): the first write's
  first CLK rise is no later than cycle 1000. A write, from its first CLK
  rise to its end, takes at most 1000 cycles; its end is the cycle LOAD
  rises, or the cycle LDAC rises if it has an update. The next write's
  first CLK rise is no more than 1000 cycles after the previous write's
  end.
- After the last write, CLK, LOAD and LDAC do not move: CLK stays low,
  LOAD and LDAC high. Any stray CLK, LOAD or LDAC edge is a fault.

Narrowing of the protocol: only the 11-bit command format with
LDAC-controlled updates is used. The datasheet's other two ways of driving
the part, LDAC held low so each LOAD updates its output at once, and the
two-byte format with 8 clocks a byte, are not used, so that one host
interface covers every case.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep). What the words mean is fixed by this sheet:

- One word per write, in the order the writes are to be sent.
- Bits 7..0 are the 8-bit code (D7 to D0).
- Bit 8 is the range: 1 for x2, 0 for x1.
- Bits 10..9 are the DAC: 0 = A, 1 = B, 2 = C, 3 = D.
- Bit 11 is 1 if LDAC is to be pulsed after this write, 0 if not.
- Bits 15..12 are 0.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

CLK, every bit's place on DATA, LOAD, LDAC and every interval between
them are the firmware's: nothing in a word says where a line changes.

An example. Two writes: DAC B, range x2, code 0xA5, no update; then DAC C,
range x1, code 0x3C, then an update. The words are 0x03A5 and 0x0C3C. The
first write's 11 bits, in the order they go out, are 0 1 1 1 0 1 0 0 1 0 1
(A1 A0 = 01, RNG = 1, 0xA5 = 10100101); the second's are 1 0 0 0 0 1 1 1 1
0 0 (A1 A0 = 10, RNG = 0, 0x3C = 00111100). On the wire: CLK pulses 11
times with DATA set for each falling edge, LOAD pulses low; CLK pulses 11
more times, LOAD pulses low, then LDAC pulses low. A logic analyser's
TLC5620 decoder (sigrok's `tlc5620`, with its default reference of 3.3 V)
reads that as `DAC select: DACB`, `Gain: x2`, `DAC value: 165`,
`Setting DACB register value to 4.25V`, then `DAC select: DACC`,
`Gain: x1`, `DAC value: 60`, `Setting DACC register value to 0.77V`, then
`Updating voltages: DACA=? DACB=4.25V DACC=0.77V DACD=?`.

A run is 1 to 16 writes, each to any DAC with any range and code, with or
without an update. The test writes the run's words to a file, one per
line, and runs `./pe_sim run tlc5620.s -tx FILE -cycles N` followed by the
arguments in `run_args.txt`, from reset, once for each run. N is 2000 plus
2000 for each write. In the simulator, the TX FIFO is refilled as soon as
it has room, so you do not need to worry about the host being slow. When
the words have run out, the chip must leave CLK low and LOAD and LDAC
high.

## What to hand in (all in this directory)

1. `tlc5620.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx` or `-cycles`: the test gives those. P0 to P3 must be made
   push-pull there.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the four lines the way the logic
analyser above would, and measures every edge against the limits above, on
writes you have not seen.
