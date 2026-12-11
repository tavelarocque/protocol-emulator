# Task: SAE J1850 VPW transmitter firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of SAE J1850 VPW and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that makes the chip an SAE J1850 VPW (variable pulse width)
transmitter at 10.4 kbit/s, the 1x speed of the OBD-II bus of many cars:
it sends the frames the host gives it, makes each frame's CRC, and puts
every symbol on the line with the right length. The chip's core clock is
10 MHz: one cycle is 100 ns, so 1 us is 10 cycles, and a thread may run
every cycle. Thread 0 must run the program; thread 1 is yours to use too,
if you want it. The chip only transmits: nothing is received.

The receiver is a logic analyser's J1850 VPW decoder (sigrok's
`sae_j1850_vpw`), together with a test that checks the CRC and measures
every pulse. Everything you need to know is here.

### The pin and the levels

| Pin | Signal | Mode |
|---|---|---|
| P0 | the J1850 VPW bus, at logic level | push-pull (`-mode 0=pp`), required |
| P1 to P7 | not connected | anything; the test ignores them |

J1850 VPW has two bus levels. **Active** (dominant) is high: P0 = 1.
**Passive** is low: P0 = 0. On a real bus a passive line is held low by a
resistor and a node drives only the active level; here the chip is the only
node on the line, and it drives both levels with a push-pull pin. The bus
idles passive (low).

### Symbols

Every symbol is one stretch of the line at one level, from one edge to the
next. Lengths, and the limits this test enforces, which are the J1850
transmitter limits:

| Symbol | Level | Nominal | Allowed | In cycles |
|---|---|---|---|---|
| SOF (start of frame) | active | 200 us | 198 to 202 us | 1980 to 2020 |
| short | active or passive | 64 us | 62 to 66 us | 620 to 660 |
| long | active or passive | 128 us | 126 to 130 us | 1260 to 1300 |
| EOD, EOF, IFS | passive | see "Between frames" | | |

Each pulse is measured on its own, from the edge that starts it to the
edge that ends it, as a J1850 receiver measures it. An error does not have
to be made up later in the frame, but every single pulse must be inside
its limits.

**Bits.** After the SOF, each data bit is one symbol, and the symbols
alternate in level: the first bit after the SOF is passive, the second
active, the third passive, and so on, so every bit starts with an edge.
Counting the bits of a frame from k = 0 (the first after the SOF), bit k
is passive when k is even and active when k is odd. Its value sets its
length:

| Bit | Passive symbol | Active symbol |
|---|---|---|
| 0 | short (64 us) | long (128 us) |
| 1 | long (128 us) | short (64 us) |

So a bit is short exactly when its value equals k mod 2.

### The frame

A frame is, in this order, with no gap anywhere:

1. SOF: the line goes active (rises) and stays active 200 us.
2. The header: 3 bytes (priority and type, target address, source
   address), as the host gives them.
3. The data: 1 to 8 bytes, as the host gives them. The first data byte is
   the mode (in OBD-II terms).
4. The CRC: 1 byte, computed by the firmware (below).
5. The line goes passive after the CRC's last bit and stays passive: that
   passive time is the end of data (EOD) and then the end of frame (EOF).

Every byte is sent most significant bit first. A frame is at most 12 bytes
(header, data and CRC), J1850's limit, and at least 5 here. The number of
bits after the SOF is always a multiple of 8, so even: the last bit of the
CRC is an active symbol, and the frame ends with a fall to passive.

**The CRC** is SAE J1850's CRC-8: polynomial x^8 + x^4 + x^3 + x^2 + 1
(0x1D without the x^8 term), over every byte of the header and the data,
in the order sent, each most significant bit first; the register starts at
0xFF, and the CRC byte sent is the complement (XOR 0xFF) of the remainder.
As a shift register of 8 bits: it starts at 0xFF; for each bit b in turn,
let t be the register's top bit (bit 7); shift the register left by one,
dropping the old top bit; if b differs from t, XOR in 0x1D. After the last
data bit, complement the register: that is the CRC byte, sent most
significant bit first. (This CRC of the bytes `123456789` is 0x4B.)

The header's meaning is not the firmware's business: it sends the three
bytes as they come. Every frame the test sends has a first header byte
with bit 4 = 0 (a 3-byte header) and bit 3 = 1 (no in-frame response),
so no other node ever answers in the frame.

### Between frames, and the start and end of a run

- **The start of the run.** A push-pull pin is high when the run begins,
  which here is the active level. P0 must be driven low (passive) no later
  than cycle 100 of the run, and then stay low until the first frame. The
  first frame's SOF must begin (P0 rise) no earlier than cycle 4000 and no
  later than cycle 20000 of the run.
- **Between frames** the line is passive, with no edge, for at least
  300 us (3000 cycles), measured from the fall that ends one frame's last
  bit to the rise of the next frame's SOF: J1850's inter-frame separation
  (IFS), which covers the EOD (200 us) and the EOF (280 us). It must also
  be no longer than 2 ms (20000 cycles), so that the test knows how long
  to run; J1850 itself sets no upper bound.
- **After the last frame** the line stays passive to the end of the run;
  nothing may move it. Any edge that is not part of a frame, between
  frames or after the last one, is a fault.

### An example

Take the frame with header 0x48 0x6B 0x10 and the two data bytes 0x41
(the mode) and 0x00. Its CRC is 0xBE, so the frame is the 6 bytes
48 6B 10 41 00 BE, 48 bits after the SOF. In cycles after the SOF's rise:

