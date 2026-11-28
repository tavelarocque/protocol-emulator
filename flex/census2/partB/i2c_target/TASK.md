# Task: I2C target firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of I2C and of similar
  programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that makes the chip an I2C target (the part I2C used
to call a slave): a device with a fixed 7-bit address on an I2C bus, which
an outside controller writes bytes to and reads bytes from. The bus runs in
Fast-mode, 400 kHz. The chip's core clock is 10 MHz: one cycle is 100 ns,
and the thread may run every cycle. The chip's own address is **0x53**
(binary 1010011).

The receiver is a logic analyser's I2C decoder (sigrok's `i2c`) together
with a test that checks the timing below. Everything you need to know is
here.

### Pins

| Pin | Signal | Mode | Driven by |
|---|---|---|---|
| P0 | SDA, the data line | open-drain (`-mode 0=od`), required | controller and chip |
| P1 | SCL, the clock | open-drain (`-mode 1=od`) or input (`-mode 1=in` or no flag) | controller only |
| P2 to P7 | unused | input (the default), required | nobody |

Both lines have pull-up resistors: a line that nobody pulls low reads 1.
The bus is a wired AND: a line is low if the controller or the chip pulls
it low. On P0 the chip writing 1 releases SDA and writing 0 pulls it low.
The chip never pulls SCL low: if P1 is open-drain, the chip's output on it
must be 1 throughout the run. (I2C lets a target stretch the clock by
holding SCL low; this test does not allow it, because the controller is
scripted in advance and could not wait, and the host here never lets a
FIFO fill, so the chip never needs to.)

### The protocol

Everything on the bus happens in transfers. While SCL is high, SDA may
change only to mark the beginning or the end of a transfer:

- START: SDA falls while SCL is high. It begins a transfer.
- Repeated START: the same, given by the controller instead of a STOP at
  the end of a transfer. It ends that transfer and begins the next at
  once, with no STOP between them.
- STOP: SDA rises while SCL is high. It ends a transfer, and the bus is
  free.

Every other change of SDA happens while SCL is low. Each bit is one clock
pulse of SCL: the bit is put on SDA while SCL is low and is read while SCL
is high, at its rising edge. Bytes go most significant bit first. Each byte
is 9 clocks: 8 data bits from the byte's sender, then one acknowledge bit
from its receiver, 0 (ACK, the receiver pulls SDA low) or 1 (NACK, it
leaves SDA released).

A transfer is:

1. START or repeated START.
2. The address byte, from the controller: the 7-bit address, most
   significant bit first, then the R/W bit, 0 for a write (controller to
   target) and 1 for a read (target to controller). For this chip the
   address byte is 0xA6 for a write and 0xA7 for a read.
3. The acknowledge of the address, from the targets. The target whose
   address it is answers ACK; every other target leaves SDA released, so
   an address nobody has is NACKed. The chip must ACK the address byte
   if and only if its 7 address bits are 0x53, in either direction.
4. If the chip ACKed a write: the data bytes, each sent by the controller
   and ACKed by the chip. The chip ACKs every data byte written to it.
   There may be no data bytes at all (a probe, as `i2cdetect` sends).
5. If the chip ACKed a read: the data bytes, each sent by the chip. The
   controller ACKs each one it wants another byte after and NACKs the last.
   After that NACK the chip must leave SDA released.
6. If the address was NACKed, no data bytes follow.
7. STOP, or a repeated START that begins the next transfer.

The chip must ignore transfers addressed to anyone else entirely: it
leaves SDA released throughout them.

### Narrowing of the protocol

The controller here is a well-behaved Fast-mode controller with fixed
timing, and some parts of I2C are left out, each because this test cannot
or need not exercise it:

- 7-bit addresses only. The test sends only addresses from 0x08 to 0x77,
  so no reserved address (general call, 10-bit, high-speed code) appears.
- No clock stretching (above).
- The controller never stops or restarts in the middle of a byte. After
  a NACK it always ends the transfer (STOP or repeated START).
- A write carries 0 to 8 data bytes; a read 1 to 8. There is one
  controller, so no arbitration.

### The controller's timing

