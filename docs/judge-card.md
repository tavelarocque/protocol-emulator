# Judge card

One page. Every number links to its evidence. CI checks all of them except
the scorecard's and the CAN reproduction's, which are scripts to run by
hand (commands below and in their pages).

## The claim

A protocol emulator that can also act as the faulty part. Each protocol on
this chip is a program, and an injector beside the pads, separate from that
program, changes one selected bit while the program stays exactly the same.
Pointed at five receivers written by other people, it rediscovered a flaw in
the OpenCores CAN controller that was reported in 2009 and never fixed (in
RTL simulation of the pinned version). In a pre-registered blind census
judged by outside decoders, 26 of 27 protocols selected from external lists
passed, 20 of them at full wire speed with the chip clocked at or below its
40 MHz limit.

The five receivers are four open-source HDL cores (the USB one patched to
run at low speed and for one bug, changes listed in
[`test/usbhostslave/README.md`](../test/usbhostslave/README.md)) and the
decoders of sigrok (an open-source logic-analyser suite, written by other
people), each judging every reachable position of one test frame in a
pre-registered scorecard. Across all three census rounds, 60 of 62 hand-ins
passed; with the chip at or below its 40 MHz limit, 57 of 62, 47 of them at
full wire speed.

## Eight numbers

| Claim | Number | Evidence |
|---|---|---|
| Protocols are programs, not gates | **68 of 68** catalogue protocols that fit 8 pins run as firmware on the chip in simulation, each judged by the catalogue's own decoder | [`flex/COVERAGE.md`](../flex/COVERAGE.md) |
| Flexibility, measured blind | **26 of 27** protocols chosen by outside lists and **60 of 62** blind hand-ins overall pass their hidden test, three pre-registered rounds. 24 passes were judged at 48 or 50 MHz and re-judged at 40 MHz, the rest at 40 MHz or below; with the chip at or below its 40 MHz limit, **25 of 27** and **57 of 62** still pass, 20 and 47 at the task's full wire rate | [`flex/RESULTS3.md`](../flex/RESULTS3.md), [`RESULTS2.md`](../flex/RESULTS2.md), [`RESULTS.md`](../flex/RESULTS.md), [`REJUDGE40-RESULTS.md`](../flex/REJUDGE40-RESULTS.md) |
| Those programs on the RTL | **63 of 63** (the 60 and the pilot's 3), the same pin events on the same clock as the reference model and the same received words | [`flex/run_on_chip.py`](../flex/run_on_chip.py), CI job `census_rtl` |
| It lies on purpose, firmware unchanged | **1** chosen bit inverted at the pad: sigrok reports the parity error of SBUS (the radio-control receiver's serial bus); the CAN frame goes unacknowledged | [`examples/glitch`](../examples/glitch), `test_glitch_sbus`, `test_glitch_can` |
| Third-party receivers judge the damage | **705** faults (436 one-bit flips, 269 held edges) at every reachable position of one test frame for each of **5** receivers this project did not write, with classification rules and predictions fixed in advance; all **436** null controls had no effect | [`scorecard.md`](scorecard.md), [`scorecard-prereg.md`](scorecard-prereg.md) |
| What it caught | In RTL simulation of the pinned version, the OpenCores CAN controller rejected a damaged frame, then acknowledged the next clean frame and stored it with stale bytes, after **10** of the scorecard's 96 CAN faults (9 flips, 1 held edge). Reported upstream in 2009 and 2013 and never fixed. Reproduced with no chip in the loop: wrong in all **8** cases where the damaged frame stopped after its first data byte (7 in the data, 1 in the CRC sequence), right in the control, and right in every case with a one-line patch or either upstream patch | [`can-finding.md`](can-finding.md) |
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
  patched copy on frames built from the CAN specification. It
  rewrites its recorded outputs; `git checkout test/third_party/can/repro/out`
  puts them back.
- **Most of the rest, in two hours or more:** `./reproduce.sh`, one pass or
  fail line per check (setup in [`running.md`](running.md)). It does not run
  the scorecard or the CAN reproduction.

## How it compares with PIO and PRU

It starts from the RP2040's PIO and adds what protocol emulation needs:
waits that time out, open-drain pins in hardware, 256 words of program
memory per thread, a CRC register that follows the shifted bits, a
1024-word packet buffer, a bit sampler for clock recovery, and the injector.
PIO and PRU are ahead on clock speed, data memory and arithmetic. The table,
with the page behind each cell, is [`comparison.md`](comparison.md).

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
