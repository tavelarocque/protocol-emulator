# Protocol and test counts

Run `python3 flex/counts.py` to regenerate this file or add `--check` to check it.
These lists trace static test paths and published results. They do not rerun the chip.
Test links go to `test/test.py`. Image names refer to `test/*.hex`.

- [Protocols with their own program](#protocols-with-their-own-program-100) (100)
- [Dedicated programs in chip tests](#dedicated-programs-in-chip-tests-71) (71)
- [Protocols first written blind](#protocols-first-written-blind-29) (29)
- [Dedicated chip protocols also rebuilt blind](#dedicated-chip-protocols-also-rebuilt-blind-26) (26)
- [Protocols in chip tests](#protocols-in-chip-tests-126) (126)
- [Device protocols on shared engines](#device-protocols-on-shared-engines-55) (55)
- [Protocols using a decoder ID absent from the package](#protocols-using-a-decoder-id-absent-from-the-package-55) (55)
- [Extra decoder calls with only packaged IDs](#extra-decoder-calls-with-only-packaged-ids-6) (6)
- [Chip tests using an outside decoder](#chip-tests-using-an-outside-decoder-135) (135)
- [Chip tests](#chip-tests-168) (168)

## Protocols with their own program (100)

Combine the dedicated chip programs with the first blind passes. A later rebuild adds no specification. The pilot's ST7735 has its own program even though its later chip test uses SPI.

| Protocol | Program | Test or result |
|---|---|---|
| 1-Wire | dedicated | [`test_onewire_read_rom`](../test/test.py#L1907) |
| 10BASE-T Ethernet | dedicated | [`test_ethernet`](../test/test.py#L8664) |
| ADAT | dedicated | [`test_adat`](../test/test.py#L6794) |
| AM2302 / DHT22, DHT11 | dedicated | [`test_dht22_sensor`](../test/test.py#L9873) |
| ARINC 429 | dedicated | [`test_arinc429`](../test/test.py#L11505) |
| Apple Desktop Bus | dedicated | [`test_adb`](../test/test.py#L5264) |
| Arm SWD | dedicated | [`test_swd`](../test/test.py#L1702) |
| BiSS-C | dedicated | [`test_bissc`](../test/test.py#L6156) |
| CAN | dedicated | [`test_can`](../test/test.py#L2819) |
| Compact JTAG | dedicated | [`test_cjtag`](../test/test.py#L1643) |
| DALI | dedicated | [`test_dali`](../test/test.py#L3704) |
| DCC | dedicated | [`test_dcc`](../test/test.py#L5080) |
| DMX512 | dedicated | [`test_dmx512`](../test/test.py#L3300) |
| DShot | dedicated | [`test_dshot`](../test/test.py#L10274) |
| Denon and Sharp infrared | dedicated | [`test_denon_sharp`](../test/test.py#L5758) |
| Digital caliper data port | dedicated | [`test_caliper`](../test/test.py#L10400) |
| EM4100 | dedicated | [`test_em4100_on_chip`](../test/test.py#L12707) |
| FDX-B | dedicated | [`test_fdxb`](../test/test.py#L5971) |
| FrSky PXX1 | dedicated | [`test_pxx1`](../test/test.py#L12867) |
| HDMI-CEC | dedicated | [`test_hdmi_cec`](../test/test.py#L4696) |
| I2C | dedicated | [`test_i2c`](../test/test.py#L293) |
| I2S | dedicated | [`test_i2s`](../test/test.py#L3268) |
| IEBus mode 2 | dedicated | [`test_iebus`](../test/test.py#L5452) |
| ISO 7816-3 smart card | dedicated | [`test_iso7816`](../test/test.py#L11798) |
| JTAG | dedicated | [`test_thirdparty_jtag`](../test/test.py#L1206) |
| Joybus | dedicated | [`test_joybus`](../test/test.py#L5355) |
| KNX TP1 | dedicated | [`test_knx_tp1`](../test/test.py#L4899) |
| Kaseikyo infrared | dedicated | [`test_kaseikyo`](../test/test.py#L5694) |
| KeeLoq | dedicated | [`test_keeloq`](../test/test.py#L6676) |
| LEGO Power Functions IR | dedicated | [`test_lego_pf`](../test/test.py#L5839) |
| MDIO | dedicated | [`test_mdio`](../test/test.py#L3557) |
| MFM floppy disk | dedicated | [`test_mfm`](../test/test.py#L6062) |
| MIL-STD-1553B | dedicated | [`test_mil1553`](../test/test.py#L11349) |
| MIPI I3C, SDR | dedicated | [`test_i3c`](../test/test.py#L10591) |
| MVB | dedicated | [`test_mvb`](../test/test.py#L4964) |
| Microwire | dedicated | [`test_microwire_eeprom`](../test/test.py#L4341) |
| Morse | dedicated | [`test_morse_on_chip`](../test/test.py#L12750) |
| NEC infrared | dedicated | [`test_nec_infrared`](../test/test.py#L3372) |
| NES gamepad | dedicated | [`test_nes_gamepad`](../test/test.py#L8540) |
| NXP LFAST with SIPI | dedicated | [`test_lfast_sipi`](../test/test.py#L4788) |
| Onkyo RI | dedicated | [`test_onkyo_ri`](../test/test.py#L7201) |
| OpenTherm | dedicated | [`test_opentherm`](../test/test.py#L5146) |
| PJON over PJDL | dedicated | [`test_pjon_pjdl`](../test/test.py#L4750) |
| PS/2 | dedicated | [`test_ps2_keyboard`](../test/test.py#L2581) |
| PWM, RC servo | dedicated | [`test_pwm`](../test/test.py#L8586) |
| Qi | dedicated | [`test_qi_on_chip`](../test/test.py#L12668) |
| RC-5 infrared | dedicated | [`test_rc5_infrared`](../test/test.py#L3750) |
| RC-6 infrared | dedicated | [`test_rc6_on_chip`](../test/test.py#L12620) |
| RC-MM infrared | dedicated | [`test_rc_mm`](../test/test.py#L5898) |
| RailCom | dedicated | [`test_railcom`](../test/test.py#L5549) |
| SAE J1850 VPW | dedicated | [`test_j1850_vpw`](../test/test.py#L10820) |
| SAE J2716 SENT | dedicated | [`test_sent_sensor`](../test/test.py#L10739) |
| SBUS | dedicated | [`test_sbus`](../test/test.py#L10120) |
| SLE 4442 memory card | dedicated | [`test_sle4442_card`](../test/test.py#L11012) |
| SMPTE linear timecode | dedicated | [`test_ltc_timecode`](../test/test.py#L5019) |
| SPI | dedicated | [`test_thirdparty_spi_flash`](../test/test.py#L708) |
| SVI2 | dedicated | [`test_svi2`](../test/test.py#L6378) |
| Sony SIRC infrared | dedicated | [`test_sony_sirc`](../test/test.py#L10888) |
| SpaceWire | dedicated | [`test_spacewire`](../test/test.py#L11614) |
| Step and direction | dedicated | [`test_stepper_motor`](../test/test.py#L9758) |
| TDM audio | dedicated | [`test_tdm_audio`](../test/test.py#L10171) |
| TI HDQ | dedicated | [`test_hdq`](../test/test.py#L6270) |
| TLC5620 DAC | dedicated | [`test_tlc5620_dac`](../test/test.py#L10209) |
| TM1637 | dedicated | [`test_tm1637`](../test/test.py#L7028) |
| Telink SWire | dedicated | [`test_swire`](../test/test.py#L6885) |
| UART | dedicated | [`test_uart_duplex`](../test/test.py#L650) |
| USB, low speed | dedicated | [`test_usb_get_descriptor`](../test/test.py#L3159) |
| WCH RVSWD | dedicated | [`test_rvswd`](../test/test.py#L6535) |
| WS2812 | dedicated | [`test_ws2812`](../test/test.py#L9718) |
| Wiegand | dedicated | [`test_wiegand`](../test/test.py#L3341) |
| XY2-100 | dedicated | [`test_xy2_100`](../test/test.py#L10337) |
| ac97 | blind | [round 1](../flex/RESULTS.md#L19) |
| aud | blind | [round 1](../flex/RESULTS.md#L21) |
| avr_pdi | blind | [round 1](../flex/RESULTS.md#L24) |
| c2 | blind | [round 2](../flex/RESULTS2.md#L28) |
| can_fd | blind | [round 2](../flex/RESULTS2.md#L27) |
| dcf77 | blind | [round 1](../flex/RESULTS.md#L33) |
| dsi | blind | [round 1](../flex/RESULTS.md#L25) |
| em4305 | blind | [round 1](../flex/RESULTS.md#L27) |
| eth_an | blind | [round 2](../flex/RESULTS2.md#L29) |
| flexray | blind | [round 1](../flex/RESULTS.md#L30) |
| fsi | blind | [round 2](../flex/RESULTS2.md#L30) |
| iec | blind | [round 1](../flex/RESULTS.md#L29) |
| lpc | blind | [round 1](../flex/RESULTS.md#L23) |
| maple_bus | blind | [round 1](../flex/RESULTS.md#L26) |
| miller | blind | [pilot](../flex/pilot/README.md#L70) |
| mipi_dsi | blind | [round 2](../flex/RESULTS2.md#L31) |
| mipi_rffe | blind | [round 2](../flex/RESULTS2.md#L32) |
| ook | blind | [round 1](../flex/RESULTS.md#L20) |
| qspi | blind | [round 2](../flex/RESULTS2.md#L34) |
| rc_encode | blind | [round 1](../flex/RESULTS.md#L22) |
| sda2506 | blind | [round 1](../flex/RESULTS.md#L37) |
| sdcard_sd | blind | [round 1](../flex/RESULTS.md#L38) |
| seven_segment | blind | [round 1](../flex/RESULTS.md#L28) |
| spdif | blind | [pilot](../flex/pilot/README.md#L71) |
| st7735 | blind | [pilot](../flex/pilot/README.md#L69) |
| st7789 | blind | [round 2](../flex/RESULTS2.md#L35) |
| swim | blind | [round 1](../flex/RESULTS.md#L35) |
| t55xx | blind | [round 1](../flex/RESULTS.md#L32) |
| usb_power_delivery | blind | [round 1](../flex/RESULTS.md#L31) |

## Dedicated programs in chip tests (71)

Count each specification once in the protocol table (`docs/protocols.md`, formerly `README.md`). Merge SPI and I2C roles. Skip the bridge, repeat senders, shared engines and SPI mode variants. Include FrSky PXX1 from [the firmware list](../docs/firmware.md) after its failed blind attempt. Each row gives one witness.

| Protocol | Chip test | Loaded images |
|---|---|---|
| 1-Wire | [`test_onewire_read_rom`](../test/test.py#L1907) | `onewire` |
| 10BASE-T Ethernet | [`test_ethernet`](../test/test.py#L8664) | `eth_tx` |
| ADAT | [`test_adat`](../test/test.py#L6794) | `adat_frame`, `adat_line` |
| AM2302 / DHT22, DHT11 | [`test_dht22_sensor`](../test/test.py#L9873) | `dht` |
| ARINC 429 | [`test_arinc429`](../test/test.py#L11505) | `arinc429_tx` |
| Apple Desktop Bus | [`test_adb`](../test/test.py#L5264) | `adb_host`, `adb_keyboard` |
| Arm SWD | [`test_swd`](../test/test.py#L1702) | `swd` |
| BiSS-C | [`test_bissc`](../test/test.py#L6156) | `bissc_master`, `bissc_slave` |
| CAN | [`test_can`](../test/test.py#L2819) | `can` |
| Compact JTAG | [`test_cjtag`](../test/test.py#L1643) | `cjtag` |
| DALI | [`test_dali`](../test/test.py#L3704) | `dali_tx` |
| DCC | [`test_dcc`](../test/test.py#L5080) | `dcc` |
| DMX512 | [`test_dmx512`](../test/test.py#L3300) | `dmx_tx` |
| DShot | [`test_dshot`](../test/test.py#L10274) | `dshot` |
| Denon and Sharp infrared | [`test_denon_sharp`](../test/test.py#L5758) | `denon_tx` |
| Digital caliper data port | [`test_caliper`](../test/test.py#L10400) | `caliper` |
| EM4100 | [`test_em4100_on_chip`](../test/test.py#L12707) | `em4100_tx` |
| FDX-B | [`test_fdxb`](../test/test.py#L5971) | `fdxb` |
| FrSky PXX1 | [`test_pxx1`](../test/test.py#L12867) | `pxx1_crc`, `pxx1_tx` |
| HDMI-CEC | [`test_hdmi_cec`](../test/test.py#L4696) | `cec` |
| I2C | [`test_i2c`](../test/test.py#L293) | `i2c_controller` |
| I2S | [`test_i2s`](../test/test.py#L3268) | `i2s_tx` |
| IEBus mode 2 | [`test_iebus`](../test/test.py#L5452) | `iebus_master`, `iebus_slave` |
| ISO 7816-3 smart card | [`test_iso7816`](../test/test.py#L11798) | `iso7816`, `iso7816_clk` |
| JTAG | [`test_thirdparty_jtag`](../test/test.py#L1206) | `jtag` |
| Joybus | [`test_joybus`](../test/test.py#L5355) | `joybus_console`, `joybus_controller` |
| KNX TP1 | [`test_knx_tp1`](../test/test.py#L4899) | `knx_tx` |
| Kaseikyo infrared | [`test_kaseikyo`](../test/test.py#L5694) | `kaseikyo_tx` |
| KeeLoq | [`test_keeloq`](../test/test.py#L6676) | `keeloq_cipher`, `keeloq_key`, `keeloq_low`, `keeloq_tx` |
| LEGO Power Functions IR | [`test_lego_pf`](../test/test.py#L5839) | `lego_pf` |
| MDIO | [`test_mdio`](../test/test.py#L3557) | `mdio` |
| MFM floppy disk | [`test_mfm`](../test/test.py#L6062) | `mfm_encode`, `mfm_write` |
| MIL-STD-1553B | [`test_mil1553`](../test/test.py#L11349) | `mil1553_bc`, `mil1553_mon` |
| MIPI I3C, SDR | [`test_i3c`](../test/test.py#L10591) | `i3c` |
| MVB | [`test_mvb`](../test/test.py#L4964) | `mvb` |
| Microwire | [`test_microwire_eeprom`](../test/test.py#L4341) | `microwire` |
| Morse | [`test_morse_on_chip`](../test/test.py#L12750) | `morse_tx` |
| NEC infrared | [`test_nec_infrared`](../test/test.py#L3372) | `nec_tx` |
| NES gamepad | [`test_nes_gamepad`](../test/test.py#L8540) | `nes_pad` |
| NXP LFAST with SIPI | [`test_lfast_sipi`](../test/test.py#L4788) | `lfast` |
| Onkyo RI | [`test_onkyo_ri`](../test/test.py#L7201) | `onkyo_ri_rx`, `onkyo_ri_tx` |
| OpenTherm | [`test_opentherm`](../test/test.py#L5146) | `opentherm` |
| PJON over PJDL | [`test_pjon_pjdl`](../test/test.py#L4750) | `pjdl` |
| PS/2 | [`test_ps2_keyboard`](../test/test.py#L2581) | `ps2` |
| PWM, RC servo | [`test_pwm`](../test/test.py#L8586) | `pwm` |
| Qi | [`test_qi_on_chip`](../test/test.py#L12668) | `qi_tx` |
| RC-5 infrared | [`test_rc5_infrared`](../test/test.py#L3750) | `rc5_tx` |
| RC-6 infrared | [`test_rc6_on_chip`](../test/test.py#L12620) | `rc6_tx` |
| RC-MM infrared | [`test_rc_mm`](../test/test.py#L5898) | `rc_mm` |
| RailCom | [`test_railcom`](../test/test.py#L5549) | `railcom_decoder`, `railcom_detector`, `railcom_sender`, `railcom_station` |
| SAE J1850 VPW | [`test_j1850_vpw`](../test/test.py#L10820) | `j1850_tx` |
| SAE J2716 SENT | [`test_sent_sensor`](../test/test.py#L10739) | `sent_tx` |
| SBUS | [`test_sbus`](../test/test.py#L10120) | `sbus_tx` |
| SLE 4442 memory card | [`test_sle4442_card`](../test/test.py#L11012) | `sle4442` |
| SMPTE linear timecode | [`test_ltc_timecode`](../test/test.py#L5019) | `ltc` |
| SPI | [`test_thirdparty_spi_flash`](../test/test.py#L708) | `spi_fast` |
| SVI2 | [`test_svi2`](../test/test.py#L6378) | `svi2_cpu`, `svi2_cpu_svt`, `svi2_vr`, `svi2_vr_svt` |
| Sony SIRC infrared | [`test_sony_sirc`](../test/test.py#L10888) | `sirc_tx` |
| SpaceWire | [`test_spacewire`](../test/test.py#L11614) | `spacewire_chars`, `spacewire_ds` |
| Step and direction | [`test_stepper_motor`](../test/test.py#L9758) | `stepper` |
| TDM audio | [`test_tdm_audio`](../test/test.py#L10171) | `tdm_tx` |
| TI HDQ | [`test_hdq`](../test/test.py#L6270) | `hdq_gauge`, `hdq_host` |
| TLC5620 DAC | [`test_tlc5620_dac`](../test/test.py#L10209) | `tlc5620` |
| TM1637 | [`test_tm1637`](../test/test.py#L7028) | `tm1637_bus`, `tm1637_ctl`, `tm1637_regs` |
| Telink SWire | [`test_swire`](../test/test.py#L6885) | `swire_master`, `swire_slave` |
| UART | [`test_uart_duplex`](../test/test.py#L650) | `uart_duplex` |
| USB, low speed | [`test_usb_get_descriptor`](../test/test.py#L3159) | `usb_host` |
| WCH RVSWD | [`test_rvswd`](../test/test.py#L6535) | `rvswd_dm`, `rvswd_dm_reply`, `rvswd_probe`, `rvswd_probe_rx` |
| WS2812 | [`test_ws2812`](../test/test.py#L9718) | `ws2812` |
| Wiegand | [`test_wiegand`](../test/test.py#L3341) | `wiegand_tx` |
| XY2-100 | [`test_xy2_100`](../test/test.py#L10337) | `xy2_x`, `xy2_y` |

## Protocols first written blind (29)

Count 3 full-chip pilot passes, 18 round 1 passes and 8 round 2 Part A passes by decoder ID. Use the original results. The other draws repeat protocols already tested.

| Protocol | Passing result |
|---|---|
| ac97 | [round 1](../flex/RESULTS.md#L19) |
| aud | [round 1](../flex/RESULTS.md#L21) |
| avr_pdi | [round 1](../flex/RESULTS.md#L24) |
| c2 | [round 2](../flex/RESULTS2.md#L28) |
| can_fd | [round 2](../flex/RESULTS2.md#L27) |
| dcf77 | [round 1](../flex/RESULTS.md#L33) |
| dsi | [round 1](../flex/RESULTS.md#L25) |
| em4305 | [round 1](../flex/RESULTS.md#L27) |
| eth_an | [round 2](../flex/RESULTS2.md#L29) |
| flexray | [round 1](../flex/RESULTS.md#L30) |
| fsi | [round 2](../flex/RESULTS2.md#L30) |
| iec | [round 1](../flex/RESULTS.md#L29) |
| lpc | [round 1](../flex/RESULTS.md#L23) |
| maple_bus | [round 1](../flex/RESULTS.md#L26) |
| miller | [pilot](../flex/pilot/README.md#L70) |
| mipi_dsi | [round 2](../flex/RESULTS2.md#L31) |
| mipi_rffe | [round 2](../flex/RESULTS2.md#L32) |
| ook | [round 1](../flex/RESULTS.md#L20) |
| qspi | [round 2](../flex/RESULTS2.md#L34) |
| rc_encode | [round 1](../flex/RESULTS.md#L22) |
| sda2506 | [round 1](../flex/RESULTS.md#L37) |
| sdcard_sd | [round 1](../flex/RESULTS.md#L38) |
| seven_segment | [round 1](../flex/RESULTS.md#L28) |
| spdif | [pilot](../flex/pilot/README.md#L71) |
| st7735 | [pilot](../flex/pilot/README.md#L69) |
| st7789 | [round 2](../flex/RESULTS2.md#L35) |
| swim | [round 1](../flex/RESULTS.md#L35) |
| t55xx | [round 1](../flex/RESULTS.md#L32) |
| usb_power_delivery | [round 1](../flex/RESULTS.md#L31) |

## Dedicated chip protocols also rebuilt blind (26)

Count a protocol once across rounds 2B, 3A and 3B. Of 5 passes in 3A, 4 have dedicated chip programs. [SDQ](../flex/RESULTS3.md#L19) uses 1-Wire in [`test_sdq_bq2022a`](../test/test.py#L11154). Counting its first dedicated program as blind instead would give 30 blind and 101 overall.

| Protocol | Chip test | Blind passes |
|---|---|---|
| AM2302 / DHT22, DHT11 | [`test_dht22_sensor`](../test/test.py#L9873) | [2B](../flex/RESULTS2.md#L90) |
| ARINC 429 | [`test_arinc429`](../test/test.py#L11505) | [2B](../flex/RESULTS2.md#L96) |
| Digital caliper data port | [`test_caliper`](../test/test.py#L10400) | [2B](../flex/RESULTS2.md#L100) |
| CAN | [`test_can`](../test/test.py#L2819) | [2B](../flex/RESULTS2.md#L91), [3B](../flex/RESULTS3.md#L101) |
| HDMI-CEC | [`test_hdmi_cec`](../test/test.py#L4696) | [2B](../flex/RESULTS2.md#L93) |
| Compact JTAG | [`test_cjtag`](../test/test.py#L1643) | [3A](../flex/RESULTS3.md#L15) |
| DMX512 | [`test_dmx512`](../test/test.py#L3300) | [2B](../flex/RESULTS2.md#L105) |
| DShot | [`test_dshot`](../test/test.py#L10274) | [2B](../flex/RESULTS2.md#L87) |
| I2C | [`test_i2c`](../test/test.py#L293) | [2B](../flex/RESULTS2.md#L92), [2B](../flex/RESULTS2.md#L102) |
| RC-6 infrared | [`test_rc6_on_chip`](../test/test.py#L12620) | [3B](../flex/RESULTS3.md#L106) |
| Sony SIRC infrared | [`test_sony_sirc`](../test/test.py#L10888) | [3A](../flex/RESULTS3.md#L17), [3B](../flex/RESULTS3.md#L104) |
| JTAG | [`test_thirdparty_jtag`](../test/test.py#L1206) | [2B](../flex/RESULTS2.md#L86) |
| NXP LFAST with SIPI | [`test_lfast_sipi`](../test/test.py#L4788) | [2B](../flex/RESULTS2.md#L104) |
| SMPTE linear timecode | [`test_ltc_timecode`](../test/test.py#L5019) | [2B](../flex/RESULTS2.md#L99) |
| PJON over PJDL | [`test_pjon_pjdl`](../test/test.py#L4750) | [2B](../flex/RESULTS2.md#L94) |
| PS/2 | [`test_ps2_keyboard`](../test/test.py#L2581) | [3B](../flex/RESULTS3.md#L109) |
| SAE J1850 VPW | [`test_j1850_vpw`](../test/test.py#L10820) | [3A](../flex/RESULTS3.md#L16), [3B](../flex/RESULTS3.md#L102) |
| SAE J2716 SENT | [`test_sent_sensor`](../test/test.py#L10739) | [2B](../flex/RESULTS2.md#L103) |
| SBUS | [`test_sbus`](../test/test.py#L10120) | [2B](../flex/RESULTS2.md#L101) |
| SLE 4442 memory card | [`test_sle4442_card`](../test/test.py#L11012) | [3A](../flex/RESULTS3.md#L18) |
| SpaceWire | [`test_spacewire`](../test/test.py#L11614) | [2B](../flex/RESULTS2.md#L89) |
| TDM audio | [`test_tdm_audio`](../test/test.py#L10171) | [3B](../flex/RESULTS3.md#L108) |
| TLC5620 DAC | [`test_tlc5620_dac`](../test/test.py#L10209) | [2B](../flex/RESULTS2.md#L95) |
| UART | [`test_uart_duplex`](../test/test.py#L650) | [3B](../flex/RESULTS3.md#L103) |
| Wiegand | [`test_wiegand`](../test/test.py#L3341) | [2B](../flex/RESULTS2.md#L98), [3B](../flex/RESULTS3.md#L105) |
| XY2-100 | [`test_xy2_100`](../test/test.py#L10337) | [2B](../flex/RESULTS2.md#L97) |

## Protocols in chip tests (126)

Combine dedicated programs and shared-engine tests. Exclude blind-only evidence.

| Protocol | Program | Test or result |
|---|---|---|
| 1-Wire | dedicated | [`test_onewire_read_rom`](../test/test.py#L1907) |
| 10BASE-T Ethernet | dedicated | [`test_ethernet`](../test/test.py#L8664) |
| ADAT | dedicated | [`test_adat`](../test/test.py#L6794) |
| AM2302 / DHT22, DHT11 | dedicated | [`test_dht22_sensor`](../test/test.py#L9873) |
| ARINC 429 | dedicated | [`test_arinc429`](../test/test.py#L11505) |
| Apple Desktop Bus | dedicated | [`test_adb`](../test/test.py#L5264) |
| Arm SWD | dedicated | [`test_swd`](../test/test.py#L1702) |
| BiSS-C | dedicated | [`test_bissc`](../test/test.py#L6156) |
| CAN | dedicated | [`test_can`](../test/test.py#L2819) |
| Compact JTAG | dedicated | [`test_cjtag`](../test/test.py#L1643) |
| DALI | dedicated | [`test_dali`](../test/test.py#L3704) |
| DCC | dedicated | [`test_dcc`](../test/test.py#L5080) |
| DMX512 | dedicated | [`test_dmx512`](../test/test.py#L3300) |
| DShot | dedicated | [`test_dshot`](../test/test.py#L10274) |
| Denon and Sharp infrared | dedicated | [`test_denon_sharp`](../test/test.py#L5758) |
| Digital caliper data port | dedicated | [`test_caliper`](../test/test.py#L10400) |
| EM4100 | dedicated | [`test_em4100_on_chip`](../test/test.py#L12707) |
| FDX-B | dedicated | [`test_fdxb`](../test/test.py#L5971) |
| FrSky PXX1 | dedicated | [`test_pxx1`](../test/test.py#L12867) |
| HDMI-CEC | dedicated | [`test_hdmi_cec`](../test/test.py#L4696) |
| I2C | dedicated | [`test_i2c`](../test/test.py#L293) |
| I2S | dedicated | [`test_i2s`](../test/test.py#L3268) |
| IEBus mode 2 | dedicated | [`test_iebus`](../test/test.py#L5452) |
| ISO 7816-3 smart card | dedicated | [`test_iso7816`](../test/test.py#L11798) |
| JTAG | dedicated | [`test_thirdparty_jtag`](../test/test.py#L1206) |
| Joybus | dedicated | [`test_joybus`](../test/test.py#L5355) |
| KNX TP1 | dedicated | [`test_knx_tp1`](../test/test.py#L4899) |
| Kaseikyo infrared | dedicated | [`test_kaseikyo`](../test/test.py#L5694) |
| KeeLoq | dedicated | [`test_keeloq`](../test/test.py#L6676) |
| LEGO Power Functions IR | dedicated | [`test_lego_pf`](../test/test.py#L5839) |
| MDIO | dedicated | [`test_mdio`](../test/test.py#L3557) |
| MFM floppy disk | dedicated | [`test_mfm`](../test/test.py#L6062) |
| MIL-STD-1553B | dedicated | [`test_mil1553`](../test/test.py#L11349) |
| MIPI I3C, SDR | dedicated | [`test_i3c`](../test/test.py#L10591) |
| MVB | dedicated | [`test_mvb`](../test/test.py#L4964) |
| Microwire | dedicated | [`test_microwire_eeprom`](../test/test.py#L4341) |
| Morse | dedicated | [`test_morse_on_chip`](../test/test.py#L12750) |
| NEC infrared | dedicated | [`test_nec_infrared`](../test/test.py#L3372) |
| NES gamepad | dedicated | [`test_nes_gamepad`](../test/test.py#L8540) |
| NXP LFAST with SIPI | dedicated | [`test_lfast_sipi`](../test/test.py#L4788) |
| Onkyo RI | dedicated | [`test_onkyo_ri`](../test/test.py#L7201) |
| OpenTherm | dedicated | [`test_opentherm`](../test/test.py#L5146) |
| PJON over PJDL | dedicated | [`test_pjon_pjdl`](../test/test.py#L4750) |
| PS/2 | dedicated | [`test_ps2_keyboard`](../test/test.py#L2581) |
| PWM, RC servo | dedicated | [`test_pwm`](../test/test.py#L8586) |
| Qi | dedicated | [`test_qi_on_chip`](../test/test.py#L12668) |
| RC-5 infrared | dedicated | [`test_rc5_infrared`](../test/test.py#L3750) |
| RC-6 infrared | dedicated | [`test_rc6_on_chip`](../test/test.py#L12620) |
| RC-MM infrared | dedicated | [`test_rc_mm`](../test/test.py#L5898) |
| RailCom | dedicated | [`test_railcom`](../test/test.py#L5549) |
| SAE J1850 VPW | dedicated | [`test_j1850_vpw`](../test/test.py#L10820) |
| SAE J2716 SENT | dedicated | [`test_sent_sensor`](../test/test.py#L10739) |
| SBUS | dedicated | [`test_sbus`](../test/test.py#L10120) |
| SLE 4442 memory card | dedicated | [`test_sle4442_card`](../test/test.py#L11012) |
| SMPTE linear timecode | dedicated | [`test_ltc_timecode`](../test/test.py#L5019) |
| SPI | dedicated | [`test_thirdparty_spi_flash`](../test/test.py#L708) |
| SVI2 | dedicated | [`test_svi2`](../test/test.py#L6378) |
| Sony SIRC infrared | dedicated | [`test_sony_sirc`](../test/test.py#L10888) |
| SpaceWire | dedicated | [`test_spacewire`](../test/test.py#L11614) |
| Step and direction | dedicated | [`test_stepper_motor`](../test/test.py#L9758) |
| TDM audio | dedicated | [`test_tdm_audio`](../test/test.py#L10171) |
| TI HDQ | dedicated | [`test_hdq`](../test/test.py#L6270) |
| TLC5620 DAC | dedicated | [`test_tlc5620_dac`](../test/test.py#L10209) |
| TM1637 | dedicated | [`test_tm1637`](../test/test.py#L7028) |
| Telink SWire | dedicated | [`test_swire`](../test/test.py#L6885) |
| UART | dedicated | [`test_uart_duplex`](../test/test.py#L650) |
| USB, low speed | dedicated | [`test_usb_get_descriptor`](../test/test.py#L3159) |
| WCH RVSWD | dedicated | [`test_rvswd`](../test/test.py#L6535) |
| WS2812 | dedicated | [`test_ws2812`](../test/test.py#L9718) |
| Wiegand | dedicated | [`test_wiegand`](../test/test.py#L3341) |
| XY2-100 | dedicated | [`test_xy2_100`](../test/test.py#L10337) |
| a7105 | shared | [`test_a7105_radio`](../test/test.py#L3478) |
| ad5626 | shared | [`test_ad5626`](../test/test.py#L9510) |
| ad79x0 | shared | [`test_ad7920`](../test/test.py#L9585) |
| ade77xx | shared | [`test_ade7758`](../test/test.py#L4465) |
| adf435x | shared | [`test_adf435x`](../test/test.py#L9063) |
| adns5020 | shared | [`test_adns5020`](../test/test.py#L12587) |
| adxl345 | shared | [`test_adxl345`](../test/test.py#L12268) |
| amulet_ascii | shared | [`test_amulet_display`](../test/test.py#L8287) |
| arm_etmv3 | shared | [`test_arm_etm`](../test/test.py#L8473) |
| arm_itm | shared | [`test_arm_itm`](../test/test.py#L8340), [`test_arm_tpiu`](../test/test.py#L8424) |
| arm_tpiu | shared | [`test_arm_etm`](../test/test.py#L8473), [`test_arm_tpiu`](../test/test.py#L8424) |
| atsha204a | shared | [`test_atsha204a_crypto`](../test/test.py#L7640) |
| avr_isp | shared | [`test_avr_isp`](../test/test.py#L9202) |
| cc1101 | shared | [`test_cc1101`](../test/test.py#L9048) |
| cfp | shared | [`test_cfp_module`](../test/test.py#L3648) |
| ds1307 | shared | [`test_ds1307_clock`](../test/test.py#L7387) |
| ds2408 | shared | [`test_ds2408_switch`](../test/test.py#L2161) |
| ds243x | shared | [`test_ds2432_eeprom`](../test/test.py#L2206) |
| ds28ea00 | shared | [`test_ds28ea00_thermometer`](../test/test.py#L2252) |
| edid | shared | [`test_edid`](../test/test.py#L7538) |
| eeprom24xx | shared | [`test_eeprom_24xx`](../test/test.py#L7346) |
| enc28j60 | shared | [`test_enc28j60`](../test/test.py#L9077) |
| hdcp | shared | [`test_hdcp`](../test/test.py#L7783) |
| jtag_ejtag | shared | [`test_jtag_ejtag`](../test/test.py#L1484) |
| jtag_stm32 | shared | [`test_jtag_stm32`](../test/test.py#L1371) |
| lin | shared | [`test_lin`](../test/test.py#L3845) |
| lm75 | shared | [`test_lm75_thermometer`](../test/test.py#L7408) |
| ltc242x | shared | [`test_ltc2422`](../test/test.py#L9668) |
| ltc26x7 | shared | [`test_ltc2607_dac`](../test/test.py#L7873) |
| max7219 | shared | [`test_max7219`](../test/test.py#L3441) |
| mcp230xx | shared | [`test_mcp23017_expander`](../test/test.py#L7972) |
| midi | shared | [`test_midi`](../test/test.py#L3410) |
| modbus | shared | [`test_modbus_rtu`](../test/test.py#L8071) |
| mrf24j40 | shared | [`test_mrf24j40`](../test/test.py#L9093) |
| mxc6225xu | shared | [`test_mxc6225xu_accelerometer`](../test/test.py#L7490) |
| nrf24l01 | shared | [`test_nrf24l01`](../test/test.py#L9032) |
| nrf905 | shared | [`test_nrf905`](../test/test.py#L9329) |
| nunchuk | shared | [`test_nunchuk`](../test/test.py#L12467) |
| ook_oregon | shared | [`test_oregon_sensor`](../test/test.py#L10045) |
| pan1321 | shared | [`test_pan1321_bluetooth`](../test/test.py#L8168) |
| pca9571 | shared | [`test_pca9571_expander`](../test/test.py#L7706) |
| rfm12 | shared | [`test_rfm12`](../test/test.py#L9122) |
| rgb_led_spi | shared | [`test_ws2801_leds`](../test/test.py#L8046) |
| rtc8564 | shared | [`test_rtc8564_clock`](../test/test.py#L7429) |
| sdcard_spi | shared | [`test_sd_card`](../test/test.py#L9106) |
| sdq | shared | [`test_sdq_bq2022a`](../test/test.py#L11154) |
| spi_tpm | shared | [`test_tpm_tis_spi`](../test/test.py#L12053) |
| spiflash | shared | [`test_spi_flash_commands`](../test/test.py#L8009) |
| ssi32 | shared | [`test_ssi32`](../test/test.py#L12502) |
| st25r39xx_spi | shared | [`test_st25r39xx`](../test/test.py#L12386) |
| st7735 | shared | [`test_st7735`](../test/test.py#L12527) |
| tca6408a | shared | [`test_tca6408a_expander`](../test/test.py#L7458) |
| ufcs | shared | [`test_ufcs`](../test/test.py#L8225) |
| x2444m | shared | [`test_x2444_novram`](../test/test.py#L4569) |
| xfp | shared | [`test_xfp_module`](../test/test.py#L7745) |

## Device protocols on shared engines (55)

Start with host-framed rows in [COVERAGE.md](COVERAGE.md). Fold USB packets and requests into USB, the 1-Wire network into 1-Wire and SBUS into its own transmitter. Count the 93C46 with Microwire as in commit `2d71b2e`. Include SDQ and ST7735 whose decoders read pins. The SPI mode variants serve ADXL345 and ST25R3916 as in `fc82681`. Counting `eeprom93xx` separately in [`test_microwire_eeprom`](../test/test.py#L4341) gives 56 devices and 127 chip protocols.

Commit `ba5ac13` added `a7105`, `arm_etmv3`, `ook_oregon`, `ufcs`. Without those tests the list has 51 devices.

| Decoder ID | Chip tests |
|---|---|
| a7105 | [`test_a7105_radio`](../test/test.py#L3478) |
| ad5626 | [`test_ad5626`](../test/test.py#L9510) |
| ad79x0 | [`test_ad7920`](../test/test.py#L9585) |
| ade77xx | [`test_ade7758`](../test/test.py#L4465) |
| adf435x | [`test_adf435x`](../test/test.py#L9063) |
| adns5020 | [`test_adns5020`](../test/test.py#L12587) |
| adxl345 | [`test_adxl345`](../test/test.py#L12268) |
| amulet_ascii | [`test_amulet_display`](../test/test.py#L8287) |
| arm_etmv3 | [`test_arm_etm`](../test/test.py#L8473) |
| arm_itm | [`test_arm_itm`](../test/test.py#L8340), [`test_arm_tpiu`](../test/test.py#L8424) |
| arm_tpiu | [`test_arm_etm`](../test/test.py#L8473), [`test_arm_tpiu`](../test/test.py#L8424) |
| atsha204a | [`test_atsha204a_crypto`](../test/test.py#L7640) |
| avr_isp | [`test_avr_isp`](../test/test.py#L9202) |
| cc1101 | [`test_cc1101`](../test/test.py#L9048) |
| cfp | [`test_cfp_module`](../test/test.py#L3648) |
| ds1307 | [`test_ds1307_clock`](../test/test.py#L7387) |
| ds2408 | [`test_ds2408_switch`](../test/test.py#L2161) |
| ds243x | [`test_ds2432_eeprom`](../test/test.py#L2206) |
| ds28ea00 | [`test_ds28ea00_thermometer`](../test/test.py#L2252) |
| edid | [`test_edid`](../test/test.py#L7538) |
| eeprom24xx | [`test_eeprom_24xx`](../test/test.py#L7346) |
| enc28j60 | [`test_enc28j60`](../test/test.py#L9077) |
| hdcp | [`test_hdcp`](../test/test.py#L7783) |
| jtag_ejtag | [`test_jtag_ejtag`](../test/test.py#L1484) |
| jtag_stm32 | [`test_jtag_stm32`](../test/test.py#L1371) |
| lin | [`test_lin`](../test/test.py#L3845) |
| lm75 | [`test_lm75_thermometer`](../test/test.py#L7408) |
| ltc242x | [`test_ltc2422`](../test/test.py#L9668) |
| ltc26x7 | [`test_ltc2607_dac`](../test/test.py#L7873) |
| max7219 | [`test_max7219`](../test/test.py#L3441) |
| mcp230xx | [`test_mcp23017_expander`](../test/test.py#L7972) |
| midi | [`test_midi`](../test/test.py#L3410) |
| modbus | [`test_modbus_rtu`](../test/test.py#L8071) |
| mrf24j40 | [`test_mrf24j40`](../test/test.py#L9093) |
| mxc6225xu | [`test_mxc6225xu_accelerometer`](../test/test.py#L7490) |
| nrf24l01 | [`test_nrf24l01`](../test/test.py#L9032) |
| nrf905 | [`test_nrf905`](../test/test.py#L9329) |
| nunchuk | [`test_nunchuk`](../test/test.py#L12467) |
| ook_oregon | [`test_oregon_sensor`](../test/test.py#L10045) |
| pan1321 | [`test_pan1321_bluetooth`](../test/test.py#L8168) |
| pca9571 | [`test_pca9571_expander`](../test/test.py#L7706) |
| rfm12 | [`test_rfm12`](../test/test.py#L9122) |
| rgb_led_spi | [`test_ws2801_leds`](../test/test.py#L8046) |
| rtc8564 | [`test_rtc8564_clock`](../test/test.py#L7429) |
| sdcard_spi | [`test_sd_card`](../test/test.py#L9106) |
| sdq | [`test_sdq_bq2022a`](../test/test.py#L11154) |
| spi_tpm | [`test_tpm_tis_spi`](../test/test.py#L12053) |
| spiflash | [`test_spi_flash_commands`](../test/test.py#L8009) |
| ssi32 | [`test_ssi32`](../test/test.py#L12502) |
| st25r39xx_spi | [`test_st25r39xx`](../test/test.py#L12386) |
| st7735 | [`test_st7735`](../test/test.py#L12527) |
| tca6408a | [`test_tca6408a_expander`](../test/test.py#L7458) |
| ufcs | [`test_ufcs`](../test/test.py#L8225) |
| x2444m | [`test_x2444_novram`](../test/test.py#L4569) |
| xfp | [`test_xfp_module`](../test/test.py#L7745) |

## Protocols using a decoder ID absent from the package (55)

Count each protocol with at least one `extra=True` decoder ID outside the [libsigrokdecode 0.5.3 inventory](sigrok-0.5.3.txt). The inventory matches the 111 IDs listed by `sigrok-cli -L` on version 0.7.2. Match decoder folders to [installer pins](../test/extra_decoders.sh). Count a second judge once and assign dual sources to the sigrok pull request first. DCC and RailCom share a decoder. IRMP reads several formats. The split is 3 DSView, 24 newer sigrok, 17 other, 11 sigrok PR.

Treating `max72xx` as the packaged `max7219` under another name gives 54. Excluding RC-5 as well gives 53. Its [`test_rc5_infrared`](../test/test.py#L3750) uses the packaged `ir_rc5` alongside the separate IRMP test.

| Protocol | Source | Chip tests | Absent IDs and source commits |
|---|---|---|---|
| ADAT | sigrok PR | [`test_adat`](../test/test.py#L6794) | `adat` (pr68 `43e71773`) |
| ARINC 429 | other | [`test_arinc429`](../test/test.py#L11505) | `ARINC429` (a429_ft `9aee7981`), `arinc429` (a429_kai `d19f65c0`) |
| Apple Desktop Bus | other | [`test_adb`](../test/test.py#L5264) | `adb` (adb `25c6bfa2`) |
| BiSS-C | other | [`test_bissc`](../test/test.py#L6156) | `timsens_biss_c` (biss_gb16001 `bdb4ef30`) |
| Compact JTAG | newer sigrok | [`test_cjtag`](../test/test.py#L1643) | `cjtag` (libsigrokdecode `71f45144`) |
| DCC | sigrok PR | [`test_dcc`](../test/test.py#L5080) | `dcc` (pr129 `f3bf32a4`), `dcc_littleyoda` (dcc_littleyoda `7b2b00f1`) |
| DShot | other | [`test_dshot`](../test/test.py#L10274) | `dshot` (dshot `7145f2aa`) |
| Denon and Sharp infrared | newer sigrok | [`test_denon_sharp`](../test/test.py#L5758) | `ir_irmp` (libsigrokdecode `71f45144`) |
| Digital caliper data port | newer sigrok | [`test_caliper`](../test/test.py#L10400) | `caliper` (libsigrokdecode `71f45144`) |
| FDX-B | other | [`test_fdxb`](../test/test.py#L5971) | `fdx-b` (fdxb `536b2f0e`) |
| FrSky PXX1 | DSView | [`test_pxx1`](../test/test.py#L12867) | `pxx1` (dsview `2e9e2c8e`) |
| IEBus mode 2 | sigrok PR | [`test_iebus`](../test/test.py#L5452) | `iebus` (pr106 `07610d28`) |
| ISO 7816-3 smart card | other | [`test_iso7816`](../test/test.py#L11798) | `arthur_iso7816` (iso_arthur `32ab9c32`), `iso7816` (iso_svenso `e364a79b`) |
| Joybus | other | [`test_joybus`](../test/test.py#L5355) | `gamecube` (gcdec `af239a05`), `joybus` (joybus `ab0549af`) |
| KNX TP1 | other | [`test_knx_tp1`](../test/test.py#L4899) | `knx` (knx_selfbus `49240e34`), `knx-tp1` (knx_mwalle `fa752b0f`) |
| Kaseikyo infrared | newer sigrok | [`test_kaseikyo`](../test/test.py#L5694) | `ir_irmp` (libsigrokdecode `71f45144`) |
| KeeLoq | sigrok PR | [`test_keeloq`](../test/test.py#L6676) | `keeloq` (keeloq_rogan `4820daed`), `keyloq` (pr116 `8c5fccf5`) |
| LEGO Power Functions IR | newer sigrok | [`test_lego_pf`](../test/test.py#L5839) | `ir_irmp` (libsigrokdecode `71f45144`) |
| MFM floppy disk | other | [`test_mfm`](../test/test.py#L6062) | `mfm` (mfm `4b4c4e6f`) |
| MIL-STD-1553B | sigrok PR | [`test_mil1553`](../test/test.py#L11349) | `mil-std-1553` (pr28 `535d50a9`) |
| MIPI I3C, SDR | other | [`test_i3c`](../test/test.py#L10591) | `i3c` (i3c `0b43721e`) |
| MVB | other | [`test_mvb`](../test/test.py#L4964) | `mvb` (mvb `5b7119c3`) |
| NXP LFAST with SIPI | newer sigrok | [`test_lfast_sipi`](../test/test.py#L4788) | `lfast` (libsigrokdecode `71f45144`), `sipi` (libsigrokdecode `71f45144`) |
| Onkyo RI | sigrok PR | [`test_onkyo_ri`](../test/test.py#L7201) | `onkyo_ri` (pr65 `d16a1490`) |
| OpenTherm | sigrok PR | [`test_opentherm`](../test/test.py#L5146) | `opentherm` (pr120 `b5545f17`) |
| PJON over PJDL | newer sigrok | [`test_pjon_pjdl`](../test/test.py#L4750) | `pjdl` (libsigrokdecode `71f45144`), `pjon` (libsigrokdecode `71f45144`) |
| RC-5 infrared | newer sigrok | [`test_rc5_irmp`](../test/test.py#L12793) | `ir_irmp` (libsigrokdecode `71f45144`) |
| RC-MM infrared | newer sigrok | [`test_rc_mm`](../test/test.py#L5898) | `ir_irmp` (libsigrokdecode `71f45144`) |
| RailCom | sigrok PR | [`test_railcom`](../test/test.py#L5549) | `dcc` (pr129 `f3bf32a4`), `dcc_littleyoda` (dcc_littleyoda `7b2b00f1`) |
| SAE J1850 VPW | newer sigrok | [`test_j1850_vpw`](../test/test.py#L10820) | `sae_j1850_vpw` (libsigrokdecode `71f45144`) |
| SAE J2716 SENT | other | [`test_sent_sensor`](../test/test.py#L10739) | `sae_j2716_sent` (sent `620dd1fa`) |
| SBUS | newer sigrok | [`test_sbus`](../test/test.py#L10120) | `sbus_futaba` (libsigrokdecode `71f45144`) |
| SLE 4442 memory card | newer sigrok | [`test_sle4442_card`](../test/test.py#L11012) | `sle44xx` (libsigrokdecode `71f45144`) |
| SMPTE linear timecode | sigrok PR | [`test_ltc_timecode`](../test/test.py#L5019) | `ltc` (pr136 `176102a0`) |
| SVI2 | other | [`test_svi2`](../test/test.py#L6378) | `svi2` (svi2 `8a4af177`) |
| Sony SIRC infrared | newer sigrok | [`test_sirc_irmp`](../test/test.py#L12820), [`test_sony_sirc`](../test/test.py#L10888) | `ir_irmp` (libsigrokdecode `71f45144`), `ir_sirc` (libsigrokdecode `71f45144`) |
| SpaceWire | sigrok PR | [`test_spacewire`](../test/test.py#L11614) | `spacewire` (pr82 `04d7ea2c`) |
| TI HDQ | other | [`test_hdq`](../test/test.py#L6270) | `hdq` (hdq `c8ead521`) |
| TM1637 | other | [`test_tm1637`](../test/test.py#L7028) | `tm1637` (tm1637 `47c08532`), `tmc` (tmc `937b1e51`) |
| Telink SWire | other | [`test_swire`](../test/test.py#L6885) | `swire` (swire `0a2a0cc9`) |
| WCH RVSWD | other | [`test_rvswd`](../test/test.py#L6535) | `rvswd` (rvswd `5d2e1d5b`) |
| XY2-100 | newer sigrok | [`test_xy2_100`](../test/test.py#L10337) | `xy2-100` (libsigrokdecode `71f45144`) |
| a7105 | DSView | [`test_a7105_radio`](../test/test.py#L3478) | `a7105` (dsview `2e9e2c8e`) |
| ad5626 | newer sigrok | [`test_ad5626`](../test/test.py#L9510) | `ad5626` (libsigrokdecode `71f45144`) |
| ad79x0 | newer sigrok | [`test_ad7920`](../test/test.py#L9585) | `ad79x0` (libsigrokdecode `71f45144`) |
| adxl345 | newer sigrok | [`test_adxl345`](../test/test.py#L12268) | `adxl345` (libsigrokdecode `71f45144`) |
| ltc242x | newer sigrok | [`test_ltc2422`](../test/test.py#L9668) | `ltc242x` (libsigrokdecode `71f45144`) |
| ltc26x7 | newer sigrok | [`test_ltc2607_dac`](../test/test.py#L7873) | `ltc26x7` (libsigrokdecode `71f45144`) |
| max7219 | newer sigrok | [`test_max7219`](../test/test.py#L3441) | `max72xx` (libsigrokdecode `71f45144`) |
| mcp230xx | newer sigrok | [`test_mcp23017_expander`](../test/test.py#L7972) | `mcp230xx` (libsigrokdecode `71f45144`) |
| nrf905 | newer sigrok | [`test_nrf905`](../test/test.py#L9329) | `nrf905` (libsigrokdecode `71f45144`) |
| sdq | newer sigrok | [`test_sdq_bq2022a`](../test/test.py#L11154) | `sdq` (libsigrokdecode `71f45144`) |
| spi_tpm | sigrok PR | [`test_tpm_tis_spi`](../test/test.py#L12053) | `spi_tpm` (tpm_ghecko `663bd8b9`), `tpm_fifo_tis` (pr88 `032306cc`), `tpm_tis_spi` (pr88 `032306cc`) |
| st25r39xx_spi | newer sigrok | [`test_st25r39xx`](../test/test.py#L12386) | `st25r39xx_spi` (libsigrokdecode `71f45144`) |
| ufcs | DSView | [`test_ufcs`](../test/test.py#L8225) | `ufcs` (dsview `2e9e2c8e`) |

## Extra decoder calls with only packaged IDs (6)

Counting any pinned copy gives 61 protocols in 62 tests. The following protocols use IDs the package also ships. Versions can differ.

| Protocol | Chip tests | IDs in the stack | Source commit |
|---|---|---|---|
| adns5020 | [`test_adns5020`](../test/test.py#L12587) | `adns5020`, `spi` | `71f45144` |
| arm_etmv3 | [`test_arm_etm`](../test/test.py#L8473) | `arm_etmv3`, `arm_tpiu`, `uart` | `71f45144` |
| nunchuk | [`test_nunchuk`](../test/test.py#L12467) | `i2c`, `nunchuk` | `71f45144` |
| ook_oregon | [`test_oregon_sensor`](../test/test.py#L10045) | `ook`, `ook_oregon` | `71f45144` |
| ssi32 | [`test_ssi32`](../test/test.py#L12502) | `spi`, `ssi32` | `71f45144` |
| st7735 | [`test_st7735`](../test/test.py#L12527) | `st7735` | `71f45144` |

## Chip tests using an outside decoder (135)

Follow calls to Trace.decode and [sigrok.ps2_frames](../test/sigrok.py), including helpers and the on-chip capture. Exclude the local CAN checker.

| Chip test | Decoder call in |
|---|---|
| [`test_jtag_stm32`](../test/test.py#L1371) | `jtag_tdo_bit`, `test body` |
| [`test_jtag_ejtag`](../test/test.py#L1484) | `jtag_tdo_bit`, `test body` |
| [`test_cjtag`](../test/test.py#L1643) | `test body` |
| [`test_swd`](../test/test.py#L1702) | `test body` |
| [`test_onewire_read_rom`](../test/test.py#L1907) | `test body` |
| [`test_ds2408_switch`](../test/test.py#L2161) | `onewire_one_bit_low`, `test body` |
| [`test_ds2432_eeprom`](../test/test.py#L2206) | `onewire_one_bit_low`, `test body` |
| [`test_ds28ea00_thermometer`](../test/test.py#L2252) | `onewire_one_bit_low`, `test body` |
| [`test_ps2_keyboard`](../test/test.py#L2581) | `sigrok.ps2_frames` |
| [`test_can`](../test/test.py#L2819) | `test body` |
| [`test_usb_get_descriptor`](../test/test.py#L3159) | `test body` |
| [`test_i2s`](../test/test.py#L3268) | `test body` |
| [`test_dmx512`](../test/test.py#L3300) | `test body` |
| [`test_wiegand`](../test/test.py#L3341) | `test body` |
| [`test_nec_infrared`](../test/test.py#L3372) | `test body` |
| [`test_midi`](../test/test.py#L3410) | `test body` |
| [`test_max7219`](../test/test.py#L3441) | `test body` |
| [`test_a7105_radio`](../test/test.py#L3478) | `test body` |
| [`test_mdio`](../test/test.py#L3557) | `test body` |
| [`test_cfp_module`](../test/test.py#L3648) | `test body` |
| [`test_dali`](../test/test.py#L3704) | `test body` |
| [`test_rc5_infrared`](../test/test.py#L3750) | `test body` |
| [`test_rc6_infrared`](../test/test.py#L3797) | `test body` |
| [`test_lin`](../test/test.py#L3845) | `test body` |
| [`test_dali_receive`](../test/test.py#L4035) | `test body` |
| [`test_dali_query`](../test/test.py#L4151) | `test body` |
| [`test_rc5_receive`](../test/test.py#L4219) | `test body` |
| [`test_microwire_eeprom`](../test/test.py#L4341) | `test body` |
| [`test_ade7758`](../test/test.py#L4465) | `test body` |
| [`test_x2444_novram`](../test/test.py#L4569) | `test body` |
| [`test_hdmi_cec`](../test/test.py#L4696) | `test body` |
| [`test_pjon_pjdl`](../test/test.py#L4750) | `test body` |
| [`test_lfast_sipi`](../test/test.py#L4788) | `test body` |
| [`test_knx_tp1`](../test/test.py#L4899) | `test body` |
| [`test_mvb`](../test/test.py#L4964) | `test body` |
| [`test_ltc_timecode`](../test/test.py#L5019) | `test body` |
| [`test_dcc`](../test/test.py#L5080) | `test body` |
| [`test_opentherm`](../test/test.py#L5146) | `test body` |
| [`test_adb`](../test/test.py#L5264) | `test body` |
| [`test_joybus`](../test/test.py#L5355) | `test body` |
| [`test_iebus`](../test/test.py#L5452) | `test body` |
| [`test_railcom`](../test/test.py#L5549) | `test body` |
| [`test_kaseikyo`](../test/test.py#L5694) | `test body` |
| [`test_denon_sharp`](../test/test.py#L5758) | `test body` |
| [`test_lego_pf`](../test/test.py#L5839) | `test body` |
| [`test_rc_mm`](../test/test.py#L5898) | `test body` |
| [`test_fdxb`](../test/test.py#L5971) | `test body` |
| [`test_mfm`](../test/test.py#L6062) | `test body` |
| [`test_bissc`](../test/test.py#L6156) | `test body` |
| [`test_hdq`](../test/test.py#L6270) | `test body` |
| [`test_svi2`](../test/test.py#L6378) | `test body` |
| [`test_rvswd`](../test/test.py#L6535) | `test body` |
| [`test_keeloq`](../test/test.py#L6676) | `test body` |
| [`test_adat`](../test/test.py#L6794) | `test body` |
| [`test_swire`](../test/test.py#L6885) | `test body` |
| [`test_tm1637`](../test/test.py#L7028) | `test body` |
| [`test_onkyo_ri`](../test/test.py#L7201) | `test body` |
| [`test_eeprom_24xx`](../test/test.py#L7346) | `test body` |
| [`test_ds1307_clock`](../test/test.py#L7387) | `test body` |
| [`test_lm75_thermometer`](../test/test.py#L7408) | `test body` |
| [`test_rtc8564_clock`](../test/test.py#L7429) | `test body` |
| [`test_tca6408a_expander`](../test/test.py#L7458) | `test body` |
| [`test_mxc6225xu_accelerometer`](../test/test.py#L7490) | `test body` |
| [`test_edid`](../test/test.py#L7538) | `test body` |
| [`test_atsha204a_crypto`](../test/test.py#L7640) | `test body` |
| [`test_pca9571_expander`](../test/test.py#L7706) | `test body` |
| [`test_xfp_module`](../test/test.py#L7745) | `test body` |
| [`test_hdcp`](../test/test.py#L7783) | `test body` |
| [`test_ltc2607_dac`](../test/test.py#L7873) | `test body` |
| [`test_mcp23017_expander`](../test/test.py#L7972) | `test body` |
| [`test_spi_flash_commands`](../test/test.py#L8009) | `test body` |
| [`test_ws2801_leds`](../test/test.py#L8046) | `test body` |
| [`test_modbus_rtu`](../test/test.py#L8071) | `test body` |
| [`test_pan1321_bluetooth`](../test/test.py#L8168) | `test body`, `uart_bytes` |
| [`test_ufcs`](../test/test.py#L8225) | `test body`, `uart_bytes` |
| [`test_amulet_display`](../test/test.py#L8287) | `test body`, `uart_bytes` |
| [`test_arm_itm`](../test/test.py#L8340) | `test body`, `uart_bytes` |
| [`test_arm_tpiu`](../test/test.py#L8424) | `test body`, `uart_bytes` |
| [`test_arm_etm`](../test/test.py#L8473) | `test body`, `uart_bytes` |
| [`test_nes_gamepad`](../test/test.py#L8540) | `test body` |
| [`test_pwm`](../test/test.py#L8586) | `test body` |
| [`test_nrf24l01`](../test/test.py#L9032) | `spi_judged` |
| [`test_cc1101`](../test/test.py#L9048) | `spi_judged` |
| [`test_adf435x`](../test/test.py#L9063) | `spi_judged` |
| [`test_enc28j60`](../test/test.py#L9077) | `spi_judged` |
| [`test_mrf24j40`](../test/test.py#L9093) | `spi_judged` |
| [`test_sd_card`](../test/test.py#L9106) | `spi_judged` |
| [`test_rfm12`](../test/test.py#L9122) | `spi_judged` |
| [`test_avr_isp`](../test/test.py#L9202) | `test body` |
| [`test_nrf905`](../test/test.py#L9329) | `test body` |
| [`test_ad5626`](../test/test.py#L9510) | `test body` |
| [`test_ad7920`](../test/test.py#L9585) | `test body` |
| [`test_ltc2422`](../test/test.py#L9668) | `test body` |
| [`test_ws2812`](../test/test.py#L9718) | `test body` |
| [`test_stepper_motor`](../test/test.py#L9758) | `test body` |
| [`test_dht22_sensor`](../test/test.py#L9873) | `test body` |
| [`test_qi_packets`](../test/test.py#L9923) | `test body` |
| [`test_em4100_tag`](../test/test.py#L9964) | `test body` |
| [`test_morse`](../test/test.py#L10012) | `test body` |
| [`test_oregon_sensor`](../test/test.py#L10045) | `test body` |
| [`test_sbus`](../test/test.py#L10120) | `test body` |
| [`test_tdm_audio`](../test/test.py#L10171) | `test body` |
| [`test_tlc5620_dac`](../test/test.py#L10209) | `test body` |
| [`test_dshot`](../test/test.py#L10274) | `test body` |
| [`test_xy2_100`](../test/test.py#L10337) | `test body` |
| [`test_caliper`](../test/test.py#L10400) | `test body` |
| [`test_i3c`](../test/test.py#L10591) | `test body` |
| [`test_sent_sensor`](../test/test.py#L10739) | `test body` |
| [`test_j1850_vpw`](../test/test.py#L10820) | `test body` |
| [`test_sony_sirc`](../test/test.py#L10888) | `test body` |
| [`test_sle4442_card`](../test/test.py#L11012) | `test body` |
| [`test_sdq_bq2022a`](../test/test.py#L11154) | `test body` |
| [`test_mil1553`](../test/test.py#L11349) | `test body` |
| [`test_arinc429`](../test/test.py#L11505) | `test body` |
| [`test_spacewire`](../test/test.py#L11614) | `test body` |
| [`test_iso7816`](../test/test.py#L11798) | `test body` |
| [`test_tpm_tis_spi`](../test/test.py#L12053) | `test body` |
| [`test_adxl345`](../test/test.py#L12268) | `test body` |
| [`test_st25r39xx`](../test/test.py#L12386) | `test body` |
| [`test_nunchuk`](../test/test.py#L12467) | `test body` |
| [`test_ssi32`](../test/test.py#L12502) | `test body` |
| [`test_st7735`](../test/test.py#L12527) | `test body` |
| [`test_adns5020`](../test/test.py#L12587) | `test body` |
| [`test_rc6_on_chip`](../test/test.py#L12620) | `test body` |
| [`test_qi_on_chip`](../test/test.py#L12668) | `test body` |
| [`test_em4100_on_chip`](../test/test.py#L12707) | `test body` |
| [`test_morse_on_chip`](../test/test.py#L12750) | `test body` |
| [`test_rc5_irmp`](../test/test.py#L12793) | `test body` |
| [`test_sirc_irmp`](../test/test.py#L12820) | `test body` |
| [`test_pxx1`](../test/test.py#L12867) | `test body` |
| [`test_inject_uart`](../test/test.py#L13088) | `uart_bytes` |
| [`test_glitch_can`](../test/test.py#L13139) | `test body` |
| [`test_glitch_sbus`](../test/test.py#L13209) | `test body` |
| [`test_onchip_capture`](../test/test.py#L13388) | `test body` |
| [`test_four_protocols_four_threads`](../test/test.py#L13567) | `test body`, `uart_bytes` |

## Chip tests (168)

Count functions decorated with `@cocotb.test` once, regardless of roles or decoders.

| Chip test | Outside decoder |
|---|---|
| [`test_registers`](../test/test.py#L121) | no |
| [`test_echo`](../test/test.py#L130) | no |
| [`test_uart_tx`](../test/test.py#L144) | no |
| [`test_i2c`](../test/test.py#L293) | no |
| [`test_spi`](../test/test.py#L436) | no |
| [`test_spi_fast`](../test/test.py#L443) | no |
| [`test_spi_msb_first`](../test/test.py#L453) | no |
| [`test_two_protocols`](../test/test.py#L486) | no |
| [`test_i2c_register_read`](../test/test.py#L557) | no |
| [`test_bridge`](../test/test.py#L591) | no |
| [`test_uart_duplex`](../test/test.py#L650) | no |
| [`test_thirdparty_spi_flash`](../test/test.py#L708) | no |
| [`test_thirdparty_i2c_eeprom`](../test/test.py#L738) | no |
| [`test_thirdparty_uart`](../test/test.py#L782) | no |
| [`test_separate_programs`](../test/test.py#L834) | no |
| [`test_thirdparty_i2c_controller`](../test/test.py#L907) | no |
| [`test_thirdparty_spi_controller`](../test/test.py#L999) | no |
| [`test_host_driver_uart_and_spi`](../test/test.py#L1116) | no |
| [`test_host_driver_devices`](../test/test.py#L1153) | no |
| [`test_thirdparty_jtag`](../test/test.py#L1206) | no |
| [`test_jtag_stm32`](../test/test.py#L1371) | yes |
| [`test_jtag_ejtag`](../test/test.py#L1484) | yes |
| [`test_cjtag`](../test/test.py#L1643) | yes |
| [`test_swd`](../test/test.py#L1702) | yes |
| [`test_onewire_read_rom`](../test/test.py#L1907) | yes |
| [`test_onewire_search`](../test/test.py#L1958) | no |
| [`test_ds2408_switch`](../test/test.py#L2161) | yes |
| [`test_ds2432_eeprom`](../test/test.py#L2206) | yes |
| [`test_ds28ea00_thermometer`](../test/test.py#L2252) | yes |
| [`test_ps2_keyboard`](../test/test.py#L2581) | yes |
| [`test_can`](../test/test.py#L2819) | yes |
| [`test_driver_planted_bugs`](../test/test.py#L2999) | no |
| [`test_usb_device_acks_setup`](../test/test.py#L3129) | no |
| [`test_usb_get_descriptor`](../test/test.py#L3159) | yes |
| [`test_usb_driver_planted_bugs`](../test/test.py#L3211) | no |
| [`test_i2s`](../test/test.py#L3268) | yes |
| [`test_dmx512`](../test/test.py#L3300) | yes |
| [`test_wiegand`](../test/test.py#L3341) | yes |
| [`test_nec_infrared`](../test/test.py#L3372) | yes |
| [`test_midi`](../test/test.py#L3410) | yes |
| [`test_max7219`](../test/test.py#L3441) | yes |
| [`test_a7105_radio`](../test/test.py#L3478) | yes |
| [`test_mdio`](../test/test.py#L3557) | yes |
| [`test_cfp_module`](../test/test.py#L3648) | yes |
| [`test_dali`](../test/test.py#L3704) | yes |
| [`test_rc5_infrared`](../test/test.py#L3750) | yes |
| [`test_rc6_infrared`](../test/test.py#L3797) | yes |
| [`test_lin`](../test/test.py#L3845) | yes |
| [`test_wiegand_receive`](../test/test.py#L3900) | no |
| [`test_nec_receive`](../test/test.py#L3970) | no |
| [`test_dali_receive`](../test/test.py#L4035) | yes |
| [`test_dali_query`](../test/test.py#L4151) | yes |
| [`test_rc5_receive`](../test/test.py#L4219) | yes |
| [`test_microwire_eeprom`](../test/test.py#L4341) | yes |
| [`test_ade7758`](../test/test.py#L4465) | yes |
| [`test_x2444_novram`](../test/test.py#L4569) | yes |
| [`test_hdmi_cec`](../test/test.py#L4696) | yes |
| [`test_pjon_pjdl`](../test/test.py#L4750) | yes |
| [`test_lfast_sipi`](../test/test.py#L4788) | yes |
| [`test_knx_tp1`](../test/test.py#L4899) | yes |
| [`test_mvb`](../test/test.py#L4964) | yes |
| [`test_ltc_timecode`](../test/test.py#L5019) | yes |
| [`test_dcc`](../test/test.py#L5080) | yes |
| [`test_opentherm`](../test/test.py#L5146) | yes |
| [`test_adb`](../test/test.py#L5264) | yes |
| [`test_joybus`](../test/test.py#L5355) | yes |
| [`test_iebus`](../test/test.py#L5452) | yes |
| [`test_railcom`](../test/test.py#L5549) | yes |
| [`test_kaseikyo`](../test/test.py#L5694) | yes |
| [`test_denon_sharp`](../test/test.py#L5758) | yes |
| [`test_lego_pf`](../test/test.py#L5839) | yes |
| [`test_rc_mm`](../test/test.py#L5898) | yes |
| [`test_fdxb`](../test/test.py#L5971) | yes |
| [`test_mfm`](../test/test.py#L6062) | yes |
| [`test_bissc`](../test/test.py#L6156) | yes |
| [`test_hdq`](../test/test.py#L6270) | yes |
| [`test_svi2`](../test/test.py#L6378) | yes |
| [`test_rvswd`](../test/test.py#L6535) | yes |
| [`test_keeloq`](../test/test.py#L6676) | yes |
| [`test_adat`](../test/test.py#L6794) | yes |
| [`test_swire`](../test/test.py#L6885) | yes |
| [`test_tm1637`](../test/test.py#L7028) | yes |
| [`test_onkyo_ri`](../test/test.py#L7201) | yes |
| [`test_eeprom_24xx`](../test/test.py#L7346) | yes |
| [`test_ds1307_clock`](../test/test.py#L7387) | yes |
| [`test_lm75_thermometer`](../test/test.py#L7408) | yes |
| [`test_rtc8564_clock`](../test/test.py#L7429) | yes |
| [`test_tca6408a_expander`](../test/test.py#L7458) | yes |
| [`test_mxc6225xu_accelerometer`](../test/test.py#L7490) | yes |
| [`test_edid`](../test/test.py#L7538) | yes |
| [`test_atsha204a_crypto`](../test/test.py#L7640) | yes |
| [`test_pca9571_expander`](../test/test.py#L7706) | yes |
| [`test_xfp_module`](../test/test.py#L7745) | yes |
| [`test_hdcp`](../test/test.py#L7783) | yes |
| [`test_ltc2607_dac`](../test/test.py#L7873) | yes |
| [`test_mcp23017_expander`](../test/test.py#L7972) | yes |
| [`test_spi_flash_commands`](../test/test.py#L8009) | yes |
| [`test_ws2801_leds`](../test/test.py#L8046) | yes |
| [`test_modbus_rtu`](../test/test.py#L8071) | yes |
| [`test_pan1321_bluetooth`](../test/test.py#L8168) | yes |
| [`test_ufcs`](../test/test.py#L8225) | yes |
| [`test_amulet_display`](../test/test.py#L8287) | yes |
| [`test_arm_itm`](../test/test.py#L8340) | yes |
| [`test_arm_tpiu`](../test/test.py#L8424) | yes |
| [`test_arm_etm`](../test/test.py#L8473) | yes |
| [`test_nes_gamepad`](../test/test.py#L8540) | yes |
| [`test_pwm`](../test/test.py#L8586) | yes |
| [`test_ethernet`](../test/test.py#L8664) | no |
| [`test_ethernet_keep_link`](../test/test.py#L8738) | no |
| [`test_ethernet_receive`](../test/test.py#L8892) | no |
| [`test_nrf24l01`](../test/test.py#L9032) | yes |
| [`test_cc1101`](../test/test.py#L9048) | yes |
| [`test_adf435x`](../test/test.py#L9063) | yes |
| [`test_enc28j60`](../test/test.py#L9077) | yes |
| [`test_mrf24j40`](../test/test.py#L9093) | yes |
| [`test_sd_card`](../test/test.py#L9106) | yes |
| [`test_rfm12`](../test/test.py#L9122) | yes |
| [`test_avr_isp`](../test/test.py#L9202) | yes |
| [`test_nrf905`](../test/test.py#L9329) | yes |
| [`test_ad5626`](../test/test.py#L9510) | yes |
| [`test_ad7920`](../test/test.py#L9585) | yes |
| [`test_ltc2422`](../test/test.py#L9668) | yes |
| [`test_ws2812`](../test/test.py#L9718) | yes |
| [`test_stepper_motor`](../test/test.py#L9758) | yes |
| [`test_dht22_sensor`](../test/test.py#L9873) | yes |
| [`test_qi_packets`](../test/test.py#L9923) | yes |
| [`test_em4100_tag`](../test/test.py#L9964) | yes |
| [`test_morse`](../test/test.py#L10012) | yes |
| [`test_oregon_sensor`](../test/test.py#L10045) | yes |
| [`test_sbus`](../test/test.py#L10120) | yes |
| [`test_tdm_audio`](../test/test.py#L10171) | yes |
| [`test_tlc5620_dac`](../test/test.py#L10209) | yes |
| [`test_dshot`](../test/test.py#L10274) | yes |
| [`test_xy2_100`](../test/test.py#L10337) | yes |
| [`test_caliper`](../test/test.py#L10400) | yes |
| [`test_i3c`](../test/test.py#L10591) | yes |
| [`test_sent_sensor`](../test/test.py#L10739) | yes |
| [`test_j1850_vpw`](../test/test.py#L10820) | yes |
| [`test_sony_sirc`](../test/test.py#L10888) | yes |
| [`test_sle4442_card`](../test/test.py#L11012) | yes |
| [`test_sdq_bq2022a`](../test/test.py#L11154) | yes |
| [`test_mil1553`](../test/test.py#L11349) | yes |
| [`test_arinc429`](../test/test.py#L11505) | yes |
| [`test_spacewire`](../test/test.py#L11614) | yes |
| [`test_iso7816`](../test/test.py#L11798) | yes |
| [`test_tpm_tis_spi`](../test/test.py#L12053) | yes |
| [`test_adxl345`](../test/test.py#L12268) | yes |
| [`test_st25r39xx`](../test/test.py#L12386) | yes |
| [`test_nunchuk`](../test/test.py#L12467) | yes |
| [`test_ssi32`](../test/test.py#L12502) | yes |
| [`test_st7735`](../test/test.py#L12527) | yes |
| [`test_adns5020`](../test/test.py#L12587) | yes |
| [`test_rc6_on_chip`](../test/test.py#L12620) | yes |
| [`test_qi_on_chip`](../test/test.py#L12668) | yes |
| [`test_em4100_on_chip`](../test/test.py#L12707) | yes |
| [`test_morse_on_chip`](../test/test.py#L12750) | yes |
| [`test_rc5_irmp`](../test/test.py#L12793) | yes |
| [`test_sirc_irmp`](../test/test.py#L12820) | yes |
| [`test_pxx1`](../test/test.py#L12867) | yes |
| [`test_output_injector`](../test/test.py#L12953) | no |
| [`test_inject_uart`](../test/test.py#L13088) | yes |
| [`test_glitch_can`](../test/test.py#L13139) | yes |
| [`test_glitch_sbus`](../test/test.py#L13209) | yes |
| [`test_selftest`](../test/test.py#L13279) | no |
| [`test_inject_spi_clock`](../test/test.py#L13357) | no |
| [`test_onchip_capture`](../test/test.py#L13388) | yes |
| [`test_four_protocols_four_threads`](../test/test.py#L13567) | yes |
| [`test_four_threads_timing_isolation`](../test/test.py#L13624) | no |
