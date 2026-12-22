# Example programs

One assembly file per protocol engine. Each is generated from
[`model/firmware.ml`](../model/firmware.ml), the firmware the test suite
runs, and opens with that firmware's documentation: pins, thread
configuration, and what the host's FIFO words mean. `dune build` regenerates
them, so they cannot drift.

| File | Protocol | Instructions |
|---|---|---|
| [`uart_tx.s`](uart_tx.s) | UART transmitter, 8N1 | 15 |
| [`uart_rx.s`](uart_rx.s) | UART receiver, with framing-error recovery | 15 |
| [`spi_controller.s`](spi_controller.s) | SPI controller, mode 0, any speed | 26 |
| [`spi_fast.s`](spi_fast.s) | SPI controller, side-set, 2 cycles per bit | 26 |
| [`spi_mode1.s`](spi_mode1.s), [`spi_mode2.s`](spi_mode2.s), [`spi_mode3.s`](spi_mode3.s) | SPI controller, modes 1, 2 and 3; mode 2 has [its own check](spi_mode2) | 26 each |
| [`spi_target.s`](spi_target.s) | SPI device, mode 0 | 23 |
| [`i2c_controller.s`](i2c_controller.s) | I2C controller, writes, timed by loops | 49 |
| [`i2c.s`](i2c.s) | I2C controller, reads and writes, timed by the clock divider | 30 |
| [`i2c_target.s`](i2c_target.s) | I2C target, 7-bit address, clock stretching | 63 |
| [`jtag.s`](jtag.s) | JTAG controller | 11 |
| [`swd.s`](swd.s) | Arm SWD clock engine | 11 |
| [`usb.s`](usb.s) | Low-speed USB: send, and receive with clock recovery | 49 |
| [`onewire.s`](onewire.s) | 1-Wire bus engine | 25 |
| [`ps2_rx.s`](ps2_rx.s), [`ps2_tx.s`](ps2_tx.s) | PS/2 host: receiver and transmitter, one on each thread | 11 + 21 |
| [`can_rx.s`](can_rx.s), [`can_tx.s`](can_tx.s) | CAN node: a receiver that checks the CRC and acknowledges, behind the bit sampler, and a transmitter that stuffs the bits and makes the CRC, one on each thread | 59 + 91 |
| [`ethernet/`](ethernet) | 10BASE-T Ethernet, a transmitter with link pulses and a receiver, in a folder of their own | 70 + 14 |
| [`i2s_tx.s`](i2s_tx.s) | I2S transmitter, 16-bit stereo | 11 |
| [`dmx_tx.s`](dmx_tx.s) | DMX512 transmitter | 26 |
| [`wiegand_tx.s`](wiegand_tx.s) | Wiegand transmitter | 17 |
| [`nec_tx.s`](nec_tx.s) | NEC infrared transmitter, with carrier | 25 |
| [`mdio.s`](mdio.s) | MDIO controller (Ethernet PHY management) | 7 |
| [`dali_tx.s`](dali_tx.s) | DALI forward frame transmitter | 17 |
| [`rc5_tx.s`](rc5_tx.s) | RC-5 infrared transmitter, with carrier | 37 |
| [`wiegand_rx.s`](wiegand_rx.s) | Wiegand receiver | 16 |
| [`nec_rx.s`](nec_rx.s) | NEC infrared receiver | 33 |
| [`dali_rx.s`](dali_rx.s) | DALI receiver, through the bit sampler | 9 |
| [`rc5_rx.s`](rc5_rx.s) | RC-5 infrared receiver, through the bit sampler | 9 |
| [`microwire.s`](microwire.s) | Microwire controller | 10 |
| [`cec.s`](cec.s) | HDMI-CEC initiator | 38 |
| [`ir_tx.s`](ir_tx.s) | Infrared burst sender (RC-6 can be sent with it, framed by the driver) | 7 |
| [`stepper.s`](stepper.s) | Step and direction, for stepper motor drivers | 10 |
| [`dht.s`](dht.s) | AM2302 / DHT22 and DHT11 sensor reader | 27 |
| [`bitstream.s`](bitstream.s) | Levels at a fixed rate (Qi, EM4100 and Morse can be sent with it, framed by the driver) | 3 |
| [`tdm_tx.s`](tdm_tx.s) | TDM audio transmitter | 18 |
| [`tlc5620.s`](tlc5620.s) | TLC5620 DAC writer | 12 |
| [`pwm.s`](pwm.s) | PWM, RC servo pulses | 8 |
| [`nes_pad.s`](nes_pad.s) | NES gamepad | 7 |
| [`sbus_tx.s`](sbus_tx.s) | SBUS transmitter, inverted characters made on the chip | 22 |
| [`dshot.s`](dshot.s) | DShot, the checksum made on the chip | 19 |
| [`xy2_x.s`](xy2_x.s), [`xy2_y.s`](xy2_y.s) | XY2-100 galvanometer scanner, one axis on each thread | 17 + 20 |
| [`caliper.s`](caliper.s) | A digital caliper's data port | 21 |
| [`i3c.s`](i3c.s) | MIPI I3C controller, SDR, with ENTDAA | 63 |
| [`sent_tx.s`](sent_tx.s) | SAE J2716 SENT transmitter | 59 |
| [`j1850_tx.s`](j1850_tx.s) | SAE J1850 VPW transmitter | 55 |
| [`sirc_tx.s`](sirc_tx.s) | Sony SIRC infrared transmitter, with carrier | 40 |
| [`sle4442.s`](sle4442.s) | SLE 4442 memory card reader | 40 |
| [`cjtag.s`](cjtag.s) | Compact JTAG (IEEE 1149.7), OScan1 | 55 |
| [`pjdl.s`](pjdl.s) | PJON over PJDL, sending | 56 |
| [`lfast.s`](lfast.s) | NXP LFAST with SIPI frames, sending | 33 |
| [`mil1553_bc.s`](mil1553_bc.s), [`mil1553_mon.s`](mil1553_mon.s) | MIL-STD-1553B bus controller and its listener | 53 + 23 |
| [`arinc429_tx.s`](arinc429_tx.s) | ARINC 429 transmitter | 38 |
| [`spacewire_chars.s`](spacewire_chars.s), [`spacewire_ds.s`](spacewire_ds.s) | SpaceWire characters and data-strobe encoder | 45 + 13 |
| [`iso7816.s`](iso7816.s), [`iso7816_clk.s`](iso7816_clk.s) | ISO 7816-3 card reader and the card's clock | 62 + 2 |
| [`knx_tx.s`](knx_tx.s) | KNX TP1 sender that reads the ACK | 63 |
| [`mvb.s`](mvb.s) | MVB train bus, master and slave frames | 113 |
| [`ltc.s`](ltc.s) | SMPTE linear timecode | 78 |
| [`dcc.s`](dcc.s) | DCC model railway command station, both rails | 63 |
| [`opentherm.s`](opentherm.s) | OpenTherm room thermostat and boiler, both ends on two threads | 137 |
| [`adb_host.s`](adb_host.s) | Apple Desktop Bus host, Talk and Listen | 45 |
| [`adb_keyboard.s`](adb_keyboard.s) | Apple Desktop Bus keyboard, with the thread that says a reply is waiting | 61 |
| [`joybus_console.s`](joybus_console.s), [`joybus_controller.s`](joybus_controller.s) | Joybus console and GameCube controller, on one wire | 33 + 87 |
| [`iebus_master.s`](iebus_master.s), [`iebus_slave.s`](iebus_slave.s) | IEBus master and a unit on the same bus | 57 + 72 |
| [`railcom_station.s`](railcom_station.s), [`railcom_decoder.s`](railcom_decoder.s), [`railcom_sender.s`](railcom_sender.s), [`railcom_detector.s`](railcom_detector.s) | RailCom: a command station with the cutout, a locomotive decoder that answers in it, and a detector, on four threads | 77 + 134 + 85 + 41 |
| [`kaseikyo_tx.s`](kaseikyo_tx.s) | Kaseikyo (Panasonic) infrared transmitter, parity and check byte made on the chip | 99 |
| [`denon_tx.s`](denon_tx.s) | Denon and Sharp infrared transmitter, the inverted second frame made on the chip | 32 |
| [`lego_pf.s`](lego_pf.s) | LEGO Power Functions IR remote, LRC and repeats made on the chip | 85 |
| [`rc_mm.s`](rc_mm.s) | RC-MM infrared transmitter, 12, 24 and 32-bit frames | 78 |
| [`fdxb.s`](fdxb.s) | FDX-B animal tag and a reader of it, on three threads | 60 + 34 + 46 |
| [`mfm_encode.s`](mfm_encode.s), [`mfm_write.s`](mfm_write.s) | MFM floppy disk writing: the cells, marks and CRCs, and the write data line | 58 + 3 |
| [`bissc_master.s`](bissc_master.s), [`bissc_slave.s`](bissc_slave.s) | BiSS-C master and a position encoder, wired to each other | 57 + 38 |
| [`hdq_host.s`](hdq_host.s), [`hdq_gauge.s`](hdq_gauge.s) | TI HDQ host and a fuel gauge on the same wire | 36 + 54 |
| [`svi2_cpu.s`](svi2_cpu.s), [`svi2_cpu_svt.s`](svi2_cpu_svt.s), [`svi2_vr.s`](svi2_vr.s), [`svi2_vr_svt.s`](svi2_vr_svt.s) | SVI2 processor (commands out, telemetry in) and voltage regulator (commands in, telemetry out), on one chip | 53 + 52 + 58 + 36 |
| [`rvswd_probe.s`](rvswd_probe.s), [`rvswd_probe_rx.s`](rvswd_probe_rx.s), [`rvswd_dm.s`](rvswd_dm.s), [`rvswd_dm_reply.s`](rvswd_dm_reply.s) | WCH RVSWD debug probe (frames out, answers in) and a CH32V debug module (writes taken, reads answered), on one chip | 61 + 31 + 61 + 50 |
| [`keeloq_cipher.s`](keeloq_cipher.s), [`keeloq_tx.s`](keeloq_tx.s), [`keeloq_key.s`](keeloq_key.s), [`keeloq_low.s`](keeloq_low.s) | KeeLoq code hopping encoder (HCS300, HCS301): the cipher computed on the chip and the code word sent | 93 + 38 + 35 + 41 |
| [`adat_frame.s`](adat_frame.s), [`adat_line.s`](adat_line.s) | ADAT transmitter: the frames built on one thread, NRZI on the line on another | 63 + 5 |
| [`swire_master.s`](swire_master.s), [`swire_slave.s`](swire_slave.s) | Telink SWire master (a programmer) and slave on the same wire | 41 + 71 |
| [`tm1637_bus.s`](tm1637_bus.s), [`tm1637_regs.s`](tm1637_regs.s), [`tm1637_ctl.s`](tm1637_ctl.s) | TM1637 LED display driver (its two-wire interface and its command decoder) and the microcontroller that drives it, on one chip | 62 + 64 + 20 |
| [`onkyo_ri_tx.s`](onkyo_ri_tx.s), [`onkyo_ri_rx.s`](onkyo_ri_rx.s) | Onkyo RI sender and receiver (the 3.5 mm link between Onkyo audio components), on one chip | 26 + 32 |
| [`rc6_tx.s`](rc6_tx.s) | RC-6 infrared transmitter, the whole frame made on the chip | 118 |
| [`em4100_tx.s`](em4100_tx.s) | EM4100 tag, parities made on the chip | 119 |
| [`qi_tx.s`](qi_tx.s) | Qi packets, framing and checksum made on the chip | 105 |
| [`morse_tx.s`](morse_tx.s) | Morse code keyed by the chip | 19 |
| [`echo.s`](echo.s) | TX FIFO to RX FIFO, for bring-up | 5 |
| [`ws2812/`](ws2812) | WS2812 LEDs: the blind firmware test, with its task and hidden test | 16 |
| [`glitch/`](glitch) | One wrong bit on purpose: the output injector damages a CAN frame and an SBUS message, programs unchanged | `can_tx.s`, `sbus_tx.s` |
| [`selftest/`](selftest) | A self-test for a bare board: registers, both kinds of memory, all four threads and the pads, with nothing wired to the pins | 18 + 256 + 22 |

