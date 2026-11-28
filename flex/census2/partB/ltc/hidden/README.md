# Hidden test: SMPTE linear timecode sender, 25 frames a second

This folder is the examiner's side of round 2, Part B, line 46 of
`flex/PREREG2.md`: "SMPTE linear timecode: sender, 25 frames a second"
(census folder name `ltc`). The programmer gets only the kit
(`../../kits/ltc/`: `isa.md`, `pe_sim`, `TASK.md`) and never sees this
folder until the firmware is handed in. No firmware for the chip was
written for this protocol, not even as a check. The repository's LTC
firmware, host driver and test stimulus were not read (see "What was read").

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal LTC sender as a stand-in for `pe_sim` that prints pin changes, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface and the sheet's example, every waveform in its list, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `README.md` | this file |

The judge sets `SIGROKDECODE_DIR` itself, to the round-2 Part B decoder
folder (`LTC_DECODERS` in the environment overrides it, for when the
folder moves).

## Role: transmit

The line names one part, a sender, so the chip only drives the line and
nothing is left out. 25 frames a second is the EBU rate; the sheet fixes
it, with the 25 fps bit assignments (polarity correction at bit 59, BGF0 at
bit 27).

## Clock, pins, rate

The README's table row for SMPTE linear timecode gives the role and the
frame rate, not a pin or a clock. The sheet uses P0, push-pull (checked in
`run_args.txt`; no other pin may be an output), and a 1 MHz core clock, one
cycle = 1 us, so a bit (500 us at 2000 bit/s) is 500 cycles and a half bit
250. The rate is the real LTC rate: 80 bits a frame, 25 frames a second.

## The host interface

Four 16-bit words a frame: (seconds, frames) in BCD as 0xSSFF; user groups
1 to 4 (group 1 in bits 3..0); (hours, minutes) in BCD as 0xHHMM; user
groups 5 to 8. These are the time label's digits and the 32 user bits, the
frame's payload. The firmware does all the rest: interleaving digits and
user groups into the frame's order, the field widths, the four flags (fixed
at 0), the polarity correction bit, the sync word, the bit order, the
biphase mark code and all timing. The sheet says so in the required words.
BCD is how a timecode is written (SMPTE ST 12-1 carries one decimal digit a
field), not something the protocol computes.

## Narrowings and limits, each stated in the sheet with its reason

- 25 fps only (the line in PREREG2). Drop frame, colour frame, BGF0, BGF1
  and BGF2 are 0: drop frame exists only at 29.97 fps; the others describe
  the source and user bit format, which the test leaves unspecified.
- Every transition within +-2 cycles of its ideal place counted from the
  first frame's first transition, not from the previous edge. Stricter than
  an LTC reader needs; the reason given is that the chip's clock is exact
  and the limit keeps the frame rate exactly 25 fps over the run.
- The closing transition after the last bit. Real LTC runs without end;
  a finite run must end, and the decoder (like any reader) completes the
  final 1 of the sync word only on the next transition. The sheet gives
  this reason.
- Start: at most one change of P0 by cycle 100 (setting the idle level, as
  the pin is high from reset), no change after it until time zero, time
  zero between cycle 2000 and 20000. Either idle level is allowed.

## What the judge checks

From the pin changes (all of these, whatever the decoder says):

- at most one change at or before cycle 100, then none until time zero, in
  2000 to 20000;
- the exact list of transitions of the run, built from the frames sent by
  the frame layout and biphase mark code: every one within +-2 cycles of
  its ideal place counted from time zero, none missing and none extra, so
  the frames are back to back and nothing moves after the closing one;
- every frame beginning at the same level;
- the run long enough to show the closing transition.

From the decoder, the LTC decoder of sigrok pull request #136 (Simon
Wood), directory `ltc`, as `test/extra_decoders.sh` fetches it (commit
`176102a0`) into the round-2 Part B decoder folder, unchanged, run with
sigrok-cli 0.7.2 as `ltc:data=data` (its defaults: 25 fps, high frame rate
off), which is how the repository's chip-level test runs it:

- (a) on the adjusted capture (below): its Fields and Frame rows must be
  exactly `NoSync`, then for each frame sent, in order, every field of the
  four 16-bit words (time digits, user groups, time tens, drop frame,
  BGF1, the flag bits 11, 27, 43 and 59, the polarity bit included), `:
  Sync` and the time `HH:MM:SS:FF`; nothing more;
