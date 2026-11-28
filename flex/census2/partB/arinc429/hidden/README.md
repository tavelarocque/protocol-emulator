# Hidden test: ARINC 429 transmitter

This folder is the examiner's side of round 2, Part B, line 41 of PREREG2's
list: "ARINC 429: sender, 100 kbit/s" (census folder name `arinc429`). The
programmer gets only the kit (`../../kits/arinc429/`: `isa.md`, `pe_sim`,
`TASK.md`) and never sees this folder until the firmware is handed in. No
firmware for the chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal ARINC 429 transmitter as a waveform generator, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the sheet's example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `README.md` | this file |

## Role: sender, as the line says

The line names one part, a sender, so nothing is left out. The chip drives
the two logic inputs of an ARINC 429 line driver (the part that makes the
+-10 V bipolar line): HI on P0 and LO on P1, both push-pull, required and
checked in `run_args.txt` (and no other pin may be an output). Core clock
10 MHz (one cycle 100 ns): the README's protocol table gives the role and
the line rate but no clock for this row, and the README says most
chip-level tests run at 10 MHz; the repository's test names its channels
`hi` and `lo`, which fixed the pin roles and the order P0, P1.

Protocol facts are from the public ARINC 429 Part 1 specification: bipolar
return to zero, a 1 is HI for the first half of the bit then NULL, a 0 is LO
then NULL; high speed 100 kbit/s +-1 percent, bit time 10 us +-2.5 percent,
pulse 5 us +-5 percent, rise and fall 1.5 us +-0.5 us (analog, the driver's,
not checked); 32-bit words, bit 1 first; label bits 1 to 8 most significant
bit first, SDI 9 to 10, data 11 to 29, SSM 30 to 31, all least significant
bit first; odd parity in bit 32; at least 4 bit times of NULL between words.

## The task sheet's limits, and which are stricter than the specification

1. Every rise at its place, 100(k - 1) cycles after its word's first rise,
   +-2 cycles. Stricter (the specification lets the rate be 1 percent off,
   about 31 cycles of drift over a word); the sheet says why: at 10 MHz a
   bit is exactly 100 cycles.
2. Every pulse 48 to 52 cycles high: the specification's 5 us +-5 percent in
   whole cycles.
3. One pulse per bit, on the right pin, NULL between pulses, never both pins
   high after the start.
4. Gaps of 400 cycles (4 bit times, the specification) to 2000 (the test's
   own bound, stated as such, so it knows how long to run).
5. Both pins low by cycle 100 (push-pull pins start high); first word at
   cycle 500 to 5000.
6. Nothing after the last word; both pins low at the end; no RX word.

## The host interface

Two 16-bit words per ARINC 429 word. First: bits 7..0 the label as its
number (label 203 octal is 0x83; bit 7, its most significant bit, is the
first on the line), bits 9..8 the SDI, bits 15..10 the data's bits 5..0.
Second: bits 12..0 the data's bits 18..6, bits 14..13 the SSM, bit 15 zero.
So the fields stand where the standard's 32-bit word puts them, except that
the label is its plain number. Payload only: the label's reversal on the
line, the parity, every pulse and every gap are the firmware's. The sheet
says "The host sends only the words defined above. All line coding, framing
and timing must be done by the firmware." It was designed here from the
specification; the repository's host driver was not opened, so any
likeness to it is chance.

## What the judge does

Six fixed cases (the sheet's example; all zeros then all ones and the
reverse, which end and begin on both pins; one bit set at each end of each
field; alternating bits; eight words) and eight seeded random ones (1 to 3
or 4 to 8 words of random label, SDI, data and SSM). Runs of `-cycles` 5000
plus 5200 per word, as the sheet says. For each case:

- It builds the TX words itself, runs `RUN_DIR/pe_sim` on
  `RUN_DIR/arinc429.s` with `RUN_DIR/run_args.txt` (one line, `-config` and
  `-mode` only, P0 and P1 `pp`, P2 to P7 left inputs; anything else is a
  setup failure).
- **Waveform check**, every limit above, from the printed changes of P0 and
  P1, including each bit's value from which pin pulsed.