The controller is scripted in advance and cannot react to the chip: it
does not watch SDA or SCL. Its timing is fixed, and lies inside the
Fast-mode limits of the I2C specification (NXP UM10204). A cycle number c
below means "the line has that level from cycle c on"; in `pe_sim`'s
stimulus file it is the line `c HEX`.

- The run starts with the bus idle, both lines high. The first transfer's
  START is at cycle 200.
- START or repeated START at cycle S: SDA falls at S (SCL is high), and
  SCL falls at S + 10 (tHD;STA, 1.0 us).
- Then the transfer's clocks, one per bit, numbered j = 0, 1, 2, ...
  from the first bit of the address byte. Clock j falls at
  f = S + 10 + 25j, rises at f + 15 and falls again at f + 25, which is
  where clock j + 1 begins: SCL is low for 15 cycles (1.5 us) and high for
  10 (1.0 us), a period of 25 cycles, 400 kHz.
- In clocks where the controller sends (address bits, the R/W bit, the
  data bits of a write, its ACK or NACK of a read byte), it sets SDA to
  its bit at f + 5, 500 ns after SCL falls. In clocks where the chip
  sends (the ACK of the address and of each data byte written, the data
  bits of a read), the controller releases SDA at f + 5. In the ACK clock
  of an address that is not the chip's it releases SDA at f + 5 too.
- After the last clock of a transfer (the acknowledge of its last byte),
  SCL falls at the end of that clock, at cycle g. Then:
  - for a STOP: the controller pulls SDA low at g + 5, SCL rises at
    g + 15, and SDA rises at g + 22, which is the STOP (tSU;STO, 0.7 us).
    The bus is then free for 30 cycles (tBUF, 3 us): the next transfer's
    START is at g + 52.
  - for a repeated START: the controller releases SDA at g + 5, SCL rises
    at g + 15, and SDA falls at g + 22 (tSU;STA, 0.7 us), which is the
    next transfer's S.
- The last transfer of a run ends with a STOP, and the run ends 200
  cycles after it.

### The chip's timing limits

All of these are checked, from the `pins` lines `pe_sim` prints for P0
and P1. Let f be any cycle in which SCL falls during the run (the falls
of every clock, and the fall g that ends each transfer's last clock).

1. The chip's SDA output (P0's output bit) may change only in a cycle
   from f + 3 to f + 9, for some such f, both included: in `pe_sim`'s
   output, a `pins c` line that changes bit 0 must have
   f + 3 <= c <= f + 9. That is no sooner than 300 ns after SCL falls (the
   300 ns hold time the specification requires a device to provide, so
   that no change of SDA can be mistaken for a START or STOP near SCL's
   falling edge) and no later than 900 ns after it (tVD;DAT and tVD;ACK,
   the specification's data valid times for Fast-mode). So it never
   changes while SCL is high.
2. In each clock j of a transfer, the chip's SDA output from f + 10 until
   2 cycles after the next fall of SCL (where the window of rule 1 for the
   next clock begins) is: 0 if the chip sends a 0 in that clock (an ACK it
   gives, or a 0 bit of a byte it sends), and 1 in every other clock.
3. Everywhere else (before the first transfer, from g + 10 after the last
   clock of a transfer through its STOP or repeated START and the START
   hold of the next, after the last STOP) the chip's SDA output is 1.
4. If P1 is open-drain, the chip's output on it is 1 throughout the run.

Rules 1 to 3 say, in short: the chip sets its bit 3 to 9 cycles after
SCL falls, holds it until 3 cycles after SCL falls again, and pulls SDA
low only to send a 0.

### An example

The controller writes the register number 0x10 to the chip, then, through
a repeated START, reads one byte back; the chip sends 0xC5 and the
controller NACKs it, as a register read does. Two transfers:

| Clocks | Falls at | Bits | Sent by |
|---|---|---|---|
| START, S = 200 | SDA falls at 200 | | controller |
| 0 to 7 | 210 to 385 | 1010011 0 (0xA6, address 0x53, write) | controller |
| 8 | 410 | ACK (0) | chip |
| 9 to 16 | 435 to 610 | 00010000 (0x10) | controller |
| 17 | 635 | ACK (0) | chip |
| end of clock 17 | g = 660 | | |
| repeated START, S = 682 | SDA falls at 682 | | controller |
| 0 to 7 | 692 to 867 | 1010011 1 (0xA7, address 0x53, read) | controller |
| 8 | 892 | ACK (0) | chip |
| 9 to 16 | 917 to 1092 | 11000101 (0xC5) | chip |
| 17 | 1117 | NACK (1) | controller |
| end of clock 17 | g = 1142 | | |
| STOP | SDA low at 1147, SCL rises at 1157, SDA rises at 1164 | | controller |

The run ends at cycle 1364. In clock 8 of the first transfer, SCL falls
at 410 and rises at 425: the chip pulls SDA low at some cycle from 413 to
419 and holds it until it releases it at some cycle from 438 to 444 (SCL
fell again at 435), in time for the controller's first data bit. In the
read, the chip's bit 7 of 0xC5 is 1, so it releases its ACK of the address
in clock 9's window (920 to 926), and pulls SDA low for the first 0 bit
(bit 5, clock 11, which falls at 967) in that clock's window, 970 to 976.

The stimulus file has lines `CYCLE HEX`, bit k of HEX being the
controller's level on Pk (1 where it does not pull low; bit 0 is SDA, bit
1 is SCL, bits 2 to 7 are 1). This example's begins

    0 ff
    200 fe
    210 fc
    215 fd
    225 ff
    235 fd
    240 fc
    250 fe
    260 fc
    265 fd
    275 ff

