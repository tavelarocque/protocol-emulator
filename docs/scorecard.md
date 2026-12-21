# Injector robustness scorecard

## Phase A

The [pre-registration](scorecard-prereg.md) fixes the experiment. These are
harness checks only. No sweep or prediction scoring has taken place.
See the [commands and record format](../scorecard/README.md).

All five receivers took ten consecutive clean frames at the original rates.
All 25 sampled nulls had no effect. All 56 armed frames, including the
nulls, fired with overlap clear. The pad and register traces agree with the
requested windows. The USB results depend on the testbench model in entry 1
below.

Positions are zero-based. C means caught, S silently accepted, M missed,
H receiver hung and N no effect.

| Receiver | Null positions | Flip | Hold | Gate (s) | Mean worker s per point |
|---|---|---|---|---:|---:|
| CAN | 0, 17, 34, 50, 67 | 0 H, 34 H, 67 C | 0 H, 35 N, 61 N | 18.42 | 7.18 |
| UART | 0, 40, 80, 119, 159 | 0 C, 80 C, 159 C | 0 C, 73 S, 159 C | 6.21 | 2.02 |
| USB | 0, 24, 49, 74, 98 | 0 C, 49 C, 98 N | 0 C, 47 C, 91 C | 143.78 | 59.78 |
| I2C | 0, 7, 14, 21, 28 | 0 M, 8 H, 14 S, 28 N | 0 M, 13 M, 28 N | 3.69 | 1.61 |
| SBUS | 0, 29, 52, 75, 95 | 0 C, 52 C, 95 C | 0 C, 53 C, 94 C | 21.31 | 6.88 |

The CAN receiver acknowledged the three follow-ups marked H. After alignment
at SOF their bus traces match the clean frames, but the receive buffer held
`02 04 06` after flip 0 and hold 0, and `01 01 02` after flip 34. The input
was `01 02 03`. H describes a failed follow-up. The test does not establish
how long the problem lasts. Each H ended its simulation.

The SBUS parity or framing warnings came from sigrok. Of the five USB
catches, all lacked a handshake and three also reported a CRC error.
UART hold 73 changed `c` to `g`. I2C flip 14 changed `5A A5` to `52 A5`.

### Time estimate

| Receiver | Positions | Reachable nulls | Flips | Holds | Total runs |
|---|---:|---:|---:|---:|---:|
| CAN | 72 | 68 | 68 | 28 | 164 |
| UART | 160 | 160 | 160 | 100 | 420 |
| USB | 99 | 99 | 99 | 77 | 275 |
| I2C | 29 | 29 | 29 | 23 | 81 |
| SBUS | 96 | 80 | 80 | 40 | 200 |

These counts come from planning alone. Timing includes process startup,
compilation when needed, resets, three frames per point, decoding and
restarts after failed follow-ups. The gate is timed separately. Batches
held up to four points, one for USB. The extra I2C R/W point ran separately.
The measured means imply about 19,971 worker seconds for 1,140 points.
Dividing by 16 workers on an 18-CPU machine and adding the longest parallel
gate gives 23.2 minutes under ideal scheduling. Allow roughly 25 to 30
minutes for contention, uneven batches and uncertain restart rates.
USB accounts for most of the work. The smoke run used at most 11 concurrent
USB processes.

## Deviation log

Proposed for review before a full run. The entries below were made on
2026-12-20 during Phase A.

1. **USB D+ isolation, before the first gate.** The unchanged image drives
   VO on P2 and FSE0 on P3. A normal transceiver changes both rails when
   VO changes and masks VO during SE0. There is no independent D+ pad.
   The separate bench derives both nominal rails from the logical VO and
   FSE0 values, then applies the measured P2 pad versus register difference
   to D+ only while the host drives. The on-chip injector supplies every
   inversion. This models a fault after the transceiver. It cannot establish
   what inverting a physical VO pad alone would do. Verification checks
   both rails against the clean DATA0, clock by clock.
2. **USB hold at position 96, during clean planning.** FSE0 makes D+
   fall at the start of EOP without a VO register edge. Mark this hold
   unreachable because no K can trigger there with O zero. Its flip and
   null remain reachable. The next two positions have no D+ edge.
3. **I2C period, during clean calibration.** The prescribed H of 4 gives
   a modal SCL period of 19 clocks. ACKs, waiting for a FIFO word, START
   and STOP have different durations. Use 19 for every flip and 11 for
   every hold. Locate each data or ACK drive seven clocks before the
   observed SCL rise, as the firmware schedules it. START and STOP use
   their SDA transitions. This fixes the meaning of one period in the
   nonuniform trace.
4. **I2C read direction, during smoke testing.** Added flip 8 to exercise
   the R/W bit. The write-only fixture supplies no read data. The slave
   stretches SCL indefinitely and the requested idle bus never arrives.
   Drain all three firmware reports, including timeouts, wait the ordinary
   post-frame interval and attempt the disarmed follow-up without forcing
   the bus free. Reports were `0 2 2` followed by `2 2 2` (2 means
   timeout). This hang depends on the fixture's lack of read data.
