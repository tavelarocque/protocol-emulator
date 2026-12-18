# Task: SAE J1850 VPW receiver firmware for the protocol emulator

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

Firmware that receives SAE J1850 VPW (Variable Pulse Width), the one-wire
10.4 kbit/s vehicle bus of OBD-II on many GM and Chrysler cars. The chip
listens to the bus, finds every frame on it, and hands the host each
frame's bytes and whether the frame's CRC was right. The chip's core clock
is 10 MHz: one cycle is 100 ns, 1 us is 10 cycles, and a thread may run
every cycle. The chip only receives: it drives no pin, and the host sends
it nothing.

### The pin

| Pin | Signal | Mode |
|---|---|---|
| P0 | the bus, at logic level: high is active, low is passive | input, required (the default; `run_args.txt` must not make P0 push-pull or open-drain) |
| P1 to P7 | not connected; in the test they read 0 | anything; the test ignores them |

The J1850 bus rests at 0 V (passive) and a sending node pulls it up to
about 7 V (active). A transceiver in front of the chip turns that into a
logic level on P0: high while the bus is active, low while it is passive.
Other nodes send; the chip never does.

### Symbols

VPW sends one symbol for each bit, and the level changes at the end of
every symbol, so there is an edge between any two symbols. A bit is told
by its symbol's level and its length together:

| | short symbol | long symbol |
|---|---|---|
| passive (P0 low) | 0 | 1 |
| active (P0 high) | 1 | 0 |

A frame begins with SOF (start of frame), an active symbol longer than
either. The nominal widths are 64 us for a short symbol, 128 us for a long
one and 200 us for SOF. SAE J1850 holds a transmitter to 49 to 79, 112 to
145 and 182 to 218 us, and asks a receiver to accept more, since the bus's
wave shaping moves edges: a short symbol of more than 34 us and at most
96 us, a long one of more than 96 us and at most 163 us, an SOF of more
than 163 us and at most 239 us. This test uses the receiver's limits, in
whole microseconds:

| Symbol | Width | In cycles |
|---|---|---|
| short | 35 to 96 us | 350 to 960 |
| long | 97 to 163 us | 970 to 1630 |
| SOF | 164 to 239 us | 1640 to 2390 |

Every symbol's width may be anywhere in its range, to the cycle, whatever
its neighbours' widths are: a short symbol of 96 us may sit next to a long
one of 97 us, and one of 35 us next to one of 163 us. A width is the time
from one edge of P0 to the next.

### The frame

1. SOF, active.
2. The bytes, each sent most significant bit first, 8 symbols a byte. The
   first bit after SOF is passive and the levels alternate from there, so
   every byte begins with a passive symbol and ends with an active one, and
   the line goes passive at the end of each byte's last bit.
3. A frame carries 5 to 12 bytes: three header bytes, 1 to 8 data bytes,
   then the CRC byte, the last byte of the frame.
4. After the CRC byte's last bit the line stays passive: EOD (end of data)
   once it has been passive for longer than any bit can be (more than
   163 us), then EOF (end of frame) after 239 us. The next frame's SOF
   comes no sooner than 280 us after the last edge of the frame before it
   (the interframe separation, IFS).

So a frame's SOF rises after the line has been passive for at least 280 us
(since the previous frame's last edge, or since cycle 0 of a run that
starts idle), and no rise inside a frame does, since no passive symbol
lasts more than 163 us.

**The CRC.** The CRC byte is SAE J1850's CRC-8, polynomial
x^8 + x^4 + x^3 + x^2 + 1 (0x1D without the x^8 term), over every byte
before it in the frame (the header and the data), most significant bit
first, from a register of 0xFF, the result inverted. As a shift register
of 8 bits: it starts at 0xFF; for each bit b in turn, let t be the
register's top bit (bit 7); shift the register left by one, dropping the
old top bit; if b differs from t, XOR in 0x1D. After the last data bit the
CRC byte is the register XOR 0xFF. (The CRC of the bytes `123456789` is
0x4B.) Run over every byte of a frame, the CRC byte included, the same
register ends at 0xC4 when the CRC is right.

