# Task: I2C controller firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of the I2C bus and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that makes the chip the controller (the master) of an
I2C bus: it runs the write and read transactions the host asks for, follows
a target that stretches the clock, gives up on a target that holds the clock
low too long, and joins transactions with a repeated START when the host
asks. It hands every byte it reads, and the outcome of every transaction,
to the host microcontroller. The chip's core clock is 10 MHz: one cycle is
100 ns, and the thread may run every cycle.

The receiver is a logic analyser's I2C decoder together with a test that
checks the timing below. Everything you need to know is here.

### Pins

| Pin | Signal | Mode | Driven by |
|---|---|---|---|
| P0 | SDA, the data line | open-drain (`-mode 0=od`) | chip and target |
| P1 | SCL, the clock | open-drain (`-mode 1=od`) | chip, and the target when it stretches |
| P2 to P7 | unused | input (the default) | nobody |

The modes in the table are required. Both lines have a pull-up resistor:
when nobody pulls a line low it reads 1. The chip writing 1 to a line
releases it; writing 0 pulls it low. A line is low whenever the chip or the
target pulls it low. There is one controller on the bus (no arbitration).

### The bus

These are the I2C rules (NXP UM10204) this test uses.

- A bit is the level of SDA while SCL is high. SDA changes only while SCL is
  low; the receiver reads the bit at the rising edge of SCL. Every byte
  goes most significant bit first, and is followed by a ninth clock, the
  acknowledge: the side that received the byte pulls SDA low in it (ACK) or
  leaves it released (NACK, a 1).
- START: SDA falls while SCL is high. STOP: SDA rises while SCL is high.
  These are the only times SDA may change while SCL is high. A START with
  no STOP before it, ending one transaction and beginning the next, is a
  repeated START.
- The first byte after a START (or a repeated START) is the 7-bit target
  address, most significant bit first, followed by the R/W bit: 0 for a
  write, 1 for a read. The address 0x6B with a write is the byte 0xD6; with a
  read, 0xD7. The target acknowledges it, or does not (no such target).
- A write: the controller sends the data bytes; the target acknowledges
  each one.
- A read: the target sends the data bytes; the controller drives the
  acknowledge clock of each one, ACK for every byte except the last, and
  NACK for the last, which tells the target to stop sending.
- If the target does not acknowledge a byte the controller sent (the
  address, or a data byte of a write), the controller ends the transaction
  with a STOP right after that acknowledge clock and sends nothing more of
  it. (UM10204 allows a STOP or a repeated START here; this sheet fixes the
  STOP.)
- Clock stretching: a target may hold SCL low after the controller has let
  it go. The controller must not go on until SCL has actually risen, and
  counts the high time from that rise.
- Timeout (from the SMBus specification, version 3, tTIMEOUT): a target
  that holds SCL low for 25 ms or more is stuck. The controller gives up on
  it, as described below. (I2C itself has no timeout; the SMBus one is the
  standard one.)

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and reads 16-bit words back from the RX FIFO. What the words mean
is fixed by this sheet.

TX words. Each transaction starts with one header word:

- bits 6..0: the target's 7-bit address, 0x08 to 0x77;
- bit 7: the direction, 1 for a read, 0 for a write;
- bits 11..8: n, the number of data bytes, 1 to 15;
- bit 12: 1 if this transaction ends with a repeated START into the next
  one, 0 if it ends with a STOP. The last transaction of a run always has
  0 here;
- bits 15..13: 0.

A write's header is followed by n words, one per data byte in the order
they go out, each with the byte in bits 7..0 and bits 15..8 zero. A read's
header is followed by nothing. The words of one transaction follow those
of the one before with nothing between them.

RX words. The firmware pushes, for each transaction in order:

- for a read, one word per data byte the target sent, in order, the byte in
  bits 7..0 and bits 15..8 zero;
