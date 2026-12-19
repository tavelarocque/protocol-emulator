# First power and pin checks for v2.6

**Untested on hardware: no chip exists yet. Checked in simulation only.**

Print [the sheet](SHEET.md). This chip is designed for tapeout. Timing
closes at 40 MHz on the [v2.6 layout](../docs/metrics.md). These tests need
the v2.6 injector. A simulated clock sweep gives no silicon speed guarantee.

## 1. Before power

Use the RP2350B demo board v3 with SDK v3 for this IHP project.
Tiny Tapeout names the [RP2350 for the IHP competition][competition].
The [ETR board guide][etr] identifies the RP2350B. Confirm the actual
breakout, board revision and jumper positions against the supplied
schematic. For revision-specific settings, **check on the board**.

**The setup code for this board has never been run.** `board()` and
`reset()` in [`bringup.py`](bringup.py) select the project, set the clock
and release reset through SDK v3. They were written from the SDK's source,
pinned in the links below. No RP2350 board has run them, the emulator here
is an RP2040, and no test calls them. The same goes for `demos()` and
`sweep()`, which call `reset()`. Run the setup one line at a time in
step 3. If one fails, suspect this code before the chip.

The RP2040 column below is for [board emulation](../test/board_emu/README.md)
and comparison. Do not assume an older board fits the breakout.

Inspect for damage and a fully seated breakout. Set the input DIP switches
off. Remove Pmods, external clocks, probes and all connections to uio.
Expect no other driver on any input. If anything disagrees, resolve the
revision, orientation or wiring before power. Use `ASIC_RP_CONTROL` for
the SPI host. Check [SDK configuration][sdk] for startup overrides.
Do not auto-select this design or drive uio on boot.

## 2. First power

Use the USB-C data port. Log supply voltage, measurement point and whole
board current before selection and after starting the clock. On ETR expect
the USB and 3v3 LEDs and a MicroPython REPL. See [power and startup][etr].
No current limit or normal draw for this assembly is known here. For those
values, check on the board and consult its documentation. Disconnect if
the supply sags, current rises unexpectedly or a part gets hot. Inspect
the seating and look for shorts. With lights but no REPL, check the data
cable, serial port and SDK image.

### Files to copy

Put these files together in the board's filesystem root. Run from there.
Only the encoder changes filename. Keep the PC program on the PC.

| Source | Files on board |
|---|---|
| [bringup](bringup.py) | `bringup.py` |
| [host](../host/) | `protocol_emulator.py`, `i2c2_protocols.py`, `misc_protocols.py` |
| [self-test](../examples/selftest/) | `selftest.py`, `thread.hex`, `memory.hex`, `pad.hex` |
| [WS2812 encoder](../examples/ws2812/host.py) | `ws2812_host.py` |
| [test](../test/) | `uart_tx.hex`, `sbus_tx.hex`, `can.hex`, `ws2812.hex`, `spi_fast.hex`, `wiegand_tx.hex`, `i2s_tx.hex` |

MicroPython compiles each module in memory. The kit imports the larger
drivers only when needed. On a small heap, restart the interpreter and
repeat setup for one demo at a time. A file error means check the root,
the encoder's new name and the image lengths.

## 3. Select, reset and start at 10 MHz

At the REPL, inspect the detected shuttle and host pins before continuing.

```python
import bringup as b
from ttboard.demoboard import DemoBoard
print(DemoBoard.get().shuttle, b.pe.board_host_pins())
tt = b.board()
chip = b.reset(tt)
print(tt.shuttle.enabled, tt.mode_str, tt.auto_clocking_freq, tt.uio_oe_pico.value)
```

Expect `(17, 33)` on v3, the [project name](../info.yaml)
`tt_um_tavelarocque_protocol_emulator`, `ASIC_RP_CONTROL`, 10000000 and
zero MCU output enables on uio. Confirm the final shuttle listing and
project name when available. If missing, check on the board. Stop on a
contention warning, wrong map or wrong rate. Check the input switches,
SDK version, reset and clock source. Verify CLK with a suitable scope.
The SDK reports its PWM setting. Record the measured rate separately.

