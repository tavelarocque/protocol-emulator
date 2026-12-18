# Hidden test: RC-6 infrared receiver, mode 0

The examiner's side of round 3, Part B, for PREREG3's Part B line 7, "RC-6
infrared: receiver of the demodulated signal, mode 0 (`ir_rc6`)". The
programmer gets only the kit (`/Users/tavelarocque/census3-kits/rc6/`:
`isa.md`, `pe_sim`, `TASK.md`) and never sees this folder until the
firmware is handed in. No firmware for the chip was written for this test,
not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_rx.py` | an ideal RC-6 receiver in Python that reads a stimulus file and prints "rx" lines in `pe_sim`'s format, with named faults. Not chip firmware, and it shares no code with `accept.py` |
| `selftest.py` | checks the judge: the interface and the sheet's example, every result, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## The role, and why

RECEIVE, as PREREG3 fixes for all of Part B. The chip reads the output of a
36 kHz demodulating infrared receiver module (the carrier is removed by the
module, not the chip) and hands the host what each frame carries. One pin,
and edges at least about 270 us apart at 1 MHz: the protocol is within
reach. Nothing in the role is left out. RC-6 mode 0 has no parity or
checksum, so there is no damaged-check case, and the sheet says so; the
chip answers nothing on the wire.

## Clock, pins and host words, as TASK.md states them

- Core clock 1 MHz, one cycle 1 us. The repository's RC-6 row is a
  transmitter and gives no clock for a receiver; 1 MHz makes a unit about
  444 cycles, fine enough for every limit and short enough to simulate.
- P0 is the module's output, an input, active low (low while the carrier
  is seen, high when idle). P1 to P7 read 1. Every pin must stay an input:
  `run_args.txt` may not make a pin push-pull or open-drain.
- RX words on thread 0's FIFO ("rx" lines), two per frame, in order: word 1
  has the trailer (toggle) bit in bit 0, bits 15..1 zero; word 2 has the
  address in bits 15..8 and the command in bits 7..0. No word from thread 1
  ("rx1" fails). A repeated frame is reported each time.
- Word 1 is due no earlier than the start of the trailer bit (time zero +
  16 T, rounded), word 2 no earlier than the start of the last command bit
  (time zero + 50 T); both no later than 2000 cycles after the frame's end
  (time zero + 52 T).
- The host sends no words. The sheet carries the sentence "The host sends
  only the words defined above. All line coding, framing and timing must be
  done by the firmware."

Payload only: toggle, address and command are what the remote sends. The
start bit and the mode bits (always 1 and 000 here) are not reported. The
sheet's example: trailer 0, address 0x2A, command 0x5C gives 0x0000 and
0x2A5C.

## The signal, and its limits

From the public descriptions of RC-6 (a unit of 16 periods of 36 kHz,
444.444 us; leader 6 units mark, 2 units space; start bit 1; three mode
bits; a double-width trailer bit; 8 address and 8 command bits, MSB first;
a 1 is mark then space; 6 units of signal-free time after a frame) and a
Philips IR specification that gives the unit as 444.444 us +-1 %:

- The remote's unit T is 440.0 to 448.9 cycles, one value a run.
- Every mark starts on the remote's grid (rounded to a cycle) and ends from
  138 cycles early to 166 cycles late, independently: a demodulating
  module's pulse width tolerance, as Vishay's TSOP data sheets give it
  (tpi - 5/f0 < tpo < tpi + 6/f0, 139 and 167 us at 36 kHz, rounded in).
  The module's delay is constant and left out.
- Extremes in the fixed cases: T at -1 % and +1 %, each with every mark at
  the shortest and at the longest, and marks alternating between the two.

The judge checks its own signal against the sheet's table of mark and space
lengths, the unit range, the first frame's place and the gaps
(`check_limits`), in every case.

**Narrowings, each stated in TASK.md:**

- Mode 0 only, as PREREG3's line says. Every frame is well formed.
- Gaps: the next frame's time zero is at least 20 units after the previous
  frame's end, where RC-6 asks for 6. Reason: sigrok's `ir_rc6` decoder ends
  a frame with a timeout of 6 of its 444-sample units after the last edge,
  sometimes followed by a second one 6 units later (it depends on the
  parity of its edge count), and if the next leader begins 0.5 to 3.5 units
  after either timeout, the decoder treats the leader's first stretch as a
  data bit and loses that frame's synchronisation. Measured on two-frame captures: gaps of 8 to
  12 units broke 9 to 13 of 16, 14 units 27 of 48, 15 units 3 of 48;
  13 units and 16 to 188 units broke none. A held key repeats every 106.7 ms (188 units after the
  end), so 20 units is still tighter than any real repeat.
- Mark starts are exact (no jitter on the falls), because the data sheet's
  limit is on the pulse width.
- No noise, glitches, cut-off frames, other modes or other protocols on
  the line.

## The judge's decoder

sigrok-cli 0.7.2's packaged `ir_rc6` (libsigrokdecode 0.5.3,
`/opt/homebrew/share/libsigrokdecode/decoders/ir_rc6`), the decoder named
on PREREG3's line and the one the repository's own RC-6 tests use. The
judge removes `SIGROKDECODE_DIR` from the environment so the packaged
decoders are used. Options: `ir=P0`, `polarity=active-low` (the module's
output; the repository's transmit test reads the LED, active high). Nothing
in the decoder is changed.

**Adjustments to what the decoder is handed, and to what is taken from
it:**

- The stimulus is written as a VCD with a 1 us timescale (one sample per
  cycle, 1 MHz) and the same edges as the `-stimulus` file, plus a final
  timestamp at the run's last cycle. Nothing else is added or moved.
- The single-bit annotations ("0", "1") are not compared; every other
  annotation is.
- The decoder repeats its four header annotations (Synchronisation,
  Startbit, Field, Toggle) at exactly the same samples whenever the edge
  after the trailer bit completes no bit (for example trailer 0 followed by
  an address bit 0). An annotation identical in start, end and text to one
  already seen is dropped. Nothing else is filtered.

For every case it then requires the decoder's annotations to be exactly,
frame by frame and in order, "Synchronisation", "Startbit", "Field: 0",
"Toggle: t", "Address: AA", "Data: CC" with the values put in, each
starting inside its own frame; a case whose signal the decoder reads
otherwise is reported as a "stimulus:" failure, a fault of the test.

## What the judge does

For each of 16 cases (eight fixed, eight from the seed):

1. Builds the signal (above) and writes it as a `-stimulus` file of
   `CYCLE HEX` lines (`ff` or `fe`), P0 high from cycle 0, the first time
   zero between cycles 2000 and 20000, 1 to 6 frames, gaps from 20 units
   to about 121 ms (random cases pick the minimum about half the time),
   random content with held-key repeats (same frame, same toggle) and new
   presses (toggle flipped).
2. Checks the signal against the sheet's limits and has sigrok read it
   (above).
3. Runs `RUN_DIR/pe_sim run RUN_DIR/rc6.s -stimulus FILE -cycles N` with
   the flags of `run_args.txt` (in RUN_DIR as the working folder; a
   `-thread1 rc6_t1.s` is passed as RUN_DIR's file). N is the last frame's
   end plus 10000 cycles. No `-tx` or `-tx1` is given: the host sends
   nothing.
4. Requires the "rx" words to equal the expected words, in order, with
   nothing extra and none missing, each inside its window, and no "rx1"
   line at all. A simulator error or an exception in the judge is a
   failure.

The fixed cases: the sheet's example (nominal, no distortion); nominal
unit with bytes 00/00, FF/FF, 55/AA, AA/55, 80/01; T -1 % with every mark
138 us short; T +1 % with every mark 166 us long; T -1 % with every mark
166 us long; T +1 % with every mark 138 us short; marks alternately at both
extremes; a key held, six identical frames every 106.667 ms.

`run_args.txt` must be one line (empty allowed) of `-config`, `-mode`
(only `=in`), `-sampler`, `-bypass`, `-config1` and `-thread1 rc6_t1.s`,
each with a value; names may be shortened as `pe_sim` allows. `-tx`,
`-tx1`, `-cycles`, `-inputs`, `-stimulus`, `-lines`, `-help`, an
ambiguous prefix, a flag with no value, a `-thread1` naming another file
or a missing `rc6_t1.s` are setup failures.

After the case lines it prints, for the last case that passed,
`RATE bytes=<2 per frame: address and command> cycles=<cycles from P0's
first change to its last>`. The rate is the remote's, not the firmware's:
the line only says how long the last case was.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`, a minute or two).

