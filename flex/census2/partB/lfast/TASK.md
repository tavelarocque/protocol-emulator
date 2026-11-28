# Task: NXP LFAST with SIPI sender firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of LFAST, SIPI and
  of similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that sends SIPI frames over an LFAST link, the inter-processor
link of NXP's MPC57xx microcontrollers (together called Zipwire), on pin P0
(push-pull), on thread 0, with the chip's core clock at 50 MHz (one cycle
= 20 ns; the thread may run every cycle). The chip is the initiator's
transmitter: it only sends. Nothing is received, and the answers a SIPI
target sends back on its own line are not part of this task.

LFAST is really a differential (LVDS) pair. Here it is one single-ended
line, P0, standing for the positive wire TXP: P0 high is a logic 1, P0 low
a logic 0. The receiver is a logic analyser's LFAST decoder with its SIPI
decoder stacked on top (sigrok's `lfast` and `sipi`). Everything you need
to know about them is here.

### The line

- LFAST's low-speed mode, 5 Mbit/s: one bit lasts 200 ns = 10 cycles.
- NRZ: during a bit the line holds the bit's level for the whole bit. There
  is no other line coding, no stuffing and no start or stop bit. Every field
  is sent most significant bit first.
- The line idles low (0). Between frames it stays low.

### An LFAST frame

A frame is these fields, back to back, with no break and no gap:

1. **Sync pattern**, 16 bits: 0xA84B, that is 1010 1000 0100 1011. Its
   first bit is a 1, so every frame begins with a rise of the idle line.
   That rise is the frame's time zero: bit k of the frame (the first sync
   bit is bit 0) lasts from cycle 10k to cycle 10k + 10 after it.
2. **LFAST header**, 8 bits:
   - bits 7..5, the payload size code: 001 for a 4-byte payload, 010 for
     8 bytes, 011 for 12 bytes, 111 for 36 bytes;
   - bits 4..1, the logical channel type: always 0100 here (data channel A,
     the channel that carries SIPI frames);
   - bit 0, CTS (clear to send): always 0 here.
   So the header is 0x28, 0x48, 0x68 or 0xE8, chosen by the length of the
   SIPI frame that follows.
3. **LFAST payload**: one SIPI frame (below), 4, 8, 12 or 36 bytes.
4. **Sleep bit**, 1 bit: always 0 here (no request for LVDS sleep mode).

After the sleep bit the line is low and stays low. So the frame's last
change is a fall: at the end of the last CRC bit if that bit is a 1,
otherwise earlier.

### A SIPI frame

A SIPI frame is its header, then an address, then data, then a CRC, each
part present or not according to the command:

- **SIPI header**, 16 bits:
  - bits 15..13, the transaction tag (0 to 7);
  - bits 12..8, the command code (below);
  - bits 7..4, reserved, 0;
  - bits 3..1, the channel number (0 to 3 here, so bit 3 is 0);
  - bit 0, reserved, 0.
- **Address**, 32 bits, if the command has one: most significant byte
  first (and, as everywhere, most significant bit first).
- **Data**, 32 bits or 32 bytes, if the command has it: most significant
  byte first.
- **CRC**, 16 bits: CRC-16 with the polynomial x^16 + x^12 + x^5 + 1
  (0x1021), starting from 0xFFFF, the bits taken most significant bit first,
  no reflection and no final inversion (the CRC called CRC-16/CCITT-FALSE:
  for the ASCII bytes `123456789` it is 0x29B1). It is computed over the SIPI
  header and everything after it up to the CRC: not over the sync pattern,
  the LFAST header or the sleep bit. It is sent most significant bit first.

The commands this task uses are the initiator's requests, all nine of them:

| Code | Command | Address | Data | SIPI frame | LFAST header |
|---|---|---|---|---|---|
| 0x00 | Read byte | 4 bytes | none | 8 bytes | 0x48 |
| 0x01 | Read 2 bytes | 4 bytes | none | 8 bytes | 0x48 |
| 0x02 | Read 4 bytes | 4 bytes | none | 8 bytes | 0x48 |
| 0x04 | Write byte with ACK | 4 bytes | 4 bytes | 12 bytes | 0x68 |
| 0x05 | Write 2 bytes with ACK | 4 bytes | 4 bytes | 12 bytes | 0x68 |
| 0x06 | Write 4 bytes with ACK | 4 bytes | 4 bytes | 12 bytes | 0x68 |
| 0x0C | Trigger with ACK | none | none | 4 bytes | 0x28 |
| 0x12 | Read 4-byte JTAG ID | none | none | 4 bytes | 0x28 |
| 0x17 | Stream 32 bytes with ACK | none | 32 bytes | 36 bytes | 0xE8 |

A write always carries 4 data bytes, whatever its width. A streaming write
carries no address (the target holds it), only its 32 data bytes.

### Timing

- Every bit lasts exactly 10 cycles. Every change of P0 inside a frame must
  be within +-1 cycle (20 ns) of its ideal place, counted from that frame's
  first rise: 10k cycles after it for a change at the start of bit k. The
  limit is on the place, not on the spacing, so an error must not add up
  along a frame.