[Selection][mux] can [start the declared clock][config]. The helper stops
clocking and holds reset. It suspends automatic configuration just for
selection and restores the setting. [Reset and PWM][clock] then establish
the requested clock before release. The helper sets the SPI inputs idle,
clears [MCU output enables][pins] and sets each [uio pull][pull] high.
Use a fresh `b.reset(tt)` before each individual demo. It clears old FIFO
contents and the sticky injector flags. A stop alone does neither.

## 4. Link and 5. Self-test

Leave uio unwired. Run one line at a time. Stop on FAIL.

```python
results = [b.link(chip)]
results.append(b.self_test(chip))
```

* Expect `PASS link CLKDIV A55A 5AA5`. The register at 0x4D is restored.
  If stuck at zero or all ones, check CS_N, MISO and reset. If shifted,
  check mode 0, MSB first, 24 clocks per transfer and SCK no faster than
  one eighth of CLK. See the [register map](../docs/info.md).
* Expect `PASS self-test 10 MHz 16/16`. This overwrites both kinds of
  SRAM and drives all eight pads. For a register or buffer failure,
  recheck SPI. For a thread or program failure, check the images and
  clock. For a pad failure, check for a missing or slow pull-up, an
  external load or a short. A skipped pad fails. See the
  [16 checks](../examples/selftest/README.md).

## 6. UART hello

```python
results.append(b.uart(b.reset(tt)))
b.summary(results)
```

Expect `LOOK uart P0 115200 8N1 hello (5 bytes)` and two PASS, one LOOK.
A stalled sender suggests the wrong image or clock. LOOK requires a pin
capture. It never certifies the data. Interrupt a hung FIFO wait and
reset before retrying.

## 7. Attach the analyser

Power off to attach probes. Connect analyser ground to board ground.
Use logic inputs compatible with the [3.3 V I/O][competition]. Leave the
analyser's power pin disconnected. Repeat steps 2 to 4 after reconnecting.
Expect the same link result. If it changes, check ground, probe position
and loading. The eight bidirectional pads are [P0 to P7](../info.yaml).
GPIO numbers come from the [v3 map][v3] and [TT06 map in SDK v2.0.4][v2].
Use the header labels. For connector orientation, check on the board.

| uio = pin | v3 GPIO | RP2040 GPIO | Probe | Single demos | Four at once |
|---|---:|---:|---|---|---|
| 0 = P0 | 25 | 21 | D0 | UART, SBUS, WS data, MIDI, CAN RXD pulled high, SPI SCK | UART |
| 1 = P1 | 26 | 22 | D1 | CAN TXD, SPI MOSI | MIDI |
| 2 = P2 | 27 | 23 | D2 | SPI MISO pulled high or flash DO | Wiegand D0 |
| 3 = P3 | 28 | 24 | D3 | SPI CS_N | Wiegand D1 |
| 4 = P4 | 29 | 25 | D4 | unused | I2S SCK |
| 5 = P5 | 30 | 26 | D5 | unused | I2S WS |
| 6 = P6 | 31 | 27 | D6 | unused | I2S SD |
| 7 = P7 | 32 | 28 | D7 | unused | unused |

All eight need MCU input pull-ups for self-test. Leave them enabled for
the demos. Only the optional flash needs a part. The separate **host**
SPI uses ui[0,1,2] for SCK, CS_N and MOSI and uo[0] for MISO.
Those are GPIO 17,18,19 and 33 on v3 or 9,10,11 and 5 on the older map.
Project CLK and active-low reset are 16 and 14 or 0 and 1 respectively.

### One capture per prompt

At 10 MHz call `b.demos(tt)` with only the analyser connected. It resets
before each prompt. On the PC, from the repository root, run the matching
command below. Allow the analyser to arm, then press Enter at the REPL.
Wait for the PC verdict before continuing. Type q there to stop after a
failure. The board summary for a complete sequence is seven LOOK results.
Record the PC results separately. For a single retry, first make
`chip = b.reset(tt)`, arm the PC, then call e.g. `b.sbus(chip)`.

