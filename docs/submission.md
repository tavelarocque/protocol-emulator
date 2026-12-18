# Submission summary

Tave La Rocque

A programmable I/O chip: a four-thread CPU in the style of the RP2040's PIO,
whose instructions read pins, write pins and count clock cycles. Nothing in
the hardware knows what UART, SPI or I2C is; every protocol is a program,
loaded over an SPI port at run time, driving 8 protocol pins that are each
input, push-pull or open-drain. Each thread has 256 words of program memory
in its own SRAM macro, and a fifth holds a 1024-word packet buffer. Beside
PIO's side-set (pin writes made alongside another instruction) and
per-instruction delay field, it adds waits that time out, a CRC register,
a bit sampler that recovers a sender's clock, and CHAIN, which feeds thread
0's output to thread 1. It is written in Hardcaml and designed for
tapeout on Tiny Tapeout's IHP 130 nm CMOS5L process, 8x4 tiles; it passes
the Tiny Tapeout precheck. It declares a 40 MHz clock, and timing closes
at 40 MHz at every corner, with 4.45 ns to spare at the slow one; slack
moves by about a nanosecond from one layout run to the next
([`metrics.md`](metrics.md)). v2.4 claimed 50 MHz with two threads; four
threads are laid out at 25 ns instead.

![The chip: an SPI host port, four threads each with its own program memory and FIFOs, the packet buffer, the bit sampler and 8 protocol pins](img/architecture.svg)

This page takes five minutes. Every claim links to its evidence, and the
full argument is in [`design-and-verification.md`](design-and-verification.md).

**What is new here.** Three methods, each described below: a
pre-registered blind census that measures flexibility on protocols nobody
here chose; outside decoders as judges, each required to change its
verdict when one bit is forced wrong on the wire; and loop timing read off
the listing, where a `; @period` comment makes assembly fail if any path
through a loop takes another time.

## 1. Flexibility: protocols nobody here chose

The competition's main question is whether the chip can be reprogrammed for
protocols it was not designed for. Protocols this project picked cannot
answer that, so the answer here comes from lists and judges it did not
write.

**A blind census.** Three pre-registered rounds, with rules fixed and pushed
before each attempt and each draw ([`PREREG.md`](../flex/PREREG.md),
[`PREREG2.md`](../flex/PREREG2.md), [`PREREG3.md`](../flex/PREREG3.md)),
took protocols from sigrok's and
DSView's decoder lists, and in one part from this repository's own, in an
order set by a public randomness beacon wherever there was a draw. For
each one, an AI examiner in a fresh session wrote a task sheet and a
hidden test, and showed the test fails broken waveforms before any firmware
existed. An AI programmer in another fresh session, never shown the
repository, got only the task sheet, the instruction set
([`isa.md`](isa.md)) and the simulator. The hidden test handed the
recorded pins to the catalogue's own decoder and checked the timing limits
the decoder does not. The agents stand in for a newcomer who has only the
documents; section 4 says how they were run.

| Blind census ([`RESULTS.md`](../flex/RESULTS.md), [`RESULTS2.md`](../flex/RESULTS2.md), [`RESULTS3.md`](../flex/RESULTS3.md)) | Passed | Predicted in advance |
|---|---|---|
| Round 1: 20 drawn from sigrok's list (2 need more than 8 pins) | 18 of 18 attempted | 12 to 16 of 20 |
| Round 2, Part A: every remaining sigrok and DSView decoder | 8 of 9 attempted | 6 to 9 of 10 |
| **Protocols chosen by the outside lists** | **26 of 27 attempted** | |
| Round 2, Part B: 20 of this repository's own protocols, rebuilt blind | 19 of 20 (CAN as a transmitter only) | 17 to 20 of 20 |
| Round 3, Part A: the 5 catalogue protocols no round had written blind, programmers from another company's model | 5 of 5 | 4 or 5 of 5 |
| Round 3, Part B: 10 receivers drawn from 20 receiving roles of this repository's protocols, the same programmers | 10 of 10 | 6 to 9 of 10 |
| All blind hand-ins | 60 of 62 | |

