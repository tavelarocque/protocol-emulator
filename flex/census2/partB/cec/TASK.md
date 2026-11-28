# Task: HDMI-CEC initiator firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of HDMI-CEC and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that makes the chip an initiator on an HDMI-CEC bus:
Consumer Electronics Control, the one-wire bus over which a TV, a player
and an amplifier on HDMI send each other short messages ("standby", "I am
the active source", "what is your power status?"). The chip sends the
messages the host asks for, reads the acknowledgement of every block from
the line, tells the host what it read, and stops a message at a block that
is not acknowledged. The chip's core clock is 10 MHz: one cycle is 100 ns,
and the thread may run every cycle.

The receiver is a logic analyser's CEC decoder (sigrok's `cec`) together
with a test that checks the timing below. Everything you need to know is
here.

### The pin

| Pin | Signal | Mode | Driven by |
|---|---|---|---|
| P0 | the CEC line | open-drain (`-mode 0=od`) | the chip, and the follower in ACK bits |
| P1 to P7 | unused | input (the default) | nobody |

The mode in the table is required. The CEC line has a pull-up resistor:
when nobody pulls it low it is high, and it idles high. The chip writing 0
to P0 pulls the line low; writing 1 releases it. Reading P0 gives the
line's level, which is low while anyone pulls it low.

### Bits

Every bit on CEC is one low pulse followed by a high time, and the bit's
time is counted from its falling edge. The kind of bit is given by how long
the line is low. The HDMI specification gives each a nominal value and a
range; this sheet uses the nominal values (see "When every edge happens"):

| Bit | Low for | Falling edge to next falling edge | Specification's range |
|---|---|---|---|
| start bit | 3.7 ms (37,000 cycles) | 4.5 ms (45,000 cycles) | low 3.5 to 3.9 ms, period 4.3 to 4.7 ms |
| logical 0 | 1.5 ms (15,000 cycles) | 2.4 ms (24,000 cycles) | low 1.3 to 1.7 ms, period 2.05 to 2.75 ms |
| logical 1 | 0.6 ms (6,000 cycles) | 2.4 ms (24,000 cycles) | low 0.4 to 0.8 ms, period 2.05 to 2.75 ms |

A receiver reads a data bit by looking at the line 1.05 ms after its
falling edge (the specification allows 0.85 to 1.25 ms): low is 0, high
is 1.

### Messages and blocks

A message (a CEC frame) is a start bit followed by 1 to 16 blocks: first
the header block, then the data blocks (an opcode and its operands). Every
block is 10 bits, in this order:

1. 8 information bits, the byte most significant bit first.
2. EOM (end of message): 1 in the message's last block, 0 in every other.
3. ACK: the acknowledgement, which the initiator and the follower share
   (below).

The header block's byte holds the initiator's logical address in bits 7..4
and the destination's in bits 3..0. Destination 15 (0xF) is a broadcast,
to every device. Any other destination is a directed message, to one
device. The addresses are payload: the host gives the header block like
any other block. A message of the header block alone is a "polling
message", used to find out whether an address is taken.

### The acknowledgement

The initiator sends every ACK bit as a logical 1: it pulls the line low for
0.6 ms and releases it. A follower answers by holding the line low past
that, until 1.5 ms after the falling edge, which turns the bit into a
logical 0. The initiator reads the line at 1.05 ms after the falling edge,
as for any bit, and the level it reads is the ACK bit.

- In a directed message, the device addressed holds the line low to
  acknowledge the block. ACK read 0: the block is **accepted**. ACK read 1
  (nobody answered): the block **failed**.
- In a broadcast the sense is the other way round: a device that rejects
  the block holds the line low. ACK read 1: **accepted**. ACK read 0:
  **failed**.

Whether a message is a broadcast is decided by its header block's bits
3..0, and that holds for every block of the message, the header included.

When a block fails, the initiator stops that message: the ACK bit of the
failed block is the last bit it sends, and it sends nothing more of that
message (no further block, no repeat of the failed one). A real initiator
may then retry the message up to five times; in this task it does not: the
host sees which block failed (below) and decides. If every block is
accepted, the message ends with the ACK bit of the block whose EOM is 1.

This sheet narrows the protocol in four ways, because the test has one
initiator (the chip) and one scripted follower: no other device ever
starts a message, so the chip need not check that the line is free before
it sends and need not do arbitration (watching the header block for
another initiator); nobody signals an error by holding the line low for
3.6 ms; there are no retries; and the only times anyone but the chip pulls
the line low are the follower's ACK answers below. The chip must read the
line in every ACK bit; it need not read it at any other time.

### When every edge happens

The follower is scripted in advance and cannot react to the chip: it does
not watch the line. So the sheet fixes the place of every edge, in cycles
from cycle 0 of the run, and the chip must put each edge there.

Messages are numbered m = 0, 1, 2, ... in the order the host sends them.
Message m's start bit falls at its start place S(m); S(0) = 150,000
(15 ms, more than the 5 bit periods of free line the specification asks
before a new initiator's first message). From S = S(m):

- The start bit falls at S and rises at S + 37,000.
- Number the bits after the start bit j = 0, 1, 2, ...: bit j falls at
  S + 45,000 + 24,000 j. Block b (b = 0 for the header block) is bits
  j = 10b to 10b + 9: its 8 information bits, its EOM, its ACK.
- A bit that is a 0 rises 15,000 cycles after its fall, a 1 (every ACK bit
  included) 6,000 cycles after it. That rise is the chip's: in an ACK bit
  that a follower holds low, the chip still releases the line at its fall
  + 6,000, and the line rises when the follower lets go.
- If message m sends k blocks (all of them, or up to and including the one
  that failed), its last bit falls at S + 45,000 + 24,000 (10k - 1), and
  its last bit period ends 24,000 cycles later, at S + 45,000 + 240,000 k.
  The next message's start bit falls 7 bit periods (168,000 cycles, 16.8 ms)
  after that: S(m + 1) = S(m) + 45,000 + 240,000 k + 168,000. That gap is
  the specification's signal free time for an initiator that sends another
  message straight after its own.

Timing limits, all checked from the chip's P0 output (what `pe_sim`
prints in its `pins` lines, bit 0):

