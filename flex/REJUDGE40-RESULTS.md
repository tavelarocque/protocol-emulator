# Re-judging the census at 40 MHz: results

The rules were fixed first, in [`REJUDGE40.md`](REJUDGE40.md). This file
reports what happened under them, including every place where the run did
not follow them exactly. The census record itself is unchanged: 60 of 62
hand-ins passed, 26 of 27 on protocols the outside lists chose, each at the
clock its task sheet fixed. This re-judge asks what is left of that on a
chip whose timing closes at 40 MHz.

## In one paragraph

24 of the 60 passes had been judged at 48 or 50 MHz. Run on the reference
model at 40 MHz, **11 of the 24 still pass at the wire rate their task
asked for**, 6 of them after only their clock divider was set to keep
the same time; **10 pass only with the wire slowed by 40/f**, because their
bit timing is counted in instructions and the chip has no cycles to spare;
and **3 fail**: Quad SPI, DShot600 and the USB Power Delivery receiver.
Counting the 36 passes judged at 40 MHz or less as before:

| | As judged | Re-judged at 40 MHz: at the task's rate | At 40 MHz: at the task's rate or a slowed one |
|---|---|---|---|
| Protocols the outside lists chose | 26 of 27 | **20 of 27** | **25 of 27** |
| All hand-ins, three rounds | 60 of 62 | **47 of 62** | **57 of 62** |

The pre-registration's classes overlap for two hand-ins (below); read the
other way, the last row would be 45 and 55 of 62. The first row is the
same under both readings.

## Control first

Before any 40 MHz run, each of the 24 was judged again at its original
clock with its round's simulator and decoders and its hidden test as it
ran (the only edits being the decoder-folder lines each round's own
re-judge script also changes). All 24 passed, round 3's at all five seeds
its judge uses. The decision record for each hand-in (which constants are
wire rate, which are absolute limits, what Tier 2 may change) was written
before the first 40 MHz run: the last record is timestamped 11 seconds
before the first Tier 1 run started.

## The 24

f is the clock the hand-in was judged at. Tier 1 runs the program
unchanged with the wire's rate scaled by 40/f; Tier 2 asks for the task's
own rate, with at most a clock divider or a host-supplied timing count
changed. "Variable" marks tasks that set timing windows rather than one
rate; for those, Tier 2 shows the windows are met at 40 MHz, not that the
old throughput is kept.

| # | Protocol | f | Tier 1 (rate, result) | Tier 2 (change, rate, result) | Class |
|---|---|---|---|---|---|
| 1 | AC '97 | 50 | 9.8304 MHz BIT_CLK, pass | none, 12.288 MHz, **fail** | scaled only |
| 2 | AUD | 50 | 800 kHz, pass | none, 1 MHz, pass | **required** |
| 3 | LPC | 50 | 2 MHz, pass | clkdiv 10 to 8, 2.5 MHz, pass | **required** |
| 4 | AVR PDI | 50 | 800 kHz, pass | clkdiv 5 to 4, 1 MHz, pass | **required** |
| 5 | Maple Bus | 50 | variable, pass | none, variable, pass | **required** |
| 6 | FlexRay | 50 | 8 Mbit/s, pass | not possible (5 cycles a bit, 4 available) | scaled only |
| 7 | CAN FD | 50 | 400 kbit/s and 1.6 Mbit/s, pass | not possible (25-cycle data bit, 20 available) | scaled only |
| 8 | Silicon Labs C2 | 50 | 800 k strobes/s, pass | clkdiv 5 to 4, 1 M strobes/s, pass | **required** |
| 9 | IBM FSI | 50 | 2 MHz, pass | not possible (20-cycle block, 16 available) | scaled only |
| 10 | MIPI DSI, low power | 50 | variable, pass | none, variable, pass | **required** |
| 11 | MIPI RFFE | 50 | 2 MHz, pass | not possible (20 cycles, 16 available) | scaled only |
| 12 | Quad SPI | 50 | variable, **fail** | none, variable, **fail** | **fail** |
| 13 | Sitronix ST7789 | 50 | variable, pass | none, variable, pass | **required** |
| 14 | JTAG controller | 50 | 800 kHz, pass | clkdiv 5 to 4, 1 MHz, pass | **required** |
| 15 | DShot600 | 48 | 500 kbit/s, **fail** (decoder) | clkdiv 2 stays 2, 600 kbit/s, **fail** | **fail** |
| 16 | SpaceWire sender | 50 | 8 Mbit/s, pass | not possible (5-cycle bit, 4 available) | scaled only |
| 17 | XY2-100 | 50 | 1.6 MHz, pass | not possible (25-cycle bit, 20 available) | scaled only |
| 18 | Digital caliper | 50 | 61.5 kHz, **fail** (packet spacing) | clkdiv 25 to 20, 76.9 kHz, pass | **required** (see below) |
| 19 | LFAST sender | 50 | 4 Mbit/s, pass | not possible (10-cycle loop, 8 available) | scaled only |
| 20 | DMX512 | 50 | 200 kbit/s, **fail** (decoder) | clkdiv 200 to 160, 250 kbit/s, pass | **required** (see below) |
| 21 | Compact JTAG | 50 | 800 kHz, pass | not possible (50-cycle period, 40 available) | scaled only |
| 22 | USB PD receiver | 50 | 216 to 264 kbit/s, **fail** (decoder) | not possible (samples at +122, rearms at +127, 121 available) | **fail** |
| 23 | S/PDIF receiver | 50 | 38.4 k frames/s, pass | not possible (14 cycles a bit needed, 13.02 available) | scaled only |
| 24 | TDM audio receiver | 50 | 0.41 to 2.46 MHz, pass | none, 0.51 to 3.07 MHz, pass | **required** |

