# Submission summary

Tave La Rocque

The page to read first; every claim links to its evidence. The full report is
[`design-and-verification.md`](design-and-verification.md).

## The chip, and why it is flexible

**What a program says is what the pins do.** For every program and every
input, one clock of the chip's RTL equals one clock of an independent
specification of the instruction set (a SAT proof), and the gate netlist
after layout equals the RTL (a Yosys proof, rerun after every layout). An
instruction takes one tick plus its delay field unless it waits on a pin or
a FIFO, so a program's timing can be read off its listing. The timing
checker does that: `pe_sim timing` gives how long each loop takes, and a
comment `; @period EXPR` on a loop's label makes assembly fail if any path
through the loop takes another time. [`TIMING.md`](../examples/TIMING.md)
lists every loop of all 67 firmware programs (each UART data bit takes
`y + 4` ticks, where the host loads Y with the divisor less 4); the checker
is tested against the reference model on 190,550 loop turns of 300 random
programs ([`timing/timing.ml`](../timing/timing.ml)).

The chip is a small two-thread CPU in the style of the RP2040's PIO. Its
instructions read pins, write pins and count clock cycles. Nothing in the
hardware knows what UART, SPI or I2C is: every protocol is a program, loaded
over an SPI port at run time, driving 8 protocol pins that are each input,
push-pull or open-drain. It is written in Hardcaml and designed for tapeout on
Tiny Tapeout's IHP 130 nm process, 8x4 tiles.

The hardware changed only when a protocol could not be done without it, and
then by a part that is not that protocol's. For 10 Mbit Ethernet, four clocks
a bit, v2.1 and v2.2 added a packet buffer, self-refilling shift registers, a
CRC register with any polynomial and a bit sampler that recovers a sender's
clock; the frame itself is still a program. The hardware has been frozen at
v2.3 since, and 64 of the 100 protocols in the repository came after that, as
firmware or host framing alone ([`firmware.md`](firmware.md) has the history).

## Every protocol in two outside catalogues

The strongest test of flexibility this project could find is not a sample
but a whole list someone else wrote. sigrok and DreamSourceLab's DSView, two
logic-analyser projects, ship decoders for 72 protocols read from pins
([`flex/COVERAGE.md`](../flex/COVERAGE.md) lists every one with its
evidence, and [`flex/coverage.py`](../flex/coverage.py) recomputes it from the
repository in CI on every push).

| Coverage of sigrok's and DSView's catalogues | |
|---|---|
| Protocols decoded from pins | 72 |
| Parallel buses wider than the chip's 8 protocol pins (GPIB, IEEE-488, Z80, Intel 8048) | 4 |
| **Run on the frozen chip as firmware, each judged by the catalogue's own decoder** | **67 of 68** |
| Failed: FrSky PXX1, whose CRC is a byte-at-a-time table lookup the chip has no exclusive-or for | 1 |

29 of the 67 were written blind, by agents with only the instruction-set
document and the simulator (the census below, and its pilot). Across all 45
passing blind hand-ins, getting from a task sheet to a program that passed a
hidden test took a median of 18 simulator runs (6 to 46), and the programs ran
a median of 59 instructions (13 to 247).

## The census: protocols nobody here chose

Protocols this project chose cannot show whether the chip handles ones it was
not designed for. Two pre-registered blind rounds were built to answer that,
under rules fixed and pushed before each draw ([`flex/PREREG.md`](../flex/PREREG.md),
[`flex/PREREG2.md`](../flex/PREREG2.md)). Each protocol went to an AI agent in
a fresh session that had never seen the repository, with only a task sheet,
the instruction set ([`isa.md`](isa.md)) and the simulator. A hidden test it
never saw gave the recorded pins to an outside decoder and checked the timing
limits the decoder does not.

| Blind census ([`RESULTS.md`](../flex/RESULTS.md), [`RESULTS2.md`](../flex/RESULTS2.md)) | Passed | Predicted | Mutants rejected |
|---|---|---|---|
| Round 1: sigrok 0.7.2 list, drand order (`z80`, `mcs48` > 8 pins) | 18 of 18 attempted | 12 to 16 of 20 | 77 of 90 (86%) |
| Round 2 Part A: remaining upstream sigrok and DSView decoders (`ir_irmp` no runnable judge) | 8 of 9 attempted (`pxx1` CRC fail) | 6 to 9 of 10 | 35 of 40 (88%) |
| Round 2 Part B: 20 of 46 own-firmware protocols, drand order, rebuilt blind | 19 of 20 (`usb_ls` RX fail; CAN TX-only) | 17 to 20 of 20 | 78 of 95 (82%) |
| **Combined across both rounds** | **45 of 47 attempted** | | **190 of 225 (84%)** |