(START at 200; clock 0 falls at 210, the controller puts its 1 on SDA at
215, SCL rises at 225; clock 1 falls at 235, its bit is 0, so SDA goes low
at 240, SCL rises at 250; clock 2 falls at 260, its bit 1 goes out at 265;
and so on). Where the controller releases
SDA for the chip, the file shows 1: the chip's bit appears only on the
real line.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and reads 16-bit words back from the RX FIFO. What the words mean
is fixed by this sheet.

TX words, host to chip:

- One word per byte the chip sends in a read, in the order the bytes go
  out, read after read, with nothing between reads: the byte in bits 7..0,
  bits 15..8 zero. The host knows in advance how many bytes each read
  will take and queues exactly those, so the chip must take one word for
  each byte it sends and no word for a byte it does not send (after the
  controller's NACK there is no next byte, and the next word belongs to
  the next read).

RX words, chip to host, in the order the events happen on the bus, and no
others:

- 0x0100 when the chip has ACKed its address in a write transfer, and
  0x0101 when it has ACKed its address in a read transfer (after a START
  or a repeated START alike).
- One word per data byte written to the chip, the byte in bits 7..0, bits
  15..8 zero.
- 0x0200 when a STOP ends a transfer whose address the chip ACKed. A
  transfer that ends with a repeated START gets no such word, and nor
  does a STOP after a transfer to another address.

So the example arrives as the one TX word 0x00C5, and the firmware pushes
0x0100, 0x0010, 0x0101, 0x0200. A probe of the chip (START, 0xA6, ACK,
STOP) pushes 0x0100, 0x0200; a probe of another address pushes nothing.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

Finding START, repeated START and STOP, reading the address and comparing
it with 0x53, every ACK, sending the bytes most significant bit first,
releasing SDA, and putting the written bytes together are the firmware's:
nothing in a word says what a line does or when.

A run is 1 to 10 transfers, each a write or a read, to the chip's address
or another one, with any bytes, each ended by a STOP or a repeated START,
the last by a STOP. The test writes the run's TX words to one file, one per
line (it may be empty), and the controller's levels to another, and runs
`./pe_sim run i2c_target.s -tx FILE -stimulus FILE2 -cycles N` followed by
the arguments in `run_args.txt`, from reset, once for each run; N is 200
cycles after the last STOP. In the simulator, the TX FIFO is refilled as
soon as it has room, and the RX FIFO is emptied as soon as a word is
pushed, so you do not need to worry about the host being slow. When the
bus is idle, the chip must leave SDA released.

## What to hand in (all in this directory)

1. `i2c_target.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx`, `-stimulus` or `-cycles`: the test gives those.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the bus the way the receiver above
would, measures where every change of the chip's SDA output falls, and
compares the words you push with the bus's transfers, on runs you have not
seen.
