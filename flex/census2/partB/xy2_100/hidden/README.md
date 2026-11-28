# Hidden test: XY2-100 controller, both axes at 2 MHz (round 2, Part B)

This folder is the examiner's side of the round-2 census, Part B, for
PREREG2 line 30, "XY2-100: controller, both axes at 2 MHz". The programmer
gets only the kit (`../../kits/xy2_100/`: `isa.md`, `pe_sim`, `TASK.md`) and
never sees this folder until the firmware is handed in. No firmware for the
chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal XY2-100 controller as a waveform generator in pe_sim's output format, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface and the sheet's example, the frame code, every waveform, RATE, the hand-in rules, end to end through `main`, and the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## Role: controller, both axes, on one thread

The line names one part, the controller, driving both axes. The
repository's own program uses two threads (its README row says "17 + 20"
instructions); Part B kits run one thread. One thread can do both axes
honestly, because in XY2-100 the two axes share CLK and SYNC and send their
frames bit for bit together, so the task asks for both axes on thread 0.
Nothing is left out of the line. Narrowed, with the reason in the sheet:
only the 16-bit position frame (no XY2-100-E 18-bit frames, no command
frames, no Z axis), and the scanners' status lines are not read (the
decoder's status channel is optional and the line names no reading).

## Pins, clock, line rate

The README's table gives the role and the 2 MHz line rate but no pins and
no clock. The pins are the channel order of the repository's chip-level
test's trace (CLK, SYNC, X, Y on P0 to P3), all push-pull. The clock is
50 MHz, the chip's maximum, which the brief allows: one cycle is 20 ns, a
bit 25 cycles, a frame 500 cycles (100 kHz).

## The host interface

Two 16-bit words per frame: X's position, then Y's, each the 16 position
bits, sent most significant bit first. Nothing else. The control bits
0 0 1, both parity bits, SYNC, CLK, the frame timing and the end of the
stream are the firmware's. The sheet says "The host sends only the words
defined above. All line coding, framing and timing must be done by the
firmware." This is not the repository's host driver's interface, which I
did not read.

## The decoder

