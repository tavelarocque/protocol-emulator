# Hidden test: Compact JTAG (IEEE 1149.7) probe, OScan1

This folder is the examiner's side of round 3, Part A, line 1 of
`flex/PREREG3.md`: "Compact JTAG (IEEE 1149.7): probe, OScan1 (`cjtag`)".
The programmer gets only the kit (`/Users/tavelarocque/census3-kits/cjtag/`:
`isa.md`, `pe_sim`, `TASK.md`) and never sees this folder until the
firmware is handed in. No firmware for the chip was written for this test,
not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal OScan1 probe as a waveform and rx-word generator in `pe_sim`'s output format, with named faults. Not chip firmware, and it shares no code with `accept.py` |
| `selftest.py` | checks the judge: the interface, the sheet's example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `README.md` | this file |

## The judge's decoder

The repository's chip-level test for this protocol (`test_cjtag` in
`test/test.py`) judges with sigrok's newer `cjtag` decoder, which is not in
the sigrok-cli 0.7.2 package: it runs `cjtag:tckc=tckc:tmsc=tmsc` with
`extra=True`, that is with `SIGROKDECODE_DIR` set to
`test/extra_decoders`, which `test/extra_decoders.sh` fills from
libsigrokdecode at commit `71f451443029322d57376214c330b518efd84f88`.
`accept.py` runs the same decoder from the same folder
(`REPO/test/extra_decoders`; `CJTAG_DECODERS` in the environment overrides
it, an empty value leaving sigrok-cli's own search path), as
`-P cjtag:tckc=TCKC:tmsc=TMSC -A cjtag`, on a VCD at 50 MHz whose two
channels are named TCKC and TMSC. The decoder is unchanged.

**Nothing is adjusted in what the decoder is handed.** It reads TCKC (the
chip's P0 output) and TMSC (the chip's P1 output AND the target's level),
cycle by cycle, as they are. The target holds each TDO bit across the
rising edge at which this decoder samples it, so, unlike round 2's C2
judge, no level needs moving.

What this decoder does and does not do, read from its source, which shaped
the sheet and the judge:

- It starts in `FOUR_WIRE` with its TAP in Run-Test/Idle, and in that mode
  runs the JTAG state machine on TMSC as TMS at every rising edge of TCKC.
  If the TMSC levels there walked it into Shift, it would crash (it joins
  `None` TDI bits); the fixed start (five 1s, then a 0) never does.
- It counts TMSC edges while TCKC is high and acts at the next rising edge:
  8 or more is a reset escape (`FOUR_WIRE`), exactly 6 a selection escape
  (`CJTAG_OAC`). A selection escape of 7 edges, which IEEE 1149.7 allows,
  it ignores, so the sheet fixes 6 (and 8 for the reset escape).
- It counts a TMSC change in the same sample as a falling edge of TCKC as
  made while TCKC was high. One such edge after an ordinary period is
  harmless to it; one in the falling edge that ends a selection escape
  makes it 7 and the decoder never leaves `FOUR_WIRE`. This was found with
  the first version of the judge's own ideal probe, which glitched there.
  The sheet therefore forbids a TMSC change in the very cycle of a TCKC
  edge (rule 2), everywhere, which is also the safe reading of IEEE
  1149.7's timing (a change at an edge could be seen on either side).
- After the selection escape it counts 12 activation bits (OAC, EC, CP),
  checks only the EC's last bit (1 for the 12-bit short form), and takes
  the 13th rising edge as the nTDI bit of the first OScan1 packet, resetting
  its TAP to Test-Logic-Reset. It does not check the OAC or CP values: the
  waveform check does.
- In OScan1 it reads nTDI, TMS and TDO at three rising edges, inverts the
  first, and runs the TAP at the third. At each Update-IR or Update-DR it
  prints `IR TDI: <bits> (0x..), n bits` and the same for TDO, with the
  first bit shifted on the right. The judge writes the wanted texts from
  that format and IEEE 1149.1's shift order, not from the decoder's output.
- It reads no TDO outside Shift and checks nothing about timing.

## Role, clock, pins

The role is the README table's, "probe, OScan1": the chip is the probe
(DTS), so it drives TCKC and its own TMSC bits and reads the target's TDO
bits back. That is the brief's BOTH role. The target (TS) is scripted with
`-stimulus`, so the sheet fixes when every edge happens and the script
lines up.

The README's row gives no pins, clock or line rate. Chosen here: core clock
50 MHz (one cycle 20 ns), TCKC 1 MHz (50 cycles a period, low 25, high 25).
P0 = TCKC, push-pull; P1 = TMSC, open-drain with a pull-up. Both modes are
required and checked in `run_args.txt`. (The repository test's docstring,
seen in a search for the decoder call, also puts TCKC on pin 0 and TMSC on
pin 1; the choice here is the natural one either way, clock first.)

## The protocol as the sheet fixes it

Sources: IEEE 1149.7's public descriptions of the escapes, the online
activation and OScan1, as implemented by OpenOCD's FTDI cJTAG support
(`cjtag_reset_online_activate`, `oscan1_mpsse_clock_*` in
`src/jtag/drivers/ftdi.c`) and documented by SEGGER ("J-Link cJTAG
specifics", the short connect sequence):

- The start, every run, periods 0 to 33 (TCKC falls at 1000 + 50u):
  a reset escape (8 TMSC edges while TCKC is high, TMSC 1 before it), five
  TMS 1 and one TMS 0 in JScan0 (a JTAG reset to Run-Test/Idle), a
  selection escape (6 edges, TMSC 0 before it), then OAC 1100b, EC 1000b,
  CP 0000b, each least significant bit first (0011 0001 0000 on the wire):
  the short form that puts a two-wire TAP.7 into OScan1.
- An escape of E edges occupies E + 1 periods: TCKC falls and rises as
  usual, then TMSC changes at the places of the next E periods (+-2),
  and TCKC falls at the place of the period after them.
- OScan1 from period 34: packets of nTDI, TMS, TDO. Packets 0 to 4 TMS 1,
  packet 5 TMS 0, then the scans: DR (1, 0, 0, n shift packets with TMS 1
  on the last, 1, 0, idle 0: n + 6 packets) and IR (1, 1, 0, 0, n, 1, 0,
  idle 0: n + 7). TDI is 0 (nTDI 1) outside the shift packets.
- The target drives the TDO period of each shift packet from 12 cycles
  after the place of its falling edge to 3 cycles after the place of the
  next falling edge; it drives nothing in any other TDO period.

### Narrowings, each stated in the sheet with its reason

- **TMSC open-drain with a pull-up**, where IEEE 1149.7 drives it
  push-pull with a keeper: the chip cannot release a push-pull pin
  (`isa.md`: modes are set by the host, per pin). The scripted target pulls
  low the same way.
- **One fixed grid, +-2 cycles on every TCKC edge and escape edge**: the
  target is scripted and cannot follow the chip.
- **Escape edge counts fixed at 8 and 6** (the standard allows 8 or more,
  and 6 or 7): one place per edge, and the decoder reads only 6.
- **The short-form activation only (OAC 1100b, EC 1000b, CP 0000b), no
  other scan format, no delays, no zero-bit scans, no deselection**: the
  line's role is "OScan1", and the decoder knows nothing else.
- **Shortest TAP paths, one idle packet after every scan, TDI 0 outside
  Shift**: fixed so that every edge has one place and the target's answers
  line up. The standard leaves TDI outside Shift free.
- **The target holds its TDO bit through the high phase itself** (in
  IEEE 1149.7 a keeper does), and starts 12 cycles after the falling edge,
  after the chip's latest moment for letting go (rule 5, 10 cycles).
- **TMSC changes from F + 1 to R - 1 only** (rule 2): see the decoder's
  edge counting above.

Not narrowed: any TDI and TDO bits, IR and DR scans of 1 to 32 bits, up to
8 scans a run, both edge cases of each word boundary (15, 16, 17, 31, 32
bits). OScan1 has no check field (no parity, no CRC), so there is no
damaged-check case and the sheet says so.

## The host interface

- DR scan of n bits (1 to 32): `0x1000 + n`, then the TDI bits in
  `(n + 15) // 16` words, TDI bit k in bit k of the first word (k < 16) or
  bit k - 16 of the second; unused bits 0.
- IR scan: the same with `0x2000 + n`.
- RX: per scan, the n TDO bits in the same layout, in order, nothing else.
  From thread 0's RX FIFO, or, if the hand-in uses thread 1, all from
  thread 1's (the judge refuses words from both, and `rx1` words without
  thread 1).

The sheet says "The host sends only the words defined above. All line
coding, framing and timing must be done by the firmware." The words carry
neither TMS nor the escapes, the activation code, the nTDI inversion or
the packet structure: those are the firmware's.

## What the judge does

Five fixed cases (the sheet's example: an IR scan of 4 bits and a DR scan
of 32 bits returning 0x4BA00477; one-bit scans; all-ones and all-zeros both
ways at 32 and 8 bits; word boundaries at 15, 16, 17 and 31 bits; eight
scans of mixed lengths) and eight seeded random ones (1 to 3 or 1 to 8
scans of random kind, length and bits; an IR scan's TDO starts 1, 0, as an
IEEE 1149.1 TAP captures 01 in its IR). For each case:

1. **The stimulus is checked first.** An ideal probe (accept.py's own,
   bits out 5 cycles after each fall) plus the scripted target must pass
   the waveform check and decode to exactly the wanted annotations; a
   failure there is a `judge:` fault, never the programmer's.
2. It builds the TX words and the stimulus from the interface and runs
   `RUN_DIR/pe_sim run RUN_DIR/cjtag.s -tx F -stimulus F2 -inputs 0xff
   -cycles N` (plus `-tx1` with an empty file when `-thread1` is used),
   then the arguments of `run_args.txt`, from `RUN_DIR`. `run_args.txt` is
   one line of `-config`, `-mode`, `-sampler`, `-bypass`, `-config1` and
   `-thread1 cjtag_t1.s` (pe_sim's unambiguous prefixes accepted), with
   P0 pp and P1 od; `-tx`, `-tx1`, `-stimulus`, `-inputs`, `-cycles`,
   `-lines`, `-help`, ambiguous prefixes, a `-thread1` naming any other
   file or a missing one, two lines and a flag with no value are setup
   failures. N = 1000 + 50U + 1000, U the period after the last packet.
3. **Waveform check**, from the chip's outputs (the `pins` lines):
   TCKC and TMSC high at cycle 0; TCKC exactly the scheduled edges, each
   within +-2 of its place, then nothing or one fall at the next period's
   place +-2 and low to the end; the chip's TMSC output changes only at
   F + 1 to R - 1 of some period (or after that last fall), except exactly
   E changes in each escape's high phase, each within +-2 of its place;
   TMSC released before the first fall; the chip's level at each rising
   edge equal to the wanted bit (JScan0 TMS, OAC/EC/CP, nTDI, TMS) and to
   the wanted level at the start of each escape; the chip's output 1 from
   F + 10 of every TDO period to the next fall, both included, and to the
   end of the run after the last packet.
4. **Decoder check.** The mode annotations, runs merged, must be exactly
   `FOUR_WIRE`, `CJTAG_OAC`, `CJTAG_EC`, `CJTAG_CP`, `OSCAN1`, and the
   `IR/DR TDI/TDO` bitstring annotations exactly the wanted TDI and TDO of
   every scan, in order, nothing extra. A decoder crash is a failure.
5. **RX check.** The rx words exactly as above, in order, nothing extra.
6. `RATE bytes=<ceil(total scan bits / 8)> cycles=<first to last pin
   change>` for the last passing case. A scan bit carries one TDI bit in
   and one TDO bit out; bytes counts the bits once. The span starts at
   TCKC's first fall (cycle 1000 or so), so it includes the 34 periods of
   the start, the six start packets and every idle packet.

## What the judge does not check

- Where and how the chip reads TDO: only the rx words. The target's bit is
  on the line from 12 cycles after the place of its falling edge to 3
  after the next, so any reading inside that holds.
- When the rx words are pushed, beyond their order.
- What TMSC does while TCKC is low, apart from the level at the rising
  edge and the TDO release: a glitch there passes (`lowglitch`), as it
  would on a real target, which samples at the rising edge.
- P2 to P7, the program's length, its clock divider, the bit sampler
  settings. `run_args.txt` may hold configuration constants; read it with
  `notes.md` when hand-ins are compared.
- What the firmware does with words that break the interface: never sent.
- A busy or slow target (no RDYC/DLYC), a target that drives TDO outside
  Shift, and anything after a failed activation: none happen.
- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must
  put the kit's simulator into the run folder.

## Validation (before any firmware existed)

    python3 -B selftest.py 1 2 3

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`, 80 s).

- Interface: the sheet's words (0x2004, 0x000E, 0x1020, 0x0000, 0x0000;
  rx 0x0001, 0x0477, 0x4BA0) are `tx_words` and `rx_words` of the example
  and appear in the sheet; 17 bits take two words; the stand-in's own
  parser reads all 52 scans of seed 1 back from the judge's words.
- Example: the sheet's start table, its IR-scan packet table, its 45-line
  stimulus file, the DR shift start (5700), the last TDO period (10900),
  U = 199 and N = 11950 all equal the judge's schedule; the ideal bus
  passes and decodes to the example's scans; the ideal bus of every case of
  every seed passes.
- Waveforms: 37 waveforms on 3 seeds, 111 verdicts, all as expected. The
  10 that must pass do: the ideal; every TCKC edge alternately 2 early and
  2 late; every edge 2 late; escape edges alternately 2 early and 2 late;
  bits put out in the cycle before the rise and in the cycle after the
  fall; TMSC released at F + 10; one more fall after the last packet; rx
  words all pushed at the end; one-cycle TMSC glitches while TCKC is low.
  The 27 broken ones all fail: one TDI bit wrong, TDI not inverted, MSB
  first, an rx word wrong, missing or extra, TDO read before the target
  drives it, one TCKC period 3 late and one 3 early, 51-cycle periods, bits
  changed while TCKC is high, in the cycle it falls and in the cycle it
  rises, TMSC not released for TDO, released at F + 11, a selection escape
  of 7 edges, a reset escape of 7, no reset escape, OAC/EC/CP MSB first,
  an escape edge 3 late, no idle packet, leaving Shift through Pause, IR
  scans along the DR path, one bit too few shifted, a TMSC pulse while
  TCKC is high after the last packet, one more TCKC period at the end, rx
  words from thread 1 without thread 1. Timing faults are caught by the
  waveform check alone; coding faults by the waveform and decoder checks;
  reading faults by the rx check.
- RATE: for the ideal the line equals the span from the generator's own
  output on every seed (seed 1: `RATE bytes=12 cycles=20125`).
- Hand-in rules: 21 `run_args.txt` files. The 6 good ones are accepted
  (including `-sampler`, `-bypass`, `-config1`, `-thread1 cjtag_t1.s`, and
  rx words from thread 1 when it is used); the 15 bad ones are setup
  failures (P1 pp, P0 od, P1 missing, `-tx`, `-tx1`, `-stimulus`,
  `-cycles`, `-inputs`, `-lines`, ambiguous `-c` and `-conf`, `-thread1`
  naming another file, `-thread1` with the file missing, two lines, a flag
  with no value).
- The real simulator: the kit's `pe_sim` with a one-instruction idle loop
  (not cJTAG firmware), on thread 0 and on both threads with an empty
  `-tx1` file. The simulator accepted every command line, word file and
  stimulus file, and all 13 cases of each failed cleanly, with no RATE
  line.

## What was read in the repository

`flex/census3/EXAMINER3.md`, `flex/PREREG3.md`, `flex/PREREG2.md`,
`flex/PREREG.md`; the templates `flex/census/ook/TASK.md`,
`flex/census/ook/hidden/README.md` and `accept.py`,
`flex/census2/c2/TASK.md`, `flex/census2/c2/hidden/accept.py`, `README.md`
and parts of `selftest.py` and `ideal_wave.py`,
`flex/census2/partB/can/hidden/README.md` (no hand-in folder of any of
them); the README's protocol table row for Compact JTAG; in
`test/test.py`, a search for "cjtag" and the lines with the decoder call
(1666 to 1690); `test/sigrok.py` (the trace and decode helpers);
`test/extra_decoders.sh`; the decoder `test/extra_decoders/cjtag/`
(`__init__.py`, `pd.py`). From `test/test.py` only the decoder, its
options, its channel names and `extra=True` were taken. The search and
those lines also showed the test's made-up IDCODE, its IR values and its
expected annotation strings; none of them was used (the example's
0x4BA00477 is a public Arm debug-port IDCODE, and every wanted text is
built from the decoder's format code). No firmware, no `.s` file, nothing
under `examples/`, `host/`, `bin/`, `hw/`, `src/`, `model/`, `fpga/` or
`playground/` was opened.

## Is a solution feasible on the full instruction set?

Not shown: no firmware was written. My view from `isa.md` is yes, and it
is a fair but long task. Every edge sits on a 25-cycle grid, so `clkdiv` 5
(10 ticks a period) puts every TCKC edge one cycle after its place and
leaves ticks for TMSC at F + 5, inside rule 2 and rule 5; side-set can
drive TCKC while `set pins` or `out pins` drives TMSC. The nTDI inversion
can be done on a whole word with `not` (v2.4) or by branching on the bit;
`in pins, 1` with `in_base` 1 collects TDO least significant bit first, so
`push` gives the sheet's layout. The work is in the start sequence (two
escapes and 12 activation bits, about 34 periods of constant levels, which
want a compact loop or a table in the OSR), in fixed TMS paths that differ
for IR and DR, in counting n across one or two data words with TMS 1 on the
last bit, in fetching the next command inside one idle packet's 150 cycles,
and in keeping every path through a packet the same length. The two traps
the judge checks directly are a TMSC change in the same cycle as a TCKC
edge (natural with side-set) and not letting go of TMSC within 10 cycles
of the TDO period's fall. The repository's own firmware for this role is
55 instructions (README table).
