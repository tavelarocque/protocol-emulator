# Review of the sigrok replay

Independent review of the measurement of how sigrok's decoders report
damaged frames: the pre-registration
([`scorecard-sigrok-prereg.md`](scorecard-sigrok-prereg.md), 145503f), the
runner ([`scorecard/sigrok_replay.py`](../scorecard/sigrok_replay.py)), the
records (`scorecard/results-sigrok/`) and the report
([`scorecard-sigrok.md`](scorecard-sigrok.md)). Commits reviewed: 145503f,
39c29b9, 9b3e541, 49248f5, 60e0abe, 3d43c7b, c922e9b, b5d4333, at HEAD
b5d4333. The merge 6483b88 was used only as batch 2's input.

I did not edit the pre-registration, the report, the runner or the records.
My own scripts and a small simulation are in
[`scorecard/review-sigrok/`](../scorecard/review-sigrok/). None of them
imports the runner.

Tools: sigrok-cli 0.7.2, libsigrok 0.5.2, libsigrokdecode 0.5.3 (Homebrew
0.5.3_2), Icarus Verilog 13.0. The six decoder sources had the
pre-registered SHA-256 hashes.

## Verdict on each check

1. **Order and rules: met, with one gap in the deviation log (M3).** The
   pre-registration was committed alone (145503f touches one file) and no
   later commit touches it. The runner (39c29b9) came next, then the batch 1
   records (9b3e541), then the report (49248f5). Batch 2's rules (entry 5)
   were committed alone in 60e0abe: it adds 175 lines to the report and
   changes nothing else. The batch 2 runner change (3d43c7b) and records
   (c922e9b) came after it. `versions-batch2.json`, which the runner writes
   before it decodes anything, is stamped 02:24:39 UTC, 14 s after
   60e0abe's commit time. Entry 5 is unchanged since 60e0abe. The runner
   follows the pre-registration in conversion, spans, options, annotation
   classes, class order, vanished frames, regions, groups, CAN labels and
   controls: my own code, written from the pre-registration, gives the same
   inputs, classes, groups and labels for every run. Deviation entries 1 to
   3 are already in 39c29b9's code. 3d43c7b changes no batch 1 behaviour:
   it adds the batch 2 views and reworks how files are found, and the
   batch 1 audit and my replay still match the batch 1 records.
2. **Numbers: met.** Every table in the report recounts exactly from the
   raw records with my own script (`review-sigrok/recount.py`). I converted
   every capture of both batches with my own code and ran sigrok-cli
   myself: 4,473 of 4,473 runs (1,461 armed captures, all views) match the
   records byte for byte in input SHA-256, exit code, stderr and stdout of
   all three calls. That includes both group 3 cases. The runner's own
   `--audit` also passes for both batches.
3. **Groups: met, with two wording points (M2, L3).** I read the 0.5.3
   sources of `can`, `uart`, `i2c`, `usb_signalling`, `usb_packet` and
   `spi`. The group of every region is right under the pre-registered
   definition. No silent misdecode in group 1 or 2 belongs in group 3:
   every check the `can` and `uart` decoders claim prints its warning
   whenever the level it reads breaks the rule, and I checked the two
   claimed CAN form checks inside positions 1 to 61 against every group 2
   run (L3). No group 3 case belongs elsewhere. The two "check not
   violated" cases are right. In UART flip 150 the decoder's start bit is
   6252 to 6292 (sample 6272, low) and its stop bit 6612 to 6652 (sample
   6632, high, idle line). In hold 150 they are 6236 to 6276 (6256, low)
   and 6596 to 6636 (6616, high). I read these levels from the capture with
   my own code.
