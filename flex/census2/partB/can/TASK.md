# Task: CAN (Controller Area Network) node firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of CAN and of similar
  programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that makes the chip a classic CAN node that
transmits, as ISO 11898-1 defines classic CAN: it sends the data frames the
host gives it on a bus it shares with another node, stuffs the bits, makes
the CRC, and arbitrates, letting the line go as soon as it loses
arbitration. The chip's core clock is 10 MHz: one cycle is 100 ns, and the
thread may run every cycle. The bit rate is 62.5 kbit/s: one bit lasts
16 us, 160 cycles.

The receiver is a logic analyser's CAN decoder (sigrok's `can`) reading the
bus line, together with a test that checks the CRC and the timing below.
Everything you need to know is here.

### The bus and the pin

| Pin | Signal | Mode |
|---|---|---|
| P0 | the CAN bus line, at logic level | open-drain (`-mode 0=od`), required |
| P1 to P7 | not connected | anything; the test ignores them |

The bus is a wired-AND line with a pull-up, as CAN is when nodes on one
board share a line without transceivers (or at the logic side of a
transceiver). Released, the line is high: that is the recessive level, 1.
Pulled low by any node it is low: the dominant level, 0. The chip writing 0
to P0 pulls the line low; writing 1 releases it. "The chip sends a 1" means
it releases the line. When the chip reads P0 it reads the line, that is
what every node together makes of it. Where P1 to P7 are inputs, they read
1.

Two other nodes are on the line, both scripted in advance (below): node B,
which sends frames of its own and so competes with the chip for the bus,
and node C, which sends nothing and acknowledges every frame. The chip only
transmits. It does not receive node B's frames and never acknowledges a
frame.

### Bit timing

All three nodes run from one clock, so the bus has one bit grid and nobody
needs to resynchronise. Bit slot s, for s = 0, 1, 2, ..., is the 160
cycles from cycle 2000 + 160 s to cycle 2000 + 160 (s + 1). Every bit any
node sends fills one slot. Nodes B and C change the line exactly at the
start of a slot. A CAN node reads a bit at its sample point, 70 % of the
bit, here 112 cycles after the slot starts; the decoder does too.

### The frame

Only data frames are sent, in base format (11-bit identifier) or extended
format (29-bit identifier). Every field is sent most significant bit
first. A base-format frame is, before stuffing:

| Field | Bits | Value |
|---|---|---|
| SOF | 1 | 0 |
| Identifier | 11 | ID bits 10..0 |
| RTR | 1 | 0 (a data frame) |
| IDE | 1 | 0 |
| r0 | 1 | 0 |
| DLC | 4 | the number of data bytes, 0 to 8 |
| Data | 8 x DLC | the data bytes, in order |

An extended-format frame is:

| Field | Bits | Value |
|---|---|---|
| SOF | 1 | 0 |
| Base identifier | 11 | ID bits 28..18 |
| SRR | 1 | 1 |
| IDE | 1 | 1 |
| Identifier extension | 18 | ID bits 17..0 |
| RTR | 1 | 0 (a data frame) |
| r1 | 1 | 0 |
| r0 | 1 | 0 |
| DLC | 4 | the number of data bytes, 0 to 8 |
| Data | 8 x DLC | the data bytes, in order |

The arbitration field runs from the first identifier bit to RTR: 12 bits
in a base frame (the identifier and RTR), 32 in an extended frame (the base
identifier, SRR, IDE, the identifier extension and RTR).

**The CRC field** follows the data field (the DLC when there are no data
bytes): the CRC sequence, 15 bits, most significant bit first. The CRC is
CRC-15/CAN, polynomial x^15 + x^14 + x^10 + x^8 + x^7 + x^4 + x^3 + 1
(0x4599 without the x^15 term), over every bit from SOF to the last bit of
the data field before stuffing, in the order they are sent. As a shift
register of 15 bits: it starts at 0; for each bit b in turn, let t be the
register's top bit (bit 14); shift the register left by one, dropping the
old top bit; if b differs from t, XOR in 0x4599. After the last data bit
the register holds the CRC, and its bit 14 is sent first. (This CRC of the
bytes `123456789`, each most significant bit first, is 0x059E.)

