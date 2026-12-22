# Review of scorecard round 2

Independent review of `git log 963acb2..84c4ee4` (five commits: the
pre-registration, the vendored cores, the bench, the records and the
report). The reviewer did not build this work. Nothing was pushed or posted
upstream. The files under review were not edited.

New evidence from this review, committed with it:

- [test/third_party/fpga-can/repro/](../test/third_party/fpga-can/repro/):
  a standalone Icarus testbench for the FPGA-CAN core, with round 1's
  OpenCores controller as a reference receiver. `run.sh` exits non-zero on
  an unexpected result.
- [test/third_party/sigrok-lin/repro/](../test/third_party/sigrok-lin/repro/):
  a standalone check of sigrok's LIN decoder with frames built from the
  LIN 2 specification. `run.sh` exits non-zero on an unexpected result.

## Findings, by severity

### High

**H1. LIN: an error signal outside the pre-registered list decides 16 cells.
The deviation log does not mention it.**

- Rule: [scorecard2-prereg.md:39](scorecard2-prereg.md) and
  [scorecard2-prereg.md:221-223](scorecard2-prereg.md) list LIN's errors as
  the UART decoder's frame errors and the LIN decoder's identifier parity,
  checksum and "Error" state.
- Bench: [scorecard/bench.py:233](../scorecard/bench.py) asks for the
  whole `lin=error` class, which also holds "Sync is not 0x55", and
  counts all of it.
- Evidence: a fresh sigrok decode of every LIN record (not the bench's
  stored annotations) shows that 16 points have "Sync is not 0x55" as
  their only error: flips 1 to 8 and holds 1 to 8 (the sync byte's data
  bits). The sync byte is not among the compared outputs, so under the
  pre-registered rule these 16 are "no effect".
- Effect: LIN flips become 68 of 77 caught (88.3%), 1 silently accepted,
  8 no effect. LIN holds become 38 of 46 caught (82.6%), 8 no effect. The
  flip prediction "Caught at 90% or more" is then not met. The hold
  prediction ("caught wherever the hold covers the mid-bit sample") is not
  met for the sync byte. The table row
  ([scorecard2.md:70-71](scorecard2.md)), the summary "caught all but one"
  ([scorecard2.md:8](scorecard2.md)), the text at
  [scorecard2.md:145-147](scorecard2.md) and the two LIN grades
  ([scorecard2.md:172](scorecard2.md)) all rest on the unlisted signal.
- It favours "caught". The records cannot show whether it was chosen
  before or after outcomes were seen. It needs a deviation entry and both
  sets of numbers. The DMX row is not affected: its rule is "any of its
  errors".

**H2. FPGA-CAN: the record shows a CAN conformance defect, not only a design
limit, and the missing jump-width limit was reported upstream in 2022.**

The standalone testbench drives the unmodified core with CAN 2.0A frames
built from the specification. Results are from RTL simulation of the pinned
version (`49e4413d`), 10 MHz, 40 clocks a bit, PTS 29, PBS1 4, PBS2 6,
four phases of the transmitter against the core clock.

- Mechanism, traced. A falling edge in PTS lengthens PBS1 by the whole
  phase error
  ([can_level_bit.v:80-81](../test/third_party/fpga-can/can_level_bit.v)),
  after the sample point, which is fixed at the start of PBS1
  ([can_level_bit.v:90-92](../test/third_party/fpga-can/can_level_bit.v)).
  Edges in the four clocks of PBS1 are ignored. In
  `out/trace_hold35.log`, the scorecard's hold 35 makes sample 36 land at
  clock 1494.5, inside wire bit 37: bit 36 is never sampled. The report's
  reading at [scorecard2.md:186-196](scorecard2.md) is right, but it is no
  longer only a reading.
- Smallest late delay of one falling edge that loses the frame: 10 clocks
  (25% of a bit) at every one of the 14 falling edges. An early edge loses
  it from 10 clocks too. A late rising edge needs 31 clocks. The 14 edges
  are exactly the 14 holds the records show as caught.
