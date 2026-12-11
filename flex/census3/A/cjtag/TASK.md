# Task: Compact JTAG (IEEE 1149.7) probe firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of Compact JTAG (IEEE
  1149.7), JTAG (IEEE 1149.1) and of similar programmable I/O blocks is
  fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that makes the chip a Compact JTAG probe (a "DTS", debug and test
system, in IEEE 1149.7's words) using the OScan1 scan format: the two-wire
debug connection of many recent microcontrollers and RISC-V cores, the job a
USB debug adapter does. The chip wakes the target up, puts it into OScan1,
then runs the IR and DR scans the host asks for and hands the host every
TDO bit the target sends. The chip's core clock is 50 MHz: one cycle is
20 ns, and the thread may run every cycle.

The receiver is a logic analyser's cJTAG decoder together with a test that
checks the timing below. Everything you need to know is here.

### Pins

| Pin | Signal | Mode | Driven by |
|---|---|---|---|
| P0 | TCKC, the clock | push-pull (`-mode 0=pp`) | chip |
| P1 | TMSC, the data line | open-drain (`-mode 1=od`) | chip and target, in turn |
| P2 to P7 | unused | your choice; nothing is connected | nobody |

The modes of P0 and P1 are required. TMSC has a pull-up resistor: when
nobody pulls it low it reads 1. The chip writing 1 to TMSC releases it;
writing 0 pulls it low. (In IEEE 1149.7 both ends drive TMSC push-pull and
a keeper holds its level between them. This chip cannot let go of a
push-pull pin, so here TMSC is open-drain with a pull-up, and the target
pulls it low in the same way. At these speeds that makes no difference to
the levels on the line.)

### Time: TCKC periods

Everything happens on a fixed grid, because the target is scripted in
advance and cannot react to the chip (below). The grid is in TCKC periods
of 50 cycles (1 us, TCKC at 1 MHz), numbered u = 0, 1, 2, ... In period u,
TCKC falls at cycle 1000 + 50u (its "place") and rises 25 cycles later. In
an ordinary period, TMSC carries one bit: it is set while TCKC is low and
read by the other end at the rising edge.

Limits, all checked:

1. Every edge of TCKC must be within +-2 cycles (+-40 ns) of its place,
   counted from cycle 0 of the run: an error must not add up. TCKC makes
   no other edges. Before the first fall (place 1000) it is high, from the
   reset of the pins.
2. The chip's TMSC output may change only while TCKC is low, and not in
   the cycle TCKC falls or the cycle it rises: in `pe_sim`'s output, if
   TCKC first shows low at cycle F and first shows high again at cycle R,
   the chip's TMSC output may change at cycles F + 1 to R - 1 only. The one
   exception is the escapes below, whose TMSC edges come while TCKC is
   high. (A TMSC edge while TCKC is high is how IEEE 1149.7 signals an
   escape, so a stray one is a fault; one in the same cycle as a TCKC edge
   could be seen on either side of it.)
3. A bit of the chip's is the level of its TMSC output in cycle R.
4. Before the first fall of TCKC, TMSC is released.

### Escapes

An escape is a period in which TCKC rises and then stays high while TMSC
changes level a number of times; the number says what it is. In an
escape that begins in period u with E TMSC edges: TCKC falls at the place
of period u and rises 25 cycles later as usual, with TMSC at the level the
table below gives; then, with TCKC still high, TMSC changes level E times,
at the places of periods u + 1, u + 2, ..., u + E (each within +-2 cycles);
then TCKC falls at the place of period u + E + 1, which is the next
period. So an escape takes E + 1 periods of the grid, and TCKC makes only
two edges in it.

### Waking the target: the fixed start

Every run begins with this sequence, the same each time, before any of the
host's scans. It is the standard short way to bring an IEEE 1149.7 target
online in OScan1 on a two-wire (TAP.7) target.

| Periods | Cycles (TCKC falls) | What | TMSC |
|---|---|---|---|
| 0 to 8 | 1000; rises 1025; falls next at 1450 | reset escape: 8 TMSC edges | 1 when TCKC rises; edges at 1050, 1100, ..., 1400 (to 0, 1, 0, 1, 0, 1, 0, 1) |
| 9 to 13 | 1450 to 1650 | five bits of 1: as TMS (the target is in JScan0 after a reset escape), a JTAG reset | 1 each |
| 14 | 1700 | one bit of 0: as TMS, to Run-Test/Idle | 0 |
| 15 to 21 | 1750; rises 1775; falls next at 2100 | selection escape: 6 TMSC edges | 0 when TCKC rises; edges at 1800, 1850, ..., 2050 (to 1, 0, 1, 0, 1, 0) |
| 22 to 25 | 2100 to 2250 | OAC, online activation code 1100b, least significant bit first | 0, 0, 1, 1 |
| 26 to 29 | 2300 to 2450 | EC, extension code 1000b (the short form), least significant bit first | 0, 0, 0, 1 |
| 30 to 33 | 2500 to 2650 | CP, the check packet | 0, 0, 0, 0 |

From period 34 (cycle 2700) the target is in OScan1. IEEE 1149.7 allows a
reset escape of 8 or more edges and a selection escape of 6 or 7; this
sheet fixes 8 and 6, so that every edge has one place.

### OScan1 packets

In OScan1 every JTAG clock (one TCK of IEEE 1149.1) is a packet of three
TCKC periods, in this order:

1. nTDI: the chip's bit, the inverse of the TDI bit (TMSC 0 for TDI 1,
   TMSC 1 for TDI 0);
