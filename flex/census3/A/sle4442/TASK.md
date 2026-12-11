# Task: SLE 4442 memory card reader firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of SLE 4442 memory
  cards and of similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that makes the chip the reader (the interface device) of an
SLE 4442 memory card: the contact chip card with 256 bytes of EEPROM, a
32-bit protection memory and a 3-byte security code, used in prepaid,
loyalty and access cards. The chip resets the card and reads its
Answer-to-Reset, and runs the card's three read commands, as the host asks,
handing every byte the card sends to the host microcontroller. The chip's
core clock is 10 MHz: one cycle is 100 ns, and the threads may run every
cycle.

The receiver is a logic analyser's SLE 44xx decoder together with a test
that checks the timing below. Everything you need to know is here; the
protocol facts are from the card's data sheet (Siemens SLE 4432/4442,
07.95).

### Pins

| Pin | Signal | Mode | Driven by |
|---|---|---|---|
| P0 | RST, the card's reset | push-pull (`-mode 0=pp`) | chip |
| P1 | CLK, the card's clock | push-pull (`-mode 1=pp`) | chip |
| P2 | I/O, the data line | open-drain (`-mode 2=od`) | chip and card, in turn |
| P3 to P7 | unused | yours to choose; the test ignores them and holds their inputs at 1 | nobody |

The modes of P0 to P2 are required. I/O has a pull-up resistor: when
nobody pulls it low it reads 1. The chip writing 1 to I/O releases it;
writing 0 pulls it low. The card's I/O output is open-drain too. A "clock
pulse" is CLK rising, staying high, and falling.

In this sheet an edge "at cycle c" means what `pe_sim` prints: the `pins`
line that first shows the new level has cycle c.

### The card's protocol

All bytes go least significant bit first. The card puts every bit it sends
on I/O shortly after a falling edge (of CLK, or of RST for the first bit
of the Answer-to-Reset) and holds it until shortly after the next falling
edge of CLK; the reader reads it while CLK is high. A bit of the reader's
is taken by the card at the rising edge of CLK.

- **Reset and Answer-to-Reset (ATR).** RST rises, CLK gives one pulse while
  RST is high, CLK falls, then RST falls. The card puts bit 0 of the ATR on
  I/O just after RST falls, and bits 1 to 31 just after the falling edges
  of the next 31 clock pulses. The 33rd pulse (counting the one during
  RST) ends the ATR: its falling edge releases I/O. So after the reset
  pulse come 32 clock pulses, and bit k of the ATR is valid while the
  (k+1)-th of them is high. The ATR is the first four bytes of the card's
  main memory (bytes 0 to 3), in that order.
- **A command.** A start condition (I/O falls while CLK is high), then 24
  bits, one per clock pulse: the control byte, the address byte, the data
  byte, each least significant bit first; the reader changes I/O only
  while CLK is low. Then one more pulse, during which the stop condition
  happens: I/O is low when CLK rises, and rises while CLK is high.
- **The read commands.** After the stop the card sends n bytes, and the
  reader gives 8n + 1 more clock pulses. The card puts its bit 0 on I/O
  just after the stop pulse's falling edge, and bit j just after the
  falling edge of the j-th of these pulses, so bit j is valid while the
  (j+1)-th is high. The falling edge of the last one, pulse 8n + 1,
  releases I/O.

| Command | Control byte | Address byte | Data byte | The card sends |
|---|---|---|---|---|
| Read Main Memory | 0x30 | N, 0 to 255 | no effect | bytes N to 255 of the main memory: n = 256 - N bytes |
| Read Protection Memory | 0x34 | no effect | no effect | 4 bytes: protection bits 0 to 31, bit 0 first |
| Read Security Memory | 0x31 | no effect | no effect | 4 bytes: the error counter, then the 3 reference bytes, which read as 0x00 until the security code has been verified |

"No effect" bytes are ignored by the card, but they are sent: the reader
puts on the line exactly the bytes the host gives. The firmware must not
rely on any byte the card sends having a particular value.

The data sheet's timing for the reader (its AC characteristics): CLK 7 to
50 kHz, high at least 9 us and low at least 9 us; CLK rises at least 4 us
after RST rises, RST falls at least 4 us after CLK falls, RST is high at
least 20 us, and the next CLK rise is at least 4 us after RST falls; a bit
of the reader's is on I/O at least 1 us before CLK rises and held at least
1 us after CLK falls; for a start condition I/O has been high at least
10 us, falls at least 4 us after CLK rises and at least 4 us before CLK
falls; for a stop condition I/O rises at least 4 us after CLK rises. The
card's output is valid within 2.5 us of the falling edge before it. The
schedule and limits below meet all of these.

