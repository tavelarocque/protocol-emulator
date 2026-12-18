# Hidden test: Wiegand receiver

The examiner's side of round 3, Part B, for the protocol `wiegand`, PREREG3
Part B line 16: "Wiegand: receiver, 26 and 34 bits (`wiegand`)", drawn
sixth in `flex/census3/B/ORDER3.md`. The programmer gets only the kit
(`/Users/tavelarocque/census3-kits/wiegand/`: `isa.md`, `pe_sim`,
`TASK.md`) and never sees this folder until the firmware is handed in. No
firmware for the chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_rx.py` | an ideal Wiegand receiver in Python that reads a stimulus file and prints "rx" lines, with named faults. Not chip firmware; it shares no code with `accept.py` |
| `selftest.py` | checks the judge: the interface, the stimulus check, every result, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `README.md` | this file |

## The role

RECEIVE, as the line says: the chip reads the two data lines of a Wiegand
card reader and hands the host the card data. Both formats the line names
are in: 26 bits (the H10301 layout, 8-bit facility and 16-bit card number)
and 34 bits (16 and 16), each with a leading even parity bit over the first
half of the data and a trailing odd parity bit over the second half. The
chip answers nothing on the wire (Wiegand has no answer), so no pin is
driven and no answer is checked.

Left out, and said so in the sheet: frames of any other length or cut
short, pulses on both lines at once, bounce and noise. The standard
(SIA AC-01) fixes pulse width (20 to 100 us) and pulse interval (200 us to
20 ms) but no pause between frames; the sheet fixes 50 to 150 ms, so the
end of a frame (more than 20 ms without a pulse) is never a slow bit, and
so the decoder (below) can separate frames.

## Clock, pins and host words, as TASK.md states them

- Core clock 1 MHz, one cycle 1 us. Chosen so that every limit fits a
  16-bit count (20 us = 20 cycles, 20 ms = 20000, 40 ms = 40000) and a run
  of up to a few million cycles simulates in about a second. The chip may
  run from a faster clock with a larger `clkdiv` (a divider slows a
  thread down); nothing about the protocol gets easier.
- P0 = DATA0, P1 = DATA1, inputs (required; `-mode 0=` or `1=` anything but
  `in` is refused). Idle high; a 0 is a low pulse on DATA0, a 1 on DATA1.
  P2 to P7 read 0 and are ignored.
- TX words: none. The host sends nothing.
- RX words, thread 0's FIFO only ("rx"; "rx1" is ignored), three per frame:
  the first 16 data bits (frame bits 2 to 17, first bit in bit 15); the
  remaining 8 or 16 data bits right-justified; a status word (bit 0: 34-bit
  frame; bit 1: leading parity wrong; bit 2: trailing parity wrong). The
  parity bits themselves are never reported: payload only. A frame with a
  wrong parity bit still gets all three words, data as received.
- Each word is due between the start of its frame's first pulse and 40 ms
  after the start of its frame's last pulse.
- The sheet's examples: data 0x413039 in 26 bits gives 0x4130, 0x0039,
  0x0000; 0x12345678 in 34 bits gives 0x1234, 0x5678, 0x0001; the 26-bit
  frame with its last bit inverted gives 0x4130, 0x0039, 0x0004.

The word layout (first 16 data bits, then the rest) is the data as one
number cut at a fixed place, so the host gets facility and card number
with one shift; the place does not depend on the frame's length, which the
chip learns only when the frame has ended. The sheet says "The host sends
only the words defined above. All line coding, framing and timing must be
done by the firmware."

## The judge's decoder

PREREG3 names sigrok's `wiegand`. It is packaged with sigrok-cli 0.7.2
(libsigrokdecode 0.5.3, here
`/opt/homebrew/Cellar/libsigrokdecode/0.5.3_2/share/libsigrokdecode/decoders/wiegand/pd.py`),
so `accept.py` runs it with `SIGROKDECODE_DIR` removed from the
environment. The repository's own chip-level test
(`test/test.py`, `test_wiegand`) runs it as `wiegand:bitwidth_ms=1` on
channels `d0` and `d1`, with the packaged decoders (no `extra=True`). The
decoder is unchanged; there is no diff.

What it is handed, and every adjustment:

- A VCD built from the judge's own stimulus (the levels it plays into P0
  and P1), not from the chip: in a receiver test the decoder judges the
  input. One sample per cycle (timescale 1000 ns), channel D0 from P0 and
  D1 from P1, levels as they are, ending at the run's last cycle.
- Options `active=low` (its default) and `bitwidth_ms=32` instead of the
  repository test's 1. The decoder ends a frame `bitwidth_ms` after its
  last pulse began and calls a pulse longer than that "invalid". Its
  options are 1, 2, 4, 8, 16 and 32 ms; 32 is the only one longer than the
  standard's 20 ms maximum interval, and the sheet's 50 ms minimum gap
  between frames is longer than 32.

What it does not do: it checks no parity and no length, and it reads both
lines low as "invalid". The judge checks parity and length itself (it
builds the frames), and never sends both lines low.

## What the judge does

For each of 17 cases (nine fixed, eight from the seed) it:

1. Builds the frames (random data, or fixed), sets their parity bits, and
   inverts one or both on the cases that damage them; lays out the pulses
   with the case's widths and intervals and the gaps between frames, and
   writes the stimulus (`CYCLE HEX`, bit 0 P0, bit 1 P1, idle 0x03).
2. Runs sigrok on the same signal and requires its frame annotations to
   be exactly "26 bits ..." or "34 bits ..." with the case's bits, one per
   frame, in order, each starting at the frame's first pulse, and its bit
   annotations to be exactly the case's pulses; nothing else (no
   "invalid"). A difference is reported as `stimulus:` and is a fault in
   the test, not in the hand-in; it never happened.
3. Runs `RUN_DIR/pe_sim run RUN_DIR/wiegand.s -stimulus FILE -cycles N`
   plus `run_args.txt`, in RUN_DIR. N is the last pulse's start plus 60 ms.
4. Requires the "rx" words to equal the expected words, in order, three per
   frame, none missing or extra, each inside its window.

The fixed cases: the sheet's examples (two 26-bit frames, one with a bad
trailing parity bit, and the 34-bit one, 50 us pulses 2 ms apart); the
fastest (20 us pulses, 200 us intervals, four frames 50 ms apart, first
pulse at 2 ms); the slowest (100 us pulses, 20 ms intervals, 150 ms gap,
first pulse at 50 ms); 100 us pulses at 200 us intervals; 20 us pulses at
20 ms intervals; intervals alternating 20 ms and 200 us with widths
alternating 20 and 100 us; parity damaged (leading, trailing, both, in both
lengths, six frames); data all 0s, all 1s and half of each in both lengths;
every width and interval drawn on its own. The random cases have 1 to 4
frames of either length, steady or per-pulse timing anywhere in the
limits (log-uniform intervals, each end of each range drawn about 8 % of
the time), gaps of 50 to 150 ms, and about 30 % of frames with a damaged
parity bit.

`run_args.txt` must be one line (empty is allowed) of `-config`, `-mode`,
`-sampler`, `-bypass`, `-config1` and `-thread1 wiegand_t1.s` with values,
names shortened as `pe_sim` allows (an exact name, or else a prefix of
exactly one flag). `-tx`, `-tx1`, `-cycles`, `-inputs`, `-stimulus`,
`-lines`, `-help`, an ambiguous or unknown flag, a missing value,
`-thread1` naming any other file or a missing one, a `-mode` value not of
the plain form `P=pp|od|in` (one digit 0 to 7, the mode in any case), and
P0 or P1 made anything but an input are setup failures. `notes.md` must be present. After
the case lines it prints, for the last case that passed, `RATE
bytes=<data bits of its frames / 8> cycles=<cycles from the first to the
last change of the lines>`; the rate is the reader's, not the firmware's. A
simulator error or an exception inside the judge is a failure, never a
pass.

## Validation

    python3 -B selftest.py 1 2 3

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`, about four
minutes).