Every Tier 2 divider change keeps the same time exactly (old value times
40/50, a whole number in each case); none was searched or tuned. DShot's
divider of 2 times 40/48 rounds back to 2, so its Tier 2 ran unchanged.
"Not possible" means the program's own instructions take more cycles per
bit than 40 MHz leaves at the task's rate, and nothing the host supplies
sets that time.

## The failures, and the two overlaps

- **AC '97 (Tier 2).** At 40 MHz the codec's 12.288 MHz BIT_CLK is 3.26
  cycles a period. The program follows it at 50 MHz (4.07) but not here:
  all 13 cases fail with setup and hold violations and wrong frames. At the
  slowed clock it passes, so it is "scaled only".
- **Quad SPI.** The wait between pages is counted in instructions: 172,044
  cycles, 3.44 ms at 50 MHz and 4.30 ms at 40, past the task's 4 ms
  maximum. The count is built inside the program (`set x, 21` then
  `in x, 5`), not supplied by the host, so Tier 2 may not change it. It
  fails at both tiers.
- **DShot600.** DShot is defined only at 150, 300, 600 and 1200 kbit/s, and
  the pinned decoder stops on 500 (a `KeyError`), so Tier 1 cannot be
  judged at all. At 600 kbit/s the bit is 80 cycles of the program's own
  timing where 66.7 are needed, so the pulses are 30 and 60 cycles, not 25
  and 50. It fails.
- **USB Power Delivery receiver.** Slowed below the standard's 270 kbit/s
  floor, the test's own stimulus is no longer read correctly by the outside
  decoder, which the judge checks before it trusts a case (28 of 75 cases).
  The program's received words were right in every case, but a run the
  judge rejects is not a pass. At the task's rate its sampling loop needs
  127 cycles where 121 are available. It is counted as a failure.
- **Caliper and DMX512.** Both fail Tier 1 and pass Tier 2. Slowing the
  wire breaks a fixed limit: the caliper's packets must be 19.8 to 20.2 ms
  apart and came out 25 ms apart; sigrok's DMX512 decoder only reads
  250 kbit/s. With the divider set to keep the same time, both pass at the
  task's own rate. The pre-registration's table says a Tier 2 pass is
  "pass at the required rate" and a Tier 1 failure is "fail" without
  saying which comes first. This file counts them as passes at the
  required rate, since that is the rate the task asked for; the decision
  was made after the results were seen, so the other reading (both
  failures: 9, 10 and 5 of the 24; 45 and 55 of 62) is given beside it
  wherever the counts appear.

## The self-tests

The pre-registration asked for each hidden test's self-test to be run
against its 40 MHz copy, to show that the edited judge still rejects the
broken waveforms it was built to reject. That did not work as intended:
only 3 of the 38 self-test runs passed. The self-tests' fixtures are
waveforms written in cycles for the original clock, so at 25 ns a cycle
they mean something else. Every failing line was read. In each, either a
fixture meant to pass is now rejected (it is 25 percent slower than its
limit allows, or the clock schedule moved), or a fixture meant to fail is
now accepted because its cycle count has become legal in time: Maple Bus's
99-cycle gap was 1.98 us, under the 2 us minimum, and is now 2.48 us. No
case was found of the 40 MHz judge accepting a waveform that is illegal at
40 MHz. That is a reading, not a proof: the fixtures were not rewritten for
40 MHz, so the edited judges are not independently validated the way the
originals were.

## Departures from the pre-registration

- **The simulator for rounds 1 and 2.** The frozen kit's `pe_sim` was built
  on Linux (SHA-256 `82b00ea2...`). It was rebuilt here from the same
  commit, `771319c`, on macOS, where its hash is `76253ff8...`. The control
  run, which passed all 24, is the evidence that it judges the same. Round
  3 used its original binary (`2897858c...`).
- **More than one line changes in Tier 2.** Many hidden tests write
  physical times in cycles (a VCD timescale of 20 ns, limits as cycle
  counts), so setting `CLOCK_HZ` alone would have moved absolute limits.
  Each such constant was re-expressed at 25 ns a cycle, recorded in the
  decision record before the run, with minimums rounded up and maximums
  down.
- **The class of the two overlapping hand-ins** was settled after the
  results, as above.
- **ST7789's self-test** ends with a `git diff` against the pinned decoder
  source; it was replaced by a plain directory comparison, which matched.
- **Run logs are not kept in the repository.** They hold local paths; each
  run's last line and exit status are in `results.json`, and the harness
  writes the logs again.

## Evidence

[`rejudge40/`](rejudge40/) holds the harness (`rejudge40.py`), the decision
records as data (`plans.json`), and for each hand-in its decision record
(`out/<name>/plan.md`), the diff of every changed file against the frozen
original, and its verdicts. [`rejudge40/out/results.json`](rejudge40/out/results.json)
has every row above (its `class` field applies the other reading, a Tier 1
failure first, and keeps both tiers' outcomes); `controls.json`, `simulators.json`,
`input-hashes.json` and `decoder-hashes.json` record the control runs, the
simulators, and that every input matched the repository and every decoder
its pinned source. [`rejudge40/README.md`](rejudge40/README.md) says how to
run it again. No program, hand-in, task sheet, hidden test or census
result was changed.