- then exactly one status word:
  - 0x0100: the transaction ran to its end, every byte the controller sent
    acknowledged;
  - 0x0200: the address byte was not acknowledged;
  - 0x0300: a data byte of a write was not acknowledged;
  - 0x0400: the controller gave up on a stretch (a timeout).

No other words. A transaction that fails ends early, and its remaining
words, if it is a write, are not sent on the bus: the firmware takes them
from the FIFO and throws them away, and goes on with the next transaction.
If a failed transaction asked for a repeated START, it ends with a STOP
instead, and the next transaction begins with an ordinary START.

So reading one byte from the target 0x6B without a STOP, then writing the
two bytes 0x17 and 0xC4 to it with a repeated START and a STOP (the example
below), is the four words 0x11EB, 0x026B, 0x0017, 0x00C4; with the target
answering 0x9E, the firmware pushes 0x009E, 0x0100, 0x0100. A one-byte write
of 0x55 to the target 0x20, with a STOP, is the two words 0x0120, 0x0055.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

START, repeated START and STOP, the address byte (address and R/W bit
together), every bit and every acknowledge, releasing SDA for the target,
reading SDA, waiting for SCL, the timeout, ending a failed transaction and
throwing away its words, and putting the read bytes and status words
together are the firmware's: nothing in a word says what a line does or
when.

### Narrowing, and limits stricter than the specification

- The timing below is a fixed grid, with fixed places and small windows,
  where UM10204 gives only minimum times. The target is scripted in advance
  and cannot react to the chip (it does not watch the lines), so every edge
  must be where the script expects it. The grid's clock is 104 cycles
  (96.15 kHz) rather than 100 so that every edge can be anywhere in its
  window and the clock still stays at or under Standard-mode's 100 kHz.
- The target stretches SCL only in the low phase that follows an
  acknowledge clock whose acknowledge was ACK, that is, between bytes. It
  never stretches inside a byte, after a NACK, or before the first byte.
  This is where real targets stretch (to take in a byte, or to fetch the
  next one), and it keeps the scripted target's turns at known places.
- Addresses are 7-bit, 0x08 to 0x77 (no reserved addresses, no 10-bit
  addressing); transactions carry 1 to 15 data bytes (no zero-byte writes).
- After a NACK the controller always ends with a STOP (above).
- The timeout is the SMBus one; I2C has none.

### When everything happens

Times are cycles of the run, counted from cycle 0. A place is where an edge
belongs; the edge must be within a window of its place (below). In a run
with no stretching, every place is a fixed cycle.

A transaction begins with its START: SDA falls at its place S. The first
transaction's S is 1000.

- SCL falls 48 cycles after S. That fall begins the low phase of the
  transaction's first clock.
- Every clock: SCL is low for 56 cycles and high for 48. If the clock's SCL
  falls at F, SCL is let go at F + 56 (the rising edge), and the next clock's
  SCL falls at F + 104. So clock k (from 0) of a transaction falls at
  S + 48 + 104k and rises at S + 104 + 104k.
- A byte is 9 clocks: 8 bits and the acknowledge.
- After the transaction's last clock (the acknowledge of its last byte, or
  of the byte that was not acknowledged) comes one more low phase of 56
  cycles, which ends the transaction. If SCL rises at R at the end of it:
  - a STOP: SDA is low through that low phase and rises at R + 48; the next
    transaction's START is at S = R + 48 + 104;
  - a repeated START: SDA is released (high) through that low phase and
    falls at R + 56, which is the next transaction's S.

A stretch moves everything after it. If the target holds SCL low past the
place where the chip lets it go, SCL rises when the target lets go, at some
cycle R, and every later place is counted from R as if R were the place of
that rising edge: the next fall's place is R + 48, and so on. The chip must
still let SCL go at the original place (it cannot know a stretch is coming),
then wait for SCL to rise. A timeout (below) is also a stretch.

Timing limits, all checked:

