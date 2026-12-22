# Compared with PIO and PRU

PIO, in Raspberry Pi's RP2040 and RP2350, and the PRU in TI's processors
also run a protocol as a program. This chip starts from the RP2040's PIO.

This table is the only source. [`summary.py`](summary.py) copies it, without
the page numbers, into the README, [`submission.md`](submission.md),
[`architecture.md`](architecture.md) and [`isa.md`](isa.md), and CI fails if
a copy differs. The first five rows are what this chip adds. In the other
nine at least one of the others is ahead of it.

<!-- compare:begin -->
| | This chip | RP2040 PIO | RP2350 PIO | TI PRU (AM335x) |
|---|---|---|---|---|
| A wrong bit on the wire, program unchanged | the injector: inverts one pin for a set number of clocks after the edge the host names <sub>[ISA](isa.md#the-output-injector)</sub> | no hardware that counts edges; software can invert a pad (`OUTOVER`) <sub>[p. 242](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=242)</sub> | the same <sub>[p. 554](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=554)</sub> | none: the program's output register drives the pins <sub>[p. 218](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=218)</sub> |
| Recovering a sender's clock | the bit sampler, beside the program: four clocks to a bit are enough <sub>[ISA](isa.md#the-bit-sampler)</sub> | in the program: the datasheet's Manchester receiver takes 12 clocks to a bit <sub>[p. 343](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=343), [p. 344](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=344)</sub> | the same <sub>[p. 837](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=837), [p. 838](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=838)</sub> | in the program; a shift register samples at a fixed rate <sub>[p. 215](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=215), [p. 216](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=216)</sub> |
| CRC | a register in each thread, any polynomial up to 32 bits, fed by the bits as they shift <sub>[ISA](isa.md#the-crc-register)</sub> | not in PIO; the DMA controller does CRC-32 and CRC-16-CCITT on the words it moves <sub>[p. 100](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=100), [p. 121](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=121)</sub> | the same <sub>[p. 1022](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=1022), [p. 1052](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=1052)</sub> | CRC-32 in its Ethernet port; otherwise in the program <sub>[p. 254](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=254)</sub> |
| A wait that gives up | in the `wait` instruction: the host sets a limit, and the program jumps when it runs out <sub>[ISA](isa.md#per-thread-configuration-written-by-the-host)</sub> | `WAIT` has no limit; a polling loop can count one, or the host can force a jump <sub>[p. 314](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=314), [p. 315](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=315), [p. 331](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=331)</sub> | the same <sub>[p. 804](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=804), [p. 805](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=805), [p. 825](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=825)</sub> | a wait is a polling loop, which can count its own limit <sub>[p. 44 of the guide](https://www.ti.com/lit/ug/spruij2/spruij2.pdf#page=44)</sub> |
| Open-drain pins | a mode of the pin: writing 1 releases it <sub>[ISA](isa.md#pin-levels)</sub> | by switching the pin's direction in the program <sub>[p. 349](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=349)</sub> | the same <sub>[p. 843](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=843)</sub> | none: a pin is an output or an input <sub>[p. 203](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=203)</sub> |
| Program memory | 256 words of 16 bits for each thread <sub>[ISA](isa.md#machine-state)</sub> | 32 words of 16 bits, shared by four state machines <sub>[p. 304](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=304), [p. 306](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=306)</sub> | the same <sub>[p. 792](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=792), [p. 795](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=795)</sub> | 8 KB for each core, 2,048 instructions <sub>[p. 200](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=200), [p. 208](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=208)</sub> |
| Clock | 40 MHz <sub>[metrics](metrics.md)</sub> | 133 MHz, or 200 MHz at a raised core voltage <sub>[p. 11](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=11)</sub> | 150 MHz <sub>[p. 14](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=14)</sub> | 200 MHz <sub>[p. 202](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=202)</sub> |
| Bit timing | a whole-number clock divider, and counted loops <sub>[ISA](isa.md#per-thread-configuration-written-by-the-host)</sub> | a fractional clock divider, in steps of 1/256, and counted loops <sub>[p. 328](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=328)</sub> | the same <sub>[p. 822](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=822)</sub> | counted loops <sub>[p. 48 of the guide](https://www.ti.com/lit/ug/spruij2/spruij2.pdf#page=48)</sub> |
| Delay in an instruction | 0 to 15 clocks, less the bits side-set takes <sub>[ISA](isa.md#encoding)</sub> | 0 to 31 clocks, less the bits side-set takes <sub>[p. 306](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=306), [p. 313](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=313)</sub> | the same <sub>[p. 795](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=795), [p. 804](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=804)</sub> | none: a delay is more instructions <sub>[p. 3 of the guide](https://www.ti.com/lit/ug/spruij2/spruij2.pdf#page=3), [p. 4 of the guide](https://www.ti.com/lit/ug/spruij2/spruij2.pdf#page=4)</sub> |
| FIFOs | 4 words of 16 bits each way <sub>[ISA](isa.md#machine-state)</sub> | 4 words of 32 bits each way, or 8 in one direction <sub>[p. 304](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=304)</sub> | the same <sub>[p. 792](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=792)</sub> | none: 8 KB of data memory for each core and 12 KB shared <sub>[p. 200](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=200)</sub> |
| Data behind the FIFOs | 1,024 words of 16 bits, played or recorded by the chip <sub>[ISA](isa.md#the-packet-buffer)</sub> | 264 KB of memory, by DMA <sub>[p. 10](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=10), [p. 304](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=304)</sub> | 520 KB of memory, by DMA <sub>[p. 14](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=14), [p. 792](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=792)</sub> | the processor's whole memory, by load and store <sub>[p. 207](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=207)</sub> |
| Arithmetic | count down, and, or, xor, not, on 16 bits <sub>[ISA](isa.md#encoding)</sub> | count down, invert, reverse, on 32 bits <sub>[p. 314](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=314), [p. 319](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=319)</sub> | the same <sub>[p. 804](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=804), [p. 812](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=812)</sub> | a general-purpose 32-bit core: add, subtract, shift, logic, multiply <sub>[p. 208](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=208), [p. 220](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=220), [p. 3 of the guide](https://www.ti.com/lit/ug/spruij2/spruij2.pdf#page=3)</sub> |
| Programs at once | 4 threads <sub>[ISA](isa.md#machine-state)</sub> | 8 state machines <sub>[p. 304](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=304)</sub> | 12 state machines <sub>[p. 794](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=794)</sub> | 2 cores <sub>[p. 199](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=199)</sub> |
| Pins for protocols | 8 <sub>[ISA](isa.md#machine-state)</sub> | 30 <sub>[p. 11](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf#page=11)</sub> | 30 or 48, by package <sub>[p. 793](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=793), [p. 17](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf#page=17)</sub> | 16 out and 17 in for each core <sub>[p. 201](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf#page=201)</sub> |
<!-- compare:end -->

The other three are parts you can buy. This one is a design, checked in
simulation and through layout; its 40 MHz is from static timing.

## Where the cells come from

Read on 22 December 2026. The page links count pages of the PDF, which for
Raspberry Pi's datasheets is one more than the number printed at the foot.

- RP2040: [datasheet](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf),
  release 14, 17 December 2026.
- RP2350: [datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf),
  release 9, 19 November 2026.
- PRU: the AM335x [technical reference manual](https://www.ti.com/lit/ug/spruh73q/spruh73q.pdf),
  SPRUH73Q, December 2019, chapter 4, and the
  [PRU assembly instruction guide](https://www.ti.com/lit/ug/spruij2/spruij2.pdf),
  SPRUIJ2, April 2018 ("the guide" above). TI's other processors with a PRU
  were not compared.

"None" and "not in PIO" mean that the cited chapter describes no such
hardware.

- **A wrong bit.** Software on the RP2040 or RP2350 can write the pad's
  override register while a PIO program runs, so the program need not
  change there either. What those parts do not have is hardware that counts
  the program's edges and inverts the pin for an exact number of clocks.
- **Clock recovery.** 12 clocks to a bit is the datasheet's own example, not
  a limit. At 133 MHz it is enough for 10 Mbit Manchester code. This chip
  needs its sampler because at 40 MHz such a bit is four clocks.
- **Waiting.** A PIO loop of `JMP PIN` and `JMP X--` waits for a level and
  counts. It takes two instructions and a scratch register, and looks at
  the pin every second clock.
