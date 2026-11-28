# Hidden test: Wiegand transmitter and receiver

This folder is the examiner's side of round 2, Part B, for PREREG2's line
15, "Wiegand: transmitter and receiver" (census folder name `wiegand`). The
programmer gets only the kit (`../../kits/wiegand/`: `isa.md`, `pe_sim`,
`TASK.md`) and never sees this folder until the firmware is handed in. No
firmware for the chip was written for this test, not even as a check, and
the repository's Wiegand firmware was not opened.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal Wiegand reader and panel as simulator output (pin changes and rx words), with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the sheet's examples, every result, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 (and 7 and 11 for the ideal result) |
| `README.md` | this file |

## The role: both parts, on one thread, one at a time

The line names two parts, a transmitter (the card reader's end) and a
receiver (the access panel's end). Both are attempted in this one task. A
Wiegand link only ever carries frames one way, from reader to panel, so a
device never has to send and receive at once; one thread can do both
honestly if it does them in turn. The task sheet makes the chip both ends,
one at a time, chosen by the host: send commands make it a reader on P0
and P1, and a listen command, always the last word of a run, makes it a
panel on P2 and P3 for the rest of the run. Some runs only send, some only
listen, and some send and then listen, so one program has to hold both.
Nothing of the line is left out. (The repository runs the two parts as two
programs, per the README's "17 + 16"; here they must share one program,
which is a little more than the repository asks of either.)

## Clock, pins, line rate: where each comes from

- **Clock: 10 MHz**, one cycle 100 ns. The README's protocol table gives no
  clock in Wiegand's row; its metrics section says "Most chip-level tests
  clock the chip at 10 MHz" and lists the exceptions, and Wiegand is not
  one of them.
- **Pins.** The table gives none. sigrok's decoder has the channels `d0`
  and `d1`. The sheet puts the chip's own outputs on P0 (D0) and P1 (D1),
  push-pull or open-drain as the programmer likes (a reader's output is
  open-collector or driven; both give the same levels here), and the
  scripted reader on P2 (D0) and P3 (D1), inputs. Separate pins keep the
  chip's outputs and the reader's lines apart in runs that do both.
- **Line rate and timing.** The table gives none, so the sheet's numbers
  come from the specification as readers publish it (SIA AC-01; e.g. the
  Pyramid PR25 reader manual): pulses 20 to 100 us low, falling 200 us to
  20 ms apart, both lines high between pulses, never both low. As a
  reader, the chip sends on one fixed schedule chosen inside those limits:
  80 us pulses, 2 ms apart, the first at 2 ms, 30 ms from one frame's last
  pulse to the next frame, every edge within +-10 cycles (1 us) of its
  place counted from the start of the run. The scripted reader varies its
  pulses over 20 to 100 us and 200 us to 3 ms. None of these is taken from
  the repository's test (whose schedule this examiner saw while reading it
  for its decoder: it uses other numbers).
- **Frames.** Wiegand's frame formats are conventions above the line, but
  the line alone is only bits, so a payload-only host interface needs a
  format: the sheet takes the two most used, HID's H10301 (26 bits: even
  parity, 8-bit facility code, 16-bit card number, odd parity) and H10306
  (34 bits: the same with a 16-bit facility code). Each parity bit covers
  half of the data bits (12 and 12, or 16 and 16), most significant bit
  first. The firmware makes both parity bits when sending and checks both
  when receiving.

## The host interface

- Send a 26-bit frame: 0x0001, the facility code (bits 7..0), the card
  number. Send a 34-bit frame: 0x0002, the facility code (16 bits), the
  card number. Listen for 26-bit frames: 0x0003; for 34-bit frames: 0x0004.
  A run is 0 to 4 sends, then perhaps one listen, at least one frame in
  all. The sheet's example run is 0x0001, 0x007A, 0x3039, 0x0002, 0x1234,
  0xABCD, 0x0003.
