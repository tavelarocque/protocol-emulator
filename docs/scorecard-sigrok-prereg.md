# sigrok decoders on damaged frames: pre-registration

Written and committed before any decoder has read a faulted capture.
Nothing below may change after this commit except through the deviation
log in `docs/scorecard-sigrok.md`, which records each change, when it was
made and why. Results that disagree with the predictions are reported as
they come out. The section "Run before this commit" lists everything that
was run to write this file.

## The question

Round 1 of the injector scorecard ([pre-registration](scorecard-prereg.md),
[results](scorecard.md)) sent one frame per protocol to a third-party
receiver. v2.6's output injector flipped or delayed one bit at a time. The
pin waveforms of every point were saved, null controls included.

This study replays those saved waveforms through sigrok-cli. For each
damaged frame it records what the stock sigrok protocol decoder reports:
an error or warning, different content without a warning, the same content
as the clean frame, or a crash.

The question is how each decoder reports a damaged frame. It is not whether
the decoders are good. A decoder is a display tool. Many of the checks a
receiver makes are not its job, and the classes below separate damage that
no decoder could see from damage a decoder claims to check.

## What this does not judge

The project's census uses sigrok decoders as outside judges of undamaged
frames from the chip. This study says nothing against those verdicts. They
rest on the decoder reading a clean frame correctly. Every clean capture
decoded so far read correctly (981 of 981, before this commit). A decoder
that misses damage it was never built to check can still read a clean frame
correctly.

## History

An earlier delegate run of this task, on another provider, was stopped by
that provider's content filter before it committed anything. Nothing from
that run is used here.

## Inputs

### Points

Round 1's records for CAN, UART, I2C and low-speed USB, in
`scorecard/results/<receiver>/`, as committed at the base of this branch.
Round 1's own audit (`python verify.py --full --receivers can uart i2c usb`
from `scorecard/`) passes on them. Every point has a usable saved capture:
each record holds the clean frame, the armed frame and the follow-up, each
with a wire record that starts at clock 0 and ends before the capture's
last clock. Counted points (reachable, and with an edge for holds):

| Protocol | Flips | Holds | Nulls | All points | Not counted in round 1 |
|---|---:|---:|---:|---:|---|
| CAN | 68 | 28 | 68 | 164 | flips and nulls at 68 to 71 unreachable; 44 holds with no edge |
| UART | 160 | 100 | 160 | 420 | 60 holds with no edge |
| I2C | 29 | 23 | 29 | 81 | 6 holds with no edge |
| USB | 99 | 78 | 99 | 276 | 21 holds with no edge |
| Total | 356 | 229 | 356 | 941 | |

The clean captures are the 10 gate frames per protocol and the step-2 clean
frame of each point: 40 + 941 = 981. The follow-up frames (941) are clean
too and are used as a control in stage 2.

### From a capture to sigrok-cli input

A wire record lists changes of a packed sample, taken on every chip clock
(`scorecard/README.md`, "Reading a record"). Bit 9 is the chip's logical
pin, bit 8 the pad after the injector, bits 0 to 7 the lines listed below.

Each capture becomes one raw binary file: one byte per chip clock, channel
i in bit i, each level held from one saved change to the next. sigrok-cli
reads it with `-I binary`, with the sample rate given exactly. One sample
per chip clock is what the record holds, so nothing is resampled. Binary
input is used, not the VCD path of `test/sigrok.py`, because a VCD timescale
cannot state 12 MHz exactly (the VCD reader reports 12,048,192 Hz and warns
on stderr).

| Protocol | Sample rate | Channel 0 | Channel 1 | Span |
|---|---|---|---|---|
| CAN | 10 MHz (40 samples a bit) | the chip's TXD pad (bit 8) | | the whole capture |
| UART | 10 MHz (40 a bit) | the line (bit 0, equal to the pad in every capture) | | the whole capture |
| I2C | 10 MHz (SCL period 19 clocks) | SCL (bit 1) | the chip's SDA pad (bit 8, 1 = released) | the whole capture |
| USB | 12 MHz (8 a bit) | D+ (bit 0) | D- (bit 1) | see below |

