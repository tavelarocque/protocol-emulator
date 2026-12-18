# Hidden test: Sony SIRC infrared receiver

The examiner's side of round 3, Part B, list number 8 (drawn fifth):
"Sony SIRC infrared: receiver of the demodulated signal, 12, 15 and 20
bits (`ir_sirc`)". The programmer gets only the kit
(`/Users/tavelarocque/census3-kits/sirc_rx/`: `isa.md`, `pe_sim`, `TASK.md`)
and never sees this folder until the firmware is handed in. No firmware for
the chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_rx.py` | an ideal SIRC receiver in Python that reads a stimulus file and prints "rx" lines, with named faults. Not chip firmware, and it shares no code with `accept.py` |
| `selftest.py` | checks the judge: the interface, the sheet's tables, the stimulus, every result, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `README.md` | this file |

## The role, and what is left out

RECEIVE, as the line says: the chip reads the demodulated signal of an
infrared receiver module (the 40 kHz carrier is removed by the module, not
the chip) and hands the host each frame's content. All three frame lengths
the line names, 12, 15 and 20 bits, are in every run, mixed. The chip
answers nothing on the wire: SIRC is one-way.

Nothing the line names is left out. Narrowings, each stated in the sheet:

- **Tolerances.** SIRC's public description (Sony has no public standard;
  the usual reference is the description sigrok's decoder cites,
  sbprojects.net) gives nominal times only: a 600 us unit, a 2.4 ms start
  burst, bursts of 1.2 ms and 0.6 ms, 0.6 ms spaces, frames repeated every
  45 ms. The sheet fixes the spread: the remote's unit from 540 to 660 us
  (its oscillator 10 % off), constant through a frame, free from frame to
  frame; every edge up to 50 us off its place on that grid (a receiver
  module lengthening or shortening bursts by up to 100 us). That gives
  start 2060 to 2740, a 0 burst and a space 440 to 760, a 1 burst 980 to
  1420 cycles. sigrok's decoder accepts 30 % either way, strictly, so all
  of it decodes; the extremes are 20 us inside the decoder's limits.
- **No check to damage.** SIRC has no parity or CRC, so there is no
  damaged-check case and the sheet asks for no error report. The line is
  clean: no noise, no frame cut short, no frame of another length. A
  scripted stimulus could have included those, but the sheet would then
  have to invent what the chip reports, which SIRC does not define.
- **Repeats are reported.** A held key repeats its frame every 75 units;
  the chip reports every frame and the host deduplicates.

## Clock, pins and host words, as TASK.md states them

- Core clock 1 MHz, one cycle 1 us. Chosen here: Part B gives no clock,
  SIRC's 600 us unit is 600 cycles, and a run of up to 12 frames is under
  2.5 million cycles. With the 16-bit `clkdiv`, the 16-bit wait timeout
  and 16-bit X and Y, the same program would run at a higher clock with
  larger numbers, so the choice makes nothing easier beyond run time.
- P0, an input, low during a burst (active-low, as a TSOP-style module
  outputs). Every pin must stay an input; `run_args.txt` may not make any
  pin `pp` or `od`. The other inputs are 0 in the stimulus.
- No TX words. RX words on thread 0, two per frame, in order:
  `(bits << 8) | command`, then `(extended << 8) | address`, extended 0
  unless the frame has 20 bits. The sheet's examples: 12-bit 0x2C/0x1A
  gives 0x0C2C, 0x001A; 15-bit 0x0B/0x97 gives 0x0F0B, 0x0097; 20-bit
  0x39/0x1A/0xE5 gives 0x1439, 0xE51A. These are the decoder's own fields
  (Command, Address, Extended) plus the length that tells them apart. The
  bit count is framing the firmware has to find from where the bursts
  stop; it is not anything the protocol computes.
- Each word is due between the frame's first fall and 4000 cycles after
  the rise that ends its last burst. The silence before the next frame is
  at least 5840 cycles (the sheet says 5.8 ms), so a frame's words always
  come before the next frame begins. Pushing early is allowed because a
  correct early word must have been derived from the line (a 20-bit
  frame's first word is known from its 16th burst); a guess fails on
  random content.
- The sheet says: "The host sends only the words defined above. All line
  coding, framing and timing must be done by the firmware." Here that
  means finding the start burst, measuring every burst, the 0/1 decision,
  finding the end of a frame by its silence, counting the bits and
  splitting them into fields.

## The judge's decoder

PREREG3 names `ir_sirc`. It is not in the packaged sigrok-cli 0.7.2
(`sigrok-cli -L` lists `ir_nec`, `ir_rc5`, `ir_rc6` only). It is sigrok's
own newer decoder, at libsigrokdecode commit
`71f451443029322d57376214c330b518efd84f88`, which `test/extra_decoders.sh`
fetches into `test/extra_decoders/`. `accept.py` sets `SIGROKDECODE_DIR` to
that folder (found relative to this file); the environment variable
`SIRC_DECODERS` overrides it (an empty value leaves sigrok-cli's own search
path). The repository's chip-level SIRC test (a transmitter) runs it as
`ir_sirc:polarity=active-high` with `extra=True` on the LED drive. This
receiver's line is the module's output, so the judge runs
`ir_sirc:ir=ir:polarity=active-low` (the decoder's default polarity) on a
VCD at 1 MHz with one channel named `ir`. The decoder is unchanged.

What is handed to the decoder: the stimulus itself, sample per cycle, with
no adjustment, written as a VCD. The judge asks for the rows `bits`,
`fields` and `warnings`; the `remotes` row (a table lookup of the
device's name) is left out.

What the decoder does, which shaped the sheet: it measures each low and
high piece against nominal within 30 % (strict), ends a frame when a space
does not end within 780 us, and accepts only 12, 15 or 20 bits, so the end
of a frame is found by silence, as the sheet says. It numbers nothing and
checks nothing beyond lengths.

## What the judge does

For each of 16 cases (eight fixed, eight from the seed) it:

1. Builds the frames and their edges: each frame on its own unit, each
   edge moved by its rule (none, every burst 100 short, every burst 100
   long, or random within 50), repeats 75 units apart, other frames 75
   units to 199.9 ms apart, and checks in the generator itself that every
   piece, the silences and the first fall keep to the sheet (a case that
   does not is a fault of the judge, reported as such, never a pass).
2. Writes the signal as a VCD and runs sigrok. It requires the decoder's
   annotations to be exactly, in order and at their start samples, for
   each frame: AGC, Pause, Start, every bit (0 or 1), "Command: 0xNN",
   "Address: 0xNN" and for 20 bits "Extended: 0xNN", and nothing else (no
   "Error"). The wanted list is written from the frame and the decoder's
   texts, not from its output. So the input is a real SIRC signal as an
   independent decoder reads it.
3. Runs `RUN_DIR/pe_sim run RUN_DIR/sirc_rx.s -stimulus FILE -cycles N`
   and the flags of `run_args.txt` (with `-thread1`'s file given as a full
   path), from `RUN_DIR`. N is the last rise plus 10000.
4. Requires thread 0's words to be exactly the expected words, in order,
   none missing or extra, each in its frame's window, and thread 1 to push
   nothing.

The fixed cases: the sheet's example (nominal, first fall at 20 ms); unit
540 us with every burst 100 us short; unit 540 us with every burst 100 us
long and a 20-bit all-ones key held three times (the shortest silence,
5840 cycles); the same two at 660 us; every length all zeros and all ones
with random edges; first fall at 1 ms with two gaps of 200 ms; three units
in one run with repeats. Together they reach both ends of every range in
the sheet's table. The random cases: 1 to 4 key presses of 1 to 3 frames
each (at most 12 frames), random length and content, the unit at either
extreme 15 % of the time each, the short or long edge rule 15 % each.

`run_args.txt` must be one line (empty is allowed) of `-config`, `-mode`,
`-sampler`, `-bypass`, `-config1` and `-thread1 sirc_rx_t1.s`, each with a
value, flag names shortened as `pe_sim` allows; `-mode` only as `P=in`;
`-thread1` only naming `sirc_rx_t1.s`, which must exist. Anything else
(`-stimulus`, `-inputs`, `-tx`, `-tx1`, `-cycles`, `-lines`, `-help`, an
ambiguous prefix, two lines, a flag without a value) is a setup failure.
After the case lines it prints, for the last case that passed,
`RATE bytes=<payload bits of the case / 8, rounded up> cycles=<P0's first
change to its last>`. A simulator error or an exception in the judge is a
failure, never a pass.

## What the judge does not check

- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must put
  the real simulator in the run folder.
- `run_args.txt` may set configuration registers and the bit sampler.
  Those are the chip's hardware; read `notes.md` and the line when
  hand-ins are compared.
- Noise, glitches, frames of other lengths, frames cut short, a remote
  whose unit drifts within a frame: none occur, and the sheet promises
  none, so firmware that breaks on them still passes.
- Bursts and spaces are tested only within the sheet's ranges; any 0/1
  threshold between 760 and 980, any start threshold between 1420 and
  2060, and any end-of-frame silence between 760 and 5840 passes.
- Pins: all are inputs, so the output register is not looked at.
- The host is never slow: the simulator pops the RX FIFO every cycle.

## Validation (before any firmware existed)

    python3 -B selftest.py 1 2 3

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`).

