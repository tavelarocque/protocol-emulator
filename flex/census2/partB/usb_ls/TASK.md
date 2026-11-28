# Task: low-speed USB host firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of USB and of similar
  programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that makes the chip a USB host for one low-speed
(1.5 Mbit/s) USB device, the job of the host controller's packet engine:
it runs the transactions the host microcontroller asks for (SETUP, OUT and
IN), sends the tokens, data packets and handshakes, receives the device's
handshakes and data packets, and hands what the device sent to the host
microcontroller. The chip's core clock is 12 MHz: one cycle is 83.33 ns
(1/12 us), the thread may run every cycle, and one USB bit is exactly 8
cycles.

The receiver is a logic analyser's USB decoders (sigrok's `usb_signalling`
at low speed, `usb_packet` and `usb_request`) together with a test that
checks the timing below. Everything you need to know is here.

### Pins

The chip is wired to D+ and D- through a USB 1.1 transceiver of the
common kind with separate single-ended inputs and outputs (VPO, VMO, OE#,
VP, VM).

| Pin | Signal | Mode | What it is |
|---|---|---|---|
| P0 | VPO | push-pull (`-mode 0=pp`) | the level the transceiver drives on D+ while OE# is low |
| P1 | VMO | push-pull (`-mode 1=pp`) | the level it drives on D- while OE# is low |
| P2 | OE# | push-pull (`-mode 2=pp`) | output enable, active low: 0 drives VPO and VMO onto the bus, 1 lets the bus go |
| P3 | VP | input (the default) | D+ as received |
| P4 | VM | input (the default) | D- as received |
| P5 to P7 | unused | input (the default) | they read 1 |

The modes in the table are required (P3 and P4 must stay inputs). While OE#
is high the bus belongs to the device and to the resistors: the device's
1.5 kOhm pull-up on D- and the host's 15 kOhm pull-downs make the idle bus
J. The outputs reset to 1, so at the start of a run OE# is high and the bus
is idle.

The bus states at low speed:

| State | D+ | D- |
|---|---|---|
| J (idle) | 0 | 1 |
| K | 1 | 0 |
| SE0 | 0 | 0 |
| SE1 | 1 | 1, never to be driven |

In this test VP and VM show only what the device sends: whenever the device
is not sending, including while the chip itself is sending, they read J.
They are levels on the bus in the cycle given; they are not timed to the
chip.

### Packets

Every field goes out least significant bit first. A packet is a SYNC, a
PID, the packet's fields, then an end of packet (EOP):

- SYNC: the 8 bits 0, 0, 0, 0, 0, 0, 0, 1, in that order.
- PID: 8 bits, the four type bits followed by their complement. As bytes
  (sent least significant bit first): OUT 0xE1, IN 0x69, SETUP 0x2D,
  DATA0 0xC3, DATA1 0x4B, ACK 0xD2, NAK 0x5A, STALL 0x1E.
- Tokens (SETUP, OUT, IN): ADDR (7 bits), ENDP (4 bits), then a CRC5 over
  those 11 bits in the order they are sent: generator x^5 + x^2 + 1, the
  shift register preset to all ones, and the ones' complement of the
  remainder is sent, the coefficient of x^4 first. For ADDR 0, ENDP 0 the
  five CRC bits go out as 0, 1, 0, 0, 0; for ADDR 42, ENDP 1 as 0, 0, 1,
  1, 1; for ADDR 5, ENDP 2 as 1, 1, 1, 1, 1.
- Data packets (DATA0, DATA1): 0 to 8 data bytes, then a CRC16 over the
  data bits in the order they are sent: generator x^16 + x^15 + x^2 + 1,
  preset to all ones, the ones' complement of the remainder sent, the
  coefficient of x^15 first. With no data bytes the 16 CRC bits are all 0;
  for the bytes 0x12, 0x34 they go out as 1100111100011100.
- Handshakes (ACK, NAK, STALL): nothing after the PID.

On the line:

- Bit stuffing. After six 1s in a row a 0 is inserted, counting from the
  SYNC's final 1 and across field boundaries, through the last CRC bit,
  even when that 0 is the last bit before the EOP. A stuff bit is on the
  line but carries no data; a receiver removes it.
- NRZI. A 0 changes the bus between J and K, a 1 leaves it as it is. The
  bus is J before the SYNC, so the SYNC on the bus is K J K J K J K K.
- EOP. Right after the last bit on the line (a stuff bit included), SE0 for
  15 to 18 cycles (1.25 to 1.50 us; the specification's low-speed EOP at
  the source; 16 is two bit times), then J.

