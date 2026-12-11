# Hidden test: Sony SIRC infrared transmitter, with carrier

This folder is the examiner's side of round 3, Part A, for `sirc`, PREREG3
Part A line 3: "Sony SIRC infrared: transmitter, with carrier
(`ir_sirc`)". The programmer gets only the kit
(`/Users/tavelarocque/census3-kits/sirc/`: `isa.md`, `pe_sim`, `TASK.md`)
and never sees this folder until the firmware is handed in. No firmware
for the chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal SIRC transmitter as pin changes in `pe_sim`'s output format, with named faults. Not chip firmware; it shares no code with `accept.py` |
| `selftest.py` | checks the judge: the interface, the sheet's example, IRMP's reading of repeated frames, every waveform, the RATE line, the whole judge end to end, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `build_irmp.sh` | builds `libirmp.dylib`, the IRMP library `ir_irmp` loads, on macOS |
| `libirmp.dylib` | its result here (SHA-256 `945005b1...cac13bf79`, rebuilt identically) |
| `README.md` | this file |

## The judges

The README's protocol table says SIRC is "checked against sigrok's newer
SIRC decoder; sigrok's IRMP decoder", and the repository's chip-level
tests (`test_sony_sirc`, `test_sirc_irmp` in `test/test.py`) use
`ir_sirc:polarity=active-high` and `ir_irmp:polarity=active-high`, both
with `extra=True`, on one channel `ir` that carries the LED as a receiver
module would report it. Neither decoder is in the packaged sigrok-cli
0.7.2. So `accept.py` runs both with sigrok-cli 0.7.2 and
`SIGROKDECODE_DIR` set to `REPO/test/extra_decoders` (built by
`test/extra_decoders.sh` from libsigrokdecode at commit `71f45144`);
`SIRC_DECODERS` in the environment overrides that folder. Both must agree:
a case passes only if each reads exactly the frames sent.

`ir_irmp` hands the samples to IRMP, a C library in the same source.
`extra_decoders.sh` builds it as `libirmp.so` on Linux only (it finds
Python through `ldd`); on this Mac it was not built. `build_irmp.sh`
compiles the same single C file, unchanged, the same way, against glib and
the Python 3.15 that Homebrew's libsigrokdecode links. `accept.py` puts the
folder holding the library on `DYLD_LIBRARY_PATH` and `LD_LIBRARY_PATH`
for sigrok-cli (this folder first, then the decoder folder; `SIRC_IRMP_LIB`
overrides). A missing library is a setup failure, never a skip. No decoder
file is changed, so there is no `PORT.diff`.

What the decoders do, which shaped the sheet and the judge:

- `ir_sirc` times each pulse and space against 600 us units with a 30 %
  tolerance, reads 12, 15 and 20-bit frames (it ends a frame when the space
  after a bit runs past 780 us), and prints AGC, Pause, Start, each bit,
  Command, Address, Extended (20-bit only) and a device and key name from
  its own table, `lists.py`, or "Unknown Device: Unknown". The judge reads
  that table from the decoder folder to know the name to expect.
- IRMP samples at 20 kHz (10 MHz is a multiple, as it requires) and reads
  any SIRC frame as up to 20 bits: its command is the first 15 bits
  received and its address the rest, with the bit count beyond 12 in the
  address's top byte. It treats a frame whose command equals the last it
  reported, within 80 ms, as an automatic repetition: it drops the second
  and third, since a remote sends every key at least three times, and
  reports the fourth and later with the flag `repeat` (when the address
  also matches). It compares only the command, so a 20-bit frame that
  differs from the one before only in the extended byte's top five bits is
  dropped too. `accept.irmp_wants` writes that down; `selftest.py` checks
  it against IRMP on sequences built for each rule, and a fixed case holds
  one frame four times, as when a key is held.

## Role, clock, pins

Transmitter, carrier included, as the line says. The README's table gives
no pin, clock or line rate for SIRC; the line rate is SIRC's own (600 us
units, 40 kHz). I chose P0, push-pull, LED on when high, and a 10 MHz core
clock (100 ns a cycle: a carrier period is a whole 250 cycles and a unit
6000). These are also what the docstring of the repository's test states,
which I saw while reading it for its decoder, so the blind program can be
compared with the repository's.