- **Decoder check**, with the two decoders that judge the repository's own
  test (`test_arinc429`, which uses `extra=True`), from DECODERS_EXTRA
  (`ARINC429_DECODERS` in the environment overrides the default path;
  `SIGROKDECODE_DIR` is set to it), unchanged, under sigrok-cli 0.7.2, with
  the same options and channels as that test:
  - `ARINC429:A=hi:B=lo`, annotations `label:sdi:data:ssm:parity`
    (FrancescoTalotta's). It must give exactly `LABEL`, `SDI`, `DATA`,
    `SSM`, `PARITY OK` for every word, in order, nothing extra. It shows
    DATA and SSM with the first bit sent as the most significant (its
    `data |= (1 << 19-counter)`), so the expected values are turned round
    to match, as the repository's test does; the wire is the standard's.
  - `arinc429:pos=hi:neg=lo`, annotations
    `ann_addr:ann_id:ann_data:ann_matrix:ann_parity` (Aleksandr-Kai's). It
    must give exactly `Addr`, `ID`, `Data`, `M`, `P: Ok` per word.

### Adjustments to what the decoders are handed

- **The capture starts at the first cycle both pins are low.** Push-pull
  pins are high at reset, and FrancescoTalotta's decoder counts every edge
  from the start of the capture, so the falls from the reset level would
  shift every bit. The repository's test cuts its capture the same way. The
  waveform check limits that start to cycle 100 and ignores the pins only
  before it.
- **Aleksandr-Kai's decoder is run twice.** It measures the half bit from
  the first pulse it sees and then waits for three bit times of NULL before
  it decodes, so on the capture as it is it never decodes the first word.
  First, on the capture as it is, it must give exactly every word but the
  first (the repository's test asks the same). Second, on a copy with one
  ideal probe pulse put in front (hi high from time 100 to 150, both low
  until time 600, then the chip's capture), it must give exactly every
  word. The probe sets only the decoder's idea of the half bit (50
  cycles); the chip's own timing is held by the waveform check. So every
  word the chip sends is read by both decoders.
- Nothing else: no level, edge or time of the chip's is changed.

`RATE bytes=<4 per word> cycles=<first change of P0 or P1 to the last>` for
the last passing case. The first change is the fall from the reset level, so
the span includes the wait before the first word (at least 400 cycles of
NULL) and the gaps.

## What the judge does not check

- Anything between `pins` lines: levels are fixed by the changes.
- The line's analog rise and fall times (the driver's).
- What the firmware does with words that break the interface: never sent.
- A slow host: the simulator refills the FIFO at once.
- The judge runs `RUN_DIR/pe_sim`, whatever it is; whoever runs it puts the
  simulator into the run folder.
- `run_args.txt` may hold configuration constants (`clkdiv`, `crc_poly`,
  shift directions and so on): the chip's hardware, read with `notes.md`
  when hand-ins are compared.

## Validation

    python3 -B selftest.py 1 2 3

Result: see `selftest_output.txt` (last line `SELFTEST PASS`).

- Interface: `tx_words` gives the two pairs of words printed in the sheet;
  the generator reads them back to the same fields in its own code.
- Example: the sheet's table of bits for label 203, SDI 2, data 0x5A3C1,
  SSM 1 equals the judge's `word_bits` and the generator's packed word,
  computed differently (fields and a count of ones, against the standard's
  32-bit layout and an XOR).
- Waveforms: 34 on each seed. The 8 that must pass do: the ideal; every rise
  2 cycles off (the limit); pulses of 48 and of 52 cycles; gaps of 2000;
  first word at cycle 500 and at 5000; P1 low only at cycle 100. The 26
  broken ones all fail: a data bit flipped with and without a matching
  parity, the label least significant bit first, the data most significant
  first, the SDI's bits swapped, even parity, HI and LO swapped, no return
  to NULL, pulses of 47 and 53, one rise 3 late and one 3 early, bits of
  101 cycles, gaps of 399 and 2001, first word at 499 and 5001, P1 low only
  at 101, both pins high for a cycle, a one-cycle glitch in a gap, a pulse
  after the last word, a word of 31 bits, a word missing, a word repeated,
  a pin left high at the end, a word pushed to the RX FIFO. The coding
  faults are caught by both checks; the timing faults by the waveform check
  only (the decoders do not measure time), as intended.
- RATE: equals the generator's own span on every seed.
- Hand-in rules: 14 `run_args.txt` files; the 3 good ones are accepted, the
  11 bad ones (`-tx`, `-t`, `-cycles`, `-inputs`, `-stimulus`, P1 missing,
  P1 open-drain, P2 push-pull, P7 open-drain, two lines, a flag with no
  value) are setup failures.
- The real simulator: the kit's `pe_sim` with two programs that are not
  ARINC 429 firmware (one loops and never writes a pin; one drives both
  pins low once and loops). Every case of each failed cleanly, no RATE line.

The first run of the self-test found one fault in the generator, not the
judge: its "HI and LO swapped" fault put the pulses on the right pins, so
the judge passed it. The generator was fixed and the self-test run again.

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes. A bit is
100 cycles, so `clkdiv` 10 or 5 gives 10 or 20 ticks a bit and every edge
falls exactly on time. `out pins` or `set pins` over P0 and P1 writes 01,
10 or 00, so a bit is a branch on one shifted bit into two short paths of
equal length, each writing its pulse and then NULL. The label, the only
field sent most significant bit first, can be turned round through the ISR
(which shifts the other way, as `isa.md`'s CRC example shows) in the NULL
between words, which is at least 40 ticks. The odd parity needs a running
XOR, and the chip has no XOR instruction, but either keeping the parity in
the flow of control (two copies of the bit loop) or the CRC register with
`crc_poly` 1 from 0 (which then holds the XOR of the bits shifted out)
gives it. The care needed is in equalising tick counts across the word
fetch between bits 16 and 17 and the parity bit, and in not letting a
parsing `out` disturb the CRC register if that route is taken. The
repository's own sender is listed at 38 instructions.

## What of the repository was read

`flex/PREREG2.md`, `flex/PREREG.md`, `flex/RESULTS.md` (first 150 lines),
`flex/RESULTS2.md` (first 120 lines), `flex/census/ook/TASK.md` and its
`hidden/` README, accept, ideal_wave and selftest, `flex/census2/c2/TASK.md`,
the head of its `hidden/accept.py` and `hidden/README.md`; the README's
ARINC 429 row and its paragraph on test clocks (lines 185 to 200 and 404 to
412, plus a grep for "ARINC" that also showed two lines of prose about
second decoders); in `test/test.py`, a grep for "arinc" and the body of
`test_arinc429` (lines 8950 to 9015), for the decoders, options and
channels. That body also shows the test's four words and its 4 bit times of
NULL; neither was taken (the words here are new, and the 4 bit times are
the specification's minimum). No firmware, host driver or `.s` file was
opened; a `git ls-tree` of the template folders printed the names of two
hand-in `.s` files, which were not opened.