USB span: from the end of the host's drive of the SETUP token (the first
falling edge of the host-drive bit, bit 2) to 16 clocks after the end of its
drive of DATA0 (the second falling edge). The line is idle J at both ends.
The device does not drive in this span in any capture (bit 3 is 0
throughout, checked for all 838 USB captures: clean, armed, follow-up
and gate). Its handshake starts 29
clocks or more after DATA0 ends, outside the span.

Left out of the decoder's input, and why:

- CAN: the bus (bit 0) and the receiver's TX (bit 1). The bus is the wired
  AND of the pad and the receiver's TX (checked in every capture), so it
  carries the receiver's acknowledge and error flags. It is used only in the
  secondary view below.
- UART: the receiver's frame and overrun error bits (bits 1 and 2), its
  outputs, not the line.
- I2C: the bus SDA (bit 0), which is the pad AND the slave's release
  (checked in every capture) and so carries the slave's ACK and, for the
  R/W flip, its read data. The slave's release bits and `addressed`. SCL is
  given as the bus SCL, which is the chip's SCL alone: the slave never pulls
  SCL low in any capture (bit 3 is 1 throughout).
- USB: the SETUP token, the device's handshake and everything after it,
  which differ from run to run because the device answered differently.
  The FSE0 and drive bits, which D+ and D- already reflect.
- SBUS: not part of this study (see "Not counted here").

### The receiver's answers on the line

A decoder's output could change because the receiver reacted differently,
not because the decoder read the damaged frame differently. The primary
view removes the receiver's answers where the record allows it: CAN and I2C
use the chip's own pad, USB stops before the device answers, and the UART
receiver never drives the line.

What is left is the chip's own output, which can still react to the bus.
This was checked before this commit by comparing the chip's logical
register (bit 9) in each armed capture with the clean capture of the same
point, aligned at the first register edge (no decoder involved):

- UART and I2C: identical in every run.
- USB: identical through DATA0 in every run (round 1's verifier also checks
  this).
- CAN: identical in 46 of 68 flips and all holds and nulls. In 21 flips
  (positions 3, 6, 10, 11, 17, 18, 19, 25, 28, 34, 36, 42, 45, 46, 49, 50,
  51, 54, 56, 57, 58) the flipped bit was recessive, the chip read back a
  dominant bus and stopped sending: its register has no edge after the start
  of the flipped bit. That is the transmitter's own response to the flipped
  bit, the same with or without the receiver, so the truncated frame is the
  damaged frame as sent. In one flip (position 12, the RTR bit, dominant)
  the chip stopped at bit 43, after the receiver's error flag that began in
  bit 39. That run's input depends on the receiver.

Rule, applied again mechanically in stage 2: a CAN run is "stopped by its
own bit" when the flipped bit is recessive in the clean frame and the armed
register has no edge after the flipped bit starts; any other register
difference marks the run "receiver-influenced". Such runs are classified
like the others, kept in the counts, and listed by name in the report.

### Secondary view

For CAN and I2C the bus as the receiver saw it (bit 0 in channel 0 for CAN,
bit 0 as SDA for I2C) is also replayed, with the same decoders, options and
classes. It is reported in its own table and never enters the primary
counts or the predictions. It shows what a probe on the real bus would show,
and how much of a difference the receiver's answers make. Its clean
baseline differs only in the acknowledge fields ("ACK slot: ACK", "ACK"
where the primary view has "NACK").

## Not counted here

- **SBUS, round 1.** Round 1's SBUS row was already judged by sigrok's
  `uart` decoder (even parity, 2 stop bits, inverted) with `sbus_futaba`
  stacked on it: round 1 reports 80 of 80 flips and 40 of 40 holds caught
  ([scorecard.md](scorecard.md)). That is round 1's result. It is not rerun
  and not counted here.
- **LIN and DMX512, round 2.** Round 2 of the scorecard, on its own branch
  and under review, already uses sigrok's LIN and DMX512 decoders. They are
  not counted here.
