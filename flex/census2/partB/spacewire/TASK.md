# Task: SpaceWire sender firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of SpaceWire and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for the sending half of a SpaceWire link (ECSS-E-ST-50-12C), the
point-to-point serial link used between spacecraft instruments and
computers. It drives the link's two signals, Data on pin P0 and Strobe on
pin P1, both push-pull, on thread 0, with the chip's core clock at 50 MHz
(one cycle = 20 ns; the thread may run every cycle). On a real link each
pin would feed an LVDS driver; here they are plain logic levels. The chip
only sends: nothing is received.

The receiver is a logic analyser's SpaceWire decoder (sigrok's
`spacewire`), and a check of every edge's timing. Everything you need to
know about them is here.

### Bits on the wire: data-strobe encoding

- The bit rate is 10 Mbit/s, the rate the standard has every link start
  at. One bit lasts 100 ns = 5 cycles.
- Data carries the bits themselves: Data is 1 for a 1 bit and 0 for a 0
  bit, for the whole bit.
- Strobe changes state at the start of a bit whenever Data does not, that
  is when the bit equals the one before it. So at the start of every bit
  exactly one of the two lines changes, never both and never neither.
- Before the first bit both lines are 0 (the standard's reset state), so
  the first bit counts as following a 0.

### Characters

The bits form characters, sent one after another with nothing between
them. Every character starts with a parity bit, then a data-control flag:

- A **data character** is 10 bits: the parity bit, the flag 0, then the 8
  bits of a byte, least significant bit first.
- A **control character** is 4 bits: the parity bit, the flag 1, then two
  bits, in the order sent: FCT `0 0`, EOP `0 1`, EEP `1 0`, ESC `1 1`. (The
  standard writes the control code as a number whose low bit is sent
  first: FCT 00, EOP 10, EEP 01, ESC 11.)
- A **NULL** is an ESC followed at once by an FCT: 8 bits.
- The **parity bit** of a character makes the number of ones odd among:
  that parity bit, the data-control flag right after it, and the data bits
  of the character before it (its 8 byte bits, or its 2 control bits; not
  its own parity bit or flag). For the first character after reset, which
  has none before it, this gives 0: the first NULL is `0 1 1 1 0 1 0 0`,
  and its first change is on Strobe.

So the parity of a character depends on the character before it and on
its own flag. ESC, FCT, EOP and EEP are characters in their own right: in
a NULL the FCT's parity bit covers the ESC's two control bits.

### What the link sends

- **Start.** A push-pull pin is high when the run begins, and both lines
  must be 0 before a link starts: P0 and P1 must both be driven low no
  later than cycle 100 of the run, and then stay low until the first bit.
  (The standard holds them low for 6.4 us and 12.8 us, 19.2 us in all,
  after reset.) The first bit's change must come no earlier than cycle
  1100 and no later than cycle 3000 of the run. The earliest is the
  standard's 19.2 us (960 cycles) counted from cycle 100, the latest the
  lines may go low, rounded up, so the lines are low for at least the
  standard's time even if they fall as late as cycle 100.
- **NULLs first.** The link begins with NULLs, at least 1 and at most 16,
  back to back, so the receiver can find the character boundaries.
- **Then the packets.** Each packet is its bytes as data characters, in
  order, then its end marker: EOP (end of packet) or EEP (error end of
  packet), as the host's words say. Packets follow each other with no
  break.
- **No NULL while there is something to send.** The standard sends a NULL
  only when it has nothing else to send. In this test every word is
  waiting before the run starts (see below), so from the first data
  character to the last packet's end marker the characters must come back
  to back, with no NULL, FCT or anything else between them.
- **Then NULLs, without end.** After the last packet's end marker the link
  sends NULLs, back to back, until the run ends. A SpaceWire line never
  falls silent while the link runs: the last change on the wire must come
  no more than 10 cycles before the end of the run.
- Every character obeys the parity rule above, the NULLs included.

This sheet narrows the protocol, and says why:

- No link initialisation handshake, no FCTs of the sender's own and no
  time-codes. The chip has no receiving half here, so it cannot hear the
  other end's NULLs, and holds no receive buffer to announce with FCTs;
  it sends as a link in its Run state that may send every packet at once.
  The only FCTs on the wire are the ones inside NULLs.
- The bit rate is fixed at 10 Mbit/s and stays there.

### Timing

- Counted from the first bit's change (at cycle t0), the change at the
  start of bit k belongs at cycle t0 + 5k. Every change must be within +-1
  cycle (20 ns) of its place. The limit is on the place, not on the
  spacing, so an error must not add up along the run.
- Two neighbouring changes must be at least 4 cycles (80 ns) apart.
- These limits are stricter than the standard, which leaves the exact
  rate to the link (10 Mbit/s plus or minus 1 when it starts) and limits
  skew and jitter at the receiver in nanoseconds. A fixed grid lets the
  test check every edge of the run exactly.
- Nothing else may change on P0 or P1: no glitch while they are low before
  the first bit, and nothing that is not a bit.

### An example

A link that sends one NULL, then a packet of the one byte 0xA5 ended by
EOP, then NULLs, puts these bits on the wire (the first bit at cycle t0,
each bit 5 cycles):

| Character | Bits, in order | Parity, and why | Data | Strobe |
|---|---|---|---|---|
| ESC | 0 1 1 1 | 0: first character, flag 1 | 0 1 1 1 | 1 1 0 1 |
| FCT | 0 1 0 0 | 0: ESC's bits 1 1, flag 1 | 0 1 0 0 | 1 1 1 0 |
| data 0xA5 | 1 0 1 0 1 0 0 1 0 1 | 1: FCT's bits 0 0, flag 0 | 1 0 1 0 1 0 0 1 0 1 | 0 0 0 0 0 0 1 1 1 1 |
| EOP | 0 1 0 1 | 0: 0xA5 has four ones, flag 1 | 0 1 0 1 | 1 1 1 1 |
| ESC | 1 1 1 1 | 1: EOP's bits 0 1, flag 1 | 1 1 1 1 | 0 1 0 1 |
| FCT | 0 1 0 0 | 0 | 0 1 0 0 | 1 1 1 0 |

and NULLs (`0 1 1 1 0 1 0 0`, each with parity 0, since an FCT's bits are
0 0 and an ESC's flag is 1) from then on. The Data and Strobe columns are
the levels of the two lines during each bit; both are 0 before the first.
The data character's 8 bits are 0xA5 = 1010 0101 written least
significant bit first: 1 0 1 0 0 1 0 1.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX
FIFO (4 deep) and can read 16-bit words back from the RX FIFO. What the
words mean is fixed by this sheet:

- One word per byte of a packet, in the order the bytes are to be sent,
  packet after packet, with nothing between packets.
- Bits 7..0 of the word are the byte.
- Bit 8 is 1 on the last byte of a packet that ends with EOP, and 0
  otherwise.
- Bit 9 is 1 on the last byte of a packet that ends with EEP, and 0
  otherwise. Bits 8 and 9 are never both 1.
- All other bits (15..10) are 0.

So the packets 0x12 0x34 (ended by EOP) and 0x56 (ended by EEP) arrive as
the three words 0x0012, 0x0134, 0x0256. A packet of one byte is one word,
with bit 8 or bit 9 set.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The parity bits, the data-control flags, the order of the bits, the end
markers' bits, the NULLs and every change of Data and Strobe are the
firmware's: nothing in a word says what the lines do.

A run is 1 to 6 packets, each of 1 to 64 bytes of any value. The test
writes the run's words to a file, one per line, and runs
`./pe_sim run spacewire.s -tx FILE -cycles N` followed by the arguments in
`run_args.txt`, from reset, once for each run. N is 3000, plus 5 cycles
for each bit of 16 NULLs and of the run's own characters, plus 2000. In
the simulator, the TX FIFO is refilled as soon as it has room, so the host
is never slow: every word is waiting from the start, and the words run
out only after the last one. When they have run out, the chip must go on
sending NULLs until the run ends.

## What to hand in (all in this directory)

1. `spacewire.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx` or `-cycles`: the test gives those. It must make P0 and P1
   push-pull (`-mode 0=pp -mode 1=pp`).
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the two lines the way the receiver
above would, and measures where every change falls, on packets you have
not seen.