```sh
python3 bringup/capture.py uart
python3 bringup/capture.py sbus
python3 bringup/capture.py can
python3 bringup/capture.py ws
python3 bringup/capture.py midi
python3 bringup/capture.py spi
python3 bringup/capture.py four
```

Expect UART `68 65 6C 6C 6F` on D0. Check ground and idle high if absent.
The bit time is 87 core clocks. Check clock and baud if garbled.
Gaps between bytes depend on the host.

## 8. One error on purpose

Each [glitch demo](../examples/glitch/README.md) sends three times.
The injector is off, armed once, then left alone. Expect INJ_STATUS
`[0, 4, 4]`. A 4 means fired. The flag sticks. Check fresh reset, v2.6,
10 MHz and the [injector settings](../docs/isa.md#the-output-injector)
if the status differs. On-chip push-pull readback hides the fault.

* **SBUS** uses inverted 100000 baud 8E2. Expect 25 bytes three times.
  Byte 6 is 37, 3F, 37 in hex, counting from zero. Only the middle
  message has a parity error, at wire bit 81. Check inversion, even
  parity and the 31st edge on P0 if the error is absent or misplaced.
* **CAN** uses bare TXD at 62500 bit/s. Leave RXD pulled high. No
  second node means **no acknowledgement in any frame**. Expect TX
  `[1, 1, 1]`. D1 shows ID 123 hex and payloads `01 02 03`, `01 06 03`,
  `01 02 03`. Received CRC stays 1CB9. Only the middle recomputes to
  428A. Check P0 if transmission stalls. Check falling edge 8 on P1
  if all CRCs agree. Sigrok reports the field. The PC computes CRC-15.
  A real node needs a [transceiver and terminated bus](../docs/info.md).
  Never wire logic pins to CANH or CANL. On a bus, observe RXD for ACK.
  The simulated peer in the original example acknowledges only the two
  clean frames. This kit judges the isolated TXD case.

## 9. Protocol demos

| Step | Expected | If different |
|---|---|---|
| WS2812 | Two colours `#FF8000 #0040FF` from 48 bits on P0 | Check the 10 MHz clock, GRB order and low idle before the first rise. A trace starting high can confuse the decoder. |
| MIDI | Logic level on P0, channel 1 note 60 on at 100, off at 0 | Check 31250 baud, 8N1 and the UART to MIDI decoder stack. Do not connect a MIDI cable directly. |
| SPI | Mode 0, 500 kHz. One selection, MOSI `9F 00 00 00`. The three reply bytes are FF FF FF without a part. | Check CS_N, the P2 pull-up and MOSI versus MISO. FF here tests an idle input only. |
| Four | One launch. UART `55 41`, MIDI note 60 on, Wiegand `10100101`, I2S left 1234 right ABCD hex. | Check each channel against the table. Check the two extra images and the common start if a stream is missing. A trailing left zero closes the audio pair. |

Optional flash check after the four-stream capture. Power down first.
Use a compatible SPI breakout with CS_N held high during reset. Connect
SCK, DI, DO and CS_N to P0 through P3 respectively. Follow its data sheet
for power, ground, /WP and /HOLD. Use only the SPI step with a part fitted.
For a [W25Q80BV, sections 7.2.1 and 7.2.31][flash], expect EF 40 14.
Repeat steps 2 to 4, then run `chip = b.reset(tt)`. Arm
`python3 bringup/capture.py spi --jedec ef4014 --out part.sr` and run
`b.spi(chip, (0xEF, 0x40, 0x14))` with the fresh chip. Both readings
must match. If FF persists, check power, selection and the part number.

## 10. Sweep last

Power down. Remove the flash and analyser. Repeat steps 2 to 4. Run
`b.sweep(tt)` with uio unwired. Expect 16/16 at each requested clock of
10, 20 and 40 MHz and three PASS results. The helper stops at the first
failure and requests 10 MHz again. Record actual CLK and supply at each
point. Use a scope with adequate bandwidth. A 24 MHz analyser cannot
measure the upper rates. If a step fails, check actual frequency, duty
cycle, supply and pad rise times. Repeat the last passing rate. Do not
infer a chip limit from a missed PWM setting or a slow pull-up.

## Capture reference

Use CPython 3.11+ and `sigrok-cli` with the packaged decoders. The kit
was checked with CLI 0.7.2 and libsigrokdecode 0.5.3. See the
[CLI manual][cli] and [FX2 driver][fx2]. The default is an eight-channel
24 MHz fx2lafw analyser. Use `--driver` for a compatible driver or device
selector. Verify D names, rates and trigger support with `--show`.
If acquisition hangs, interrupt it. Check the trigger lead, arm before
sending and try a new filename with `--out`. If a slow host truncates
the last frame, increase the sample count and replay the file.

These are the raw capture commands. Run only the matching line at a prompt.
They retain 1 percent before the trigger. Do not add `--wait-trigger`.
For WS the first 10 microseconds should be low. For VCD use single-bit
signals named D0, D1 and so on, with an accurate timescale.

```sh
LA=fx2lafw
sigrok-cli -d "$LA" --show
sigrok-cli -d "$LA" -c samplerate=2000000:captureratio=1 -C D0 -t D0=f --samples 500000 -O srzip -o uart.sr
sigrok-cli -d "$LA" -c samplerate=2000000:captureratio=1 -C D0 -t D0=r --samples 4000000 -O srzip -o sbus.sr
sigrok-cli -d "$LA" -c samplerate=2000000:captureratio=1 -C D0,D1 -t D1=f --samples 2000000 -O srzip -o can.sr
sigrok-cli -d "$LA" -c samplerate=12000000:captureratio=1 -C D0 -t D0=r --samples 12000 -O srzip -o ws.sr
sigrok-cli -d "$LA" -c samplerate=1000000:captureratio=1 -C D0 -t D0=f --samples 250000 -O srzip -o midi.sr
sigrok-cli -d "$LA" -c samplerate=8000000:captureratio=1 -C D0,D1,D2,D3 -t D3=f --samples 2000000 -O srzip -o spi.sr
sigrok-cli -d "$LA" -c samplerate=8000000:captureratio=1 -C D0,D1,D2,D3,D4,D5,D6 -t D0=f --samples 160000 -O srzip -o four.sr
```

For a verdict, use `python3 bringup/capture.py sbus --file sbus.sr` or
`python3 bringup/capture.py sbus --file sbus.vcd`. Substitute the demo
and file together. PASS exits 0. A mismatch exits 1. For raw annotations
run these commands. For VCD replace `-i NAME.sr` by `-i NAME.vcd -I vcd`.

```sh
U=uart=rx-data:rx-warnings:rx-break:rx-parity-err
S=spi:clk=D0:mosi=D1:miso=D2:cs=D3:cpol=0:cpha=0
sigrok-cli -i uart.sr -P uart:rx=D0:baudrate=115200 -A "$U" --protocol-decoder-samplenum
sigrok-cli -i sbus.sr -P uart:rx=D0:baudrate=100000:parity=even:stop_bits=2.0:invert_rx=yes -A "$U" --protocol-decoder-samplenum
sigrok-cli -i can.sr -P can:can_rx=D1:nominal_bitrate=62500 -A can=fields:warnings --protocol-decoder-samplenum
sigrok-cli -i ws.sr -P rgb_led_ws281x:din=D0 -A rgb_led_ws281x=rgb --protocol-decoder-samplenum
sigrok-cli -i midi.sr -P uart:rx=D0:baudrate=31250,midi -A "$U,midi" --protocol-decoder-samplenum
sigrok-cli -i spi.sr -P "$S" -A spi=mosi-transfer:warnings --protocol-decoder-samplenum
sigrok-cli -i spi.sr -P "$S" -A spi=miso-transfer:warnings --protocol-decoder-samplenum
sigrok-cli -i four.sr -P uart:rx=D0:baudrate=115200 -A "$U" --protocol-decoder-samplenum
sigrok-cli -i four.sr -P uart:rx=D1:baudrate=31250,midi -A "$U,midi" --protocol-decoder-samplenum
sigrok-cli -i four.sr -P wiegand:d0=D2:d1=D3:bitwidth_ms=1 -A wiegand=state --protocol-decoder-samplenum
sigrok-cli -i four.sr -P i2s:sck=D4:ws=D5:sd=D6 -A i2s --protocol-decoder-samplenum
```

## Rehearse without a board

Use the [repository dependencies](../README.md#running). From the root run

```sh
(cd test && make COCOTB_TEST_MODULES=test_bringup)
python3 bringup/capture.py can --file test/sim_build/bringup/can.vcd
python3 bringup/capture.py spi --file test/sim_build/bringup/part.sr --jedec 123456
make -C test/board_emu
(cd test/board_emu && node run_compat.mjs --bringup && node run_board.mjs bringup)
```

[The separate suite](../test/test_bringup.py) drives SPI on RTL. It
records actual pad values, compares both plans with the glitch example
and uses [the PC judges](capture.py) on VCD and resampled sessions.
The synthetic flash reply is 12 34 56. It exercises MISO without a flash
model. Icarus can report a missing `firmware.hex` from the unused
[picosoc model](../test/spiflash.v). That model has no 9F command. The deliberate FAIL with INJ 0,0,0 must be followed by rejection
of three clean messages. The [RP2040 emulator](../test/board_emu/README.md)
compares SPI requests on a recorder. It also checks the link and receives
hello against RTL. Neither run exercises the board setup code, analogue pad
behaviour, USB capture hardware or a real external part.

[competition]: https://tinytapeout.com/competitions/jane-street-tt-protocol-emulator/
[etr]: https://tinytapeout.com/guides/get-started-demoboard-etr/
[sdk]: https://github.com/TinyTapeout/tt-micropython-firmware/blob/f2e54ebe45083b6f8ddb3192c042a450c2b8809e/README.md
[v3]: https://github.com/TinyTapeout/tt-micropython-firmware/blob/f2e54ebe45083b6f8ddb3192c042a450c2b8809e/src/ttboard/pins/gpio_map_dbv3.py#L91-L121
[v2]: https://github.com/TinyTapeout/tt-micropython-firmware/blob/v2.0.4/src/ttboard/pins/gpio_map.py#L244-L273
[mux]: https://github.com/TinyTapeout/tt-micropython-firmware/blob/f2e54ebe45083b6f8ddb3192c042a450c2b8809e/src/ttboard/project_mux.py#L525-L564
[config]: https://github.com/TinyTapeout/tt-micropython-firmware/blob/f2e54ebe45083b6f8ddb3192c042a450c2b8809e/src/ttboard/demoboard.py#L507-L575
[clock]: https://github.com/TinyTapeout/tt-micropython-firmware/blob/f2e54ebe45083b6f8ddb3192c042a450c2b8809e/src/ttboard/demoboard.py#L217-L407
[pins]: https://github.com/TinyTapeout/tt-micropython-firmware/blob/f2e54ebe45083b6f8ddb3192c042a450c2b8809e/src/ttboard/pins/pins.py#L142-L152
[pull]: https://github.com/TinyTapeout/tt-micropython-firmware/blob/f2e54ebe45083b6f8ddb3192c042a450c2b8809e/src/ttboard/pins/standard.py#L73-L79
[flash]: https://www.winbond.com/upload/technical-support/f0f72951-b845-42ea-9010-faaeab26872f.pdf#page=17
[cli]: https://www.sigrok.org/wiki/Sigrok-cli
[fx2]: https://github.com/sigrokproject/libsigrok/blob/libsigrok-0.5.2/src/hardware/fx2lafw/api.c#L130-L160