### What this sheet leaves out, and why

- The four commands that write the card (Update Main Memory, Write
  Protection Memory, Update Security Memory, Compare Verification Data)
  and the processing mode that follows them, and the break (RST raised to
  abort an operation). The chip's role here is the reader; reading the
  card needs none of them.
- The clock is fixed at 40 kHz, inside the card's 7 to 50 kHz, and every
  edge has a fixed place (below). The card is scripted in advance and
  cannot follow the chip's clock, so the sheet fixes when every pulse
  happens. For the same reason every edge must be within 0.5 us of its
  place, much stricter than the data sheet asks.
- The stop condition's rise must also come at least 4 us before CLK falls,
  where the data sheet gives no figure, so the card can tell it from a
  change made while CLK is low.

### When everything happens

Time is divided into slots of 250 cycles (25 us), numbered s = 0, 1, 2,
...; slot s starts at cycle 2000 + 250s. Every clock pulse except the
reset pulse rises at the start of its slot and falls 125 cycles (12.5 us)
later; those are its edges' places. The operations the host asks for take
consecutive slots, in the host's order, the first starting in slot 0:

- **A reset** starting in slot s, which begins at cycle t: RST rises at t,
  CLK rises at t + 60 and falls at t + 185, RST falls at t + 250. The 32
  clock pulses of the ATR take slots s + 2 to s + 33. Slot s + 34 is idle
  (no pulse), and the next operation starts in slot s + 35.
- **A read command** whose card sends n bytes, starting in slot s: the
  start condition's pulse in slot s, the 24 bit pulses in slots s + 1 to
  s + 24, the stop pulse in slot s + 25, the 8n + 1 pulses after it in
  slots s + 26 to s + 26 + 8n. Slot s + 27 + 8n is idle, and the next
  operation starts in slot s + 28 + 8n.

Limits, all checked:

1. Every edge of RST and CLK is within +-5 cycles (+-500 ns) of its place,
   counted from cycle 0 of the run: an error must not add up.
2. The start of the run. The outputs reset to 1, so RST and CLK are high at
   cycle 0. The chip must drive both low no later than cycle 100, in
   either order (the card takes this as a break, which does no harm), and
   keep them low until slot 0.
3. RST and CLK have no other edges: exactly the scheduled ones. After the
   last operation they stay low until the run ends.
4. The chip's I/O output (bit 2 of `pe_sim`'s `pins` lines), measured from
   the edges CLK actually has:
   - In a start condition's pulse, rising at cycle R and falling at F: it
     is 1 from R - 10 to R + 39, falls once at a cycle from R + 40 to
     F - 40, and is 0 from F - 40 to F + 10.
   - In each bit pulse: it is the bit from R - 10 to F + 10, both
     included (1 us of setup and of hold). It may change only between
     F + 11 of one pulse and R - 11 of the next.
   - In the stop pulse: it is 0 from R - 10 to R + 39, rises once at a
     cycle from R + 40 to F - 40, and is 1 from F - 40 on.
   - Everywhere else (before the first operation, during a reset and the
     ATR, during the card's bytes and the pulse after them, in the idle
     slots, after the last operation) it is 1, so that the card can drive
     the line.

### The card

