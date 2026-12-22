# Architecture

The chip in more detail than the README gives: how it differs from a soft CPU
toggling pins, the instruction set in brief, three programs drawn from the
reference model, and the comparison with PIO and PRU.

## Six differences from a soft CPU

It starts from the RP2040's PIO. A plain soft CPU toggling pins differs from
it in six ways:

- **A program's timing is in its text.** Every instruction takes one tick
  plus its own delay field, unless it waits. Each thread has its own
  program memory, so nothing contends: a thread's pin is the same, cycle by
  cycle, alone or beside three busy threads
  (`test_four_threads_timing_isolation`). A comment `; @period y + 4` on a
  loop makes assembly fail if any path through it takes another time
  ([`timing/timing.ml`](../timing/timing.ml),
  [`examples/TIMING.md`](../examples/TIMING.md)).
- **A wait can end.** PIO's `WAIT` has no limit. Here it can run out, on
  a counter of its own, and jump, so a wedged bus is reported and let go
  (`sim/test_i2c.ml`), and "no edge came" is a branch that many of the
  programs are built on.
- **The work that needs every clock sits beside the shift registers.** A
  CRC register with any polynomial follows the bits as they shift, the
  registers refill themselves, and a 1024-word buffer plays into a thread
  or records from it. That is what lets a 70-instruction program send
  10 Mbit Ethernet at four clocks a bit (`test_ethernet`).
- **Clock recovery is a part, not a protocol.** A bit sampler looks at a
  pin on both clock edges and hands threads the recovered bits. Its timing
  is in registers, so the same block serves Ethernet, CAN, DALI and RC-5
  (`test_ethernet_receive`, `test_can`).
- **The threads make one set of pins.** Their writes merge within the
  cycle, highest thread last, into one register; each pin is push-pull,
  open-drain or input in hardware. So threads can share a protocol: four
  make RailCom's whole system, from the command station to the detector
  (`test_railcom`), and one thread's output can feed the next with no host
  between (`test_bridge`).
- **The pads are a second register.** It loads the same value on the same
  clock edge, except where the injector inverts it. Off, the pads are
  proved to show the pin register in every cycle
  ([`formal/legacy_mode.py`](../formal/legacy_mode.py)); on, only the pads
  see the fault, and the threads, FIFOs and CRC do not
  (`test_output_injector`).

## The instruction set and the blocks

![Block diagram: host, SPI port and registers, four threads each with its own program memory in SRAM and its own FIFOs, the packet buffer in a fifth SRAM, and the 8 protocol pins with the bit sampler](img/architecture.svg)

[`docs/chip.html`](chip.html) is a laid-out chip in 3D: every one of
the 92,058 cells of the v2.5 layout where the tools placed it (29,589
standard cells of logic and five SRAM macros, a program memory for each of
the four threads and the packet buffer; the rest are the fill and
decoupling cells that pack the empty rows), coloured by its block, with
the reference model running real firmware on two of the four threads in
the page and lighting the flip-flops that hold a 1. It is one self-contained file
with no network access: download it and open it in a browser, or
[view it here](https://htmlpreview.github.io/?https://github.com/tavelarocque/protocol-emulator/blob/main/docs/chip.html).

The instruction set ([`docs/isa.md`](isa.md)) follows the RP2040's PIO:

- every instruction takes one cycle, plus a 0-15 cycle delay field
- side-set: up to 3 pins driven from the delay field alongside any instruction
- shift registers feed and drain 4-deep host FIFOs, by PUSH and PULL or,
  with autopull and autopush, by themselves as they empty and fill
- four threads, each with its own PC, registers, FIFOs, configuration and
  256-word program memory, each with its own execution slot every cycle; when several write a
  pin in the same cycle, the highest-numbered wins
- a jump reaches the 64 words of its page; a PAGE register per thread, set
  by `set page`, chooses which of the four pages that is
- a clock divider per thread, and CHAIN, which feeds thread 0's output
  straight into thread 1
- a two-flip-flop synchroniser on every protocol pin input, bypassable per
  pin for protocols too fast for the delay
- shift direction per thread, so MSB-first protocols (SPI, I2C) take and
  return plain bytes
- a CRC register per thread, 32 bits with any polynomial, that follows the
  bits a thread shifts out or in, one bit per instruction
- a packet buffer, 1024 words, that the host fills and sets playing into a
  thread's FIFO, or that records what a thread pushes, a word a cycle with
  no host in the way
- a bit sampler: clock recovery for one pin from samples on both clock
  edges, with its timing in registers, handing the threads recovered bits
  on two pins
- an output injector that inverts one pad for a chosen window of cycles
  after a chosen edge, once, without the program seeing it (v2.6)

Three programs as the reference model runs them, drawn from its output by
[`docs/figures.py`](figures.py), which CI re-runs so the pictures cannot
drift from the firmware:

![UART transmit waveform](img/uart.svg)

![SPI controller waveform](img/spi.svg)

![WS2812 waveform](img/ws2812.svg)

Beside PIO, which it starts from, and TI's PRU. The first five rows are what
it adds; in the others at least one of the other three is ahead. The page
behind each cell is in [`comparison.md`](comparison.md).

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

Each revision of the instruction set came from writing a protocol and
finding what was missing; [`docs/firmware.md`](firmware.md) has the
history.
