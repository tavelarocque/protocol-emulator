# Task: CAN (Controller Area Network) receiver firmware for the protocol emulator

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

Firmware that makes the chip a classic CAN receiver, as ISO 11898-1 defines
classic CAN: it reads the data frames another node sends on the bus,
removes the stuff bits, checks the CRC, acknowledges every frame whose CRC
is right, and hands each frame's content to the host. The chip's core
clock is 10 MHz: one cycle is 100 ns, and a thread may run every cycle.
The nominal bit rate is 62.5 kbit/s: one bit lasts 16 us, 160 cycles, at
the nominal rate. You may use one thread or both.

The judge is a logic analyser's CAN decoder (sigrok's `can`, at a nominal
bit rate of 62.5 kbit/s, sampling at 70 % of the bit) reading the bus
line, together with a test that checks the words you push and when you
drive the line. Everything you need to know is here.

### The bus and the pin

| Pin | Signal | Mode |
|---|---|---|
| P0 | the CAN bus line, at logic level | open-drain (`-mode 0=od`), required |
| P1 to P7 | not connected | anything; the test ignores what the chip drives on them |

The bus is a wired-AND line with a pull-up, as CAN is when nodes on one
board share a line without transceivers (or at the logic side of a
transceiver). Released, the line is high: that is the recessive level, 1.
Pulled low by any node it is low: the dominant level, 0. The chip writing 0
to P0 pulls the line low; writing 1 releases it. When the chip reads P0 it
reads the line, that is what every node together makes of it. The outside
level of P1 to P7 is always 1.

One other node is on the line: the transmitter, T, scripted in advance
(below). It sends frames and never acknowledges. The chip is the only
receiver, so the chip's acknowledgement is the only one T can see.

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

The IDE bit tells the two apart: 0 in a base frame, 1 in an extended one.

**The CRC field** follows the data field (the DLC when there are no data
bytes): the CRC sequence, 15 bits, most significant bit first. The CRC is
CRC-15/CAN, polynomial x^15 + x^14 + x^10 + x^8 + x^7 + x^4 + x^3 + 1
(0x4599 without the x^15 term), over every bit from SOF to the last bit of
the data field before stuffing, in the order they are sent. As a shift
register of 15 bits: it starts at 0; for each bit b in turn, let t be the
register's top bit (bit 14); shift the register left by one, dropping the
old top bit; if b differs from t, XOR in 0x4599. After the last data bit
the register holds the CRC, and its bit 14 is sent first. (This CRC of the
bytes `123456789`, each most significant bit first, is 0x059E.) The CRC is
right when the 15 bits received equal the CRC of the bits received before
them.

**Stuffing.** From SOF to the last bit of the CRC sequence, after five
consecutive bits of the same level the sender sends one stuff bit of the
opposite level. Stuff bits count in the runs: a stuff bit is the first bit
of the next run, so after 00000 1 (stuff) the run of 1s already has length
one. Stuff bits carry nothing and are not part of the CRC. When the last
five bits of the CRC sequence are equal, a stuff bit follows the last of
them, before the CRC delimiter. Nothing after the CRC sequence is stuffed.

**After the CRC sequence**, with no stuffing:

| Field | Bits | On the line |
|---|---|---|
| CRC delimiter | 1 | 1 |
| ACK slot | 1 | T sends 1; the chip pulls the line low to acknowledge (below) |
| ACK delimiter | 1 | 1 |
| EOF | 7 | 1 |

Then come the 3 recessive bits of the intermission. After the
intermission the bus is idle, and T may start its next frame (with SOF)
at once or later.

### T's clock and the waveforms

T is scripted: the test writes its whole waveform in advance and plays it
in. It cannot react to anything the chip does.

- **Its bit rate.** T's bit lasts Tb cycles, where Tb is fixed for a run
  and anywhere from 158.4 to 161.6 cycles: T's clock may be up to 1 % fast
  or slow, and runs are made at both extremes and between them. Bit k of
  one of T's frames (SOF is bit 0, stuff bits counted) starts at t0 + k Tb,
  where t0 is where that frame's SOF starts. This is the tolerance ISO
  11898-1 allows a node on this bus: its formula bounds a node's clock
  error df by df <= min(PS1, PS2) / (2 (13 NBT - PS2)) and
  df <= SJW / (20 NBT), and with this bus's bit timing (NBT = 20 time
  quanta of 8 cycles, the sample point at 70 %, that is PS1 = PS2 = 6
  quanta, and SJW = 4 quanta) that is 1.0 %. The chip's own clock is
  exact, so all of the tolerance is T's. At either extreme a frame of 100
  bits drifts by a whole bit against a nominal 160-cycle grid. Every edge
  T makes is at the start of one of its bits (give or take the 2 cycles
  below).