- The frame's first bit, from its first rise to the fall that follows it,
  must last exactly 10 cycles. This is stricter than the rest, and it is
  this sheet's rule: the receiver here learns the bit time from that first
  bit and times every later bit by it. (A real LFAST receiver runs from the
  same reference clock as the sender, so the bit rate is exact either way.)
- Between frames the line stays low, with no change, for at least 200 cycles
  (4 us, 20 bit times) and at most 2000 cycles (40 us), measured from the end
  of one frame's sleep bit to the next frame's first rise. The lower limit
  is how the receiver finds the end of a frame; the upper one lets the test
  know how long to run. Neither comes from the LFAST specification, which
  leaves the idle time to the system.
- The start of the run. A push-pull pin is high when the run begins. P0
  must be driven low no later than cycle 100 of the run, and then stay low
  until the first frame. The first frame's first rise must come no earlier
  than cycle 200 and no later than cycle 5000 of the run.
- After the last frame the line stays low; nothing may move it. Any stray
  change, before the first frame, between frames or after the last one, is
  a fault.

### What is left out, and why

- Only the low-speed mode. LFAST's high speed, 320 Mbit/s, is far beyond a
  chip clocked at 50 MHz.
- No LFAST interface-control frames (PING, the switch of speed, the clock
  multiplier start). They are the link's start-up handshake and need the
  other side's answers, which this sender does not read. The link here is
  taken as already up, at 5 Mbit/s.
- No target frames (ACK, NACK, read answer): a target sends those, on the
  other line.
- The sleep bit is always 0 and CTS always 0: the chip never asks the
  receiver to put its LVDS to sleep, and it receives nothing, so it has no
  flow control to signal.
- The test never sends a "Read byte" (0x00) or a "Read 2 bytes" (0x01)
  with tag 0. Such a frame is valid, and your firmware need not treat it
  differently, but the receiver here cannot read it: from the LFAST
  header's last 1 to the next 1 there are ten or more equal bits, and the
  receiver gives up waiting for the end of the header after nine.

### An example

The two frames: a "Write 4 bytes with ACK", tag 5, channel 2, address
0x00034A5C, data 0x13579BDF; and a "Read 4-byte JTAG ID", tag 0, channel 3.

The first frame's SIPI bytes are A6 04 (the SIPI header: tag 101, command
00110, then 0000, channel 010, 0), 00 03 4A 5C (the address), 13 57 9B DF
(the data), and its CRC is 0xDC7F, sent as DC 7F. The LFAST payload is
those 12 bytes, so the LFAST header is 0x68. The frame is 16 + 8 + 96 + 1 =
121 bits, 1210 cycles.

The second frame's SIPI bytes are 12 06, its CRC is 0x18D8, and its LFAST
header is 0x28. It is the 57 bits

    1010100001001011  00101000  00010010 00000110  00011000 11011000  0
    sync 0xA84B       hdr 0x28  SIPI header 0x1206 CRC 0x18D8         sleep

and P0 changes at these cycles after the frame's first rise, 28 changes,
the first a rise and the last a fall:

    0, 10, 20, 30, 40, 50, 90, 100, 120, 130, 140, 160, 180, 190, 200, 210,
    270, 280, 300, 310, 370, 390, 430, 450, 480, 500, 510, 530

The frame ends at cycle 570 (the end of its sleep bit), so the next frame
may start at cycle 770 at the earliest.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and can read 16-bit words back from the RX FIFO. What the words
mean is fixed by this sheet. Each SIPI frame is a group of words, groups
back to back, with nothing between them:

1. **The command word**, always first:
   - bits 4..0, the command code (one of the nine above);
   - bits 7..5, the transaction tag (0 to 7);
   - bits 9..8, the channel number (0 to 3);
   - bits 15..10, 0.
2. Then, by the command:
   - a read (0x00, 0x01, 0x02): two words, the address's high 16 bits,
     then its low 16 bits;
   - a write (0x04, 0x05, 0x06): four words, the address's high 16 bits, its
     low 16 bits, the data's high 16 bits, its low 16 bits;
   - a trigger (0x0C) or a JTAG ID request (0x12): no more words;
   - a streaming write (0x17): sixteen words, the 32 data bytes in order,
     two to a word, the earlier byte in bits 15..8.

So the example's two frames arrive as the six words 0x02A6, 0x0003,
0x4A5C, 0x1357, 0x9BDF, 0x0312. Nothing in the words says how long a frame
is: the firmware knows it from the command.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The sync pattern, the LFAST header, the reserved bits and the placing of
the channel in the SIPI header, the CRC, the sleep bit, the return to low
and the gaps between frames are the firmware's.

A run is 1 to 6 frames, each with any command of the nine and any tag,
channel, address and data. The test writes the run's words to a file, one
per line, and runs `./pe_sim run lfast.s -tx FILE -cycles N` followed by
the arguments in `run_args.txt`, from reset, once for each run. N is 5000,
plus, for each frame, its own length in cycles and 2000. In the simulator,
the TX FIFO is refilled as soon as it has room, so you do not need to worry
about the host being slow. When the words have run out, the chip must leave
the line low.

## What to hand in (all in this directory)

1. `lfast.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx` or `-cycles`: the test gives those. It must make P0 push-pull
   (`-mode 0=pp`).
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the pin waveform the way the
receiver above would, and measures where every change falls, on frames
you have not seen.
