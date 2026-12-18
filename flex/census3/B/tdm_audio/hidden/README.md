# Hidden test: TDM audio receiver (round 3, Part B, `tdm_audio`)

The examiner's side of the round-3 census for PREREG3's Part B line "TDM
audio: receiver, the host choosing the slot count (`tdm_audio`)". The
programmer gets only the kit (`/Users/tavelarocque/census3-kits/tdm_audio/`:
`isa.md`, `pe_sim`, `TASK.md`) and never sees this folder until the
firmware is handed in. No firmware for the chip was written for this test,
not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_rx.py` | an ideal TDM receiver in Python that reads a stimulus file and the TX word and prints "rx" lines, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the sheet's example, sigrok on 40 seeds, every result, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## The role

RECEIVE, as PREREG3 fixes it. The chip listens to a sender that drives all
three wires, its bit clock included, and hands the host slots 1 to N of
each frame, N being the host's choice. It drives no pin and answers
nothing on the wire. Nothing of the role is left out. TDM audio has no
parity or CRC, so there is no damaged-check case.

"The host choosing the slot count" is read as real TDM receivers use it:
the frame on the wire has M slots (1 to 8, not told to the chip), the host
sets N, from 1 to M, and the chip keeps the first N slots of every frame
and drops the rest, which other devices on the link own. N = M occurs.

## Clock, pins and host words, as TASK.md states them

- Core clock 50 MHz, one cycle 20 ns.
- P0 BCLK, P1 FS, P2 DATA, all inputs (required: a `-mode` that makes any
  of them push-pull or open-drain is refused at setup). P3 to P7 read 0
  and are ignored. The order is the decoder's own channel order.
- TX: one word, bits 3..0 = N (1 to 8), the rest 0, given to thread 0
  (`-tx`) and to thread 1 (`-tx1`).
- RX: one word per reported slot on thread 0's RX FIFO: the 16-bit sample,
  first bit (MSB) in bit 15. In order, nothing else. `rx1` lines are
  ignored. Each word is due no earlier than the rising edge of BCLK of the
  slot's last bit and no later than floor(16 T) cycles after it (one slot
  time; 260 to 1562 cycles).
- The sheet says: "The host sends only the words defined above. All line
  coding, framing and timing must be done by the firmware."

## The stream, and the limits it varies over

Written from the format's rules (one-bit-delay TDM, as TI's and ADI's codec
data sheets describe "DSP mode A" / TDM with a data delay of one bit) and
from what the decoder reads. Per run, fixed:

- BCLK frequency f, 512 kHz to 3.072 MHz (T = 16.28 to 97.66 cycles, not
  a whole number in general; every edge rounded to the nearest cycle).
- BCLK high for 40 % to 60 % of each period.
- DATA and FS change 0 to 40 ns (0 to 2 cycles) after each falling edge of
  BCLK; the receiver reads on the rising edge.
- M slots of 16 bits a frame (1 to 8), N (1 to M).
- FS high for w bit clocks, 1 to 16M - 1, rising in the last bit of the
  frame before (one bit ahead of slot 1's MSB).
- A lead-in of 2 to 160 bit clocks with FS low, the first FS rise seen no
  earlier than cycle 200; 1 to 6 whole frames; then either a stop at the
  frame's end or one more FS rise and 0 to 16M - 1 more bits (whole slots
  of that frame are reported, a slot cut short is not). After the last
  bit's rising edge BCLK falls once more and stays low; DATA and FS go low.

The 16 cases (8 fixed, 8 from the seed) reach every extreme: the sheet's
example; 3.072 MHz with 8 of 8 slots, FS one bit, BCLK high 40 %, changes
2 cycles late and the earliest first FS rise allowed; 3.072 MHz, high
60 %, changes at the falling edge, FS 63 bits (16M - 1); 512 kHz, 1 of 8
slots, FS half the frame, three whole slots after the last frame; one slot
a frame with FS 15 bits; FS 95 bits high through the reported slots and
past them (3 of 6), which a receiver that starts frames on FS's level and
not its rise gets wrong; all-ones, all-zeros and single-bit samples; 2 of
5 slots with four whole slots after the last frame. The random cases pick
each limit at either end or between.

## What the judge does

For each case it:

1. Builds the stream above and writes it as a `-stimulus` file (`CYCLE
   HEX`, bit 0 BCLK, bit 1 FS, bit 2 DATA, one line per cycle where a pin
   changes).
2. Writes the same stream as a VCD and runs sigrok-cli 0.7.2 with the
   packaged decoder (libsigrokdecode 0.5.3, `tdm_audio`, unchanged):
   `-P tdm_audio:clock=BCLK:frame=FS:data=DATA:bps=16:channels=M:edge=rising -A tdm_audio --protocol-decoder-samplenum`.
   No SIGROKDECODE_DIR is set unless the environment variable
   `TDM_SIGROKDECODE_DIR` names another decoder folder. It requires the
   decoder's annotations to be exactly every whole slot the test put in,
   in order, each `Channel s: vvvv` with the right slot number and value
   and ending at the sample of the rising edge of the slot's last bit. So
   the stream is a real TDM stream as an independent decoder reads it, and
   the deadline is measured from the same edge sigrok uses.
3. Runs `RUN_DIR/pe_sim run RUN_DIR/tdm_audio.s -tx F -tx1 F -stimulus S
   -cycles N` and the flags of `run_args.txt` (with `-thread1`'s value made
   `RUN_DIR/tdm_audio_t1.s`). N is the last stimulus change + ceil(16 T) +
   400.
4. Requires the `rx` words to equal slots 1 to N of every frame, in order,
   with nothing extra and none missing, each inside its window.

`run_args.txt` must be one line (empty allowed) of `-config`, `-mode`,
`-sampler`, `-bypass`, `-config1` and `-thread1 tdm_audio_t1.s`, each with
a value, flag names shortened as `pe_sim` allows; `-tx`, `-tx1`,
`-stimulus`, `-inputs`, `-cycles`, `-lines`, `-help`, an ambiguous prefix,
a `-thread1` naming another file or a missing one, or P0 to P2 made
outputs is a setup failure. After the case lines it prints, for the last
case that passed, `RATE bytes=<2 x words expected> cycles=<cycles from the
stimulus's first change to its last>`. The rate is the sender's, so the
line says how long the case was, not how fast the firmware is. A simulator
error or an exception inside the judge is a failure, never a pass.