2. TMS: the chip's bit, the TMS bit;
3. TDO: the target's bit. The chip lets go of TMSC and the target drives
   it, or leaves it to the pull-up.

Packet p (p = 0, 1, 2, ...) takes periods 34 + 3p, 35 + 3p and 36 + 3p: its
nTDI period falls at cycle 2700 + 150p, its TMS period at 2750 + 150p, its
TDO period at 2800 + 150p.

The TDO period has its own rule for the chip:

5. In every TDO period the chip must release TMSC (output 1) from 10
   cycles after TCKC falls for that period (F + 10) to the cycle in which
   TCKC falls for the next period, both included. So the chip, if it was
   pulling TMSC low for the TMS bit, lets go between F + 1 and F + 10. After
   the last packet the chip leaves TMSC released until the run ends.

Packets 0 to 5 put the TAP into Run-Test/Idle: TMS 1 in packets 0 to 4,
TMS 0 in packet 5. After that come the host's scans, each starting with
the TAP in Run-Test/Idle, one after the other with nothing between them.
Each scan is these packets, with the TAP's states in the usual IEEE 1149.1
names:

| Scan | TMS, packet by packet |
|---|---|
| DR scan of n bits | 1 (Select-DR-Scan), 0 (Capture-DR), 0 (Shift-DR), then n packets in Shift-DR: TMS 0 in the first n - 1 and 1 in the last (to Exit1-DR), then 1 (Update-DR), 0 (Run-Test/Idle), and one more packet with TMS 0 (staying in Run-Test/Idle): n + 6 packets |
| IR scan of n bits | 1 (Select-DR-Scan), 1 (Select-IR-Scan), 0 (Capture-IR), 0 (Shift-IR), then n packets in Shift-IR as above, then 1 (Update-IR), 0 (Run-Test/Idle), and one more packet with TMS 0: n + 7 packets |

The n packets in Shift-DR or Shift-IR carry the scan's bits: the k-th of
them (k = 0 to n - 1) has TDI bit k of the host's data in its nTDI period
(inverted, as above), and the target answers with TDO bit k in its TDO
period. In every other packet TDI is 0 (the nTDI bit is 1), and the target
does not drive TMSC in its TDO period. These are the shortest paths
through the TAP's states; the sheet fixes them, and fixes TDI outside the
Shift states, so that every edge has one place and the target's answers
line up.

After the last scan's last packet TCKC either stays high until the run
ends, or falls once more, at the place where the next period would begin,
and then stays low until the run ends. Nothing else moves either line.

### The target