The card is scripted: the test writes its levels in advance and plays
them in with `-stimulus`, and it cannot react to anything the chip does.
For each run it has a fixed output delay d, from 10 to 20 cycles (1.0 to
2.0 us), the same all through the run and different between runs. It
drives I/O with each of its bits from d cycles after the place of the
falling edge that starts the bit (RST's fall for ATR bit 0, otherwise the
CLK pulse's fall) to d cycles after the place of the falling edge that ends
it, exactly as in "The card's protocol" above, and leaves I/O to the
pull-up at all other times. The firmware must read every byte the card
sends from the I/O pin; nothing else carries it.

### An example

The host asks for a reset, then Read Main Memory from 0xFC. The card's
ATR is A2 13 10 91, its bytes 0xFC to 0xFF are 5A 0F C3 81, and d is 20.

| Slots | Cycles (rise, fall) | What |
|---|---|---|
| 0, 1 | RST up 2000, CLK up 2060, CLK down 2185, RST down 2250 | the reset pulse |
| 2 to 33 | 2500 + 250k, 2625 + 250k (k = 0 to 31) | the 32 ATR pulses; ATR bit k valid in the pulse of slot k + 2 |
| 34 | none | idle |
| 35 | 10750, 10875 | start condition (I/O falls between 10790 and 10835) |
| 36 to 43 | from 11000, 11125 | control byte 0x30: bits 0, 0, 0, 0, 1, 1, 0, 0 |
| 44 to 51 | from 13000, 13125 | address byte 0xFC: bits 0, 0, 1, 1, 1, 1, 1, 1 |
| 52 to 59 | from 15000, 15125 | data byte 0x00: eight 0 bits |
| 60 | 17000, 17125 | stop (I/O low at 16990, rises between 17040 and 17085) |
| 61 to 92 | 17250 + 250j, 17375 + 250j (j = 0 to 31) | the card's 4 bytes; bit j valid in the pulse of slot 61 + j |
| 93 | 25250, 25375 | the last pulse: its fall releases I/O |
| 94 | none | idle |

The next operation would start in slot 95, at cycle 25750. ATR bit 0 (the
lowest bit of 0xA2, a 0) is on I/O from cycle 2270 (20 cycles after RST's
place) until 2645, 20 cycles after the fall of the first ATR pulse; the
card's first data bit (the lowest bit of 0x5A, a 0) is on I/O from 17145,
20 cycles after the stop pulse's fall.

### The host interface

The host (a microcontroller) feeds thread 0's TX FIFO (4 deep) with
16-bit words and reads 16-bit words back from the RX FIFO. What the words
mean is fixed by this sheet:

- A reset and Answer-to-Reset: one word, 0x0100.
- A read command: two words. First 0x0200 plus the control byte (0x0230,
  0x0231 or 0x0234). Then one word with the address byte in bits 7..0 and
  the data byte in bits 15..8.
- The words of one operation follow those of the one before with nothing
  between them.
- For every byte the card sends (the 4 ATR bytes of a reset, the n bytes
  of a read command), the firmware pushes one word to the host: the byte
  in bits 7..0, bits 15..8 zero. One word per byte, in the order the card
  sent them, and no other words. All of them come from the RX FIFO of one
  thread, thread 0 or thread 1, not both.

So the example above arrives as the three words 0x0100, 0x0230, 0x00FC,
and the firmware pushes 0x00A2, 0x0013, 0x0010, 0x0091, 0x005A, 0x000F,
0x00C3, 0x0081.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The reset pulse, the clock pulses, the start and stop conditions, every
bit of every byte, how many bytes the card will send (256 - N for Read
Main Memory from N, 4 for the other two), the pulse that ends each read,
the idle slots, releasing and reading I/O and putting the bytes together
are the firmware's: nothing in a word says what a line does or when.

A run is 1 to 6 operations, each a reset or any of the three read
commands, in any order (a run need not begin with a reset), with any
address and "no effect" bytes, on a card holding any bytes. The test
writes the run's words to one file, one per line, and the card's levels to
another, and runs `./pe_sim run sle4442.s -tx FILE -stimulus FILE2
-cycles N` followed by the arguments in `run_args.txt`, from reset, once
for each run. If the slot in which another operation would start is S,
then N is 2000 + 250 S + 1000; for the example, S is 95 and N is 26750.
The stimulus file has lines `CYCLE HEX`, bit k of HEX being the level the
card leaves on Pk (1 where it does not pull low); for the example it is

    0 ff
    2270 fb
    2645 ff
    2895 fb
    3645 ff
    3895 fb
    4145 ff
    4895 fb
    5395 ff
    5645 fb
    7395 ff
    7645 fb
    8395 ff
    8645 fb
    9395 ff
    9645 fb
    10145 ff
    17145 fb
    17395 ff
    17645 fb
    17895 ff
    18395 fb
    18645 ff
    18895 fb
    19145 ff
    20145 fb
    21145 ff
    21645 fb
    22645 ff
    23395 fb
    24895 ff

The test gives no `-tx1`: if you use thread 1, it receives no words. In
the simulator, the TX FIFO is refilled as soon as it has room and the RX
FIFO is read as soon as a word arrives, so you do not need to worry about
the host being slow. When the words have run out, the chip must leave RST
and CLK low and I/O released.

## What to hand in (all in this directory)

1. `sle4442.s`: the program for thread 0.
2. `sle4442_t1.s`, only if you use thread 1: its program.
3. `run_args.txt`: one line with the extra arguments for `pe_sim run`, any
   of `-config`, `-mode`, `-sampler`, `-bypass`, `-config1` and
   `-thread1 sle4442_t1.s`, and no other flag. Not `-tx`, `-tx1`,
   `-stimulus`, `-inputs` or `-cycles`: the test gives those.
4. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the lines the way the receiver
above would, measures where every edge falls, and compares the words you
push with the bytes the card sent, on runs you have not seen.