- The same frames given to round 1's OpenCores controller at the same bit
  time and sample point (one time quantum is two clocks, TSEG1 14, TSEG2 5,
  SJW 4 tq): a late falling edge needs 29 clocks to lose the frame, at
  every edge except SOF. A 24-clock hold is taken at 13 of 14 edges.
- SOF is a hard synchronisation for any CAN receiver. The reference loses
  a delayed SOF from 11 clocks. So 1 of the 14 caught holds (position 0)
  is not specific to this core. The report should say so.
- The CAN rule. CAN 2.0 ("Bit Timing Requirements") and ISO 11898-1
  resynchronise by lengthening PHASE_SEG1, before the sample point, or
  shortening PHASE_SEG2, by the phase error but never more than the SJW.
  SJW is at most min(4, PHASE_SEG1) time quanta in CAN 2.0. This core
  corrects after its sample point, by the whole error, with no SJW, and
  ignores some early edges altogether. It breaks the CAN resynchronisation
  rule.
- Legal frames. Frame 1 in the testbench has the longest gap CAN allows
  between recessive-to-dominant edges (ten bit times). With no other
  fault, the core loses it when the transmitter's clock is 1.60% off the
  receiver's (it passes up to 1.55%). That is two nodes each about 0.8%
  off nominal. At this bit time and sample point, with SJW 4 tq, the usual
  oscillator-tolerance conditions (ISO 11898-1; Bosch, "The Configuration
  of the CAN Bit Timing", 1999) allow 0.98% for each node:
  min(PS1, PS2) / (2 (13 NBT - PS2)) = 5 / 510 and SJW / (20 NBT) =
  4 / 400. The reference controller with SJW 4 takes frame 1 up to 2.50%.
  So in RTL simulation of the pinned version the core loses a legal frame
  from nodes within the tolerance CAN allows at these settings. With a
  crystal oscillator (about 0.01%) it would not. With the README's own
  proportions (27, 4, 8) the limits are 12 clocks and 2.00%, and the
  24-clock holds are still lost, so the hold row does not hinge on the
  chosen parameters.
- With no clock offset, one falling edge moved by up to 6 clocks loses
  nothing. With a 0.5% offset, an edge moved by 5 clocks loses 4 of 216
  frames.
- Upstream. [Issue 1](https://github.com/WangXuan95/FPGA-CAN/issues/1)
  (2022) asks about the sample point in its first post. In a comment of
  2022-08-28 the same user asks whether resynchronisation should be
  limited by the SJW. The author answered that it is handled by leaving
  PTS at its end, and that in their simulation the clock tolerance was
  within 2%. So the missing SJW limit was reported upstream in 2022, and
  this round rediscovered it. [scorecard2.md:205-206](scorecard2.md)
  says "No issue on the tracker mentions the jump width". That is wrong.
  None of the other three issues, and no fork among the 100 listed that
  has `RTL/can_level_bit.v`, changes this file.
- So "Defects: None" ([scorecard2.md:237-242](scorecard2.md)) and "a design
  limit ... not a defect" ([scorecard2.md:200-201](scorecard2.md)) are not
  supported. Suggested wording: in RTL simulation of the pinned version,
  the core does not limit resynchronisation by an SJW and resynchronises
  after its sample point; this loses frames with one edge 25% of a bit late
  or early, and legal frames from nodes about 0.8% off nominal; reported
  upstream in 2022 (issue 1), rediscovered here. The scorecard's 60% hold
  is not a legal frame, so the 14 caught holds alone do not show the
  defect; the clock-offset result does.

### Medium

**M1. The summary paragraph overstates three things**
([scorecard2.md:3-11](scorecard2.md)).

- "the i2cSlave core did the same for every data bit": true for flips only.
  Of the 14 holds on pointer and data bits that have an edge, 5 lost the
  whole write (holds 10, 19, 21, 24 and 26 are "missed"), 3 cut it to one
  byte (29, 31, 34) and 6 changed a byte.
- "refused to acknowledge every frame damaged before its ACK slot": true for
  flips. The 14 rising-edge holds are all before the ACK slot and were all
  acknowledged and delivered.
- "which round 1's CAN controller accepted": round 1's controller took 13 of
  those 14. Its SOF hold is a failed follow-up
  (`scorecard/results/can/hold-000.json`).

**M2. The i2cSlave hold grade has a wrong count**
([scorecard2.md:171](scorecard2.md)). "four, all at ACKs, had no effect":
the four are holds 9, 18 and 27 (ACKs) and 37 (STOP). The other numbers
in that cell are right (8 missed: 0, 2, 6, 10, 19, 21, 24, 26; 3 cut;
6 changed). "Partly" is a strict call: 11 of 21 is a majority, and the
prediction said "most".

**M3. The LIN flip grade is inconsistent with the i2cSlave grade**
([scorecard2.md:171-172](scorecard2.md)). The i2cSlave flip cell is
"Partly" for one cell that differed from the prediction. The LIN flip
prediction said every stop flip is caught, and flip 76 was not, but the
grade is "Met for the rate, with one miss". It should be "Partly". With H1
applied it is "Not met".

**M4. The deviation log's header is not accurate**
([scorecard2.md:289-290](scorecard2.md)). "None changed a classification
rule": deviation 6 changes what counts as a LIN error, deviation 7 changes
which cells are counted, and H1 is a third. Deviations 7 and 8 were made
after seeing smoke-run outcomes, and deviation 8 changed flip 76 from
"missed" to "silently accepted". The entries say what happened, but the
header should say that 7 and 8 followed smoke outcomes. The smoke records
were deleted (deviation 9), so 7 and 8 rest on the log alone.

**M5. The report does not say that the request was for 6 to 10 cores.**
Round 2 has five third-party HDL cores and two sigrok decoders. The
pre-registration says rows 6 and 7 are decoders
([scorecard2-prereg.md:51-52](scorecard2-prereg.md)). The report opens
with "Seven more receivers" ([scorecard2.md:3](scorecard2.md)) and never
states the target or the shortfall. A suitable core was missed:
ZipCPU `wbuart32` (`rtl/rxuart.v`, GPL 3, about 360 stars) has
`o_parity_err`, `o_frame_err` and `o_break` outputs and compiles with
Icarus Verilog 13 (`-g2012`, checked at `f43a6b83`). Smaller: `osdvu`
(MIT, a `recv_error` output, compiles). Neither was added.

**M6. One reason for dropping a core is wrong**
([scorecard2-prereg.md:68](scorecard2-prereg.md)). "The `freecores/dmx512`
mirror is empty at its HEAD": its HEAD holds `dmx512.tar` (30 KB), which
contains a Verilog DMX512 receiver, `dmx_rx.v` from Milkymist (GPL 3,
2010). That receiver has no error outputs, only channel registers, so it
would not have qualified, but the reason given is not the right one.

### Low

**L1. LIN arithmetic wording** ([scorecard2.md:221-224](scorecard2.md)).
"folds to 2FF" reads like a typo. The decoder adds the carry without
masking (2FD + 2 = 2FF) and then keeps the low byte, FF. More useful: by
the LIN 2 definition, the checksum of A3 and `11 22 33 44 B1` is 00, so
flip 76's line is a valid five-byte frame whose checksum byte reads FF,
which the sum check accepts like 00. The standalone check confirms that
the decoder accepts an extra 00 or FF, rejects an extra FE, and accepts an
FF inserted among the data. The "not a defect" conclusion holds. No
earlier report was found: the LIN decoder last changed in 2019, and the
sigrok Bugzilla could not be reached from here.

**L2. `verify.py --full` does not re-run sigrok**
([scorecard2.md:80-81](scorecard2.md)). For LIN and DMX it reclassifies the
stored annotations. The fresh decode in this review agrees with them, but
the sentence suggests more than the tool does.

**L3. "None failed a follow-up and none hung"** ([scorecard2.md:3-4](scorecard2.md))
names one outcome twice: round 1's "receiver hung" is shown as "failed
follow-up".

**L4. "FPGA-CAN's hold row depends on its PTS, PBS1 and PBS2 values"**
([scorecard2.md:278](scorecard2.md)). True in general, but at the README's
proportions the same 14 holds are still lost (H2). Worth saying.

**L5. FPGA-CAN parameters.** 29, 4, 6 meet the README's rule (division =
PTS + PBS1 + PBS2 + 1, clock above 10 times the bit rate) but not the
proportions of its example table (about 70%, 10%, 20%). Allowed, and H2
shows the result does not depend on it.

## Verdict on each check

1. **Order and rules: mostly met, one unlogged deviation (H1).** The
   pre-registration was committed alone (`cdbf867`, one file) and has no
   diff since. Its commit is at 17:32:06. The oldest surviving build
   directory in the owner's checkout, `i2cslave-gate-38`, is from
   17:39:50, which fits gates run after it, first at the pre-registered
   38 clocks (deviation 5). The bench matches the pre-registration on
   outcome order, error signals (except H1), frames, positions, fault
   windows, D values, gaps and receiver settings. Deviations 1 to 10 are
   justified. 3 and 4 fix the bench's own wiring and do not favour an
   outcome. 8 changed one outcome after it was seen, as logged.
2. **Vendored cores: met.** All 20 RTL files, and the two licence files
   that exist upstream, match the pinned commits byte for byte. The
   commit dates match the READMEs. The ultraembedded `uart/` directory
   last changed in `80241c77`, as stated. Licences: LGPL 2.1 or later
   (16550 and i2cSlave, from the source headers), GPL 2 or later
   (ultraembedded), GPL 3 (FPGA-CAN), MIT (nandland). All allow
   redistribution with the licence text, which is included. The sigrok
   decoders say `gplv2+` (deviation 1 is right).
3. **Records: met.** `verify.py --full` passes for both rounds. An
   independent recount from the raw records (LSR values, event words,
   wire bits and a fresh sigrok decode, not `classify.py`) reproduces
   every cell of the results table, every reachable cell's injection
   length, and every outcome. A full rerun of all seven receivers into a
   scratch checkout (10 workers, 633 s) gave 1,308 records identical to
   the committed ones apart from timings, the same table and the same
   SVGs. Round 1's records and figures are unchanged, and round 1's
   `plot.py` rebuilds its figures unchanged. Bench readings checked: the
   16550 undriven-line change acts only before the firmware drives P0 and
   models a pull-down; the i2cSlave clock-before-reset order is needed by
   its synchronous reset; the 16550 register settings (LCR `0x1F`, divisor
   10, FCR `0x07`), the ultraembedded error conditions and FPGA-CAN's
   ACK-only transmit path match their sources.
4. **Defect or design limit: two cases differ from the report.** FPGA-CAN:
   a CAN conformance defect in RTL simulation of the pinned version,
   reported upstream in 2022 (H2). LIN flip 76: a limit of length
   inference and of the checksum, not a decoder defect (L1). The 16550,
   ultraembedded UART, nandland SPI, i2cSlave and DMX512 rows show no
   defect: no failed follow-up, no hang, and every silent acceptance is on
   a bit the receiver does not check.
5. **Wording: see H1, H2, M1 to M4, M6, L1 to L4.** Checked and correct:
   "Every cell matches round 1's row" for the 16550 against SBUS
   (192 cells) and for the ultraembedded UART against round 1's UART
   (320 cells), with identical plans; the 16550 detail (55 data and 5
   parity flips as parity errors, 6 first-stop flips as framing errors,
   the 6 second-stop flips as 4 framing and 2 parity errors); the
   ultraembedded, SPI (every reachable cell changed exactly one bit),
   i2cSlave flip, DMX512 and FPGA-CAN flip paragraphs; the 1,294 armed
   points and 507 nulls; run time and versions. The "met" calls for the
   16550, ultraembedded, FPGA-CAN flips, SPI and DMX512 are supported.
6. **Coverage: not clear (M5).** Five HDL cores, short of 6 to 10, and the
   report does not say so. `wbuart32` was missed.

## What was not checked

- The sigrok Bugzilla could not be reached (it answered 403 and 404), so
  the LIN search covers the libsigrokdecode history and the web only.
- Forks of FPGA-CAN with the old directory layout were not compared.
- The smoke run's records no longer exist, so deviations 7 and 8 could not
  be checked against them.
- The CAN tolerance figures use the standard formulas, not a reading of
  the ISO 11898-1 text itself.
