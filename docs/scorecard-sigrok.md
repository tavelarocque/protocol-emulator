# sigrok decoders on damaged frames

Round 1 of the injector scorecard saved the pin waveforms of 585 faulted
frames (356 flips, 229 holds) on CAN, UART, I2C and low-speed USB. This
study replays them through sigrok's stock decoders, in libsigrokdecode
0.5.3, and records how each decoder reports each frame. No decoder crashed
or raised an exception. 244 frames got an error annotation and 18 decoded
exactly like the clean frame (in two of them, USB flips 96 and 97, the
fault never changed the wire). The other 323 decoded to different content
with no error. They fall in three groups that are kept apart everywhere
below. Group 1 (247): the protocol has no check (CRC or parity) that covers
the damaged bit, so a decoder has nothing to verify it against. Group 2 (74, all CAN): the protocol has a
check (CAN's CRC-15 or stuffing) that the decoder does not claim to verify.
Group 3 (2, both UART): the decoder claims to verify the check. Both were
examined, and in both the decoder's own check read a level that met the
rule, as it would for any 8N1 receiver that samples at mid-bit. None of the
three groups is a decoder fault. An [independent
review](review-scorecard-sigrok.md) recounted every table and replayed
every capture with its own code. It changed no count.

A second batch, round 2's SPI and i2cSlave captures, is reported in
[its own section](#batch-2-round-2s-spi-and-i2cslave-captures) and is not
in these counts. Of its 109 damaged frames, 107 were silent misdecodes,
all in group 1 (neither protocol has a check), and 2 gave no change. No
decoder crashed and none printed an error.

The rules were fixed and committed first, in the
[pre-registration](scorecard-sigrok-prereg.md): the input conversion, the
decoders and their options, the four classes in their order, the regions
and groups, the controls and the predictions. Changes since are in the
[deviation log](#deviation-log). The runner is
[`scorecard/sigrok_replay.py`](../scorecard/sigrok_replay.py) and the
records are in [`scorecard/results-sigrok/`](../scorecard/results-sigrok/).

This says nothing against the clean-frame verdicts the project's census
takes from sigrok's decoders. Those rest on a decoder reading a clean frame
correctly. In this run every clean capture decoded to the clean content:
1,922 in the primary view and 510 in the bus view, including 941 follow-up
frames no decoder had read before. A decoder that does not check a CRC can
still read a clean frame correctly. The chip's CAN tests do not lean on
sigrok for the CRC: they compare the CRC field it prints with one computed
separately (`can_crc15` in [`test/sigrok.py`](../test/sigrok.py)).

## Method in brief

Each saved capture became a raw binary file, one sample per chip clock, and
`sigrok-cli -I binary` read it at the exact sample rate. The primary view
is the chip's own output: CAN's TXD pad, the UART line, I2C's SCL and the
chip's SDA pad, and USB's D+ and D- from the end of the SETUP token to 16
clocks after DATA0. Each run made three calls: the content classes, the
error classes and every class (kept, not used to classify). Each run got
one class, in this order:

1. **Crash or exception**: a non-zero exit, `Traceback` or a line starting
   `srd:` on stderr, or more than 60 s.
2. **Error annotation**: the error call printed at least one line.
3. **Silent misdecode**: no error line, and the content differs from the
   clean frame's. "Vanished" marks a run whose frame did not appear at all.
4. **No change**: no error line, and the same content as the clean frame.

The decoders were CAN (`can`), UART (`uart`, 8N1), I2C (`i2c`) and USB
(`usb_signalling` with `usb_packet`), at round 1's bus settings. The
command lines are in each record and in the pre-registration.

## Results

Primary view, all counted points.

| Decoder | Fault | Counted | Crash | Error | Silent misdecode | of which vanished | No change |
|---|---|---:|---:|---:|---:|---:|---:|
| CAN | flip | 68 | 0 | 7 | 61 | 0 | 0 |
| CAN | hold | 28 | 0 | 0 | 14 | 0 | 14 |
| UART | flip | 160 | 0 | 31 | 129 | 0 | 0 |
| UART | hold | 100 | 0 | 31 | 69 | 0 | 0 |
| I2C | flip | 29 | 0 | 0 | 28 | 0 | 1 |
| I2C | hold | 23 | 0 | 0 | 22 | 1 | 1 |
| USB | flip | 99 | 0 | 97 | 0 | 0 | 2 |
| USB | hold | 78 | 0 | 78 | 0 | 0 | 0 |
| All | flip | 356 | 0 | 135 | 218 | 0 | 3 |
| All | hold | 229 | 0 | 109 | 105 | 1 | 15 |

### Silent misdecodes by group

| Decoder | Fault | Group 1: no check in the protocol | Group 2: a check the decoder does not claim | Group 3: a check the decoder claims |
|---|---|---:|---:|---:|
| CAN | flip | 1 | 60 | 0 |
| CAN | hold | 0 | 14 | 0 |
| UART | flip | 128 | 0 | 1 |
| UART | hold | 68 | 0 | 1 |
| I2C | flip | 28 | 0 | 0 |
| I2C | hold | 22 | 0 | 0 |
| USB | flip | 0 | 0 | 0 |
| USB | hold | 0 | 0 | 0 |
| All | both | 247 | 74 | 2 |

### CAN

| Fault | Region (positions) | Group | Counted | Error | Silent misdecode | No change |
|---|---|---:|---:|---:|---:|---:|
| flip | SOF (0) | 2 | 1 | 0 | 1 | 0 |
| flip | identifier to CRC (1 to 61) | 2 | 61 | 2 | 59 | 0 |
| flip | delimiters and EOF (62, 64 to 67) | 3 | 5 | 5 | 0 | 0 |
| flip | ACK slot (63) | 1 | 1 | 0 | 1 | 0 |
| hold | SOF (0) | 2 | 1 | 0 | 1 | 0 |
| hold | identifier to CRC | 2 | 27 | 0 | 13 | 14 |

The decoder prints the CRC field but does not compute it, and it removes
stuff bits without checking them (pre-registration, region table). So a
flipped identifier, data or CRC bit decodes to a frame with different
fields and no warning. [Flip 20](../scorecard/results-sigrok/can/flip-020.json)
gives the data as `84 81 01` for `01 02 03`, since the flip also moves the
stuff bits. In
[flip 35](../scorecard/results-sigrok/can/flip-035.json) data byte 1 reads
`0x06` for `0x02`, and the CRC field still reads `0x1cb9`. Two flips raised
a warning through a form check: [flip 13](../scorecard/results-sigrok/can/flip-013.json)
(IDE, read as an extended frame, then ACK delimiter and EOF warnings) and
[flip 15](../scorecard/results-sigrok/can/flip-015.json) (DLC read as 11,
"Data length code (DLC) > 8 is not allowed"). Every flip of the CRC
delimiter, the ACK delimiter or an EOF bit raised its form warning. The
flipped ACK slot reads `ACK slot: ACK`, which is a valid frame.

The decoder has two more form checks inside positions 1 to 61: a DLC of at
most 8, which caught flip 15, and identifier bits that are not all
recessive. Neither rule was broken in any of the 74 group 2 runs.

Every hold that delays a rising edge (14) gave no change. Every hold that
delays a falling edge (14) gave a silent misdecode. The decoder
resynchronises on falling edges, so after the late edge it reads one bit
off: [hold 26](../scorecard/results-sigrok/can/hold-026.json) gives the
data as `02 04 06`.

### UART

| Fault | Region | Group | Counted | Error | Silent misdecode | No change |
|---|---|---:|---:|---:|---:|---:|
| flip | start | 3 | 16 | 15 | 1 | 0 |
| flip | data | 1 | 128 | 0 | 128 | 0 |
| flip | stop | 3 | 16 | 16 | 0 | 0 |
| hold | start | 3 | 16 | 15 | 1 | 0 |
| hold | data | 1 | 68 | 0 | 68 | 0 |
| hold | stop | 3 | 16 | 16 | 0 | 0 |

8N1 has no check on the data bits, so every data flip and every data hold
changed a byte with no warning. The decoder samples once at the middle of
each bit, before a held edge arrives. Every stop fault and 15 of 16 start
faults of each type gave "Frame error". The one start fault of each type
with no error is the last character's; see the group 3 examination below.

### I2C

| Fault | Region | Counted | Silent misdecode | of which vanished | No change |
|---|---|---:|---:|---:|---:|
| flip | START | 1 | 1 | 0 | 0 |
| flip | address and R/W | 8 | 8 | 0 | 0 |
| flip | ACK | 3 | 3 | 0 | 0 |
| flip | data | 16 | 16 | 0 | 0 |
| flip | STOP | 1 | 0 | 0 | 1 |
| hold | START | 1 | 1 | 1 | 0 |
| hold | address and R/W | 6 | 6 | 0 | 0 |
| hold | ACK | 2 | 2 | 0 | 0 |
| hold | data | 13 | 13 | 0 | 0 |
| hold | STOP | 1 | 0 | 0 | 1 |

All I2C regions are group 1: the protocol has no check, and the 0.5.3
decoder declares a warning class but never emits it. No I2C run got an
error annotation. A held data bit makes SDA change while SCL is high, which
the decoder reads as a repeated START (falling edges) or a STOP (rising
edges): [hold 12](../scorecard/results-sigrok/i2c/hold-012.json) reads
`Start repeat`, then a write to address `6B`. The held START (hold 0) loses
the whole transfer: SDA falls after SCL has fallen, so no START is seen and
nothing else is decoded.

### USB

| Fault | Region (positions) | Counted | Error | No change |
|---|---|---:|---:|---:|
| flip | SYNC (0 to 7) | 8 | 8 | 0 |
| flip | PID (8 to 15) | 8 | 8 | 0 |
| flip | data and CRC16 (16 to 95) | 80 | 80 | 0 |
| flip | EOP (96 to 98) | 3 | 1 | 2 |
| hold | SYNC | 7 | 7 | 0 |
| hold | PID | 4 | 4 | 0 |
| hold | data and CRC16 | 66 | 66 | 0 |
| hold | EOP | 1 | 1 | 0 |

Every USB region is group 3, and no USB run was a silent misdecode. The
errors were SYNC errors (15 runs, 3 of them also with a PID not in the
decoder's table), a PID not in the table alone (12), CRC16 errors (146) and
EOP errors (2). No run
raised a bit stuff error. The two flips with no change are the SE0 bits of
the EOP, where FSE0 masks the flipped signal and D+ and D- are identical to
the clean capture.

## Group 3 examination

Two silent misdecodes are in group 3: the flip and the hold of the last
UART character's start bit
([flip 150](../scorecard/results-sigrok/uart/flip-150.json),
[hold 150](../scorecard/results-sigrok/uart/hold-150.json)). For each, the
runner found the start and stop samples the decoder read (from its bit
annotations, each centred on its sample) and the level there.

| Run | Clean start sample | Decoder's start sample, level | Decoder's stop sample, level | Content | Verdict |
|---|---:|---|---|---|---|
| flip 150 | 6232 | 6272, low | 6632, high | `90` for `20` | check not violated |
| hold 150 | 6232 | 6256, low | 6616, high | `90` for `20` | check not violated |

The flip kept the line high through the start bit, so the decoder started
at the next falling edge, 40 clocks late. The hold made the start edge 24
clocks late, enough to put each data sample 4 clocks into the next bit.
Either way each sample read the next bit's level, so the space `20` read as
`90`, and the stop sample landed on the idle line, which is
high. The decoder's checks read a low start and a high stop, so no rule was
broken where it looked. No group 3 case was "check violated, no error
printed", so no reproduction or upstream search was needed.

## CAN runs whose input depends on more than the fault

The rule from the pre-registration was applied again to the records, with
no decoder involved. It gave the same runs:

- **Stopped by its own bit** (21 flips: 3, 6, 10, 11, 17, 18, 19, 25, 28,
  34, 36, 42, 45, 46, 49, 50, 51, 54, 56, 57, 58). The flipped bit was
  recessive, the chip read back a dominant bus and stopped sending. All 21
  are silent misdecodes in group 2. The decoder reads the recessive tail as
  ones. In 17 it reads on to the end of the frame, and the all-recessive
  tail passes every form check. In the other 4 (flips 3, 6, 10 and 11) the
  tail starts in the identifier, so it reads as a CAN FD frame with 64 data
  bytes, and the capture ends before any form check is made.
- **Receiver-influenced** (flip 12, the RTR bit). The chip stopped at bit
  43, after the receiver's error flag. It is a silent misdecode in group 2
  (`Remote transmission request: remote frame`). It then prints data bytes,
  which a remote frame does not have; see [below](#data-bytes-in-a-can-remote-frame).

These runs are classified like the others and kept in the counts. In every
UART and I2C run the chip's register matched the clean capture, and in
every USB run it matched through DATA0.

## Data bytes in a CAN remote frame

The review noticed this in flip 12. In libsigrokdecode 0.5.3 the `can`
decoder takes the number of data bytes from the DLC in a remote frame too,
though a CAN remote frame has no data field and the decoder's own comment
says so. It then reads the CRC and the end of the frame as data. A
[standalone check](../scorecard/sigrok_can_remote.py), with frames built
from the CAN specification and no chip, firmware or injector, shows it: a
remote frame with DLC 2 decodes with two data bytes and a wrong CRC value
and no error, while a data frame with DLC 2 and a remote frame with DLC 0
decode correctly.

This was reported upstream in 2022 ([pull request
86](https://github.com/sigrokproject/libsigrokdecode/pull/86)) and again in
2026 ([pull request
139](https://github.com/sigrokproject/libsigrokdecode/pull/139)), and
rediscovered here. Both were open on 2026-12-21. Nothing was posted
upstream. No count here changes: flip 12 is a silent misdecode either way.
The census's CAN tests send only data frames, for this reason.

## Controls

All controls passed. No protocol's counts are withheld.

- **Clean.** 1,922 primary runs (40 gate frames, 941 step-2 clean frames,
  941 follow-ups) and 510 bus-view runs: every one exited 0, wrote nothing
  to stderr, printed no error line and decoded to the clean content.
- **Null.** All 356 primary nulls and all 97 bus-view nulls gave "no
  change" with empty stderr.
- **Repeat.** The whole replay ran twice: 3,618 runs, three calls each.
  Every exit code, stderr and stdout matched byte for byte.
- **Decoders.** The five decoder sources had the pre-registered SHA-256
  hashes ([decoders.json](../scorecard/results-sigrok/decoders.json)).
  Tool versions are in [versions.json](../scorecard/results-sigrok/versions.json).

No run in either view wrote anything to stderr.

## Secondary view: the bus as the receiver saw it

The same decoders on the bus line (CAN) and the bus SDA (I2C), which carry
the receiver's acknowledge and error flags. The clean content has `ACK`
where the primary view has `NACK`. These counts are not part of the
primary counts or the predictions.

| Decoder | Fault | Counted | Crash | Error | Silent misdecode (group 1 / 2 / 3) | of which vanished | No change |
|---|---|---:|---:|---:|---|---:|---:|
| CAN bus | flip | 68 | 0 | 48 | 19 (0 / 19 / 0) | 0 | 1 |
| CAN bus | hold | 28 | 0 | 7 | 7 (0 / 7 / 0) | 0 | 14 |
| I2C bus | flip | 29 | 0 | 0 | 25 (25 / 0 / 0) | 0 | 4 |
| I2C bus | hold | 23 | 0 | 0 | 20 (20 / 0 / 0) | 1 | 3 |

On the CAN bus, the receiver's error flag follows most damaged frames. The
decoder reads its dominant bits mostly as a broken EOF or CRC delimiter, so
41 more flips and 7 more holds get an error than in the primary view. The
flipped ACK slot gives no change, since the receiver acknowledges in that
slot anyway. On the I2C bus the slave's ACK covers the ACK flips and holds,
so those five give no change.

## Predictions

Scored against the [pre-registered predictions](scorecard-sigrok-prereg.md#predictions).
No crash was predicted, and none happened.

| Decoder | Region | Fault | Prediction | Result |
|---|---|---|---|---|
| CAN | SOF to CRC (0 to 61) | flip | Changed in all 62; silent misdecode in at least 70%, error in the rest; the 21 truncated frames pass every form check; group 2 | **Class met, mechanism partly.** All 62 changed: 60 silent misdecodes (96.8%), 2 errors. All 21 truncated frames were silent misdecodes. All in group 2. But only 17 of the 21 passed the form checks; in flips 3, 6, 10 and 11 the capture ends before any is made. |
| CAN | SOF to CRC | hold, rising (14) | No change | **Met.** 14 of 14. |
| CAN | SOF to CRC | hold, falling (14) | Changed in all; silent misdecode in at least 10; group 2 | **Met.** 14 of 14 silent misdecodes, group 2. The one-bit offset is visible in the content (hold 26), but was not checked bit by bit in every run. |
| CAN | CRC delimiter, ACK delimiter, EOF (62, 64 to 67) | flip | Error in all 5 | **Met.** 5 of 5. |
| CAN | ACK slot (63) | flip | Silent misdecode, `ACK slot: ACK`, group 1 | **Met.** |
| UART | data | flip (128) | Silent misdecode in all, group 1 | **Met.** 128 of 128. |
| UART | data | hold (68) | Silent misdecode in all, group 1 | **Met.** 68 of 68. |
| UART | stop | flip and hold (16 each) | Error in all (`Frame error`) | **Met.** 16 of 16 of each, all `Frame error`. |
| UART | start | flip and hold (16 each) | Error in at least 14; the last character's start a silent misdecode, group 3, check not violated | **Met.** 15 errors of each; position 150 a silent misdecode in group 3, check not violated, for both. |
| I2C | START (0) | flip | Silent misdecode; START seen 19 clocks late, after the first SCL rise | **Met.** START at sample 216, not 197; the first SCL rise is at 212. |
| I2C | START | hold | Silent misdecode (vanished) | **Met.** |
| I2C | address, R/W (1 to 8) | flip (8), hold (6) | Silent misdecode in all | **Met.** 8 of 8 and 6 of 6. |
| I2C | ACK (9, 18, 27) | flip (3) | Silent misdecode in all (`ACK` for `NACK`) | **Met.** 3 of 3. |
| I2C | ACK | hold (2) | Silent misdecode in both: `ACK`, a STOP 4 clocks into SCL high, later bytes vanish | **Met.** Both read `ACK` then `Stop`, 4 clocks after the SCL rise, and nothing after. |
| I2C | data | flip (16) | Silent misdecode in all | **Met.** 16 of 16. |
| I2C | data | hold (13) | Silent misdecode in all: the wrong bit, then a repeated START or a STOP in mid-byte | **Class met, mechanism partly.** 13 of 13 silent misdecodes. 11 show a repeated START or a STOP. Holds 17 and 26, the last data bit of each byte, show only the wrong bit (`5B` for `5A`, `A4` for `A5`) and no START or STOP. |
| I2C | STOP (28) | flip and hold | No change | **Met.** |
| I2C | all | all | No error annotation; all silent misdecodes in group 1 | **Met.** |
| USB | SYNC to CRC16 (0 to 95) | flip (96) | Error in all 96 | **Met.** 96 of 96. |
| USB | SYNC to CRC16 | hold (77) | Error in at least 70; the rest no change | **Met.** 77 of 77. |
| USB | EOP SE0 (96, 97) | flip | No change | **Met.** Both. |
| USB | EOP J (98) | flip | Error (`EOP Error`) | **Met.** |
| USB | EOP J (98) | hold | No change: one more sample of SE0, then J | **Missed.** It gave `EOP Error`. When FSE0 ends, the rails follow VO, and the hold keeps VO at its old level for 5 clocks. So the line shows K for 5 samples after the SE0, not a longer SE0, and the decoder's sample there reads K. |

One prediction missed (USB hold 98). Two were met for their class but only
partly for their mechanism (CAN flips 3, 6, 10 and 11, and I2C data holds 17
and 26).

I2C has no CRC or parity, but some of its holds leave a trace that a
stricter decoder could flag: a STOP or a repeated START that cuts a byte
short. This happens in 11 data holds and 2 ACK holds here, and in 12 and 3
in batch 2. The 0.5.3 decoder has no rule for it and does not claim one.

## Batch 2: round 2's SPI and i2cSlave captures

Batch 2's rules were fixed in the [deviation log](#deviation-log) (entry
5) and committed alone before any decoder read a faulted round 2 capture.
Its counts are kept apart from batch 1's. Only two of round 2's receivers
went in: the SPI slave's captures and the i2cSlave's. Round 2's `ueuart`
and `fpgacan` captures were checked against batch 1's UART and CAN with
Python and no decoder. The chip's pad matched in the clean, armed and
follow-up captures of all 420 UART points and 163 of 164 CAN points. CAN
flip 12 differs because FPGA-CAN sends no error flag, so the chip sent the
whole frame. Both were left out, as planned, with `u16550` (round 1's SBUS
stream), LIN and DMX512. [`check_inputs.py`](../scorecard/check_inputs.py)
repeats these comparisons, and also finds the 16550's pad identical to round
1's SBUS in all 200 points.

The decoders were `spi` (mode 0, 8-bit words, MSB first, CS# active low)
on SCK, the chip's MOSI pad and CS#, and `i2c` on SCL and the chip's SDA
pad. Neither protocol has a check, so every region is group 1. The `spi`
decoder's only warning cannot fire when CS# is given, and the `i2c`
decoder never emits its warning.

| Decoder | Fault | Counted | Crash | Error | Silent misdecode (all group 1) | of which vanished | No change |
|---|---|---:|---:|---:|---:|---:|---:|
| SPI | flip | 31 | 0 | 0 | 31 | 0 | 0 |
| SPI | hold | 19 | 0 | 0 | 19 | 0 | 0 |
| i2cSlave | flip | 38 | 0 | 0 | 37 | 0 | 1 |
| i2cSlave | hold | 21 | 0 | 0 | 20 | 1 | 1 |

| Decoder | Fault | START | Address and R/W | ACK | Data | STOP |
|---|---|---|---|---|---|---|
| i2cSlave | flip | 1 silent | 8 silent | 4 silent | 24 silent | 1 no change |
| i2cSlave | hold | 1 silent (vanished) | 2 silent | 3 silent | 14 silent | 1 no change |

Every SPI flip and hold changed exactly one bit of one byte, in its data
word and in the transfer text. A hold moves the MOSI edge to 4 clocks
after the SCK rise, so the decoder reads the old level:
[hold 2](../scorecard/results-sigrok/spi/hold-002.json) reads `7A` for
`5A`, as round 2's SPI slave delivered.

The i2cSlave rows behave like batch 1's I2C. A flipped ACK reads `ACK`.
A held data edge lands 8 clocks into SCL high and reads as a repeated
START or a STOP, except on the last bit of a byte
([hold 26](../scorecard/results-sigrok/i2cslave/hold-026.json) reads
`5B` for `5A` and nothing else). The START flip moves START to sample
234, after the first SCL rise, and the address reads as `Read`,
`Address read: 78`.

**Controls.** All passed. Clean: 376 primary runs (20 gate frames, 178
step-2 clean frames, 178 follow-ups) and 204 bus-view runs, all exit 0,
empty stderr, no error line, clean content. Null: all 69 primary and 38
bus-view nulls gave no change. Repeat: two passes of 855 runs matched byte
for byte. No run wrote to stderr. In every run the chip's register and
clock lines matched the clean capture, so no run depended on the
receiver.

**Secondary view.** The i2cSlave bus (SCL and the bus SDA), reported here
only.

| Decoder | Fault | Counted | Crash | Error | Silent misdecode (all group 1) | of which vanished | No change |
|---|---|---:|---:|---:|---:|---:|---:|
| i2cSlave bus | flip | 38 | 0 | 0 | 33 | 0 | 5 |
| i2cSlave bus | hold | 21 | 0 | 0 | 17 | 1 | 4 |

The slave's own ACK covers the four ACK flips and the three ACK holds, so
they give no change on the bus. In
[flip 8](../scorecard/results-sigrok/i2cslave-bus/flip-008.json) (R/W
flipped to read) the bus view reads the slave's first read byte as `FF`:
the slave sends register 2, which nothing has written or reset, and the
bench records its undefined bits as high. The review confirmed this by
[simulating the core alone](review-scorecard-sigrok.md#i2cslave-flip-8-confirmed).

**Predictions.** All met.

| Decoder | Region | Fault | Result |
|---|---|---|---|
| SPI | data | flip (31) | **Met.** 31 silent misdecodes, group 1, each one bit of one byte. |
| SPI | data | hold (19) | **Met.** 19 silent misdecodes, group 1, each one bit of one byte. |
| SPI | all | both | **Met.** No error annotation. |
| i2cSlave | START | flip | **Met.** START at sample 234, not 198; `Read`, `Address read: 78`. |
| i2cSlave | START | hold | **Met.** Vanished. |
| i2cSlave | address, R/W | flip (8), hold (2) | **Met.** All silent misdecodes; the two holds show the wrong bit only. |
| i2cSlave | ACK | flip (4) | **Met.** All read `ACK`; none added a STOP (each STOP is at sample 1586, as in the clean frame). |
| i2cSlave | ACK | hold (3) | **Met.** All read `ACK`, then a STOP 8 clocks after the SCL rise, and nothing after. |
| i2cSlave | data | flip (24) | **Met.** 24 silent misdecodes, one wrong bit each. |
| i2cSlave | data | hold (14) | **Met.** 14 silent misdecodes. Seven repeated STARTs (10, 19, 21, 24, 29, 31, 34) and five STOPs (20, 22, 25, 30, 33); holds 26 and 35 show the wrong bit only. |
| i2cSlave | STOP | flip and hold | **Met.** No change. |
| i2cSlave | all | both | **Met.** No error annotation; all group 1. |

## Reproduce

From `scorecard/`, with Python 3 only, re-audit the saved records and print
the tables above. The audit re-converts every capture from round 1's
records, checks each input's SHA-256, and derives every class, label,
examination and control again from the saved output.

```sh
python3 sigrok_replay.py --audit --summary
python3 sigrok_replay.py --audit --batch 2 --summary
python3 check_inputs.py            # what batch 2 repeats of round 1, and its line relations
```

The records are about 25 MB in a checkout and about 0.4 MB in a clone,
since most of them repeat.

To replay from scratch you need sigrok-cli 0.7.2 and libsigrokdecode 0.5.3
(the run used Homebrew's). The runner checks the decoder hashes first and
stops if any differs. It replaces the records in `results-sigrok/`. Both
passes took 83 s with 6 workers for batch 1 and 20 s for batch 2.

```sh
python3 sigrok_replay.py --jobs 6
python3 sigrok_replay.py --batch 2 --jobs 6
python3 sigrok_replay.py --audit
python3 sigrok_replay.py --audit --batch 2
```

## What this does not show

The pre-registration lists the limits. In short: only these decoders, at
these options, in libsigrokdecode 0.5.3; only one-pin digital faults in
whole chip clocks, sampled once per chip clock; RTL simulation, not
silicon. It does not rank the decoders. A decoder that does not check a CRC
is still a useful way to read frames.

## Deviation log

1. **2026-12-21, group 3 examination, made mechanical.** Written into the
   runner and committed before any decoder read a faulted capture. The
   pre-registration says to give the sample each claimed check read and
   the level there. The runner does it this way. CAN: the CRC delimiter,
   the ACK delimiter, or the seven bits before the EOF annotation, each at
   its bit annotation's start plus 30 samples (the 75% point). UART: the
   start and stop samples (annotation start plus 20) of every frame the
   decoder started anywhere but a clean frame's start. USB, whose checks
   cover many bits: SYNC, the PID table, whole bytes with a matching
   CRC16, and an EOP ending, recomputed from `usb_signalling`'s bit
   annotations of each packet. A third verdict, "check not read", was
   added for a check whose field the decoder never reached. It did not
   occur.
2. **2026-12-21, vanished frames, the text tests.** Fixed in the runner
   before any faulted capture was decoded. CAN: no text starting
   `Identifier: ` (the IDE text also contains "Identifier", but it cannot
   appear without an identifier). USB: sigrok-cli's output does not name
   the annotation class, so a packet text is a content line that is not a
   field text (`SYNC: `, `PID: `, `Databyte: `, `CRC16: ` and the other
   field prefixes).
3. **2026-12-21, record layout.** Decided before any faulted capture was
   decoded. Each point's file (`flip-NNN.json`, `hold-NNN.json`,
   `null-NNN.json`) holds its armed run and, as its controls, its own clean
   and follow-up runs. Gate frames are in `gate-NN.json`. Each view's
   sample rate, channels and commands are in `view.json` and again in each
   record. No rule changed.
4. **2026-12-21 (2026-12-22 UTC), tool versions written again.** After the run, outcomes
   seen. The first `versions.json` recorded OCaml as null because the opam
   environment was not loaded. It was written again with it loaded. No
   decoder or outcome is affected.
5. **2026-12-21, batch 2: round 2's SPI and i2cSlave captures.** Written
   and committed alone, before any decoder read a faulted round 2 capture.
   It fixes batch 2's rules, as the pre-registration requires. Batch 2 is
   reported in its own section and never added to batch 1's counts.

   *Condition.* Round 2's review has passed and its corrections are
   committed (branch `v29-scorecard2-claude` at `527ea0b`). That branch
   was merged here for its records, `scorecard/results2/`.

   *What goes in.* Only the SPI slave's captures (`spi`) and the
   i2cSlave's (`i2cslave`). Left out:

   - `u16550`: round 1's SBUS stream with the same faults, already judged
     by sigrok's `uart` and `sbus_futaba` decoders in round 1.
   - `ueuart` and `fpgacan`: the same frames, positions and faults as
     round 1's UART and CAN captures in batch 1. Checked with Python, no
     decoder: the plans and settings are identical, and the chip's pad
     (bit 8), aligned at its first edge, is identical in the clean, armed
     and follow-up captures of all 420 `ueuart` points and of 163 of the
     164 `fpgacan` points. The one that differs is CAN flip 12 (RTR). In
     round 1 the chip stopped at bit 43, after the OpenCores receiver's
     error flag. FPGA-CAN sends no error flags, so in round 2 the chip sent
     the whole frame with the flipped bit. That run is still left out.
   - LIN and DMX512: already judged by sigrok's decoders in round 2.

   *Points.* Counted points are reachable, and have an edge for holds.

   | Protocol | Flips | Holds | Nulls | All points | Not counted in round 2 |
   |---|---:|---:|---:|---:|---|
   | SPI | 31 | 19 | 31 | 81 | position 0 unreachable (K = 0); 13 holds with no edge |
   | i2cSlave | 38 | 21 | 38 | 97 | 17 holds with no edge |

   Every capture's wire record starts at clock 0 and ends inside the
   capture. The clean captures are the 10 gate frames and the step-2 clean
   frame of each point (SPI 91, i2cSlave 107). The follow-ups (81, 97) are
   clean controls too.

   *Input conversion.* As batch 1: one byte per chip clock, channel i in
   bit i, the whole capture, 10 MHz, `-I binary`.

   | Protocol | N | Channel 0 | Channel 1 | Channel 2 |
   |---|---:|---|---|---|
   | SPI | 3 | SCK (bit 1) | MOSI, the chip's pad (bit 8) | CS# (bit 2) |
   | i2cSlave | 2 | SCL (bit 1) | the chip's SDA pad (bit 8, 1 = released) | |

   The SPI record has both lines the decoder needs: the clock and chip
   select. MOSI on the line (bit 0) equals the pad in every SPI capture.
   MISO is not recorded and not judged. SCL is the chip's alone; the
   i2cSlave core has no SCL output.

   On i2cSlave, the bus SDA (bit 0) is the pad AND NOT the slave's pull
   (bit 2) in every capture but one: flip 8's armed capture, where R/W
   flipped makes the slave send read data. There, at 17 saved changes from
   clock 550 to 836, the pad is 0 and the bus bit reads high with the
   slave's pull bit 0. The pad is still the chip's own output: in
   open-drain mode its output enable is the inverse of the pad
   (`src/protocol_emulator.v`, `uio_oe` from `inj_pads` and
   `cfg_pin_modes`), and the chip's register matches the clean capture.
   The slave's register file has no reset and register 2 is never written
   (`registerInterface.v`, 87-109), so its read data can be undefined in
   simulation. The bench records an undefined SDA as high and the pull bit
   as 0 (`scorecard.v`: `sda === 1'b0`, `sdaOut === 1'b0`). That fits the
   record; it was not checked by a new simulation. The primary view uses
   the pad, as batch 1 does.

   Left out of the input: SPI's line copy of MOSI (bit 0, equal to the
   pad); i2cSlave's bus SDA (bit 0) and the slave's pull (bit 2), which
   carry the slave's ACK and read data. The bus SDA is used only in a
   secondary view, `i2cslave-bus` (SCL bit 1, SDA bit 0), reported in its
   own table and not in the counts or the predictions, as in batch 1.

   *The receiver's answers.* Checked with Python, no decoder: in every SPI
   and i2cSlave run the chip's register (bit 9) and its clock lines (SCK
   and CS#; SCL) match the clean capture, aligned at the origin round 2's
   `verify.py` uses (SPI: half an SCK period before the first SCK rise;
   i2cSlave: the first register edge). No run is receiver-influenced.

   *Decoders and command lines.* Stock decoders in libsigrokdecode 0.5.3,
   as batch 1. `spi/pd.py` has SHA-256
   `57d988e806614821d8aff561eca2f723f8a789e3b334755e8e97471e47bb212d`;
   `i2c/pd.py` is batch 1's. The runner checks both and stops if either
   differs. Each run makes the same three calls as batch 1:

   ```sh
   sigrok-cli -i IN -I binary:numchannels=N:samplerate=10000000 -P STACK -A CLASSES --protocol-decoder-samplenum
   ```

   | Protocol | STACK | Content `-A` | Error `-A` | Full `-A` |
   |---|---|---|---|---|
   | SPI | `spi:clk=0:mosi=1:cs=2:cs_polarity=active-low:cpol=0:cpha=0:bitorder=msb-first:wordsize=8` | `spi=mosi-data:mosi-transfer` | `spi=warnings` | `spi` |
   | i2cSlave | `i2c:scl=0:sda=1:address_format=shifted` | as batch 1's I2C | `i2c=warnings` | `i2c` |

   SPI mode 0 and the 8-bit words follow round 2's configuration.

   *Error classes.* SPI: `warnings` (class 4, declared at line 110). Its
   only text is "CS# was deasserted during this data word!" (265-266). It
   needs `cs_was_deasserted`, which is set at a word's first bit (212-213);
   with CS# given, bits are taken only while CS# is asserted (295-296), so
   this class cannot occur here. A CS# change drops a partial word without
   a warning (292). I2C: `warnings`, which 0.5.3 never emits, as in batch 1.

   *Classes, content and vanished frames.* The same four classes in the
   same order. Decoded content is the ordered list of texts from the
   content call. The clean content, the same in all clean captures decoded
   before this entry (SPI 91 of 91, i2cSlave 107 of 107 in each view):

   | Protocol | Clean content |
   |---|---|
   | SPI | `5A`, `A5`, `3C`, `C3`, `5A A5 3C C3` |
   | i2cSlave | `Start`, `Write`, `Address write: 3C`, `NACK`, `Data write: 00`, `NACK`, `Data write: 5A`, `NACK`, `Data write: A5`, `NACK`, `Stop` |
   | i2cSlave, bus view | the same with `ACK` for each `NACK` |

   A frame has vanished when there is no error line and the content call
   prints no data word (SPI: no two-digit text) or no `Address` text
   (i2cSlave).

   *Regions and checks.* Line numbers are in the 0.5.3 sources.

   | Protocol | Region (positions) | Check in the protocol | The decoder claims to verify it | Group |
   |---|---|---|---|---|
   | SPI | data bits of the 4 bytes (0 to 31) | none | not applicable; it samples MOSI on each SCK rise (304) and checks nothing | 1 |
   | i2cSlave | START (0), address and R/W (1 to 8), ACK (9, 18, 27, 36), data (10 to 17, 19 to 26, 28 to 35), STOP (37) | none | not applicable; no warning is ever emitted (93, 98) | 1 |

   Every batch 2 region is group 1, so a group 3 examination is not
   expected. If one is needed, it is batch 1's.

   *Timing, from the clean records (no decoder).* SPI: MOSI is set at the
   bit's start and SCK rises 20 clocks later, high for 20. A hold (24
   clocks) moves the MOSI edge to 4 clocks after that rise. i2cSlave: SDA
   is set 14 clocks before SCL rises; SCL is high for 20 clocks (22 at the
   ACKs). A hold (22 clocks) moves the SDA edge to 8 clocks into SCL high.
   START: SDA falls at clock 198 with SCL high, SCL falls at 212 and rises
   at 228. A START flip (36 clocks) moves the fall to 234, 6 clocks into
   that first SCL high; a START hold moves it to 220, with SCL low. An ACK
   flip ends on the clock where SCL falls. A data flip ends 2 clocks after
   SCL falls. STOP: SCL rises at 1566 and SDA rises at 1586. Holds delay
   rising edges at SPI 1, 3, 6, 8, 10, 13, 15, 18, 24, 30 and falling
   edges at 2, 5, 7, 9, 11, 14, 16, 22, 26; at i2cSlave rising 2, 9, 18,
   20, 22, 25, 27, 30, 33, 35, 37 and falling 0, 6, 10, 19, 21, 24, 26, 29,
   31, 34.

   *Predictions.* Not pass marks. No crash is predicted.

   | Decoder | Region | Flip | Hold |
   |---|---|---|---|
   | SPI | data (31 flips, 19 holds) | Silent misdecode in all 31, group 1: one bit of one byte changes, in its data word and in the transfer. | Silent misdecode in all 19, group 1: the decoder reads MOSI at the SCK rise, 4 clocks before the late edge, so it reads the old level. One bit of one byte changes. |
   | SPI | all | No error annotation; the decoder cannot print one here. | Same. |
   | i2cSlave | START (0) | Silent misdecode: START is seen 36 clocks late, after the first SCL rise, so the address byte loses its first bit (`Read`, `Address read: 78`). | Silent misdecode (vanished): SDA falls after SCL has fallen, so no START is seen. |
   | i2cSlave | address, R/W (1 to 8) | Silent misdecode in all 8. | Silent misdecode in both (2, 6): the wrong bit only, since the decoder does not watch for START or STOP while reading an address (259-261). |
   | i2cSlave | ACK (9, 18, 27, 36) | Silent misdecode in all 4 (`ACK` for `NACK`), with no STOP, since the flip ends as SCL falls. | Silent misdecode in all 3 (9, 18, 27): `ACK`, then a STOP 8 clocks into SCL high, and the later bytes vanish. |
   | i2cSlave | data (24 flips, 14 holds) | Silent misdecode in all 24: one wrong bit. | Silent misdecode in all 14. The 12 that are not the last bit of a byte add a repeated START (falling edges: 10, 19, 21, 24, 29, 31, 34) or a STOP (rising: 20, 22, 25, 30, 33) in mid-byte. Holds 26 and 35, the last bit of a byte, give the wrong bit only: the decoder is then reading the ACK and does not watch for START or STOP (276-278). |
   | i2cSlave | STOP (37) | No change (STOP 36 clocks later). | No change (STOP 22 clocks later). |
   | i2cSlave | all | No error annotation; all silent misdecodes in group 1. | Same. |

   *Controls.* As batch 1. Clean: every gate, step-2 and follow-up capture
   must exit 0 with empty stderr, no error line and the clean content.
   Null: every null run must give "no change" with empty stderr. Repeat:
   the whole batch 2 replay runs twice and must match byte for byte. A
   failed control is handled as the pre-registration says.

   *Records.* `scorecard/results-sigrok/spi/`, `i2cslave/` and
   `i2cslave-bus/`, laid out as batch 1's. The decoder hashes go in
   `decoders.json` (now six files) and the tool versions in
   `versions-batch2.json`. The runner is batch 1's
   `scorecard/sigrok_replay.py`, run with `--batch 2`.

   *Run before this entry.* Python over round 2's records, with no
   decoder: the point counts, the wire bounds, the line relations above
   and the one exception, the timing, the register and clock comparison,
   the hold edges, and the `ueuart` and `fpgacan` comparison with round 1.
   sigrok-cli on clean captures only: the 10 gate frames and the step-2
   clean frame of every SPI and i2cSlave point, in the primary and bus
   views, with the three calls above. Reading `spi/pd.py` and its hash,
   and `registerInterface.v`, `serialInterface.v`, `scorecard/scorecard.v`
   and `src/protocol_emulator.v` for the SDA question.
6. **2026-12-21, after the independent review.** All outcomes seen. No
   record, count, class or group changed. The text was corrected where it
   said more than the evidence: the four truncated CAN frames that reach no
   form check, whose prediction is now scored "class met, mechanism
   partly"; "no decoder could tell", which was too strong for I2C; and the
   examples of CAN flip 20 and UART hold 150. The CAN remote frame section
   and `check_inputs.py` were added. `--audit` now also exits non-zero if a
   control fails; before, it only printed the failure, and none failed.

   *What entry 5 should have said.* It was written after batch 1's outcomes
   were known. The pre-registration planned batch 2 as round 2's 16550,
   SPI, CAN and I2C captures, and entry 5 narrows that to SPI and i2cSlave.
   The choice did not follow from outcomes: the inputs left out are
   identical to ones already decoded, by batch 1 or by round 1, except
   `fpgacan` flip 12, which no decoder had read when it was left out.
