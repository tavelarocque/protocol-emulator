# Judge card

One page. Every number links to its evidence; CI recomputes each one.

## The claim

A protocol chip that can lie on purpose. The same firmware sends the same
frame; a hardware injector, separate from the firmware, flips one chosen bit
at the pad; a decoder this project did not write reports whether the damage
was caught. Flexibility was measured the same way, with a pre-registered
blind census judged by outside decoders.

## Six numbers

| Claim | Number | Evidence |
|---|---|---|
| Protocols are programs, not gates | **68 of 68** catalogue protocols that fit 8 pins run as firmware on the chip in simulation, each judged by the catalogue's own decoder | [`flex/COVERAGE.md`](../flex/COVERAGE.md) |
| Flexibility, measured blind | **60 of 62** blind hand-ins pass their hidden test, three pre-registered rounds; 26 of 27 on protocols the outside lists chose | [`flex/RESULTS3.md`](../flex/RESULTS3.md), [`RESULTS2.md`](../flex/RESULTS2.md), [`RESULTS.md`](../flex/RESULTS.md) |
| Those programs on the RTL | **63 of 63** (the 60 and the pilot's 3), cycle for cycle against the reference model | [`flex/run_on_chip.py`](../flex/run_on_chip.py), CI job `census_rtl` |
| It lies on purpose, firmware unchanged | **1** chosen bit inverted at the pad: sigrok reports the SBUS parity error; the CAN frame goes unacknowledged | [`examples/glitch`](../examples/glitch), `test_glitch_sbus`, `test_glitch_can` |
| The tests test something | **755 of 755** planted bugs caught (63 hardware, 3 specification, 14 driver, 675 firmware) | [`verification-layers.md`](verification-layers.md) |
| Designed for tapeout | timing closes at **40 MHz** at every corner; thinnest margin +0.060 ns hold, fast corner; **0** DRC, LVS and antenna violations; **168 of 168** chip-level tests on the gate netlist | [`metrics.md`](metrics.md) |

## Five minutes to check it yourself

- **In a browser:** the [playground](https://tavelarocque.github.io/protocol-emulator/playground.html)
  assembles and runs the firmware on the reference model. Nothing to install.
- **The wrong bit, on your machine:** `python3 examples/glitch/glitch.py`
  sends the CAN frame and the SBUS message three times each (clean, armed,
  clean) on the reference model.
- **The same on the RTL:** `cd test && make COCOTB_TEST_MODULES=test COCOTB_TESTCASE=test_glitch_sbus,test_glitch_can`.
- **Everything that needs no layout build:** `./reproduce.sh`, one pass or
  fail line per claim (setup in the README's "Running").

## How it compares with PIO

It starts from the RP2040's PIO and adds what protocol emulation needs:
waits that time out, open-drain pins in hardware, 256 words of program
memory per thread, a CRC register that follows the shifted bits, a
1024-word packet buffer, a bit sampler for clock recovery, and the injector.
The table is in the [README](../README.md#how-it-differs-from-pio).

## What it does not claim

No silicon and no FPGA: simulation, formal proof, a finished layout and an
emulated board. Nothing above 40 MHz. USB is low speed and host only.
Ethernet needs a clean, short link. The injector is digital: one pin, whole
clock cycles, at most 255 at a time. The full list is section 5 of
[`submission.md`](submission.md#5-what-this-project-does-not-claim).

## Where to read more

- [`submission.md`](submission.md): the summary for judges, including how
  AI tools were used ([section 6](submission.md#6-how-i-used-ai-tools)).
- [`design-and-verification.md`](design-and-verification.md): the full
  argument.
- [The tour](https://tavelarocque.github.io/protocol-emulator/tour.html):
  the chip and where each proof is, on one page.