Two-thread images (full-duplex UART, SPI beside UART, the I2C-to-SPI
bridge, the USB host, PS/2, CAN) place two of these in one image; see
`Two_protocols`, `Bridge`, `Uart_duplex`, `Usb_host`, `Ps2` and `Can` in
`model/firmware.ml`.

## Try one

`pe_sim` assembles a program, or runs it on the reference model (the model
the RTL is checked against every cycle) and prints the pins whenever they
change.

    dune build bin/pe_sim.exe
    pe_sim() { _build/default/bin/pe_sim.exe "$@"; }

    pe_sim asm examples/jtag.s          # 11 hex words, as loaded over SPI

    printf '6\n0x55\n' > _build/uart.tx # divisor - 4 (10 cycles per bit), then a byte
    pe_sim run examples/uart_tx.s -mode 0=pp -tx _build/uart.tx -cycles 140 \
      -config out_base=0,out_count=1,set_base=0,set_count=1,threshold=8

The UART run prints P0 (bit 0 of the hex byte) changing every 10 cycles: a
start bit, 0x55 least significant bit first, and the stop bit:

    pins 0 ff
    pins 5 fe
    pins 15 ff
    pins 25 fe
    ...
    pins 95 ff

`pe_sim timing` works the same out from the program alone, for every loop:

    pe_sim timing examples/uart_tx.s
    next           3  not fixed: contains a loop it cannot count
    start          6  counted loop: 1 tick a turn, x + 1 turns
    bit            7  y + 4 ticks
    hold           9  counted loop: 1 tick a turn, x + 1 turns
    stop          13  counted loop: 1 tick a turn, x + 1 turns

Each data bit takes Y + 4 ticks, whichever way the program goes, and the
host loads Y with the divisor less 4. Put `; @period y + 4` on the `bit:`
line and `pe_sim asm` refuses the program if a change makes any path
through that loop take another time. [`TIMING.md`](TIMING.md) has every loop
of every program here.

On the chip, `host/protocol_emulator.py` does the loading and the FIFO
words (`UartTx`, `SpiController`, `SpiDevice`, `I2cDevice`,
`JtagController`, `SwdController`, `UsbHost`, `OneWire`, `Ps2`, `Can`).