- **Second batch, planned.** Round 2's other frames (its 16550, SPI, CAN and
  I2C captures) may be added as a second batch, only after round 2's review
  has passed. The same rules apply: the same four classes in the same
  order, decoded content defined per decoder, the three detectability
  groups, the same controls and crash handling. Before any decoder reads a
  faulted round 2 capture, an entry in the deviation log fixes, for each
  added protocol, the input conversion, the decoder and command line, the
  error and content annotation classes, the region and check table with
  source lines, and the predictions. That entry is committed alone. The
  second batch is reported in its own section and never merged into the
  first batch's counts.

## Decoders and command lines

Stock decoders from libsigrokdecode 0.5.3 (Homebrew `libsigrokdecode`
0.5.3_2, with its embedded Python 3.15.0), run by sigrok-cli 0.7.2 (Homebrew
0.7.2) with libsigrok 0.5.2 (Homebrew 0.5.2_5). Nothing from
`test/extra_decoders/` is used. The decoder sources, under
`share/libsigrokdecode/decoders/` of that install, had these SHA-256 hashes
at this commit; stage 2 records them again and stops if any differs:

| File | SHA-256 |
|---|---|
| `can/pd.py` | `4cd5b39d4e9c4bbafa0c77d79025a5ce6d99d14306362bf94930be41a074e9ff` |
| `uart/pd.py` | `51a29d0e51f9af21a60bcee2d2fb66410c90e348010ab3ab44898bdc1e97da62` |
| `i2c/pd.py` | `bd28a545d42d61b2c82688d8a3c056d09af3c968890312159fbc01dc807ea6ba` |
| `usb_signalling/pd.py` | `91c38c1de1fb3bedaac5c22d380ce8ecdce88d0accba4a1abf19e33207b9f4a9` |
| `usb_packet/pd.py` | `0768f95149c6d6a0dbf36ca254bfb5c4f9800cccb0602a558d43bbff7cbbf72f` |

Each run calls sigrok-cli three times on the same input file, changing only
`-A`: once for the content classes, once for the error classes, once for
every class of every decoder in the stack (kept in the record, not used to
classify). The command, with `IN` the input file:

```sh
sigrok-cli -i IN -I binary:numchannels=N:samplerate=RATE -P STACK -A CLASSES --protocol-decoder-samplenum
```

| Protocol | N | RATE | STACK |
|---|---:|---:|---|
| CAN | 1 | 10000000 | `can:can_rx=0:nominal_bitrate=250000:fast_bitrate=250000:sample_point=75` |
| UART | 1 | 10000000 | `uart:rx=0:baudrate=250000:data_bits=8:parity=none:stop_bits=1.0:bit_order=lsb-first:format=hex` |
| I2C | 2 | 10000000 | `i2c:scl=0:sda=1:address_format=shifted` |
| USB | 2 | 12000000 | `usb_signalling:dp=0:dm=1:signalling=low-speed,usb_packet:signalling=low-speed` |

The options follow round 1's bus settings. CAN's sample point is set to
75%, round 1's receiver setting. `fast_bitrate` equals the nominal rate
because the bus is classic CAN, so a frame misread as CAN FD is still sampled
at the bus's rate. The `usb_packet` signalling option is not read by its
source; it is set only to make the command self-describing.

| Protocol | Content `-A` | Error `-A` | Full `-A` |
|---|---|---|---|
| CAN | `can=sof:eof:id:ext-id:full-id:ide:reserved-bit:rtr:srr:dlc:crc-sequence:crc-delimiter:ack-slot:ack-delimiter:data` | `can=warnings` | `can` |
| UART | `uart=rx-data` | `uart=rx-warnings:rx-parity-err:rx-break` | `uart` |
| I2C | `i2c=start:repeat-start:stop:ack:nack:address-read:address-write:data-read:data-write` | `i2c=warnings` | `i2c` |
| USB | `usb_packet=sync-ok:pid:framenum:addr:ep:crc5-ok:data:crc16-ok:packet-out:packet-in:packet-sof:packet-setup:packet-data0:packet-data1:packet-data2:packet-mdata:packet-ack:packet-nak:packet-stall:packet-nyet:packet-pre:packet-err:packet-split:packet-ping:packet-reserved` | `usb_signalling=error,usb_packet=sync-err:crc5-err:crc16-err:packet-invalid` | `usb_signalling,usb_packet` |