**Stuffing.** From SOF to the last bit of the CRC sequence, after five
consecutive bits of the same level the chip sends one stuff bit of the
opposite level. Stuff bits count in the runs: a stuff bit is the first bit
of the next run, so after 00000 1 (stuff) the run of 1s already has length
one. Stuff bits carry nothing and are not part of the CRC. When the last
five bits of the CRC sequence are equal, a stuff bit follows the last of
them, before the CRC delimiter. Nothing after the CRC sequence is stuffed.

**After the CRC sequence**, with no stuffing:

| Field | Bits | What the chip does |
|---|---|---|
| CRC delimiter | 1 | sends 1 |
| ACK slot | 1 | sends 1; node C pulls the line low for this bit |
| ACK delimiter | 1 | sends 1 |
| EOF | 7 | sends 1 |

Then come the 3 recessive bits of the intermission, in which nobody sends.
A frame here is SOF to the last EOF bit, stuff bits included.

### Arbitration and when frames go

The bus is free at a **free point**: the start of slot 0 (cycle 2000), and
the start of the slot right after each intermission. At every free point,
every node that has a frame waiting starts its SOF there, in the same slot.

- The chip starts its next frame at every free point until it has started
  all of its frames, and starts nothing after that.
- Node B starts its next frame at a free point whenever it has one.

Both then send the same bits up to the first bit where their frames
differ. That is always a bit of the arbitration field, and stuffing is the
same in both up to it, since it depends only on the bits before. There, the
node sending 0 (dominant) wins: the line is low, and the winner's frame
goes on as if it were alone. The node sending 1 has lost: it reads 0 at the
sample point of a bit it sent as 1, and from that bit on it sends only 1
(the line released) until the next free point. So a node that loses never
pulls the line low again in that frame, not even for the bit after.

The chip must read the line during the arbitration field of each frame it
sends, at every bit it sends as 1, and stop as above when it reads 0. In
the rest of the frame nothing on this bus ever goes wrong: no node sends an
error frame, so the chip never needs one, and the chip need not check the
line outside the arbitration field.

**Single shot.** Automatic retransmission is off: the single-shot mode CAN
controllers offer. A chip frame that loses arbitration is not sent again;
the chip reports the loss to the host (below), which may send that frame
again among later words, and the chip goes on to its next frame at the
next free point. This test is about arbitration itself: losing at the
right bit, letting the line go, and starting again at the next free point.
Node B is an ordinary node: a frame of its that loses is sent again at the
next free point.

**Finding the next free point after a loss.** The winning frame's ACK slot
is dominant (node C acknowledges every frame), and after it come 11
recessive bits: the ACK delimiter, the 7 EOF bits and the 3 intermission
bits. Before the ACK slot the line is never recessive for more than 5
bits in a row: stuffing breaks every run at 5, and the CRC delimiter
follows at most 4 recessive bits. So the free point is the start of the
first slot after 11 consecutive slots in which the line was recessive at
the sample point. The chip need not read the winner's frame in any other
way.

Once its last frame is over (sent, or lost), the chip leaves the line
released to the end of the run, whatever node B does.

**Timing limits.** Every change of the chip's P0 output must be within +-2
cycles (+-200 ns) of its ideal place, counted from cycle 0 of the run:
where the slots above put it, with each bit the chip sends starting at the
start of its slot. An error must not add up. There must be no other change
of P0 at any time: the chip pulls the line low only for the dominant bits
of its own frames, and only up to the bit where it loses arbitration. In
`pe_sim`'s output a change of P0 is a `pins` line whose bit 0 differs from
the line before it. (ISO 11898-1 allows a node's clock far more tolerance
than this, and a real node would resynchronise; here the other nodes are
scripted and cannot follow the chip's timing, so everyone keeps to one
grid, and +-2 cycles is the margin.)

### An example

The chip's first frame is in base format, identifier 0x0A5, DLC 2, data
bytes 0x81 and 0x00, and node B has nothing to send. Its CRC is 0x1659. It
has four stuff bits:

