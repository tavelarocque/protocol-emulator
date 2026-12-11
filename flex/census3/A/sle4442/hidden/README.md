# Hidden test: SLE 4442 memory card reader

This folder is the examiner's side of round 3, Part A, for the protocol
`sle4442`, PREREG3 Part A line 4: "SLE 4442 memory card: reader
(`sle44xx`)". The programmer gets only the kit
(`/Users/tavelarocque/census3-kits/sle4442/`: `isa.md`, `pe_sim`,
`TASK.md`) and never sees this folder until the firmware is handed in. No
firmware for the chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal SLE 4442 reader as a generator of `pe_sim`'s output (`pins` and `rx` lines), with named variants that keep the rules and named faults. Not chip firmware, and it shares no code with `accept.py` |
| `selftest.py` | checks the judge: the interface, the sheet's example, the decoder, every waveform, the whole judge through `main()`, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## The judge's decoder

The repository's own chip-level test (`test_sle4442_card` in
`test/test.py`) judges with sigrok's `sle44xx` decoder from sigrok's
source, which the packaged sigrok-cli 0.7.2 does not ship: it is run with
`extra=True`, that is from `test/extra_decoders` (built by
`test/extra_decoders.sh` from libsigrokdecode at commit
`71f451443029322d57376214c330b518efd84f88`), as
`sle44xx:rst=rst:clk=clk:io=io`. `accept.py` runs exactly that with
sigrok-cli 0.7.2, on a VCD at 10 MHz (one sample per cycle) with channels
named `rst`, `clk` and `io`, and `-A sle44xx`. It sets `SIGROKDECODE_DIR`
itself to `REPO/test/extra_decoders`, found from its own place in the
repository; `SLE44XX_DECODERS` in the environment overrides it. The
decoder is unchanged.

Nothing is adjusted in what the decoder is handed: RST and CLK are the
chip's outputs, I/O is the chip's open-drain output AND the scripted
card's level, cycle by cycle, as they are.

What this decoder does, measured or read in its source, which shaped the
sheet and the judge:

- It reads I/O at each rising edge of CLK while RST is low, and emits a
  bit annotation (`0` or `1`) per pulse; these are left out of the
  comparison, as the repository's test leaves them out, and every bit is
  checked through the byte annotations and, for the chip's bits, cycle by
  cycle.
- A rise and fall of RST with a CLK pulse inside is a `Reset`, and the
  next 32 bits are the ATR (`Answer To Reset: xx` per byte, then all four
  together). A fall of RST without a CLK pulse is an `Interrupt`. The
  chip's outputs reset to 1, so every run starts with RST high, and
  driving it low gives one `Interrupt` before anything else. The judge
  expects it.
- An I/O fall while CLK is high is a start, a rise a stop; it ignores
  them while it counts outgoing data. After a start, 24 bits are the
  command (three `Command: xx` and a description: `read main memory, addr
  xx`, `read protection memory, addr xx`, `read security memory`). After
  the stop it reads 256 - N bytes for 0x30 and 4 for 0x31 and 0x34
  (`Outgoing data: xx` each, then `Outgoing: ...`), which is what the
  card sends.
- It checks no timing at all: the judge checks the sheet's timing
  directly.

## Role chosen: both (the chip is the reader)

The README's protocol table gives the role as "reader" and no pins, clock
or line rate. A reader of an SLE 4442 drives RST and CLK, drives I/O while
it sends a command, and reads the card's bytes on I/O: the chip drives the
bus and reads a scripted device's replies, so the sheet fixes when every
edge happens and the card's script lines up, as round 2's C2 test did.

Protocol facts are from the Siemens SLE 4432/SLE 4442 data sheet, edition
07.95 (sections 2.2 to 2.6 and the AC characteristics, 3.2.4): the pins
(C2 RST, C3 CLK, C7 I/O, open drain); all I/O changes by the card follow
a falling edge of CLK; ATR: address counter reset by a clock pulse during
RST high, bit 0 out when RST falls, 31 more pulses, the 33rd pulse
releases I/O, the ATR being the first 4 bytes LSB first; a command is a
start condition (I/O falling while CLK high), 3 bytes LSB first (control,
address, data), an additional pulse with the stop condition (I/O rising
while CLK high); Read Main Memory 30h reads from N to the end, m = (256 -
N) x 8 + 1 clocks; Read Protection Memory 34h, 32 clocks plus one; Read
Security Memory 31h, 32 clocks plus one, the reference bytes read as L
without a PSC verification; the AC table: fCLK 7 to 50 kHz, t15 and t16
(CLK high, low) at least 9 us, t10 and t11 4 us, t12 (RST high) at least
20 us (typical 50), t13 and t17 at most 2.5 us, t14 4 us, t1 (I/O high
before a start) 10 us, t2 and t3 4 us, t4 and t5 1 us, t6 4 us, tPOR at
most 100 us.