Each output line has the form `START-END INSTANCE: TEXT`. The text is
everything after the first `: `.

## Classes

Each run gets exactly one class, taken in this order:

1. **Crash or exception.** Any of the three calls exits non-zero, or writes
   `Traceback` or a line starting `srd:` to stderr, or runs longer than 60
   s. (sigrok-cli 0.7.2 exits 0 when a decoder raises; it reports the
   exception on stderr as `srd:` lines with a Python traceback, checked
   before this commit with an impossible option on a clean capture.) Any
   other stderr text is kept in the record and listed in the report; it is
   not a class. No clean run wrote anything to stderr.
2. **Error annotation.** The error call prints at least one line, anywhere
   in the decoded input. The error classes are exactly the error `-A` sets
   above:
   - CAN: `warnings` (class 16).
   - UART: `rx-warnings` (10), `rx-parity-err` (6), `rx-break` (14). With
     parity off, `rx-parity-err` cannot occur.
   - I2C: `warnings` (10). The 0.5.3 source declares it (lines 93, 98) but
     never emits it, so this class cannot occur for I2C.
   - USB: `usb_signalling` `error` (8: bit stuff error, EOP error);
     `usb_packet` `sync-err` (1), `crc5-err` (7), `crc16-err` (10),
     `packet-invalid` (28: a packet shorter than its fields, or a PID
     pattern not in the decoder's table).
3. **Silent misdecode.** No error line, and the decoded content differs
   from the clean content.
4. **No change.** No error line, and the decoded content equals the clean
   content.

**Decoded content** is the ordered list of texts from the content call,
without the sample numbers. Timing does not count: the same texts in the
same order at other sample numbers is "no change". The sample numbers are
kept in the record. The clean content, the same in all 981 clean captures:

| Protocol | Clean content (primary view) |
|---|---|
| CAN | `Start of frame`, `Identifier: 291 (0x123)`, `Identifier extension bit: standard frame`, `Reserved bit 0: 0`, `Remote transmission request: data frame`, `Data length code: 3`, `Data byte 0: 0x01`, `Data byte 1: 0x02`, `Data byte 2: 0x03`, `CRC-15 sequence: 0x1cb9`, `CRC delimiter: 1`, `ACK slot: NACK`, `ACK delimiter: 1`, `End of frame` |
| UART | `54 68 65 20 71 75 69 63 6B 20 62 72 6F 77 6E 20` (16 texts, "The quick brown ") |
| I2C | `Start`, `Write`, `Address write: 2A`, `NACK`, `Data write: 5A`, `NACK`, `Data write: A5`, `NACK`, `Stop` |
| USB | `SYNC: 00000001`, `PID: DATA0`, eight `Databyte:` texts `80 06 00 01 00 00 12 00`, `CRC16: 0xF4E0`, `DATA0 [ 80 06 00 01 00 00 12 00 ]` |

The CRCs were also computed in Python, apart from the decoders: CAN CRC-15
0x1cb9 with `test/sigrok.py`'s `can_crc15`, USB CRC16 0xF4E0 by the CRC-16/USB
definition. The primary view has NACK in every CAN and I2C acknowledge slot,
because the chip's own pad is released there in the clean frame.

**A frame that vanishes** is decided now as a labelled part of silent
misdecode, "silent misdecode (vanished)". It is counted inside silent
misdecode and also shown as its own column. A run's frame has vanished when
it has no error line and its content call prints no frame at all:
CAN no `Identifier` text; UART no text; I2C no `Address` text; USB no
packet text (none of `packet-*`).

## What a decoder could detect

Each fault position falls in one region of its frame. For each region,
fixed now: does the protocol carry a check that covers that bit, and does
the decoder claim to verify that check? Line numbers are in the 0.5.3
sources hashed above.

| Protocol | Region (positions) | Check in the protocol | The decoder claims to verify it | Group |
|---|---|---|---|---|
| CAN | SOF (0) | CRC-15, stuffing, SOF form | CRC no, stuffing no. Its SOF check (441-442) cannot fire on a recessive SOF: it takes the first dominant bit as SOF (493) | 2 |
| CAN | identifier, RTR, IDE, r0, DLC, data, stuff bits, CRC (1 to 61) | CRC-15, stuffing | no: `is_valid_crc` returns True, marked TODO (168-169), so "CRC is invalid" (208-209) never prints; the CRC field is printed, not computed (203-207). Stuff bits are removed (154-166) but six equal bits raise nothing | 2 |
| CAN | CRC delimiter (62), ACK delimiter (64), EOF (65 to 71) | fixed form | yes: 215-216, 230-231, 240-241 | 3 |
| CAN | ACK slot (63) | none on the transmitter's bit | not applicable; it prints ACK or NACK (222-224) | 1 |
| UART | data bits (8 per character) | none (8N1) | not applicable | 1 |
| UART | start bit | false-start rejection at mid-bit, framing | yes: start bit at mid-bit (243-251), stop bit (392-399) | 3 |
| UART | stop bit | framing | yes: 392-399 | 3 |
| I2C | START, address, R/W, ACK, data, STOP (0 to 28) | none | not applicable; no warning is ever emitted (93, 98) | 1 |
| USB | SYNC (0 to 7) | fixed pattern | yes: 261-271 in `usb_packet` | 3 |
| USB | PID (8 to 15) | check field (complement) | yes, by table lookup: 87-119 (comment 88-90), 279-283; a pattern not in the table gets `packet-invalid` (131-137) | 3 |
| USB | data and CRC16 (16 to 95) | CRC16, bit stuffing | yes: CRC16 350-359 in `usb_packet`; stuffing 214-224 in `usb_signalling` | 3 |
| USB | EOP (96 to 98) | form: SE0, SE0, J | yes: 234-250 in `usb_signalling` | 3 |

Groups for silent misdecodes, reported separately:

1. No check in the protocol, so no decoder could tell.
2. The protocol has a check that the decoder does not claim to verify.
3. The decoder claims to verify the check.

Only group 3 could be a decoder fault. Each group 3 case is examined
against the decoder's own full output: the report gives the sample the
claimed check read (from the decoder's bit and field annotations) and the
level there. It is "check not violated" when that level meets the rule, for
example a misaligned UART frame whose stop sample lands on a high level. It
is "check violated, no error printed" otherwise. Only the latter is treated
as a possible decoder fault, and it gets the same reproduction and
read-only search as a crash.

Other facts from the sources, used in the predictions:

- CAN resynchronises to every falling edge with no limit (134-145, 497-505).
- CAN treats r0 or RB1 recessive as CAN FD (254, 360) and checks DLC > 8
  only for classic frames (294-295).
- UART samples each bit once at its middle (225-234) and starts a frame on
  any falling edge while idle (236-241, 419-436).
- I2C samples SDA on each SCL rising edge. While reading an address byte or
  an ACK it does not watch for START or STOP (259-261, 276-278); while
  reading data bytes it does (262-275).
- USB treats SE1 as an ordinary symbol, not an error (252-263 in
  `usb_signalling`), and does not check that the data length is whole bytes
  (TODO at 332 in `usb_packet`).

## Controls

- **Clean.** Every clean capture (gate frames, step-2 frames and follow-ups)
  must give exit 0, empty stderr, no error line and the clean content above.
  Before this commit the gate and step-2 frames passed: 981 of 981, and 265
  of 265 in the secondary view.
- **Null.** Every null run (injector armed with D = 0) must give "no change"
  with empty stderr.
- **Repeat.** The whole replay runs twice. Every output must match byte for
  byte.

If a control fails, that protocol's faulted counts are withheld until the
cause is found. If the cause is in the conversion or the command line, it is
fixed, logged in the deviation log, and the protocol's whole replay runs
again; the old numbers go in the log. If the decoder itself misreads a clean
or null capture, the protocol is reported as "control failed", with its
faulted runs listed but not counted in the classes. A run whose repeat
differs is reported and left out of the counts.

## Crash handling

Any crash or exception gets a minimal reproduction: the shortest span of
that capture that still gives the same stderr, saved as a binary file with
its command line. Then a read-only check: the libsigrokdecode bug tracker
and its git history for that decoder file since 0.5.3, searched for the
same exception or behaviour. The report says what was found and links it.
Nothing is posted, filed or commented anywhere.

## Predictions

Written now, scored in `docs/scorecard-sigrok.md`. They are not pass marks.
No crash is predicted for any decoder. Holds delay an edge by 60% of a bit:
CAN 24 of 40 clocks, UART 24 of 40, USB 5 of 8, I2C 11 (SDA then changes 4
clocks after SCL rises).

| Decoder | Region | Flip | Hold |
|---|---|---|---|
| CAN | SOF to CRC (0 to 61) | Changed in all 62. Silent misdecode in at least 70%, error annotation in the rest. In the 21 truncated frames the decoder reads recessive bits to the end; an all-recessive tail passes every form check it makes. Silent misdecodes in group 2. | Rising edges (14: 3, 6, 10, 17, 25, 28, 34, 36, 42, 45, 49, 54, 56, 61): no change, since the 75% sample point falls after the late edge and the decoder does not resynchronise on rising edges. Falling edges (14: 0, 4, 7, 12, 20, 26, 29, 35, 37, 43, 47, 52, 55, 59): changed in all; the decoder resynchronises to the late edge, samples 54 clocks after the bit starts, and reads one bit fewer for the rest of the frame. Silent misdecode in at least 10 of the 14, group 2. |
| CAN | CRC delimiter, ACK delimiter, EOF (62, 64, 65 to 67) | Error annotation in all 5. | No edge at these positions. |
| CAN | ACK slot (63) | Silent misdecode (`ACK slot: ACK`), group 1. | No edge. |
| UART | data (128 flips, 68 holds) | Silent misdecode in all, group 1. | Silent misdecode in all: the decoder samples 20 clocks into the bit, before the late edge. Group 1. |
| UART | stop (16) | Error annotation in all (`Frame error`). | Error annotation in all. |
| UART | start (16) | Error annotation in at least 14. The last character's start: silent misdecode, group 3, check not violated (its shifted stop sample is idle high). | Same as flips. |
| I2C | START (0) | Silent misdecode: START is seen 19 clocks late, after the first SCL rise, so the address byte loses its first bit. | Silent misdecode (vanished): SDA falls after SCL has fallen, so no START is seen. |
| I2C | address, R/W (1 to 8) | Silent misdecode in all 8. | Silent misdecode in all 6 counted. |
| I2C | ACK (9, 18, 27) | Silent misdecode in all 3 (`ACK` for `NACK`). | Silent misdecode in both counted: `ACK`, then a STOP 4 clocks into SCL high, and the later bytes vanish. |
| I2C | data (16 flips, 13 holds) | Silent misdecode in all. | Silent misdecode in all: the wrong bit, then a repeated START or a STOP in mid-byte. |
| I2C | STOP (28) | No change (STOP 19 clocks later). | No change. |
| I2C | all | No error annotation; the decoder cannot print one. All silent misdecodes in group 1. | Same. |
| USB | SYNC, PID, data, CRC16 (0 to 95) | Error annotation in all 96 (SYNC error, invalid PID, CRC16 error or bit stuff error). | Error annotation in at least 70 of the 77 counted. Sampling about 4 clocks into each bit, the decoder reads the old level and sees an inverted symbol; the rest no change. |
| USB | EOP SE0 (96, 97) | No change: FSE0 masks VO, so D+ and D- are identical to the clean capture. | No edge. |
| USB | EOP J (98) | Error annotation (`EOP Error`: K after SE0). | No change: the EOP is one sample of SE0 longer, then J. |

## Records and report

- The runner goes in `scorecard/` as `sigrok_replay.py`, with at most 6
  workers. It reads round 1's records and never writes to
  `scorecard/results/`.
- Records go in `scorecard/results-sigrok/<protocol>/`: one JSON file per
  run (`flip-NNN.json`, `hold-NNN.json`, `null-NNN.json`, and the clean
  controls), holding the view, span, sample rate, channel bits, the SHA-256
  of the input file, the three command lines, exit codes, stderr, every
  output line with its sample numbers, the class, the vanished label, the
  region, the group, and the CAN "stopped by its own bit" or
  "receiver-influenced" label. The secondary view goes in
  `scorecard/results-sigrok/<protocol>-bus/`.
- Tool versions go in `scorecard/results-sigrok/versions.json`, written by
  `python3 test/tool_versions.py scorecard/results-sigrok/versions.json`,
  and the decoder hashes in `scorecard/results-sigrok/decoders.json`.
- The report is `docs/scorecard-sigrok.md`: per decoder, the classes by
  fault type and region; the silent misdecodes in the three groups, with
  the group 3 examination; the controls; the secondary view in its own
  table; the predictions scored; the commands that reproduce it; and the
  deviation log. After this commit, every change goes only into that
  deviation log.

## Run before this commit

Everything below ran on the round 1 records at the base of this branch. No
decoder read any armed capture (flip, hold or null) or any follow-up
capture.

1. Read-only Python over the JSON records, no decoder: point counts; that
   every capture's wire record starts at clock 0 and ends inside the
   capture; that CAN's bus is the pad AND the receiver's TX, I2C's SDA is
   the pad AND the slave's release, the slave never pulls SCL, and UART's
   line equals the pad, in every capture; the USB span edges in every
   capture, the device's drive bit inside the span, and the delay of its
   answer; the comparison of the chip's logical register between clean and
   armed captures, which found the 21 CAN flips stopped by their own bit
   and the receiver-influenced CAN flip 12; the region of each position and
   whether each counted hold delays a rising or a falling edge.
2. Round 1's own audit, `python verify.py --full --receivers can uart i2c
   usb` in `scorecard/`. It passed. It decodes nothing.
3. sigrok-cli on clean captures only: the 10 gate frames and the step-2
   clean frame of every point, each with the content, error and full calls
   above (981 captures in the primary view, 265 in the CAN and I2C bus
   view). An earlier pass used the same stacks without the options CAN's
   `fast_bitrate`, UART's `bit_order` and `format`, I2C's `address_format`
   and `usb_packet`'s `signalling`; both passes gave the same output. A few
   gate frames were also decoded through the VCD path of `test/sigrok.py`
   (gate frame 9 of each protocol), with the same content; that is where
   the 12 MHz rounding warning was seen.
4. One deliberate exception: the `uart` decoder with `baudrate=0` on a
   clean UART gate frame, to see how sigrok-cli reports a decoder
   exception (exit 0, `srd:` lines and a traceback on stderr).
5. The CAN CRC-15 and USB CRC16 of the clean frames, computed in Python.
6. Reading the five decoder sources listed above, `sigrok-cli -V`, and
   `sigrok-cli -I binary --show` and `-I vcd --show`.

## What this will not show

- Only these decoders at these options, in libsigrokdecode 0.5.3. Other
  versions or settings could report differently.
- Only digital faults on one pin, in whole clock cycles, sampled once per
  chip clock. A logic analyser samples at its own rate and phase.
- The primary view is the chip's own pin, not the bus a probe would see on
  a real board. The secondary view covers that for CAN and I2C.
- How good the decoders are in general. A decoder that does not check a CRC
  is still useful for reading frames; the report says what each one did
  with these frames.
- Simulation of RTL, not silicon.