- (b) on the capture exactly as the chip drove it: `NoSync` (it locks on
  the first frame's sync word), then exactly the same rows for the second
  frame onwards.

## The adjustment it makes to what it hands the decoder

The decoder reads a frame's time only after it has locked on a sync word,
so on a capture as driven it never reads the first frame. For (a) the
judge hands it a copy of the capture moved 10000 samples later, with
everything before the first frame's first transition replaced by the line
at one level and then one ideal sync word (16 bits of biphase mark code)
whose last half bit ends exactly at that first transition, at the level the
chip held there. The chip's own changes from its first frame on are kept
exactly. Nothing else is changed. (b) is the unadjusted capture, so the
decoder also judges the chip's own waveform as it stands. The adjusted
part is never judged as the chip's: the waveform check holds the chip's
start of run to the sheet directly.

## What it does not check

- Analogue properties of real LTC (amplitude, rise time): the chip drives
  a logic pin.
- Whether the run's times count up: the host chooses each frame's time, and
  the cases include times out of order. The firmware does not compute
  times.
- Reverse play (the decoder reads the sync word backwards too): the sheet
  asks for forward only, and the exact transition list holds it to that.
- Anything on P1 to P7 at run time: they are inputs, which drive nothing,
  and run_args.txt must leave them so.

## Cases

Six fixed: the sheet's example; midnight with all user bits 0; the
largest digits (23:58:57:24) with all user bits 1; four frames counting
over an hour (09:59:59:22 to 10:00:00:00); six frames with alternating
user bits; three frames with times out of order. Then eight seeded random
runs of 1 to 6 frames, half counting up from a random time, half random
times. The polarity bit takes both values among the cases (selftest checks).
`N = 20000 + 40000 a frame + 10000`.

## Validation, before any firmware

`selftest.py 1 2 3` (output in `selftest_output.txt`), with a stand-in
`pe_sim` that runs `ideal_wave.py`, an ideal waveform generator that reads
the judge's TX words back into frames in its own code:

- passes: the ideal waveform (line high from reset), the ideal waveform
  with P0 driven low at cycle 1 first, and one with every transition 0 to 2
  cycles off its ideal place: 3 correct waveforms, on 3 seeds, all passed;
- fails: one user bit wrong, one mid-bit edge 3 cycles late, 501-cycle bits
  (drift), no polarity correction, no closing transition, one bit of gap
  between frames, fields most significant bit first, a wrong sync word,
  user groups and time swapped, seconds where the frames belong, first
  frame too early, too late, two changes before cycle 100, a glitch before
  the first frame, a stray pulse after the end: 15 broken waveforms, on 3
  seeds, all failed. The table records which check (waveform, decoder or
  both) caught each; the timing faults (late edge, drift, start window,
  stray pulse) are caught by the waveform check alone, as the decoder does
  not measure to 2 cycles.
- the sheet's example words, bits, polarity bit and transition count are
  the judge's; RATE matches the generator; run_args.txt with -tx, a prefix
  of -cycles, -stimulus, no P0 mode, P0 open-drain, P1 push-pull or two
  lines is refused;
- the real simulator, with two programs that are not LTC firmware (one
  never writes a pin, one sets P0 low once), written only into a temporary
  folder that is removed: every case fails cleanly.

## What was read in the repository

`flex/PREREG2.md`, `flex/PREREG.md`, `flex/RESULTS.md`, `flex/RESULTS2.md`,
`flex/census/ook/TASK.md`, `flex/census/ook/hidden/accept.py`,
`flex/census2/c2/hidden/accept.py` (parts), the first lines of
`flex/census2/c2/hidden/README.md`, `selftest.py` and
`selftest_output.txt`, `README.md` (via grep, the
protocol table and the lines around the LTC row), `test/test.py`
(`test_ltc_timecode` only, with a grep that listed matching lines of the
LTC2607 and LTC2422 tests), `test/sigrok.py`, `test/extra_decoders.sh`,
and the decoder `ltc/pd.py` and `ltc/__init__.py` in the decoder folder.
The LTC test's docstring and body show its own frames and user bits; none
of its times, user bits or schedule were taken into the sheet or the judge,
whose example and cases were written from SMPTE ST 12-1. Its clock (400 kHz)
was seen there and not used; the sheet's 1 MHz is the examiner's choice,
the README row giving none.
