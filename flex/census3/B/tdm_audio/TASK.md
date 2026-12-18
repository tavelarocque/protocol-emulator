# Task: TDM audio receiver firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of TDM audio and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that makes the chip the receiving side of a TDM (time division
multiplex) audio link, the serial format codecs, DSPs and audio converters
use to carry several channels of samples on one data line. Another device,
the sender, drives all three wires, its bit clock included; the chip only
listens, and hands the host the samples of the slots the host asked for.
The chip's core clock is 50 MHz: one cycle is 20 ns, and the thread may
run every cycle. The chip drives no pin.

The receiver the test compares against is a logic analyser's TDM decoder
(sigrok's `tdm_audio`, 16 bits a sample, sampling on the rising edge of the
bit clock). Everything you need to know is here.

### The pins

| Pin | Signal | Mode |
|---|---|---|
| P0 | BCLK, the bit clock, driven by the sender | input, required |
| P1 | FS, the frame sync, driven by the sender | input, required |
| P2 | DATA, the serial data, driven by the sender | input, required |
| P3 to P7 | not connected | anything; the test ignores them, and they read 0 |

P0, P1 and P2 must stay inputs (the default); a `-mode` that makes any of
them push-pull or open-drain is refused.

### The format

- **The bit clock.** BCLK is a steady clock from the sender at one
  frequency f for the whole run, anywhere from 512 kHz to 3.072 MHz (the
  top is 48 kHz audio with four 16-bit slots). One bit lasts one period of
  BCLK, T = 50,000,000 / f cycles: from 16.28 cycles (325.5 ns) at
  3.072 MHz to 97.66 cycles (1953 ns) at 512 kHz. T need not be a whole
  number of cycles, and the sender's clock has nothing to do with the
  chip's: each edge of BCLK falls on the whole cycle nearest its exact
  time, so neighbouring periods can differ by one cycle. BCLK is high for
  40 % to 60 % of each period (the share is fixed for a run), give or take
  that one cycle of rounding.
- **When the lines change.** Each bit begins with a falling edge of BCLK.
  The sender changes DATA and FS only after a falling edge of BCLK, 0 to
  40 ns (0 to 2 cycles) after it, and holds them until the next falling
  edge. The receiver reads them on the rising edge of BCLK, in the middle
  of the bit. A change exactly at the falling edge (0 ns) happens.
- **Slots and frames.** The data comes in frames. A frame on the wire is
  M slots of 16 bits each, sent one after another with nothing between
  them, where M is from 1 to 8 and fixed for a run; a frame is 16M bits
  long, and the next frame starts in the bit after the last bit of the one
  before. Each slot carries one 16-bit sample, most significant bit first.
  The slots are numbered 1 to M in the order they are sent. The chip is
  not told M.
- **The frame sync.** FS is high at the rising edge of BCLK of the bit
  just before slot 1's first bit, and low at the rising edge of the bit
  before that: so a frame begins with the bit after the one in which FS,
  read at the rising edges of BCLK, goes from low to high. This is the
  usual one-bit delay of the TDM and DSP formats. Within a stream that bit
  is the last bit of the frame before (the least significant bit of its
  slot M). FS then stays high for 1 to 16M - 1 bits in all, the same
  number in every frame of a run: a pulse one bit long, a square wave
  high for half the frame, or anything between. Only its rise marks a
  frame; while it stays high, the bits are the frame's bits as usual.
  FS is active high.
- **The host's slot count.** The host chooses N, from 1 to 8, the number
  of slots it wants from each frame. The test always has N no greater
  than M. The chip reports slots 1 to N of every frame and ignores slots
  N + 1 to M (other devices on the link own them). N may equal M.

### The stream the test presents

The sender is scripted: the test writes the whole stream in advance and
plays it in with `-stimulus`. It cannot react to anything the chip does.

- At cycle 0, BCLK is low and FS is low. BCLK is already running: its
  first rising edge comes within the first bit period. The run joins the
  stream at an arbitrary bit before a frame: FS stays low at every rising
  edge of BCLK before its first rise, there are at least two such rising
  edges, and the first rising edge at which FS reads high comes no earlier
  than cycle 200 (4 us) and within 160 bit periods of the start. The bits
  before the first frame carry nothing: nothing is reported for them.
- Then come 1 to 6 whole frames, back to back, each announced by FS as
  above.
- Then either the stream stops at the end of the last whole frame (FS
  does not rise again), or FS rises once more and the stream stops part
  way into the next frame, anywhere from 0 to 16M - 1 bits into it. The
  whole slots of that last, unfinished frame are reported like any others
  (those numbered N or lower); a slot the stream stops in the middle of
  is not reported.
- The stream stops this way: after the rising edge of BCLK of the last
  bit, BCLK falls once more and stays low to the end of the run, and DATA
  and FS go low.
- Nothing ever goes wrong on the line: no glitches, no missing or extra
  edge, no frame of another length, FS always where the format puts it.
  TDM audio has no parity or CRC, so there is nothing to check.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and reads 16-bit words back from the RX FIFO. What the words mean
is fixed by this sheet.

**TX: one word, the slot count.** Before the run starts, the host pushes
one word: bits 3..0 are N (1 to 8), all other bits 0. It sends nothing
after it. The test gives the same word to thread 1's TX FIFO as well
(`-tx1`), whether or not you use thread 1.