### What is left out, and why (also in the sheet)

- The four write commands (Update Main Memory 38h, Write Protection
  Memory 3Ch, Update Security Memory 39h, Compare Verification Data 33h),
  their processing mode (the reader clocks until the card releases I/O),
  and the break (RST raised during CLK low to abort). The PREREG3 line
  and the README give the role as a reader; reading the card, which is
  what the repository's own test exercises, needs none of them. This is a
  narrowing of the command set, not a weaker protocol: every read is the
  full data-sheet sequence.
- A fixed 40 kHz clock, every edge on a fixed place within +-5 cycles
  (0.5 us): the card is scripted and cannot follow the chip's clock.
- The stop condition's rise at least 4 us before CLK falls: the data sheet
  gives a figure only after the rise of CLK (t6); the sheet uses the same
  4 us before the fall, as for the start condition (t3).

## Clock, pins, schedule

- Core clock 10 MHz, one cycle 100 ns. CLK 40 kHz: slots of 250 cycles,
  a pulse rising at its slot's start and falling 125 cycles later
  (12.5 us high, 12.5 us low). Slot 0 starts at cycle 2000 (200 us, more
  than tPOR).
- P0 = RST, push-pull. P1 = CLK, push-pull. P2 = I/O, open-drain with a
  pull-up. All three modes are required and checked in `run_args.txt`.
  P3 to P7 are free and ignored; the stimulus holds them at 1.
- A reset in slots s and s + 1: RST rises at t, CLK rises at t + 60 and
  falls at t + 185, RST falls at t + 250 (t10 = 6 us, CLK high 12.5 us,
  t11 = 6.5 us, t12 = 25 us; with +-5 cycles on each edge at least 5 us,
  11.5 us, 5.5 us and 24 us), 32 ATR pulses in s + 2 to s + 33 (t14 =
  25 us), slot s + 34 idle.
- A read command whose card sends n bytes, from slot s: start pulse,
  24 bit pulses, stop pulse, 8n + 1 pulses, one idle slot: 28 + 8n slots.
- The card drives each of its bits from d cycles after the place of the
  falling edge that starts it to d cycles after the place of the one that
  ends it; d is drawn per case from 10 to 20 cycles (1.0 to 2.0 us), so
  the card answers 0.5 to 2.5 us after the chip's actual edge, inside
  t13 and t17, and always after it.
- N = 2000 + 250 S + 1000, S being the slot in which another operation
  would start.
- The chip's I/O output: in the start pulse (rising at R, falling at F,
  measured on the actual edges) 1 from R - 10 to R + 39, one fall from
  R + 40 to F - 40, 0 from F - 40 to F + 10; in each bit pulse the bit
  from R - 10 to F + 10; in the stop pulse 0 from R - 10 to R + 39, one
  rise from R + 40 to F - 40, 1 after; between the pulses of a command,
  while CLK is low, free; 1 everywhere else. The line must also be high
  at least 100 cycles (t1) before the start's fall, which the schedule
  gives whenever the chip keeps to the rest.

## The host interface

- Reset and ATR: one word, 0x0100.
- A read command: 0x0200 + control byte (0x30, 0x31, 0x34), then
  (data byte << 8) | address byte. The "no effect" bytes are random in the
  test and must be sent as given.
- RX: one word per byte the card sends, byte in bits 7..0, in order,
  nothing else, all from one thread (thread 0's `rx` or thread 1's `rx1`,
  not mixed). TX words go to thread 0 only; the test gives no `-tx1`.

The sheet says "The host sends only the words defined above. All line
coding, framing and timing must be done by the firmware." The words carry
the command bytes the host wants on the card, which are payload; the
number of bytes to read (256 - N, or 4), the reset pulse, the ATR clocks,
start and stop, the bit order, the closing pulse and the idle slots are
the firmware's.