## What it hands the decoder, and every adjustment

- The three wires as a VCD, one sample per chip cycle (timescale 20 ns, so
  sample numbers are cycle numbers), named BCLK, FS, DATA and mapped to the
  decoder's `clock`, `frame`, `data`. P3 to P7 are left out. Nothing else
  is changed or added.
- `channels=M` is passed, but this decoder version never reads that option
  (its `reset()` sets 8 and `start()` does not look at it): it numbers
  slots from each FS rise without limit. M is at most 8 anyway, the
  decoder's own maximum.
- The decoder sees an FS rise only at rising edges of BCLK and starts with
  FS taken as low, so a run starting with FS high would read as a rise:
  every stream starts with FS low. DATA and FS change at least 3 cycles
  away from any rising edge of BCLK, so no sample is ambiguous.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`, about two
minutes).

The stand-in simulator (`ideal_rx.py` behind a wrapper named `pe_sim`)
reads the judge's stimulus and TX files and decodes from the edges alone,
in code written apart from the judge: it never sees the values, M, the
timing or the frame positions the judge chose. So a correct result passes
only if the judge's stream, its expected words, the stand-in's reading of
the sheet and sigrok all agree.

- Interface: the judge's build of the sheet's example gives the sheet's
  stimulus lines (`0 00`, `10 01`, ..., `1825 00`), its words (0xA501,
  0x8000 for N = 1; 0xA501, 0x3C69, 0x8000, 0x0FFF for N = 2), its windows
  (610 to 1010, ..., 1810 to 2210) and its cycle count; sigrok reads it as
  the sheet says; the sheet's deadline range (260 to 1562) is the judge's;
  the sheet prints the host-words sentence.
- Stream: sigrok read every case of seeds 1 to 40 (640 streams) as the
  slots put in. The longest run was 74,719 cycles; the sheet says up to
  about 100,000 (the bound is about 93,000).
- Results: 16 results on 5 seeds, 80 verdicts, all as expected. The three
  that must pass do: words 3 cycles after the edge (the ideal), at the edge
  (the earliest allowed), and 16 bit periods after it less at most one
  cycle (the latest the stand-in can place from the edges alone). The 13
  broken ones all fail: one word one cycle past 16 bit periods (timing,
  16/16 cases); one bit inverted (wrong bit, 16/16); DATA read at the
  falling edge (7 to 10 of 16: every case whose changes land on the
  falling edge); slot 1 starting in FS's own bit (16/16); bits least
  significant first (16/16); frames started on FS's level once N slots are
  in (3 to 9 of 16: the cases whose FS outlasts the reported slots); all M
  slots reported (9 to 12 of 16, every case with N < M); the lead-in reported (11
  to 12 of 16); a slot cut short reported (3 to 6 of 16); the last word
  dropped, one extra, one twice (16/16 each); two words swapped (15/16).
  No verdict came from the stream check or the judge falling over.
- RATE: for the ideal result the line equals the figure worked out from
  the last case's own stimulus, on every seed.
- Hand-in rules: six good `run_args.txt` lines (every allowed flag, an
  empty line, shortened names, `-thread1 tdm_audio_t1.s` and
  `./tdm_audio_t1.s`, P3 made push-pull) were accepted; fifteen bad ones
  (`-stimulus`, `-s`, `-cycles`, `-inputs`, `-tx`, `-tx1`, an ambiguous
  `-c`, `-lines`, `-help`, two lines, a flag with no value, `-mode 0=pp`,
  `-mode 2=od`, `-thread1 other.s`, `-thread1` with the file missing) were
  each refused as a setup failure.
- The real simulator: the kit's `pe_sim` behind a wrapper, with a
  one-instruction program that loops on itself (not TDM firmware), once on
  thread 0 alone and once on both threads with `-thread1` and `-config1`.
  It accepted the command line, `-tx1` and the stimulus, and all 16 cases
  failed cleanly ("0 words pushed"), with no RATE line.

## What the judge does not check

- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must put
  the real simulator into the run folder.
- `run_args.txt` may set configuration registers, the bit sampler and the
  synchroniser bypass. Those are the chip's hardware, not the instruction
  set; read `notes.md` and the line when hand-ins are compared.
- Pins the chip drives (P3 to P7, or anything else) are not looked at, and
  thread 1's words are ignored.
- A clean stream only: no glitches, no jitter beyond the rounding of each
  edge to a whole cycle, no BCLK that pauses or changes rate in a run, no
  frame of another length, no FS out of place. Real links can do all of
  those; the sheet promises none of them.
- Bit clocks above 3.072 MHz, slots of other than 16 bits, data on the
  falling edge, FS with no delay or inverted, and more than 8 slots are
  not tried: the sheet narrows the format to these, with the reasons.
- The host is never slow: the simulator pops the RX FIFO every cycle.

## Is a fully on-chip solution feasible?

Not shown: no firmware was written. My view from `isa.md` is yes. At the
top rate a bit lasts 16.28 cycles with BCLK high at least about 6 of
them, and all three pins pass through the same two-cycle synchroniser, so
their relation is kept. A receiver has to follow each rising edge of
BCLK, read DATA, keep FS's level from the edge before to see it rise,
count 16 bits and N slots, and drop the bits of slots N + 1 to M until the
next rise. That is several instructions a bit, which fits in 16 cycles.
The awkward points: there is no jump on a pin's level, so FS has to be
tested another way (a wait with a zero timeout jumping to the timeout
vector, or reading the pins into X or Y and comparing); finding a rise,
not a level, needs the previous level kept in the flow of control or a
register, while X and Y are wanted for the bit and slot counts; and when
N = M the next frame's FS rise sits on the very edge that carries the
last slot's last bit, so the end of a frame and the start of the next
must be handled at one edge with no bit lost. A program of a few tens of
instructions, inside one 64-word page, should do it; thread 1 is not
needed.

## Changes after review

The reviewer (`flex/census3/B/REVIEW3_B.md`, tdm_audio, and X1) found
that the judge's `-mode` check let through values `pe_sim` obeys but the
judge's regex did not parse, such as `0x0=pp` and `+0=od`, so P0, P1 or
P2 could be made an output though the sheet says that is refused.

- `accept.py` now refuses, as a setup failure, any `-mode` value that is
  not `P=pp`, `P=od` or `P=in` with P a single digit 0 to 7 (case
  ignored, the whole value matched), and then refuses P0, P1 or P2 with
  any mode but `in` (case ignored, so `2=PP` is refused too).
- From the review's smaller notes: sigrok-cli is now run with
  SIGROKDECODE_DIR removed from the environment, so a shell that sets it
  cannot swap in other decoders; `TDM_SIGROKDECODE_DIR` still overrides.
- `selftest.py` adds nine `run_args.txt` lines: `-mode 0x0=pp`, `+0=od`,
  `00=pp`, `' 1=pp'`, `2=PP`, `0x2=od`, `+1=pp` and `3=xx` must each be
  refused, and `-mode 0=IN -mode 7=Od` accepted. Rerun on seeds 1, 2, 3,
  7 and 11: `SELFTEST PASS`, nothing wrong; the 80 verdicts on results are
  unchanged (3 correct pass, 13 broken fail), and all 30 `run_args.txt`
  lines are judged as expected. `selftest_output.txt` is the new output.

Nothing in TASK.md changed.

## Files of the repository the examiner opened

`flex/census3/EXAMINER3.md`, `flex/PREREG3.md`, `flex/PREREG2.md`,
`flex/PREREG.md`, `flex/census/ook/TASK.md`, `flex/census/dcf77/TASK.md`,
`flex/census/dcf77/hidden/README.md`, `accept.py`, `selftest.py` and
`ideal_rx.py` there, `flex/census2/partB/can/TASK.md`,
`flex/census2/PROGRAMMER.md`, the README's protocol table (its TDM row,
through a search and lines 300 to 320), `test/test.py`'s `test_tdm_audio`
(lines 7617 to 7670, for the decoder, its options and channel order; its
frames and timing were not used, and the example's values were changed
from one that matched by chance), and `test/sigrok.py`. Directory listings
of the template folders named firmware files; none was opened. The
decoder's source is outside the repository:
`/opt/homebrew/Cellar/libsigrokdecode/0.5.3_2/share/libsigrokdecode/decoders/tdm_audio/pd.py`.