Eight protocols were named in advance as the likeliest to fail. The six
that fit on 8 pins (FlexRay, LPC, AC'97, the SD card's native bus, FSI and
CAN FD) all passed; the other two, the Z80 and Intel 8048 memory buses,
need 11 and 14 parallel lines. Round 3 named Compact JTAG as its likeliest
to fail; it passed, at 195 instructions. Its Part B named CAN, USB Power
Delivery and S/PDIF; all three were drawn, and all three passed. A blind
program took a median of 18 simulator runs (6 to 46) from task sheet to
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
chip, in simulation, each judged by the catalogue's own decoder**: 34
written blind (31 in the census, 3 in its pilot), the other 34 only in the
repository's chip-level tests. Separately, 10 receivers have been written
blind, in round 3's Part B; they are counted on their own, not in the 34.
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

**Faults on demand (v2.6).** An emulator that can only behave well tests
half of the device at the other end. v2.6 adds an output injector: the host
names a pin, an edge to count to and a window of clock cycles, and the pad
shows the opposite of what the program wrote for that window, once. The
program is unchanged and cannot tell, so the firmware that sends a
protocol right can also send it with one bit wrong or one edge late. In
[`examples/glitch`](../examples/glitch), one data bit of a CAN frame is
inverted on the wire: the other node leaves the frame unacknowledged and a
separate checker finds the CRC wrong. One bit of an SBUS message is
inverted the same way, and sigrok's decoder reports one parity error, on
that byte. In both, the planned bit is the only one that differs, and the
same message before and after decodes clean. The equivalence proofs cover
the injector, and each of 14 bugs planted in it is caught by the proofs and
by simulation. It moves in whole clock cycles, on one pin, for at most 255
cycles at a time, and its layout is not signed off yet: the layout figures
below are v2.5's.

## 2. How it was designed and verified

**After v1.4, the hardware changed only when a protocol could not be done
without it, and then by a part that is not that protocol's**, with two
exceptions below. For 10 Mbit Ethernet, simulated at 40 MHz, four clocks a
bit, v2.1 and v2.2 added a packet buffer, self-refilling shift registers, a
CRC register with any polynomial and a bit sampler that recovers a sender's
clock; the frame is still a program. v2.4's ALU came from PXX1. The
exceptions, which no protocol needed, are v2.4's pin capture, which records
the pins into the packet buffer every clock cycle, so the chip can act as its
own logic analyser, and v2.6's output injector. Every earlier program runs
unchanged on every later version.

Four methods carry the verification; the first is the one this project
adds.

1. **The census as a verification method.** It measures flexibility
   instead of asserting it, and its own instruments are checked: each hidden
   test had to reject broken waveforms before use, and rounds 1 and 2's were
   then run against mutated copies of the passing programs, rejecting 190 of
   225 (84%), with every survivor traced. Predictions were recorded before
   the results, rounds 2 and 3's transcripts were audited for reads outside
   the kit, and an
   ablation ran the first eight protocols five times each, once on the full
   chip and twice each without the delay field and without side-set (40 of
   40 passed, some programs at twice the length). Finally, all 60 passing
   hand-ins of the three rounds, and the pilot's 3
   programs, replay on the Hardcaml RTL through
   the SPI port, matching the reference model cycle for cycle (63 of 63).
2. **Judges this project did not write, with a planted fault.** Of 161
   chip-level tests, 132 hand the recorded pins to an outside decoder
   (sigrok's, or for 55 protocols one it does not ship, fetched at a fixed
   commit), and device models by other people are used where they exist.
   In 129 of the 132, one bit is then forced on the recorded wire and the
   decoder's verdict must change, so a judge that passes everything is
   caught.
3. **Proofs from the pins to the gates.** For every program and input, one
   clock of the whole chip's RTL equals one clock of an independent
   specification written from the instruction-set document (a SAT proof,
   from every state). After every layout, Yosys proves the post-layout
   netlist equal to the RTL (2,713 signal pairs), and the SRAM models used
   in the proofs equal IHP's.
4. **Timing read off the listing, and bugs planted everywhere.** An
   instruction takes one tick plus its delay unless it waits, so a checker
   follows every path through a loop and adds the ticks; a
   `; @period y + 4` comment (Y being a register the host loads) makes
   assembly fail if any path takes another time
   ([`TIMING.md`](../examples/TIMING.md) covers all 113 programs). 741 bugs
   are planted as code, and the build fails if any survives
   ([`verification-layers.md`](verification-layers.md)): 49 in the
   hardware (37 in the core RTL, 5 in the gate netlist, 3 in the UART
   bring-up, 2 in the SPI host port and 2 in the memory description), 3 in the
   specifications, 14 in host drivers and 675 in firmware. The AI
   assistant that wrote most of the RTL also chose the bugs planted in it.

