# Fixture conversions

The [addendum](../../REJUDGE40-SELFTEST.md) sets the rule. File names give
the hand-in and the order of application. Apply `common` first, then the
named tier, in a temporary hidden directory. The original fault names are
identifiers, so a number in a name may describe the old clock. Checks of
the original sheet still read the original text. The converted examples
check what the schedule means at 40 MHz. No patch targets accept.py.

At 25 ns a 20 ns displacement cannot be both nonzero and legal. The
following good fixtures therefore coincide with an unshifted waveform.
They cannot demonstrate acceptance of nonzero jitter.

- FlexRay and LFAST `jitter1`
- CAN FD `jitter1`, `early1` and `late1`
- SpaceWire's alternating late change
- XY2-100's jittered rises, including its end-to-end stand-in

For LPC, AVR PDI, C2, FSI, JTAG, caliper and cJTAG, the 40 ns valid
extremes move from two cycles to one. The corresponding 60 ns violations
move from three to two. This includes the cJTAG escape, the PDI origin
and both polarities of each applicable test. In other fixtures a single
cycle on either side of an exact limit stays a single cycle on that side.
The same-cycle tests still use simultaneous changes. The simulator's
cycle-only guards, latency examples and run budgets stay in cycles.

## Other grid and boundary choices

| Hand-in | Conversion and coverage |
|---|---|
| AC '97 | `low40` and `low41` use 32 and 33 ticks. Setup and hold still require one tick. The codec supplies the rounded bit edges. |
| AUD | Tier 2 ends the pair at 160 ticks. The previous and late words are at 159 and 161. |
| LPC, AVR PDI, C2, JTAG | Tier 2 moves the example and grid together. A one-tick slow period remains one tick slow. The C2 and JTAG device offsets stay three ticks. PDI device delay becomes four ticks in both tiers. |
| Maple Bus | Accumulate 6.4 ticks per reference phase and round each change. The shortest cross-line and same-line waits are 6 and 10. The broken waits are 5 and 9. The 2 us boundary is 80, with 79 and 81 outside. |
| C2 | The 80 ns minimum rounds up to four ticks. `low3` uses two ticks. `low40jit` still tests the longest low, 32 ticks, with one tick of jitter. Its shortest high is 16 ticks in Tier 1 and 6 in Tier 2, so it no longer reaches the five-tick high limit. Tier 2's `reset1800` cannot rise at 1800 before the first strobe at 1600. Use 1579, the last rise leaving five high ticks and 16 low. The negative 1801 also overlaps that strobe. |
| MIPI DSI | The 50 ns minimum fits two ticks. `fast` uses two, `short2` and `gap2` use one. Round each uneven state independently. The upper startup bound remains cycle-only. |
| Quad SPI | Round cumulative 40 ns half periods and 60/80 ns skew phases. The fastest pair needs two ticks, giving 20 MHz. The slowest legal period is 16, the violation 17. CS high for 50 ns takes two ticks, the violation one. |
| ST7789 | `good` uses 1 high and 2 low for a 75 ns period. For `bad_period_high` and `bad_period_low`, both phases must be one tick to stay below 66 ns. This gives 50 ns instead of 60 ns. The two faults cannot isolate just one short phase. CS high for one tick still violates 40 ns. |
| DShot | Round the 1000-tick starts and pauses to 833. Tier 1 allows one tick of jitter. Tier 2 uses rational 200/3-tick bit positions and rounds the edges, with the jitter extremes rounded inward at 5/3 ticks. Round the next frame's start to keep each short or long pause on its intended side of the fractional frame end. The slow and fast faults use 67.5 and 160/3 ticks. The wide and narrow pulses use 53 and 22. |
| XY2-100 | The setup and hold limits become four ticks. Use three for both violations. The duty cycle remains bit-relative. |
| Caliper | Keep the 20 ms packet separation independent of the bit rate. Early and late data boundaries use 20 and 80 ticks, with violations at 19 and 79. |
| DMX512 | Round the 80 ns jitter inward to three and the minimum marks up to four. The invalid marks of 60 ns round to two. Tier 2's incorrect bit periods are 160.8 and 156.8 ticks, rounded at the edges. |
| USB PD | The fixed-grid fault tracks 240 kbit/s. The 2 us threshold becomes 80 ticks. The 195 us deadline is 7800 ticks, with the inside margin rounded from 6.4 to 6. The judge supplies the stimulus and its jitter. |
| S/PDIF | The scaled rate leaves the unit interval unchanged. The deadline and late word use 480 and 481 ticks. |
| TDM audio | The receiver measures its period from the stimulus. Tier 2's fixed example uses 20 ticks per bit and the fastest deadline rounds down to 208. The 400-cycle tail is fixed. |
| MIPI RFFE | The registered rate leaves the fixture grid unchanged. All remaining offsets are cycle counts. |

The VCD writers belong to the frozen judge ports. No separate fixture VCD
writer needs conversion.