| Symbol | Bit | Level | Length | From | To |
|---|---|---|---|---|---|
| SOF | | active | 2000 | 0 | 2000 |
| k = 0, byte 0x48 bit 7 | 0 | passive | 640 | 2000 | 2640 |
| k = 1, bit 6 | 1 | active | 640 | 2640 | 3280 |
| k = 2, bit 5 | 0 | passive | 640 | 3280 | 3920 |
| k = 3, bit 4 | 0 | active | 1280 | 3920 | 5200 |
| k = 4, bit 3 | 1 | passive | 1280 | 5200 | 6480 |
| k = 5, bit 2 | 0 | active | 1280 | 6480 | 7760 |
| k = 6, bit 1 | 0 | passive | 640 | 7760 | 8400 |
| k = 7, bit 0 | 0 | active | 1280 | 8400 | 9680 |
| k = 8, byte 0x6B bit 7 | 0 | passive | 640 | 9680 | 10320 |
| k = 9, bit 6 | 1 | active | 640 | 10320 | 10960 |
| ... | | | | | |
| k = 40, CRC 0xBE bit 7 | 1 | passive | 1280 | 39120 | 40400 |
| k = 41, bit 6 | 0 | active | 1280 | 40400 | 41680 |
| k = 42, bit 5 | 1 | passive | 1280 | 41680 | 42960 |
| k = 43, bit 4 | 1 | active | 640 | 42960 | 43600 |
| k = 44, bit 3 | 1 | passive | 1280 | 43600 | 44880 |
| k = 45, bit 2 | 1 | active | 640 | 44880 | 45520 |
| k = 46, bit 1 | 1 | passive | 1280 | 45520 | 46800 |
| k = 47, bit 0 | 0 | active | 1280 | 46800 | 48080 |

The line falls at 48080 and is passive from there: the frame has 50 edges
(the SOF's rise, then one at the end of the SOF and of each of the 48
bits). The next frame's SOF may rise at 48080 + 3000 = 51080 at the
earliest.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX
FIFO (4 deep) and can read 16-bit words back from the RX FIFO. What the
words mean is fixed by this sheet:

- One word per byte of a frame (its header and data bytes, not the CRC),
  in the order the bytes are to be sent, frame after frame, with nothing
  between frames.
- Bits 7..0 of the word are the byte.
- Bit 8 is 1 on the last byte of a frame and 0 otherwise.
- All other bits (15..9) are 0.

A frame is 4 to 11 words: the 3 header bytes and 1 to 8 data bytes. So the
frames 48 6B 10 41 00 (the example) and 6C 10 F1 22 11 9A arrive as the 11
words 0x0048, 0x006B, 0x0010, 0x0041, 0x0100, 0x006C, 0x0010, 0x00F1,
0x0022, 0x0011, 0x019A.

The firmware pushes no words to the RX FIFO, on either thread.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The SOF, every symbol's level and length, the CRC, the return to passive,
the EOD, EOF and inter-frame time are the firmware's: nothing in a word
says where the line changes.

### What this test leaves out, and why

- **Arbitration and other nodes.** J1850 nodes arbitrate bit by bit (the
  active level wins). The chip is the only node here and the test cannot
  react to it, so nothing ever contends and the chip need not read the
  line.
- **In-frame responses (IFR), and the normalisation bit before them.**
  Every frame the test sends has K = 1 in its first header byte, so no
  response follows the EOD.
- **1-byte headers and the 4x speed (41.6 kbit/s), and the break symbol.**
  The decoder that judges reads every frame as a 3-byte header and a mode
  byte, and the task is the 1x speed.
- **The mode byte 0x01.** The first data byte is never 0x01: the decoder
  that judges stops with an error at the end of any frame whose mode byte
  is 0x01, so such a frame cannot be judged. Every other value occurs.
- **Receiving**: the chip only transmits.

### How the test runs it

A run is 1 to 6 frames, each of 4 to 11 host bytes: the 3 header bytes (the
first with bit 4 = 0 and bit 3 = 1, the others any value) and 1 to 8 data
bytes (the first not 0x01, the others any value). The test writes the run's
words to a file, one per line, and runs, from this directory,
`./pe_sim run j1850_vpw.s -tx FILE -cycles N` followed by the arguments in
`run_args.txt`, from reset, once for each run. N is 20000, plus, for each
frame, 20000 and the frame's nominal length in cycles (2000 for the SOF,
640 for each short bit and 1280 for each long one; 48080 in the example).
In the simulator, the TX FIFO is refilled as soon as it has room, so you
do not need to worry about the host being slow. When the words have run
out, the chip must leave the line passive.

In `pe_sim`'s output an edge of P0 is a `pins` line whose bit 0 differs
from the line before it; the first line, at cycle 0, is the starting
level. That is the waveform the test decodes and measures.

## What to hand in (all in this directory)

1. `j1850_vpw.s`: the program for thread 0.
2. Optionally `j1850_vpw_t1.s`, if you use thread 1.
3. `run_args.txt`: one line with the extra arguments for `pe_sim run`:
   any of `-config`, `-mode` (with `-mode 0=pp` among them), `-sampler`,
   `-bypass`, `-config1`, and `-thread1 j1850_vpw_t1.s`, and no other
   flag. Not `-tx`, `-tx1`, `-cycles`, `-inputs` or `-stimulus`: the test
   gives those.
4. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the pin waveform the way the
receiver above would, recomputes every CRC, and measures every pulse, on
frames you have not seen.