Nothing of SIRC is left out: all three formats (12, 15 and 20 bits), the
40 kHz carrier, the start burst, the units, least significant bit first,
and SIRC's 45 ms frame period. Limits stricter than the specification, each
stated in the sheet with its reason:

- every rise of P0 within +-2 cycles (200 ns) of its ideal place, counted
  from the run's first rise, so errors cannot add up (a real receiver
  takes a carrier and units a few per cent off);
- frames exactly 45 ms apart, start to start, as SIRC specifies, so the
  test knows where each belongs and how long to run;
- each carrier pulse high for 63 to 125 cycles (duty 25 % to 50 %);
- P0 driven low by cycle 100 (it is high at reset), the first rise between
  cycles 1,000 and 50,000, nothing on P0 after the last frame.

A remote repeats a frame every 45 ms while a key is held. Here each frame
the host sends goes out once, and a held key is the host sending the frame
again; the sheet says so.

## The host interface

Per frame: the number of bits (12, 15 or 20), the command (bits 6..0), the
address (bits 4..0, or 7..0 in a 15-bit frame), and for a 20-bit frame the
extended byte (bits 7..0); all other bits 0. The sheet's example: three
frames as the words 0x000C, 0x0013, 0x0004, 0x000F, 0x002A, 0x0097,
0x0014, 0x0039, 0x001A, 0x00E2. The firmware pushes nothing back. The
sheet says "The host sends only the words defined above. All line coding,
framing and timing must be done by the firmware." The carrier, the start
burst, the units, the bit order, the field lengths and the 45 ms period
are the program's.

## What the judge does

Eight fixed cases (the sheet's example; the shortest frame, 12 bits all 0;
the longest, 20 bits all 1; 15 bits all 1; the sheet's three formats;
alternating bits in each format; one frame four times, a held key; six
frames, shortest and longest in turn) and eight seeded random ones (1 to
3 or 1 to 6 frames, any format and values). `-cycles` is 50,000 plus
450,000 a frame, as the sheet says. For each case:

- It builds the TX words from the interface, runs `RUN_DIR/pe_sim run
  RUN_DIR/sirc.s -tx FILE -cycles N -inputs 0xff` plus `run_args.txt`,
  from `RUN_DIR`. `run_args.txt` is one line holding only `-config`,
  `-mode`, `-sampler`, `-bypass`, `-config1` and `-thread1 sirc_t1.s`
  (any unambiguous prefix, as `pe_sim` takes them), each with a value; it
  must leave P0 push-pull. Anything else, `-tx`, `-tx1`, `-cycles`,
  `-inputs`, `-stimulus`, `-lines` or `-help` among them, is a setup
  failure. Thread 1 gets no TX words.
- **Waveform check**, on P0 as printed: driven low by cycle 100; every
  high pulse 63 to 125 cycles; exactly the ideal number of carrier rises,
  each within +-2 cycles of its ideal place counted from the first rise
  (frame k at 450,000 k; inside it, period p of a burst u units in at
  6000 u + 250 p); first rise between cycles 1,000 and 50,000; P0 low at
  the end. With every rise matched one for one, a stray pulse, a missing
  carrier period, a wrong unit, a wrong bit, a wrong order or a wrong
  frame period each fails here.
- **Decoder check.** P0 is demodulated as a receiver module would (below)
  and written as a VCD at 10 MHz, one channel `ir`. `ir_sirc` must print
  exactly the annotations listed above for every frame, in order, and
  nothing else (no "Error: ..."); `ir_irmp` must print exactly
  `accept.irmp_wants`, one report per frame IRMP reports.
- `RATE bytes=<payload bytes> cycles=<P0's first change to its last>` for
  the last passing case. Payload bytes are the host's fields: 2 for a 12-
  or 15-bit frame (command and address), 3 for a 20-bit frame. As in round
  1's OOK test, the first change counted is the fall from the reset level,
  so the span includes the wait before the first frame and every gap.

### What the judge adjusts in what it hands the decoders

