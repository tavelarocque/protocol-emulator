# Bare-board self-test

Reset the v2.6 chip and supply a clock. Keep SPI SCK at or below one
eighth of that clock. Leave P0 to P7 unwired. Set the board microcontroller's
corresponding GPIOs to inputs with pull-ups. The test briefly drives the pins
push-pull. It restores configuration registers and PAIR, but overwrites
program memory and the packet buffer.

Copy [protocol_emulator.py](../../host/protocol_emulator.py), [selftest.py](selftest.py)
and the three `.hex` files here to the same directory on the board. With
the project enabled and clocked on the Tiny Tapeout demo board, run

```python
import protocol_emulator as pe
import selftest

chip = pe.Chip(pe.demo_board_port())
for name, passed, detail in selftest.run(chip):
    print(name, "PASS" if passed else "FAIL", detail)
```

A clean run gives 16 passes. The script checks both PAIR banks, then writes
and reads an address pattern and its complement across all 1,024 buffer
words. It runs each thread alone and all four together with reversed shift
directions. It checks four FIFO words per thread, including CRC-32 and an ALU
result. On-chip capture checks pulse lengths at CLKDIV 2, 3, 4 and 5.

Each program memory executes all 256 addresses. The four pulses must last
674 clocks. Flipping one stored bit at a time in the reference model changed
the capture in 16,108 of 16,384 cases (98.315%). Some changes, including
bits in the final stalled instruction, leave the pulse unchanged.

Each pad must read high when released. Otherwise it reports
`not run: no pull-up`, which can also mean stuck low. The injector then
pulls the pad low for five clocks starting 128 clocks after release. The
register stays high. With the two input synchroniser stages the thread must
see low on clocks 130 through 134. A slow pull-up can delay the rise.

## What it does not test

It has run only in simulation so far (`test_selftest` in
[`test/test.py`](../../test/test.py)), not on a board.

This checks digital behaviour at the supplied clock. It cannot measure
analog levels, drive strength or higher speeds. It leaves external wiring
and the push-pull high driver unchecked and misses some SRAM faults.

## Reproduce the checks

From the repository root, `dune build` then `python3 examples/selftest/check.py`
checks the images and signatures against `pe_sim`. The OCaml CI job runs it
through `dune runtest`. Run `dune exec examples/selftest/coverage.exe` for
the bit-flip count.