The target is scripted in advance with `-stimulus` and cannot react to
the chip: it does not watch TCKC. In the TDO period of each packet in
Shift-DR or Shift-IR, it drives TMSC with its TDO bit from 12 cycles after
the place of that period's falling edge until 3 cycles after the place of
the next falling edge (in the next packet's nTDI period). Driving a 1 is
the same as leaving TMSC to the pull-up. At all other times it leaves TMSC
alone. The firmware must read every TDO bit from the TMSC pin; nothing else
carries it.

In IEEE 1149.7 the target drives TMSC from the falling edge and a keeper
holds the level until the next one; here the scripted target does both,
and starts a little after the chip's last moment for letting go (rule 5).

There is no check field in OScan1 (no parity, no CRC), so there is nothing
to report about a damaged packet.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and reads 16-bit words back from the RX FIFO. What the words mean
is fixed by this sheet:

- A DR scan of n bits (n from 1 to 32): the word 0x1000 plus n, then the n
  TDI bits in (n + 15) / 16 words (rounded down: one word for n up to 16,
  two for 17 to 32). TDI bit k, the k-th to be shifted in, is bit k of the
  first data word for k < 16, and bit k - 16 of the second for k >= 16.
  Bits beyond the n-th are 0.
- An IR scan of n bits (n from 1 to 32): the same, with 0x2000 plus n as
  the first word.
- The words of one scan follow those of the scan before with nothing
  between them.
- For every scan, the firmware pushes the n TDO bits to the RX FIFO in the
  same layout: (n + 15) / 16 words (rounded down), TDO bit k (the target's
  answer in the k-th Shift packet) in bit k of the first word for k < 16
  and bit k - 16 of the second for k >= 16, the bits beyond the n-th 0. One
  scan's words, then the next scan's, in order, and no other words. They
  may be pushed at any time in the run, as long as the order is right.
- If the firmware uses thread 1, it may push the RX words from thread 1's
  RX FIFO instead; then all of them come from thread 1 and none from
  thread 0. Thread 1's TX FIFO receives nothing.

The example below is an IR scan of the 4 bits 1110b (TDI bits 0, 1, 1, 1,
in the order shifted) and a DR scan of 32 bits of 0. It arrives as the
five words 0x2004, 0x000E, 0x1020, 0x0000, 0x0000. The target answers the
IR scan with 0001b and the DR scan with 0x4BA00477, so the firmware pushes
the three words 0x0001, 0x0477, 0x4BA0.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The escapes, the start sequence, every TMS bit and the path through the
TAP's states, inverting TDI, the three periods of every packet, letting go
of TMSC for the TDO bit, reading it, and putting the TDO bits together are
the firmware's: nothing in a word says what a line does or when.

### An example

The scans above. After the fixed start, packets 0 to 5 (cycles 2700 to
3550) reach Run-Test/Idle. The IR scan is packets 6 to 16:

| Packet | nTDI period falls at | TMS | nTDI | TDO (target) |
|---|---|---|---|---|
| 6, 7, 8, 9 | 3600, 3750, 3900, 4050 | 1, 1, 0, 0 | 1 each | not driven |
| 10 | 4200 | 0 | 1 (TDI bit 0 is 0) | 1 (period falls at 4300) |
| 11 | 4350 | 0 | 0 (TDI bit 1 is 1) | 0 (period falls at 4450) |
| 12 | 4500 | 0 | 0 | 0 (4600) |
| 13 | 4650 | 1 | 0 | 0 (4750) |
| 14, 15, 16 | 4800, 4950, 5100 | 1, 0, 0 | 1 each | not driven |

The DR scan is packets 17 to 54 (its 32 Shift packets are 20 to 51, the
first nTDI period falling at cycle 5700), and the last packet's TDO period
falls at cycle 10900. The next period would begin at 10950.

The test writes the run's words to one file, one per line, and the target's
levels to another, and runs
`./pe_sim run cjtag.s -tx FILE -stimulus FILE2 -inputs 0xff -cycles N`
followed by the arguments in `run_args.txt` (and, if you use thread 1,
`-tx1` with an empty file), from reset, once for each run. If the period in
which the next packet would begin is U, then N is 1000 + 50U + 1000; for
the example, U is 199 and N is 11950. The stimulus file has lines
`CYCLE HEX`, bit k of HEX being the target's level on Pk (1 where it does
not pull low); for the example it is

    0 ff
    4462 fd
    4503 ff
    4612 fd
    4653 ff
    4762 fd
    4803 ff
    6262 fd
    6303 ff
    6862 fd
    6903 ff
    7012 fd
    7053 ff
    7162 fd
    7203 ff
    7462 fd
    7503 ff
    7612 fd
    7653 ff
    7762 fd
    7803 ff
    7912 fd
    7953 ff
    8062 fd
    8103 ff
    8212 fd
    8253 ff
    8362 fd
    8403 ff
    8512 fd
    8553 ff
    8662 fd
    8703 ff
    8812 fd
    8853 ff
    9112 fd
    9153 ff
    9712 fd
    9753 ff
    10012 fd
    10053 ff
    10162 fd
    10203 ff
    10462 fd
    10503 ff

A run is 1 to 8 scans, each an IR or a DR scan of 1 to 32 bits, with any
TDI bits, the target answering any TDO bits. In the simulator, the TX FIFO
is refilled as soon as it has room, so you do not need to worry about the
host being slow, and the RX FIFO is emptied as soon as a word arrives.
When the words have run out, the chip must leave the lines as described
after the last packet.

## What to hand in (all in this directory)

1. `cjtag.s`: the program.
2. Optionally `cjtag_t1.s`, a program for thread 1, if you use thread 1.
3. `run_args.txt`: one line with the extra arguments for `pe_sim run`: any
   of `-config`, `-mode`, `-sampler`, `-bypass`, `-config1` and
   `-thread1 cjtag_t1.s` that your program needs, and no other flag. It
   must give `-mode 0=pp -mode 1=od`. Not `-tx`, `-tx1`, `-stimulus`,
   `-inputs` or `-cycles`: the test gives those.
4. `notes.md`, as above, ending with: the program's length in instructions
   (both threads, if you use two), and anything about the chip that was
   confusing or that you think is wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the bus the way the receiver above
would, measures where every edge falls, and compares the words you push
with the bits the target sent, on runs you have not seen.
