# Hidden test: JTAG (IEEE 1149.1) controller

This folder is the examiner's side of round 2, Part B, line 6 of PREREG2's
list ("JTAG: controller"), census folder name `jtag`. The programmer gets
only the kit (`../../kits/jtag/`: `isa.md`, `pe_sim`, `TASK.md`) and never
sees this folder until the firmware is handed in. No firmware for the chip
was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal JTAG controller as a waveform and rx-word generator, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the sheet's tables and example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## Role: both (the chip is the JTAG controller)

PREREG2 gives the role as "controller". A JTAG controller drives TCK, TMS
and TDI and reads TDO, so on the wire it is both: it sends, and it reads
what the TAP shifts out. The TAP is scripted with `-stimulus`, so the task
sheet fixes when every TCK pulse happens and the script lines up. Nothing
of the line is left out; one thread does all of it.

## What was read in the repository, and where each choice comes from

Read, as the brief allows: `flex/PREREG2.md`, `flex/PREREG.md`,
`flex/RESULTS.md`, `flex/RESULTS2.md`; two of the templates, in full
(`flex/census/ook/TASK.md` and its `hidden/` README, judge, generator and
self-test; `flex/census2/c2/TASK.md` and its `hidden/` README and judge;
`dcf77` and `lpc` were not opened beyond their file names; no `.s` file
and no hand-in was opened);
the README's protocol table (its JTAG row); in `test/test.py`, the JTAG
tests only (`test_thirdparty_jtag`, `jtag_session`, `JTAG_BUS`, the decoder
calls of `test_jtag_stm32` and `test_jtag_ejtag`); `test/sigrok.py`;
`test/extra_decoders.sh`; the kit's `isa.md`; the decoder's source.

- **The decoder.** The README's row says the JTAG controller is checked
  against "cocotbext-jtag and an IEEE 1149.1 device". `test_thirdparty_jtag`
  judges with cocotbext-jtag's `JTAGMonitor`, which is a cocotb Python
  monitor, not a sigrok decoder, and cannot run under sigrok-cli 0.7.2. The
  other tests that run the same JTAG firmware (`test_jtag_stm32`,
  `test_jtag_ejtag`) judge the wire with sigrok's `jtag` decoder, the
  packaged one (no `extra=True`), channels `tdi`, `tdo`, `tck`, `tms`
  (`JTAG_BUS`), with part-specific decoders stacked on it. So the judge is
  sigrok-cli 0.7.2's packaged `jtag` decoder (libsigrokdecode 0.5.3,
  `/usr/share/libsigrokdecode/decoders/jtag`), unchanged. The stacked
  `jtag_stm32` and `jtag_ejtag` decode the instruction sets of two
  particular parts, not the protocol, and are not used. `JTAG_DECODERS` in
  the environment overrides the decoder folder; the judge sets
  `SIGROKDECODE_DIR` to it (by default the packaged folder itself, which is
  the same as setting nothing).
- **Pins.** The README's table gives no pins, clock or line rate for JTAG.
  The pins are the channel mapping `jtag_session` gives the decoder's
  channels: TCK P0, TMS P1, TDI P2, TDO P3 (input). P0 to P2 push-pull.
- **Clock and line rate** are therefore the examiner's choice: core clock
  50 MHz (the brief's limit; one cycle 20 ns), TCK 1 MHz (50 cycles a
  slot), the same grid round 2's C2 sheet used. A comparison of line rate
  with the repository's firmware means nothing here, since the README
  states none.
- Reading those tests showed, on screen, their IDCODE constants, the
  values their sessions shift and part of their TAP models. Nothing else
  was taken from the test: not its TAP models, IDCODEs,
  register values, host words or schedule. The host interface, the
  schedule, the stimulus and every payload are written here from IEEE
  1149.1.