- RX: three words per frame received: the facility code, the card number,
  and a status word whose bit 0 says the leading parity bit is wrong and
  bit 1 the trailing one. Each frame's words are due between the fall of
  its first pulse and 10 ms after the fall of its last.
- The sheet says "The host sends only the words defined above. All line
  coding, framing and timing must be done by the firmware." No parity bit,
  no bit order, no line level and no time is in any word, either way.
  The listen command names the format, as a panel is set up for the format
  of its reader, so the firmware knows how many bits to expect and where
  the parity halves split; it still has to find every bit, take the frame
  apart and check both parity bits itself.

Narrowings, each stated in the sheet with its reason: two formats only; a
fixed sending schedule (so the timing can be measured exactly and the
scripted reader placed after the chip's last frame); reader intervals up to
3 ms rather than 20 ms (the decoder's frame time-out, below); only complete
frames of the format listened for, with clean edges (broken frames are
handled differently by different panels).

## The decoder

sigrok's `wiegand` decoder, as packaged with sigrok-cli 0.7.2 (the
repository's `test_wiegand` judges its transmitter with it through
`trace.decode("wiegand:bitwidth_ms=1")`, not with `extra=True`, so the
packaged decoders are used and `SIGROKDECODE_DIR` is left alone;
`WIEGAND_DECODERS` in the environment, if set, names another folder). The
repository's receive test has no sigrok decoder: it is judged by its host
driver. Here the same sigrok decoder checks the receive side's stimulus, as
the brief asks.

The decoder ends a frame when no new bit has begun `bitwidth_ms` after the
last one began, and calls a pulse longer than that "invalid". The
repository's test uses 1 ms, which fits its own spacing; the sheet's 2 ms
spacing needs more, so the judge runs `wiegand:d0=D0:d1=D1:bitwidth_ms=4`,
4 ms being the decoder's own default. That is also why the reader's
intervals stop at 3 ms and frames are at least 20 ms apart.

### What the judge adjusts

One thing: the decoder reads each capture through sigrok's own VCD input
option `downsample=50`, a sample every 5 us instead of every cycle. A run
is up to about 10 million cycles, and this decoder looks at every sample
in Python: at one sample per cycle a judge run took several minutes on
this machine, and the self-test would have taken hours. The capture
written is exactly the simulator's printed changes, one VCD step per
cycle; only the decoder's view is coarser. Every pulse in a correct run is
at least 20 us long and at least 100 us from the next, so the decoder sees
every one of them (4 samples or more). All timing, and any glitch shorter
than 5 us that the coarser view could hide, is checked on the cycles
themselves by the waveform check. Nothing else is changed in what the
decoder is given.

## What the judge does

Seven fixed cases (the sheet's 26-bit example; a 34-bit frame; all zeros
and all ones in both formats; receiving 26-bit frames with every
combination of parity errors; receiving 34-bit frames; the shortest and
longest reader pulses, intervals and gaps; sending two frames and then
listening) and eight seeded random ones (sending only, listening only, or
both; random formats, values, parity errors and reader timing). For each:

- **The stimulus is checked first.** sigrok's decoder must read the
  reader's lines (P2, P3) as exactly the reader's frames, and those frames,
  read back by the judge's own parser, must give exactly the RX words
  expected, so the input is a real Wiegand reader's output. A failure here
  is a `judge:` fault, never the programmer's.
- It builds the TX words and stimulus from the interface and runs
  `RUN_DIR/pe_sim run RUN_DIR/wiegand.s -tx FILE -stimulus FILE -cycles N`
  plus `run_args.txt` (one line, `-config` and `-mode` only; P0 and P1
  must be `pp` or `od`, P2 and P3 inputs; anything else is a setup
  failure).
- **Waveform check**, on the printed cycles: D0 and D1 high at cycle 0;
  every falling and rising edge on the right line within +-10 cycles of its
  ideal place on the absolute schedule; exactly the scheduled edges and no
  others (so no glitch, no overlap, no pulse while listening, no frame
  missing or extra); both lines high at the end.
- **Decoder check.** D0 and D1 out become a VCD and the decoder's frame
  annotations must be exactly `26 bits ...` / `34 bits ...` for each frame
  sent, in order, nothing extra and no `invalid`.
- **RX check.** The `rx` words must be exactly the expected words, three
  per reader frame, in order, nothing extra (also none in runs that only
  send), each frame's words within its window.
- `RATE bytes=<payload bytes> cycles=<first to last change of P0 to P3>`
  for the last passing case. Payload bytes are 3 for each 26-bit frame and
  4 for each 34-bit frame, sent or received. The span runs from the first
  pulse (cycle 20000 or so) and includes every gap the schedule fixes, so
  it measures the schedule more than the firmware.

## What the judge does not check

- A broken reader frame (too short, too long, noise, a glitch, both lines
  low): the sheet promises none, so a firmware that breaks on them passes.
- Reader intervals over 3 ms, and pulses outside 20 to 100 us.
- When the words are pushed inside each frame's window, or how the
  firmware finds a frame's end (it may count bits: the format is known).
- What the firmware does with words that break the interface: never sent.
- The levels the chip writes on P2 to P7 (inputs or unused).
- A slow host is never provoked: the simulator refills the TX FIFO and
  empties the RX FIFO at once.
- `run_args.txt` may set configuration registers (`clkdiv`, `timeout`,
  CRC settings and so on). Those are the chip's hardware, not the
  instruction set; read the line with `notes.md` when hand-ins are
  compared.
- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must put
  the simulator into the run folder.

## Validation

    python3 -B selftest.py 1 2 3

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`, about half
an hour on a busy machine). The ideal result also runs on seeds 7 and 11.

The stand-in simulator (`ideal_wave.py` behind a wrapper named `pe_sim`)
reads the judge's TX words back into commands with its own parser, codes
each frame with its own method (an integer and `bin()`, where the judge
sums lists), and for a listen command decodes the stimulus file from its
edges alone, never seeing the frames the judge put in. So a correct result
passes only if the judge's words, schedule, stimulus and expected words,
this second reading of the sheet and sigrok's decoder all agree.

- Interface and examples: `tx_words` gives the sheet's printed example
  run, and the stand-in reads it back into the same commands; the sheet's
  26-bit and 34-bit frames, its example edges (20000, 40000, 520000, the
  next frame at 820000) and its receive example's words are the judge's;
  judge and stand-in agree on 4000 random frames, parity bits and status
  words.
- Results: 36 results, 110 verdicts, all as expected. The 8 that must pass
  do (26 verdicts): the ideal (5 seeds); every edge 10 cycles late; every
  edge 10 early; pulses alternately 10 early and 10 late; pulses 820 and
  780 cycles low (both edges at the limit); words at the 10 ms deadline;
  words in the very cycle the last pulse falls. The 28 broken ones all
  fail on every seed (84 verdicts): sending, one data bit wrong, the
  leading parity bit wrong, the trailing one wrong, parity over all the
  data instead of each half, LSB first, D0 and D1 swapped, 26-bit frames
  sent as 34-bit, one pulse 11 cycles late, one pulse 11 short, one 11
  long, pulses 20001 apart, the first frame 11 late, the second frame 11
  late, D1 low inside a D0 pulse, a one-cycle glitch in a gap, a frame
  missing, a frame repeated, the last pulse never rising; receiving, one
  facility code bit wrong, parity not checked, the two status bits
  swapped, a word missing, an extra word, words 10 ms and 1 cycle late,
  words before the frame began, card number before facility code, a word
  pushed in a run that does not listen, a pulse on D0 while listening.
  Coding faults are caught by the decoder and the waveform check together;
  timing faults by the waveform check alone, as intended; receiving faults
  by the rx check. No verdict came from the stimulus check: sigrok read
  every reader frame as the judge built it.
- RATE: for the ideal result the line equals the figure worked out from
  the stand-in's own output and the stimulus, on every seed (seed 1:
  `RATE bytes=16 cycles=3142357`).
- Hand-in rules: 15 `run_args.txt` files; the 3 good ones (both pins
  open-drain; push-pull with a `-config`; `-mo` shortened, P2 and P3 named
  as inputs) are accepted; the 12 bad ones (P1 left an input, P0 an input,
  P2 push-pull, P3 open-drain, a bad mode, `-tx`, `-s`, `-cycles`,
  `-inputs`, an ambiguous `-c`, two lines, a flag with no value) are setup
  failures.
- The real simulator: the kit's `pe_sim` behind a wrapper, with two
  programs that are not Wiegand firmware (one loops and writes no pin; one
  drives P0 low once and loops). The simulator accepted the command line,
  the word files and the stimulus files, and all 15 cases of each failed
  cleanly, with no RATE line.

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes, but this
is not a small program, and the receive side is the harder half.

Sending is comfortable. Everything sits on a 20,000-cycle grid with +-10
cycles to spare, so a clock divider of 10 or so makes every count small
and every edge land on time, as long as the 0 and 1 paths take the same
number of ticks. The leading parity bit has to be known before the first
pulse, and in the 26-bit format its half spans the facility code and the
top four bits of the card number, so both words must be held at once
(X, Y, and the ISR or OSR through `mov`, are enough). There is no
exclusive-or, but parity is reachable two ways the document supports: the
CRC register with polynomial 1 starting from 0 keeps the running parity of
the bits OUT (or IN, with `crc_in`) feeds it in its bit 0, and `mov` from
`crc` reads it and a write restarts it; or parity can live in the flow of
control, two copies of a loop.

Receiving needs a little more thought. `wait` watches one pin and the bit
can come on either of two, so the firmware polls both, for instance with
`mov` from `pins` or `in pins` and a compare or a test of each bit, and a
polling loop of a few ticks must stay well under the 20 us of the shortest
pulse, which bounds the clock divider shared with the sending side (10 is
fine). The format comes with the listen command, so the bit count and the
split of the parity halves are known. The crux is register pressure: the
poll needs a register or two, the frame up to 34 bits of storage, and the
two parity verdicts somewhere; the facility code can be pushed as soon as
its bits are in (the window allows it), which frees the ISR, and the
verdicts can come from the CRC register or the flow of control. I expect
80 to 150 instructions, possibly more than one 64-word page. A failure
here would more likely be in the receive side's bookkeeping or in a 0 and
1 path of unequal length when sending than in anything the chip cannot do.

## What the examiner read in the repository

`flex/PREREG2.md`, `flex/PREREG.md`, `flex/RESULTS.md`, `flex/RESULTS2.md`;
the templates `flex/census/ook/TASK.md` and `hidden/` (README, accept.py,
ideal_wave.py, selftest.py), `flex/census/dcf77/TASK.md` and `hidden/`
(README, accept.py, ideal_rx.py), `flex/census2/c2/hidden/README.md`, the
first part of `flex/census2/c2/hidden/accept.py` and of
`flex/census2/c2/TASK.md`; a listing of those template folders' file
names (which names hand-in `.s` files; none was opened); README.md's
protocol table and its clock statement; in `test/test.py`, `test_wiegand`
and `test_wiegand_receive` (for the decoder, its option and its channels;
their stimulus, payloads and timing were seen and not used) and the lines
that call `extra=True`; `test/sigrok.py`'s first part. Not opened: the
`lpc` template, `test/extra_decoders.sh` (not needed: packaged decoder),
anything under `examples/`, `host/`, `bin/`, `hw/`, `src/`, `model/`,
`fpga/`, and any firmware.
