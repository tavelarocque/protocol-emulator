# Task: PJON over PJDL sender firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of PJON, PJDL and of
  similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that makes the chip a PJON sender on a PJDL bus.
PJON is a small open networking protocol for microcontrollers; PJDL
(Padded Jittering Data Link, specification v4.1) is its single-wire link
layer, one data line shared by every device, with a pull-down resistor.
The chip sends PJON packets on that line. It only sends: it never reads the
line, and it asks for no acknowledgement.

The line is pin P0, push-pull, on thread 0, with the chip's core clock at
10 MHz (one cycle = 100 ns; the thread may run every cycle). P0 high is a
high bit on the line, P0 low a low bit. The receiver is a logic analyser
running sigrok's PJDL decoder in mode 4 with its PJON decoder on top.
Everything you need to know about them is here.

### The link layer: PJDL, mode 4

PJDL has four modes, which differ only in two durations. This sheet uses
mode 4, PJDL's fastest:

- a **data bit** lasts 26 us = **260 cycles**: high for a 1, low for a 0;
- a **padding bit** lasts 60 us = **600 cycles**, and is always high.

A **synchronization pad** is a padding bit followed by one low data bit:
high for 600 cycles, then low for 260. The fall in the middle of it is what
a receiver times the following bits from.

A **byte** is sent as a synchronization pad followed by its 8 data bits,
**least significant bit first**: 600 + 260 + 8 x 260 = 2940 cycles.

A **frame** is, with no break anywhere:

1. the **frame initializer**: three synchronization pads in a row
   (3 x 860 = 2580 cycles);
2. then every byte of the packet, in order, each with its own
   synchronization pad as above. So the first byte follows the third pad of
   the initializer with a fourth pad of its own.

A frame of B bytes lasts 2580 + 2940 B cycles. Two neighbouring data bits
that are equal have no transition between them; a data bit 1 at the end of
a byte runs straight into the next byte's padding bit with no transition.

- The line is low before a frame, so a frame begins with a rise: the first
  padding bit. That rise is the frame's time zero, and every bit has a fixed
  place after it: the frame is a row of runs of fixed length (600 or 260
  cycles) and each transition belongs at the sum of the runs before it.
- At the end of the frame's last data bit (cycle 2580 + 2940 B after its
  time zero) the line must be low and stay low: if that bit is a 0 the line
  is already low; if it is a 1 the line falls exactly then.
- Timing: every transition of a frame must be within +-2 cycles (200 ns) of
  its ideal place, counted from that frame's first rise. The limit is on the
  place, not on the spacing, so an error must not add up along a frame. The
  PJDL specification gives the durations without a tolerance, and real
  senders are loose; this limit is stricter, because the chip's timing is
  exact to the cycle, so anything more than a couple of cycles off is a
  fault in the program, not jitter.

### Between frames, and at the start

PJDL's medium access has a sender listen to the line before a frame and
start only once it has been quiet. Here nothing else is on the line and the
chip does not read it, so this sheet replaces that with fixed rules:

- Between frames the line stays low, with no transition, for at least 1 ms
  (**10000 cycles**) and at most 5 ms (**50000 cycles**), measured from the
  end of one frame's last data bit to the next frame's first rise. The
  minimum is several times a byte's length (294 us in mode 4), the quiet
  time after which a receiver takes a frame to have ended; it is a rule of
  this sheet, not a number from the specification. The maximum is so that
  the test knows how long to run.
- The start of the run. A push-pull pin is high when the run begins, which
  here would look like traffic. P0 must be driven low no later than cycle
  100 of the run, and then stay low until the first frame. The first
  frame's first rise must come no earlier than cycle 10000 and no later than
  cycle 50000 of the run.
- After the last frame the line stays low; nothing may move it. Any stray
  transition, between frames or after the last one, is a fault.

### The packet: PJON (protocol specification v3.2), local mode

Each frame carries one PJON packet. PJON's header configuration byte has
eight flags; this sheet fixes it to **0x02** for every packet:

| Bit | Flag | Here |
|---|---|---|
| 0 | shared mode (bus IDs present) | 0: local mode, no bus IDs |
| 1 | TX info (sender ID present) | 1: the sender ID is sent |
| 2 | synchronous acknowledgement requested | 0 |
| 3 | asynchronous acknowledgement requested | 0 |
| 4 | port (service ID) present | 0 |
| 5 | CRC32 end CRC | 0: CRC8 |
| 6 | extended (16-bit) length | 0: 8-bit length |
| 7 | packet ID present | 0 |

So a packet with n payload bytes is n + 6 bytes, in this order:

1. the **receiver ID** (0 to 254; 0 is broadcast);
2. the **header**, 0x02;
3. the **length**: the number of bytes in the whole packet, from the
   receiver ID to the end CRC, both included: n + 6;
4. the **meta CRC**: the CRC8 below, of bytes 1 to 3;
5. the **sender ID** (1 to 254);
6. the n **payload** bytes;
7. the **end CRC**: the CRC8 of every byte before it, from the receiver ID
   to the last payload byte, the meta CRC included.

PJON's CRC8 (polynomial 0x97 in its reflected form, starting from 0, no
final inversion) is, for the bytes b of a sequence in order:

    crc = 0
    for each byte b:
        crc = crc XOR b
        repeat 8 times:
            if crc is odd: crc = (crc >> 1) XOR 0x97
            else:          crc = crc >> 1

The CRC8 of the nine ASCII bytes `123456789` is 0xC2.

Narrowings, and why:

- **One mode, mode 4.** Every device on a PJDL bus uses the same mode, so a
  sender in one mode is a complete PJDL sender.
- **One header, 0x02, and n from 1 to 9.** PJON requires the CRC32 end CRC
  for packets longer than 15 bytes and allows CRC8 up to 15; with this
  header that is up to 9 payload bytes. The other flags (bus IDs, ports,
  packet IDs, acknowledgements) add fields or a reply this sheet does not
  test.

### An example

The packet from sender 7 to receiver 35 (0x23) with the payload 0xA5 0x3C is
the 8 bytes

    0x23 0x02 0x08 0xD6 0x07 0xA5 0x3C 0x57

(receiver, header, length 8, meta CRC of 0x23 0x02 0x08, sender, payload,
end CRC of the seven bytes before it). Its frame lasts 2580 + 8 x 2940 =
26100 cycles and has 50 transitions. The first 13, in cycles after the
first:

| Part | Transitions at | Why |
|---|---|---|
| initializer, pad 1 | 0 (rise), 600 (fall) | padding bit high, then a low data bit |
| initializer, pad 2 | 860 (rise), 1460 (fall) | |
| initializer, pad 3 | 1720 (rise), 2320 (fall) | |
| byte 0x23, its pad | 2580 (rise), 3180 (fall) | |
| 0x23, bits 0 and 1 (1, 1) | 3440 (rise) | high for two data bits |
| 0x23, bits 2 to 4 (0, 0, 0) | 3960 (fall) | |
| 0x23, bit 5 (1) | 4740 (rise) | |
| 0x23, bits 6 and 7 (0, 0) | 5000 (fall) | |
| byte 0x02, its pad | 5520 (rise), ... | the next byte starts at 2580 + 2940 |

The frame's last byte, 0x57, starts its pad at 23160 (rise) and its last
data bit, a 0, ends at 26100, with the line already low since 25840. The
next frame may begin at cycle 26100 + 10000 after this one's time zero at
the earliest.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and can read 16-bit words back from the RX FIFO. What the words
mean is fixed by this sheet. For each packet, in order:

1. One word: bits 7..0 the receiver ID, bits 11..8 the number of payload
   bytes n (1 to 9), bits 15..12 zero.
2. One word: bits 7..0 the sender ID, bits 15..8 zero.
3. n words, one per payload byte in the order they are to be sent: bits
   7..0 the byte, bits 15..8 zero.

Packets follow one another with nothing between them. So the example packet
above arrives as the four words 0x0223, 0x0007, 0x00A5, 0x003C. The chip
sends nothing to the host: the RX FIFO is not used.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The header byte, the length byte, both CRCs, the frame initializer, every
synchronization pad, every transition, the return to low and the gaps
between frames are the firmware's: nothing in a word says where the line
changes or what those bytes are.

A run is 1 to 4 packets, each with a receiver ID from 0 to 254, a sender ID
from 1 to 254 and 1 to 9 payload bytes of any value. The test writes the
run's words to a file, one per line, and runs
`./pe_sim run pjon.s -tx FILE -cycles N` followed by the arguments in
`run_args.txt`, from reset, once for each run. N is 50000, plus, for each
packet, 50000 and the length of its frame in cycles. In the simulator, the
TX FIFO is refilled as soon as it has room, so you do not need to worry
about the host being slow. When the words have run out, the chip must leave
the line low.

## What to hand in (all in this directory)

1. `pjon.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx` or `-cycles`: the test gives those. It must make P0 push-pull
   (`-mode 0=pp`).
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the pin waveform the way the
receiver above would, and measures where every transition falls, on packets
you have not seen.