Protocol facts are from IEEE 1149.1: the 16-state TAP controller and its
TMS transitions on the rising edge of TCK; five TMS-1 edges reach
Test-Logic-Reset from any state; Capture, Shift (LSB first, TDI taken and
TDO given at each rising edge leaving Shift-xR), Exit1, Update; TDO changes
on the falling edge of TCK and is driven only in Shift-xR; the instruction
register captures ...01 in its two lowest bits and has at least 2 bits;
TCK may be stopped at 0 indefinitely.

## Clock, pins, schedule

- Core clock 50 MHz. P0 TCK, P1 TMS, P2 TDI push-pull; P3 TDO input (the
  default); all four modes are required and checked in `run_args.txt`.
- TCK is high from reset and must be driven low by cycle 100, then stays
  low between pulses.
- Slots of 50 cycles. The pulse of slot s rises at 2000 + 50s and falls at
  2025 + 50s, each edge within +-2 cycles. Command 0 starts in slot 0; a
  command's pulses take consecutive slots; one idle slot (no pulse) after
  each command. No other TCK edges.
- Commands as TMS paths, all from and to Run-Test/Idle: reset 1,1,1,1,1,0;
  IR scan 1,1,0,0, n shift pulses (TMS 1 on the last), 1,0; DR scan
  1,0,0, n shift pulses, 1,0; idle m pulses of TMS 0.
- Setup and hold: no change of TMS (every pulse) or of TDI (the n shift
  pulses) in cycles E - 1 to F - 1 of a pulse that first shows high at E
  and low at F; a change in cycle F is allowed. So at least 40 ns setup and
  hold through the high phase.
- The TAP puts the bit read at a rising edge on TDO from 3 cycles after the
  place of the previous falling edge to 3 cycles after the place of this
  pulse's falling edge, and releases TDO (pull-up, 1) outside Shift-xR. With
  +-2 allowed on the edges, the TAP always changes TDO after the chip's
  actual falling edge, and TDO is steady for at least 20 cycles around
  every rising edge.
- Run length N = 2000 + 50(S + 2), S the slot after the last command's
  idle slot.

### Narrowings, and why (all stated in the sheet)

- No Pause-xR / Exit2-xR. sigrok's `jtag` decoder collects a bit at every
  rising edge whose old state is Shift-xR or Exit1-xR and drops only the
  last one at Update, so a scan through Pause-xR gains a bit (checked: the
  `pause` waveform fails in the decoder check). The sheet says so.
- Every command starts and ends in Run-Test/Idle (no Update to
  Select-DR-Scan shortcut), so that every command has one fixed shape.
- IR scans 2 to 32 bits, DR scans 1 to 32, idles 1 to 255 clocks; every run
  starts with a reset. No TRST.
- Fixed TCK and +-2 cycle edges: the TAP is scripted and cannot follow the
  chip, so the schedule is fixed. That is stricter than 1149.1, which lets
  TCK run at any rate and stop; the sheet says why.

## The host interface

- Reset: 0x1000. IR scan of n bits: 0x2000 + n, then TDI data words. DR
  scan: 0x3000 + n, then data words. Idle of m clocks: 0x4000 + m.
- Data words: one for n up to 16, two for 17 to 32; scan bit k (bit 0
  shifted first) in bit k mod 16 of word k div 16; bits beyond n zero.
- RX: for every scan, the TDO bits packed the same way, in order, nothing
  else.

The sheet says "The host sends only the words defined above. All line
coding, framing and timing must be done by the firmware." The words carry
no TMS level and no state: the firmware turns the command number into the
TMS path, sets TMS 1 on the last shift bit, makes every pulse and idle slot
and packs TDO into words.

## What the judge does

Seven fixed cases (the sheet's example; resets and idles only; the shortest
scans; all-zero and all-one scans of 8 and 32 bits; scans of 15, 16, 17, 31
and 32 bits; a 255-clock idle and a reset between scans; a session of
eight commands) and eight seeded random ones (a reset, then 1 to 3 or 4 to
11 random commands). For each case:

- **The stimulus is checked first.** An ideal controller of accept.py's
  own plus the scripted TAP must pass the waveform check and decode to
  exactly the wanted annotations. A failure there is a `judge:` fault,
  never the programmer's.
- It builds the TX words and the stimulus from the interface and runs
  `RUN_DIR/pe_sim` on `RUN_DIR/jtag.s` with `RUN_DIR/run_args.txt` (one
  line, `-config` and `-mode` only, P0 to P2 pp and P3 in required;
  anything else is a setup failure).
- **Waveform check**, from the chip's outputs: TCK low by cycle 100;
  exactly one pulse per scheduled slot after that, each rising and falling
  edge within +-2 of its place; TCK low at the end; TMS steady through
  every pulse's window and equal to the path's level at each rising edge;
  TDI steady through every shift pulse's window and equal to the host's
  bit at its rising edge.
- **Decoder check.** TCK, TMS, TDI (the chip's outputs) and TDO (the TAP's
  level) become a VCD at 50 MHz, one sample per cycle.
  `sigrok-cli -P jtag:tdi=TDI:tdo=TDO:tck=TCK:tms=TMS -A jtag` reads it.
  Its bitstrings (`IR TDI: ... (0x..), n bits`, then `IR TDO: ...`, or DR)
  must be exactly the wanted ones in order; its state annotations exactly
  the states the TAP passes through; its bit annotations exactly each
  scan's TDI and TDO bits; nothing else.
- **RX check.** The `rx` words must be exactly the TDO bits packed as the
  sheet says, in order, nothing extra.
- `RATE bytes=<payload bytes> cycles=<first to last pin change>` for the
  last passing case. Payload bytes are the sum over the case's scans of
  n/8 rounded up. The span starts at TCK's first fall (cycle 1 or so), so
  it includes the 2000 cycles before slot 0 and every idle slot.

### Decoder behaviour the judge relies on, measured here

- The decoder starts in Run-Test/Idle, not Test-Logic-Reset, and names at
  each rising edge after the first the state before that edge. The judge's
  wanted state list is computed from Run-Test/Idle through the run's TMS
  values; the reset's five 1s bring the decoder (and any real TAP) to
  Test-Logic-Reset whatever it assumed.
- It reads TDI and TDO in the sample of the rising edge. The chip may not
  change TDI in the window, and the TAP's TDO is steady there, so the
  sample is unambiguous. Nothing in the capture is adjusted: unlike C2's
  and LPC's judges, this one hands the decoder the wire exactly as it is.
- Its bitstrings print the last bit shifted on the left; the hex value is
  therefore the scan value with bit 0 shifted first, which is the sheet's
  packing.

## What the judge does not check

- TDI at pulses that shift nothing: the TAP does not read it, and the
  sheet says it may be anything (the `tdifree` waveform passes).
- How and when the chip samples TDO: only that the pushed words are the
  TAP's bits.
- When the rx words are pushed, beyond their order.
- What the firmware does with words that break the interface: never sent.
- The levels written on P3 to P7 (inputs; they drive nothing).
- A TAP that answers late or a TCK that stops: never exercised.
- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must put
  the simulator into the run folder.