- Interface: `accept.words_for` gives the sheet's three examples, the
  judge's frames have the sheet's bits, parity included, the sheet's
  example stimulus lines and N are the judge's (and sigrok reads that
  signal), and the sheet prints the host-words sentence and no em-dash.
- Stimulus check: a case as built passes it; the same case with one pulse
  moved to the other line, or with two frames 25 ms apart (inside the
  decoder's 32 ms), is caught. So sigrok's verdict depends on the signal.
- Results: 17 results on 3 seeds, 51 verdicts of 17 cases each, all as
  expected. The four that must pass do: the ideal (words 30 ms after a
  frame's last pulse); each word as soon as its bits are in (the earliest
  a receiver can); every word exactly 40 ms after the last pulse (the
  latest allowed); the ideal plus words from thread 1, which are ignored.
  The 13 broken ones all fail: one frame's words 1 us late; one data bit
  inverted; parity never checked; the two parity flags swapped; both
  lengths' parity split after 12 data bits; the 34-bit flag never set; a
  frame ended after 15 ms of silence (a timing tolerance broken: splits
  20 ms intervals); pulses under 25 us not seen (a pulse width limit
  broken); the data words swapped; parity bits left in the data words; the
  last word dropped; one word extra; the words pushed by thread 1 instead
  of thread 0. No verdict came from the stimulus check, the simulator or
  the judge itself: sigrok agreed with the signal in every case.
- RATE: for the ideal result the line equals the figure worked out from the
  last case's own stimulus, on every seed (seed 1: `RATE bytes=15
  cycles=868954`).
- Hand-in rules: five good `run_args.txt` lines (every allowed flag, an
  empty line, shortened names, `-thread1 wiegand_t1.s` with the file) were
  accepted; 23 bad ones (P0 or P1 an output, written plainly or as
  `1=PP`; `-mode` values `0x0=pp`, `+0=od`, `00=pp`, `' 0=pp'`, `0x2=pp`
  and `8=pp`; `-stimulus`, `-s`,
  `-cycles`, `-inputs`, `-tx`, `-tx1`, `-lines`, `-help`, ambiguous `-c`
  and `-con`, `-thread1` naming another file or a missing one, two lines,
  a flag with no value) and a hand-in without `notes.md` were each refused
  as a setup failure.
- The real simulator: the kit's `pe_sim` behind a wrapper, with a
  one-instruction program that loops on itself (not Wiegand firmware), and
  `-mode`, `-sampler`, `-bypass`, `-config` and `-config1` in
  `run_args.txt`. It accepted the command line and the stimulus files, and
  all 17 cases failed cleanly ("0 words pushed"), with no RATE line.

The stand-in simulator (`ideal_rx.py` behind a wrapper named `pe_sim`)
reads the judge's stimulus file and decodes it from the edges alone, in
code written apart from the judge: it never sees the frames the judge put
in. So a correct result passes only if the judge's signal, the judge's
expected words, the stand-in's reading of the sheet and sigrok's decoder
all agree.

## Changes after review

The reviewer (`flex/census3/B/REVIEW3_B.md`, "wiegand: FIX (X1 only)")
found that the judge's `-mode` check matched `(\d+)=(\w+)` loosely, so
`-mode 0x0=pp` or `-mode +0=od`, which `pe_sim` reads as pin 0 (it takes
any OCaml integer and any letter case), got past the rule that P0 and P1
stay inputs. Now `accept.py` refuses any `-mode` value that does not match
`^[0-7]=(pp|od|in)$`, case-insensitively, and then applies the pin rule to
the parsed pin and lower-cased mode. The self-test gained seven refusals
(`0x0=pp`, `+0=od`, `00=pp`, `1=PP`, `' 0=pp'`, `0x2=pp`, `8=pp`) and one
acceptance with an upper-case mode (`1=IN`); it was rerun on seeds 1 to 3,
`SELFTEST PASS`, and `selftest_output.txt` replaced. Every other verdict is
as before. Nothing in the sheet changed. Also corrected here, as the
review noted: this file's sentence on `clkdiv` had its direction backwards.

## What the judge does not check

- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must put
  the real simulator into the run folder themselves.
- `run_args.txt` may set configuration registers, the bit sampler and the
  input bypass. Those are the chip's hardware, not the instruction set;
  read `notes.md` and the line when hand-ins are compared.
- What the chip drives on P2 to P7 (it may use them, between its threads
  for instance), and anything thread 1 pushes.
- Clean signals only: no bounce, glitches, overlapping pulses, frames of
  other lengths or cut short, and no gap under 50 ms. A real reader can
  give some of those; the sheet promises none of them, so firmware that
  breaks on them still passes.
- The end-of-frame rule is tested only between 20 ms (the longest
  interval) and the 40 ms deadline: any silence threshold that ends frames
  in time passes.
- The host is never slow: the simulator pops the RX FIFO every cycle.

## Is a fully on-chip solution feasible?

Not shown: no firmware was written. My view from `isa.md` is yes, but it is
not trivial. Timing is easy: at 1 MHz the shortest pulse is 20 cycles, and
the 20 to 40 ms end-of-frame window fits the 16-bit `timeout` or a 16-bit
count. Two things take care. A timed `wait` watches one pin, and a bit can
come on either of two, so the program either polls both lines in a loop
that keeps its own count, or merges them (thread 1 can drive a spare pin).
And the registers are few for the data: a 34-bit frame does not fit the
16-bit ISR, so the first data word has to go out during the frame (the word
layout allows it), and the two parity checks split the data after 12 or 16
bits, which is known only when the frame ends, so the parity at both
places has to be kept (or the CRC register used as a parity counter, which
freezes once read). I expect a program of a few tens of instructions; the
likeliest failure is the parity and register bookkeeping, not the timing.

## Repository files the examiner opened

`flex/PREREG3.md`, `flex/PREREG2.md`, `flex/PREREG.md`;
`flex/census/ook/TASK.md`; `flex/census/dcf77/TASK.md` and its `hidden/`
`README.md`, `accept.py`, `ideal_rx.py`, `selftest.py`;
`flex/census2/partB/can/TASK.md` and part of its `hidden/README.md`;
`README.md` (the Wiegand row of the protocol table, and the lines giving
the chip's clock); `test/test.py` (a search for "wiegand", and
`test_wiegand`, lines 3335 to 3362, for the decoder's name, option and
channels); the first 150 lines of `test/sigrok.py`; the first 40 lines of
`test/extra_decoders.sh`. Directory listings of the template folders showed
the names of their hand-in `.s` files; none was opened. The search of
`test/test.py` also printed the signature lines of the repository's
receive test (its helper's default pulse and interval, and the widths of
its calls); nothing of it was used: the sheet's timing is the standard's
limits, and its data and frames are this examiner's. `flex/census2/c2/`
was not read (its role, driving a bus and reading replies, is not this
one's). Outside the repository: the packaged decoder's `pd.py` named
above, the kit's `isa.md` and `pe_sim run -help`.