The stand-in simulator (`ideal_rx.py` behind a wrapper named `pe_sim`)
reads the judge's stimulus file and decodes it from the edges alone, with
its own thresholds (start from 1700, a 1 from 870, end of frame after
1000 cycles high); it never sees the frames the judge put in.

- Interface: the sheet's three example frames give the sheet's words, the
  sheet prints them and the host-words sentence; its example table (12
  rows) is the judge's own frame; its table of limits is the judge's.
- Stimulus: over the fixed cases every range of the table is reached at
  both ends, the shortest silence is 5840, the first falls run from 1000
  to 20000. sigrok reads the example case as the judge does; when the
  judge misstates one command bit, or a space is stretched to 800 cycles,
  the stimulus check objects. No verdict below came from the stimulus
  check: sigrok agreed with the judge on every case of every seed.
- Results: 18 results on 3 seeds, 54 verdicts, all as expected. The four
  that must pass do: words 1000 cycles after the last rise (the ideal);
  at the frame's first fall (the earliest allowed); at the last rise; at
  the last rise plus 4000 (the latest allowed). The 14 broken ones all
  fail: words 1 cycle before the first fall; one word 4001 cycles late;
  one bit inverted; a 1 only from 1000 cycles; a 1 from 740 cycles; the
  frame ended after 700 cycles high; a start burst only from 2100; a
  15-bit frame split as a 20-bit one; the bit count left out; repeats
  dropped; the last word dropped; one word extra; a frame's two words
  swapped; the words on thread 1. The threshold faults fail only the
  cases at the extremes (1 to 10 of 16), as they should.
