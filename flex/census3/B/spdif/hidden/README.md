# Hidden test: S/PDIF receiver (round 3, Part B, `spdif`)

The examiner's side of round 3's census for PREREG3's Part B line 12,
"S/PDIF: receiver of biphase-mark audio frames (`spdif`)". The programmer
gets only the kit (`/Users/tavelarocque/census3-kits/spdif/`: `isa.md`,
`pe_sim`, `TASK.md`) and never sees this folder until the firmware is
handed in. No firmware for the chip was written for this test, not even as
a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_rx.py` | an ideal S/PDIF receiver in Python that reads a stimulus file and prints "rx" lines, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, every result, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## The role

RECEIVE, as PREREG3 fixes it: the chip reads the biphase-mark stream on one
pin and hands the host each subframe. Nothing is driven and nothing has to
be answered on the wire, so the receiver's whole job is the line code, the
framing and the parity check.

Left out, each stated in TASK.md with its reason: other sample rates (the
sheet fixes 48 kHz, the fastest of 32, 44.1 and 48 kHz, so no rate
detection); variable-pitch Level III sources (12.5%); glitches, loss of
lock in mid-stream and any break other than the end of the stream.

## Clock, pins and host words, as TASK.md states them

- Core clock 50 MHz, one cycle 20 ns. One UI (half a time slot) is 8.138
  cycles, a time slot 16.28, a subframe 520.8.
- P0 is the input and must stay one (`-mode 0=pp` or `0=od` is refused).
  Other pins read 0 and are not looked at. There are no TX words.
- RX words, thread 0 only: two per subframe, from the run's first B
  preamble on, in order. Word 1 is bits 15..0 of the 24-bit sample (slots
  4 to 19). Word 2: bits 7..0 the sample's bits 23..16, bit 8 V, bit 9 U,
  bit 10 C, bit 11 set when the parity is wrong, bit 12 set in subframe 2
  (preamble W), bit 13 set on a B preamble, bits 15..14 zero. The sheet's
  example gives 0x3456, 0x2212, 0xDCBA, 0x1DFE.
- Each word is due no earlier than its subframe's first edge and no later
  than 600 cycles (12 us, a little over one subframe) after the edge that
  ends its slot 31.
- Payload only: the sample and V, U, C as received, and the result of the
  parity check, which PREREG3 requires the sheet to define. The parity bit
  itself is not passed on.

## The decoder

sigrok's `spdif`, the one packaged with sigrok-cli 0.7.2 (libsigrokdecode
0.5.3, `/opt/homebrew/Cellar/libsigrokdecode/0.5.3_2/share/libsigrokdecode/decoders/spdif/pd.py`),
run with no SIGROKDECODE_DIR, unchanged. The repository has no S/PDIF test
or firmware and no README row for it, so nothing of the repository's was
read for this protocol beyond `test/sigrok.py` and `test/extra_decoders.sh`
(how decoding is run).

## What the judge does

For each of 17 cases (nine fixed, eight from the seed) it:

1. Builds the stream: frames of two subframes, preambles B (frame 0 of a
   block), M and W, 24-bit samples, V, U, a consumer channel-status block
   in C (a different one per subframe: the channel number differs), even
   parity, coded as biphase mark in UI slots, laid on a grid of 8.138
   cycles scaled by the case's rate error (up to 1000 ppm either way), each
   edge moved by up to 1 cycle and rounded to a whole cycle. The run joins
   part way through a frame that is not a block start, then 2 to 190 whole
   frames, then frame 0 of a block, from which every subframe is reported,
   then one last edge and 4000 quiet cycles.
2. Writes the same signal as a VCD and runs
   `sigrok-cli -P spdif:data=P0 -A spdif`. For every subframe to be
   reported it requires the decoder's record (from its preamble annotation
   to its `Audio`, `V`/`E`, `S:`, `C:` and `P:` annotations) to give the
   preamble letter, the 24-bit sample, V, U, C and the parity bit the test
   put there, starting at the same cycle as the test's preamble, with no
   record missing or extra from the first B to the end. So the input is
   S/PDIF as an independent decoder reads it. The decoder does not check
   parity; the parity bit it reads is compared with the one sent, damaged
   or not.
3. Runs `RUN_DIR/pe_sim run RUN_DIR/spdif.s -stimulus FILE -cycles N` and
   the flags of `run_args.txt`, in RUN_DIR. N is the last edge plus 4000.
4. Requires the "rx" words to equal the expected words, in order, none
   missing and none extra, each pushed inside its window; and no "rx1"
   word at all.

The fixed cases: all-zero samples; full-scale and alternating-bit samples;
1000 ppm slow and 1000 ppm fast, each with every edge moved the whole cycle
early and late in turn (levels of 6 to 11, 14 to 19 and 22 to 27 cycles
all occur); a 997 Hz sine on both channels with every V set; parity damaged
in 5 subframes (the first among them); the run joined 190 frames before the
block start; 197 frames across a block boundary (two B preambles, two
damaged parities); a run joined in the first cycle of a frame with no
jitter. The random cases draw 3 to 40 frames, 2 to 40 frames before the
block start, a rate error up to 1000 ppm, random jitter, and in about half
of them 1 to 3 damaged parities.

`run_args.txt` must be one line (empty is allowed) of `-config`, `-mode`,
`-sampler`, `-bypass`, `-config1` and `-thread1` flags with values;
every `-mode` value must match `^[0-7]=(pp|od|in)$` (any case) and P0's
must be `in`; `-thread1` may name only `spdif_t1.s`, which must be in RUN_DIR, and is
passed as an absolute path. Anything else (`-stimulus`, `-inputs`, `-tx`,
`-tx1`, `-cycles`, `-lines`, an ambiguous prefix) is a setup failure. Flag
names may be shortened as `pe_sim` allows. After the case lines it prints,
for the last case that passed, `RATE bytes=<3 per reported subframe>
cycles=<from the first reported subframe's first edge to the stream's last
edge>`. The rate is the protocol's own, so the line measures nothing about
the firmware. A simulator error or an exception inside the judge is a
failure, never a pass.

## Every adjustment to what the decoder is handed

- **Two samples a cycle.** VCD has no 20 ns unit, so the VCD's timescale is
  10 ns and every cycle is two samples (100 MHz). Only the time base
  changes; the decoder's thresholds are ratios of measured widths.
- **The capture starts one sample before the stream's first edge.** The
  decoder throws away its first edge but measures its first width from
  sample 0, not from that edge; from a capture that starts at cycle 0 it
  took the time before the first edge as a pulse and recovered a wrong
  clock (without this adjustment it misread all 17 cases of seed 1). Starting the VCD where a logic analyser triggered on the
  first edge makes the first width the real one. The judge maps the
  decoder's samples back to cycles.
- **No jitter in the first 1100 cycles of the stream.** The decoder sets its
  two thresholds once, from the first three distinct pulse widths it sees.
  With jitter on those three, it can put a threshold where a jittered 2 UI
  level reads as 3 UI and crash (without the clean start, 92 of the 232
  random cases of seeds 1 to 29 were misread). The first 1100 cycles are before the first
  reported subframe (at least two whole frames come first), and their edges
  are still at whole cycles, within the sheet's limits.
- **Records before the first B are ignored.** Joining a stream part way,
  the decoder may lock on part of a subframe ("Unknown Preamble") before it
  settles. Only the reported subframes are compared.

Nothing in the decoder was changed.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`, about two
minutes).