FlexRay, LPC, AC'97, SD native bus, FSI and CAN FD, named in advance as the
likeliest to fail, all passed. Every mutation survivor across both rounds was
traced and stayed within its task sheet's limits. In Round 1's ablation (first
8 passes attempted again without the delay field or side-set), all 40 attempts
passed: without delay some programs doubled (`rc_encode`: 20 and 29 instructions
vs. 51 and 55), and without side-set `maple_bus` ran 31 to 64 percent slower.

In Round 2 Part B, transcript audits confirmed no programmer (21 transcripts)
or examiner (20) read repository firmware. Across the nine protocols reviewers
judged to do the same work as the repository's firmware, the blind programs
total 356 instructions against 318 (12 percent longer, from 21 percent shorter
on LTC to 89 percent longer on DHT). The two failures are recorded in full:
`pxx1` (FrSky's CRC is computed a byte at a time from a table, not as a
bit-serial register does; whether that is a limit of the chip or of the
document is open) and `usb_ls` (per-byte receiver
work did not fit at 7.88 cycles a bit when packet framing moved from host to
firmware). The limits: programmers were AI agents, not people; the census was
judged on the reference model; and every departure is listed in the results.
To verify the hardware matches, all 45 passing hand-ins across Round 1, Part A
and Part B, and the pilot's 3 programs, also run on the Hardcaml RTL in CI through the chip's SPI slave
port and packet buffer, matching cycle-for-cycle on pin events and RX words
(`census_rtl` job).

## What runs, and how it is judged

| Counted strictly: one per specification | |
|---|---|
| Protocols with a program of their own on the chip | **78** |
| ...in the repository's chip-level tests | 49 |
| ...written blind in the census and its pilot | 29 |