So a token for ADDR 127, ENDP 15 (an OUT, say) is 32 bits of SYNC, PID,
ADDR, ENDP and CRC5 (00000001 10000111 1111111 1111 00010) and 34 on the
line, with a stuff bit after the PID's last three 1s and the first three
of ADDR, and another six 1s later: 0000000110000111111011111101100010.

### The chip's packets

The device is scripted in advance and cannot react to the chip, so the
sheet fixes when the chip sends. Transactions are numbered k = 0, 1, 2, ...
in the order the host asks for them. All of these are checked:

1. Places. Transaction 0's token has its first transition (J to K) at
   cycle 3000, within +-2 cycles. Every later token, that of transaction
   k + 1, has its first transition 1500 cycles after the cycle in which
   the device's last SE0 of transaction k ends on the bus (the cycle the
   bus is J again), within +-2 cycles. A token's place is that cycle:
   3000, or the end of that SE0 plus 1500. In a SETUP or an OUT the data
   packet has its first transition 32 cycles (four bit times) after the
   place where the token's SE0 should end, within +-2 cycles: if the token
   has n bits on the line (stuff bits included), that is the token's place
   + 8n + 16 + 32. The +-2 is for the start of a packet only.
2. Bits. Inside a packet every transition comes exactly 8m cycles after
   its first transition, m a whole number, and the SE0 starts exactly 8n
   cycles after it, n being the packet's bits on the line. No cycle of
   error is allowed: USB allows a host's low-speed transitions 25 ns of
   jitter, less than one cycle of this clock.
3. OE#. Each packet of the chip has a low window of OE# of its own. OE#
   falls 1 to 16 cycles before the packet's first transition, with VPO and
   VMO already showing J (so the bus stays J until the SYNC begins), and
   rises 8 to 12 cycles after the SE0 ends, with VPO and VMO showing J
   until then (the J of the EOP lasts at least a bit time, and the bus is
   free before the device can answer). OE# is never low at any other time,
   never while the device sends, and is high when the run ends. While OE#
   is low the chip drives J, K or SE0 and nothing else; VPO and VMO must
   change together where both change. While OE# is high they may be
   anything.
4. The ACK. After every DATA packet from the device the chip sends ACK (the
   device's data always arrives intact). Its first transition comes 16 to
   52 cycles (two to six and a half bit times) after the cycle in which the
   device's SE0 ends on the bus, and OE# may not fall until 9 cycles after
   that cycle, when the device has let go of the bus. After a NAK or a
   STALL from the device, the chip sends nothing.

### The device

The device answers every transaction once, with correct CRCs, at a
scripted time:

- a SETUP with ACK;
- an OUT with ACK, NAK or STALL;
- an IN with DATA0 or DATA1 carrying 0 to 8 bytes, or with NAK or STALL.

Its packets follow the same rules (SYNC, PID, data, CRC16, stuffing, NRZI),
and its EOP is SE0 for two of its bit times, then J for one, after which it
lets go of the bus and the bus stays J. Its first transition comes 20 to 50
cycles after the place where the chip's last packet of the transaction
should end its SE0 (that packet's place, plus 8n, plus 16); the delay
differs from one transaction to the next.

The device has its own clock. Its bit time is constant within a run and
anywhere from 7.88 to 8.12 cycles (USB allows a low-speed device 1.5% of
error), and its transitions fall on the nearest cycle of the chip's clock.
So inside one of its packets the distance between transitions is not
always a multiple of 8 cycles, and over a long packet its bits drift by up
to about 14 cycles against a grid of 8. The firmware must read every packet
the device sends from VP and VM; nothing else carries it.

There is no other traffic: no SOF, no keep-alive, no bus reset, no hub.
This is narrower than a whole host controller on purpose. Those belong to
the controller's frame timer, not its packet engine, and every run is
short and never leaves the bus idle long enough for a device to suspend.
The device never fails to answer, so there are no time-outs and no retries
by the chip: the host microcontroller retries by asking for the
transaction again. The reply delay of 20 to 50 cycles (2.5 to 6.25 bit
times) is narrower than USB's 2 to 6.5 bit times so that, with the chip's
+-2 cycles of start and its EOP of up to 18 cycles, the bus always has at
least two idle bit times between packets.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and reads 16-bit words back from the RX FIFO. What the words mean
is fixed by this sheet. ADDR is 0 to 127, ENDP 0 to 15.

- SETUP: the word 0x1000 + (ENDP << 7) + ADDR, then 8 words, one per byte
  of the setup data in the order they go out, each with the byte in bits
  7..0 and bits 15..8 zero. The chip sends the SETUP token and then the 8
  bytes as a DATA0 packet. In this test SETUP always goes to endpoint 0.
- OUT: the word 0x2000 + (T << 11) + (ENDP << 7) + ADDR, where T is 0 for
  DATA0 and 1 for DATA1; then one word n, the number of bytes (0 to 8);
  then n words, one per byte, as for SETUP. The chip sends the OUT token
  and then the n bytes as a DATA0 or DATA1 packet.
- IN: the word 0x3000 + (ENDP << 7) + ADDR. The chip sends the IN token,
  receives the device's answer, and ACKs it if it is data.
- The words of one transaction follow those of the transaction before with
  nothing between them.
- For every packet the device sends, the firmware pushes one word to the RX
  FIFO: its PID's four type bits (the first four PID bits on the line, as a
  number, least significant first), bits 15..4 zero. So ACK is 0x0002, NAK
  0x000A, STALL 0x000E, DATA0 0x0003 and DATA1 0x000B.
- After the word of a DATA0 or DATA1, one word per data byte, in order:
  0x0100 plus the byte. Not the CRC.
- No other words. They may be pushed at any time during the run; only
  their order counts.

Examples. A SETUP to ADDR 0 with the bytes 0x00, 0x05, 0x2A, 0x00, 0x00,
0x00, 0x00, 0x00 (SET_ADDRESS 42) is the nine words 0x1000, 0x0000,
0x0005, 0x002A, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000. An OUT of the
bytes 0x12, 0x34 as DATA1 to ADDR 5, ENDP 2 is 0x2905, 0x0002, 0x0012,
0x0034. An IN from ADDR 5, ENDP 1 is 0x3085; if the device answers DATA0
with the bytes 0xA1, 0x07, the firmware pushes 0x0003, 0x01A1, 0x0107, and
if it answers NAK, 0x000A.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

SYNC, the PIDs and their check bits, both CRCs, bit stuffing, NRZI, every
EOP, OE#, the schedule, reading and decoding the device's packets (and
taking out their stuff bits and their CRC), and the ACK are the firmware's:
nothing in a word says what a line does or when.

