![](../../workflows/gds/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/ocaml/badge.svg)

# protocol-emulator

**One small chip, 100 protocols, none of them in the hardware.** Four CPU
threads read pins, write pins and count clock cycles; UART, CAN, a low-speed
USB host or 10 Mbit Ethernet (over a clean, short link) is a program loaded
over SPI, at most 256 instructions to a thread, so a new protocol needs a
new program and not a new chip. 100 protocols have a program of their own
here. Up to four run at once when each takes one thread; some take more
(RailCom's locomotive decoder uses all four). It is an entry for the
[Jane Street protocol emulator competition](https://blog.janestreet.com/protocol-emulator-asic-competition/)
by Tave La Rocque, written in Hardcaml and designed for tapeout through
[Tiny Tapeout](https://tinytapeout.com) on IHP 130 nm CMOS5L (8x4 tiles).
Timing closes at 40 MHz at every corner of its layout, with +3.73 ns of
setup slack at the slow corner and +0.060 ns of hold slack at the fast one,
the thinnest margin. No test clocks the chip above 40 MHz.

**It can also be wrong on purpose.** The same firmware sends the same
message; the chip inverts one chosen bit on its way to the pad; an outside
decoder finds it.

![An SBUS byte sent twice by the same firmware. Injector off, 0x37 is on the wire. Injector armed, one bit is inverted, 0x3F is on the wire, and sigrok reports a parity error](docs/img/glitch.svg)

**Judges: start with [`docs/submission.md`](docs/submission.md).** [A tour in one page](https://tavelarocque.github.io/protocol-emulator/tour.html)
and [a playground that runs the firmware in your browser](https://tavelarocque.github.io/protocol-emulator/playground.html)
show the rest.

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
that window the pad shows the opposite of what the program wrote, once. The
program cannot tell, so it goes on to send the check that was right for the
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

## What is different about it

It starts from the RP2040's PIO. A plain soft CPU toggling pins differs from
it in six ways:

- **A program's timing is in its text.** Every instruction takes one tick
  plus its own delay field, unless it waits. Each thread has its own
  program memory, so nothing contends: a thread's pin is the same, cycle by
  cycle, alone or beside three busy threads
  (`test_four_threads_timing_isolation`). A comment `; @period y + 4` on a
  loop makes assembly fail if any path through it takes another time
  ([`timing/timing.ml`](timing/timing.ml),
  [`examples/TIMING.md`](examples/TIMING.md)).
- **A wait can end.** PIO's `wait` blocks forever. Here it can run out, on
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
  ([`formal/legacy_mode.py`](formal/legacy_mode.py)); on, only the pads
  see the fault, and the threads, FIFOs and CRC do not
  (`test_output_injector`).

## Protocols nobody here chose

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

| Blind census | Passed |
|---|---|
| Protocols the outside lists chose | **26 of 27** |
| This repository's own protocols, rebuilt blind (CAN as a transmitter only) | 19 of 20 |
| The 5 catalogue protocols no round had written blind | 5 of 5 |
| 10 receivers drawn from 20 roles | 10 of 10 |
| All hand-ins, three rounds | **60 of 62** |

CI reruns those 60, and the pilot's 3 programs, on the RTL, cycle for cycle
against the reference model: `census_rtl`, 63 of 63.

The two failures, FrSky PXX1 and low-speed USB, are reported in full
([`RESULTS.md`](flex/RESULTS.md), [`RESULTS2.md`](flex/RESULTS2.md),
[`RESULTS3.md`](flex/RESULTS3.md)). Who wrote the blind programs, and how
each session was run, is set out in
[`docs/submission.md`](docs/submission.md#1-flexibility-protocols-nobody-here-chose).

**Every protocol in both catalogues that fits 8 pins, 68 of 68, runs as
firmware on the chip in simulation**, each judged by the catalogue's own
decoder; the other 4 of the 72 are parallel buses of 11 to 16 lines. 34 of
the 68 have been written blind. Separately, 10 receivers have been written
blind; they are counted on their own, not in the 34.
[`flex/COVERAGE.md`](flex/COVERAGE.md) lists all 72 with the evidence for
each, and CI recomputes it on every push.

**The 100 are counted strictly**: one protocol per specification, and only
where the chip runs a program of its own for it. 71 are in this
repository's chip-level tests (5 of them since rebuilt blind) and 29 were
first written blind. Another 51 device protocols, such as EEPROMs, radios
and a TPM 2.0, run on the same engines with the framing in the host driver;
they test those engines and are not in the 100.

## Verification in one table

<!-- summary:begin -->
| What was checked | Result | Evidence |
|---|---|---|
| One clock of the chip's RTL equals one clock of an independent specification, for every state and every input | proved (SAT) | [`sim/test_formal.ml`](sim/test_formal.ml) |
| The gate netlist equals the RTL, after layout | proved, 2,772 signals (v2.6 layout) | [`gl_equiv/`](gl_equiv) |
| Chip-level tests through the SPI port and the pins, on the RTL | 168 | [`test/test.py`](test/test.py) |
| Of those, judged by a decoder this project did not write | 135, and in 132 a fault on the wire must change the verdict | [`test/sigrok.py`](test/sigrok.py) |
| The chip-level tests on the gate netlist | 168 of 168 (v2.6 layout) | [`gl_test`](.github/workflows/gds.yaml) |
| Tests with the layout's cell delays, at three corners | 36 of 36 (v2.6 layout) | [`gl_sdf`](.github/workflows/gds.yaml) |
| Blind census, three pre-registered rounds: hand-ins that pass their hidden test, judged by an outside decoder | 60 of 62 | [`flex/RESULTS3.md`](flex/RESULTS3.md) and the two before it |
| Those 60, and the pilot's 3 programs, on the RTL, cycle for cycle against the reference model (`census_rtl`) | 63 of 63 | [`flex/run_on_chip.py`](flex/run_on_chip.py) |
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
  for 13.5 ns. It has been tested only against a sender written here.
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

[`docs/demo.html`](docs/demo.html) replays eight recorded runs of the
reference model: UART, I2C with a device answering, CAN with a second
node, a whole Ethernet frame, step and direction, an RC servo, Morse code,
and two protocols at once. Each shows the pins as a logic analyser would,
the firmware listing, and a drawing of the bench those pins would be
wired to. Every run is checked when the page is built, and the build
fails if a check does. It is simulation only: nothing here has run on
hardware. It is one self-contained file with no network access: download
it and open it in a browser, or
[view it here](https://htmlpreview.github.io/?https://github.com/tavelarocque/protocol-emulator/blob/main/docs/demo.html).
[`docs/playground.html`](docs/playground.html) lets you edit the firmware
and run it: the reference model and the assembler compiled to JavaScript,
in the page, also one file with no network access
([open it here](https://tavelarocque.github.io/protocol-emulator/playground.html)).

## Architecture

![Block diagram: host, SPI port and registers, four threads each with its own program memory in SRAM and its own FIFOs, the packet buffer in a fifth SRAM, and the 8 protocol pins with the bit sampler](docs/img/architecture.svg)

[`docs/chip.html`](docs/chip.html) is a laid-out chip in 3D: every one of
the 92,058 cells of the v2.5 layout where the tools placed it (29,589
standard cells of logic and five SRAM macros, a program memory for each of
the four threads and the packet buffer; the rest are the fill and
decoupling cells that pack the empty rows), coloured by its block, with
the reference model running real firmware on two of the four threads in
the page and lighting the flip-flops that hold a 1. It is one self-contained file
with no network access: download it and open it in a browser, or
[view it here](https://htmlpreview.github.io/?https://github.com/tavelarocque/protocol-emulator/blob/main/docs/chip.html).

The instruction set ([`docs/isa.md`](docs/isa.md)) follows the RP2040's PIO:

- every instruction takes one cycle, plus a 0-15 cycle delay field
- side-set: up to 3 pins driven from the delay field alongside any instruction
- shift registers feed and drain 4-deep host FIFOs, by PUSH and PULL or,
  with autopull and autopush, by themselves as they empty and fill
- four threads, each with its own PC, registers, FIFOs, configuration and
  256-word program memory, all running every cycle; when several write a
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
[`docs/figures.py`](docs/figures.py), which CI re-runs so the pictures cannot
drift from the firmware:

![UART transmit waveform](docs/img/uart.svg)

![SPI controller waveform](docs/img/spi.svg)

![WS2812 waveform](docs/img/ws2812.svg)

It departs from PIO where PIO is weakest for protocol emulation:

| | RP2040 PIO | This core |
|---|---|---|
| Waiting on a pin | blocks forever | optional timeout, jumps to a per-thread vector |
| I2C / open-drain | emulated by toggling pin direction | per-pin open-drain mode in hardware |
| Bit timing | fractional clock divider | counter loops, value supplied by the host at run time |
| Program loading | internal bus | SPI port, so any external host can load firmware |
| Undefined encodings | n/a | none: every 16-bit word is a defined instruction |
| Program memory | 32 words, shared by four state machines | 256 words per thread, in SRAM |
| CRC | in software on the host | a register per thread that follows the shifted bits |
| Data faster than the host | DMA in the microcontroller | a 1024-word buffer, played and recorded by the chip |
| Recovering a sender's clock | in the program, which needs many clocks to the bit | a bit sampler on both clock edges, for codes at four clocks to the bit |
| A fault on the wire | a second program that sends it | the injector, with the program unchanged |

Each revision of the instruction set came from writing a protocol and
finding what was missing; [`docs/firmware.md`](docs/firmware.md) has the
history.

## Protocols

Assembly for each is in [`examples/`](examples); descriptions and limits
are in [`docs/firmware.md`](docs/firmware.md). Each thread has 256 words;
the largest engines are OpenTherm, 137 instructions for both ends, and
RailCom's locomotive decoder, 134 spread over all four pages of its
memory; the EM4100 tag uses 119, the MVB train bus 113, and Ethernet
transmit 70.
The 60 passing blind-census hand-ins across the three rounds and the
pilot's 3 programs are not in this table: their programs, task sheets and hidden
tests are in [`flex/census/`](flex/census), [`flex/census2/`](flex/census2),
[`flex/census3/`](flex/census3) and [`flex/pilot/`](flex/pilot), and CI
(`census_rtl`) runs all 63 on the
Hardcaml RTL against the reference model.

| Protocol | Role | Instructions | Checked against |
|---|---|---|---|
| UART | TX and RX, full duplex | 15 + 15 | cocotbext-uart |
| SPI | controller, to 5 Mbit/s | 26 | picosoc's SPI flash |
| SPI | device | 23 | cocotbext-spi's controller |
| I2C | controller, with stretching, timeouts and repeated START | 30 | cocotbext-i2c's EEPROM |
| I2C | target | 63 | cocotbext-i2c's controller, 400 kHz |
| JTAG | controller | 11 | cocotbext-jtag and an IEEE 1149.1 device |
| Arm SWD | host | 11 | a target written from ADIv5; sigrok's SWD decoder |
| USB, low speed | host | 49 | usbhostslave's device core; sigrok's USB decoders |
| 1-Wire | controller, with ROM search | 25 | sockit_owm's slave model, three on one wire; sigrok's 1-Wire decoders |
| 10BASE-T Ethernet | transmitter with link pulses, and receiver, 10 Mbit/s | 70 + 14 | a receiver and a sender written from IEEE 802.3, the sender's clock 100 ppm off and its edges jittered; `zlib`'s CRC-32 |
| WS2812 | driver | 16 | a hidden data-sheet timing test; sigrok's WS281x decoder |
| PS/2 | host, both directions | 11 + 21 | a device written from the protocol's rules; sigrok's PS/2 decoder |
| CAN | a node: a transmitter that stuffs the bits, makes the CRC and arbitrates, and a receiver that checks the CRC and acknowledges, all on the chip | 59 + 91 | a node written from ISO 11898-1; sigrok's CAN decoder |
| I2C to SPI | bridge, no host in the data path | 30 + 26 | the I2C and SPI oracles together |
| I2S | transmitter, 16-bit stereo | 11 | sigrok's I2S decoder |
| DMX512 | transmitter | 26 | sigrok's DMX512 decoder |
| Wiegand | transmitter and receiver | 17 + 16 | sigrok's Wiegand decoder; a reader written from the protocol's rules |
| NEC infrared | transmitter, 38 kHz carrier included; receiver | 25 + 33 | sigrok's NEC decoder; a remote written from the protocol's rules, 15% fast and slow |
| MDIO | controller, reads and writes | 7 | a PHY written from IEEE 802.3 clause 22; sigrok's MDIO decoder |
| DALI | controller: forward frames on one thread, and on the other a receiver, through the bit sampler, that reads the gear's answers | 17, 9 | sigrok's DALI decoder |
| RC-5 infrared | transmitter, 36 kHz carrier included; receiver, through the bit sampler | 37, 9 | sigrok's RC-5 decoder; sigrok's IRMP decoder |
| PWM, RC servo | generator | 8 | sigrok's PWM decoder; exact to the cycle |
| NES gamepad | host | 7 | a pad's shift register written from its data sheet; sigrok's gamepad decoder |
| Microwire | controller, any number of bits; a 93C46 EEPROM on it | 10 | an EEPROM written from the datasheet; sigrok's Microwire and 93xx decoders |
| HDMI-CEC | initiator: sends messages, reads each block's acknowledgement, stops at a block that fails | 38 | a follower written from the specification's timing limits; sigrok's CEC decoder |
| RC-6 infrared | transmitter, 36 kHz carrier included: leader, mode, double-width toggle bit, address and command made on the chip | 118 | a receiver written from RC-6's rules; sigrok's RC-6 decoder |
| Step and direction | for stepper motor drivers: moves and ramps, every step exact to the tick | 10 | a DRV8825's inputs written from its timing table; sigrok's stepper motor decoder |
| AM2302 / DHT22, DHT11 | reader: start pulse, 40 bits told apart by their length, and a flag if the sensor stops answering | 27 | a sensor written from the datasheet, at every timing it allows; sigrok's AM230x decoder |
| TDM audio | transmitter, any number of 16-bit slots to a frame | 18 | a codec's receiving side written from the format's rules; sigrok's TDM decoder |
| TLC5620 DAC | its four-wire interface: clocked data, LOAD and LDAC | 12 | the DAC's digital side written from its datasheet; sigrok's TLC5620 decoder |
| Qi | the packets a power receiver sends a charger: preamble, each byte's start, parity and stop bits, and the checksum made on the chip | 105 | a demodulator written from Qi's rules; sigrok's Qi decoder |
| EM4100 | a tag's 64 bits: header, row and column parities and stop bit made on the chip, frames back to back | 119 | a reader written from the tag's rules; sigrok's EM4100 decoder |
| Morse | the host gives each letter's dots and dashes; every mark and gap timed on the chip | 19 | a listener written from the code's rules; sigrok's Morse decoder |
| RC-6, Qi, EM4100, Morse again | framed by the driver instead, on an infrared burst sender and a sender of levels at a fixed rate, which know no code | 7, 3 | the same judges |
| MIDI | on the UART transmitter | no new firmware | sigrok's MIDI decoder |
| LIN | master frames, on the DMX512 transmitter | no new firmware | sigrok's LIN decoder |
| Modbus RTU | requests, on the UART transmitter | no new firmware | sigrok's Modbus decoder, which checks the CRC |
| 24Cxx EEPROM, DS1307 clock, LM75 sensor | on the I2C controller | no new firmware | sigrok's decoder for each; cocotbext-i2c's memory |
| RTC-8564 clock, TCA6408A port expander, MXC6225XU accelerometer, a monitor's EDID | on the I2C controller, each read through a repeated START | no new firmware | sigrok's decoder for each; cocotbext-i2c's memory |
| SPI NOR flash, WS2801 LEDs | on the SPI controller | no new firmware | sigrok's decoder for each; picosoc's flash |
| MAX7219 | on the SPI controller | no new firmware | sigrok's MAX7219 decoder |
| nRF24L01, CC1101, RFM12 and MRF24J40 radios; ENC28J60 Ethernet controller; ADF435x synthesiser; SD card in SPI mode | on the SPI controller | no new firmware | sigrok's decoder for each, reading the commands sent and the bytes a scripted device answers |
| ATSHA204A crypto chip (wake, a Read command with its CRC-16, sleep), PCA9571 port expander | on the I2C controller | no new firmware | each part written from its data sheet as a cocotbext-i2c device; sigrok's decoder for each |
| XFP optical module (identifier and alarm thresholds); HDCP's handshake on an HDMI link (Bcaps, An, Aksv, Bksv, Ri', with no cipher) | on the I2C controller, through a repeated START | no new firmware | cocotbext-i2c's memory laid out as the part's map; sigrok's decoder for each |
| CFP optical module's ID registers | on the MDIO controller, in clause 45 frames the driver builds | no new firmware | a clause 45 device written from IEEE 802.3 and the CFP agreement; sigrok's MDIO and CFP decoders |
| AVR in-system programming of an ATmega168 (enable, signature, fuses) | on the SPI controller, RESET on a fourth pin | no new firmware | the part written from its data sheet; sigrok's AVR ISP decoder |
| ADE7758 energy meter (register writes and reads); X2444M NOVRAM (writes and store; its reads answer on an edge the controller does not sample) | on the Microwire controller | no new firmware | each part written from its data sheet; sigrok's decoder for each |
| PAN1321 Bluetooth module's AT commands; an Amulet display's ASCII protocol | on the UART, both ways | no new firmware | each device scripted from its manual, answering; sigrok's decoder for each |
| ARM ITM trace over SWO, bare and inside TPIU frames | on the UART transmitter | no new firmware | a TPIU formatter written from ARM CoreSight; sigrok's ITM and TPIU decoders |
| DS2408 switch, DS2432 EEPROM, DS28EA00 thermometer | on the 1-Wire controller | no new firmware | each part's commands written from its data sheet, on sockit_owm's slave model; sigrok's decoder for each |
| An STM32's boundary-scan TAP and Cortex-M3 debug port, chained; a MIPS EJTAG session | on the JTAG controller | no new firmware | each TAP written from IEEE 1149.1 and the part's manual; sigrok's decoder for each (for EJTAG, its instruction and processor-access rows: its register rows label the scan before) |
| nRF905 radio, AD5626 DAC, AD7920 ADC, LTC2422 ADC | on the SPI controllers | no new firmware | each part written from its data sheet; sigrok's newer decoder for each |
| LTC2607 DAC (with its global address), MCP23017 port expander | on the I2C controller | no new firmware | each part written from its data sheet as a cocotbext-i2c device; sigrok's newer decoder for each |
| ADXL345 accelerometer (SPI mode 3), ST25R3916 NFC reader (SPI mode 1) | on two new SPI controllers, one for each mode | 26 each | sigrok's newer decoder for each, on its SPI decoder in that mode |
| Wii Nunchuk | on the I2C controller | no new firmware | sigrok's newer Nunchuk decoder |
| Bosch SSI32, ADNS-5020 mouse sensor | on the SPI controller | no new firmware | sigrok's newer decoder for each |
| ST7735 display controller | on the SPI controller, D/C on a fifth pin whose mode the host sets | no new firmware | sigrok's newer ST7735 decoder |
| TI SDQ: a BQ2022A's ROM and memory | on the 1-Wire controller, whose timing SDQ shares | no new firmware | the part scripted from TI's data sheet; sigrok's newer SDQ decoder |
| SBUS (radio control receiver to flight controller) | transmitter, the line inverted | 22 | a receiver written from SBUS's rules; sigrok's newer SBUS decoder |
| DShot (flight controller to ESC) | transmitter, DShot600 | 19 | a DShot decoder published by hyp0dermik |
| XY2-100 (laser galvanometer scanners) | controller, both axes at 2 MHz | 17 + 20 | sigrok's newer XY2-100 decoder |
| Digital caliper data port | the caliper | 21 | sigrok's newer caliper decoder |
| MIPI I3C, SDR | controller with ENTDAA, SCL at 2 MHz, SDA open-drain throughout | 63 | four targets written from the I3C Basic specification; an I3C decoder published by xyphro |
| SAE J2716 SENT (automotive sensors) | transmitter, 3 us tick | 59 | a SENT decoder published by enp6s0 |
| SAE J1850 VPW (OBD-II) | transmitter, 10.4 kbit/s | 55 | sigrok's newer J1850 VPW decoder, and the CRC checked here |
| Sony SIRC infrared | transmitter, with carrier | 40 | sigrok's newer SIRC decoder; sigrok's IRMP decoder |
| SLE 4442 memory card | reader | 40 | the card written from its data sheet; sigrok's newer SLE44xx decoder |
| Compact JTAG (IEEE 1149.7) | probe, OScan1 | 55 | a target written from IEEE 1149.7; sigrok's newer cJTAG decoder |
| PJON over PJDL | sender, any of PJDL's modes | 56 | sigrok's newer PJDL and PJON decoders |
| NXP LFAST with SIPI | sender, 5 Mbit/s at 25 MHz | 33 | sigrok's newer LFAST and SIPI decoders |
| MIL-STD-1553B | bus controller at 1 Mbit/s, with a second thread reading every word back | 53 + 23 | a remote terminal written from the standard; sigrok's 1553 decoder from pull request #28 |
| ARINC 429 | sender, 100 kbit/s | 38 | two ARINC 429 decoders, by Aleksandr-Kai and by FrancescoTalotta |
| SpaceWire | sender, data and strobe, 2 Mbit/s at 10 MHz, 5 clocks a bit | 45 + 13 | sigrok's SpaceWire decoder from pull request #82 |
| ISO 7816-3 smart card | reader, with the card's clock on the other thread | 62 + 2 | a card written from ISO 7816-3; two ISO 7816 decoders, by svenso and by arthursimas1 |
| TPM 2.0 over SPI (TCG TIS) | on the SPI controller, wait states polled in one selection | no new firmware | the TPM written from the TCG specifications; sigrok's TPM decoders from pull request #88, and ghecko's |
| KNX TP1 | sender that reads the receiver's ACK | 63 | a device written from the TP1 rules; two KNX decoders, by mwalle and by the selfbus project |
| MVB (IEC 61375 train bus) | master and slave frames, 1.5 Mbit/s | 113 | a receiver written from published descriptions (the standard's text was not available); yeckel's MVB decoder |
| SMPTE linear timecode | sender, 25 frames a second | 78 | sigrok's timecode decoder from pull request #136 |
| DCC (NMRA S-9.2, model railways) | a command station's track signal, both rails | 63 | two DCC decoders: sigrok's from pull request #129, and littleyoda's |
| OpenTherm (boilers and room thermostats) | the thermostat and the boiler at once, one program on two threads, each reading the other's line | 137 | sigrok's OpenTherm decoder from pull request #120 |
| Apple Desktop Bus (ADB) | host and a keyboard at once on one wire, three threads | 45 + 61 | a reader written from Apple's ADB specification; tmk's ADB decoder |
| Joybus (N64 and GameCube controllers) | a console and a GameCube controller on one wire, one on each thread | 33 + 87 | two Joybus decoders: loopj's, and kipcode66's for the GameCube |
| IEBus mode 2 (NEC, car audio) | a master and a unit on one bus, the unit's ACKs read by the master | 57 + 72 | a reader written from the IEBus rules; sigrok's IEBus decoder from pull request #106 |
| RailCom (RCN-217, DCC's way back) | the whole system on four threads: a command station that makes the cutout, a locomotive decoder that answers in it, a detector that reads the answers | 77 + 134 + 85 + 41 | a reader written from RCN-210, RCN-211 and RCN-217; sigrok's DCC decoder from pull request #129, which reads RailCom too, and littleyoda's for the track |
| Kaseikyo infrared (Panasonic's 48-bit format) | transmitter, 37 kHz carrier included: leader, parity nibble, check byte and every bit made on the chip | 99 | a receiver written from the published format; sigrok's IRMP decoder |
| Denon and Sharp infrared | transmitter, 38 kHz carrier included: both frames of a key press, the second inverted, made on the chip from one word | 32 | a receiver written from the published format; sigrok's IRMP decoder |
| LEGO Power Functions IR | the speed remote: the LRC, the 38 kHz carrier and the five messages of a key at the channel's times, all made on the chip | 85 | a reader written from LEGO's protocol document (v1.20); sigrok's IRMP decoder |
| RC-MM infrared (Philips) | transmitter, 12, 24 and 32-bit frames, the 36 kHz carrier lit a quarter of each period, frames 27.8 ms apart | 78 | a reader written from published descriptions of RC-MM; sigrok's IRMP decoder |
| FDX-B (ISO 11784/11785, animal identification tags) | a tag sending its telegram and a reader of it at once, on three threads | 60 + 34 + 46 | a reader written from published descriptions of ISO 11784/11785 (the standards' text was not available); swdee's FDX-B decoder |
| MFM floppy disk (IBM System 34 format, as a PC's controller writes it) | the write data line, sector ID and data fields: the MFM clock bits, the A1 marks with their clock left out and both CRC-16s made on the chip, on two chained threads | 58 + 3 | a reader written from the IBM format; David Wiens's MFM decoder |
| BiSS-C (position encoders) | the master and an encoder at once, one on each thread, the CRC-6 made by one and checked by the other | 57 + 38 | a reader written from the BiSS C protocol description; gb16001's BiSS-C decoder |
| TI HDQ (bq27000 battery fuel gauges) | the host and a gauge at once on one wire, the gauge's registers kept by its driver | 36 + 54 | a reader written from TI's bq27000 data sheet and HDQ application report; nicolas17's HDQ decoder |
| SVI2 (serial VID interface 2.0, used by AMD processors) | the processor and its voltage regulator at once, commands one way and telemetry the other, four threads | 53 + 52 + 58 + 36 | a reader written from a published regulator datasheet; himko9's SVI2 decoder |
| WCH RVSWD (the two-wire debug interface of CH32V RISC-V microcontrollers) | the debug probe and the chip's debug module at once, reads and writes of its registers both ways on one data wire, four threads | 61 + 31 + 61 + 50 | a reader written from ch32fun's bit-banged probe (minichlink), as no specification is published; perigoso's RVSWD decoder |
| KeeLoq (code hopping, as the Microchip HCS300 and HCS301 encoders send it) | the encoder: the KeeLoq cipher computed on the chip, 528 rounds with the key in a thread of its own, and the 66-bit code word sent as pulse-width modulation, four threads | 93 + 38 + 35 + 41 | KeeLoq and a reader written from the HCS301 data sheet; two KeeLoq decoders: sigrok's from pull request #116, and RoganDawes's, which decrypts each hopping code |
| ADAT (Alesis eight-channel optical audio, the lightpipe bit stream) | the transmitter: the 256-bit frames, sync, user bits and the 1 before every nibble built on one thread, NRZI on the line on a second, 5 ticks a bit (31.25 kHz frames at 40 MHz, not the standard 48 kHz) | 63 + 5 | a reader written from published descriptions of the format; Hans Baier's ADAT decoder |
| Telink SWire (the debug and programming wire of Telink's TLSR chips) | the master (a programmer) and a slave at once on one wire, the slave's memory kept by its driver | 41 + 71 | a reader written from Telink's SWire description and TlsrComProg's frames; hacst's SWire decoder |
| TM1637 (LED display driver, two-wire bus) | a microcontroller and the display driver at once: digits, brightness and key reads, three threads | 62 + 64 + 20 | a reader written from the TM1637 data sheet; mrkalePythonApp's TM1637 decoder, on his tmc bus decoder |
| Onkyo RI (Remote Interactive, the 3.5 mm link between Onkyo audio components) | a component sending codes and one receiving them at once, two threads; the receiver checks each message's times, header and footer | 26 + 32 | a reader written from the times of a published Arduino library (no specification is published); Janusz Kostorz's Onkyo RI decoder from sigrok pull request #65 |

The "checked against" models are other people's wherever one exists. For
SWD, PS/2 and CAN the device model is written here from the standard, so
the pins are also recorded and handed to sigrok's protocol decoders, which
this project did not write ([`test/sigrok.py`](test/sigrok.py)). Every
protocol from I2S down is judged the same way, by sigrok's decoder for it.
The USB, 1-Wire and WS2812 recordings go to sigrok as well, beside the
device models. In all but three of those tests (DS1307, PWM and the
on-chip capture) one bit is then wrong on the wire, forced on the recording
or made by the output injector, and the decoder's verdict must change. Fifty-five of those protocols are judged
by decoders the packaged sigrok-cli 0.7.2 does not ship: twenty-six from
sigrok's own newer source, eleven from sigrok pull requests not merged
(MIL-STD-1553, SpaceWire, TPM over SPI, SMPTE timecode, DCC, RailCom,
OpenTherm, IEBus, KeeLoq, ADAT and Onkyo RI; Onkyo RI's was closed),
DSView's for FrSky PXX1, and the rest published by others (SENT,
DShot, I3C, ISO 7816, ARINC 429, KNX, MVB, ADB, Joybus, FDX-B, MFM,
BiSS-C, HDQ, SVI2, WCH RVSWD, Telink SWire, TM1637), with a second decoder
for the smart card, ARINC 429, KNX, the TPM, DCC, RailCom's track, the
GameCube controller and KeeLoq; a test must pass both. These are
less reviewed than sigrok's own, and where one misreads a correct
waveform the test's docstring says how.
[`test/extra_decoders.sh`](test/extra_decoders.sh) fetches each at a fixed
commit for the tests; none is copied into this repository.
RC-5 and SIRC are judged a second time by sigrok's IRMP decoder, and
the Kaseikyo, Denon and Sharp, LEGO Power Functions and RC-MM
transmitters by it alone of the outside decoders. It hands the
receiver's output to IRMP, a C library that recognises about 50 infrared
protocols and must name the right one; the script builds that library
from sigrok's source at the same commit.
Ethernet has only the receiver and sender written here from the standard,
with the CRC-32 from `zlib`.

## How the hardware changed

The hardware has changed seven times since v1.4: the program memory
(v2.0), the packet buffer, automatic refill and the CRC register (v2.1),
the bit sampler (v2.2), three settings for it, a prescaler, a pin
shift and stuff-bit removal (v2.3), the 1-cycle bitwise ALU plus
on-chip RLE capture, one sample a clock, in `BUF_CTRL` mode 3 (v2.4),
four threads instead of two (v2.5), and the output injector (v2.6).
Each time the
model, both independent specifications, the proofs, the planted bugs and
the coverage that the build requires were extended first, and every earlier
program still runs unchanged. Everything else since v1.4 is firmware,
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

## Running

With the tools below installed, `./reproduce.sh` re-runs every check that
needs no layout build and prints one pass or fail line per claim (about 15
minutes for the OCaml suite and proofs, about 40 for the two memory
proofs, then about 25 for the cocotb suite).

Uses a dedicated opam switch on OCaml 5.3.0 (Hardcaml's waveform viewer does
not build on 5.4 yet).

```
opam switch create hardcaml ocaml-base-compiler.5.3.0
opam switch link hardcaml          # run inside this folder
eval $(opam env)
opam install hardcaml hardcaml_waveterm hardcaml_verify ppx_hardcaml ppx_jane core dune
dune build      # build, regenerate src/protocol_emulator.v and test/*.hex
dune runtest    # run the OCaml verification suite (formal proof needs z3: brew install z3)
dune promote    # accept expect-test output after checking the diff
```

The cocotb tests need Icarus Verilog and `pip install -r test/requirements.txt`,
then `cd test && make`. The RTL-to-netlist proof needs Yosys
(`pip install yowasp-yosys`), the netlist from a layout build's
`tt_submission` artifact and IHP's standard-cell Liberty file:
`python3 gl_equiv/check.py --netlist <netlist.v> --lib <cells.lib> --mutants --yosys yowasp-yosys`.
The board emulation needs Verilator and Node 22: `make -C test/board_emu`,
then `node run_usb.mjs` there (see `test/board_emu/README.md`).