The stand-in simulator (`ideal_rx.py` behind a wrapper named `pe_sim`)
decodes the judge's stimulus file from its edges alone, rounding each
stretch to whole units of 444.444 cycles, in code written apart from the
judge.

- Interface: the example words are 0x0000 and 0x2A5C, the sheet prints
  them and the host-words sentence, and the sheet's table of the example's
  marks, its stimulus lines and its N equal what `accept.py` builds.
- Results: 16 behaviours on 5 seeds, 80 verdicts, all as expected, none
  from the stimulus check. The three that must pass do: words 3 cycles
  after the middle edge that completes them; words in the very cycle of
  that edge; words 4 cycles after the start of the bit that completes them
  (units 16 and 50, with the unit the stand-in measures from the leader and
  start bit; the earliest allowed, within its estimate). The 13 broken ones
  all fail: the address and command word 2700 cycles after the last middle
  edge (late); that word at the middle edge of the last bit but one
  (early); that word 10 cycles before the last bit starts (too soon); one
  command bit wrong; the
  toggle inverted; the two words in the wrong order; address and command
  swapped; bits taken LSB first; a receiver that drops any frame with a
  stretch more than 100 us off a whole unit (a tolerance narrower than the
  module's, so it fails 15 of 16 cases); held-key repeats not reported
  again (fails only the cases with repeats, 7 of 16 on seed 1); one word
  extra; the last word missing; the words pushed by thread 1.
- Stimulus: separately, sigrok read every case of seeds 1 to 60 as
  intended (488 cases), and every case kept to the sheet's limits.
- RATE: for the ideal result the line equals the figure worked out from
  the last case on every seed (seed 1: `RATE bytes=6 cycles=204331`).
- Hand-in rules: 6 good `run_args.txt` files accepted (empty, `-config`,
  `-mo` shortened, `-sampler` with `-bypass`, `-thread1 rc6_t1.s` with
  `-config1`, timeout settings); 15 bad ones refused as setup failures
  (`-tx`, `-tx1`, `-stimulus`, `-cycles`, `-inputs`, `-s`, `-c`,
  `-lines`, `-help`, `-mode 0=pp`, `-mode 3=od`, `-thread1 other.s`,
  `-config` with no value, two lines, `-thread1 rc6_t1.s` with the file
  missing).
- The real simulator: the kit's `pe_sim`, with a one-instruction program
  that loops on itself (not RC-6 firmware). It accepted the command line
  and the stimulus file, and all 16 cases failed cleanly ("0 words
  pushed"), with no RATE line.

## What the judge does not check

- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must put
  the real simulator into the run folder.
- `run_args.txt` may set configuration registers and the bit sampler.
  Those are the chip's hardware, not the instruction set; read `notes.md`
  and the line when hand-ins are compared.
- Pins' output register is not looked at: every pin must be an input, so
  the chip drives nothing whatever it writes.
- The signal is clean: no glitches, no jitter on mark starts, no frames of
  other modes, no cut-off frames, no gaps under 20 units. A firmware that
  breaks on those still passes.
- The bit decisions are tested only inside the sheet's ranges.
- The host is never slow: the simulator pops the RX FIFO every cycle.

## Is a fully on-chip solution feasible?

Not shown: no firmware was written. My view from `isa.md` is yes. At 1 MHz
the shortest stretch P0 can show is 273 cycles and the ranges of 1, 2 and
3 units are separated by about 100 cycles (616 against 713, 1065 against
1153), so a thread that measures each stretch with a count-down loop on X
or Y that samples the pin each pass (or a timed `wait`) and compares it
with thresholds near 1.5 and 2.5 units has a margin of tens of cycles;
the leader (over 2500 cycles) is easy to tell. A thread can also skip the
measurement and sample a fixed time after each middle edge, if it handles
the double-width trailer bit apart. The awkward points are that the
Manchester layout needs the current half-bit position and level carried
across merged stretches (registers are few: X, Y, the ISR count with
`!isrf` as a bit counter, and the flow of control), that one `timeout` and
`timeout_vector` serve every timed wait, and that the two words need the
toggle bit kept while the 16 data bits are shifted in. The bit sampler is
less suited, as the trailer bit's half-width differs from the rest. All of
this should fit in a few tens of instructions in one 64-word page, and
every count fits 16 bits.

## Repository files the examiner opened

`flex/census3/EXAMINER3.md`, `flex/PREREG3.md`, `flex/PREREG2.md`,
`flex/PREREG.md`, `flex/census/ook/TASK.md`, `flex/census/dcf77/TASK.md`,
`flex/census/dcf77/hidden/README.md`, `flex/census/dcf77/hidden/accept.py`,
the start of `flex/census/dcf77/hidden/selftest.py`,
`flex/census2/c2/TASK.md` (the first part), `flex/census2/partB/can/TASK.md`,
the start of `flex/census2/partB/can/hidden/README.md`, the README's RC-6
lines (the table row is the transmitter's), the RC-6 decoder calls in
`test/test.py` (grep hits and the lines around the two `ir_rc6` decoder
calls; these also showed that test's payload and expected annotations,
which were not used), the start of `test/sigrok.py` and of
`test/extra_decoders.sh`. Directory listings of the templates showed
hand-in file names (`can.s`, `dcf77.s`) but no firmware was opened, and a
filesystem search listed `ir_rc6` decoder folders under `test/` by name
only.

## Changes after review

The review (`../../REVIEW3_B.md`, section rc6, item 9) found the earliest
push times stricter than needed: word 1 could not be pushed before the
trailer bit's middle edge (unit 18) nor word 2 before the last command
bit's middle edge (unit 51), so a correct receiver that reads a bit from
its first half and pushes at once would fail, and the sheet gave no reason.
Changed:

- `accept.py`: the earliest cycles are now time zero + round(16 T) for
  word 1 and time zero + round(50 T) for word 2 (`Frame.words`), and the
  docstring says so. Nothing else in the judge changed.
- `TASK.md`: the timing paragraph gives the same bounds, with their reason
  (the earliest moment from which the completing bit can be read), and the
  example's windows are now cycles 7111 and 22222 after time zero (were
  8000 and 22667); the latest, 25111, is unchanged.
- This README: the host-words summary and the validation figures.
- `ideal_rx.py`: two behaviours added at the new bound, `first_half`
  (pushes 4 cycles after units 16 and 50, must pass) and `too_soon` (the
  address and command word 10 cycles before unit 50, must fail). The
  existing `early` fault (at unit 49) still fails.
- `selftest_output.txt`: rerun on seeds 1, 2, 3, 7 and 11, `SELFTEST PASS`.

The review's cross-cutting note X1 (pin-mode values) lists this judge among
those that already refuse every variant; nothing changed for it.
