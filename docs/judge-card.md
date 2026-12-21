# Judge card

One page. Every number links to its evidence. CI checks all of them except
the scorecard's and the CAN reproduction's, which are scripts to run by
hand (commands below and in their pages).

## The claim

A protocol chip that can lie on purpose. The same firmware sends the same
frame, and a hardware injector, separate from the firmware, flips one chosen
bit at the pad. Receivers this project did not write decide whether the
damage was caught: four open-source HDL cores and sigrok's decoders, at
every reachable position of one test frame per receiver, in a
pre-registered scorecard. Flexibility was measured
the same way, with a pre-registered blind census judged by outside decoders:
26 of 27 protocols chosen by outside lists, 60 of 62 hand-ins overall, and
at the chip's 40 MHz clock 25 of 27 and 57 of 62.

## Eight numbers

| Claim | Number | Evidence |
|---|---|---|
| Protocols are programs, not gates | **68 of 68** catalogue protocols that fit 8 pins run as firmware on the chip in simulation, each judged by the catalogue's own decoder | [`flex/COVERAGE.md`](../flex/COVERAGE.md) |
| Flexibility, measured blind | **26 of 27** protocols chosen by outside lists and **60 of 62** blind hand-ins overall pass their hidden test, three pre-registered rounds. 24 passes were judged at 48 or 50 MHz; re-judged at 40 MHz, **25 of 27** and **57 of 62** still pass, 20 and 47 at the task's full wire rate | [`flex/RESULTS3.md`](../flex/RESULTS3.md), [`RESULTS2.md`](../flex/RESULTS2.md), [`RESULTS.md`](../flex/RESULTS.md), [`REJUDGE40-RESULTS.md`](../flex/REJUDGE40-RESULTS.md) |
| Those programs on the RTL | **63 of 63** (the 60 and the pilot's 3), the same pin events on the same clock as the reference model and the same received words | [`flex/run_on_chip.py`](../flex/run_on_chip.py), CI job `census_rtl` |
| It lies on purpose, firmware unchanged | **1** chosen bit inverted at the pad: sigrok reports the SBUS parity error; the CAN frame goes unacknowledged | [`examples/glitch`](../examples/glitch), `test_glitch_sbus`, `test_glitch_can` |
| Third-party receivers judge the damage | **705** faults (436 one-bit flips, 269 held edges) at every reachable position of one test frame for each of **5** receivers this project did not write, with classification rules and predictions fixed in advance; all **436** null controls had no effect | [`scorecard.md`](scorecard.md), [`scorecard-prereg.md`](scorecard-prereg.md) |
| What it caught | In RTL simulation of the pinned version, the OpenCores CAN controller rejected a damaged frame, then acknowledged the next clean frame and stored it with stale bytes, after **10** of the scorecard's 96 CAN faults (9 flips, 1 held edge). Reported upstream in 2009 and 2013 and never fixed. Reproduced with no chip in the loop: wrong in **8 of 8** stuff-error cases and in a CRC-error case, and right in all of them with a one-line patch or either upstream patch | [`can-finding.md`](can-finding.md) |
| The tests test something | **755 of 755** planted bugs caught (63 hardware, 3 specification, 14 driver, 675 firmware) | [`verification-layers.md`](verification-layers.md) |
| Designed for tapeout | timing closes at **40 MHz** at every corner; thinnest margin +0.060 ns hold, fast corner; **0** DRC, LVS and antenna violations; **168 of 168** chip-level tests on the gate netlist | [`metrics.md`](metrics.md) |

## Check it yourself

- **In a browser:** the [playground](https://tavelarocque.github.io/protocol-emulator/playground.html)
  assembles and runs the firmware on the reference model. Nothing to install.
- **The wrong bit, on your machine:** `dune build && python3 examples/glitch/glitch.py`
  runs the CAN frame and the SBUS message on the reference model, clean and
  then with one bit inverted, and hands both traces to `flex/can_check` and
  (if sigrok-cli is installed) sigrok's UART decoder. No CAN node is in this
  loop; the RTL tests below have one.
- **The same on the RTL:** `cd test && make COCOTB_TEST_MODULES=test COCOTB_TESTCASE=test_glitch_sbus,test_glitch_can`.
- **The CAN defect without the chip:** `test/third_party/can/repro/run.sh`
  (Icarus Verilog, about 7 seconds) runs the vendored controller and the
  patched copy on frames built from the CAN specification.
- **Most of the rest, in well over an hour:** `./reproduce.sh`, one pass or
  fail line per check (setup in [`running.md`](running.md)). It does not run
  the scorecard or the CAN reproduction.

## How it compares with PIO

It starts from the RP2040's PIO and adds what protocol emulation needs:
waits that time out, open-drain pins in hardware, 256 words of program
memory per thread, a CRC register that follows the shifted bits, a
1024-word packet buffer, a bit sampler for clock recovery, and the injector.
The table is in the [README](../README.md#how-it-differs-from-pio).

## What it does not claim

No silicon and no FPGA: simulation, formal proof, a finished layout and an
emulated board. No RTL or gate-level test above 40 MHz; the 24 blind passes first judged at
48 or 50 MHz were re-judged at 40 MHz, where 10 pass only with the wire
slowed and 3 fail. USB is low speed and host only.
Ethernet needs a clean, short link. The injector is digital: one pin, whole
clock cycles, at most 255 at a time. The scorecard and the CAN finding are
RTL simulation of pinned third-party versions, not hardware. The full list is section 5 of
[`submission.md`](submission.md#5-what-this-project-does-not-claim).

## Where to read more

- [`submission.md`](submission.md): the summary for judges, including how
  AI tools were used ([section 6](submission.md#6-how-i-used-ai-tools)).
- [`design-and-verification.md`](design-and-verification.md): the full
  argument.
- [The tour](https://tavelarocque.github.io/protocol-emulator/tour.html):
  the chip and where each proof is, on one page.