## What the judge does

Six fixed cases (the sheet's example; a read before any reset; every
read and repeated resets with the card's delay at 1.0 us; an all-zero ATR
with all-ones memory; the reverse; the whole main memory from address 0,
256 bytes, with the delay at 2.0 us) and eight seeded random ones (1 to 3
or 1 to 6 operations, a quarter resets, the rest the three reads, Read
Main Memory mostly from 0xE0 up; a random card each, half with the ATR
A2 13 10 91, the delay from 10 to 20 cycles). For each case:

1. **The stimulus is checked first**: an ideal reader (accept.py's own)
   plus the scripted card must pass the waveform check and decode to
   exactly the wanted annotations. A failure here is a `judge:` fault,
   never the programmer's.
2. It builds the TX words and the stimulus, runs `RUN_DIR/pe_sim run
   RUN_DIR/sle4442.s -tx ... -stimulus ... -cycles N` plus
   `run_args.txt` (one line; only `-config`, `-mode`, `-sampler`,
   `-bypass`, `-config1`, `-thread1 sle4442_t1.s`, the last given as an
   absolute path; prefixes as pe_sim takes them; P0 pp, P1 pp, P2 od
   required; anything else is a setup failure), in RUN_DIR.
3. **Waveform check**, from the chip's outputs: RST and CLK low by cycle
   100; then exactly the scheduled RST and CLK edges, each within +-5
   cycles of its place; the data sheet's minimums on the actual edges
   (CLK high and low at least 90 cycles, rises at least 200 apart, t10,
   t11, t12, t14), which the places already imply; the chip's I/O output
   cycle by cycle as above, with exactly one change in each start and
   stop window, and the line high 100 cycles before each start.
4. **Decoder check**: the VCD of RST, CLK and the wired I/O; the
   annotations other than `0` and `1` must equal, in order and nothing
   extra: `Interrupt`, then per reset `Reset`, four `Answer To Reset: xx`
   and `Answer To Reset: xx xx xx xx`, per command `Start`, three
   `Command: xx`, the description, `Stop`, n `Outgoing data: xx` and
   `Outgoing: ...`.
5. **RX check**: the words equal the card's bytes in order, nothing extra,
   bits 15..8 zero, all from one thread.

Then `RATE bytes=<bytes both ways: 3 per command, and every byte the card
sent> cycles=<first to last pin change>` for the last passing case. The
span starts at the chip driving RST and CLK low near cycle 0, so it
includes the 2000-cycle start and every idle slot.

## What the judge does not check

- Anything the chip does on P3 to P7.
- When the rx words are pushed, beyond their order: any time in the run.
- How or when the chip samples I/O: only that the bytes it pushes are the
  card's.
- The write commands, processing mode and break (left out, above), and a
  card that answers a wrong command (never sent).
- What the firmware does with words that break the interface: never sent.
- The judge runs `RUN_DIR/pe_sim`, whatever it is; whoever runs it must
  put the kit's simulator there.
- `run_args.txt` may hold configuration constants and the bit sampler's
  settings; read them with `notes.md` when hand-ins are compared.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS` (`selftest_output.txt`).

- Interface and example: the words (0x0100, 0x0230, 0x00FC in; A2 13 10
  91 5A 0F C3 81 out), S = 95, N = 26750, the slot table, and the
  31-line stimulus printed in TASK.md equal the judge's.
- Decoder: the ideal bus of the example decodes to exactly the wanted
  annotations (printed in the output); one card byte or one ATR byte
  changed in the stimulus makes the decoder check fail.
- Waveforms on 5 seeds, 70 cases: 12 variants that keep every rule pass,
  840 verdicts (every edge 5 late, 5 early, alternately; bits put out 11
  cycles after the fall and 11 before the rise; start and stop at R + 40
  and at F - 40; RST or CLK lowered first, the other at cycle 100; rx
  words from thread 1; rx words pushed only at the end). 30 named faults,
  1977 verdicts where they apply, all fail: one command bit flipped,
  command bytes MSB first, a wrong, missing or extra rx byte, bits 15..8
  set, rx from both threads, the card's bits read one bit late, a CLK
  edge 6 late or 6 early, an RST edge 6 late, 251-cycle slots, RST high
  24.4 us (its fall 6 early), start at R + 39 and F - 39, stop at R + 39
  and F - 39, a bit changed 10 cycles after the fall, the start set up
  while CLK is low, no stop, I/O pulled low after the stop, no closing
  pulse, Read Main Memory one byte short, no idle slot, a reset without
  its clock pulse, RST or CLK still high at cycle 100, one-cycle glitches
  on CLK and on I/O, CLK left high at the end. 123 fault-and-case pairs
  do not apply (the case has no command, or no Read Main Memory).
- The whole judge through `main()` with a stand-in `pe_sim` that prints
  the ideal reader's output (and a `run_args.txt` using every allowed
  flag): ACCEPT PASS on every seed, and the RATE line equals the span of
  the generator's own events (seed 1: `RATE bytes=11 cycles=25374`).
  Three faults through the same path give ACCEPT FAIL.
- Hand-in rules: 5 good `run_args.txt` lines accepted, 15 bad ones
  refused (no or wrong modes, `-tx`, `-tx1`, `-cycles`, `-stimulus`,
  `-inputs`, `-lines`, ambiguous `-c`, `-thread1` naming another file or
  a missing one, a flag without a value, two lines).
- The kit's real `pe_sim` with two programs that are not SLE 4442
  firmware (one loops; one drives P0 to P2 low once and loops), run with
  `-thread1`, `-config` and `-sampler`: the simulator accepted the
  command lines and files, all 14 cases failed cleanly as waveform
  failures, no RATE line.

## What was read in the repository

As the brief allows: `flex/PREREG3.md`, `flex/PREREG2.md`,
`flex/PREREG.md`; the templates `flex/census/ook/TASK.md`,
`flex/census/ook/hidden/README.md` (its opening),
`flex/census/dcf77/TASK.md`, `flex/census2/c2/TASK.md`,
`flex/census2/c2/hidden/accept.py`, `README.md` and `PORT.diff`,
`flex/census2/partB/can/hidden/README.md` (its first part); directory
listings of those template folders (which show file names, among them
`.s` files, none opened); the README's protocol table (rows near the
SLE 4442 row); `test/test.py` lines 8458 to 8500 (the
`test_sle4442_card` function) and a `grep` for its name;
`test/sigrok.py`; `test/extra_decoders.sh`; the decoder
`test/extra_decoders/sle44xx/__init__.py` and `pd.py`; a listing of
`test/extra_decoders/`.

Disclosure: reading the test function to find its decoder call also
showed its docstring and body: the test's clock (10 MHz) and CLK rate
(40 kHz), the uio bits it traces as RST, CLK and I/O (0, 1, 2), its
scenario (a reset, then Read Main Memory from F8h, 8 bytes), its memory
contents and its expected annotations. Only the decoder, its options and
channel names were taken. The pins, clock and line rate here are my own
choices from the data sheet and the decoder's channel order, but they are
the same as that test's (P0, P1, P2; 10 MHz; 40 kHz), and the example's ATR
A2 13 10 91 is the standard SLE 4442 ATR, which that test's card also
returns. The schedule, the card script, the host words, the cases and
their memory contents were written here from the data sheet.

## Is a solution feasible on the full instruction set?

Not shown: no firmware was written. My view from `isa.md` is yes, and it
is a fair test; the repository's own reader, doing the reset and Read Main
Memory, is 40 instructions (README table). Every slot is 250 cycles with
+-5 allowed on each edge, so a thread with `clkdiv` 5 (or delays and
counted loops at full speed) reaches every place, and there is a whole
CLK low phase (125 cycles) in which to change I/O, take the next bits from
the OSR, read the card's bit (`in pins` with `in_base` 2, LSB first by
default, so `push` yields the byte right-justified) and branch. Side-set
can drive CLK while `out pins` puts a command bit on I/O, and `set pins`
or `mov pins` covers RST. The work is in three places: keeping every path
through the program to the cycle (reset, ATR, start, bits, stop, data,
closing pulse and idle slots must all land within +-5 cycles of their
places across branches); working out the byte count from the control
byte and the address (256 - N needs a complement or a count up to the
page end, which the v2.4 `not` and `and`, or shifting through the OSR,
give); and releasing I/O (writing 1) everywhere the card or nobody drives
it, which a program that leaves the last command bit or the stop's 0 on
the pin will get wrong; the judge checks that cycle by cycle.