1. Every edge of the chip's SCL output (each fall, and each letting go), and
   every START, repeated START and STOP edge of its SDA output, must be
   within 2 cycles of its place. After the run's first stretch the window is
   8 cycles either way instead, since the chip cannot see the line rise at
   once. Places are counted as above, so an error must not add up.
2. The chip's SCL output has no other edges: before the first START, between
   transactions and after the last STOP it is released (1).
3. On the lines, the Standard-mode minimums hold: SCL low at least 47 cycles
   (4.7 us), SCL high at least 40 cycles (4.0 us) between a rise and the next
   fall, at least 40 cycles from a START's SDA fall to the next SCL fall, at
   least 47 from an SCL rise to a repeated START's SDA fall, at least 40 from
   an SCL rise to a STOP's SDA rise, and at least 47 cycles of bus free time
   from a STOP to the next START. (The places keep all of these; they bind
   only after a stretch, where the window is wider.)
4. Inside a low phase, the chip's SDA output may change only from 3 cycles
   after SCL fell to 34 cycles after it, both included (counted from the
   cycle SCL actually fell): 300 ns of hold after the fall, and the data
   valid within 3.45 us. While SCL is high it changes only for a START,
   repeated START or STOP, on its place. In `pe_sim`'s output: if P1 first
   shows 0 at cycle F, a change of P0 may show at cycles F + 3 to F + 34.
   The one exception is a timeout (below).
5. In each clock whose bit is the chip's (the address byte, the data bits of
   a write, the acknowledge of each byte of a read), the chip's SDA output,
   as it stands when SCL rises, is the bit. In each clock whose bit is the
   target's (the acknowledge of a byte the chip sent, the data bits of a
   read), the chip's SDA output is 1 (released) through that clock: by rule
   4, from 35 cycles after its SCL fall to 2 cycles after the next fall.
   Before a STOP the chip's SDA output is 0 when SCL rises; before a repeated
   START, 1.
6. After the last STOP, both outputs stay released until the run ends.

### The target

The target is scripted in advance and cannot react to the chip: it does not
watch the lines, so it acts at the places the sheet fixes. Whenever a clock
is the target's, it changes SDA to its bit 10 cycles after the place of that
clock's SCL fall, and holds it until 10 cycles after the place of the next
fall (then it changes to its next bit or lets go). It pulls SDA low only for
a 0: an ACK, or a 0 bit of a read byte. At all other times it leaves SDA to
the pull-up. When it stretches, it pulls SCL low from 10 cycles after the
place of the stretched low phase's fall (while the chip is holding SCL low
anyway) until the cycle R it lets go, which is at least 20 cycles after the
place where the chip lets go of SCL, and at most 24 ms (240,000 cycles) after
it for an ordinary stretch. The firmware must read every acknowledge and
every byte from the SDA pin, and every stretch from the SCL pin; nothing
else carries them.

### A timeout

If, after the chip has let SCL go, SCL is still low 25 ms later, the chip
gives up. Exactly, if the chip's SCL output was let go at cycle G:

- it pushes the status word 0x0400 at a cycle from G + 250,000 to
  G + 350,000 (25 ms to 35 ms), and no earlier: a stretch shorter than
  25 ms is an ordinary stretch;
- in the same window, and at that one time, it pulls SDA low, if its SDA
  output is not already 0 (rule 4 allows this one change);
- it keeps SCL released, and holds SDA low until SCL rises: a target that
  times out lets go of SCL at least 35.2 ms (352,000 cycles) after the
  place where the chip let go, and lets go of SDA while it holds SCL;
- when SCL rises, at R, the chip makes a STOP: SDA rises at R + 48 (with the
  window of rule 1), and the next transaction's START is at R + 48 + 104;
- the rest of that transaction's words are thrown away, any read bytes
  before the timeout have been pushed already, and a repeated START it asked
  for becomes this STOP.

A timeout happens only where a stretch can (between bytes), at most once in
a run.

### An example

