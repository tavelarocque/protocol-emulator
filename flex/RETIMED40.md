# Project firmware at 40 MHz

These programs were rewritten by the project after the census, not blind. They are not part of the census counts.

**All 13 passed.** Twelve reached the task's wire rate. Quad SPI met
the task's timing windows, including the 3 to 4 ms page gap. No task
remains unreached. The round simulators and the current model agreed
on all 372 case runs, including fixed cases repeated across seeds.

These are reference-model results. We read the hand-ins and hidden
tests and adapted the existing programs. Some changes are small.
Quad SPI needed one new constant. USB PD keeps the existing second
thread. The host words are unchanged throughout. The tests service
the FIFOs as soon as possible. Real host throughput and electrical
timing on silicon remain untested.

## Full-rate results

Each protocol links to its source, arguments and timing notes. Each
result links to the round simulator's verdicts. The hidden tests check
timing and content and run the named sigrok decoders. The receivers'
decoders check the stimulus. The judge checks the words returned.

At 40 MHz a clock is 25 ns. All programs run at one instruction per
clock per active thread, plus delay fields and stalls. Side-set drives
pins on the same instruction. The issue counts below describe the named
paths, excluding idle and delay clocks. Image sizes include page padding.

| Protocol | Task rate | Clocks per bit or symbol | Instructions per bit or symbol | Words | Full rate | Round and decoder |
|---|---|---|---|---:|---|---|
| [AC '97](retimed40/ac97/) | 12.288 MHz | 3 or 4, mean 3.255 | 2 or 3 including WAIT | 64 | [Pass](retimed40/out/ac97/full.json) | 1, ac97 |
| [FlexRay](retimed40/flexray/) | 10 Mbit/s | 4 | 2 for data, up to 4 for CRC or handoff | 94 | [Pass](retimed40/out/flexray/full.json) | 1, flexray |
| [CAN FD](retimed40/can_fd/) | 500 kbit/s and 2 Mbit/s | 80 and 20 | Up to 20 on the fast refill path, plus 60 wait clocks at nominal rate | 254 | [Pass](retimed40/out/can_fd/full.json) | 2A, can-fd |
| [IBM FSI](retimed40/fsi/) | 2.5 MHz | 16 | 7 or 8 for ordinary TX, up to 16 at field boundaries | 167 | [Pass](retimed40/out/fsi/full.json) | 2A, fsi |
| [MIPI RFFE](retimed40/mipi_rffe/) | 2.5 MHz | 16 | 4 for TX or RX, at most 16 for parity and dispatch | 186 | [Pass](retimed40/out/mipi_rffe/full.json) | 2A, mipi_rffe |
| [Quad SPI](retimed40/qspi/) | Variable, 400 ns maximum SCK spacing | 2 to 16 per serial bit or quad nibble allowed | 2 in the shift loop, extra work between bytes | 35 | [Pass](retimed40/out/qspi/full.json) | 2A, qspi and smart_qspi |
| [DShot600](retimed40/dshot/) | 600 kbit/s | 66⅔ | 5 or 6, padded to 67, 66, 67 | 56 | [Pass](retimed40/out/dshot/full.json) | 2B, dshot |
| [SpaceWire](retimed40/spacewire/) | 10 Mbit/s | 4 | 3 or 4 per data bit | 124 | [Pass](retimed40/out/spacewire/full.json) | 2B, spacewire |
| [XY2-100](retimed40/xy2_100/) | 2 MHz | 20 | 10 per X/Y position pair in the loop | 54 | [Pass](retimed40/out/xy2_100/full.json) | 2B, xy2-100 |
| [LFAST](retimed40/lfast/) | 5 Mbit/s | 8 | 2 per data bit, 3 for CRC, 5 at header boundary | 63 | [Pass](retimed40/out/lfast/full.json) | 2B, lfast and sipi |
| [Compact JTAG](retimed40/cjtag/) | 1 MHz TCKC | 40 per slot, 120 per OScan1 packet | 8 to 10 per repeating shift slot | 217 | [Pass](retimed40/out/cjtag/full.json) | 3A, cjtag |
| [USB PD RX](retimed40/usb_pd/) | 270 to 330 kbit/s | 148.15 to 121.21 before drift | 32 on thread 0, sample at +98 and rearm at +103 | 26 + 216 | [Pass](retimed40/out/usb_pd/full.json) | 3B, usb_power_delivery |
| [S/PDIF RX](retimed40/spdif/) | 48 kframes/s | 13.021 per bit | 6 or 7 for data, sample at +9 and rearm at +11 | 177 | [Pass](retimed40/out/spdif/full.json) | 3B, spdif |

The [ISA](../docs/isa.md) gives each of the four current threads 256
words. The earlier kits have two threads. Both have eight pins and
four-entry 16-bit FIFOs. Only USB PD uses a second thread, with a separate
216-word image and RX1. All other programs use thread 0. CAN FD and USB
PD use all eight pins, including internal state on spare outputs. No
program needs a larger FIFO or extra pins. CAN FD leaves two words free.

## What changed

The [frozen results](REJUDGE40-RESULTS.md) identify ten scaled-only
hand-ins. AC '97 lost setup and hold on a three-clock period. Splitting
the tag and padding work keeps every path within three instructions.
FlexRay and SpaceWire each needed five clocks where four fit. The new
programs move work into the preceding bit. CAN FD shortens a 25-clock
data path to 20. FSI and RFFE reduce 20-clock periods to 16. XY2-100
goes from 25 to 20, LFAST from 10 to 8 and Compact JTAG from 50 to 40.
S/PDIF previously needed 14 clocks to rearm. The new +11 wait also
covers the shortest data slot under the judge's jitter.

Three hand-ins failed the old re-judge.

* Quad SPI waited 172,044 clocks between pages, beyond the 160,000
  maximum. Loading 17 in place of 21 gives 139,276 clocks, or 3.4819 ms.
* DShot's decoder rejected the scaled 500 kbit/s setting. The old
  80-clock bit at full rate fell at +30 or +60. The new divider of 1
  and a three-bit schedule put the falls at +25 or +50.
* USB PD's decoder misread 28 of 75 scaled stimuli below the standard
  rate range. At the task rate the old +127 wait could miss a 121-clock
  bit. The new receiver waits again at +103, before even a short bit
  with drift and jitter.

## Judge and controls

The [frozen rules](REJUDGE40.md) call the slowed wire Tier 1. Tier 2
uses the task rate and restricts changes to configuration. This separate
experiment uses the task-rate judge with new firmware. It makes no new
Tier 2 claim for a census hand-in.

Before changing firmware we reproduced the recorded Tier 1 verdicts
on [FlexRay](retimed40/out/flexray/control.log) (pass),
[Quad SPI](retimed40/out/qspi/control.log) (fail, 172,044 clocks) and
[Compact JTAG](retimed40/out/cjtag/control.json) (five passes). The
original unported self-tests also reproduced their recorded fixture
failures. The replay below checks acceptance and uses broken programs
as controls. It omits those old self-test fixtures.

[replay.py](retimed40/replay.py) checks the pinned simulator and plan
hashes. It stages the hand-in and hidden judge under `$WORK/tmp`, checks
the judge against the repository and calls the frozen
[rejudge40.py](rejudge40/rejudge40.py) on the copy. Rounds 1 and 2 use
the Mac rebuild of 771319c (`76253ff8`) and default seed 1. Round 3
uses `2897858c` and seeds 1 through 5. This gives 25 acceptance runs.

The script uses the common limits and full-rate branch of
[plans.json](rejudge40/plans.json). Some branches were never run for
the old programs and leave wire periods hard-coded in 50 MHz ticks.
The script supplies these values through the same plan mechanism.

* CAN FD uses 80/20 clocks and 80% sample points at 64/16.
* FSI and RFFE use 16/8 for period and half-period. Compact JTAG uses 40/20.
* SpaceWire uses four clocks per bit. XY2-100 uses 20 with the same
  40 to 60 percent duty window, eight to twelve clocks per phase.
* LFAST uses eight clocks and a 20-bit minimum gap of 160 clocks (4 us).
* The DShot plan's old argument substitution from 2 to 2 is omitted.
  The new program supplies divider 1. The judge keeps the original
  task-rate plan, including its fractional tolerance and run-length ceiling.

All other rates follow the frozen full-rate constants or the core clock.
No limit was changed from the frozen plan. Limits set in time are kept or
rounded to the stricter clock. A few limits are given only in cycles, and
the plan leaves those alone. One of them is wider in time: MIPI RFFE's
edge tolerance is two cycles, 50 ns at 40 MHz and 40 ns at 50 MHz. In a
separate check the program also passes with that tolerance set to zero.

Each `full.diff` records the judge edits. Old
inline comments in the diff context can still quote 50 MHz values.

## Negative checks

Each mutant assembled. Each judge returned `ACCEPT FAIL` with status 1
on every required seed, 25 rejections in all. Individual cases can still
pass, for example a single page cannot show a bad gap between pages.

| Broken program | Fault and observed rejection |
|---|---|
| [AC '97](retimed40/out/ac97/negative.log) | One less padding bit raised SYNC one falling edge early. |
| [FlexRay](retimed40/out/flexray/negative.log) | Shortening the first high interval put an edge at +7 instead of +8. |
| [CAN FD](retimed40/out/can_fd/negative.log) | One fewer delay clock per ordinary bit advanced a stuff edge by five clocks. |
| [IBM FSI](retimed40/out/fsi/negative.log) | One less idle clock removed two clock edges from the example. |
| [MIPI RFFE](retimed40/out/mipi_rffe/negative.log) | One fewer idle loop iteration advanced the first clock by eight ticks. |
| [Quad SPI](retimed40/out/qspi/negative.log) | Restoring 21 reproduced the excessive page gap. |
| [DShot600](retimed40/out/dshot/negative.log) | The first zero pulse fell at +22 instead of +25. |
| [SpaceWire](retimed40/out/spacewire/negative.log) | Shortening the first NULL bit advanced the second transition by one tick. |
| [XY2-100](retimed40/out/xy2_100/negative.log) | Setting both axis bits high corrupted control bit 0. |
| [LFAST](retimed40/out/lfast/negative.log) | The first sync bit lasted seven ticks instead of eight. |
| [Compact JTAG](retimed40/out/cjtag/negative.seed1.log) | Changing OAC from 12 to 13 inverted bit 0. |
| [USB PD](retimed40/out/usb_pd/negative.seed1.log) | Delaying the rising-edge sample lost words in the five-kind test. |
| [S/PDIF](retimed40/out/spdif/negative.seed1.log) | A short data count corrupted the second word of a subframe. |

## Replay

Use the repository root. Set `WORK` to a private re-judge area with the
frozen `repo/flex` trees, `bin`, `decoders`, `extra_decoders` and `packaged`
described in the [harness notes](rejudge40/README.md). Activate the
Python environment or set `PYTHON` to its interpreter. The recorded run
used [these versions](retimed40/out/versions.json).

```sh
export WORK
sh flex/retimed40/out/commands.sh --out "$WORK/retimed-replay"
```

The [command script](retimed40/out/commands.sh) builds the current
simulator and runs four workers. The default output is
[retimed40/out](retimed40/out/). Use a fresh output directory to keep
the checked-in evidence intact. Each log includes the command, exit
status, final line and both output streams. Paths use `$WORK`, `$RUN`,
`$OLD` and `$PYTHON` for the work area, temporary directory, historical
decoder root and interpreter.

The `full.json`, `negative.json` and `current.json` files record simulator,
argument, source and image hashes, lengths and per-seed logs. The direct
current runs matched all images and normalized acceptance logs. A separate
[comparison](retimed40/compare.py) ran both binaries on identical inputs
and compared their raw stdout byte for byte. Each `trace.sha256` lists
one matching digest per case in seed and case order. All 372 matched.
