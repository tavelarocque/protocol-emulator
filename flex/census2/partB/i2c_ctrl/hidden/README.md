# Hidden test: I2C controller (sigrok decoder `i2c`, packaged with sigrok-cli 0.7.2)

This folder is the examiner's side of round 2, Part B, line 4 of PREREG2's
list: "I2C: controller, with stretching, timeouts and repeated START"
(census folder name `i2c_ctrl`). The programmer gets only the kit
(`../../kits/i2c_ctrl/`: `isa.md`, `pe_sim`, `TASK.md`) and never sees this
folder until the firmware is handed in. No firmware for the chip was
written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal I2C controller as a waveform and rx-word generator, standing in for `pe_sim`, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the sheet's example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `README.md` | this file |

## Role: both (the chip is the controller)

The line names one part, the controller, and all three of its features
(stretching, timeouts, repeated START), so nothing is left out. The chip
drives SCL and, in its own clocks, SDA; a scripted target (given as
`-stimulus`) drives SDA in its clocks (acknowledges of bytes the chip sends,
data bits of reads) and holds SCL low to stretch. The target cannot react,
so the task sheet fixes where every edge belongs.

## Where the facts come from

- The decoder: the repository's chip-level tests judge the divider-timed I2C
  controller (the README row "I2C | controller, with stretching, timeouts
  and repeated START | 30 | cocotbext-i2c's EEPROM") with sigrok's `i2c`
  decoder on the bus, `trace.decode("i2c")` in `test/test.py` (the EEPROM
  session test that checks for one `Start repeat`), which runs the packaged
  decoders (no `extra=True`); part decoders are stacked on it in other
  tests. So the judge uses sigrok-cli 0.7.2's own
  `/usr/share/libsigrokdecode/decoders/i2c` with no `SIGROKDECODE_DIR`
  (the environment variable `I2C_CTRL_DECODERS`, if set, names another
  folder), channels `scl` and `sda`, default options (address format
  `shifted`). The decoder ran unchanged.
- Pins: P0 SDA, P1 SCL, both open-drain, as the repository's test sets them
  (its pin-mode line), so the hand-in can be compared with the repository's.
- Clock: the README says the chip-level tests clock the chip at 10 MHz; the
  table row gives no line rate, so the examiner chose Standard-mode.
- Protocol facts: NXP UM10204 (I2C-bus specification, Standard-mode table:
  tLOW 4.7 us, tHIGH 4.0 us, tHD;STA 4.0, tSU;STA 4.7, tSU;STO 4.0, tBUF 4.7,
  tSU;DAT 250 ns, tVD;DAT 3.45 us, the 300 ns internal SDA hold a device must
  give after SCL falls; the controller NACKs the last byte of a read; after a
  target's NACK the controller sends STOP or repeated START; clock stretching
  and synchronisation, the high period counted from the line's rise). The
  timeout is SMBus's tTIMEOUT, 25 ms to 35 ms (I2C has none).
- Nothing else of the repository's test was used: not its stimulus, devices,
  host words, payloads or timing. The host interface is the examiner's own
  (below), at the transaction level; the repository's test, seen while
  looking for the decoder, drives its controller word by word with a report
  per word, which this sheet does not do.

## The schedule

10 MHz, 100 ns a cycle. A grid of 104 cycles a clock (96.15 kHz): SCL low 56,
high 48. First START's SDA fall at 1000; first SCL fall 48 later; STOP's SDA
rise 48 after the last SCL rise; repeated START's SDA fall 56 after it; next
START 104 after a STOP. Edge windows +-2 cycles, +-8 after the run's first
stretch (the chip sees the line two cycles late through its synchroniser and
on its own tick, so it cannot follow a stretched rise to the cycle). The
104-cycle grid, not 100, keeps every period at or above 10 us anywhere in
the +-2 windows. A stretch re-anchors every later place at the line's rise.
SDA may change in a low phase from 3 to 34 cycles after the actual SCL fall
(the 300 ns hold and the 3.45 us data-valid time). The target changes SDA
and starts a stretch 10 cycles after a fall's place, after the latest
allowed fall (+8). Ordinary stretches end 20 to 240,000 cycles after the
release's place; a timed-out one at least 352,000 after it.

Timeout: the chip pushes 0x0400 and pulls SDA low (once, if not low
already) between 250,000 and 350,000 cycles after its SCL release, holds
SDA low, and makes a STOP 48 cycles after the target lets SCL go. At most
one timeout a run.

Narrowing, each stated in the sheet with its reason: a fixed grid instead
of minimums only (the target is scripted); stretches only between bytes
after an ACK; 7-bit addresses 0x08 to 0x77; 1 to 15 bytes; STOP (not
repeated START) after a NACK; no arbitration (one controller).

## The host interface

- Header per transaction: bits 6..0 address, bit 7 read, bits 11..8 n (1 to
  15), bit 12 "repeated START follows" (0 on the last transaction), bits
  15..13 zero. A write's header is followed by n words, one byte each.
- RX per transaction: the read bytes (bits 7..0), then one status word:
  0x0100 done, 0x0200 address NACK, 0x0300 data NACK, 0x0400 timeout. A
  failed transaction's remaining words are thrown away by the firmware; a
  repeated START it asked for becomes a STOP.

The words carry the address and the direction as separate fields, not the
address byte, and nothing the bus computes: the firmware builds the address
byte, the acknowledge it sends for each read byte (ACK, NACK on the last),
every condition and all timing, and decides the outcome from the bus. The
sheet says "The host sends only the words defined above. All line coding,
framing and timing must be done by the firmware."

## What the judge does

Eight fixed cases (the sheet's example; a plain write; all-0 and all-1
bytes with repeated STARTs; address and data NACKs, including a NACK where
a repeated START was asked; stretches at every kind of boundary, from 20
cycles to 24 ms, before a byte, before a STOP and before a repeated START;
15 bytes each way; a timeout in a write followed by a read; a timeout in a
read with a repeated START pending) and eight seeded random ones (1 to 6
transactions of random kinds, addresses, lengths, flags, NACKs and
stretches; two of the eight with a timeout). For each case:

- **The plan is checked first.** An ideal controller built from the plan
  (accept.py's own `ideal_outputs`) plus the scripted target must pass the
  waveform check and decode to exactly the wanted annotations, so the
  target script is a real I2C bus to this decoder. A failure here is a
  `judge:` fault, never the programmer's.
- It writes the TX words and the stimulus (bit 0 the target's SDA, bit 1
  its SCL), runs `RUN_DIR/pe_sim` on `RUN_DIR/i2c_ctrl.s` with
  `RUN_DIR/run_args.txt` (one line, `-config` and `-mode` only, P0 and P1
  open-drain required; anything else is a setup failure) and `-cycles` the
  last STOP's place plus 2000.
- **Waveform check**, from the chip's outputs and the target's levels
  (lines = wired-AND): the chip's SCL output has exactly one fall and one
  release per low phase, each within its window of its place; the SCL line
  falls only where the chip's output does and rises where both have let go;
  SCL low at least 47, high at least 40; every SDA output change is either
  in a low phase 3 to 34 cycles after the actual fall, or a START, repeated
  START or STOP edge on its place while SCL is high, or the one fall a
  timed-out phase allows; the chip's SDA output at each SCL rise is its bit,
  1 in each of the target's clocks, 0 before a STOP, 1 before a repeated
  START; tHD;STA, tSU;STA, tSU;STO and tBUF minimums on the lines; both
  outputs released at the end; and the timeout word's push cycle in its
  window.
- **Decoder check.** Both lines as a VCD at 10 MHz, one sample a cycle;
  `sigrok-cli -P i2c:scl=SCL:sda=SDA -A i2c`. Every annotation but single
  bits must be exactly, in order: `Start` or `Start repeat`; `Write` or
  `Read`; `Address write: XX` or `Address read: XX`; `ACK` or `NACK`; for
  each data byte clocked `Data write: XX` or `Data read: XX` and `ACK` or
  `NACK`; `Stop` unless a repeated START follows. A timed-out transaction
  ends with `Stop` after the last acknowledge (the decoder counts the rise
  after the stretch as the start of a byte and then sees the STOP).
- **RX check.** The rx words exactly as defined, in order, nothing extra.
- `RATE bytes=<bytes> cycles=<first to last pin change>` for the last
  passing case. Bytes are every address byte and every data byte clocked on
  the bus. The span includes stretches and the gaps between transactions.

The judge makes no adjustment to what it hands the decoder: the decoder
reads SDA in the sample in which SCL rises, and every SDA change, the
target's and the chip's, is in the middle of a low phase.

## What the judge does not check

- Whether the chip waits for SCL on clocks the target never stretches
  (inside bytes, after a NACK): nothing there can show it.
- fSCL as such after a stretch: before the first stretch the +-2 windows on
  a 104-cycle grid keep every period at or above 100 cycles; after one, the
  +-8 window could allow a period down to 88 cycles in principle, and the
  judge checks tLOW (47) and tHIGH (40), the spec's minimums, instead.
- What the firmware does with words that break the interface: never sent.
- When rx words are pushed, beyond their order, except the timeout word.
- The levels written on P2 to P7 (inputs).
- `run_args.txt` may hold configuration constants (`clkdiv`, `timeout`,
  bases and so on); read the line with `notes.md` when hand-ins are compared.
- The judge runs `RUN_DIR/pe_sim`, whatever it is.

## Validation

    python3 -B selftest.py 1 2 3

Result: see `selftest_output.txt` (last line `SELFTEST PASS`).

- Interface: the sheet's words (0x11EB, 0x026B, 0x0017, 0x00C4; pushed
  0x009E, 0x0100, 0x0100; 0x0120, 0x0055) and status words, and the stand-in
  reads the judge's words back with its own parser.
- Example: the sheet's table, every SCL fall, rise and bit of 47 low
  phases, the START at 1000, repeated START at 3032 and STOP at 6022, the
  stimulus file (14 lines) and N = 8022 equal the plan; the ideal bus
  decodes as wanted, with a `Start repeat`.
- Waveforms: 41 waveforms on 3 seeds, all verdicts as expected. The 11 that
  must pass: the ideal; edges alternately 2 late and 2 early; releases 2
  late; releases 2 early; every edge 8 late after a stretch; 8 early after a
  stretch; SDA changed 3 and 34 cycles after the fall; giving up at exactly
  25 ms and 35 ms; rx words pushed late. The 30 that must fail: one bit
  flipped; bytes LSB first; R/W inverted; last read byte ACKed; every read
  byte NACKed; a wrong rx byte; a missing and an extra rx word; a wrong done
  code; STOP and START instead of a repeated START; one fall 3 late; one 3
  early; a 105-cycle clock; ignoring stretches; giving up 1 cycle early and
  1 late; never giving up; giving up without the STOP; SDA changed 2 and 35
  after the fall; SCL low 46 and high 32 after a stretch (inside the +-8
  windows, caught by the minimums); START hold 39; a STOP 3 early; one-cycle
  glitches on SDA and SCL while SCL is high; a glitch before the first
  START; SDA left low at the end; writing on after a NACK; not throwing away
  a failed write's words (the stand-in then reads a data word as a header
  and stops, which the judge counts as a simulator failure). Timing faults
  are caught by the waveform check; coding faults by it and the decoder;
  reading and reporting faults by the rx check.
- RATE: for the ideal, the line equals the span of the generator's own
  output on every seed.
- Hand-in rules: 13 `run_args.txt` files; 3 good ones accepted, 10 bad ones
  (P0 or P1 push-pull, P1 left as input, `-tx`, `-stimulus`, `-cycles`,
  `-inputs`, a flag with no value, a malformed flag, two lines) refused.
- The real simulator: the kit's `pe_sim` with two programs that are not I2C
  firmware (one loops and writes no pin; one pulls SCL low once and loops):
  the command line, word files and stimulus files are accepted, and all 16
  cases of each fail cleanly, with no RATE line.

## Is a solution feasible on one thread?

Not shown: no firmware was written. My view from `isa.md` is yes, and it is
a fair test, but not a small program: the repository's own controller is 30
instructions with a word-by-word host interface, and this sheet's
transaction-level interface puts more in the firmware (parsing the header,
building the address byte from the address and direction, counting bytes,
choosing ACK or NACK, aborting on a NACK and throwing words away, the
status words, recovering from a timeout with a STOP). The reasons it fits:
a clock is 104 cycles, so there is time in every low phase for the
bookkeeping; with `clkdiv` 4 the grid is whole ticks (26 a clock, 14 low,
12 high) and a `wait` on SCL with the maximum `timeout` of 65,535 ticks
gives up after 262,140 cycles, inside the 25 to 35 ms window, through the
`timeout_vector`, while the +-8 window after a stretch absorbs the
synchroniser's 2 cycles and the tick. `out_msb_first` and `in_msb_first`
give the MSB-first bytes; open-drain pins give the wired-AND. The hard
parts are register pressure (two registers for a bit count and a byte
count, so the direction and the repeated-START flag must live in the
program counter or be parked in the ISR or OSR), reading one pin into a
branch without a pin condition on `jmp` (through `mov` from `pins` into a
shift register, or a timed `wait`, whose `timeout` is shared with the
stretch timeout), a single `timeout_vector` that must tell a write from a
read to know what to throw away, and probably more than one 64-word page.
