# Injector robustness scorecard, round 2

Seven more receivers took the same faults as round 1. None failed a
follow-up and none hung. The SPI slave took every fault as wrong data with
no error. The ultraembedded UART, sigrok's DMX512 decoder and the i2cSlave
core did the same for every data bit, since nothing checks those bits. The
16550 UART, with parity, caught every fault, as sigrok did on the same
stream in round 1. Sigrok's LIN decoder caught all but one. The FPGA-CAN
core refused to acknowledge every frame damaged before its ACK slot. It
also refused half of the frames whose only fault was one late edge, which
round 1's CAN controller accepted.

The [pre-registration](scorecard2-prereg.md) fixes the receivers, frames,
settings, outcome order and predictions. It was committed alone before any
clean gate or sweep ran. The method is round 1's
([scorecard.md](scorecard.md)): the on-chip injector changes one output
pin while the same firmware sends the same message. A flip inverts the pin
for one bit time from the start of the bit. A hold delays the edge that
starts a bit by 60% of a bit time, rounded to whole clocks. Round 1's
files and records are unchanged. The [deviation log](#deviation-log)
lists every change made after the pre-registration.

Two earlier delegate runs of this task, on another provider, were stopped
by that provider's content filter before they committed anything. Nothing
from them is used here.

## Receivers

| Key | Protocol | Receiver | Pinned source | Licence |
|---|---|---|---|---|
| `u16550` | UART 8E2 (the SBUS stream) | OpenCores UART 16550 | [olofk/uart16550](../test/third_party/uart16550/) at `dbc4d72f` | LGPL 2.1 or later |
| `ueuart` | UART 8N1 | ultraembedded `uart` | [ultraembedded/cores](../test/third_party/ultraembedded-uart/) at `cf4d771b` | GPL 2 or later |
| `fpgacan` | CAN 2.0A | WangXuan95 FPGA-CAN | [WangXuan95/FPGA-CAN](../test/third_party/fpga-can/) at `49e4413d` | GPL 3 |
| `spi` | SPI mode 0, MOSI | nandland `SPI_Slave` | [nandland/spi-slave](../test/third_party/nandland-spi-slave/) at `e12af348` | MIT |
| `i2cslave` | I2C write | OpenCores `i2cSlave` | [freecores/i2cslave](../test/third_party/i2cslave/) at `ffe84e97` | LGPL 2.1 or later |
| `lin` | LIN 2 | sigrok `uart` and `lin` decoders | libsigrokdecode 0.5.3 | GPL 2 or later |
| `dmx` | DMX512 | sigrok `dmx512` decoder | libsigrokdecode 0.5.3 | GPL 2 or later |

Each HDL core is copied unmodified with its licence and a README that
gives the full commit and the date checked. The pre-registration lists
the cores considered and not used, with reasons: CTU CAN FD, the
Herveille I2C controller, 1-Wire slaves, PS/2, a DMX512 core, Manchester
decoders and USB devices.

## Results

The outcome order is round 1's. A failed follow-up takes precedence over
any error on the faulted frame. Otherwise an error means caught, wrong or
incomplete output means silently accepted, no delivery means missed and
correct output means no effect. The pre-registration lists what counts as
an error for each receiver. The SPI and I2C cores have none. FPGA-CAN's
only signal is withholding its acknowledgement.

Shares use the counted cells in each row. Unreachable settings and holds
with no qualifying edge are excluded. The null controls have their own
records and do not enter the percentages.

| Receiver | Fault | Counted | Caught | Missed | Silently accepted | Failed follow-up | No effect | Unreachable | No edge |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| UART 16550 (SBUS stream) | flip | 80 | 80 (100.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 16 | 0 |
| UART 16550 (SBUS stream) | hold | 40 | 40 (100.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 0 | 56 |
| ultraembedded UART | flip | 160 | 31 (19.4%) | 0 (0.0%) | 129 (80.6%) | 0 (0.0%) | 0 (0.0%) | 0 | 0 |
| ultraembedded UART | hold | 100 | 31 (31.0%) | 0 (0.0%) | 69 (69.0%) | 0 (0.0%) | 0 (0.0%) | 0 | 60 |
| FPGA-CAN | flip | 68 | 63 (92.6%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 5 (7.4%) | 4 | 0 |
| FPGA-CAN | hold | 28 | 14 (50.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 14 (50.0%) | 0 | 44 |
| SPI slave (MOSI) | flip | 31 | 0 (0.0%) | 0 (0.0%) | 31 (100.0%) | 0 (0.0%) | 0 (0.0%) | 1 | 0 |
| SPI slave (MOSI) | hold | 19 | 0 (0.0%) | 0 (0.0%) | 19 (100.0%) | 0 (0.0%) | 0 (0.0%) | 0 | 13 |
| i2cSlave | flip | 38 | 0 (0.0%) | 9 (23.7%) | 24 (63.2%) | 0 (0.0%) | 5 (13.2%) | 0 | 0 |
| i2cSlave | hold | 21 | 0 (0.0%) | 8 (38.1%) | 9 (42.9%) | 0 (0.0%) | 4 (19.0%) | 0 | 17 |
| LIN (sigrok) | flip | 77 | 76 (98.7%) | 0 (0.0%) | 1 (1.3%) | 0 (0.0%) | 0 (0.0%) | 0 | 0 |
| LIN (sigrok) | hold | 46 | 46 (100.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 0 | 31 |
| DMX512 (sigrok) | flip | 53 | 14 (26.4%) | 0 (0.0%) | 39 (73.6%) | 0 (0.0%) | 0 (0.0%) | 2 | 0 |
| DMX512 (sigrok) | hold | 26 | 8 (30.8%) | 0 (0.0%) | 18 (69.2%) | 0 (0.0%) | 0 (0.0%) | 0 | 29 |

### Controls and timing

All seven receivers passed ten consecutive clean frames at their
pre-registered rates. No fallback was used. All 507 reachable nulls had no
effect. All 1,294 armed points (507 nulls, 507 flips and 280 holds) fired
with overlap clear and matched the requested pad windows. `verify.py
--full` checked every record against the plan and reclassified it.

The full run used 10 workers on an 18-CPU machine and took 667.6 s of wall
time ([run.json](../scorecard/results2/run.json)). The tool versions are in
[versions.json](../scorecard/results2/versions.json): Icarus Verilog 13.0,
cocotb 2.0.1, sigrok-cli 0.7.2 and libsigrokdecode 0.5.3. A smoke run came
first. Its records were deleted and the full run started again from the
clean gates (deviation 9).

## Position maps

Positions start at zero. Stripes mark unreachable settings. A dash marks
a hold with no edge. The [records](../scorecard/results2/) include the plan
for every position and the evidence for each cell.

![UART 16550 outcomes for the first eight SBUS bytes](img/scorecard2/u16550.svg)

Each byte has one start, eight data bits, even parity and two stops, as in
round 1's SBUS row. Sixteen flip offsets exceed 255 clocks. Every cell
matches round 1's SBUS row. All 55 reachable data flips and all five
parity flips raised a parity error. All six reachable first-stop flips
raised a framing error. The 16550 checks only the first stop bit, so the
six second-stop flips were caught on the next character: four as framing
errors and two as parity errors.

![ultraembedded UART outcomes by character and bit](img/scorecard2/ueuart.svg)

Every cell matches round 1's UART row (Forencich `uart_rx`). All 128 data
flips and all 68 eligible data holds changed a byte with no error. All 16
stop flips raised `rx_err_o`. Fifteen of 16 start flips did too. The flip
and the hold on the last start bit ([flip 150](../scorecard/results2/ueuart/flip-150.json),
[hold 150](../scorecard/results2/ueuart/hold-150.json)) changed the
final space from `20` to `90` with no error, as in round 1.

![FPGA-CAN outcomes by wire position](img/scorecard2/fpgacan.svg)

The frame is round 1's, so the positions are too: stuff bits at 17, 25, 34
and 42, CRC delimiter at 62, ACK at 63, ACK delimiter at 64. Flips 68 to 71
are unreachable. All 63 flips from SOF to the CRC delimiter were caught.
The ACK slot, the ACK delimiter and the first three EOF bits had no effect.
The holds are described [below](#fpga-can-rejected-frames-with-one-late-falling-edge).

![SPI slave outcomes across the four bytes](img/scorecard2/spi.svg)

MOSI changes half an SCK period before the rising edge that samples it.
Position 0 is unreachable: the first bit is 0, MOSI is already low and the
pin has no earlier edge to count from (deviation 7). Every reachable flip
and hold changed one bit of the delivered bytes. For example,
[hold 2](../scorecard/results2/spi/hold-002.json) delivered `7A` for
`5A`.

![i2cSlave outcomes across the write](img/scorecard2/i2cslave.svg)

Address bits are at 1 to 7, R/W at 8 and the ACKs at 9, 18, 27 and 36.
Positions 0 and 37 are the SDA transitions for START and STOP. The START
flip, all seven address flips and the R/W flip lost the write. All eight
pointer flips moved both writes to another register. For example,
[flip 10](../scorecard/results2/i2cslave/flip-010.json) wrote `5A A5` to
registers 128 and 129 instead of 0 and 1. All 16 data flips wrote a wrong
byte. The four ACK flips and the STOP flip had no effect.

![LIN outcomes by character and bit](img/scorecard2/lin.svg)

Each character has one start, eight data bits and two stops (the firmware
sends two). The break and its mark are not swept. Every flip and hold but
one was caught, by frame errors, a bad protected identifier, a bad sync
byte or an invalid checksum. The exception is described
[below](#lin-took-an-extra-character-as-a-valid-checksum).

![DMX512 outcomes by slot and bit](img/scorecard2/dmx.svg)

Each slot has one start, eight data bits and two stops. Two data flips are
unreachable. All 38 reachable data flips and all 18 eligible data holds
changed a slot value with no error. All ten stop flips raised "Invalid stop
bit". Four of five start flips were caught. The fifth,
[flip 44](../scorecard/results2/dmx/flip-044.json) on the last slot, read
`C3` as `F8` with no error. All five start holds and three first-stop holds
were caught.

## Predictions

These assessments use the [original predictions](scorecard2-prereg.md#predictions)
and count only reachable cells with a qualifying edge where required.

| Receiver | Flip | Hold |
|---|---|---|
| `u16550` | **Met.** All 80 caught (100%). Every data and parity flip raised a parity error and every first-stop flip a framing error. The six second-stop flips were caught on the next character, as predicted. All eight start flips were caught. | **Met.** All 40 caught, including every data and parity hold. |
| `ueuart` | **Met.** All 128 data flips silently accepted, all 16 stops caught, 15 of 16 starts caught and one silently accepted. | **Met.** All 68 eligible data holds silently accepted. Starts and stops split as the flips did. |
| `fpgacan` | **Met.** 63/63 (100%) caught from SOF to the CRC delimiter. The ACK slot, ACK delimiter and EOF had no effect. | **Not met.** 14/28 had no effect, not "mostly". The other 14, all on falling edges, were caught. The SOF hold, not predicted, was caught. |
| `spi` | **Met.** All 31 silently accepted. | **Met.** All 19 silently accepted. |
| `i2cslave` | **Partly.** No catches. Address and R/W flips missed, data flips silently accepted (pointer flips moved the writes), ACK flips no effect, all as predicted. The START flip was missed as predicted, but the STOP flip had no effect, not missed or cut short. | **Partly.** 11 of 21 holds lost or cut the write (8 missed, 3 delivered only the first byte), just over half. Six more changed a byte and four, all at ACKs, had no effect. |
| `lin` | **Met for the rate, with one miss.** 76/77 (98.7%) caught, above 90%. The prediction said every stop flip would be caught. Flip 76, the checksum's second stop bit, was silently accepted. | **Met.** All 46 caught. |
| `dmx` | **Met.** All 38 data flips silently accepted, all 10 stops caught, four starts caught and one silently accepted. | **Met.** All 18 data holds silently accepted. All five start holds and three stop holds were caught. |

## Surprises

### FPGA-CAN rejected frames with one late falling edge

Round 1's OpenCores controller had no effect from 27 of 28 holds. This
core caught 14 of the same 28. All 14 caught holds delay a falling edge
(recessive to dominant): positions 0, 4, 7, 12, 20, 26, 29, 35, 37, 43,
47, 52, 55 and 59. All 14 holds with no effect delay a rising edge. For
[hold 35](../scorecard/results2/fpgacan/hold-035.json) the core delivered
nothing and sent no ACK. The follow-up was delivered and acknowledged.

The source suggests why. In
[can_level_bit.v](../test/third_party/fpga-can/can_level_bit.v#L78-L82),
a falling edge during the PTS segment lengthens PBS1 by the full phase
error (`adjust_c_PBS1 <= default_c_PBS1_e + cnt`), with no limit like
CAN's synchronisation jump width. The core samples at the start of PBS1,
not the end, so the longer PBS1 moves the following bits but not this
sample. A falling edge 24 clocks late moves the core's next sample about
24 clocks later, which lands in the bit after the next. Rising edges are
not used for resynchronisation, which fits the 14 rising-edge holds having
no effect. This reading comes from the source and the outcomes. It was not
traced bit by bit in simulation.

The core reports only by withholding its ACK, so each such frame counts
as caught. It did not deliver wrong data, the follow-up was always taken
and the core has no error frames, so this is classed as a design limit of
a core its README calls "lightweight", not as a defect. A receiver with a
limited jump width would likely take these frames. The sample point at
the start of PBS1 was reported upstream in 2022
([issue 1](https://github.com/WangXuan95/FPGA-CAN/issues/1)). The author
agreed it samples at the start of PBS1 and suggested trying the end. No
issue on the tracker mentions the jump width. Nothing was posted upstream.

The core also differs from round 1's controller in two other places. The
nine flips that left round 1's controller with a failed follow-up were all
caught here. Flips 64 to 67 (the ACK delimiter and the first three EOF
bits) had no effect here, where round 1's controller caught them. This
core had already delivered the frame, as the prediction expected.

### LIN took an extra character as a valid checksum

[Flip 76](../scorecard/results2/lin/flip-076.json) inverts the second stop
bit of the checksum character. The line goes low for one bit time and then
returns to idle. The UART decoder reads that as a start bit and a `FF`
character with a good stop bit. The LIN decoder infers the frame length
from what it sees, so it took `B1` as a fifth data byte and `FF` as the
checksum. The decoder adds the protected identifier, the data and the
checksum, folds the carry once and expects `FF`. Here the sum is `2FD`,
which folds to `2FF`, so the check passes. In this ones'-complement
arithmetic `FF` acts as zero, so an extra `FF` leaves a valid frame
valid. A real LIN
node knows the length for each identifier, so it would not take five data
bytes. This is a limit of the decoder's length inference and the checksum,
not a defect.

### i2cSlave ignored a flipped STOP

The STOP flip keeps SDA low for one more bit time after the firmware
releases it. SCL is still high when SDA rises, so the slave sees a STOP,
just later. It had already written both bytes at their ACKs, so it
delivered the full write.

## Defects

None. No receiver failed a follow-up, hung or claimed a check that it then
missed. So nothing was reproduced standalone, and nothing went upstream.
The FPGA-CAN holds above are the closest case. They are judged a design
limit, and that is a judgement.

## Reproduce

With Python 3, audit the saved records and rebuild the SVGs and summary
table offline. From the repository root, use

```sh
cd scorecard
python verify.py --full --receivers u16550 ueuart fpgacan spi i2cslave lin dmx
python plot.py 2
```

To repeat the simulation, use the environment round 1 lists
([scorecard.md](scorecard.md#reproduce)). The recorded versions are in
[results2/versions.json](../scorecard/results2/versions.json). The runner
replaces matching JSON files in `results2/`. Leave two CPUs free.

```sh
cd scorecard
python run.py --full --jobs 10 --receivers u16550 ueuart fpgacan spi i2cslave lin dmx
python verify.py --full --receivers u16550 ueuart fpgacan spi i2cslave lin dmx
python plot.py 2
```

Round 1's receivers and round 2's cannot be mixed in one run. Round 1's
commands are unchanged and still write to `results/`.

## What this does not show

- These are digital faults on one pin in whole clock cycles. The model
  omits voltages, edge rates and noise.
- This is RTL simulation. The chip is designed for tapeout. These results
  do not measure physical hardware.
- The results cover each receiver at the pre-registered settings. Another
  sample point, divisor, parity setting or clock could change its row.
  FPGA-CAN's hold row depends on its PTS, PBS1 and PBS2 values.
- LIN and DMX512 are judged by sigrok's decoders, as SBUS was in round 1.
  A LIN node that knows its frame lengths, or a DMX512 receiver, may
  behave differently.
- The SPI and I2C cores have no error outputs, so they cannot catch a
  fault. Their rows say what they deliver, not how well they detect.
- These frames and faults describe specific behaviour. They cannot rank
  the receivers in general.

## Deviation log

All of these were made on 2026-12-21, before the full sweep. None changed
a classification rule.

1. **Decoder licences.** The pre-registration gave the sigrok `uart`,
   `lin` and `dmx512` decoders as GPL 3 or later. Their source says
   `gplv2+`. The table above gives GPL 2 or later.
2. **`u16550` ports.** The core has a `baud_o` port only when
   `UART_HAS_BAUDRATE_OUTPUT` is defined. The bench does not connect it.
3. **`u16550` idle line.** Before the firmware drives P0, the pad is not
   driven. The bench first read that as high, which on the inverted SBUS
   line is a break. The core then raised a break interrupt and delivered a
   `00` byte before the first frame, and the clean gate failed. The bench
   now reads an undriven pad as low (`uio_oe[0] && uio_out[0]`), as a
   pull-down on the SBUS line would. The gate then passed 10 of 10. This
   is not the fallback, which `u16550` does not have.
4. **`i2cslave` reset.** The core's reset is synchronous to its own
   48 MHz clock. The bench first started that clock after reset, so the
   core never reset and did not acknowledge. The clock now starts before
   reset. The bench reads the core's `sdaOut` and `writeEn` with `===` so
   that X before reset does not count. The gate then passed 10 of 10.
5. **`i2cslave` period.** The pre-registration estimated a modal SCL
   period of 38 clocks at clock divider 2. The clean trace gives 36
   (about 278 kHz). Flips use D = 36 and holds D = 22 (60% of 36,
   rounded). Data and ACK bits start 14 clocks before the SCL rise, as
   pre-registered.
6. **LIN break.** The UART decoder reports a frame error for the break
   itself, because the break holds the line low through the stop bit. The
   bench leaves out errors inside the decoder's "Break condition" span,
   and the break annotation itself. Every other UART and LIN error counts.
   The gate then passed 10 of 10.
7. **K = 0.** The pre-registration marks a position unreachable only for
   K above 255. In the smoke run, SPI position 0 planned K = 0: the first
   MOSI bit is 0, the pin is already low and there is no earlier edge to
   count. The injector rejects that setting. Positions are now also
   unreachable when K is 0. Only SPI position 0 is affected.
8. **LIN tail.** The LIN decoder finishes a frame only after two idle
   character times. In the smoke run, flip 76 added a character and the
   frame was not finished when the capture ended, so it read as missed.
   The idle time after each LIN frame went from 32 to 64 bit times. In the
   full run flip 76 was silently accepted.
9. **Smoke run discarded.** After changes 7 and 8, the smoke records were
   deleted. The full run started again from the clean gates.
10. **Round 1 plan.** Generalising the I2C plan for `i2cslave` first broke
    round 1's I2C positions in `plan.py`. This was fixed before the round 2
    sweep. Round 1's `verify.py --full` passes and `plot.py` rebuilds round
    1's figures unchanged. Round 1's records were not rerun or edited.