| Bit | Field | Level | Slot starts at cycle |
|---|---|---|---|
| 0 | SOF | 0 | 2000 |
| 1 | ID bit 10 | 0 | 2160 |
| 2 | ID bit 9 | 0 | 2320 |
| 3 | ID bit 8 | 0 | 2480 |
| 4 | ID bit 7 | 1 | 2640 |
| 5 | ID bit 6 | 0 | 2800 |
| 6 | ID bit 5 | 1 | 2960 |
| 7 | ID bit 4 | 0 | 3120 |
| 8 | ID bit 3 | 0 | 3280 |
| 9 | ID bit 2 | 1 | 3440 |
| 10 | ID bit 1 | 0 | 3600 |
| 11 | ID bit 0 | 1 | 3760 |
| 12 | RTR | 0 | 3920 |
| 13 | IDE | 0 | 4080 |
| 14 | r0 | 0 | 4240 |
| 15 | DLC bit 3 | 0 | 4400 |
| 16 | DLC bit 2 | 0 | 4560 |
| 17 | stuff bit | 1 | 4720 |
| 18 | DLC bit 1 | 1 | 4880 |
| 19 | DLC bit 0 | 0 | 5040 |
| 20 | data byte 0 bit 7 | 1 | 5200 |
| 21 | data byte 0 bit 6 | 0 | 5360 |
| 22 | data byte 0 bit 5 | 0 | 5520 |
| 23 | data byte 0 bit 4 | 0 | 5680 |
| 24 | data byte 0 bit 3 | 0 | 5840 |
| 25 | data byte 0 bit 2 | 0 | 6000 |
| 26 | stuff bit | 1 | 6160 |
| 27 | data byte 0 bit 1 | 0 | 6320 |
| 28 | data byte 0 bit 0 | 1 | 6480 |
| 29 | data byte 1 bit 7 | 0 | 6640 |
| 30 | data byte 1 bit 6 | 0 | 6800 |
| 31 | data byte 1 bit 5 | 0 | 6960 |
| 32 | data byte 1 bit 4 | 0 | 7120 |
| 33 | data byte 1 bit 3 | 0 | 7280 |
| 34 | stuff bit | 1 | 7440 |
| 35 | data byte 1 bit 2 | 0 | 7600 |
| 36 | data byte 1 bit 1 | 0 | 7760 |
| 37 | data byte 1 bit 0 | 0 | 7920 |
| 38 | CRC bit 14 | 0 | 8080 |
| 39 | CRC bit 13 | 0 | 8240 |
| 40 | stuff bit | 1 | 8400 |
| 41 | CRC bit 12 | 1 | 8560 |
| 42 | CRC bit 11 | 0 | 8720 |
| 43 | CRC bit 10 | 1 | 8880 |
| 44 | CRC bit 9 | 1 | 9040 |
| 45 | CRC bit 8 | 0 | 9200 |
| 46 | CRC bit 7 | 0 | 9360 |
| 47 | CRC bit 6 | 1 | 9520 |
| 48 | CRC bit 5 | 0 | 9680 |
| 49 | CRC bit 4 | 1 | 9840 |
| 50 | CRC bit 3 | 1 | 10000 |
| 51 | CRC bit 2 | 0 | 10160 |
| 52 | CRC bit 1 | 0 | 10320 |
| 53 | CRC bit 0 | 1 | 10480 |
| 54 | CRC delimiter | 1 | 10640 |
| 55 | ACK slot | 1 | 10800 |
| 56 | ACK delimiter | 1 | 10960 |
| 57 to 63 | EOF | 1 | 11120 to 12080 |

Node C pulls the line low from cycle 10800 to 10960. The frame ends at
cycle 12240, the intermission takes slots 64 to 66, and the next free point
is slot 67, cycle 12720: the chip's next frame, if it has one, starts its
SOF there.

Now let node B start a base-format frame with identifier 0x0A4 and one data
byte, 0x11, at the same free point. Both frames send the same bits up to
bit 10. In bit 11 (ID bit 0, from cycle 3760) the chip sends 1 and node B
sends 0: the chip reads 0 at cycle 3872, has lost, and keeps the line
released from cycle 3760 on (its output rose there, as bit 11 began, and
stays high). Node B's frame goes on alone: it is 54 bits long, its ACK slot
is slot 45 (cycle 9200), it ends at cycle 10640, and the next free point is
slot 57, cycle 11120, where the chip starts its next frame.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and reads 16-bit words back from the RX FIFO. What the words mean
is fixed by this sheet. For each frame, in order:

1. A control word: bits 3..0 are the DLC (0 to 8), bit 7 is 1 for an
   extended-format frame and 0 for a base-format one, and all other bits
   are 0.
2. The identifier. For a base-format frame, one word: the identifier in
   bits 10..0, bits 15..11 zero. For an extended-format frame, two words:
   identifier bits 28..16 in bits 12..0 (bits 15..13 zero), then
   identifier bits 15..0.
3. The data bytes, two to a word, the first of the two in bits 15..8 and
   the second in bits 7..0. When the number of bytes is odd, the last word
   holds the last byte in bits 15..8 and 0 in bits 7..0. A frame with DLC 0
   has no data words.

The words of one frame follow those of the frame before with nothing
between them. The host does not repeat a frame's words for a second try.

For each frame the firmware pushes one word to the RX FIFO: 0x0001 if the
frame went out (it won arbitration and was sent to the end), 0x0000 if it
lost arbitration. One word per frame, in the order of the frames, and no
other words. Each must be pushed no earlier than the cycle at which that
frame's SOF slot starts and no later than the cycle at which the next free
point's slot starts (for the chip's last frame, the free point after the
last frame on the bus).

So the frame of the example followed by an extended-format frame with
identifier 0x12345678, DLC 3 and the bytes 0x11, 0x22, 0x33 arrive as the
eight words 0x0002, 0x00A5, 0x8100, 0x0083, 0x1234, 0x5678, 0x1122,
0x3300. In the arbitration example, with those two frames, the firmware
pushes 0x0000 (between cycles 2000 and 11120) and then 0x0001.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

SOF, RTR, SRR, IDE, r1, r0, every stuff bit, the CRC, the delimiters, the
ACK slot, EOF, the intermission, reading the line, letting it go and
finding the next free point are the firmware's: nothing in a word says what
the line does or when.

### What this test leaves out, and why

- Remote frames: sigrok's CAN decoder reads a data field after the DLC of
  every frame, so it cannot judge a remote frame. Only data frames are
  sent, by both nodes.
- DLC 9 to 15: classic CAN reads them as 8 bytes, but the decoder reports
  them as an error. Every DLC here is 0 to 8.
- Identifiers whose first 7 bits (ID bits 10..4 of a base frame, 28..22 of
  an extended one) are all 1: classic CAN forbids them and the decoder
  reports them. No frame here has one.
- Errors, error frames, overload frames and resynchronisation: nothing
  goes wrong on this bus and every node keeps to one grid (above), because
  the scripted nodes cannot react to the chip.
- Receiving and acknowledging: the chip is the transmitting side of a node
  only.

### How the test runs it

A run is 1 to 6 frames of the chip's and 0 to 4 of node B's. Each may be
base or extended format, with any DLC from 0 to 8, any identifier allowed
above and any data. Node B's frames often have identifiers close to the
chip's, so the chip wins some contests and loses others, at any bit of the
arbitration field, SRR included; no two frames that meet at a free point
have the same arbitration field. The chip may lose several frames in a
row, and node B may send frames after the chip's last one.

The test writes the run's words to one file, one per line, and nodes B and
C's levels to another, and runs
`./pe_sim run can.s -tx FILE -stimulus FILE2 -cycles N` followed by the
arguments in `run_args.txt`, from reset, once for each run. N is the cycle
at which the slot of the last free point (after the last frame's
intermission) starts, plus 2000. In the simulator, the TX FIFO is refilled
as soon as it has room, so you do not need to worry about the host being
slow. The stimulus file has lines `CYCLE HEX`, bit 0 of HEX being the
level nodes B and C put on P0 together (1 where neither pulls it low;
bits 1 to 7 are always 1); the nodes are scripted in advance and cannot react to
what the chip does. For a run that is only the frame of the example, it is

    0 ff
    10800 fe
    10960 ff

and N is 14720.

## What to hand in (all in this directory)

1. `can.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs (`-mode 0=od` among
   them), and no other flag. Not `-tx`, `-stimulus`, `-inputs` or
   `-cycles`: the test gives those.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the bus line the way the receiver
above would, recomputes every CRC, plays node B and node C as described,
and measures where every change of P0 falls, on frames you have not seen.