The stand-in simulator (`ideal_rx.py` behind a wrapper named `pe_sim`)
reads the judge's stimulus file and decodes it from the edges alone, in
code written apart from the judge's generator: it never sees the samples or
flags the judge put in. So a correct result passes only if the judge's
stream, the judge's expected words, the stand-in's reading of the sheet and
sigrok's decoder all agree.

- Interface: `accept.words` gives the sheet's example words, and the sheet
  prints them and the host-words sentence.
- Results: 20 results on 5 seeds, 100 verdicts, all as expected. The three
  that must pass do: both words 3 cycles after the subframe's end edge (the
  ideal); word 1 at the subframe's first edge and word 2 at its end edge
  (the earliest allowed); both 600 cycles after the end edge (the latest
  allowed). The 17 broken ones all fail: the last word 601 cycles late;
  one sample bit inverted; samples taken MSB first; the parity flag never
  set (fails only the cases with damage, as it should); the raw parity bit
  in bit 11; the B flag only on the first B (fails only the block-boundary
  case); bit 12 never set; U left out; the subframes before the first B
  reported; a 1 UI level of 10 cycles or more read as 2 UI (a timing
  tolerance too tight: fails every case with jitter); a 3 UI level only
  from 25 cycles; the last subframe not reported; the last word dropped;
  one word extra; one word twice; two words swapped; a word from thread 1.
  No verdict came from the stimulus check: sigrok agreed with the stream
  in every case. Separately, the stimulus check alone passed on every case
  of seeds 1 to 119.