- RATE: for the ideal result the line equals the figure worked out from
  the last case's own stimulus, on every seed.
- Hand-in rules: 5 good `run_args.txt` lines (every allowed flag, empty,
  shortened names) are accepted; 17 bad ones are refused as setup
  failures.
- The real simulator: the kit's `pe_sim` behind a wrapper, with a
  one-instruction program that loops on itself (not SIRC firmware), alone
  and with `-sampler`, `-bypass`, `-thread1` and `-config1`: it accepted
  every command line and the stimulus, and all 16 cases failed cleanly
  ("0 words pushed"), with no RATE line.

## What was read

From the repository: `flex/PREREG3.md`, `flex/PREREG2.md`,
`flex/PREREG.md`, `flex/census3/B/ORDER3.md`, `flex/census/ook/TASK.md`,
`flex/census/dcf77/TASK.md`, `flex/census/dcf77/hidden/README.md`,
`accept.py` and `selftest.py`, the heads of its `ideal_rx.py` and
`selftest_output.txt`, `flex/census2/partB/can/TASK.md` (its head and its
hand-in section) and `flex/census2/partB/can/hidden/README.md`. The
template `flex/census2/c2/` was not opened (a bus master, not a receiver).
Directory listings of those template folders showed the file names of
their hand-ins (`.s` files); none was opened. A listing of
`flex/census3/B/` showed another protocol's folder name; it was not
opened. Part A's SIRC transmitter folders were not opened.

`README.md`: a search for "sirc" printed the protocol table's SIRC row
(transmitter, with carrier; judged by sigrok's newer SIRC decoder and the
IRMP decoder) and two lines of prose naming the RC-5 and SIRC firmware.
`test/test.py`: a search for `ir_sirc` found the decoder call at line
8365, and lines 8345 to 8385 were printed to read it. They also showed
the repository's transmitter test: its receiver helper, a command and
address, a comment on SIRC's units and its expected annotations. None of
that was used: the payloads here are this examiner's, the role is the
receiver, and the timing model is from SIRC's public description.
`test/sigrok.py` (its first 150 lines) and `test/extra_decoders.sh`, for
how decoding is run. The decoder source:
`test/extra_decoders/ir_sirc/__init__.py`, `pd.py` and the head of
`lists.py`. Nothing under `examples/`, `host/`, `bin/`, `hw/`, `src/`,
`model/`, `fpga/`, `playground/` or `docs/`, and no `.s`, `.hex` or
firmware image, was opened. The kit's `isa.md` and `pe_sim run -help`
were read.

## Is a solution feasible?

Not shown: no firmware was written. My view from `isa.md` is yes. The
timing is slow for the chip (the shortest piece is 440 cycles) and every
decision is a comparison of one piece's length against a threshold with
wide margins: a single wait timeout of about 900 cycles separates a 0
from a 1 (760 against 980) and a space from the end of a frame (760
against 5840), two in a row separate a start burst from a 1 (1420 against
2060), and the pin's level at the timeout vector tells which wait expired,
which works around the one shared `timeout_vector`. A counted loop or the
bit sampler would do as well. The harder part is the bookkeeping on four
registers: up to 20 bits arrive least significant first into a 16-bit
ISR, the length is known only when the bursts stop, and the 15-bit and
20-bit frames split bits 12 to 14 differently (address or extended).
Keeping the 7 command bits aside (in the OSR or Y), counting bits in Y or
by the flow of control, and rebuilding the second word after the end
through the OSR fits, in my estimate, in 40 to 70 instructions on one
thread; thread 1 is free if the programmer wants more room.
