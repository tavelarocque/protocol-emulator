# Task: TI SDQ controller firmware for the protocol emulator, reading a BQ2022A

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
  searching the filesystem). Your general knowledge of TI's SDQ interface
  and of similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that makes the chip the host (bus master) of TI's SDQ interface,
reading a TI BQ2022A: a 1024-bit EPROM with a 64-bit ROM ID, used in
battery packs, on a single wire. The chip resets the device, sees whether
it answers, sends ROM and memory commands, reads the ROM ID and memory, and
checks the device's CRCs. The chip's core clock is 10 MHz: one cycle is
100 ns. The thread may run every cycle.

The receiver is a logic analyser's SDQ decoder (sigrok's `sdq`, set to a
bit time of 76 us) together with a test that checks the timing below.
Everything you need to know is here.

### The wire

| Pin | Signal | Mode |
|---|---|---|
| P0 | SDQ, the data line | open-drain (`-mode 0=od`), required |
| P1 to P7 | nothing connected | yours to use or leave |

SDQ has a pull-up: when nobody pulls it low it reads 1. The chip writing 1
to P0 releases it; writing 0 pulls it low. The device also pulls it low at
times (below). The chip reads the wire on P0. The wire idles high, and the
run starts with P0 released.

### SDQ signalling (from TI's BQ2022A data sheet, SLUS724F)

Everything on SDQ is a low pulse started by the host.

- **Reset and presence.** The host pulls the wire low for at least 480 us
  (the reset) and releases it. A device then waits 15 to 60 us (the
  presence pulse delay) and pulls the wire low for 60 to 240 us (the
  presence pulse). No presence pulse means no device. The first bit slot
  may begin 480 us after the end of the reset at the earliest.
- **Bit slots.** Every bit, either way, is one slot that the host starts by
  pulling the wire low.
  - Write 1: the host pulls low for 1 to 15 us, then releases.
  - Write 0: the host pulls low for 60 us or more, and releases before the
    slot ends.
  - Read: the host pulls low for 1 to 13 us (the read strobe), then
    releases. The device answers a 1 by leaving the wire alone, and a 0 by
    pulling it low from just after the host's falling edge until 17 to
    60 us after it. The host reads the wire after its strobe.
  - Between slots the wire must be high for at least 1 us (5 us in memory
    commands).
- **Bytes** go least significant bit first, in every field, both ways.
- **The CRC** is the 8-bit CRC with polynomial X^8 + X^5 + X^4 + 1, started
  from 0, taking the bits in the order they go on the wire (least
  significant bit of each byte first). As a check: the CRC of the ASCII
  bytes `123456789` is 0xA1. Run the bytes followed by their correct CRC
  byte through it and the result is 0.

### The two transactions

Each transaction starts with a reset. If the device answers with a
presence pulse:

- **READ ROM.** The host writes 33h. It then reads 8 bytes: the family code
  (09h for a BQ2022A, but other codes exist), the 48-bit serial number in
  6 bytes, and the CRC of those 7 bytes.
- **READ MEMORY (field CRC) from address A** (A from 0x00 to 0x7F). The
  host writes CCh (SKIP ROM), then F0h (READ MEMORY), then the address
  low byte A, then the address high byte 00h. It then reads: one byte, the
  CRC of the three bytes F0h, A, 00h, as the device computed it; then the
  memory bytes from address A to 0x7F, the end of the memory (128 - A
  bytes); then one byte, the CRC of those memory bytes (a new CRC, started
  from 0 at the byte at A).

So a READ ROM is 1 byte written and 8 read (72 slots), and a READ MEMORY
from A is 4 bytes written and 130 - A read (8 x (134 - A) slots).

The host always reads every byte of the transaction, even when a CRC is
wrong: a real host might reset at once, but here the device is scripted
and the schedule below is fixed.

### When everything happens

The device is scripted in advance and cannot react to the chip: it does
not watch the wire. So the sheet fixes when every low pulse of the chip's
happens.

Transactions are numbered in the order the host asks for them. Transaction
0's reset falls at cycle 2000 of the run. If a transaction's reset falls at
cycle T:

- its reset rises at cycle T + 5000 (it is 500 us long);
- if the device answers, the transaction's bit slots follow one another
  without a gap, every slot 760 cycles (76 us) long, slot 0 starting at
  cycle T + 10000 (500 us after the reset rises). Slot k's place is
  T + 10000 + 760k. The written bytes take the first slots, then the read
  bytes;
- the next transaction's reset falls at T + 10000 + 760n + 2000, where n is
  the number of slots (72 for a READ ROM, 8 x (134 - A) for a READ MEMORY
  from A; 0 if no device answered).

Timing limits, all checked on the chip's P0 output:

1. Every falling edge the chip makes (a reset or a slot) must be within
   +-3 cycles (+-300 ns) of its place, counted from cycle 0 of the run: an
   error must not add up. The reset's rising edge must also be within
   +-3 cycles of its place, T + 5000.
2. How long the chip holds P0 low, from the cycle it falls to the cycle it
   rises: a write 1 for 10 to 150 cycles (1 to 15 us); a write 0 for 600 to
   700 cycles (60 to 70 us); a read strobe for 10 to 130 cycles (1 to
   13 us). This is the chip's own output: in a read slot where the device
   answers 0, the wire stays low after the chip releases it, and that is
   the device's.
3. The chip pulls P0 low at no other time: one reset per transaction, one
   pulse per slot, none in the gaps, none during or around the presence
   pulse, none after the last transaction. After that P0 stays released
   until the run ends.

### The device

The test's BQ2022A, on P0:

- After a reset it answers, it starts its presence pulse 150 to 600 cycles
  (15 to 60 us) after the reset's place of rising (T + 5000) and holds it
  1000 to 2400 cycles (100 to 240 us). The two numbers vary from
  transaction to transaction within those limits. So the wire is certainly
  low from T + 5600 to T + 6150 when the device is there, and stays high
  through the whole gap when it is not. A transaction with no device has
  no slots: the chip makes the reset, then nothing until the next
  transaction's reset.
- In a read slot whose place is P, a 0 is the device pulling the wire low
  from cycle P + 5 until a cycle from P + 400 to P + 600 (40 to 60 us after
  the place). That end varies from bit to bit within those limits. A 1 is
  the device leaving the wire alone.
- It ignores the bits the chip writes: it answers the transaction the host
  word asked for, at the times above, whatever is on the wire.
- Its ROM, its memory and any CRC it sends may be anything. Sometimes the
  CRC is wrong: the ROM's CRC byte, the CRC of command and address, or the
  CRC of the memory bytes. Sometimes no device answers a reset; a later
  reset in the same run may find it.

The firmware must read every bit, the presence pulse included, from the P0
pin; nothing else carries them.

### The ranges, and why

TI allows more than this sheet uses. Every narrowing, with its reason:

- One slot length, 76 us (TI allows 60 to 120 us), and fixed places for
  every pulse: the scripted device cannot follow the chip. The decoder is
  set to the same bit time.
- The decoder tells a 0 from a 1 by a low longer than half a bit time
  (38 us) and reads a low longer than 1.2 bit times (91.2 us) as a reset
  or presence pulse. So the device's 0 lasts 40 to 60 us (TI: 17 to 60)
  and its presence pulse 100 to 240 us (TI: 60 to 240).