sigrok's `xy2-100` decoder from libsigrokdecode's newer source, the folder
`test/extra_decoders.sh` fetches (`decoders_extra`, commit 5b72d88 "as
fetched by test/extra_decoders.sh at demo 21090fb"), unchanged, run with
sigrok-cli 0.7.2 and `SIGROKDECODE_DIR` set to it. The environment
variable `XY2_DECODERS` overrides the default folder. The repository's
test judges with `xy2-100:clk=clk:sync=sync:data=X` once per axis and the
annotation classes `type:parity:position:warning`; the judge does the
same, once with data on X and once on Y, and both must agree with what was
sent.

## What the judge does

Eight fixed cases (centre; the sheet's example; all zeros and all ones;
alternating bits; parity 0 and 1 on each axis; one pair three times; X and
Y equal; 64 pairs) and eight seeded random ones (1 to 8 or 1 to 64 pairs).
`-cycles` is 1550 plus 500 per pair, as the sheet says. For each case:

- It builds the TX words itself, runs `RUN_DIR/pe_sim` on
  `RUN_DIR/xy2_100.s` with `run_args.txt` (one line, `-config` and `-mode`
  only, P0 to P3 `pp`, P4 to P7 inputs; anything else is a setup failure).
- **Waveform check**, from the printed pin changes: CLK low by cycle 100,
  low at least 10 cycles before the first rising edge, which is by cycle
  1000; every rising edge within +-1 cycle of 25k cycles after the first
  (position, not spacing); high and low times 10 to 15 cycles; exactly 20
  rising edges per pair plus one that closes the last frame, then no CLK
  edge to the end; SYNC, X and Y never changing within 5 cycles of a
  falling edge, at most once between two falling edges, and after the
  closing rising edge at most once and no later than 10 cycles after it;
  and SYNC, X and Y at every falling edge equal to the ideal stream, bit
  for bit (control bits, position MSB first, even parity, SYNC low only in
  bit 19).
- **Decoder check**: P0 to P3 exactly as printed become a VCD at 50 MHz,
  sigrok-cli decodes it twice, and the annotations must be exactly
  `16 bit Position Frame`, `OK`, the position as a signed number, for each
  pair in order, nothing else, no warning.
- `RATE bytes=<4 per pair> cycles=<first change of P0..P3 to the last>` for
  the last passing case. The first change is the fall from the reset level
  (cycle 1 or so), so the span includes the wait before the first frame.

### Adjustments to what the decoder is handed

None. The capture is the four lines exactly as pe_sim prints them, the
start-up level included. The decoder reports each bit at the rising edge
after it, which is why the sheet asks for the closing rising edge: it is
part of the protocol (a bit lasts from rising edge to rising edge), not an
allowance for the decoder.

## What the judge does not check

- The setup and hold numbers, the +-1 cycle grid and the 40 to 60 percent
  duty cycle are the sheet's, stricter than XY2-100's published text, which
  gives a nominal 2 MHz clock and says data changes on the rising edge and
  is read on the falling one. The sheet says so and why.
- Levels of SYNC, X and Y before the first rising edge (not sampled).
- What the firmware does with words outside the interface, or with a slow
  host (the simulator refills the FIFO at once).
- P4 to P7's output bits: they are inputs, so they drive nothing.
- `run_args.txt` may hold configuration constants (`clkdiv`, bases,
  `crc_poly`, and so on): that is the chip's hardware, to be read with
  `notes.md` when hand-ins are compared.
- The judge runs `RUN_DIR/pe_sim`, whatever it is.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS` (`selftest_output.txt`).

- Interface: `tx_words` gives the sheet's example words, the sheet holds
  the required sentences, and its two example frames equal `frame_bits`.
- Code: `accept.frame_bits` equals the generator's own (parity from a
  population count) on 2000 random words, all with even parity.
- Waveforms: 10 good and 26 broken on each of 5 seeds, 180 verdicts, all
  as expected. Good: the ideal; data changing 8 cycles before its rising
  edge and 7 after it (hold and setup exactly 5); CLK high 10 and 15
  cycles; every rising edge up to 1 cycle off; first rise at cycle 1000;
  CLK low at cycle 100 with the first rise at 110; lines held, or moved 7
  cycles after, the closing rising edge. Broken, all failing: one X bit
  flipped, a wrong Y parity, X sent LSB first, control bits 000, SYNC low
  for two bits, SYNC high through the parity bit, X and Y swapped, a pair
  missing, a pair sent twice, no closing rising edge, the last pair sent
  again, a frame of zeros after the last, CLK falling after the closing
  edge, SYNC changing 11 cycles after it, one rising edge 2 cycles late, a
  26-cycle bit, high 9 and 16, setup 4, hold 4, a one-bit gap between
  frames, CLK low only at cycle 101, first rise at 1001, CLK low only 9
  cycles before the first rise, a CLK pulse before the first frame, and a
  glitch on X away from any falling edge. The coding faults are caught by
  both checks; the timing and ending faults by the waveform check, as
  intended.
- Hand-in rules: 4 good `run_args.txt` lines accepted, 12 bad refused.
- End to end: a stand-in `pe_sim` (a script that prints the generator's
  jittered ideal waveform for its `-tx` words) gives `ACCEPT PASS` with a
  RATE line; with one X bit flipped, and with hold 4, `ACCEPT FAIL`.
- The real simulator: the kit's `pe_sim` with two programs that are not
  XY2-100 firmware (one loops without writing a pin, one drives P0 to P3
  low once and loops). All 16 cases of each fail cleanly, no RATE line.

## Files of the repository I opened

`flex/PREREG2.md`, `flex/PREREG.md`, `flex/RESULTS.md`, `flex/RESULTS2.md`,
`flex/census/ook/TASK.md`, `flex/census/ook/hidden/README.md` and
`accept.py`, `flex/census2/c2/hidden/accept.py` (its first 120 lines and the
lines naming the decoder folder), `README.md` (the protocol table's header
and the XY2-100 row), `test/test.py` (the comment above the motion tests
and `test_xy2_100`), `test/sigrok.py`, the first 40 lines of
`test/extra_decoders.sh`, and the decoder `decoders_extra/xy2-100/pd.py`.
No `.s`, `examples/`, `host/` or other forbidden path. Reading
`test_xy2_100` showed its points, its use of two threads and the packet
buffer, and its "one more point" ending; none of that went into the sheet
or the judge (my payloads, interface and ending are my own; the dshot,
dcf77 and lpc templates were not opened beyond file listings).

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes, but it is
the hardest part of the line. A bit is 25 cycles at `clkdiv` 1, enough
instructions per bit. CLK can be side-set, SYNC and the control bits are
constants. The hard part is two data words and two parities with one OSR,
four 16-bit registers and no shift or exclusive-or: the bits of both words
must come out together. Swapping the OSR between the two words each bit
(`mov osr, x` ... `mov x, osr`, which keeps the shifted remainder) works,
and the CRC register with polynomial 0x2 keeps two interleaved parities
(each bit fed goes to the other accumulator), if the program feeds it X and
Y bits alternately. The end of the stream needs the closing rising edge
before the thread blocks on an empty FIFO, which a pull placed after it
gives for free.