- **Its edges.** Every change of T's level is at its place on T's grid,
  rounded to a whole cycle, and then moved by up to 2 cycles either way
  (independently for each edge), as a transceiver's delays would.
- **When frames come.** The line is recessive from cycle 0. The first SOF
  starts between cycle 2000 and cycle 4000. After a frame whose CRC is
  right, T's next SOF starts at the end of the intermission on its own
  grid (t0 + (a + 12) Tb, where a is the index of the ACK slot, so bit a
  starts at t0 + a Tb), or any time later. After a frame whose CRC is
  wrong, see below. A run holds 1 to 18 frames.

### Acknowledging

For every frame whose CRC is right, the chip pulls P0 low once, for the
ACK slot. The ACK slot starts, on T's grid, at A = t0 + a Tb. The chip's
P0 output must fall no earlier than A - 24 cycles and no later than
A + 40 cycles, and rise again 144 to 176 cycles after it fell (0.9 to 1.1
nominal bits). A change of P0's output is the cycle of the `pins` line in
`pe_sim`'s output whose bit 0 differs from the line before. At every other
time the chip leaves P0 released: it never
pulls the line low except to acknowledge, and never for a frame whose CRC
is wrong.

Why this window: T and any other node sample the ACK slot at 70 % of
their bit, so the ACK must cover that point and leave the CRC delimiter
and the ACK delimiter recessive where they are sampled. A node whose clock
is exact, resynchronised on the last recessive-to-dominant edge up to 10
bits before, samples the CRC delimiter as late as about 30 cycles before A
when T is 1 % fast; the window starts 24 cycles before A to stay clear of
that. The decoder resynchronises on the ACK's falling edge and samples
the ACK slot 112 cycles after it, and the ACK delimiter 272 cycles after
it.

### A frame whose CRC is wrong

Some frames arrive with one bit of their data field or their CRC sequence
flipped, as a disturbance at the receiver would do. Such a frame is
otherwise well formed: its stuff bits are right for the bits as they
arrive, so it is a CRC error and nothing else. Then:

- The chip does not acknowledge it: P0 stays released in its ACK slot.
- T, seeing no acknowledgement in the ACK slot, detects an ACK error and,
  as ISO 11898-1 says, sends an error flag from the next bit on: 6
  dominant bits, from the start of the ACK delimiter (t0 + (a + 1) Tb).
  Then come the error delimiter, 8 recessive bits, and the intermission,
  3 recessive bits. T then sends the same frame again, starting at once
  (at t0 + (a + 18) Tb), as automatic retransmission does. The new attempt
  may be damaged again; in the end it arrives with its CRC right.
- The chip reports it to the host (below) with a status word of 0.

The chip itself sends no error flag (see "What this test leaves out").

### What the chip sends to the host

The host reads 16-bit words from the RX FIFO, as soon as each arrives. The
words are fixed by this sheet. For every frame on the line (every
attempt, a damaged one too), in the order the frames come, the chip pushes
these words, in this order, and no other words:

1. The first 11 identifier bits as a number, in bits 10..0: ID bits 10..0
   of a base frame, ID bits 28..18 of an extended one. Bits 15..11 are 0.
2. The format: 0x0000 for a base frame. For an extended frame, 0x0004
   plus ID bits 17..16 in bits 1..0 (so 0x0004 to 0x0007).
3. For an extended frame only: ID bits 15..0.
4. The DLC, 0 to 8, in bits 3..0; bits 15..4 are 0.
5. One word per data byte, in order: the byte in bits 7..0, bits 15..8
   0. None when the DLC is 0.
6. The status: 0x0001 if the CRC is right (and the chip acknowledged the
   frame), 0x0000 if it is wrong.

The words carry the frame as it arrived: for a frame with a flipped data
bit, the data word with the flipped bit, then status 0.