**RX: one word per reported slot.** For each frame after FS's first rise,
the whole ones and the unfinished last one, and for each of its slots 1 to
N whose 16 bits have all been sent, the firmware pushes one word to thread
0's RX FIFO: the slot's 16-bit sample, its first bit (the most significant)
in bit 15 and its last bit in bit 0. The words come in the order the slots
are sent: frame by frame, slot 1 first. No other words: none for the bits
before the first frame, none for slots N + 1 to M, none for a slot the
stream stops in the middle of. The host reads only thread 0's RX FIFO;
anything thread 1 pushes (`rx1` lines in `pe_sim`) is ignored.

**Timing.** Each word must be pushed no earlier than the rising edge of
BCLK of the slot's last bit (the cycle at which that edge appears in the
stimulus) and no later than 16 bit periods after it (floor(16 T) cycles,
from 260 cycles at 3.072 MHz to 1562 at 512 kHz). A word pushed later, or
a word for the wrong slot, fails.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

Finding the frames from FS, reading DATA on the right edge of BCLK,
counting the bits and slots, keeping the first N slots of each frame and
dropping the rest, and staying quiet until the first frame are the
firmware's: nothing in a word says where a frame or a slot begins.

### An example

The run below is at f = 2 MHz (T = 25 cycles), BCLK high 60 % of each
period, DATA and FS changing exactly at the falling edges, M = 2, FS one
bit long, eight bits before the first frame, then two whole frames, and
then the stream stops. Bit k (counting from 0 at the start of the run)
starts with BCLK falling at cycle 25k, when DATA and FS take its levels,
and BCLK rises at cycle 25k + 10.

- Bits 0 to 7: DATA 0, FS low.
- Bit 8 (cycles 200 to 225): FS high, DATA 0. At its rising edge, cycle
  210, FS reads high for the first time, so frame 1 starts at bit 9.
- Bits 9 to 24: frame 1, slot 1, the sample 0xA501, most significant bit
  first. Its last bit is bit 24, whose rising edge is at cycle 610.
- Bits 25 to 40: frame 1, slot 2, the sample 0x3C69 (last rising edge at
  cycle 1010). FS is high again in bit 40, the last bit of frame 1, and
  low in bit 41: frame 2 starts at bit 41.
- Bits 41 to 56: frame 2, slot 1, 0x8000 (last rising edge at cycle 1410).
- Bits 57 to 72: frame 2, slot 2, 0x0FFF (last rising edge at cycle 1810).
  FS stays low in bit 72: the stream stops. BCLK falls at cycle 1825 and
  stays low, and DATA goes low with it.

The stimulus file (bit 0 of HEX is BCLK, bit 1 FS, bit 2 DATA) begins

    0 00
    10 01
    25 00
    35 01

and around the first frame's start reads `200 02`, `210 03`, `225 04`
(BCLK falls, FS falls, DATA takes slot 1's first bit, a 1), `235 05`. Its
last lines are `1800 04`, `1810 05`, `1825 00`.

With the TX word 0x0001 (N = 1) the firmware pushes the words 0xA501 and
0x8000: the first between cycles 610 and 1010, the second between cycles
1410 and 1810. With the TX word 0x0002 (N = 2) it pushes 0xA501, 0x3C69,
0x8000 and 0x0FFF, the last between cycles 1810 and 2210.

### What this test leaves out, and why

- Only 16-bit slots, and only the format above: data read on the rising
  edge of BCLK, FS active high and one bit ahead of the frame. The
  decoder is set for 16 bits a sample, and TDM's other variants (FS on
  the first bit itself, data read on the falling edge, inverted FS, slots
  wider than their samples) are settings of the decoder this test does
  not vary.
- At most 8 slots a frame: the decoder's own limit.
- The bit clock range, 512 kHz to 3.072 MHz, is this test's choice, not a
  limit of the format: real links run faster, up to 24.576 MHz and more.
  The top is 48 kHz audio with four 16-bit slots; the bottom keeps runs
  short.
- No errors, no pause of BCLK before the stream stops, and no change of
  N during a run: the sender is scripted and the host sends one word.

### How the test runs it

The test writes the run's TX word to a file and the stream to another,
and runs
`./pe_sim run tdm_audio.s -tx FILE -tx1 FILE -stimulus FILE2 -cycles N`
followed by the arguments in `run_args.txt`, from reset, once for each
run. N is the cycle of the stimulus's last line plus ceil(16 T) plus 400.
The stimulus file has lines `CYCLE HEX`, as in the example (P3 to P7 are
always 0). In the simulator, the TX FIFO is filled as soon as it has room
and the RX FIFO is read as soon as a word is in it, so you do not need to
worry about the host being slow. A run is up to about 100,000 cycles. To
build your own test streams, write such a file yourself.

## What to hand in (all in this directory)

1. `tdm_audio.s`: the program for thread 0.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`. It
   may hold any of `-config`, `-mode`, `-sampler`, `-bypass`, `-config1`
   and `-thread1 tdm_audio_t1.s`, and no other flag. Not `-tx`, `-tx1`,
   `-stimulus`, `-inputs` or `-cycles`: the test gives those. The line may
   be empty if you need no flag.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.
4. Optionally `tdm_audio_t1.s`, a program for thread 1, if you use it; then
   `run_args.txt` must hold `-thread1 tdm_audio_t1.s`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that plays in streams you have not seen, at bit
clocks, duty cycles, delays, slot counts and frame sync lengths across the
whole of the ranges above, checks that a logic analyser's TDM decoder
reads those streams as the same samples, and compares every word the chip
pushes, and when, with what the stream carries.
