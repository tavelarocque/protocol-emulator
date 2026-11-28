# Task: DMX512 transmitter firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of DMX512, UARTs and
  of similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for a DMX512 lighting controller's output: the chip drives the
data input of an EIA-485 line driver, which puts the DMX512 signal on the
cable to dimmers and fixtures. The data line is pin P0 (push-pull), on
thread 0, with the chip's core clock at 50 MHz (one cycle = 20 ns; the
thread may run every cycle). P0 high is a mark (logic 1, the line's idle
level), P0 low is a space (logic 0). The chip only transmits: nothing is
received.

The protocol is DMX512-A (ANSI E1.11). The test reads the line with a logic
analyser's DMX512 decoder (sigrok's `dmx512`) and also measures every edge
itself. Everything you need to know is here.

- The bit rate is 250 kbit/s. One bit lasts 4 us = 200 cycles.
- A packet is, in this order:
  1. A BREAK: the line low.
  2. A MARK AFTER BREAK (MAB): the line high.
  3. Slot 0, the start code, then slots 1 to n, the data, with n from 0
     to 512 (a packet may be the start code alone). Every slot is sent the
     same way, the start code included. The start code is any byte the
     host gives (0x00 for dimmer levels; the standard defines others).
- A slot is 11 bits, 44 us = 2200 cycles, like an asynchronous serial
  character with no parity: one start bit (low), the 8 bits of the byte,
  least significant bit first (a 1 is high, a 0 is low), then two stop
  bits (high).
- Between two slots of a packet the line may stay high for a while after
  the second stop bit: the MARK TIME BETWEEN FRAMES (MTBF). After the last
  slot of a packet it stays high until the next packet's BREAK: the MARK
  BEFORE BREAK (MBB).
- The limits, all measured on the actual edges of P0:

| What | From | To | Limit |
|---|---|---|---|
| BREAK | the fall that starts it | the next rise | 4,600 to 50,000 cycles (92 us to 1 ms) |
| MAB | the end of the BREAK | the fall of slot 0's start bit | 600 to 50,000 cycles (12 us to 1 ms) |
| a slot's edges | its start bit's fall | each edge in the slot | the ideal place, within 4 cycles either way (below) |
| the next fall after a slot | its start bit's fall | the next fall on the line | at least 2,204 cycles (both stop bits, and 4 cycles more) |
| MTBF | the end of a slot's second stop bit | the next slot's start bit | 4 to 5,000 cycles (80 ns to 100 us) |
| MBB | the end of a packet's last slot | the next BREAK's fall | 4 to 100,000 cycles (80 ns to 2 ms) |
| BREAK to BREAK | the fall that starts one BREAK | the fall that starts the next | at least 60,200 cycles (1204 us) |
| the start of the run | cycle 0 | the first BREAK's fall | at most 50,000 cycles (1 ms) |

- Slot timing. Counting the start bit as bit 0 of the slot and the stop
  bits as bits 9 and 10, bit k ideally lasts from 200k to 200k + 200
  cycles after the slot's start-bit fall. Every edge inside a slot (a
  change between two neighbouring bits of different levels) must be within
  4 cycles (80 ns) either way of 200k, where k is the bit it begins. The
  limit is on the place, counted from that slot's own start-bit fall, not
  on the spacing, so an error must not add up along a slot. Each slot's
  start-bit fall starts the count again.
