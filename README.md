![](../../workflows/gds/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/ocaml/badge.svg)

# protocol-emulator

**A protocol emulator that can also act as the faulty part.** Each protocol
on this chip is a program, and an injector beside the pads, separate from
that program, changes one selected bit while the program sends the exact
same frame. Pointed at five receivers written by other people, it
rediscovered a flaw in the OpenCores CAN controller that was reported in
2009 and never fixed (in RTL simulation of the pinned version). In a
pre-registered blind census judged by outside decoders, 26 of 27 protocols
selected from external lists passed, 20 of them at full wire speed with the
chip clocked at or below its 40 MHz limit.

**Terms.** [sigrok](https://sigrok.org) is an open-source logic-analyser
suite whose protocol decoders, written by other people, read recorded pins
and report what they decode and any error. SBUS is the inverted serial bus
a radio-control receiver uses to pass its channels to servos and flight
controllers, with a parity bit on every byte. The blind census is three
pre-registered rounds in which each protocol's program was written blind,
from a task sheet, the instruction-set document and the simulator alone,
then judged by a hidden test that hands the recorded pins to an outside
decoder ([below](#the-blind-census)).

![An SBUS byte sent twice by the same firmware. Injector off, 0x37 is on the wire. Injector armed, one bit is inverted, 0x3F is on the wire, and sigrok reports a parity error](docs/img/glitch.svg)

<!-- video link goes here once the 2-minute cut is uploaded -->
[The playground: the firmware running in your browser](https://tavelarocque.github.io/protocol-emulator/playground.html)
· [The judge card: one page](docs/judge-card.md)
· [The submission summary](docs/submission.md)
· [A tour in one page](https://tavelarocque.github.io/protocol-emulator/tour.html)

| Claim | One number | Evidence |
|---|---|---|
| Protocols are programs, not gates | **68 of 68** protocols in sigrok's and DSView's catalogues that fit 8 pins run as firmware on the chip in simulation, each judged by the catalogue's own decoder | [`flex/COVERAGE.md`](flex/COVERAGE.md) |
| Flexibility, measured blind | **26 of 27** protocols chosen by outside lists, **60 of 62** hand-ins overall, pass their hidden test, three pre-registered rounds; with the chip clocked at or below 40 MHz, 25 of 27 and 57 of 62 (20 and 47 at the task's full wire rate) | [`flex/RESULTS3.md`](flex/RESULTS3.md) and the two before it, [`flex/REJUDGE40-RESULTS.md`](flex/REJUDGE40-RESULTS.md) |
| It lies on purpose, firmware unchanged | **1** chosen bit inverted at the pad: the CAN frame is not acknowledged, sigrok reports the SBUS parity error | `test_glitch_can`, `test_glitch_sbus` |
| Bugs planted to test the tests | **755 of 755** caught | [`docs/verification-layers.md`](docs/verification-layers.md) |
| The same tests on the gates | **168 of 168** on the v2.6 netlist | [`gl_test`](.github/workflows/gds.yaml) |
| Designed for tapeout | timing closes at **40 MHz** at every corner; **0** DRC, LVS and antenna violations | [`docs/metrics.md`](docs/metrics.md) |

The chip has four CPU threads that read pins, write pins and count clock
cycles. UART, CAN, a low-speed USB host or 10 Mbit Ethernet (over a clean,
short link) is a program loaded over SPI, at most 256 instructions to a
thread, so a new protocol needs a new program and not a new chip. Up to four
run at once when each takes one thread; some take more (RailCom's locomotive
decoder takes two, one to read the track and one to answer). It is an entry for the
[Jane Street protocol emulator competition](https://blog.janestreet.com/protocol-emulator-asic-competition/)
by Tave La Rocque, written in Hardcaml and designed for tapeout through
[Tiny Tapeout](https://tinytapeout.com) on IHP 130 nm CMOS5L (8x4 tiles).
Timing closes at 40 MHz at every corner of its layout, with +3.73 ns of
setup slack at the slow corner and +0.060 ns of hold slack at the fast one,
the thinnest margin. The RTL tests clock it at 40 MHz or less. 24 of the 60
blind passes were first judged on the reference model at 48 or 50 MHz;
re-judged at 40 MHz under a pre-registered rule, 11 of them still meet
their task's wire rate, 10 only a slower one, and 3 fail
([`flex/REJUDGE40-RESULTS.md`](flex/REJUDGE40-RESULTS.md)).

## How it differs from PIO

It starts from the RP2040's PIO, and departs from it where PIO is weakest
for protocol emulation:

| | RP2040 PIO | This core |
|---|---|---|
| Waiting on a pin | blocks forever | optional timeout, jumps to a per-thread vector |
| I2C / open-drain | emulated by toggling pin direction | per-pin open-drain mode in hardware |
| Bit timing | fractional clock divider | counter loops, value supplied by the host at run time |
| Program loading | internal bus | SPI port, so any external host can load firmware |
| Undefined encodings | some are reserved | none: every 16-bit word is a defined instruction |
| Program memory | 32 words, shared by four state machines | 256 words per thread, in SRAM |
| CRC | none in PIO; the DMA sniffer has two fixed polynomials, over the words DMA moves | a register per thread, any polynomial up to 32 bits, that follows the shifted bits |
| Data faster than the host | DMA in the microcontroller | a 1024-word buffer, played and recorded by the chip |
| Recovering a sender's clock | in the program, which needs many clocks to the bit | a bit sampler on both clock edges, for codes at four clocks to the bit |
| A fault on the wire | a second program that sends it | the injector, with the program unchanged |

Why each one matters, with the tests that show it:
[`docs/architecture.md`](docs/architecture.md).

## What the competition asks for

| | | Where |
|---|---|---|
| ✅ | RTL | [`hw/`](hw) (Hardcaml), [`src/`](src) (the Verilog it generates) |
| ✅ | Tests | [`test/`](test) (chip level, on the RTL and the gates), [`sim/`](sim) (model, differential, proofs) |
| ✅ | GDS, and the Tiny Tapeout precheck passing (v2.6 layout) | the [`gds` workflow](../../actions/workflows/gds.yaml); every figure in [`docs/metrics.md`](docs/metrics.md) |
| ✅ | Architecture and instruction set | [below](#architecture), [`docs/isa.md`](docs/isa.md), datasheet in [`docs/info.md`](docs/info.md) |
| ✅ | Assembler and simulator | [`model/asm.ml`](model/asm.ml), [`bin/pe_sim.ml`](bin/pe_sim.ml), and the [playground](https://tavelarocque.github.io/protocol-emulator/playground.html) |
| ✅ | Example programs | [`examples/`](examples), one file to a protocol engine |
| ✅ | Verification write-up | [`docs/submission.md`](docs/submission.md), [`docs/design-and-verification.md`](docs/design-and-verification.md) |

## One wrong bit, on purpose

Something that stands in for a device should also be able to misbehave like
one, because that is how you test what is at the other end. v2.6's output
injector takes a pin, an edge to count to and a window of clock cycles; for
that window the pad shows the opposite of what the program wrote, once. On a
push-pull pin the program cannot tell, so it goes on to send the check that was right for the
data it meant, and the receiver's own error check has to find the damage.

| [`examples/glitch`](examples/glitch), unchanged firmware | Clean | Armed for one bit | Left alone |
|---|---|---|---|
| CAN frame, `01 02 03` | acknowledged, CRC right | `01 06 03` on the wire, CRC wrong, not acknowledged | acknowledged, CRC right |
| SBUS message, 25 bytes | no error | byte 6 reads `3F` for `37`, one parity error | no error |

sigrok judges SBUS. sigrok's CAN decoder reads the frame but does not check
its CRC, so that verdict comes from the node on the bus and from a separate
checker, [`flex/can_check`](flex/can_check). Both run on the chip's RTL
through its SPI port (`test_glitch_can`, `test_glitch_sbus`), and
`python3 examples/glitch/glitch.py` runs both on the reference model.

## The blind census

Can it be programmed for a protocol it was not designed for? Asking that of
protocols we picked would prove little, so it was measured, as a
verification method of its own: **a pre-registered blind census.**

1. The rules, and the future drand beacon that would order each draw, were
   pushed before the beacon existed and before any task sheet was written
   ([`PREREG.md`](flex/PREREG.md), [`PREREG2.md`](flex/PREREG2.md),
   [`PREREG3.md`](flex/PREREG3.md)). Protocols came from sigrok's and
   DSView's decoder lists, which this project did not write, and in one
   part from this repository's own.
2. Each was written blind, in a fresh session that had never seen this
   repository, from a task sheet, the instruction-set document and the
   simulator alone.
3. A hidden test handed the recorded pins to the outside decoder and
   checked the timing the decoder does not. Each hidden test first had to
   reject broken waveforms.

| Blind census | Passed | At 40 MHz or below: at the task's rate | At 40 MHz or below: at least slowed |
|---|---|---|---|
| Protocols the outside lists chose, so nobody here chose them | **26 of 27** | 20 of 27 | 25 of 27 |
| This repository's own protocols, rebuilt blind (CAN as a transmitter only) | 19 of 20 | 15 of 20 | 18 of 20 |
| The 5 catalogue protocols no round had written blind | 5 of 5 | 4 of 5 | 5 of 5 |
| 10 receivers drawn from 20 roles | 10 of 10 | 8 of 10 | 9 of 10 |
| All hand-ins, three rounds | **60 of 62** | 47 of 62 | 57 of 62 |

CAN's pass in the second row reads the bus 4 cycles into each bit rather
than at the sheet's sample point, which agrees only because the test's
other nodes switch at bit starts
([`RESULTS2.md`](flex/RESULTS2.md#how-hard-the-judges-are)).

The last two columns re-judge at 40 MHz the 24 passes first judged at 48
or 50 MHz, under rules pushed before the run ([`REJUDGE40.md`](flex/REJUDGE40.md)),
with the census record unchanged; the other 36 were judged at 40 MHz or
less and count as before. The results, and where they can be read two
ways, are in [`REJUDGE40-RESULTS.md`](flex/REJUDGE40-RESULTS.md).

CI reruns those 60, and the pilot's 3 programs, on the RTL: the same pin
events on the same clock as the reference model, and the same received
words, on the recorded cases (`census_rtl`, 63 of 63).

The two failures, FrSky PXX1 and low-speed USB, are reported in full
([`RESULTS.md`](flex/RESULTS.md), [`RESULTS2.md`](flex/RESULTS2.md),
[`RESULTS3.md`](flex/RESULTS3.md)). Who wrote the blind programs, and how
each session was run, is set out in
[`docs/submission.md`](docs/submission.md#1-flexibility-the-blind-census).

**Every protocol in both catalogues that fits 8 pins, 68 of 68, runs as
firmware on the chip in simulation**, each judged by the catalogue's own
decoder; the other 4 of the 72 are parallel buses of 11 to 16 lines. 29 of
the 68 were first written blind; many of the other 39 were rebuilt blind
later, and are not counted. Separately, 10 receivers have been written
blind; they are counted on their own, not in the 29.
[`flex/COVERAGE.md`](flex/COVERAGE.md) lists all 72 with the evidence for
each, and CI recomputes it on every push.

## Verification in one table

<!-- summary:begin -->
| What was checked | Result | Evidence |
|---|---|---|
| One clock of the chip's RTL equals one clock of a separate specification, for every state and every input (it shares the RTL's interface types; its injector part was written after reading the RTL) | proved (SAT) | [`sim/test_formal.ml`](sim/test_formal.ml) |
| The gate netlist equals the RTL, after layout | proved, 2,772 signals (v2.6 layout) | [`gl_equiv/`](gl_equiv) |
| Chip-level tests through the SPI port and the pins, on the RTL | 168 | [`test/test.py`](test/test.py) |
| Of those, judged by a decoder this project did not write | 135, and in 132 a fault on the wire must change the verdict | [`test/sigrok.py`](test/sigrok.py) |
| The chip-level tests on the gate netlist | 168 of 168 (v2.6 layout) | [`gl_test`](.github/workflows/gds.yaml) |
| Tests with the layout's cell delays, at three corners | 36 of 36 (v2.6 layout) | [`gl_sdf`](.github/workflows/gds.yaml) |
| Blind census, three pre-registered rounds: hand-ins that pass their hidden test, judged by an outside decoder | 60 of 62 | [`flex/RESULTS3.md`](flex/RESULTS3.md) and the two before it |
| Those 60, and the pilot's 3 programs, replayed on the RTL: the same pin events on the same clock as the reference model, and the same received words (`census_rtl`) | 63 of 63 | [`flex/run_on_chip.py`](flex/run_on_chip.py) |
| The 24 of those 60 first judged at 48 or 50 MHz, re-judged at 40 MHz under a pre-registered rule: at the task's wire rate, only with the wire slowed, failing | 11, 10, 3 | [`flex/REJUDGE40-RESULTS.md`](flex/REJUDGE40-RESULTS.md) |
| Bugs planted on purpose, all caught | 755: 63 hardware, 3 specification, 14 driver, 675 firmware | [`verification-layers.md`](docs/verification-layers.md) |
| Setup slack at 40 MHz, slow corner | +3.73 ns (v2.6 layout) | [`metrics.md`](docs/metrics.md) |
| Hold slack, fast corner | +0.060 ns (v2.6 layout) | [`metrics.md`](docs/metrics.md) |
| DRC, LVS, antenna, slew and capacitance violations; Tiny Tapeout precheck | 0; passes (v2.6 layout) | [`metrics.md`](docs/metrics.md) |
<!-- summary:end -->

The numbers are copied from [`docs/metrics.md`](docs/metrics.md) by a
script, and CI fails if a copy or a count is wrong. How the layers join
into one argument, the real bugs they found and what they cannot catch:
[`docs/design-and-verification.md`](docs/design-and-verification.md),
[`docs/verification-layers.md`](docs/verification-layers.md),
[`docs/bug-ledger.md`](docs/bug-ledger.md).

## What we don't claim

- **No silicon, no FPGA.** Everything here is simulation, formal proof, a
  finished layout and an emulated demo board. 40 MHz rests on static timing
  analysis.
- **The margins are what one layout run gives.** v2.6's layout has 3.73 ns
  of setup slack at the slow corner and 0.060 ns of hold slack at the fast
  one, both less than v2.5's. Nothing above 40 MHz is claimed.
- **The Ethernet receiver needs a clean, short link.** At 40 MHz it takes
  every frame with each edge up to 6 ns from its place; the standard asks
  for 13.5 ns (IEEE Std 802.3, clause 14.3.1.3.1). It has been tested only against a sender written here.
- **The injector's specification is not blind.** The second description its
  proofs compare with the RTL was written after reading the RTL. It is a
  separate description, and the proof is only as strong as it is.
- **The injector is digital.** One pin, one window of at most 255 clock
  cycles at a time, in whole cycles; no voltages and no edge rates.
- **USB is low speed and host only**, and the CAN node sends no error
  frames.

The full list is section 7 of
[`docs/design-and-verification.md`](docs/design-and-verification.md).

## See it run

[The playground](https://tavelarocque.github.io/protocol-emulator/playground.html)
lets you edit the firmware and run it: the reference model and the assembler
compiled to JavaScript, in one page with no network access
([`docs/playground.html`](docs/playground.html)).
[`docs/demo.html`](docs/demo.html) replays eight recorded runs of the
reference model with the pins as a logic analyser would show them
([view it here](https://htmlpreview.github.io/?https://github.com/tavelarocque/protocol-emulator/blob/main/docs/demo.html)).
Both are simulation only: nothing here has run on hardware.

## Architecture

![Block diagram: host, SPI port and registers, four threads each with its own program memory in SRAM and its own FIFOs, the packet buffer in a fifth SRAM, and the 8 protocol pins with the bit sampler](docs/img/architecture.svg)

The instruction set ([`docs/isa.md`](docs/isa.md)) follows the RP2040's PIO:
every instruction takes one cycle plus a 0 to 15 cycle delay field, so a
program's timing can be read off its listing, and each of the four threads
has its own registers, FIFOs, clock divider and 256-word program memory.
What it adds (the CRC register, the packet buffer, the bit sampler, the
injector), the waveforms of three programs and the six differences from a
soft CPU are in [`docs/architecture.md`](docs/architecture.md).
[`docs/chip.html`](docs/chip.html) shows the v2.5 layout in 3D, with the
reference model running firmware on it.

## Protocols

**100 protocols have a program of their own here**, counted strictly: one
protocol per specification, and only where the chip runs a program of its
own for it. 71 are in this repository's chip-level tests (26 of them since
rebuilt blind as well) and 29 were first written blind. Another 55 device
protocols, such as EEPROMs, radios and a TPM 2.0, run on the same engines
with the framing in the host driver; they are not in the 100. The table of
every protocol, its role, its size in instructions and what judges it is in
[`docs/protocols.md`](docs/protocols.md); the assembly is in
[`examples/`](examples). Each of these counts is generated, with its
members listed, in [`flex/COUNTS.md`](flex/COUNTS.md).

## Repository

`hw/` is the Hardcaml RTL, `model/` the reference model, assembler and
firmware, `test/` the chip-level cocotb tests, `sim/` the OCaml tests and
proofs, `flex/` the blind census, `host/` the MicroPython driver and
`docs/` the write-up. The full map, and how the hardware changed from v1.4
to v2.6, are in [`docs/repository.md`](docs/repository.md).

## Running

With the tools installed, `./reproduce.sh` re-runs most of the checks that
need no layout build and prints one pass or fail line for each, in well over
an hour. Setup (the opam switch, Icarus Verilog and cocotb, Yosys for the
netlist proof, Verilator and Node for the board) and the commands for each
layer are in [`docs/running.md`](docs/running.md).
