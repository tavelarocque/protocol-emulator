# Coverage: every protocol in two outside decoder catalogues

The census draws protocols at random. This page asks the question the other
way round: take every protocol in two decoder catalogues this project did not
write, and say what happened to each one on the chip.

The catalogues are sigrok's (the decoders of sigrok-cli 0.7.2, the package
the tests use, and of libsigrokdecode at commit `71f45144`, which has
decoders the package does not ship) and DreamSourceLab's for DSView (commit
`2e9e2c8`). A decoder counts if it reads pins and decodes a protocol, under
round 1's rules 1 and 2 ([`PREREG.md`](PREREG.md)); decoders of one protocol
count once (DSView's `0:i2c` is I2C). Each protocol is then matched to its
evidence: a chip-level test in [`test/test.py`](../test/test.py) that hands
the recorded pins to that protocol's decoder, or a census or pilot hand-in
judged by it. [`coverage.py`](coverage.py) does the matching from the
repository itself, not from a list, and fails if any protocol has no
evidence; CI runs it on every push (`census_rtl`).

**The result.** The two catalogues hold 72 protocols that are decoded from
pins. Four are parallel buses of 11 to 16 lines (GPIB, IEEE-488, the Z80 and
Intel 8048 memory buses), which 8 protocol pins cannot carry. Of the 68 that
fit, **all 68 run** as firmware, each judged by the catalogue's own decoder.
Two were out of reach or failed in round 2 on v2.3 and run now:

- **FrSky PXX1** failed in round 2 on v2.3: the blind hand-in got the
  header, channel packing, bit stuffing, line code and frame period right,
  and its CRC wrong ([`RESULTS2.md`](RESULTS2.md)). FrSky's CRC is computed a
  byte at a time from a reflected `0x8408` table, which no 16-bit setting of
  the bit-serial CRC register computes alone
  ([`pxx1_crc_search.py`](pxx1_crc_search.py)). With v2.4's 1-cycle `xor`
  instruction, thread 0 computes the table step on-chip using the CRC
  register plus `xor` and chains bytes to thread 1 (`pxx1_crc` and
  `pxx1_tx`), verified against DSView's `pxx1` decoder in `test_pxx1`.
  Round 2's v2.3 result stands as reported.
- **IRMP infrared** had no decoder that runs in round 2: sigrok's `ir_irmp`
  calls a native library sigrok-cli 0.7.2 does not have. That library is in
  sigrok's own source at the commit above, and
  [`test/extra_decoders.sh`](../test/extra_decoders.sh) now builds it, as
  libsigrokdecode's own build does. With it, IRMP judges the chip's RC-5 and
  SIRC firmware in two chip-level tests (`test_rc5_irmp`, `test_sirc_irmp`):
  it must name the protocol, the address and the command, and must not once
  a burst is blanked out. Round 2's result stands as reported; the tests
  came after it.

All 68 run as firmware: four of them (RC-6, Qi, EM4100 and Morse) are also
tested framed by the host driver on two senders that know no code, but each
has a program that makes the whole frame on the chip too. The chip-level
tests run on the RTL and on the post-layout gate netlist. The 26 census
programs and 3 pilot programs among the 68 passed their hidden tests on the
reference model, and all of them run on the Hardcaml RTL in CI, with the same
pin events on the same clock as the reference model and the same received
words ([`run_on_chip.py`](run_on_chip.py)).
Round 3 then rebuilt blind the five of the 68 that only the repository's own
tests had run (cJTAG, J1850 VPW, SIRC, SLE 44xx and SDQ); all five passed
([`RESULTS3.md`](RESULTS3.md)), and they run on the RTL in CI too. Their
chip-level tests came first, so those stay the first evidence below.

## Every protocol

The output of `python3 flex/coverage.py --fetch`, its summary line first.

72 protocols decoded from pins in the two catalogues; 4 need more than 8 pins; of the 68 that fit, 68 run.

| Protocol (decoder id) | Catalogue | Result | Evidence |
|---|---|---|---|
| `ac97` | DSView and sigrok | runs | round 1, `flex/census/ac97/` |
| `am230x` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `aud` | DSView and sigrok | runs | round 1, `flex/census/aud/` |
| `avr_pdi` | DSView and sigrok | runs | round 1, `flex/census/avr_pdi/` |
| `c2` | DSView | runs | round 2, `flex/census2/c2/` |
| `caliper` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `can` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `can_fd` | DSView | runs | round 2, `flex/census2/can_fd/` |
| `cec` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `cjtag` | DSView and sigrok | runs | chip-level test in `test/test.py`; round 3: pass, `flex/census3/A/cjtag/` |
| `dali` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `dcf77` | DSView and sigrok | runs | round 1, `flex/census/dcf77/` |
| `dmx512` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `dsi` | DSView and sigrok | runs | round 1, `flex/census/dsi/` |
| `em4100` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `em4305` | DSView and sigrok | runs | round 1, `flex/census/em4305/` |
| `eth_an` | DSView | runs | round 2, `flex/census2/eth_an/` |
| `flexray` | DSView and sigrok | runs | round 1, `flex/census/flexray/` |
| `fsi` | DSView | runs | round 2, `flex/census2/fsi/` |
| `gpib` | DSView and sigrok | needs more pins | 16 parallel lines; the chip has 8 |
| `i2c` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `i2s` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `iec` | DSView and sigrok | runs | round 1, `flex/census/iec/` |
| `ieee488` | DSView and sigrok | needs more pins | 16 parallel lines; the chip has 8 |
| `ir_irmp` | DSView and sigrok | runs | chip-level test in `test/test.py`; round 2: no judge, `flex/census2/ir_irmp/` |
| `ir_nec` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `ir_rc5` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `ir_rc6` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `ir_sirc` | DSView and sigrok | runs | chip-level test in `test/test.py`; round 3: pass, `flex/census3/A/sirc/` |
| `jtag` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `lfast` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `lpc` | DSView and sigrok | runs | round 1, `flex/census/lpc/` |
| `maple_bus` | DSView and sigrok | runs | round 1, `flex/census/maple_bus/` |
| `mcs48` | DSView and sigrok | needs more pins | 14 parallel lines; the chip has 8 |
| `mdio` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `microwire` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `miller` | DSView and sigrok | runs | pilot, `flex/pilot/miller/` |
| `mipi_dsi` | DSView | runs | round 2, `flex/census2/mipi_dsi/` |
| `mipi_rffe` | DSView | runs | round 2, `flex/census2/mipi_rffe/` |
| `morse` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `onewire_link` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `ook` | DSView and sigrok | runs | round 1, `flex/census/ook/` |
| `pjdl` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `ps2` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `pwm` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `pxx1` | DSView | runs | chip-level test in `test/test.py`; round 2: fail, `flex/census2/pxx1/` |
| `qi` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `qspi` | DSView | runs | round 2, `flex/census2/qspi/` |
| `rc_encode` | DSView and sigrok | runs | round 1, `flex/census/rc_encode/` |
| `rgb_led_ws281x` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `sae_j1850_vpw` | DSView and sigrok | runs | chip-level test in `test/test.py`; round 3: pass, `flex/census3/A/j1850_vpw/` |
| `sda2506` | DSView and sigrok | runs | round 1, `flex/census/sda2506/` |
| `sdcard_sd` | DSView and sigrok | runs | round 1, `flex/census/sdcard_sd/` |
| `sdq` | DSView and sigrok | runs | chip-level test in `test/test.py`; round 3: pass, `flex/census3/A/sdq/` |
| `seven_segment` | DSView and sigrok | runs | round 1, `flex/census/seven_segment/` |
| `sle44xx` | DSView and sigrok | runs | chip-level test in `test/test.py`; round 3: pass, `flex/census3/A/sle4442/` |
| `spdif` | DSView and sigrok | runs | pilot, `flex/pilot/spdif/` |
| `spi` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `st7735` | DSView and sigrok | runs | pilot, `flex/pilot/st7735/` |
| `st7789` | DSView | runs | round 2, `flex/census2/st7789/` |
| `stepper_motor` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `swd` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `swim` | DSView and sigrok | runs | round 1, `flex/census/swim/` |
| `t55xx` | DSView and sigrok | runs | round 1, `flex/census/t55xx/` |
| `tdm_audio` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `tlc5620` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `uart` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `usb_power_delivery` | DSView and sigrok | runs | round 1, `flex/census/usb_power_delivery/` |
| `usb_signalling` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `wiegand` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `xy2-100` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `z80` | DSView and sigrok | needs more pins | 11 parallel lines; the chip has 8 |

## The second tier: protocols stacked on another

A sigrok decoder can take another decoder's output instead of pins: a
device's commands read from an I2C or SPI decoder, USB's requests from its
packets, PJON's packets from PJDL's bits. The same two catalogues hold 65
of these, and [`coverage.py`](coverage.py) matches each to the chip-level
tests whose recorded pins it judges, finding them in
[`test/test.py`](../test/test.py), not in a list. These count separately
from the 68 above, because most are not a program of the chip's own. For
each, the table says who makes what the stacked decoder checks:

- **made by the chip's program**: a protocol-specific program builds the
  frame (the NES gamepad's latch and clocks);
- **split**: the program makes part of it (PJDL's pads and both CRCs, the
  LFAST sync and SIPI CRC) and the host driver the rest;
- **framed by the host driver**: a generic program (SPI, I2C, UART,
  1-Wire, Microwire, MDIO, JTAG, the USB engine, or a one-character
  sender) carries bytes the host driver or the test composed. This is most
  of them, and what it shows is that the bus programs carry each device's
  traffic as its own decoder reads it.

Three decoders take a stacked input but decode no protocol of their own,
and one, the MLX90614's, cannot judge a correct transaction, so no test
could pass it honestly. A7105, UFCS, ARM ETMv3 and Oregon Scientific were
added on v2.5; sigrok's `max72xx` is its `max7219` renamed (commit
`71f45144`), counted once and run as a second judge in `test_max7219`.

65 decoders stacked on another protocol in the two catalogues; 3 decode no protocol of their own; of the 62 protocols, 61 run (1 made by the chip's own program, 58 framed by the host driver, 2 split between the two), 1 has a decoder that cannot judge a correct transaction.

| Protocol (decoder id) | Stacked on | Catalogue | Result | Evidence |
|---|---|---|---|---|
| `a7105` | spi | DSView | runs | framed by the host driver over a bus program; `test_a7105_radio` |
| `ad5626` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_ad5626` |
| `ad79x0` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_ad7920` |
| `ade77xx` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_ade7758` |
| `adf435x` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_adf435x` |
| `adns5020` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_adns5020` |
| `adxl345` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_adxl345` |
| `amulet_ascii` | uart | DSView and sigrok | runs | framed by the host driver over a bus program; `test_amulet_display` |
| `arm_etmv3` | uart | DSView and sigrok | runs | framed by the host driver over a bus program; `test_arm_etm` |
| `arm_itm` | uart | DSView and sigrok | runs | framed by the host driver over a bus program; `test_arm_itm`, `test_arm_tpiu` |
| `arm_tpiu` | uart | DSView and sigrok | runs | framed by the host driver over a bus program; `test_arm_etm`, `test_arm_tpiu` |
| `atsha204a` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_atsha204a_crypto` |
| `avr_isp` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_avr_isp` |
| `cc1101` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_cc1101` |
| `cfp` | mdio | DSView and sigrok | runs | framed by the host driver over a bus program; `test_cfp_module` |
| `ds1307` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_ds1307_clock` |
| `ds2408` | onewire_network | DSView and sigrok | runs | framed by the host driver over a bus program; `test_ds2408_switch` |
| `ds243x` | onewire_network | DSView and sigrok | runs | framed by the host driver over a bus program; `test_ds2432_eeprom` |
| `ds28ea00` | onewire_network | DSView and sigrok | runs | framed by the host driver over a bus program; `test_ds28ea00_thermometer` |
| `edid` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_edid` |
| `eeprom24xx` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_eeprom_24xx` |
| `eeprom93xx` | microwire | DSView and sigrok | runs | framed by the host driver over a bus program; `test_microwire_eeprom` |
| `enc28j60` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_enc28j60` |
| `hdcp` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_hdcp` |
| `i2cdemux` | i2c | DSView and sigrok | not a protocol | splits an I2C stream into one stream per address |
| `i2cfilter` | i2c | DSView and sigrok | not a protocol | passes on the I2C traffic of one address |
| `jtag_ejtag` | jtag | DSView and sigrok | runs | framed by the host driver over a bus program; `test_jtag_ejtag` |
| `jtag_stm32` | jtag | DSView and sigrok | runs | framed by the host driver over a bus program; `test_jtag_stm32` |
| `lin` | uart | DSView and sigrok | runs | framed by the host driver over a bus program; `test_lin` |
| `lm75` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_lm75_thermometer` |
| `ltc242x` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_ltc2422` |
| `ltc26x7` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_ltc2607_dac` |
| `max7219` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_max7219` |
| `mcp230xx` | i2c | sigrok | runs | framed by the host driver over a bus program; `test_mcp23017_expander` |
| `midi` | uart | DSView and sigrok | runs | framed by the host driver over a bus program; `test_midi` |
| `mlx90614` | i2c | DSView and sigrok | decoder cannot judge it | every copy reports a temperature only for data written after a repeated START and a write address; a real MLX90614 read (SMBus Read Word) sends a read address there and reads the data, which it never decodes |
| `modbus` | uart | DSView and sigrok | runs | framed by the host driver over a bus program; `test_modbus_rtu` |
| `mrf24j40` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_mrf24j40` |
| `mxc6225xu` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_mxc6225xu_accelerometer` |
| `nes_gamepad` | spi | DSView and sigrok | runs | made by the chip's program; `test_nes_gamepad` |
| `nrf24l01` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_nrf24l01` |
| `nrf905` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_nrf905` |
| `nunchuk` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_nunchuk` |
| `onewire_network` | onewire_link | DSView and sigrok | runs | framed by the host driver over a bus program; `test_onewire_read_rom` |
| `ook_oregon` | ook | DSView and sigrok | runs | framed by the host driver over a bus program; `test_oregon_sensor` |
| `ook_vis` | ook | DSView and sigrok | not a protocol | draws on-off keying pulses in several formats |
| `pan1321` | uart | DSView and sigrok | runs | framed by the host driver over a bus program; `test_pan1321_bluetooth` |
| `pca9571` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_pca9571_expander` |
| `pjon` | pjon_link | DSView and sigrok | runs | split between the chip's program and the host driver; `test_pjon_pjdl` |
| `rfm12` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_rfm12` |
| `rgb_led_spi` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_ws2801_leds` |
| `rtc8564` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_rtc8564_clock` |
| `sbus_futaba` | uart | DSView and sigrok | runs | framed by the host driver over a bus program; `test_sbus` |
| `sdcard_spi` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_sd_card` |
| `sipi` | lfast | DSView and sigrok | runs | split between the chip's program and the host driver; `test_lfast_sipi` |
| `spi_tpm` | spi | DSView | runs | framed by the host driver over a bus program; `test_tpm_tis_spi` |
| `spiflash` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_spi_flash_commands` |
| `ssi32` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_ssi32` |
| `st25r39xx_spi` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_st25r39xx` |
| `tca6408a` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_tca6408a_expander` |
| `ufcs` | uart | DSView | runs | framed by the host driver over a bus program; `test_ufcs` |
| `usb_packet` | usb_signalling | DSView and sigrok | runs | framed by the host driver over a bus program; `test_usb_get_descriptor` |
| `usb_request` | usb_packet | DSView and sigrok | runs | framed by the host driver over a bus program; `test_usb_get_descriptor` |
| `x2444m` | spi | DSView and sigrok | runs | framed by the host driver over a bus program; `test_x2444_novram` |
| `xfp` | i2c | DSView and sigrok | runs | framed by the host driver over a bus program; `test_xfp_module` |