Every word of a frame must be pushed no earlier than the cycle at which
that frame's SOF edge arrives on the line and no later than the end of its
intermission: t0 + (a + 12) Tb for a frame whose CRC is right, and
t0 + (a + 18) Tb (the end of the intermission after T's error frame) for
one whose CRC is wrong.

If you use both threads, all the words must come from one thread's RX
FIFO (either; the simulator prints thread 1's as `rx1`).

So a base frame with identifier 0x2C5 and the three bytes 0x1F, 0x80,
0x7E, CRC right, is the seven words 0x02C5, 0x0000, 0x0003, 0x001F,
0x0080, 0x007E, 0x0001. An extended frame with identifier 0x1ABCDE01 and
the one byte 0x42 is the six words 0x06AF, 0x0004, 0xDE01, 0x0001, 0x0042,
0x0001.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

Here the host sends no words at all, and does nothing with the words but
record them: finding each SOF, following T's clock, removing the stuff
bits, taking the fields apart, checking the CRC, acknowledging in the ACK
slot and finding the next frame after an error flag are the firmware's.

### An example

T's clock is exactly nominal here (Tb = 160) and its edges are not moved,
which a real run does not promise. The frame is in base format,
identifier 0x2C5, DLC 3, data 0x1F, 0x80, 0x7E. Its CRC is 0x13B7. It has
four stuff bits. Its SOF starts at cycle 2000 (t0 = 2000).

| Bit | Field | Level | Starts at cycle |
|---|---|---|---|
| 0 | SOF | 0 | 2000 |
| 1 | ID bit 10 | 0 | 2160 |
| 2 | ID bit 9 | 1 | 2320 |
| 3 | ID bit 8 | 0 | 2480 |
| 4 | ID bit 7 | 1 | 2640 |
| 5 | ID bit 6 | 1 | 2800 |
| 6 | ID bit 5 | 0 | 2960 |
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
| 19 | DLC bit 0 | 1 | 5040 |
| 20 | data byte 0 bit 7 | 0 | 5200 |
| 21 | data byte 0 bit 6 | 0 | 5360 |
| 22 | data byte 0 bit 5 | 0 | 5520 |
| 23 | data byte 0 bit 4 | 1 | 5680 |
| 24 | data byte 0 bit 3 | 1 | 5840 |
| 25 | data byte 0 bit 2 | 1 | 6000 |
| 26 | data byte 0 bit 1 | 1 | 6160 |
| 27 | data byte 0 bit 0 | 1 | 6320 |
| 28 | stuff bit | 0 | 6480 |
| 29 | data byte 1 bit 7 | 1 | 6640 |
| 30 | data byte 1 bit 6 | 0 | 6800 |
| 31 | data byte 1 bit 5 | 0 | 6960 |
| 32 | data byte 1 bit 4 | 0 | 7120 |
| 33 | data byte 1 bit 3 | 0 | 7280 |
| 34 | data byte 1 bit 2 | 0 | 7440 |
| 35 | stuff bit | 1 | 7600 |
| 36 | data byte 1 bit 1 | 0 | 7760 |
| 37 | data byte 1 bit 0 | 0 | 7920 |
| 38 | data byte 2 bit 7 | 0 | 8080 |
| 39 | data byte 2 bit 6 | 1 | 8240 |
| 40 | data byte 2 bit 5 | 1 | 8400 |
| 41 | data byte 2 bit 4 | 1 | 8560 |
| 42 | data byte 2 bit 3 | 1 | 8720 |
| 43 | data byte 2 bit 2 | 1 | 8880 |
| 44 | stuff bit | 0 | 9040 |
| 45 | data byte 2 bit 1 | 1 | 9200 |
| 46 | data byte 2 bit 0 | 0 | 9360 |
| 47 | CRC bit 14 | 0 | 9520 |
| 48 | CRC bit 13 | 0 | 9680 |
| 49 | CRC bit 12 | 1 | 9840 |
| 50 | CRC bit 11 | 0 | 10000 |
| 51 | CRC bit 10 | 0 | 10160 |
| 52 | CRC bit 9 | 1 | 10320 |
| 53 | CRC bit 8 | 1 | 10480 |
| 54 | CRC bit 7 | 1 | 10640 |
| 55 | CRC bit 6 | 0 | 10800 |
| 56 | CRC bit 5 | 1 | 10960 |
| 57 | CRC bit 4 | 1 | 11120 |
| 58 | CRC bit 3 | 0 | 11280 |
| 59 | CRC bit 2 | 1 | 11440 |
| 60 | CRC bit 1 | 1 | 11600 |
| 61 | CRC bit 0 | 1 | 11760 |
| 62 | CRC delimiter | 1 | 11920 |
| 63 | ACK slot | 1 from T | 12080 |
| 64 | ACK delimiter | 1 | 12240 |
| 65 to 71 | EOF | 1 | 12400 to 13360 |
| 72 to 74 | intermission | 1 | 13520 to 13840 |

The ACK slot is bit a = 63, so A = 12080: the chip's P0 must fall between
cycles 12056 and 12120 and rise 144 to 176 cycles later. The intermission
ends at cycle 14000 (bit 75), the earliest T's next SOF could start. The
chip pushes 0x02C5, 0x0000, 0x0003, 0x001F, 0x0080, 0x007E, 0x0001, each
between cycles 2000 and 14000.

Now let the same frame arrive with data byte 1's bit 6 flipped (it reads
0xC0, not 0x80), T's CRC sequence unchanged. Its stuffing changes with it
(bit 30 is now 1, bits 31 to 35 are 0, a stuff bit of 1 comes at bit 36,
and bits 37 and 38 are 0), but it still has four stuff bits and its ACK
slot is still bit 63. The
chip pushes 0x02C5, 0x0000, 0x0003, 0x001F, 0x00C0, 0x007E, 0x0000, and
leaves P0 released. T sends its error flag from cycle 12240 to 13200,
the line is recessive from 13200 (error delimiter and intermission), and
T starts the frame again at cycle 14960 (bit 81 of the first attempt);
the words of the first attempt are due by then.

### What this test leaves out, and why

- Error signalling by the chip: on a CRC error ISO 11898-1 has the
  receiver send an error flag of its own, after the ACK delimiter. Here
  the chip only withholds its ACK and reports the error to the host. The
  decoder reads no error frames, and a scripted T cannot answer what the
  chip sends; T's own error flag, for the missing ACK, is on the line as
  ISO says.
- Other errors (stuff, form and bit errors), overload frames, error
  counters and bus-off: every frame here is well formed, and the only
  fault is a flipped bit that leaves the stuffing intact.
- Remote frames: sigrok's CAN decoder reads a data field after the DLC of
  every frame, so it cannot judge a remote frame. Only data frames come.
- DLC 9 to 15: classic CAN reads them as 8 bytes, but the decoder reports
  them as an error. Every DLC here is 0 to 8.
- Identifiers whose first 7 bits (ID bits 10..4 of a base frame, 28..22 of
  an extended one) are all 1: classic CAN forbids them and the decoder
  reports them. No frame here has one.
- Acceptance filtering: the chip acknowledges and reports every frame
  whose CRC is right, as a CAN controller with its filter open does.
- Transmitting: the chip only receives and acknowledges.

### How the test runs it

A run is 1 to 18 of T's frames (attempts), base or extended, with
any DLC from 0 to 8, any identifier allowed above and any data, some of
them damaged and sent again as above, with T's clock and edges as above
and any idle time between frames.

The test writes T's levels to a file and runs
`./pe_sim run can.s -tx EMPTY -stimulus FILE -cycles N` followed by the
arguments in `run_args.txt` (and `-tx1 EMPTY` if you use thread 1), from
reset, once for each run. EMPTY is an empty file: the host sends nothing.
N is the end of the last frame's intermission, plus 2000 cycles. The
stimulus file has lines `CYCLE HEX`, bit 0 of HEX being T's level on P0
(1 where T releases the line; bits 1 to 7 are always 1). For a run that
is only the frame of the example, it is

    0 ff
    2000 fe
    2320 ff
    2480 fe
    2640 ff
    2960 fe
    3440 ff
    3600 fe
    3760 ff
    3920 fe
    4720 ff
    5200 fe
    5680 ff
    6480 fe
    6640 ff
    6800 fe
    7600 ff
    7760 fe
    8240 ff
    9040 fe
    9200 ff
    9360 fe
    9840 ff
    10000 fe
    10320 ff
    10800 fe
    10960 ff
    11280 fe
    11440 ff

and N is 16000. In the simulator the host takes each RX word as soon as it
is pushed. The test reads the `pins` lines for P0 and the `rx` (or `rx1`)
lines; the line itself is P0's output AND T's level. To build your own test
waveforms, write such a file yourself.

## What to hand in (all in this directory)

1. `can.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`:
   any of `-config`, `-mode`, `-sampler`, `-bypass`, `-config1` and
   `-thread1 can_t1.s` that your program needs (`-mode 0=od` among them),
   and no other flag. Not `-tx`, `-tx1`, `-stimulus`, `-inputs` or
   `-cycles`: the test gives those.
3. `can_t1.s`, only if you use thread 1: its program.
4. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that plays in waveforms you have not seen,
checks that sigrok's CAN decoder reads them (with your acknowledgements)
as the frames intended, and compares every word you push, and every time
you pull the line low, with what the waveform carries.