- `run_args.txt` may hold configuration constants (`clkdiv`, bases,
  side-set, shift directions and so on). That is the chip's hardware, not
  the instruction set; read the configuration line with `notes.md` when
  hand-ins are compared.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`).

- Interface: `tx_words` and `rx_words` give exactly the words printed in
  the sheet (0x1000, 0x2004, 0x0002, 0x3008, 0x00A5 and the pushed 0x0005,
  0x003C; a 20-bit DR scan as 0x3014, 0xBCDE, 0x000A, two words back), and
  the stand-in reads the judge's words back into the same commands with
  its own parser.
- The sheet: its 16-state table equals the judge's diagram and the
  generator's (which finds its TMS paths by searching that diagram, where
  the judge lists them); its example table, slot by slot (29 pulses, idle
  slots 6, 17 and 31, rising edges, TMS, TDI and TDO), its stimulus file,
  S = 32 and N = 3700 equal the judge's schedule and stimulus; sigrok reads
  the ideal example bus as `IR TDI: 0010 (0x2)`, `IR TDO: 0101 (0x5)`,
  `DR TDI: 10100101 (0xa5)`, `DR TDO: 00111100 (0x3c)`. On every case of
  every seed the ideal bus with the judge's stimulus passes and decodes.
- Waveforms: 34 waveforms on 5 seeds, 170 verdicts, all as expected. The
  8 that must pass do: the ideal; edges alternately 2 early and 2 late;
  every edge 2 late; TMS and TDI changed 2 cycles before the rise (the
  setup limit); changed in the very cycle TCK falls; TCK first driven low
  at cycle 100; rx words pushed only at the end; TDI changing at random
  wherever the TAP does not read it. The 26 broken ones all fail: one TDI
  bit flipped; scans sent last bit first; one rx bit wrong; an rx word
  missing; one extra; bits above n set in an rx word; TDO read one edge
  late; TDO read after the falling edge; one rising edge 3 late; one
  falling edge 3 early; 51-cycle slots; TMS and TDI changed 1 cycle before
  the rise; a TDI bit changed while TCK is high; a one-cycle TMS glitch
  while TCK is high; no idle slots; a pulse in an idle slot; resets of four
  and of six 1s; DR scans through Pause-DR; the last bit without TMS 1 and
  one extra shift; DR scans taken to Shift-IR; a command dropped; one
  repeated; TCK left high at the end; TCK driven low at 101; a one-cycle
  TCK glitch in an idle slot. Timing faults are caught by the waveform
  check alone, as intended; coding faults by the waveform and decoder
  checks; reading faults (rx, TDO timing) by the rx check, since the
  decoder reads TDO from the TAP and is right whatever the chip reads.
- RATE: for the ideal the line equals the span from the generator's own
  output on every seed (seed 1: `RATE bytes=12 cycles=7524`).
- Hand-in rules: 14 `run_args.txt` files; the 3 good ones are accepted;
  the 11 bad ones (P2 left as input, P1 open-drain, P3 push-pull, P3
  open-drain, `-tx`, `-stimulus`, `-cycles`, `-inputs`, an ambiguous `-c`,
  two lines, a flag with no value) are setup failures.
- The real simulator: the kit's `pe_sim` with two programs that are not
  JTAG firmware (one loops and writes no pin; one drives TCK low once and
  loops), made in a temporary folder and removed. The simulator accepted
  the command line, the word files and the stimulus files, and all 15
  cases of each failed cleanly, with no RATE line.

## Is a solution feasible on the full instruction set?

Not shown: no firmware was written. My view from `isa.md` is yes, and it
is a fair test, though the program is longer than a host-driven bit
replay would be. Every edge sits on a 25-cycle grid, so with `clkdiv` 5 a
write lands one cycle after a tick and inside +-2 of every place, with 10
ticks to a slot: enough to put TMS and TDI out after a fall, raise TCK,
read TDO and lower TCK. Side-set (two bits: TCK and TMS, or TCK alone) can
make the edges cost no instruction; `out pins, 1` with `out_base` 2 puts
TDI out least significant bit first (the default shift direction is the
sheet's bit order) and `in pins, 1` with `in_base` 3 collects TDO the same
way, with `push` right-justifying, so a scan shorter than 16 bits comes out
with zeros above it. The care is in keeping every path the same number of
ticks: the four TMS headers, the shift loop with TMS 1 on its last bit, the
switch to a second data word after 16 bits, the push after 16 and at the
end, and the idle slot, which must cover pulling the command word,
dispatching on bits 15..12 and turning n into a loop count. Two registers
are enough for a bit counter and a scratch value, and the OSR's own count
(`!osre`, threshold 16) can mark the word boundary. It may need more than
one 64-word page.