The host asks for a read of one byte from the target 0x6B with a repeated
START after it, then a write of 0x17 and 0xC4 to 0x6B with a STOP: the
words 0x11EB, 0x026B, 0x0017, 0x00C4. The target acknowledges everything,
sends 0x9E, and stretches SCL for 30 cycles after it acknowledges the first
data byte of the write. Every place:

| Transaction, field | SCL falls at | SCL rises at | Bits on SDA | Driven by |
|---|---|---|---|---|
| 1, START | | | SDA falls at 1000 | chip |
| 1, address 0x6B and R | 1048 to 1776 | 1104 to 1832 | 1, 1, 0, 1, 0, 1, 1, 1 | chip |
| 1, acknowledge | 1880 | 1936 | 0 | target |
| 1, data 0x9E | 1984 to 2712 | 2040 to 2768 | 1, 0, 0, 1, 1, 1, 1, 0 | target |
| 1, acknowledge | 2816 | 2872 | 1 (NACK) | chip |
| 1, end | 2920 | 2976 | 1 (released) | chip |
| 2, repeated START | | | SDA falls at 3032 | chip |
| 2, address 0x6B and W | 3080 to 3808 | 3136 to 3864 | 1, 1, 0, 1, 0, 1, 1, 0 | chip |
| 2, acknowledge | 3912 | 3968 | 0 | target |
| 2, data 0x17 | 4016 to 4744 | 4072 to 4800 | 0, 0, 0, 1, 0, 1, 1, 1 | chip |
| 2, acknowledge | 4848 | 4904 | 0 | target |
| 2, data 0xC4, bit 7 | 4952 | 5038 | 1 | chip |
| 2, data 0xC4, bits 6 to 0 | 5086 to 5710 | 5142 to 5766 | 1, 0, 0, 0, 1, 0, 0 | chip |
| 2, acknowledge | 5814 | 5870 | 0 | target |
| 2, end | 5918 | 5974 | 0 | chip |
| 2, STOP | | | SDA rises at 6022 | chip |

Ranges step by 104 cycles. In the low phase that begins at 4952 the chip lets
SCL go at 5008, its place, but the target holds SCL low from 4962 to 5038,
so SCL rises at 5038, and every later place is counted from there (5038 +
48 = 5086, and so on); from then on the windows are 8 cycles. Until it, the
run has the windows of 2 cycles. The chip lets go of SDA for the target's
clocks (the acknowledges at 1880, 3912, 4848 and 5814, and the read byte) in
the low phase before each, from 3 to 34 cycles after the fall, and takes it
back in the same window after the next fall. The firmware pushes 0x009E,
0x0100 and 0x0100.

### Runs

A run is 1 to 6 transactions, of any of the kinds above, with any addresses
and bytes; the target may acknowledge or not, stretch between bytes, and
time out at most once. The test writes the run's words to one file, one per
line, and the target's levels to another, and runs
`./pe_sim run i2c_ctrl.s -tx FILE -stimulus FILE2 -cycles N` followed by the
arguments in `run_args.txt`, from reset, once for each run. N is the place of
the last STOP's SDA rise plus 2000 (8022 for the example). The stimulus file
has lines `CYCLE HEX`, bit k of HEX being the target's level on Pk from that
cycle on (1 where it does not pull low); bit 0 is its SDA and bit 1 its SCL.
For the example it is

    0 ff
    1890 fe
    1994 ff
    2098 fe
    2306 ff
    2722 fe
    2826 ff
    3922 fe
    4026 ff
    4858 fe
    4962 fd
    5038 ff
    5824 fe
    5928 ff

In the simulator, the TX FIFO is refilled as soon as it has room, so you
do not need to worry about the host being slow. When the words have run
out, the chip must leave both lines released.

## What to hand in (all in this directory)

1. `i2c_ctrl.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx`, `-stimulus` or `-cycles`: the test gives those.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the bus the way the receiver above
would, measures where every edge falls, and compares the words you push
with the bytes the target sent and what happened on the bus, on runs you
have not seen.