1. Every edge must be within +-200 cycles (+-20 us) of its place, counted
   from cycle 0 of the run: an error must not add up. This is far tighter
   than the specification's ranges, on purpose: the scripted follower
   answers at fixed places and cannot follow a drifting initiator, and the
   chip's clock is exact.
2. There are no other edges. P0 is released from cycle 0 until the first
   start bit, between messages, after a failed block, and after the last
   message until the run ends.

### The follower

In each ACK bit it answers (below), the follower pulls P0 low from 1,000
cycles (0.1 ms) after the place of that bit's falling edge until 15,000
cycles (1.5 ms) after it, then lets go. At all other times it leaves the
line to the pull-up. So a read of P0 from 8,500 to 12,500 cycles after the
place of an ACK bit's fall (0.85 to 1.25 ms) sees the line low if the
follower answered, and high if it did not. The firmware must read every
acknowledgement from P0; nothing else carries it.

The follower answers an ACK bit (holds it low) when the block is accepted
in a directed message, and when the block fails in a broadcast. The test
chooses, for every message, whether a block fails and which.

### An example

The host asks for one message: Playback Device 1 (address 4) tells the TV
(address 0) to go into standby. Its header block is 0x40 and its one data
block the opcode 0x36. The TV acknowledges both blocks.

| Bits | Falls at | Rises at | Value | Note |
|---|---|---|---|---|
| start bit | 150,000 | 187,000 | | |
| block 0, bits 7..0 (0x40) | 195,000 + 24,000 j, j = 0 to 7 | fall + 15,000 or + 6,000 | 0, 1, 0, 0, 0, 0, 0, 0 | j = 1 rises at 225,000 |
| block 0, EOM | 387,000 | 402,000 | 0 | more blocks follow |
| block 0, ACK | 411,000 | 417,000 (the chip) | read 0: accepted | the follower holds the line low from 412,000 to 426,000 |
| block 1, bits 7..0 (0x36) | 435,000 + 24,000 j, j = 0 to 7 | | 0, 0, 1, 1, 0, 1, 1, 0 | |
| block 1, EOM | 627,000 | 633,000 | 1 | the last block |
| block 1, ACK | 651,000 | 657,000 (the chip) | read 0: accepted | the follower holds the line low from 652,000 to 666,000 |

The message sent 2 blocks, so its last bit period ends at 150,000 + 45,000
+ 480,000 = 675,000, and a next message would start at 843,000.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and reads 16-bit words back from the RX FIFO. What the words mean
is fixed by this sheet:

- Each message is first one word, the number n of its blocks (1 to 16),
  then n words, one per block in the order the blocks go out, the header
  block first, each with the byte in bits 7..0 and bits 15..8 zero.
- The words of one message follow those of the message before with nothing
  between them.
- For every block the chip sends, the firmware pushes one word to the RX
  FIFO, after that block's ACK bit: 1 if the block was accepted, 0 if it
  failed (in the meaning above, broadcasts included). One word per block
  sent, in order, and no other words. So a message that stops at a failed
  block gives as many words as blocks it sent, the last of them 0.
- When a message stops at a failed block, the words of the blocks it did
  not send are still in the TX stream, before the next message's first
  word: the firmware must take them and send nothing of them.

So the example above arrives as the three words 0x0002, 0x0040, 0x0036,
and the firmware pushes 0x0001, 0x0001. A polling message to address 11
from address 3 that nobody answers is the words 0x0001, 0x003B, and the
firmware pushes 0x0000. A message 0x50, 0x7A, 0x55, 0xAA, 0x01 whose third
block fails is the words 0x0005, 0x0050, 0x007A, 0x0055, 0x00AA, 0x0001; the
chip sends three blocks (the third with EOM 0) and pushes 0x0001, 0x0001,
0x0000, and 0x00AA and 0x0001 are taken and dropped.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The start bit, every information bit, the EOM bits, the ACK bits, reading
and interpreting the acknowledgements, stopping at a failed block, dropping
the rest of its message, and the gaps between messages are the firmware's:
nothing in a word says what the line does or when.

A run is 1 to 4 messages, each of 1 to 16 blocks of any value, directed or
broadcast, with any block failing or none. The test writes the run's words
to one file, one per line, and the follower's levels to another, and runs
`./pe_sim run cec.s -tx FILE -stimulus FILE2 -cycles N` followed by the
arguments in `run_args.txt`, from reset, once for each run. N is the start
place a message after the last one would have, S(M) for a run of M
messages; for the example, N is 843,000. The stimulus file has lines
`CYCLE HEX`, bit k of HEX being the follower's level on Pk (1 where it does
not pull low); for the example it is

    0 ff
    412000 fe
    426000 ff
    652000 fe
    666000 ff

In the simulator, the TX FIFO is refilled as soon as it has room, so you
do not need to worry about the host being slow. When the words have run
out, the chip must leave P0 released.

## What to hand in (all in this directory)

1. `cec.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx`, `-stimulus` or `-cycles`: the test gives those.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the line the way the receiver above
would, measures where every edge falls, and compares the words you push
with the acknowledgements the follower gave, on runs you have not seen.