- A write 0 is at most 70 us (TI: 60 us up to the slot's length), so that
  the wire is high for at least 5 us before the next slot, as TI asks in
  memory commands.
- Only reading: READ ROM, and SKIP ROM then READ MEMORY with the field CRC,
  always read to the end of the memory. The BQ2022A's other commands
  (page CRC, status memory, writing) are not used; writing its EPROM needs
  a 12 V programming pulse this chip cannot give.

### An example

The host asks for a READ ROM, then a READ MEMORY from 0x7C. The device's
ROM is 09 3B A4 17 60 00 00 EE (family code 09h, serial number
3B A4 17 60 00 00, CRC EEh); its memory holds 0E 05 30 2F at 0x7C to 0x7F.

| What | Cycles | Bytes on the wire |
|---|---|---|
| transaction 0: reset | falls 2000, rises 7000 | |
| presence pulse (device) | here 7300 to 8800 | |
| write 33h | slots 0 to 7, places 12000 to 17320 | 33 |
| read ROM | slots 8 to 71, places 18080 to 65960 | 09 3B A4 17 60 00 00 EE |
| transaction 1: reset | falls 68720, rises 73720 | |
| presence pulse (device) | here 74020 to 75520 | |
| write CCh F0h 7Ch 00h | slots 0 to 31, places 78720 to 102280 | CC F0 7C 00 |
| read the command CRC | slots 32 to 39 | 76 |
| read the memory | slots 40 to 71 | 0E 05 30 2F |
| read the memory CRC | slots 72 to 79, places 133440 to 138760 | 6F |

Slot 9 of transaction 0 (place 18840) reads bit 1 of the family code 09h,
a 0: the chip's strobe falls at 18840 and lasts, say, 30 cycles; the device
pulls the wire low from 18845 until, say, 19340. Slot 8 (place 18080) reads
bit 0, a 1: only the chip's strobe is on the wire. A third transaction
would start at cycle 141520; this run is 143520 cycles.

The chip pushes 0x0009, 0x003B, 0x00A4, 0x0017, 0x0060, 0x0000, 0x0000,
0x8000, then 0x000E, 0x0005, 0x0030, 0x002F, 0x8000 (below).

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through thread 0's
TX FIFO (4 deep) and reads 16-bit words back from thread 0's RX FIFO. What
the words mean is fixed by this sheet:

- READ ROM: one word, 0x0100.
- READ MEMORY from address A (0x00 to 0x7F): one word, 0x0200 plus A.
- The words of one transaction follow those of the one before with nothing
  between them.
- For every transaction the firmware pushes, in this order:
  - if the device answered: one word per data byte read, the byte in bits
    7..0 and bits 15..8 zero, in the order the bytes came: for a READ ROM
    the family code and the 6 serial number bytes (7 words); for a READ
    MEMORY from A the 128 - A memory bytes. The CRC bytes are not pushed;
  - then one status word: 0x8000 plus
    - 1 if the first CRC of the transaction was wrong (the ROM's CRC byte
      in a READ ROM, the CRC of command and address in a READ MEMORY);
    - 2 if the CRC of the memory bytes was wrong (READ MEMORY only);
    - 4 if no device answered the reset. Then this status word, 0x8004,
      is the transaction's only word.

  A wrong CRC changes nothing else: the bytes are pushed as read.
- No other words. Thread 1, if you use it, gets no words from the host and
  must push none.

So the example arrives as the two words 0x0100, 0x027C. With every CRC
right the status word is 0x8000; a READ MEMORY whose two CRCs are both
wrong ends with 0x8003.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The resets, reading the presence pulse, the command bytes 33h, CCh and
F0h, the address high byte, every slot, reading the device's bits, putting
the bytes together, and computing and checking every CRC are the
firmware's: nothing in a word says where the wire changes or what a CRC
should be.

A run is 1 to 5 transactions, each either kind, with any address. The test
writes the run's words to one file, one per line, and the device's levels
to another, and runs `./pe_sim run sdq.s -tx FILE -stimulus FILE2 -cycles N`
followed by the arguments in `run_args.txt`, from reset, once for each
run. If the next transaction's reset would fall at cycle E after the last
one, N is E + 2000 (143520 in the example). The stimulus file has lines
`CYCLE HEX`, bit 0 of HEX being the device's level on P0 (1 where it does
not pull low) and the other bits 1; for the example it begins

    0 ff
    7300 fe
    8800 ff
    18845 fe
    19340 ff

In the simulator, the TX FIFO is refilled as soon as it has room, so you
do not need to worry about the host being slow. When the words have run
out, the chip must leave P0 released.

## What to hand in (all in this directory)

1. `sdq.s`: the program for thread 0.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`. It
   may hold any of `-config`, `-mode`, `-sampler`, `-bypass`, `-config1`
   and `-thread1 sdq_t1.s`, and no other flag; it must make P0
   open-drain. Not `-tx`, `-tx1`, `-stimulus`, `-inputs` or `-cycles`: the
   test gives those (when `-thread1` is used, `-tx1` is an empty file).
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.
4. Only if you use thread 1: `sdq_t1.s`, its program.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the wire the way the receiver above
would, measures where every edge falls, and compares the words you push
with what the device sent, on runs you have not seen.
