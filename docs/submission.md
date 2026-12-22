# Submission summary

Tave La Rocque

**A protocol emulator that can also act as the faulty part.** Each protocol
on this chip is a program, and an injector beside the pads, separate from
that program, changes one selected bit while the program stays exactly the
same. Pointed at five receivers written by other people, it rediscovered a
flaw in the OpenCores CAN controller that was reported in 2009 and never
fixed (in RTL simulation of the pinned version). In a pre-registered blind
census judged by outside decoders, 26 of 27 protocols selected from external
lists passed, 20 of them at full wire speed with the chip clocked at or
below its 40 MHz limit.

**Terms.** [sigrok](https://sigrok.org) is an open-source logic-analyser
suite whose protocol decoders, written by other people, read recorded pins
and report what they decode and any error. SBUS is the inverted serial bus
a radio-control receiver uses to pass its channels to servos and flight
controllers, with a parity bit on every byte. The blind census is three
pre-registered rounds in which each protocol's program was written by an AI
agent in a fresh session, from a task sheet, the instruction-set document
and the simulator alone, then judged by a hidden test that hands the
recorded pins to an outside decoder ([section
1](#1-flexibility-the-blind-census), with how the agents were run in
section 6).

![An SBUS byte sent twice by the same firmware. Injector off, 0x37 is on the wire. Injector armed, one bit is inverted, 0x3F is on the wire, and sigrok reports a parity error](img/glitch.svg)

<!-- video link goes here once the 2-minute cut is uploaded -->
[The playground](https://tavelarocque.github.io/protocol-emulator/playground.html)
· [The judge card, one page](judge-card.md)
· [The tour](https://tavelarocque.github.io/protocol-emulator/tour.html)

| Claim | One number | Evidence |
|---|---|---|
| Protocols are programs, not gates | **68 of 68** protocols in sigrok's and DSView's catalogues that fit 8 pins run as firmware on the chip in simulation, each judged by the catalogue's own decoder | [section 1](#1-flexibility-the-blind-census) |
| Flexibility, measured blind | **26 of 27** protocols chosen by outside lists, **60 of 62** hand-ins overall, pass their hidden test, three pre-registered rounds; with the chip clocked at or below 40 MHz, 25 of 27 and 57 of 62 (20 and 47 at the task's full wire rate) | [section 1](#1-flexibility-the-blind-census) |
| It lies on purpose, firmware unchanged | **1** chosen bit inverted at the pad: sigrok reports the SBUS parity error; the CAN frame goes unacknowledged | [section 3](#3-one-wrong-bit-on-purpose) |
| Bugs planted to test the tests | **755 of 755** caught | [section 4](#4-how-it-was-verified) |
| The same tests on the gates | **168 of 168** on the v2.6 netlist | [section 4](#4-how-it-was-verified) |
| Designed for tapeout | timing closes at **40 MHz** at every corner; **0** DRC, LVS and antenna violations | [section 4](#4-how-it-was-verified) |

Four CPU threads read pins, write pins and count clock cycles. Nothing in
the gates knows what UART, CAN or Ethernet is: each is a program, at most
256 instructions to a thread, loaded over SPI at run time onto 8 pins that
are each input, push-pull or open-drain. So the chip learns a protocol after
it is made. Up to four run at once when each takes one thread; some take
more (RailCom's locomotive decoder takes two, one to read the track and
one to answer). 29 of the 68 catalogue
protocols were first written blind, by AI agents given only a task sheet,
the instruction-set document and a simulator (section 6 says how). It is
written in Hardcaml and designed for tapeout on Tiny Tapeout's IHP 130 nm
CMOS5L process, 8x4 tiles. Timing closes at 40 MHz at every corner of its
layout, with +3.73 ns of setup slack at the slow corner and +0.060 ns of
hold slack at the fast one, the thinnest margin. The RTL tests clock it at
40 MHz or less. 24 of the 60 blind passes were first judged on the
reference model at 48 or 50 MHz; re-judged at 40 MHz under a
pre-registered rule, 11 still meet their task's wire rate, 10 only a
slower one, and 3 fail (section 1).

**How it compares with PIO and PRU.** It starts from the RP2040's PIO.
The first five rows are what it adds; in the others at least one of the
other three is ahead. The page behind each cell is in
[`comparison.md`](comparison.md).

<!-- compare:begin -->
| | This chip | RP2040 PIO | RP2350 PIO | TI PRU (AM335x) |
|---|---|---|---|---|
| A wrong bit on the wire, program unchanged | the injector: inverts one pin for a set number of clocks after the edge the host names | no hardware that counts edges; software can invert a pad (`OUTOVER`) | the same | none: the program's output register drives the pins |
| Recovering a sender's clock | the bit sampler, beside the program: four clocks to a bit are enough | in the program: the datasheet's Manchester receiver takes 12 clocks to a bit | the same | in the program; a shift register samples at a fixed rate |
| CRC | a register in each thread, any polynomial up to 32 bits, fed by the bits as they shift | not in PIO; the DMA controller does CRC-32 and CRC-16-CCITT on the words it moves | the same | CRC-32 in its Ethernet port; otherwise in the program |
| A wait that gives up | in the `wait` instruction: the host sets a limit, and the program jumps when it runs out | `WAIT` has no limit; a polling loop can count one, or the host can force a jump | the same | a wait is a polling loop, which can count its own limit |
| Open-drain pins | a mode of the pin: writing 1 releases it | by switching the pin's direction in the program | the same | none: a pin is an output or an input |
| Program memory | 256 words of 16 bits for each thread | 32 words of 16 bits, shared by four state machines | the same | 8 KB for each core, 2,048 instructions |
| Clock | 40 MHz | 133 MHz, or 200 MHz at a raised core voltage | 150 MHz | 200 MHz |
| Bit timing | a whole-number clock divider, and counted loops | a fractional clock divider, in steps of 1/256, and counted loops | the same | counted loops |
| Delay in an instruction | 0 to 15 clocks, less the bits side-set takes | 0 to 31 clocks, less the bits side-set takes | the same | none: a delay is more instructions |
| FIFOs | 4 words of 16 bits each way | 4 words of 32 bits each way, or 8 in one direction | the same | none: 8 KB of data memory for each core and 12 KB shared |
| Data behind the FIFOs | 1,024 words of 16 bits, played or recorded by the chip | 264 KB of memory, by DMA | 520 KB of memory, by DMA | the processor's whole memory, by load and store |
| Arithmetic | count down, and, or, xor, not, on 16 bits | count down, invert, reverse, on 32 bits | the same | a general-purpose 32-bit core: add, subtract, shift, logic, multiply |
| Programs at once | 4 threads | 8 state machines | 12 state machines | 2 cores |
| Pins for protocols | 8 | 30 | 30 or 48, by package | 16 out and 17 in for each core |
<!-- compare:end -->

Every claim below links to its evidence, and the full argument is in
[`design-and-verification.md`](design-and-verification.md).

**What this project adds.** Four things: a pre-registered blind census that
measures flexibility, 26 of 27 passing on protocols nobody here chose; outside decoders as
judges, whose verdict must change when one bit is wrong on the wire; loop
timing read off the listing, where a `; @period` comment makes assembly fail
if any path through a loop takes another time; and a fault injector between
the program and the pads, so unchanged firmware can test the error checks of
whatever is at the other end.

## 1. Flexibility: the blind census

The competition's main question is whether the chip can be reprogrammed for
protocols it was not designed for. Protocols this project picked cannot
answer that, so the answer here comes from lists and judges it did not
write.

**A blind census, used as a verification method.** Three pre-registered
rounds. The rules, and the future drand beacon that would order each draw,
were pushed before the beacon existed and before any task sheet was written
([`PREREG.md`](../flex/PREREG.md), [`PREREG2.md`](../flex/PREREG2.md),
[`PREREG3.md`](../flex/PREREG3.md)). Protocols came from sigrok's and
DSView's decoder lists, and in one part from this repository's own. For each
one, an AI examiner in a fresh session wrote a task sheet and a hidden test,
and showed the test fails broken waveforms before any firmware existed. An
AI programmer in another fresh session, never shown the repository, got only
the task sheet, the instruction set ([`isa.md`](isa.md)) and the simulator.
The hidden test handed the recorded pins to the catalogue's own decoder and
checked the timing limits the decoder does not. The agents stand in for a
newcomer who has only the documents; section 6 says how they were run.

| Blind census ([`RESULTS.md`](../flex/RESULTS.md), [`RESULTS2.md`](../flex/RESULTS2.md), [`RESULTS3.md`](../flex/RESULTS3.md)) | Passed | Predicted in advance | At 40 MHz or below: at the task's rate, at least slowed |
|---|---|---|---|
| Round 1: 20 drawn from sigrok's list (2 need more than 8 pins) | 18 of 18 attempted | 12 to 16 of 20 | 16, 18 |
| Round 2, Part A: every remaining sigrok and DSView decoder | 8 of 9 attempted | 6 to 9 of 10 | 4, 7 |
| **Protocols chosen by the outside lists, so nobody here chose them** | **26 of 27 attempted** | | **20, 25** |
| Round 2, Part B: 20 of this repository's own protocols, rebuilt blind | 19 of 20 (CAN as a transmitter only) | 17 to 20 of 20 | 15, 18 |
| Round 3, Part A: the 5 catalogue protocols no round had written blind, programmers from another company's model | 5 of 5 | 4 or 5 of 5 | 4, 5 |
| Round 3, Part B: 10 receivers drawn from 20 receiving roles of this repository's protocols, the same programmers | 10 of 10 | 6 to 9 of 10 | 8, 9 |
| All blind hand-ins | 60 of 62 | | 47, 57 |

**At the chip's own clock.** Each task sheet fixed a simulated clock, and
24 of the 60 passes were judged at 48 or 50 MHz, above the 40 MHz the
layout closes at; the other 36 were judged at 40 MHz or less. The reference
model counts cycles, so those passes said nothing about the wire rate at 40
MHz. They were re-judged there under rules pushed before the run
([`REJUDGE40.md`](../flex/REJUDGE40.md)), with the census record left as it
was. 11 still meet their task's wire rate, 6 of them by setting only their
clock divider to keep the same time. 10 work only with the wire slowed by
40/f, because their bit timing is counted in instructions and the chip has
no cycles to spare; CAN FD's 2 Mbit/s data phase is one. 3 fail: Quad SPI's
page wait runs past its 4 ms limit, DShot600's bit is 80 cycles where 66.7
are needed, and the USB Power Delivery receiver cannot sample fast enough
at its fastest legal rate, 330 kbit/s. Two of the 11, caliper and DMX512,
fail with the wire slowed and pass at their task's own rate; the rule did
not say which comes first, so they could also be read as failures (45 and
55 of 62). The 40 MHz judges are copies of the originals with times
converted. Their self-tests, rewritten in time under a rule committed
first, pass in 34 of the 38 runs; three of the other four are decoders that
read only their protocol's own rate on a slowed wire, and one is a judge
stricter than its limit by floating-point rounding. No verdict changed. The
details are in [`REJUDGE40-RESULTS.md`](../flex/REJUDGE40-RESULTS.md).

CAN's round 2 pass carries a caveat. Its task sheet describes a node
reading the bus at the sample point, 112 cycles into each 160-cycle bit,
and the blind program checks for lost arbitration 4 cycles into each bit
instead. It passes because the hidden test's other nodes change the line
only at bit starts, so the two readings agree; on a bus with propagation
delay they would not
([`RESULTS2.md`](../flex/RESULTS2.md#how-hard-the-judges-are)). The judge
had declared before any attempt that it does not check this.

Eight protocols were named in advance as the likeliest to fail. The six
that fit on 8 pins (FlexRay, LPC, AC'97, the SD card's native bus, FSI and
CAN FD) all passed; the other two, the Z80 and Intel 8048 memory buses,
need 11 and 14 parallel lines. Round 3 named Compact JTAG as its likeliest
to fail; it passed, at 195 instructions. Its Part B named CAN, USB Power
Delivery and S/PDIF; all three were drawn, and all three passed. A blind
program took a median of 18 simulator runs (6 to 46 for the 60 that passed,
4 to 46 for all 62) from task sheet to
hand-in. Of the 62 hand-ins, 28 only transmit, 23 also read the line, and
11 only receive.

One thing narrowed round 2's Part A list. On 24 November, a day after round 1's
rules were pushed and two days before round 2's, the repository added its
own firmware, written with full access, for nine protocols on the newer
sigrok list (caliper, cJTAG, J1850 VPW, LFAST, PJDL, SDQ, SIRC, SLE 44xx and
XY2-100). Round 2's rules leave out protocols the repository already runs,
so round 2's Part A list had 10 protocols rather than 19. Four of the nine (caliper,
PJDL, LFAST, XY2-100) were later drawn for round 2's Part B and rebuilt blind, and
passed. Round 3 rebuilt the other five blind, and all five passed.

**Then the whole catalogue.** sigrok and DSView ship decoders for 72
protocols read from pins. Four are parallel buses of 11 to 16 lines, wider
than the chip's 8 pins. **All of the other 68 run as firmware on the
chip, in simulation, each judged by the catalogue's own decoder**: 29
first written blind (26 in the census, 3 in its pilot); the other 39 first
ran in the repository's own chip-level tests, and many were later rebuilt
blind in rounds 2 and 3, which this count leaves out.
Separately, 10 receivers have been written
blind, in round 3's Part B; they are counted on their own, not in the 29.
[`COVERAGE.md`](../flex/COVERAGE.md) lists every protocol with its
evidence, and CI recomputes the count from the repository on every push.

The two census failures are kept in the record. FrSky PXX1's CRC is
computed a byte at a time from a table, which the bit-serial CRC register
cannot do alone; v2.4 added a 1-cycle bitwise ALU, and PXX1 now runs on two
threads, one computing the CRC for the other, and passes DSView's decoder.
Low-speed USB receive, rebuilt blind with framing moved from the host into
firmware, did not fit in its 8 clocks a bit (7.88 after clock tolerance).
The repository's own USB host passes its tests, but it leaves the CRCs, bit
stuffing and NRZI to the host computer, and its test runs the device at
exactly 8.00 clocks a bit, so whether the blind task fits is open.

**How the 100 are counted.** One protocol per specification, and only where
the chip runs a program of its own for it: 71 in the repository's tests (26
of them since rebuilt blind as well) and 29 first written blind. The
repository's chip-level tests run 126 protocols: those 71, and 55 devices
such as EEPROMs, radios and sensors, driven through the same engines.
[`flex/COUNTS.md`](../flex/COUNTS.md) lists the members of each count and
is generated by `flex/counts.py` from the protocol table, the tests and the
census results. A second tier is counted apart: of the 62 protocols the
catalogues decode on top of another, 61 run, 1 made by the chip's program,
2 split and 58 framed by the host driver
([`COVERAGE.md`](../flex/COVERAGE.md#the-second-tier-protocols-stacked-on-another)).

## 2. What is different in the hardware

![The chip: an SPI host port, four threads each with its own program memory and FIFOs, the packet buffer, the bit sampler and 8 protocol pins](img/architecture.svg)

It starts from the RP2040's PIO: one instruction a tick, a delay field on
every instruction, and side-set, pin writes made alongside another
instruction. A plain soft CPU toggling pins differs from this in six ways,
each with its evidence:

| | What it does | Evidence |
|---|---|---|
| Threads that do not disturb each other | Each has its own 256-word SRAM, FIFOs and clock divider and has an execution slot every cycle. A thread's pin is the same, cycle by cycle, alone or beside three busy threads, so its timing can be read from its listing alone | `test_four_threads_timing_isolation`, `test_four_protocols_four_threads`; [`TIMING.md`](../examples/TIMING.md) |
| Waits that can end | A wait can run out on a counter of its own and jump. A wedged bus is reported and let go, and "no edge came" is a branch | [`test_i2c.ml`](../sim/test_i2c.ml), "a target that never releases SCL" |
| A datapath for the bits, beside the program | Shift registers refill themselves, a CRC register with any polynomial up to 32 bits follows the bits as they shift, and a 1024-word buffer plays into a thread or records from it. 70 instructions send 10 Mbit Ethernet at four clocks a bit | `test_ethernet`, [`test_ethernet.ml`](../sim/test_ethernet.ml) |
| Clock recovery as a part, not a protocol | A bit sampler looks at one pin on both clock edges and hands threads the recovered bits. Its timing is in registers: one block serves Ethernet, CAN, DALI and RC-5 | `test_ethernet_receive`, `test_can` |
| Threads that share pins, and protocols | All writes merge within the cycle, highest thread last; open-drain is a pin mode. Four threads make RailCom's whole system; CHAIN feeds thread 0's output to thread 1 with no host between | `test_railcom`, `test_bridge` |
| Pads that are not the pin register | The pads have a register of their own, loaded with the same value on the same clock edge, except where the injector inverts it. Off, the pads are proved to show the pin register in every cycle. On, only the pads see the fault, except that an open-drain pin is read back from the line | [`legacy_mode.py`](../formal/legacy_mode.py), `test_output_injector` |

The tests named here are in [`test/test.py`](../test/test.py).

**After v1.4, the hardware changed only when a protocol could not be done
without it, and then by a part that is not that protocol's**, with two
exceptions below. For 10 Mbit Ethernet, simulated at 40 MHz, four clocks a
bit, v2.1 and v2.2 added a packet buffer, self-refilling shift registers, a
CRC register with any polynomial up to 32 bits and a bit sampler that recovers a sender's
clock; the frame is still a program. v2.4's ALU came from PXX1. The
exceptions, which no protocol needed, are v2.4's pin capture, which records
the pins into the packet buffer every clock cycle, so the chip can act as its
own logic analyser, and v2.6's output injector. Every program in this
repository written for an earlier version runs unchanged on every later
one; the tests run them all on v2.6. A program assembled by hand with
operand bits set in a `nop` (opcode `111`) would not: v2.4 gave those bits
to the ALU.

## 3. One wrong bit, on purpose

An emulator that can only behave well tests half of the device at the other
end. The host gives the injector a pin, an edge to count to and a window of
clock cycles. For that window the pad shows the opposite of what the
program wrote, once. On a push-pull pin the program cannot tell, so it goes on to send the
check that was right for the data it meant, and the receiver has to notice.
[`examples/glitch`](../examples/glitch) sends each message three times with
unchanged firmware:

| | Clean | Armed for one bit | Left alone |
|---|---|---|---|
| CAN frame, data `01 02 03` | acknowledged, CRC right | `01 06 03` on the wire; CRC `0x1CB9` received, `0x428A` computed; not acknowledged | acknowledged, CRC right |
| SBUS message, 25 bytes | no error | byte 6 reads `3F` for `37`; one parity error, on that byte's parity bit | no error |

In both, the planned bit is the only one that differs. sigrok judges SBUS.
sigrok's CAN decoder prints a CRC without checking it, so that verdict comes
from the node on the bus and from [`flex/can_check`](../flex/can_check), a
checker that shares no code with the firmware, the driver or the node. This
runs on the chip's RTL through its SPI port (`test_glitch_can`,
`test_glitch_sbus`) and on the reference model
(`python3 examples/glitch/glitch.py`). The equivalence proofs cover the
injector, and each of 14 bugs planted in it is caught by the proofs and by
simulation. It also lets the chip test its own pads on a bare board: an
open-drain pin the program has released, pulled low by the injector, can
only be read as 0 through the pad ([`examples/selftest`](../examples/selftest)).

## 4. How it was verified

Four methods carry the verification; the first is the one this project
adds.

1. **The census as a verification method.** It measures flexibility instead
   of asserting it, and its own instruments are checked: each hidden test
   had to reject broken waveforms before use, and rounds 1 and 2's were then
   run against mutated copies of the passing programs, rejecting 190 of 225
   (84%), with every survivor traced. Predictions were recorded before the
   results, rounds 2 and 3's transcripts were audited for reads outside the
   kit, and an ablation ran the first eight protocols five times each, once
   on the full chip and twice each without the delay field and without
   side-set (40 of 40 passed, some programs at twice the length). Finally,
   all 60 passing hand-ins of the three rounds, and the pilot's 3 programs,
   replay on the Hardcaml RTL through the SPI port, with the same pin events
   on the same clock as the reference model and the same received words,
   on the recorded cases (63 of 63).
2. **Judges this project did not write, with a fault on the wire.** Of 168
   chip-level tests, 135 hand the recorded pins to an outside decoder
   (sigrok's, or for 55 protocols one it does not ship, fetched at a fixed
   commit, listed in [`COUNTS.md`](../flex/COUNTS.md)), and device models
   by other people are used where they exist.
   In 132 of the 135, a deliberate fault is then put on the wire (one bit
   in most; in a few, a whole IR mark, a DMX stop bit or an I2S word), forced on the
   recording or made by the injector, and the decoder's verdict must
   change, so a judge that passes everything is caught.
3. **Proofs from the pins to the gates.** For every program and input, one
   clock of the whole chip's RTL equals one clock of a separate
   specification written from the instruction-set document (a SAT proof,
   from every state). It shares the RTL's interface types, and its injector
   part was written after reading the RTL (section 5). After every layout, Yosys proves the post-layout
   netlist equal to the RTL (2,772 signal pairs), and the SRAM models used
   in the proofs equal IHP's.
4. **Timing read off the listing, and bugs planted everywhere.** An
   instruction takes one tick plus its delay unless it waits, so a checker
   follows every path through a loop and adds the ticks; a
   `; @period y + 4` comment (Y being a register the host loads) makes
   assembly fail if any path takes another time
   ([`TIMING.md`](../examples/TIMING.md) covers all 113 programs). 755 bugs
   are planted as code, and the build fails if any survives
   ([`verification-layers.md`](verification-layers.md)): 63 in the
   hardware (51 in the core RTL, 5 in the gate netlist, 3 in the UART
   bring-up, 2 in the SPI host port and 2 in the memory description), 3 in the
   specifications, 14 in host drivers and 675 in firmware. The AI
   assistant that wrote most of the RTL also chose the bugs planted in it.

Every real bug the checks found is listed, with the layer that found it, in
section 5 of [`design-and-verification.md`](design-and-verification.md);
[`bug-ledger.md`](bug-ledger.md) tells thirteen of
them in full.

<!-- summary:begin -->
| What was checked | Result | Evidence |
|---|---|---|
| One clock of the chip's RTL equals one clock of a separate specification, for every state and every input (it shares the RTL's interface types; its injector part was written after reading the RTL) | proved (SAT) | [`sim/test_formal.ml`](../sim/test_formal.ml) |
| The gate netlist equals the RTL, after layout | proved, 2,772 signals (v2.6 layout) | [`gl_equiv/`](../gl_equiv) |
| Chip-level tests through the SPI port and the pins, on the RTL | 168 | [`test/test.py`](../test/test.py) |
| Of those, judged by a decoder this project did not write | 135, and in 132 a fault on the wire must change the verdict | [`test/sigrok.py`](../test/sigrok.py) |
| The chip-level tests on the gate netlist | 168 of 168 (v2.6 layout) | [`gl_test`](../.github/workflows/gds.yaml) |
| Tests with the layout's cell delays, at three corners | 36 of 36 (v2.6 layout) | [`gl_sdf`](../.github/workflows/gds.yaml) |
| Blind census, three pre-registered rounds: hand-ins that pass their hidden test, judged by an outside decoder | 60 of 62 | [`flex/RESULTS3.md`](../flex/RESULTS3.md) and the two before it |
| Those 60, and the pilot's 3 programs, replayed on the RTL: the same pin events on the same clock as the reference model, and the same received words (`census_rtl`) | 63 of 63 | [`flex/run_on_chip.py`](../flex/run_on_chip.py) |
| The 24 of those 60 first judged at 48 or 50 MHz, re-judged at 40 MHz under a pre-registered rule: at the task's wire rate, only with the wire slowed, failing | 11, 10, 3 | [`flex/REJUDGE40-RESULTS.md`](../flex/REJUDGE40-RESULTS.md) |
| Bugs planted on purpose, all caught | 755: 63 hardware, 3 specification, 14 driver, 675 firmware | [`verification-layers.md`](verification-layers.md) |
| Setup slack at 40 MHz, slow corner | +3.73 ns (v2.6 layout) | [`metrics.md`](metrics.md) |
| Hold slack, fast corner | +0.060 ns (v2.6 layout) | [`metrics.md`](metrics.md) |
| DRC, LVS, antenna, slew and capacitance violations; Tiny Tapeout precheck | 0; passes (v2.6 layout) | [`metrics.md`](metrics.md) |
<!-- summary:end -->

The table is [`metrics.md`](metrics.md)'s, copied by a script; CI fails if
a copy or a count is wrong. That file has every layout's figures: v2.6 is
30,367 standard cells, 2,094 flip-flops and 5 SRAM macros, 47.4% utilised,
6.55 mW by the flow's power estimate (OpenSTA after routing, typical
corner at 1.20 V and 25 C, a 40 MHz clock, the tool's default switching
activity rather than a simulated workload, the SRAM macros included).

## 5. What this project does not claim

- **Silicon.** Everything is simulation, formal proof, a finished layout
  and an emulated board. Nothing has run on an FPGA or on a chip, and
  40 MHz rests on static timing analysis. Slack moves by about a nanosecond
  from one layout run to the next.
- **That the injector was free.** v2.6's first layout missed 40 MHz by
  0.06 ns, on the injector's own paths, and the second left one pin over its
  slew limit. The third, kept, is clean, with 3.73 ns of setup slack at the
  slow corner where v2.5 has 4.45, and 0.060 ns of hold slack at the fast
  one where v2.5 has 0.094.
- **More than 40 MHz.** v2.4 claimed 50 MHz with two threads; that is
  retired. No RTL or gate-level test runs the chip above 40 MHz. 24 of the
  60 blind census passes were first judged on the reference model at 48 or
  50 MHz; at 40 MHz, 10 of them pass only with the wire slowed and 3 fail
  (section 1).
- **A 10BASE-T receiver to the standard.** At 40 MHz it takes every frame
  with each edge up to 6 ns from its place, against the 13.5 ns the
  standard asks (IEEE Std 802.3, clause 14.3.1.3.1), so it needs a clean, short link. It has been tested only
  against a sender written here.
- **A blind specification of the injector.** The description its proofs
  compare with the RTL was written after reading the RTL. The rest of that
  specification was written from the instruction-set document.
- **Analogue faults.** The injector moves in whole clock cycles, on one
  pin, for at most 255 cycles at a time.
- **Every side of every protocol.** USB is low speed and host only, and the
  CAN node sends no error frames. Receiving is the thinner side of the
  blind evidence: 11 of the 62 hand-ins only receive, 9 of them from round
  3's second part, ten receivers drawn at random from twenty roles this
  project listed, all ten passing.
- **That people would do as well as the census's programmers.** They were
  AI agents, not people (section 6), and the census was judged on the
  reference model; its passing programs replay on the RTL with the same pin
  events on the same clock and the same received words.

The rest is in section 7 of
[`design-and-verification.md`](design-and-verification.md).

## 6. How I used AI tools

Most of the RTL, firmware, tests and documents were written by Anthropic's
Claude working as a coding assistant in this repository; about nine in
ten commits carry its co-author line. I set the goals, chose what to
build and what to leave out, and approved every change before it was
pushed. Among my decisions: freezing the hardware at v1.4 and reopening it
only for protocols that needed it, then freezing it again at v2.3 and
reopening it three times, for v2.4 to bring PXX1 onto the chip, for v2.5's
four threads and for v2.6's output injector; repairing the layout's slew
and capacitance warnings before submitting; making the pre-registered
blind census the headline evidence; and the direction of the demo page.

AI also ran parts of the verification. In the census, the examiners
and programmers were AI agents, each in a fresh session; the programmers
never saw the repository, so they stand in for a newcomer with only the
documents, and a person remains the better test. In rounds 1 and 2 the
programmers were Claude, the same model family as the assistant, which
could share its blind spots about the documents it wrote. In coverage closure, the assistant read the
random tests' coverage report and wrote directed scenarios for the gaps,
judged by the reference model
([`coverage-closure.md`](coverage-closure.md)). A second model, Google's
Gemini, reviewed some changes and audited the counts in these documents
against the repository.

**How round 3's programs were made.** Round 3 changed the programmer to
answer that gap ([`RESULTS3.md`](../flex/RESULTS3.md)). Its five Part A
programs (Compact JTAG, J1850 VPW, Sony SIRC, the SLE 4442 card and SDQ)
were written by Google's Gemini, model Gemini 4 Neon, run through Google's
Antigravity agent environment, one session at a time. Each session opened
in a folder outside the repository holding only the task sheet,
[`isa.md`](isa.md) and the simulator, with round 2's programmer brief word
for word, and handed in once; each took 6 to 10 minutes and 14 to 17
simulator runs. The examiners, who wrote each task sheet and hidden test
from the public specification and the outside decoder, and the reviewer,
who read every sheet and test before any programmer started, were fresh
Claude sessions, as before. The assistant ran the round as organiser: it
built the kits, launched each session, judged each hand-in with its hidden
test on five seeds, and read every transcript. No hand-in was edited.
Every programmer stayed inside its folder, and an audit of the examiners'
and reviewer's transcripts found no read of the firmware or host driver.
The departures, each reported in full in `RESULTS3.md`: the examiners took
pins and clocks from the repository's tests, where the README gives none
(all five pins match those tests, and every clock but Compact JTAG's 50
MHz); the review found two cases of values copied from tests, a SIRC address and
receiver hold and an SDQ session, and both were changed before any
attempt; a message was typed into the Compact JTAG programmer's session a
minute after its hand-in, and changed no file; and SIRC's judge loads
IRMP's library, which the examiner compiled on macOS from sigrok's
unchanged source. Its Part B (ten receivers: USB Power Delivery, CAN,
J1850 VPW, UART, SIRC, Wiegand, RC-6, S/PDIF, TDM audio and PS/2) ran the
same way, all ten passing on their first counted hand-in, with 17 to 40
simulator runs each. Two sessions, USB Power Delivery's and S/PDIF's
first, stopped on the agent environment's usage quota before handing in;
each protocol was relaunched as a fresh session with the same brief. The
platform later revived the stopped USB Power Delivery session on its own,
and that session's files were set aside unread and unjudged. Whether this
repository is in Gemini's training data is not known.

**v2.6's injector** was divided between two companies' models. Claude wrote
its specification, OpenAI's GPT-6.3 (run through Codex) wrote the RTL, the
reference model and the first tests from it, and Claude reviewed and
integrated them, fixed one case (a window left armed for good when its
timing was rewritten part way) and wrote the second description that the
proofs compare the RTL with, after reading the RTL. The CAN checker that judges its demonstration was written by a
separate GPT-6.3 session that saw none of the firmware, the driver or the
tests.

**The five-receiver scorecard, the CAN finding and the 40 MHz re-judge**
were divided the same way. Claude wrote the scorecard's pre-registration
([`scorecard-prereg.md`](scorecard-prereg.md)), committed before any run.
OpenAI's GPT-6.3 Astra, run through Codex, built the bench, the planner,
the classifier and the verifier, ran the sweep and wrote the first report
(commits `085be0e` and `b2bb3aa`); Claude edited the report. The
scorecard's runs showed the CAN controller storing wrong bytes for a clean
frame, and that session traced them to the controller's temporary byte
index. Claude wrote the standalone reproduction and the one-line patch
([`can-finding.md`](can-finding.md), commit `c1cecfe`). Google's Gemini 4
Neon, through Antigravity, searched the upstream trackers and the copies of
the controller; Claude then checked the two tracker reports, the upstream
history and four copies by hand, and they are linked at fixed commits.

For the 40 MHz re-judge, Claude wrote the pre-registration
([`REJUDGE40.md`](../flex/REJUDGE40.md)), committed before the run. GPT-6.3
Astra wrote the harness, ported each judge to 40 MHz under that rule and
ran it ([`flex/rejudge40/`](../flex/rejudge40)), then restated the judges'
self-tests in time under an addendum it committed before that rerun; Claude
reviewed the results, checked that every fixture the old self-tests
expected to fail but a 40 MHz judge accepted is legal at 25 ns, and wrote
the counts into these documents.

A cold review of the write-up was run the same way: a fresh GPT-6.3 Astra
session with no context from the work, read-only, asked to read the entry
as a skeptical judge. Its report is kept unedited apart from paths and
dashes ([`review-2026-12-21.md`](review-2026-12-21.md)); Claude made the
fixes listed at its end, and I decided the ones it left to me.
A second cold review the next day was by a fresh Claude agent
([`review-2026-12-22.md`](review-2026-12-22.md)); a different Claude session
checked its six factual errors at their sources and fixed them.
The same day two more fresh Claude agents, one after the other, followed the
setup instructions from new clones; what failed and what was fixed is in
[`submission-checklist.md`](submission-checklist.md#the-setup-instructions-followed-from-a-fresh-clone).

The counts the review found untraced were then regenerated by a further
Astra session, which wrote `flex/counts.py` and its output
[`flex/COUNTS.md`](../flex/COUNTS.md); Claude brought the stale counts
it found into these documents.

The scorecard's second round, seven more receivers under rules committed
first ([`scorecard2.md`](scorecard2.md)), was built by a Claude agent. A
different Claude agent, which had not built it, reviewed it, reran it and
wrote [its findings](review-scorecard2.md). A third Claude session made
the corrections. Two earlier attempts with GPT-6.3 Astra were stopped by
its provider's content filter before they committed anything. A sixth
core, added after those results at the reviewer's suggestion under its own
[addendum](scorecard2-addendum.md), was built by another Claude agent and
[reviewed](review-scorecard2-wbuart.md) by one that had not built it;
again a further Claude session made the corrections.

The replay of the scorecard's saved frames through sigrok's own decoders
([`scorecard-sigrok.md`](scorecard-sigrok.md)) was made the same way, under
rules committed first. One Claude agent wrote the rules and another built
the runner and ran it. A third, which had done neither, recounted and
replayed it with its own code and wrote
[its findings](review-scorecard-sigrok.md); a further Claude session made
the corrections. An earlier attempt with GPT-6.3 Astra was stopped by its
provider's content filter before it committed anything.

Two smaller pieces came with them. GPT-6.3 Astra put the injector into the
playground and rewrote the 13 census programs that miss their task's wire
rate at 40 MHz ([`RETIMED40.md`](../flex/RETIMED40.md)). Those were written
with full access to the project, not blind, and are not in the census
counts. Claude replayed them, read every change to a judge, checked the
playground's traces against the native model, and corrected one sentence.

Nothing reached `main` without my explicit approval, given for each push
on its own.

None of this asks you to trust the AI's judgement. The protocols are
judged by decoders and device models other people wrote, and the proofs
run in established tools (Z3, Yosys). The second specification the proofs
check against was also written with the assistant, but from the
instruction-set document and separately from the RTL. Its mistakes do get
through: after v2.4, the second model's audit found counts in these
documents that still described v2.3, fixed in commits
[`a85d154`](https://github.com/tavelarocque/protocol-emulator/commit/a85d154)
and
[`5bf5d16`](https://github.com/tavelarocque/protocol-emulator/commit/5bf5d16), and CI recomputes the
catalogue count on every push.

## Where to find everything

| Asked for | Where |
|---|---|
| RTL, tests, passing GDS and precheck | `hw/`, `sim/`, `test/`; the `gds` workflow |
| Architecture and instruction set | [`isa.md`](isa.md), [`info.md`](info.md), [`firmware.md`](firmware.md) |
| Assembler, simulator, example programs | `model/asm.ml`, `bin/pe_sim.ml`, [`examples/`](../examples) |
| Timing checker, and every loop's time | [`timing/timing.ml`](../timing/timing.ml), [`examples/TIMING.md`](../examples/TIMING.md) |
| Flexibility evidence | [`flex/COVERAGE.md`](../flex/COVERAGE.md), [`flex/RESULTS.md`](../flex/RESULTS.md), [`flex/RESULTS2.md`](../flex/RESULTS2.md), [`flex/RESULTS3.md`](../flex/RESULTS3.md) |
| Verification write-up | [`design-and-verification.md`](design-and-verification.md), [`verification-layers.md`](verification-layers.md) |
| Interactive demo and playground | [`demo.html`](demo.html), [`playground.html`](playground.html) |
| Host and program loading | [`info.md`](info.md); `host/protocol_emulator.py` and the other drivers in `host/` |
| Reproducing | `./reproduce.sh`; [`running.md`](running.md) |