| In the repository's tests | |
|---|---|
| Protocols with firmware of their own | 49 |
| Device protocols on those engines (MIDI, LIN, Modbus RTU and 48 devices, which test the engines against real parts' maps) | 51 |
| Chip-level cocotb tests | 132 |
| Of those, judged by a protocol decoder this project did not write | 104 |
| Of the 104, with a fault forced on the wire that must change the verdict | 102 |

RC-6, Qi, EM4100 and Morse run twice: with the frame made on the chip, and
framed by the driver on two senders that know no code. The 100 include UART,
SPI and I2C in both roles and both stretch goals,
low-speed USB as a host and 10BASE-T Ethernet both ways. The decoders are
sigrok's, or for 33 protocols ones it does not ship, fetched at fixed commits
([`test/extra_decoders.sh`](../test/extra_decoders.sh)); device models by
other people are used where they exist. The
[README's protocol table](../README.md#protocols) gives every judge.

## Architecture in brief

![Block diagram of the chip](img/architecture.svg)

Each thread has 256 words of program memory in an SRAM macro; a 1024-word
packet buffer is in a third. The instruction set ([`isa.md`](isa.md)) departs
from PIO where PIO is weakest for protocols: a wait can time out, open-drain is
a pin mode, every 16-bit word is defined, and CHAIN feeds one thread into the
other. The v2.3 layout passes LVS and the Tiny Tapeout precheck, and timing
closes at 50 MHz at every corner ([`metrics.md`](metrics.md)). See recorded runs
in [`demo.html`](demo.html), or edit firmware and run the exact reference model
in the browser in [`playground.html`](playground.html).

## How it was designed and verified

| Question | Evidence | Where |
|---|---|---|
| Does the RTL match the specification? | SAT proof that one clock of the whole chip equals an independent specification, from every state | `sim/test_formal.ml`, `ocaml` job |
| Does the gate netlist match the RTL? | Yosys proof after every layout: every output, all 1,107 flip-flops, every input to the memories | [`gl_equiv/`](../gl_equiv), `gl_equiv` job |
| Are the proofs' memories the chip's? | Yosys proof against IHP's models of the SRAM macros | [`formal/`](../formal), `ocaml` job |
| How long does each loop of a program take? | Read off the listing by the timing checker, for every path through the loop; `@period` declarations fail assembly when wrong; the checker compared with the reference model on 190,550 loop turns of 300 random programs | [`timing/timing.ml`](../timing/timing.ml), [`examples/TIMING.md`](../examples/TIMING.md), `ocaml` job |
| Does the RTL behave like the reference model? | 400 random two-thread programs compared every cycle; coverage that fails the build on any zero | `sim/lockstep.ml`, [`coverage-closure.md`](coverage-closure.md) |
| Do the protocols work on the gates? | The cocotb suite again on the post-layout netlist (`gl_test`), plus 11 core protocol and host-driver tests annotated with extracted post-layout cell `IOPATH` delays across fast, slow and typical SDF corners (33/33 runs, `gl_sdf`; wire delays and setup/hold are covered by OpenSTA) | `gl_test`, `gl_sdf` jobs |
| Do the blind-census programs match the RTL? | All 45 passing blind-census hand-ins and the pilot's 3 programs loaded over SPI and compared cycle-for-cycle on pins and RX words against the reference model | [`flex/run_on_chip.py`](../flex/run_on_chip.py), `census_rtl` job |
| Would the tests notice a bug? | 400 planted bugs, kept as code; the build fails if one survives | [`verification-layers.md`](verification-layers.md) |
| Does the real driver work? | The MicroPython driver, unchanged, in cocotb and across 8/8 scenarios (UART, I2C, SPI, JTAG, SWD, 1-Wire, PS/2) plus timed USB handshakes on an emulated RP2040 wired to the RTL | `test/board_emu`, `board` job |

Each revision of the instruction set came from a protocol that did not fit,
and each hardware change went in after its model, specifications, proofs and
planted bugs. The reference model ([`model/isa.ml`](../model/isa.ml)) does not
depend on the hardware, so the two cannot share a bug, and the protocols are
judged by the outside decoders above. Thirteen real bugs, and the layer that
found each, are told in [`bug-ledger.md`](bug-ledger.md).

## Limits

- Everything is simulation, formal proof and an emulated board. Nothing has
  run on an FPGA or on silicon, and 50 MHz rests on static timing analysis
  alone.
- The Ethernet receiver stands less jitter than the standard asks, so it needs
  a clean, short link; it has been tested only against a sender written here.
  The chip sends a frame or receives frames, not both.
- USB is low speed and host only; the CAN node sends no error frames; I3C
  keeps SDA open-drain, at 2 MHz. The rest: section 7 of the report.

## How AI was used

An AI model, working as an assistant in this repository, wrote most of the
RTL, firmware, tests and documents; the commits it co-wrote say so. The author
set the goals, chose what to build and what to leave out, and approved every
change before it was pushed. Among his decisions: freezing the hardware at
v2.3, so the remaining time went to verification and the write-up; repairing
the layout's slew and capacitance warnings before submitting; making the
pre-registered blind census the headline evidence; and the direction of the
demo page.

The census's examiners and programmers were AI agents, each in a fresh
session; the programmers never saw the repository. In coverage closure the
assistant wrote directed tests and the reference model judged them
([`coverage-closure.md`](coverage-closure.md)). Correctness rests on judges
written separately or by other people (section 6 of the report).

## Where to find everything

| Asked for | Where |
|---|---|
| RTL, tests, passing GDS and precheck | `hw/`, `sim/`, `test/`; the `gds` workflow |
| Architecture and instruction set | [`isa.md`](isa.md), [`info.md`](info.md), [`firmware.md`](firmware.md) |
| Assembler, simulator, example programs | `model/asm.ml`, `bin/pe_sim.ml`, [`examples/`](../examples) |
| Timing checker, and every loop's time | [`timing/timing.ml`](../timing/timing.ml), [`examples/TIMING.md`](../examples/TIMING.md) |
| Flexibility evidence | [`flex/RESULTS.md`](../flex/RESULTS.md), [`flex/RESULTS2.md`](../flex/RESULTS2.md), [`flex/census/`](../flex/census), [`flex/census2/`](../flex/census2) |
| Interactive demo and playground | [`demo.html`](demo.html), [`playground.html`](playground.html) |
| Host and program loading | [`info.md`](info.md); `host/protocol_emulator.py` and the other drivers in `host/` |
| Reproducing | `./reproduce.sh`; "Running" in the [README](../README.md#running) |
