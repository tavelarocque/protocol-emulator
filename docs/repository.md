# The repository, and how the hardware changed

## How the hardware changed

The hardware has changed seven times since v1.4: the program memory
(v2.0), the packet buffer, automatic refill and the CRC register (v2.1),
the bit sampler (v2.2), three settings for it, a prescaler, a pin
shift and stuff-bit removal (v2.3), the 1-cycle bitwise ALU plus
on-chip RLE capture, one sample a clock, in `BUF_CTRL` mode 3 (v2.4),
four threads instead of two (v2.5), and the output injector (v2.6).
Each time the
model, both independent specifications, the proofs, the planted bugs and
the coverage that the build requires were extended first, and every
program in this repository written for an earlier version still runs
unchanged. Everything else since v1.4 is firmware,
testing and documentation, none of which can put the chip at risk.

Generated files cannot drift: CI regenerates the Verilog, the firmware
images, the example programs and the timing diagrams, and fails if a
committed copy differs. Branches `v2.5`, `v2.4`, `v2.3`, `v2.2`, `v2.1` and
`v2` (v2.0) hold the earlier versions, each a complete chip, laid out and
passing its own checks.

## Repository

```
hw/      Hardcaml RTL: pe_core (four threads and their memories, the packet
         buffer, the bit sampler), tiny_fifo, top (SPI port + registers)
model/   reference model, assembler, firmware, UART oracles (no dependency on hw/)
bin/     pe_sim: assemble a .s file, or run it on the reference model and print
         the pins as they change (`dune exec bin/pe_sim.exe -- run -help`),
         or say how long each of its loops takes (`pe_sim timing`);
         the Verilog, firmware-image and example generators;
         demo_traces: records and checks the runs shown in docs/demo.html
demo/    the demo page's template and bench drawing; vendor/ holds three.js (MIT)
         and the IBM Plex fonts (SIL OFL 1.1), both built into the page
playground/ the playground's template, the reference model compiled to JavaScript
         (pe_js.ml) and exact.js, which checks it against pe_sim
tour/    the tour page's template (docs/tour.html, made by bin/tour_page.ml)
examples/ one assembly file per protocol, generated from model/firmware.ml;
         ws2812/: the blind firmware test, task, notes and hidden test;
         glitch/: one wrong bit on purpose; selftest/: a self-test for a bare board
timing/  the timing checker: how long each loop of a program takes, from the
         listing, tested against the reference model on random programs
sim/     OCaml tests: ISA, lockstep harness, random and directed differential tests,
         formal proof, firmware, chip-level tests
bringup/ for the day there is a board: first-power checklist, bench steps, analyser
         captures and their judges, a results sheet (checked in simulation only)
host/    MicroPython driver for the demo board, RP2040 or RP2350 (tested in cocotb, unchanged,
         and in MicroPython on an emulated board: test/board_emu)
         protocol_emulator.py is the driver; more_protocols.py and the other
         *_protocols.py files hold the drivers for the protocols added since v2.0,
         modules of their own so that each fits the Pico's memory when compiled
src/     Verilog for Tiny Tapeout: project.v (pin map) + generated protocol_emulator.v;
         config.json, pdn_cfg.tcl and sram_bb.v place and power the SRAM macros
         (from Tiny Tapeout's SRAM example, Apache-2.0)
test/    cocotb testbench (RTL and gate-level) + generated firmware .hex;
         sram_model/ is IHP's behavioural models of the SRAM macros;
         usbhostslave/ is a third-party USB device core and onewire_slave_model.v
         a third-party 1-Wire device model (both LGPL, test only)
gl_equiv/ Yosys proof that the post-layout netlist equals the RTL (run in CI)
formal/  Yosys proof that the memories the tests and proofs use equal IHP's
         models of the SRAM macros (run in CI)
flex/    the flexibility census: PREREG.md, RESULTS.md and the same for rounds 2
         and 3, COVERAGE.md; census/, census2/ and census3/ (every task sheet,
         hidden test and hand-in),
         run_on_chip.py (RTL verification harness), pilot/;
         can_check/ and ethernet_check/: frame checkers that share no code with the rest
docs/    submission.md (the summary for judges), design-and-verification.md (the report),
         figures.py and img/ (diagrams drawn from the reference model),
         chip.html (the layout in 3D, one self-contained page),
         demo.html (firmware running on recorded pins, one self-contained page),
         tour.html (the chip, its evidence and where each proof is, on one page),
         isa.md (instruction set), firmware.md (every engine),
         verification-layers.md, bug-ledger.md, metrics.md,
         info.md (datasheet), coverage-closure.md, related-work.md
```
