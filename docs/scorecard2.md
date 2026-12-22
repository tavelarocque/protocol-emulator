# Injector robustness scorecard, round 2

Seven more receivers took the same faults as round 1: five HDL cores and
two sigrok decoders. The plan was 6 to 10 cores, so this round is short of
it. None failed a follow-up. The SPI slave took every fault as wrong data
with no error. The ultraembedded UART and sigrok's DMX512 decoder did the
same for every data bit, since nothing checks those bits. The i2cSlave core
stored wrong data for every data-bit flip, but its holds were split: some
lost or cut the write. The 16550 UART, with parity, caught every fault, as
sigrok did on the same stream in round 1. Sigrok's LIN decoder caught 68 of
77 flips and 38 of 46 holds. The FPGA-CAN core refused to acknowledge every
frame with a bit flipped before its ACK slot. It also refused the 14 frames
with one late falling edge. Round 1's CAN controller took 13 of those 14.
A standalone test traced this to a CAN timing rule the core does not
follow, [reported upstream in 2022](#defects) and rediscovered here.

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
| LIN (sigrok) | flip | 77 | 68 (88.3%) | 0 (0.0%) | 1 (1.3%) | 0 (0.0%) | 8 (10.4%) | 0 | 0 |
| LIN (sigrok) | hold | 46 | 38 (82.6%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 8 (17.4%) | 0 | 31 |
| DMX512 (sigrok) | flip | 53 | 14 (26.4%) | 0 (0.0%) | 39 (73.6%) | 0 (0.0%) | 0 (0.0%) | 2 | 0 |
| DMX512 (sigrok) | hold | 26 | 8 (30.8%) | 0 (0.0%) | 18 (69.2%) | 0 (0.0%) | 0 (0.0%) | 0 | 29 |

### Controls and timing

All seven receivers passed ten consecutive clean frames at their
pre-registered rates. No fallback was used. All 507 reachable nulls had no
effect. All 1,294 armed points (507 nulls, 507 flips and 280 holds) fired
with overlap clear and matched the requested pad windows. `verify.py
--full` checked every record against the plan and reclassified it. For LIN
and DMX512 it reclassifies the stored sigrok annotations. It does not run
sigrok again.

The full run used 10 workers on an 18-CPU machine and took 667.6 s of wall
time ([run.json](../scorecard/results2/run.json)). The tool versions are in
[versions.json](../scorecard/results2/versions.json): Icarus Verilog 13.0,
cocotb 2.0.1, sigrok-cli 0.7.2 and libsigrokdecode 0.5.3. A smoke run came
first. Its records were deleted and the full run started again from the
clean gates (deviation 9). LIN was run again later, after the review
(deviation 11, [run-lin.json](../scorecard/results2/run-lin.json)).

An [independent review](review-scorecard2.md) recounted the table from the
raw records, reran all seven receivers with matching records and compared
the cores with their pinned sources. It was done before the corrections in
this version.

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
sends two). The break and its mark are not swept. Frame errors, a bad
protected identifier or an invalid checksum caught 68 flips and 38 holds.
The eight flips and eight holds in the sync byte's data bits read as no
effect: the decoder prints "Sync is not 0x55" for each, but that message
is not on the pre-registered list of errors, and the identifier, data and
checksum came through intact. Counting it would give 76 of 77 flips and
46 of 46 holds (deviation 11). One flip was silently accepted, as
described [below](#lin-took-an-extra-character-as-a-valid-checksum).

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
| `i2cslave` | **Partly.** No catches. Address and R/W flips missed, data flips silently accepted (pointer flips moved the writes), ACK flips no effect, all as predicted. The START flip was missed as predicted, but the STOP flip had no effect, not missed or cut short. | **Partly.** 11 of 21 holds lost or cut the write (8 missed, 3 delivered only the first byte), just over half. Six more changed a byte. Four had no effect: three at ACKs and one at the STOP. |
| `lin` | **Not met.** 68/77 (88.3%) caught, below 90%. The eight sync data flips were predicted caught and read as no effect under the registered error list. Flip 76, the checksum's second stop bit, was silently accepted, though every stop flip was predicted caught. | **Partly.** 38/46 caught. The eight sync data holds cover the mid-bit sample but read as no effect, for the same reason. |
| `dmx` | **Met.** All 38 data flips silently accepted, all 10 stops caught, four starts caught and one silently accepted. | **Met.** All 18 data holds silently accepted. All five start holds and three stop holds were caught. |

## Surprises

### FPGA-CAN rejected frames with one late falling edge

Round 1's OpenCores controller had no effect from 27 of 28 holds. This
core caught 14 of the same 28. All 14 caught holds delay a falling edge
(recessive to dominant): positions 0, 4, 7, 12, 20, 26, 29, 35, 37, 43,
47, 52, 55 and 59. All 14 holds with no effect delay a rising edge. For
[hold 35](../scorecard/results2/fpgacan/hold-035.json) the core delivered
nothing and sent no ACK. The follow-up was delivered and acknowledged.

A [standalone test](../test/third_party/fpga-can/repro/) of the unmodified
core, with no chip, firmware or injector, shows why. In
[can_level_bit.v](../test/third_party/fpga-can/can_level_bit.v#L78-L82),
a falling edge during the PTS segment lengthens PBS1 by the full phase
error (`adjust_c_PBS1 <= default_c_PBS1_e + cnt`). The core samples at the
start of PBS1, so the change comes after the sample it should have moved.
For hold 35 the trace shows the sample for bit 36 landing inside bit 37.
Rising edges are not used for resynchronisation, which fits the 14
rising-edge holds having no effect.

The start-of-frame hold is not particular to this core. Any CAN receiver
synchronises fully on that edge, and round 1's controller failed there too.
The [defects section](#defects) covers the other 13.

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
checksum and then adds the carry. A result ending in `FF` is valid, and
here it does. In this ones'-complement arithmetic `FF` acts as zero, so an
extra `FF` leaves a valid frame valid. A
[standalone check](../test/third_party/sigrok-lin/repro/) confirms that the
decoder accepts an extra `00` or `FF` and rejects an extra `FE`. A real LIN
node knows the length for each identifier, so it would not take five data
bytes. This is a limit of the decoder's length inference and the checksum,
not a defect.

### i2cSlave ignored a flipped STOP

The STOP flip keeps SDA low for one more bit time after the firmware
releases it. SCL is still high when SDA rises, so the slave sees a STOP,
just later. It had already written both bytes at their ACKs, so it
delivered the full write.

## Defects

One, in FPGA-CAN: it does not follow CAN's resynchronisation rule. It was
**reported upstream in 2022** and rediscovered here. All of this is RTL
simulation of the pinned version (`49e4413d`).

- **The rule.** A receiver may move its sample point by the phase error,
  but never by more than the synchronisation jump width (SJW), and it does
  so in the bit where the edge arrives.
- **The core.** It has no SJW and corrects by the whole error, after the
  sample. It also ignores a falling edge in the four clocks after its
  sample point.
- **The effect.** One falling edge 10 clocks late (25% of a bit) loses the
  frame. Round 1's OpenCores controller, at the same bit time and sample
  point with the largest SJW CAN 2.0 allows, takes the same edge until it
  is 29 clocks late. At the proportions in the core's own README the limit
  is 12 clocks, so this does not hinge on the settings used here.
- **What it does not show.** The core failed safely: it sent no ACK,
  delivered no wrong data and took the next frame. The scorecard's 60%
  hold is not a legal frame. The test does not show a failure within CAN's
  clock tolerance at this core's settings. It loses its first frame at a
  1.6% offset between the two clocks. With the segments it was given
  (PBS1 4, PBS2 6) the usual formula allows about 0.8% between two nodes.
  With other segments at the same bit time and sample point it allows
  about 2%, and the OpenCores controller at SJW 4 takes 2.5%. At round 1's
  SJW 1 that controller takes 0.75%. The review calls the lost frame a
  legal one. That holds only for the wider segments.
- **Upstream.** In a comment on [issue
  1](https://github.com/WangXuan95/FPGA-CAN/issues/1), dated 2022-08-28, a
  user asked whether the adjustment should be limited by the SJW. The
  author replied that leaving PTS on time handles it and that their
  simulation tolerated up to 2%. The issue is closed. The pinned version
  has no limit. Nothing was posted upstream.

`test/third_party/fpga-can/repro/run.sh` repeats the test and exits
non-zero on any unexpected result. No other receiver showed a defect.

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
  FPGA-CAN's 14 lost holds are also lost at its README's proportions.
- LIN and DMX512 are judged by sigrok's decoders, as SBUS was in round 1.
  A LIN node that knows its frame lengths, or a DMX512 receiver, may
  behave differently.
- The SPI and I2C cores have no error outputs, so they cannot catch a
  fault. Their rows say what they deliver, not how well they detect.
- These frames and faults describe specific behaviour. They cannot rank
  the receivers in general.

## Deviation log

All were made on 2026-12-21. Numbers 1 to 10 came before the full sweep,
11 to 13 after the review. Deviations 6 and 11 concern what counts as a
LIN error, and 7 changes which cells count. Deviations 7 and 8 followed
outcomes seen in the smoke run, whose records were deleted, so they rest
on this log alone.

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
11. **LIN sync message.** The pre-registration lists the LIN errors that
    count: UART frame errors, identifier parity, checksum and the
    decoder's "Error" state. The bench also counted "Sync is not 0x55",
    which is none of these. The review found this. It decided 16 cells,
    flips 1 to 8 and holds 1 to 8. The classifier now follows the list and
    LIN was rerun in full. The old counts were 76 of 77 flips and 46 of 46
    holds caught. The new ones are 68 of 77 and 38 of 46, with the 16 cells
    as no effect. The other evidence in the records is identical. The
    pre-registration's prediction expected sync flips to be caught, so its
    list and its prediction do not agree. The list decides.
12. **FPGA-CAN.** The first version of this report called the lost holds a
    design limit and said no upstream issue mentioned the jump width. The
    review reproduced the behaviour on the core alone and found the 2022
    comment. The table did not change.
13. **DMX512 core.** The pre-registration says the `freecores/dmx512`
    mirror is empty. It holds an archive with a Verilog receiver from
    Milkymist, which has no error outputs. It would not have qualified, but
    the reason given was wrong. The review also names a UART receiver with
    error outputs that was missed: `rxuart.v` in ZipCPU's `wbuart32`.