**No in-frame response.** In J1850 a frame may ask its receivers to answer
inside it (an in-frame response, after EOD). Every frame in this test says
in its header (the first byte's bit 3, K, set to 1) that no answer is
allowed, so nothing follows EOD but the passive line. The chip does not
need to read the header: to it, the header bytes are bytes like the data.

### An example

The frame `48 6B 10 41 0D 32 BA` is a three-byte header 48 6B 10, the data
bytes 41 0D 32 (the engine controller's answer giving the vehicle
speed, 50 km/h), and the CRC byte 0xBA. With every symbol at its nominal width and the SOF
rising at cycle 10000, the first byte, 0x48 (01001000), is:

| Symbol | Level | Bit | Width | Starts at cycle |
|---|---|---|---|---|
| SOF | active | | 200 us | 10000 |
| bit 7 | passive | 0 | short | 12000 |
| bit 6 | active | 1 | short | 12640 |
| bit 5 | passive | 0 | short | 13280 |
| bit 4 | active | 0 | long | 13920 |
| bit 3 | passive | 1 | long | 15200 |
| bit 2 | active | 0 | long | 16480 |
| bit 1 | passive | 0 | short | 17760 |
| bit 0 | active | 0 | long | 18400 |

The first byte's last bit ends at cycle 19680, where 0x6B begins with a
passive symbol. The CRC byte's last bit ends at cycle 66400, the frame's
last edge, and the line then stays passive.

### What the chip sends to the host

The host reads 16-bit words from the RX FIFO, as soon as each arrives. The
words are fixed by this sheet. For each frame, in the order the frames
come:

- one word for each byte of the frame before the CRC byte (the three
  header bytes and the data bytes), in order: the byte in bits 7..0, bits
  15..8 zero;
- then one end word: 0x0100 if the frame's CRC byte is right, 0x0101 if it
  is wrong.

The CRC byte itself is not sent to the host. A frame with a wrong CRC is
reported in the same way, with the bytes as they came on the line, and
0x0101 at the end. So the example frame gives the seven words 0x0048,
0x006B, 0x0010, 0x0041, 0x000D, 0x0032, 0x0100, and the same frame with
0xBB in place of its CRC byte gives the same six byte words and 0x0101.

Timing: a byte's word must be pushed no earlier than the edge that ends
that byte's last bit, and a frame's end word no earlier than the frame's
last edge. Every word of a frame must be pushed no later than 280 us
(2800 cycles) after the frame's last edge, before the next frame can
begin. In the example, the word 0x0048 may come from cycle 19680, the end
word from cycle 66400, and all seven by cycle 69200. Only thread 0's
words count (the `rx` lines of `pe_sim`); if you use thread 1, it must
push nothing.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

Here the host sends nothing at all, and does nothing with the words but
record them: measuring the symbols, telling the bits apart, finding SOF and
the end of each frame, putting the bytes together, checking the CRC and
keeping the CRC byte back are the firmware's.

### The line in the test

The other nodes are scripted: the test writes the whole line in advance
and plays it in with `-stimulus`. It cannot react to anything the chip
does. A run is 1 to 5 whole frames, one sender at a time.

- **The start of a run.** Either the line is passive from cycle 0 and the
  first SOF rises 500 us to 2 ms (5000 to 20000 cycles) after cycle 0; or
  the run joins a frame some node was already sending: at cycle 0 the line
  is part way through one of that frame's symbols, its SOF included, and
  P0 may be high or low. The rest of that frame follows, with the same
  limits as any other. The chip cannot read that frame and must report
  nothing of it. The first whole frame's SOF then rises 280 us to 3 ms
  after that frame's last edge.
- **Between frames**, from the last edge of one frame to the rise of the
  next SOF, the line is passive for 280 us to 3 ms (2800 to 30000 cycles).
- **Some frames have a wrong CRC**: one bit of a data byte or of the CRC
  byte is the opposite of what the sender computed. The symbols are as
  valid as any others; only the bit is wrong.
- After the last frame the line stays passive to the end of the run.

### What this test leaves out, and why

- **4x mode.** Some vehicles switch the bus to four times the speed
  (16 us and 32 us symbols) for programming modules. It is a
  manufacturer's extension, not ordinary J1850 traffic, so every frame
  here is at the normal speed.
- **In-frame responses**: as above. They are the answering nodes' part of
  the protocol, and the logic analyser's decoder that checks this test's
  line cannot read them.
- **Whole microseconds.** The specification's limits "more than 34 us" and
  "more than 96 us" are taken as 35 us and 97 us, and "more than 163 us"
  as 164 us, so that a short symbol and a long one are always at least
  1 us (10 cycles) apart, as are a long symbol and SOF.
- **Frame length and bytes.** Every frame has a three-byte header and at
  least one data byte, so 5 to 12 bytes, and the fourth byte of a frame is
  never 0x01: the decoder that checks this test's line warns about
  shorter frames and stops on that byte. Every other byte may have any
  value.
- **A clean line.** No noise pulses, no break symbol, no frame cut short,
  no frame with a bit count that is not a whole number of bytes, and no
  arbitration visible on the line (only one sender at a time): the nodes
  are scripted and cannot react to the chip, and the test is about
  receiving frames.

### How the test runs it

The test writes the line to a file of `CYCLE HEX` lines (bit 0 of HEX is
P0; all other bits are 0) and runs
`./pe_sim run j1850_vpw_rx.s -stimulus FILE -cycles N` followed by the
arguments in `run_args.txt`, from this directory, from reset, once for
each run. N is the cycle of the last edge plus 1 ms (10000 cycles). For a
run that is only the example frame, the file begins

    0 00
    10000 01
    12000 00
    12640 01
    13280 00

and ends `66400 00`, and N is 76400. A run is at most about 150 ms of
line, 1.5 million cycles. To build your own test lines, write such a file
yourself.

## What to hand in (all in this directory)

1. `j1850_vpw_rx.s`: the program for thread 0.
2. `j1850_vpw_rx_t1.s`, only if you use thread 1: its program.
3. `run_args.txt`: one line with the extra arguments for `pe_sim run`. It
   may hold any of `-config`, `-mode`, `-sampler`, `-bypass`, `-config1`,
   and `-thread1 j1850_vpw_rx_t1.s`, and no other flag. Not `-stimulus`,
   `-inputs`, `-tx`, `-tx1` or `-cycles`: the test gives those. P0 must
   stay an input. The line may be empty if you need no flag.
4. `notes.md`, as above, ending with: the program's length in
   instructions, and anything about the chip that was confusing or that
   you think is wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that plays in lines you have not seen, checks
that a logic analyser's J1850 VPW decoder reads those lines as the same
frames, and compares every word the chip pushes, and when, with what the
line carries.
