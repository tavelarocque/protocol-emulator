# Re-judging the census at 40 MHz: pre-registration

Written and committed before any program below is run at 40 MHz.

## Why

The chip's timing closes at 40 MHz, and no RTL or gate-level test runs it
faster. But 24 of the 60 passing census hand-ins were judged on the
reference model at a clock the task sheet fixed above that: 23 at 50 MHz
and 1 at 48 MHz. The reference model counts cycles, not nanoseconds, so
those 24 results say that the program's logic is right at that many cycles
to the bit, and nothing about whether the chip at its real clock reaches
the wire rate the task asked for. This re-judge answers that.

## What stays untouched

The census record is frozen: `RESULTS.md`, `RESULTS2.md`, `RESULTS3.md`,
every hand-in, every task sheet and every hidden test stay exactly as they
are, and their numbers (60 of 62, 26 of 27) are not changed by this. All
work happens in temporary copies. The 40 MHz results are reported beside
the original ones, in `REJUDGE40-RESULTS.md`, never in place of them.

## The 24

| # | Round | Protocol | Folder | Clock judged at |
|---|---|---|---|---|
| 1 | 1 | AC '97 | `census/ac97` | 50 MHz |
| 2 | 1 | AUD (Advanced User Debugger) | `census/aud` | 50 MHz |
| 3 | 1 | LPC | `census/lpc` | 50 MHz |
| 4 | 1 | AVR PDI | `census/avr_pdi` | 50 MHz |
| 5 | 1 | Maple Bus | `census/maple_bus` | 50 MHz |
| 6 | 1 | FlexRay | `census/flexray` | 50 MHz |
| 7 | 2 A | CAN FD | `census2/can_fd` | 50 MHz |
| 8 | 2 A | Silicon Labs C2 | `census2/c2` | 50 MHz |
| 9 | 2 A | IBM FSI | `census2/fsi` | 50 MHz |
| 10 | 2 A | MIPI DSI, low-power mode | `census2/mipi_dsi` | 50 MHz |
| 11 | 2 A | MIPI RFFE | `census2/mipi_rffe` | 50 MHz |
| 12 | 2 A | Quad SPI | `census2/qspi` | 50 MHz |
| 13 | 2 A | Sitronix ST7789 | `census2/st7789` | 50 MHz |
| 14 | 2 B | JTAG controller | `census2/partB/jtag` | 50 MHz |
| 15 | 2 B | DShot600 transmitter | `census2/partB/dshot` | 48 MHz |
| 16 | 2 B | SpaceWire sender | `census2/partB/spacewire` | 50 MHz |
| 17 | 2 B | XY2-100 controller | `census2/partB/xy2_100` | 50 MHz |
| 18 | 2 B | Digital caliper | `census2/partB/caliper` | 50 MHz |
| 19 | 2 B | LFAST sender | `census2/partB/lfast` | 50 MHz |
| 20 | 2 B | DMX512 transmitter | `census2/partB/dmx512` | 50 MHz |
| 21 | 3 A | Compact JTAG (OScan1) | `census3/A/cjtag` | 50 MHz |
| 22 | 3 B | USB Power Delivery receiver | `census3/B/usb_pd` | 50 MHz |
| 23 | 3 B | S/PDIF receiver | `census3/B/spdif` | 50 MHz |
| 24 | 3 B | TDM audio receiver | `census3/B/tdm_audio` | 50 MHz |

The clocks are those in the census tables of `RESULTS.md`, `RESULTS2.md`
and `RESULTS3.md`. The other 36 passes were judged at 40 MHz or less and are
not re-judged. The two census failures (FrSky PXX1 at 50 MHz, low-speed USB
at 12 MHz) stay failures and are not re-judged.

## The setting

Each hand-in is run as it was judged: its own `.s` files and `run_args.txt`,
its task sheet, and the frozen simulator of its round (`pe_sim` SHA-256
`82b00ea2...` for rounds 1 and 2, `2897858c...` for round 3), with the
outside decoders each round's judge used, at their pinned commits. The only
things changed are those each tier names below, in a temporary copy of the
hidden test or of the run arguments. Every such change is shown as a diff
in the results.

## Tier 1: the program unchanged, the wire slowed by 40/f

The hidden test's clock (`CLOCK_HZ`, or its equivalent) is set to 40 MHz,
and every constant that sets the rate on the wire is multiplied by 40/f,
where f is the clock the hand-in was judged at: the protocol's bit rate or
baud rate, a clock the other side drives (such as AC '97's BIT_CLK), and
tolerances the test states as a fraction of a bit. The program, its run
arguments and every limit the test states in absolute time from the
protocol's specification are left alone.

Because the reference model counts cycles, scaling the rate this way gives
the program the same number of cycles to the bit as before. Tier 1 can
therefore only fail where a hidden test checks a limit in absolute time
that does not scale with the rate, such as a minimum pulse width or a
maximum gap in the specification. It shows that the logic holds at 40 MHz
and how far the wire rate drops: by the factor 40/f, so to 80 percent at
50 MHz and to 83 percent at 48 MHz.

Which constants count as rate and which as absolute limits is decided for
each test before it is run at 40 MHz, written into the results with the
diff, and not changed afterwards.

## Tier 2: the task's own rate, restored by configuration only

The hidden test's clock is set to 40 MHz and nothing else in it changes, so
the wire must run at the rate the task sheet asked for. The program's
instructions are not touched. The only things that may change are
configuration values the host supplies at run time:

- a thread's clock divider (`clkdiv`), and
- a run-time count the host passes in (in `run_args.txt` or in words it
  writes to the TX FIFO), but only where the hand-in's task sheet or notes
  define that count as a timing parameter (a bit period, a half-bit length,
  a delay in cycles).

A count may only be rescaled to keep the same time at the new clock (its
old value times 40/f, rounded to the nearest whole number the program
accepts). Nothing else is searched or tuned. If the program needs no change
because its timing already comes from an input the hidden test drives (a
receiver following the other side's clock, for example), it is run at
40 MHz as it is.

If no such value exists, or if the required rate needs fewer cycles to the
bit than the program's instructions take, Tier 2 is not possible for that
hand-in, and the results say why. Programs that cannot reach the task's
rate at 40 MHz are reported as such and never dropped. CAN FD, whose data
phase runs at 2 Mbit/s, is the likeliest; every one of the 24 appears in
the results whatever its outcome.

## How each is classified

| Class | Meaning |
|---|---|
| **Pass at the required rate** | Tier 2 passes: at 40 MHz, with at most the configuration changes above, the hidden test passes at the task sheet's rate |
| **Pass at a scaled rate only** | Tier 1 passes, and Tier 2 is not possible or fails |
| **Fail** | Tier 1 fails |

A hidden test passes as it always did: its own last line says so, after its
own checks and the outside decoder's verdict. Where a hidden test has a
self-test, the self-test is also run against the 40 MHz copy, to show that
the edited judge still rejects the broken waveforms it was built to reject.

## What is reported

`REJUDGE40-RESULTS.md`: one table row per hand-in with its class, the
wire rate at each tier, every change made (as a diff), and the hidden
test's last line. A short summary gives the counts in each class, and the
census wording in the README, `docs/submission.md`, `docs/judge-card.md`
and the tour then states those counts beside the original numbers.

## Expectation, stated before running

Tier 1 should pass for most or all of the 24, since it keeps the cycles to
the bit; any failure points at an absolute-time limit and is reported in
full. Tier 2 is expected to be possible for fewer than half: many of these
programs count their bit timing in instructions, which the integer clock
divider cannot shorten. CAN FD is expected not to reach 2 Mbit/s at
40 MHz without new instructions.
