# Task: Sony SIRC infrared receiver firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of Sony SIRC and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that receives Sony SIRC infrared remote control frames, of 12, 15
and 20 bits, and hands each frame's content to the host. The chip's core
clock is 1 MHz: one cycle is 1000 ns = 1 us, and a thread may run every
cycle. The chip only receives: it drives no pin, and the host sends it
nothing.

The infrared light itself (bursts of a 40 kHz carrier) is not the chip's
business. An infrared receiver module in front of the chip removes the
carrier and gives a logic signal on pin P0, an input. No other pin is used.
The receiver of the test is a logic analyser's SIRC decoder (sigrok's
`ir_sirc`, set to active-low, which is what such a module gives) reading
the same P0 signal. Everything you need to know about it is here.

### The signal on P0

- P0 is low while the remote sends a burst of carrier and high otherwise.
  It is high when nothing is being sent, and high at the start of the run.
- SIRC counts time in units. Nominally a unit is 600 us. Each frame is sent
  on the remote's own clock, so its unit u is somewhere from 540 to 660 us
  (the remote's clock up to 10 % fast or slow); u is the same through a
  whole frame, and may differ from one frame to the next.
- A frame, as the remote sends it:
  1. A start burst of 4u, then a space (P0 high) of u.
  2. n data bits, n being 12, 15 or 20. Each bit is a burst: 2u for a 1,
     u for a 0. Between two bursts there is a space of u. After the last
     burst P0 stays high: nothing marks the end of a frame but the silence.
- The bits come least significant first, in these fields:
  - 12 bits: a 7-bit command, then a 5-bit address.
  - 15 bits: a 7-bit command, then an 8-bit address.
  - 20 bits: a 7-bit command, then a 5-bit address, then an 8-bit extended
    field.
  The frame says nothing else about its length: a frame of 12 bits and one
  of 15 or 20 are told apart only by where the bursts stop.
- The receiver module does not keep the remote's timing exactly. Each edge
  of P0 (each fall at the start of a burst and each rise at its end) comes
  up to 50 us early or late against its place on the remote's grid of
  units, independently of the others. So, measured on P0, in cycles:

  | Piece | Nominal | Lowest | Highest |
  |---|---|---|---|
  | start burst (low) | 2400 | 2060 | 2740 |
  | burst of a 0 (low) | 600 | 440 | 760 |
  | burst of a 1 (low) | 1200 | 980 | 1420 |
  | space inside a frame (high) | 600 | 440 | 760 |

  Every value inside those ranges can occur, and the extremes do occur:
  some frames have every burst 100 us short and every space 100 us long,
  or the other way round, at a unit of 540 or of 660 us.
- A remote repeats a frame for as long as a key is held, each repeat
  starting 75 units (45 ms nominal) after the start of the one before. The
  next frame, a repeat or another key, starts 75 units of the earlier
  frame or more after it, and at most 200 ms after it. So after the last
  burst of a frame P0 stays high for at least 5.8 ms (5800 cycles) before
  the next frame's start burst. A repeat is a frame like any other: report
  it again.
- SIRC has no checksum or parity, and the line is clean: no noise, no
  frame cut short, no frame of any other length. Only whole frames of 12,
  15 or 20 bits within the limits above come.

Why the limits are what they are: SIRC's public description gives only the
nominal times (a 600 us unit, a 2.4 ms start burst, a 45 ms repeat). This
sheet fixes how far a real remote and receiver module may stray from them:
a cheap remote's oscillator off by up to 10 %, and a module that lengthens
or shortens a burst by up to 100 us. sigrok's decoder accepts every piece
within 30 % of its nominal length, which covers all of the above.

An example, at the nominal unit and with every edge on its place. The
12-bit frame with command 0x2C and address 0x1A is the bits 0, 0, 1, 1, 0,
1, 0 (the command, least significant first) and 0, 1, 0, 1, 1 (the
address). Counted from its first fall, P0 is low from 0 to 2400 (the start
burst), then during these bursts:

| Bit | Value | P0 low from | to |
|---|---|---|---|
| 0 | 0 | 3000 | 3600 |
| 1 | 0 | 4200 | 4800 |
| 2 | 1 | 5400 | 6600 |
| 3 | 1 | 7200 | 8400 |
| 4 | 0 | 9000 | 9600 |
| 5 | 1 | 10200 | 11400 |
| 6 | 0 | 12000 | 12600 |
| 7 | 0 | 13200 | 13800 |
| 8 | 1 | 14400 | 15600 |
| 9 | 0 | 16200 | 16800 |
| 10 | 1 | 17400 | 18600 |
| 11 | 1 | 19200 | 20400 |

and high everywhere else. The frame's last rise is at 20400; if the key is
held, the repeat's first fall is at 45000.

### What the chip sends to the host

The host reads 16-bit words from thread 0's RX FIFO, as soon as each
arrives. The words are fixed by this sheet:

- Two words for each frame, in the order the frames come, and no other
  word. Every frame is reported, repeats included.
- The first word: bits 6..0 are the command; bit 7 is 0; bits 15..8 are the
  number of bits in the frame, 12, 15 or 20.
- The second word: bits 7..0 are the address (5 bits in a frame of 12 or
  20 bits, so bits 7..5 are then 0; 8 bits in a frame of 15); bits 15..8
  are the extended field in a frame of 20 bits, and 0 otherwise.

So the example above gives the words 0x0C2C, 0x001A. The 15-bit frame with
command 0x0B and address 0x97 gives 0x0F0B, 0x0097, and the 20-bit frame
with command 0x39, address 0x1A and extended field 0xE5 gives 0x1439,
0xE51A.

Timing: both words of a frame must be pushed no earlier than the frame's
first fall (the start of its start burst), and no later than 4 ms (4000
cycles) after the rise that ends its last burst. A word pushed earlier or
later, or a word that differs, fails.

The words must come from thread 0 (`rx` lines in `pe_sim`'s output). If
you use thread 1, it must push nothing (no `rx1` line).

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

Here the host sends nothing at all, and does nothing with the words but
record them: finding the start burst, measuring every burst, telling a 0
from a 1, finding where a frame ends, counting its bits and splitting them
into the fields are the firmware's.

### How the test runs it

The waveforms are scripted: the test writes the whole P0 signal in advance
and plays it in. It cannot react to anything the chip does.

A run is 1 to 12 frames. P0 is high from cycle 0, and the first frame's
first fall comes between cycle 1000 and cycle 20000. The test writes the
signal to a file of `CYCLE HEX` lines (bit 0 of HEX is P0; all other
inputs are 0) and, from the hand-in folder, runs
`./pe_sim run sirc_rx.s -stimulus FILE -cycles N` followed by the
arguments in `run_args.txt`, from reset, once for each run. N is the cycle
of the last frame's last rise plus 10000. The test gives no `-tx` or
`-tx1` words. To build your own test signals, write such a file yourself.

## What to hand in (all in this directory)

1. `sirc_rx.s`: the program for thread 0.
2. Optionally `sirc_rx_t1.s`, a program for thread 1, if you use it.
3. `run_args.txt`: one line with the extra arguments for `pe_sim run` your
   program needs, from these and no others: `-config`, `-mode`,
   `-sampler`, `-bypass`, `-config1`, and `-thread1 sirc_rx_t1.s`. Not
   `-stimulus`, `-inputs`, `-tx`, `-tx1` or `-cycles`: the test gives
   those. Every pin must stay an input (`-mode P=in` is allowed, `pp` and
   `od` are not). The line may be empty if you need no flag.
4. `notes.md`, as above, ending with: the program's length in instructions
   (for each thread, if you use two), and anything about the chip that was
   confusing or that you think is wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that plays in signals you have not seen, checks
that a logic analyser's SIRC decoder reads those signals as the same
frames, and compares every word the chip pushes, and when, with what the
signal carries.