### An example

The host asks for the SET_ADDRESS above, then an IN from ADDR 0, ENDP 0
(the status stage). The device answers the SETUP with ACK after a delay of
30 cycles and the IN with an empty DATA1 after 40, and its clock is exact.
No packet here needs a stuff bit.

| Cycle | What happens |
|---|---|
| 2984 to 2999 | OE# falls somewhere here, VPO and VMO showing J |
| 3000 | transaction 0: the SETUP token's first transition (ADDR 0, ENDP 0: 32 bits) |
| 3256 | its SE0 begins (3000 + 8 x 32); ideally it ends at 3272 |
| 3280 to 3284 | OE# rises (for an SE0 of 16 cycles) |
| 3304 | the DATA0 packet's first transition (3272 + 32): 8 bytes, 96 bits |
| 4072 | its SE0 begins; ideally it ends at 4088 |
| 4118 | the device's ACK begins (4088 + 30): K J K J K J K K J J K J J K K K |
| 4246 to 4262 | its SE0; the bus is J from 4262 and the device lets go at 4271 |
| 5762 | transaction 1: the IN token's first transition (4262 + 1500; 32 bits) |
| 6018 | its SE0 begins; ideally it ends at 6034 |
| 6074 | the device's DATA1 begins (6034 + 40): SYNC, PID, no bytes, 16 CRC bits of 0 |
| 6330 to 6346 | its SE0 |
| 6355 | from here OE# may fall |
| 6362 to 6398 | the chip's ACK must have its first transition in here |

The firmware pushes 0x0002 (the ACK) and 0x000B (the DATA1, no bytes).

### The run

A run is 1 to 20 transactions: control transfers on endpoint 0 (a SETUP,
its data stage of INs or OUTs, and its status stage) and interrupt
transfers (INs and OUTs) on endpoints 1 to 15, any addresses, any bytes,
the device answering as above. The test writes the run's words to one file,
one per line, and the device's levels to another, and runs
`./pe_sim run usb_ls.s -tx FILE -stimulus FILE2 -cycles N` followed by the
arguments in `run_args.txt`, from reset, once for each run. N is the
place where another token would go: the cycle in which the device's last
SE0 of the run ends, plus 1500 (7846 for the example). The stimulus file
has lines `CYCLE HEX`, bit 3 of HEX being VP and bit 4 VM, every other bit
1, so J is `f7`, K is `ef` and SE0 is `e7`; for the example it begins

    0 f7
    4118 ef
    4126 f7
    4134 ef

In the simulator, the TX FIFO is refilled as soon as it has room, so you
do not need to worry about the host being slow. When the words have run
out, the chip must leave OE# high.

## What to hand in (all in this directory)

1. `usb_ls.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx`, `-stimulus` or `-cycles`: the test gives those.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the bus the way the receiver above
would, measures where every transition falls, and compares the words you
push with the packets the device sent, on runs you have not seen.