- The end of the slot: the line is high from the first stop bit until the
  next fall, and that fall (the next slot's start bit, or the next BREAK)
  may come no earlier than 2,204 cycles after the slot's start-bit fall:
  two whole stop bits, then at least 4 cycles of mark. The MTBF is the
  next start-bit fall's time after the slot's start-bit fall, less 2,200,
  so that fall comes 2,204 to 7,200 cycles after the slot's own; the MBB
  likewise for the next BREAK, 2,204 to 102,200 cycles after the last
  slot's start-bit fall.
- BREAK to BREAK is a minimum of the standard: a short packet must be
  padded, with a longer BREAK, MAB, MTBF or MBB, each within its own
  limit, so that the next BREAK starts no earlier than 60,200 cycles after
  the one before. Which ones you lengthen is yours to choose.
- The start of the run. A push-pull pin is high when the run begins: that
  is the idle mark, and it is where the line must stay until the first
  BREAK. The first BREAK must begin no later than cycle 50,000.
- After the last packet the line stays high; nothing may move it. Any
  stray edge, between packets or after the last one, is a fault, and so
  is a pulse of any length that is not part of the packets above.

Where this sheet is narrower or stricter than ANSI E1.11, and why:

- E1.11 allows a bit time of 3.92 to 4.08 us, a rate error of up to 2
  percent, which adds up along a slot to as much as 0.8 us at its last
  bit. The chip's clock is exact and a program's timing is counted in
  cycles, so there is no rate error to allow for: the 4 cycles of slack are
  for the program's own structure, and no error may add up.
- E1.11 allows an MTBF and an MBB of 0. Here each must be at least 4
  cycles (80 ns). The decoder that judges this test ends the second stop
  bit in the one sample exactly 2,200 cycles after the start-bit fall and
  takes the line's level there as the mark that follows, so a line that
  falls in that cycle is misread (the next start bit is taken for mark and
  the decoder loses its place); 4 cycles is the same slack the edges have.
- E1.11 allows a BREAK of any length from 92 us, and an MAB, MTBF and MBB
  of up to just under 1 s. The upper limits here (1 ms, 1 ms, 100 us and
  2 ms) are this test's, so that it knows how long to run.

An example. One packet, start code 0x00, then the slots 0x01 and 0xC3.
0x01 is sent as the bits 1, 0, 0, 0, 0, 0, 0, 0 and 0xC3 as 1, 1, 0, 0,
0, 0, 1, 1. With one legal choice of lengths (a BREAK of 176 us = 8,800
cycles, an MAB of 16 us = 800 cycles, every MTBF 4 us = 200 cycles), its
edges, in cycles after the BREAK's fall, are:

| Part | Edges at | Why |
|---|---|---|
| BREAK | 0 (fall), 8800 (rise) | low for 8,800 cycles |
| MAB | 9600 (fall) | high for 800 cycles; the fall is slot 0's start bit |
| slot 0, 0x00 | 11400 (rise) | start bit and 8 zero bits are all low; the rise is the first stop bit, 1800 after 9600 |
| slot 1, 0x01 | 12000 (fall), 12200 (rise), 12400 (fall), 13800 (rise) | start bit at 9600 + 2200 + 200; bit 0 is 1; bits 1 to 7 are 0; stop bits |
| slot 2, 0xC3 | 14400 (fall), 14600 (rise), 15000 (fall), 15800 (rise) | bits 0 and 1 are 1, bits 2 to 5 are 0, bits 6 and 7 are 1 |

That is 12 edges. The last slot's second stop bit ends at cycle 16,600,
and the line stays high from 15,800; the next BREAK may then begin at
cycle 60,200 at the earliest (BREAK to BREAK), here an MBB of 43,600
cycles.

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and can read 16-bit words back from the RX FIFO. What the words
mean is fixed by this sheet:

- One word per byte of a packet, in the order the bytes are to be sent:
  first the start code, then the data slots in order, packet after packet,
  with nothing between packets.
- Bits 7..0 of the word are the byte.
- Bit 8 is 1 on the last byte of a packet and 0 otherwise.
- All other bits (15..9) are 0.

So the packets (start code 0x00; slots 0x01, 0xC3) and (start code 0x17;
slot 0x41) arrive as the five words 0x0000, 0x0001, 0x01C3, 0x0017,
0x0141. Only the last word of a packet has bit 8 set; a packet that is
the start code alone is one word, with bit 8 set.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The BREAK, the MAB, the start and stop bits, the MTBF, the MBB and the
padding of short packets are the firmware's: nothing in a word says where
the line changes.

A run is 1 to 5 packets, each a start code and 0 to 512 data slots of any
value. The test writes the run's words to a file, one per line, and runs
`./pe_sim run dmx512.s -tx FILE -cycles N` followed by the arguments in
`run_args.txt`, from reset, once for each run. N is 50,000, plus, for each
packet, 200,000 and 7,200 for each of its bytes (start code included). The
test checks that `run_args.txt` makes P0 push-pull. In the simulator, the
TX FIFO is refilled as soon as it has room, so you do not need to worry
about the host being slow. When the words have run out, the chip must
leave the line high.

## What to hand in (all in this directory)

1. `dmx512.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx` or `-cycles`: the test gives those.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the pin waveform the way the
receiver above would, and measures where every edge falls, on packets you
have not seen.