- **Demodulation.** The decoders read a receiver module's output, not the
  LED, exactly as in the repository's tests. The judge's model, written
  here: the output is active from each rise of P0 until 500 cycles (2
  carrier periods, 50 us) after the last rise that follows within 500
  cycles. Where 500 comes from: the hold must be longer than one carrier
  period (250 cycles), or the output would drop between two pulses of one
  burst, and 2 periods is the smallest whole number of periods that is.
  A real 40 kHz module behaves this way: it releases its output a few
  carrier periods after the burst ends, and data sheets for such modules
  (Vishay's TSOP family, for one) allow the output pulse to run several
  carrier periods longer than the burst. A level held high with no
  carrier is not light to this model, as to a real 40 kHz module: so the
  start-up high level of the push-pull pin reaches no decoder, and a burst
  sent as a steady level reads as one short pulse (and fails). A mark of n
  units reads as 6000 n + 250 cycles and a space as 250 less than its
  units, far inside both decoders' tolerances.
- Nothing else: no edge is moved, trimmed or added, and the capture is
  the whole run.

## What the judge does not check

- P1 to P7: not connected; whatever the program does to them is ignored.
  Thread 1 may drive P0 too; the judge sees only the output register.
- What the firmware does with words outside the interface: never sent.
- The RX FIFO: the sheet says the firmware pushes nothing; a word pushed
  anyway is not counted as a fault.
- The judge runs `RUN_DIR/pe_sim`, whatever it is; whoever runs it puts
  the kit's simulator there.
- `run_args.txt` may hold configuration (`clkdiv`, sampler settings and
  so on). That is the chip's hardware, not the instruction set; read it
  with `notes.md` when hand-ins are compared.
- A slow host is never provoked: the simulator refills the FIFO at once.

## Validation

    python3 -B selftest.py 1 2 3

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`).

- Interface: `tx_words` gives exactly the words the sheet prints, and the
  sheet holds them and the payload-only sentence.
- Example: the sheet's 13-row table of bursts equals the judge's ideal
  rises, and the generator's 480 rises (computed from a row of lit and
  dark units) equal the judge's (computed from burst positions).
- IRMP: on four sequences built for its repetition rules (six equal
  frames; a row broken by another command; 20-bit frames equal to IRMP but
  not to SIRC; 15-bit and 12-bit frames with one IRMP command),
  `irmp_wants` equals what IRMP prints.
- Waveforms: the ideal waveform passes all 16 cases of each seed (48).
  On two cases per seed (three frames of the three formats, and the last
  random case), 6 variants that must pass do (duty 63 and 125, every rise
  jittered by up to 2 cycles with random duty, first rise at 1,000 and at
  50,000, P0 low at cycle 100): 36 verdicts. 22 broken ones must fail,
  and do, 129 verdicts (3 skipped on a one-frame case, where they cannot
  apply): one bit flipped, most significant bit first, an address sent as
  8 bits, start bursts of 3 and 5 units, a 39.84 kHz carrier, one rise 3
  cycles late, one 3 early, duty 62 and 126, frames 1,000 cycles too close
  and 3 too far apart, first rise at 999 and 50,001, P0 low only at cycle
  101, P0 never driven low, bursts sent as a steady level, a frame
  missing, a frame repeated, one carrier period missing, a stray pulse
  after the last frame, P0 left high. The decoders also catch every
  coding fault (bit, order, length, start burst, steady level, missing or
  extra frame); the timing faults are caught by the waveform check only,
  as intended.
- RATE: for the ideal waveform the line equals the generator's own span
  (seed 1: `RATE bytes=12 cycles=2520177`).
- End to end: `accept.py` on a folder whose `pe_sim` is a stand-in that
  prints the ideal waveform for the words it is given (it never reads the
  program) gives 16 passes, a RATE line, `ACCEPT PASS`, exit 0, with a
  `run_args.txt` using every allowed flag; with one rise 3 cycles late,
  every case fails and `ACCEPT FAIL`, exit 1.
- Hand-in rules: 4 good `run_args.txt` files accepted (prefixes and
  `-thread1` included), 17 bad ones refused (`-tx`, `-tx1`, `-cycles`,
  `-inputs`, `-stimulus`, `-lines`, `-help`, `--config`, the ambiguous
  `-c` and `-conf`, two lines, a flag with no value, no `-mode 0=pp`, P0
  open-drain, P0 set back to input, `-thread1` naming another file or a
  missing one).
- The real simulator: the kit's `pe_sim` with two programs that are not
  SIRC firmware (one loops without writing P0; one drives P0 low and
  loops), each alone and with a looping thread 1. The simulator took the
  command lines and word files; all 16 cases of each failed cleanly on
  the waveform, with no RATE line.

A run of `accept.py` takes about 15 seconds.

## Repository files opened

`flex/census3/EXAMINER3.md`; `flex/PREREG3.md`, `flex/PREREG2.md`,
`flex/PREREG.md`; `flex/census/ook/TASK.md`, `flex/census/ook/hidden/README.md`
and `accept.py`; `flex/census2/partB/can/TASK.md`, the first 80 lines of
its `hidden/README.md` and its `accept.py`'s argument checks. Listings
only of `flex/census/dcf77/`, `flex/census2/c2/` and
`flex/census2/partB/can/` (they name hand-in `.s` files, which I did not
open; the receiver and bus templates were not needed for a transmitter).
`README.md`: the SIRC row, the table's header and the paragraph on IRMP.
`test/test.py`: lines 8315 to 8380 (`sirc_bursts`, `test_sony_sirc`) and
10225 to 10300 (`test_rc5_irmp`, `test_sirc_irmp`), whose edges also show
a few lines of the neighbouring Morse and SLE 4442 tests and the RC-5 IRMP
test; nothing was taken from them. `test/sigrok.py`,
`test/extra_decoders.sh`. Decoder source: `test/extra_decoders/ir_sirc/`
(`pd.py`, `lists.py`), `ir_irmp/` (`pd.py`, `irmp_library.py`), and in
`test/extra_decoders.src/libsigrokdecode/irmp/` the SIRCS parts of
`irmp.c`, `irmpprotocols.h` and `irmpconfig.h`, and the includes of
`irmp-main-sharedlib.c`. From the repository's test I took only the
decoders, their option and channel name, and `extra=True`. Its payload
is command 0x15, address 0x01. The first version of this test used
address 0x01 in the sheet's example and in three fixed cases; after
review it uses address 0x04 instead, and neither of the test's values is
used anywhere here now.

## Is a solution feasible on the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes. With
`clkdiv` 25 a tick is 2.5 us, a carrier period 10 ticks and a unit 240,
so every rise falls exactly on a tick and the +-2 cycle limit costs
nothing if the tick counts are right; a lit period is `set pins` 1, a few
ticks, `set pins` 0, the rest, inside a counted loop. OUT shifts least
significant bit first by default, which is SIRC's order, and the first
word gives the field lengths (5 or 8 address bits, 8 extended bits or
none). The part that needs thought is the 45 ms period: a frame lasts
4 + 2n + m units, so the dark time after it depends on how many bits were
1. A thread has X, Y, the ISR and the OSR (with `mov` between them) to
count that in, or can leave it to thread 1 as a 45 ms metronome on a spare
pin that thread 0 waits on. Neither needs more than a few dozen of the 256
words (the repository's own program is 40 instructions, per the README's
table). The risk is in equalising the ticks of the 0 and 1 paths and the
word fetches between fields, not in what the chip can do.

## Changes after review

The reviewer (`flex/census3/A/REVIEW3_A.md`, sirc) asked for two fixes,
made before any programmer started; nothing else changed.

- (a) Address 0x01 was the repository test's own choice. The sheet's
  example, the judge's fixed cases ("the task sheet's example", "the task
  sheet's three formats", "a key held") and the self-test now use address
  0x04, which, like 0x01, has one bit set, so every frame keeps its
  length. The sheet's example table (address rows) and words (0x0004)
  were redone; the frame still takes 32 units.
- (b) The receiver model's hold was 375 cycles (1.5 carrier periods), the
  figure in a comment of the repository's test. It is now 500 cycles (2
  carrier periods), for the reason given under "Demodulation" above, in
  `accept.py`, the sheet and this file.

The self-test was rerun on seeds 1, 2 and 3 and `selftest_output.txt`
overwritten: `SELFTEST PASS`, with the same counts as before.