- RATE: for the ideal result the line equals the figure worked out from the
  last case's own stimulus, on every seed (seed 1: `RATE bytes=210
  cycles=36471`).
- Hand-in rules: six good `run_args.txt` files (with `-config`, empty,
  `-mo` shortened with another pin push-pull, `-sampler` and `-bypass`,
  `-thread1 spdif_t1.s` with `-config1`, `-mode 0=IN -mode 2=Od`) were
  accepted; twenty bad ones were refused as setup failures (`-thread1`
  with the file missing or another name, P0 push-pull, P0 open-drain,
  `-mode` values `0x0=pp`, `+0=od`, `00=pp`, `0=PP`, `8=pp`, `1=xx`,
  `-stimulus`, `-s`, `-cycles`, `-inputs`, `-tx`, `-tx1`, `-lines`, an
  ambiguous `-c`, two lines, a flag with no value).
- The real simulator: the kit's `pe_sim` behind a wrapper, with a
  one-instruction program that loops on itself (not S/PDIF firmware), once
  alone and once also as `spdif_t1.s` on thread 1 with `-bypass`. It
  accepted the command line and the stimulus file, and all 17 cases failed
  cleanly ("0 words pushed"), with no RATE line.

## What the judge does not check

- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must put
  the real simulator into the run folder themselves.
- `run_args.txt` may set configuration registers and the bit sampler.
  Those are the chip's hardware, not the instruction set; read `notes.md`
  and the line when hand-ins are compared.
- One rate (48 kHz within 1000 ppm), jitter only up to 1 cycle before
  rounding, a clean stream: no glitches, no slow wander, no rate change,
  no break in mid-stream. A real receiver meets all of those; the sheet
  promises none of them, so a firmware that breaks on them still passes.
- Channel status and user data are not interpreted: they are passed on.
- Pins the firmware drives, other than P0's mode, are not looked at.
- The host is never slow: the simulator pops the RX FIFO every cycle.

## Is a fully on-chip solution feasible?

Not shown: no firmware was written. My view from `isa.md` is yes, but it
is the tightest of the receivers I would expect in this list, as PREREG3
predicted. The bit decision is simple: every time slot starts with an
edge, so a thread that waits for that edge, lets about 1.5 UI (12 cycles)
pass, and reads the pin knows the bit (changed means 1) and which level the
next edge will go to. That is a handful of instructions in a 16-cycle time
slot, with the next edge only about 4 cycles after the read, so the loop
must be short and branch on the level it read (`mov` from `pins` and a
`jmp !x`, or two copies of the loop for the two levels). A preamble shows
as an edge that does not come 2 UI after the last one, which a `wait` with
`timeout` set near 2.5 UI finds; telling B, M and W apart takes two more
reads at fixed times, and slot 4's edge restarts the loop. The parity can
come from the CRC register (`crc_poly` 1, `crc_in`), as `isa.md` describes.
The awkward points are counting 28 bits while also holding the preamble's
kind until word 2 is built (two scratch registers, one of them needed to
read the pin), so the kind is likeliest kept in the flow of control, and
getting slot 4's edge after the preamble, where the loop has to rejoin with
the right level expected. The bit sampler hands out levels, not
transitions, so it does not remove the decision for biphase mark, though in
NRZ mode at one UI it could time the edges. Program size: perhaps 50 to 100
instructions, inside the 256 words of a thread.

## Changes after review

The reviewer (`../../REVIEW3_B.md`, the spdif section) found that the judge
checked `-mode` only for values of the form digits, `=`, word characters,
so values `pe_sim` also obeys, such as `0x0=pp` and `+0=od`, got past it
and could drive P0, which the sheet says must stay an input. `accept.py`
now refuses any `-mode` value that does not match `^[0-7]=(pp|od|in)$`
(case-insensitive) and still requires P0's to be `in`. `selftest.py`
gained seven `run_args.txt` checks: `0x0=pp`, `+0=od`, `00=pp`, `0=PP`,
`8=pp` and `1=xx` refused, `0=IN` with `2=Od` accepted. The self-test was
rerun on seeds 1, 2, 3, 7 and 11: `SELFTEST PASS`, nothing wrong
(`selftest_output.txt`). Nothing else changed; TASK.md is unchanged.