Every real bug the checks found is listed, with the layer that found it, in
section 5 of the report; [`bug-ledger.md`](bug-ledger.md) tells thirteen of
them in full.

## 3. The numbers

| Flexibility | |
|---|---|
| Catalogue protocols that fit 8 pins and run as firmware, judged by the catalogue's decoder | **68 of 68** (72 in the catalogues, 4 too wide) |
| Second tier, counted separately: protocols the catalogues decode on top of another, judged by that decoder | 61 of 62 run (1 made by the chip's program, 2 split, 58 framed by the host driver; [`COVERAGE.md`](../flex/COVERAGE.md#the-second-tier-protocols-stacked-on-another)) |
| Protocols with a program of their own on the chip, one per specification | 100 (71 in the repository's tests, 5 of them since rebuilt blind; 29 first written blind) |
| Protocols in the repository's chip-level tests | 122 (those 71, and 51 devices such as EEPROMs, radios and sensors, driven through the same engines) |
| Blind hand-ins passing | 26 of 27 on protocols the outside lists chose; 60 of 62 in all three rounds; 63 of 63 programs, with the pilot's 3, match the RTL cycle for cycle |

| Verification | |
|---|---|
| Chip-level cocotb tests | 161, of which 132 judged by an outside decoder, 129 with a forced fault |
| Planted bugs | 741, all caught: 49 hardware, 3 specification, 14 driver, 675 firmware |
| Hidden-test mutants rejected | 190 of 225 (84%) |
| Timing checker against the reference model | 190,550 loop turns of 300 random programs |
| Post-layout cell-delay simulation (`gl_sdf`) | 11 tests at 3 corners, 33 of 33 pass |

| Layout (v2.5, [`metrics.md`](metrics.md)) | |
|---|---|
| Area | 8x4 tiles; 29,589 standard cells, 2,033 flip-flops, 5 SRAM macros; 46.5% utilised |
| Timing at a 25 ns target | met at every corner: +4.45 ns setup slack (slow), +0.094 ns hold slack (fast) |
| Checks | 0 DRC, LVS, antenna, slew or capacitance violations; Tiny Tapeout precheck passes |
| Power | 6.37 mW typical |

**What this does not show.** Everything is simulation, formal proof and an
emulated board: nothing has run on an FPGA or on silicon, and 40 MHz rests
on static timing analysis. The MVB test clocks the chip at 48 MHz, which the
same analysis of the same layout also meets, with 0.29 ns of setup slack at
the slow corner. The Ethernet receiver needs a clean, short link
and has been tested only against a sender written here; USB is low speed
and host only. Receiving was the thinner side of the blind evidence until
round 3's second part: 11 of the 62 hand-ins only receive, 9 of them from
that part, ten receivers drawn at random from twenty roles this project
listed, all ten passing, and their programs replay on the RTL cycle for cycle. The census was judged on the reference model,
and its programmers were AI agents, not people (section 4). The rest is in
section 7 of the report.

## 4. How I used AI tools

Most of the RTL, firmware, tests and documents were written by Anthropic's
Claude working as a coding assistant in this repository; about nine in
ten commits carry its co-author line. I set the goals, chose what to
build and what to leave out, and approved every change before it was
pushed. Among my decisions: freezing the hardware at v1.4 and reopening it
only for protocols that needed it, then freezing it again at v2.3 and
reopening it twice, for v2.4 to bring PXX1 onto the chip and for v2.5's
four threads; repairing the layout's slew
and capacitance warnings before submitting; making the pre-registered
blind census the headline evidence; and the direction of the demo page.

AI also ran two parts of the verification. In the census, the examiners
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
MHz); the review found two values copied from tests, a SIRC address and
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

None of this asks you to trust the AI's judgement. The protocols are
judged by decoders and device models other people wrote, and the proofs
run in established tools (Z3, Yosys). The second specification the proofs
check against was also written with the assistant, but from the
instruction-set document and separately from the RTL. Its mistakes do get
through: after v2.4, the second model's audit found 23 counts in these
documents that still described v2.3, now fixed, and CI recomputes the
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
| Reproducing | `./reproduce.sh`; "Running" in the [README](../README.md#running) |
