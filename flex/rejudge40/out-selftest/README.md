# Self-test replay at 40 MHz

Each cell gives the original self-test result followed by the result with the [fixture ports](../selftest-ports/README.md). Links open the new logs. A blank cell means the registered plan has no Tier 2. The hand-in verdicts are separate. All 38 match [the original replay](../out/results.json), including every seed.

| Hand-in | Tier 1 | Tier 2 |
|---|---|---|
| ac97 | [fail to pass](ac97/tier1.selftest.log) | [fail to pass](ac97/tier2.selftest.log) |
| aud | [pass to pass](aud/tier1.selftest.log) | [fail to pass](aud/tier2.selftest.log) |
| lpc | [fail to pass](lpc/tier1.selftest.log) | [fail to pass](lpc/tier2.selftest.log) |
| avr_pdi | [fail to pass](avr_pdi/tier1.selftest.log) | [fail to pass](avr_pdi/tier2.selftest.log) |
| maple_bus | [fail to pass](maple_bus/tier1.selftest.log) | [fail to pass](maple_bus/tier2.selftest.log) |
| flexray | [fail to pass](flexray/tier1.selftest.log) |  |
| can_fd | [fail to pass](can_fd/tier1.selftest.log) |  |
| c2 | [fail to pass](c2/tier1.selftest.log) | [fail to pass](c2/tier2.selftest.log) |
| fsi | [fail to pass](fsi/tier1.selftest.log) |  |
| mipi_dsi | [fail to pass](mipi_dsi/tier1.selftest.log) | [fail to pass](mipi_dsi/tier2.selftest.log) |
| mipi_rffe | [pass to pass](mipi_rffe/tier1.selftest.log) |  |
| qspi | [fail to pass](qspi/tier1.selftest.log) | [fail to pass](qspi/tier2.selftest.log) |
| st7789 | [fail to pass](st7789/tier1.selftest.log) | [fail to pass](st7789/tier2.selftest.log) |
| jtag | [fail to pass](jtag/tier1.selftest.log) | [fail to pass](jtag/tier2.selftest.log) |
| dshot | [fail to fail](dshot/tier1.selftest.log) | [fail to fail](dshot/tier2.selftest.log) |
| spacewire | [fail to pass](spacewire/tier1.selftest.log) |  |
| xy2_100 | [fail to pass](xy2_100/tier1.selftest.log) |  |
| caliper | [fail to pass](caliper/tier1.selftest.log) | [fail to pass](caliper/tier2.selftest.log) |
| lfast | [fail to pass](lfast/tier1.selftest.log) |  |
| dmx512 | [fail to fail](dmx512/tier1.selftest.log) | [fail to pass](dmx512/tier2.selftest.log) |
| cjtag | [fail to pass](cjtag/tier1.selftest.log) |  |
| usb_pd | [fail to fail](usb_pd/tier1.selftest.log) |  |
| spdif | [fail to pass](spdif/tier1.selftest.log) |  |
| tdm_audio | [pass to pass](tdm_audio/tier1.selftest.log) | [fail to pass](tdm_audio/tier2.selftest.log) |

[Comparison by seed](comparison.json) · [Input hashes](inputs.json) · [Versions](versions.json)

The logs replace local paths with `$WORK`, `$REPO` and `$TMPDIR`. Random directory suffixes and trailing whitespace are omitted. Each log path in the comparison is relative to the hand-in folder.
