# Coverage: every protocol in two outside decoder catalogues

The census draws protocols at random. This page asks the question the other
way round: take every protocol in two decoder catalogues this project did not
write, and say what happened to each one on the frozen v2.3 chip.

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
fit, **66 run**, each judged by the catalogue's own decoder. The other two:

- **FrSky PXX1 failed** in round 2: the blind hand-in gets the header,
  channel packing, bit stuffing, line code and frame period right, and its
  CRC wrong. FrSky's CRC is computed a byte at a time from a table and is not
  what a bit-serial CRC register computes; the chip has no exclusive-or
  instruction, and the route the review found (the CRC register as a 16-bit
  exclusive-or accumulator) was not taken ([`RESULTS2.md`](RESULTS2.md)).
- **IRMP infrared has no decoder that runs:** sigrok's `ir_irmp` calls a
  native library sigrok-cli 0.7.2 does not have, so nothing can judge it.

Of the 66, four (RC-6, Qi, EM4100 and Morse) run the chip as a plain sender
with the framing done by the host driver; the other 62 have the protocol in
firmware. The chip-level tests run on the RTL and on the post-layout gate
netlist. The 26 census programs and 3 pilot programs among the 66 passed
their hidden tests on the reference model, and all of them run on the
Hardcaml RTL in CI, matching the reference model cycle for cycle
([`run_on_chip.py`](run_on_chip.py)).

## Every protocol

The output of `python3 flex/coverage.py --fetch`, its summary line first.

72 protocols decoded from pins in the two catalogues; 4 need more than 8 pins; of the 68 that fit, 66 run (4 of them framed by the host driver), 1 failed, 1 has no decoder that runs.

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
| `cjtag` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `dali` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `dcf77` | DSView and sigrok | runs | round 1, `flex/census/dcf77/` |
| `dmx512` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `dsi` | DSView and sigrok | runs | round 1, `flex/census/dsi/` |
| `em4100` | DSView and sigrok | runs | chip-level test in `test/test.py`; framing in the host driver |
| `em4305` | DSView and sigrok | runs | round 1, `flex/census/em4305/` |
| `eth_an` | DSView | runs | round 2, `flex/census2/eth_an/` |
| `flexray` | DSView and sigrok | runs | round 1, `flex/census/flexray/` |
| `fsi` | DSView | runs | round 2, `flex/census2/fsi/` |
| `gpib` | DSView and sigrok | needs more pins | 16 parallel lines; the chip has 8 |
| `i2c` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `i2s` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `iec` | DSView and sigrok | runs | round 1, `flex/census/iec/` |
| `ieee488` | DSView and sigrok | needs more pins | 16 parallel lines; the chip has 8 |
| `ir_irmp` | DSView and sigrok | no judge | round 2, `flex/census2/ir_irmp/` |
| `ir_nec` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `ir_rc5` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `ir_rc6` | DSView and sigrok | runs | chip-level test in `test/test.py`; framing in the host driver |
| `ir_sirc` | DSView and sigrok | runs | chip-level test in `test/test.py` |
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
| `morse` | DSView and sigrok | runs | chip-level test in `test/test.py`; framing in the host driver |
| `onewire_link` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `ook` | DSView and sigrok | runs | round 1, `flex/census/ook/` |
| `pjdl` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `ps2` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `pwm` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `pxx1` | DSView | failed | round 2, `flex/census2/pxx1/` |
| `qi` | DSView and sigrok | runs | chip-level test in `test/test.py`; framing in the host driver |
| `qspi` | DSView | runs | round 2, `flex/census2/qspi/` |
| `rc_encode` | DSView and sigrok | runs | round 1, `flex/census/rc_encode/` |
| `rgb_led_ws281x` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `sae_j1850_vpw` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `sda2506` | DSView and sigrok | runs | round 1, `flex/census/sda2506/` |
| `sdcard_sd` | DSView and sigrok | runs | round 1, `flex/census/sdcard_sd/` |
| `sdq` | DSView and sigrok | runs | chip-level test in `test/test.py` |
| `seven_segment` | DSView and sigrok | runs | round 1, `flex/census/seven_segment/` |
| `sle44xx` | DSView and sigrok | runs | chip-level test in `test/test.py` |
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