4. **Batch 2: met.** The left-out captures repeat round 1's. The chip's pad
   (bit 8), aligned at its first edge, is identical in the clean, armed and
   follow-up captures of 420 of 420 `ueuart` points and 163 of 164
   `fpgacan` points (only flip 12's armed capture differs), with identical
   plans and settings. I also checked `u16550` against round 1's SBUS: 200
   of 200 points, all three captures, identical pads. Leaving them out was
   not outcome-driven: their inputs equal batch 1's, so their decodes are
   fixed, and the one new input (`fpgacan` flip 12) was left out before any
   decoder read it. The entry should say that batch 1's outcomes were
   known (M3). The i2cSlave flip 8 explanation is **confirmed** by
   simulation (see below).
5. **Wording: mostly neutral, five sentences say more than the evidence
   (M1, M2, L1, L4, L7).** The report does not read as evidence against
   sigrok. It says each check is or is not claimed, quotes the sources, and
   ends by saying a decoder that does not check a CRC is still useful. It
   keeps the census's clean-frame verdicts apart and backs that with 2,432
   clean runs that all decoded to the clean content. The first paragraph
   separates the groups, but its group 1 sentence overreaches for I2C (M2)
   and it does not say that the two group 3 cases are also undetectable
   (L2). Nothing is counted twice: SBUS, LIN and DMX512 are out of both
   batches, `u16550` (round 1's SBUS stream) is out, and the UART and CAN
   twins from round 2 are out.
6. **Size: the records cost about 0.4 MB to clone, not 25 MB.** The 25.5 MB
   is checkout size. It can be cut to about 7 MB with no loss of offline
   audit. Details below.

## Findings, by severity

No finding changes a count, a class or a group.

### Medium

**M1. Four of the 21 truncated CAN frames never reach the form checks.**
[`scorecard-sigrok.md:210-215`](scorecard-sigrok.md) says "The decoder reads
the recessive tail as ones to the end of the frame, and an all-recessive
tail passes every form check it makes." The prediction is scored **Met** at
[line 269](scorecard-sigrok.md) ("the 21 truncated frames pass every form
check"). For flips 3, 6, 10 and 11, the truncation falls in the identifier.
The decoder then reads IDE as extended and the recessive RB1 as CAN FD
(`can/pd.py` 360), takes DLC 15 as 64 data bytes, and the capture ends inside
that data field. The content stops at `Data length code: 15`
(`results-sigrok/can/flip-003.json` and the other three). No data byte, CRC,
delimiter or EOF is printed, so no form check was made. The other 17 reach
`End of frame` with recessive delimiters. Suggested fix: "17 of the 21 read
to the end of the frame and pass every form check; in 4 (flips 3, 6, 10,
11) the decoder reads a CAN FD frame with 64 data bytes and the capture ends
before its CRC." Score the row "class met, mechanism partly", as the I2C
data hold row already does.

**M2. "So no decoder could tell" says more than group 1 shows for I2C.**
[`scorecard-sigrok.md:10-11`](scorecard-sigrok.md): "Group 1 (247): the
protocol has no check that covers the damaged bit, so no decoder could
tell." Group 1 is right by the pre-registered definition: I2C has no CRC or
parity. But in many I2C holds the damage leaves a framing break on the
wire. In round 1's I2C, data holds 10, 11, 12, 13, 15, 16, 20, 21, 22, 24
and 25 and ACK holds 9 and 18 make SDA change while SCL is high. The decoder
reads a STOP or a repeated START that cuts a byte short, and SCL then keeps
clocking with no new START. Examples: `i2c/hold-011.json` ends at `Stop`
after the address although two more bytes are clocked; `i2c/hold-022.json`
ends at `Start repeat`. The i2cSlave holds behave the same (12 data holds, 3
ACK holds). A decoder that counts bits per byte, or flags clocks outside a
transfer, could flag these. The 0.5.3 decoder has no such rule. Suggested
wording: "Group 1 (247): the protocol has no check (CRC or parity) that
covers the damaged bit, so a decoder has nothing to verify it against."

**M3. Entry 5 does not say that batch 1's outcomes had been seen.**
The pre-registration planned batch 2 as "its 16550, SPI, CAN and I2C
captures" ([`scorecard-sigrok-prereg.md:165-166`](scorecard-sigrok-prereg.md)).
Entry 5 ([`scorecard-sigrok.md:453-467`](scorecard-sigrok.md)) keeps SPI and
i2cSlave and leaves out `u16550` and `fpgacan`. It was written after batch
1's records and report (9b3e541, 49248f5). The pre-registration asks each
log entry to say when it was made and why, and entry 4 says "outcomes seen";
entry 5 does not. I found no sign that the choice followed the outcomes
(check 4), but a reader cannot tell from the entry. Suggested addition:
batch 1's outcomes were known; the entry narrows the planned list; the
`u16550` pads equal round 1's SBUS pads (200 of 200 points, clean, armed and
follow-up), not only the same settings; and `fpgacan` flip 12, whose input
has no batch 1 twin, was left out before any decoder read it, and why.

### Low

**L1. Two of the "585 damaged frames" have no damage on the wire.**
[`scorecard-sigrok.md:3`](scorecard-sigrok.md). USB flips 96 and 97 give a
decoder input byte-identical to the clean capture (equal `input_sha256`):
FSE0 masks the flipped bit. The report says so at
[lines 179-181](scorecard-sigrok.md), but the first paragraph counts them as
damaged and among the 18 "decoded exactly like the clean frame". Suggest
"585 faulted frames" and a clause that 2 of the 18 never changed the wire.

**L2. The first paragraph could say the two group 3 cases are also
undetectable.** [`scorecard-sigrok.md:13-15`](scorecard-sigrok.md). In both,
any 8N1 receiver that samples at mid-bit reads the same `90` and a high
stop bit (the stop sample lands on the idle line). One sentence would finish
separating damage no decoder could detect from a decoder fault.

**L3. The region table for CAN positions 1 to 61 names only CRC and
stuffing.** [`scorecard-sigrok-prereg.md:288`](scorecard-sigrok-prereg.md).
The `can` decoder also claims two form checks inside that region: identifier
bits 10..4 not all recessive (`can/pd.py` 454-455) and DLC at most 8 in a
classic frame (294-295). Flip 15 was caught by the second. Neither hides a
silent misdecode: in all 74 group 2 runs, and in the bus view, no classic
frame has DLC above 8 and no identifier has bits 10..4 all recessive (the
identifiers read are 0x0ff, 0x11f, 0x121, 0x122, 0x123, 0x126, 0x127, 0x12b,
0x133, 0x146, 0x163, 0x1a3, 0x246, 0x323 and 0x523). Group 2 stays right for all 74. The
report could say this in one sentence near
[line 108](scorecard-sigrok.md), since the table alone suggests the decoder
claims nothing in that region.

**L4. The bus view's extra errors are not all a broken EOF or CRC
delimiter.** [`scorecard-sigrok.md:255-257`](scorecard-sigrok.md). Of the 48
runs with an error in the bus view and none in the primary view, 37 are EOF
only, 8 CRC delimiter only, 2 add an ACK delimiter warning, and flip 3's is
`Data length code (DLC) > 8 is not allowed`. Suggest "mostly a broken EOF
(37) or CRC delimiter (8)".

**L5. Three batch 2 claims cannot be re-run from the documented commands.**
The `ueuart` and `fpgacan` pad comparison
([lines 302-306](scorecard-sigrok.md), entry 5), the clock-line comparison
([lines 345-347](scorecard-sigrok.md)) and the i2cSlave line relations in
entry 5 were done "with Python, no decoder", but no script for them is
committed and `--audit` does not redo them. The records keep only
`register_same`. I redid the first two and they hold (check 4; SCK, CS# and
SCL match the clean capture in every armed and follow-up capture). A judge
cannot, offline, without writing code. Suggest committing the script or
adding it to `--audit`.

**L6. The i2cSlave flip 8 note can now cite evidence and should state its
premise.** [`scorecard-sigrok.md:494-507`](scorecard-sigrok.md). The
explanation is right (next section). It says "it was not checked by a new
simulation"; this review's simulation can be cited. It also leaves out why
register 2 is read: the bench runs the clean frame and then the armed frame
in one simulation with no reset (`scorecard/bench.py`, the points loop), and
the clean frame's two writes leave the register pointer at 2. It should also
say how an undefined bit becomes "high": the core drives
`assign sda = (sdaOut == 1'b0) ? 1'b0 : 1'bz` (`i2cSlave.v` 97), which gives
`x` when `sdaOut` is `x`; with the chip driving 0 the net is `x`, and the
bench's `sda === 1'b0 ? 1'b0 : 1'b1` records `x` as 1.

**L7. Two example sentences understate what changed.**
[Line 104-105](scorecard-sigrok.md): flip 20 changes data byte 0 to `0x84`,
and also byte 1 to `0x81`, byte 2 to `0x01` and the CRC field to `0x4e5c`,
because the flip moves the stuffing. As written it reads like a one-byte
change. [Line 199](scorecard-sigrok.md): for hold 150 the data samples are
24 clocks late, each landing 4 clocks into the next bit, not "one bit late".
The effect is the same.

**L8. The census claim could cite the project's own CRC check.**
[`scorecard-sigrok.md:31-36`](scorecard-sigrok.md) says this study says
nothing against the census's clean-frame verdicts. That is right, and it can
be made concrete: the chip-level CAN tests compare the decoded CRC field with
a CRC computed apart from the decoder (`test/sigrok.py`, `can_crc15`, used
in `test/test.py`), and the README already says the CAN verdict does not
come from sigrok's decoder. A judge who reads "the decoder does not check
the CRC" will look for that.

### Nits

- **N1.** Entry 4 is dated 2026-12-22, the UTC date of the rewritten
  `versions.json`. The other entries use the local date 2026-12-21, so entry
  4 appears later than entry 5. Use one convention.
  ([line 440](scorecard-sigrok.md))
- **N2.** `--audit` exits 0 when a control fails: only audit problems set
  the exit code ([`sigrok_replay.py:797`](../scorecard/sigrok_replay.py)).
  It prints the failures, so nothing was hidden here.
- **N3.** The OR-of-bits channel form is never used
  ([`sigrok_replay.py:96`](../scorecard/sigrok_replay.py), 124-127).
- **N4.** The runner unsets `SIGROKDECODE_DIR` and hashes Homebrew's copy of
  each decoder ([`sigrok_replay.py:176`](../scorecard/sigrok_replay.py),
  596-601). libsigrokdecode also searches a per-user decoder directory. None
  exists on this machine, so the hashes cover the decoders that ran. A check
  for that directory would make the guard complete.

### Observation, no change to any number

In libsigrokdecode 0.5.3, the `can` decoder sizes the data field from the
DLC even in a remote frame (`can/pd.py` 268-273 and 293; its own comment says
remote frames have no data field). So flip 12's primary view prints three
data bytes after `Remote transmission request: remote frame`. Read-only
check upstream: the current master of `decoders/can/pd.py` still has the
same line and the `is_valid_crc` stub; its last change is from 2020. I could
not search the sigrok bug tracker (its search pages returned 404), so I do
not know whether it was reported upstream. Flip 12 is a silent misdecode
either way.

## i2cSlave flip 8: confirmed

The report says that where the pad reads 0 and the bus bit reads high
(clock 550 to 836, 17 saved changes), the slave is sending undefined read
data. I confirmed this.

1. **Bench order.** For each point the bench captures the clean frame and
   then the armed frame in the same simulation, with no reset between
   (`scorecard/bench.py`, the loop over `job["points"]`). The clean frame
   writes register 0 = `5A` and register 1 = `A5`: its saved events are
   `0x1005A` and `0x101A5` (`results2/i2cslave/flip-008.json`). The
   register pointer then holds 2.
2. **RTL.** Neither `regAddr` (`serialInterface.v`: "Initialization in the
   reset state or default value required!!") nor `myReg2` has a reset, and
   nothing writes register 2. A read loads `txData` from register 2.
3. **Simulation.** `review-sigrok/i2cslave_flip8_tb.v` runs the i2cSlave
   core alone: the clean write (`78 00 5A A5`), then the armed frame (`79`,
   R/W flipped, with the master still driving its data byte `00`). It
   records the bus and pull bits with the bench's own rules. During the
   read byte: `sdaOut = x`, `sda = x`, bus bit 1, pull bit 0, while the
   master drives 0, on all 8 bits (`out/i2cslave_flip8.log`). That is the
   record's pattern: pad 0, bus 1, pull 0.
4. **Control.** With `-DDEFINED_READ` the first frame also writes registers
   2 and 3, so the read returns `myReg4 = 00`. Then `sdaOut = 0`, bus bit 0,
   pull bit 1 (`out/i2cslave_flip8_defined_read.log`). A defined read value
   does not give the record's pattern, so the undefined register is the
   cause.

The bus view's `Data read: FF` for that byte follows from this. The primary
view, the chip's pad, reads `Data read: 00`.

## Record size

Measured on the committed records (1,563 files):

| Form | Size |
|---|---:|
| Checkout, as committed (JSON, indent 1) | 25.5 MB |
| Same, written without indentation | 20.0 MB |
| zlib, as git stores loose objects | 3.6 MB |
| git pack of these blobs (`git pack-objects`) | 0.39 MB |
| tar and xz | 0.18 MB |

So a judge's clone grows by about 0.4 MB. The cost is the 25.5 MB working
tree. Where the bytes are, in compact JSON: the clean-type runs (gate,
clean and follow-up) hold 10.9 MB, the armed runs 5.4 MB, and commands,
channels and clean content repeated in every record 1.1 MB. By call, the
`full` call is 61% of the bytes. The 3,012 clean-type runs have only 13
distinct outputs: one per view, and five for SPI.

Recommendation, if size matters. Each step keeps every number auditable
offline:

1. Write records without indentation (25.5 to 20.0 MB).
2. Store each distinct clean-type output once per view, keyed by the
   SHA-256 the records already compute (`repeat_sha256`). In each
   clean-type run keep the exit codes, stderr, input SHA-256 and that
   digest. This saves about 10.9 MB. The audit can still re-derive every
   clean control and check every digest.
3. Keep commands, channels and clean content only in `view.json`, and drop
   the stored `content` list, which the audit re-derives from the content
   call anyway.

That gives about 7 MB. Keep the armed runs' three calls as they are: the
pre-registration requires them in the record, and the group 3 examination
reads the `full` call. Any of these steps changes the record layout fixed by
the pre-registration and entry 3, so it needs a deviation entry (outcomes
seen) and a matching change to `--audit`. Given the 0.4 MB clone cost,
leaving the records as they are is also defensible.

## What I checked and found correct

- The pre-registration and entry 5 are unchanged since their commits. Entry
  5 was committed alone and before batch 2's runner and records.
- The decoder hashes in `decoders.json`, and on disk, equal the
  pre-registered ones. The commands in every record and `view.json` equal
  the pre-registered ones.
- Every class, vanished label, region, group and CAN label (21 "stopped by
  its own bit", flip 12 "receiver-influenced"). My stuffed bit layout of the
  clean CAN frame gives the same rising and falling hold edges as the
  pre-registration.
- Every table and total in the report, both batches and both views: 244,
  18, 323, 247, 74, 2; 1,922 and 510 clean runs; 356 and 97 nulls; 3,618
  repeats; batch 2's 109, 107, 2, 376, 204, 69, 38 and 855.
- Every example in the text that I looked up: CAN flips 13, 15, 20, 35, 63,
  hold 26; the 5 form-check flips; UART error texts (all `Frame error`);
  I2C flip 0 (START at 216, address annotation from 231), holds 0, 9, 12,
  17, 18, 26; the USB error breakdown (15 SYNC errors, 3 with an unknown
  PID; 12 unknown PID only; 146 CRC16; 2 EOP; no bit stuff error); USB flips
  96 and 97 byte-identical to clean; USB hold 98 (5 samples of low-speed K
  after the SE0, then `EOP Error`); every SPI run one bit of one byte, hold
  2 `7A`; i2cSlave flip 0 (START at 234, `Read`, `Address read: 78`), ACK
  flips (STOP at 1586), ACK holds (STOP 8 clocks after the SCL rise), data
  holds (repeated START at 10, 19, 21, 24, 29, 31, 34; STOP at 20, 22, 25,
  30, 33; 26 and 35 the wrong bit only).
- The citations of decoder source lines I relied on, in `can`, `uart`,
  `i2c`, `usb_signalling`, `usb_packet` and `spi`.
- No run in either batch wrote to stderr; every repeat matched; my own
  replay matched the records too.
- No absolute paths and nothing outside the scope in the
  commits reviewed.

## What I could not check

- That no faulted capture was decoded before 145503f or 60e0abe. Git order
  and the `versions-batch2.json` stamp fit the claim; they cannot prove it.
  Batch 1's original stamp was overwritten by entry 4's rewrite.
- Whether the CAN remote-frame behaviour was reported upstream: the sigrok
  bug tracker's search pages did not load.
- The run times quoted in the report (83 s and 20 s). My full single-pass
  replay took 45 s with 8 workers.
- Round 1 and round 2 records themselves, beyond what this study uses; they
  were reviewed before.

## Reproduce this review

From `scorecard/`:

```sh
python3 review-sigrok/recount.py results-sigrok
ALL=1 python3 review-sigrok/replay.py . "$(mktemp -d)"
python3 sigrok_replay.py --audit && python3 sigrok_replay.py --audit --batch 2
```

The simulation's command is in
[`scorecard/review-sigrok/README.md`](../scorecard/review-sigrok/README.md).
