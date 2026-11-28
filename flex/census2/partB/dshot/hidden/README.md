# Hidden test: DShot600 transmitter (census round 2, Part B)

This folder is the examiner's side of round 2, Part B, for PREREG2's line
29, "DShot: transmitter, DShot600". The programmer gets only the kit
(`../../kits/dshot/`: `isa.md`, `pe_sim`, `TASK.md`) and never sees this
folder until the firmware is handed in. No firmware for the chip was
written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal DShot600 transmitter as a waveform generator, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the sheet's examples, the decoder on every frame, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## Role, pins, clock

The line names one part, a transmitter at DShot600, and that is the whole
task: the chip is the flight controller driving an ESC's signal wire. One
thread does it; nothing is left out. Bidirectional DShot (the ESC answering
on the same wire) is not part of the line and not attempted.

The README's protocol table gives the role and the line rate (DShot600)
but no pins and no clock for DShot. The sheet uses P0, push-pull, and a
48 MHz core clock. The README says most chip-level tests run at 10 MHz,
but at 10 MHz a DShot600 bit (1.6667 us) is 16.67 cycles, so no whole
number of cycles makes the nominal rate; 48 MHz is at most 50 MHz, is a
clock the README names for another protocol, and makes every DShot600 time
a whole number of cycles: a bit 80 cycles, a 0 high for 30 (625 ns), a 1
high for 60 (1250 ns). So the sheet can ask for the nominal times exactly
and hold every edge to +-2 cycles.

## The host interface (mine, not the repository's)

One 16-bit word per frame: bits 10..0 the 11-bit value, bit 15 the
telemetry request bit, bits 14..11 zero. The sheet's two examples, value
1500 without telemetry and value 10 with it, are the words 0x05DC, 0x800A.
Payload only: the checksum, which DShot computes from the value and the
telemetry bit, is the firmware's, and so are every pulse width, the bit
periods and the pauses. The sheet says "The host sends only the words
defined above. All line coding, framing and timing must be done by the
firmware." The telemetry bit sits in bit 15 though it goes on the wire
after the value; that is a choice of this sheet, stated plainly in it.

## The decoder

The repository's chip-level test for DShot judges with "DShot for sigrok"
by hyp0dermik (`hyp0dermik-code/sigrok-decoder-dshot` at commit `7145f2a`,
fetched by `test/extra_decoders.sh` into the extra decoders folder), run
with `extra=True`, option `dshot_rate=600`, channel `din`. The judge uses
the same decoder from `DECODERS_EXTRA` (default
`/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4/scratchpad/flexB/decoders_extra`,
overridden by the environment variable `DSHOT_DECODERS`), with
`SIGROKDECODE_DIR` set to it, unchanged, under sigrok-cli 0.7.2:
`-P dshot:din=P0:dshot_rate=600:bidir=False -A dshot=bit:cmd:throttle:checksum:errors`.

What the decoder does, read from its source: a bit starts at a rise and is
a 1 if its high time is more than half its period (the time to the next
rise; for a frame's last bit the nominal period, int(48e6 x 1.67e-6) = 80
samples); a frame ends when no edge comes for 3 nominal periods (240
samples); only a run of exactly 16 bits gives a value and a checksum; it
recomputes the checksum and prints `Calc CRC: c TXed CRC:t`, and
`CRC INVALID` if they differ. It does not print the telemetry bit as such.
It learns nothing about widths beyond the 50% threshold.

## What the judge does

Seven fixed cases (value 0; 2047; the sheet's two examples; telemetry alone
and with 2047; 47 and 48, the last command and the first throttle; 0x555
and 0x2AA with both telemetry bits; eight frames of one value bit each) and
eight seeded random ones (1 to 8 frames, any value, either telemetry bit).
Fixed values were chosen here as boundaries and bit patterns. Two of them,
0 and 2047, the ends of the range, are also in the repository's test; no
other value, and none of its frame sequences, is. Each run is `-cycles` 4800 plus 6080 a frame,
as the sheet says. For each case:

- It builds the TX words itself, runs `RUN_DIR/pe_sim` on `RUN_DIR/dshot.s`
  with `RUN_DIR/run_args.txt` (one line, `-config` and `-mode` only, and it
  must contain `-mode 0=pp`; anything else is a setup failure).
- **Decoder check.** The decoder's annotations, in order, must be exactly,
  frame after frame: the 16 bits, the value as `%04d`, and
  `Calc CRC: c TXed CRC:c` with c the checksum the sheet defines. Nothing
  extra, nothing missing, no `CRC INVALID`. Comparing the bit annotations
  and the expected checksum catches a wrong telemetry bit even with a
  checksum made to match it.
- **Waveform check**, for what the decoder does not hold to (it takes any
  width on the right side of 50% and any period): P0 driven low by cycle
  100; the first frame's rise between cycle 480 and 4800; edges grouped
  into bursts (more than 160 cycles of silence splits them), one burst per
  frame, each starting with a rise; exactly 32 edges a frame, each within
  +-2 cycles of its ideal place counted from the frame's first rise (rise
  of bit k at 80k, fall at 80k + 30 or + 60); pauses from the end of a
  frame's last bit period (first rise + 1280) to the next rise of 240 to
  4800 cycles; P0 low at the end of the run; at least 240 quiet cycles after
  the last frame (always true for the run lengths the sheet fixes).
- `RATE bytes=<payload bytes> cycles=<P0's first change to its last>` for
  the last passing case. A frame's payload is 12 bits, so bytes is 1.5 a
  frame, rounded down over the case. As the brief says, the first change
  counts: it is the fall from the reset level, so the span includes the
  wait before the first frame (at least 480 cycles) and the pauses.

### Adjustments to what the decoder is handed

- **The capture is written as a sigrok session file (srzip) by the judge
  itself**, not converted from a VCD. The decoder reads the sample rate in
  `start()`, which sigrok-cli 0.7.2 gives it only from a session file (the
  repository's test converts its VCD to srzip for the same reason), and a
  VCD cannot state 48 MHz, since its time unit must be 1, 10 or 100 of a
  power of ten seconds and 20.83 ns is none. The judge's srzip has the
  same layout as the one sigrok-cli 0.7.2 writes (`version` 2, the same
  `metadata` keys, one `logic-1-1` file of one byte a sample), with
  `samplerate=48 MHz` and one sample per core clock cycle, sample c being
  the level pe_sim printed for cycle c. Nothing is shifted, filtered,
  trimmed or inverted. The reset-time high pulse is handed over as printed;
  the decoder ignores a fall that comes before any rise, which the
  self-test's ideal waveforms (all starting high) show.
- No other adjustment. In particular the decoder's own end-of-frame rule
  (3 nominal bit periods) is left to it; the sheet's minimum pause of 240
  cycles after the last bit period is always more than that rule needs
  (the last fall comes 20 or 50 cycles before the period's end).

## What the judge does not check

- Anything between edges: the simulator prints every change of the output
  register, and the levels are fully fixed by the changes.
- Pins P1 to P7: the sheet does not use them; the judge reads only P0.
- What the firmware does with words that break the interface (bits 14..11
  set): the judge never sends them.
- The RX FIFO: the sheet says the firmware pushes nothing; pushes are not
  checked.
- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must put
  the simulator into the run folder themselves.
- `run_args.txt` may hold configuration constants (`clkdiv`, the CRC
  register's polynomial and so on). That is the chip's hardware, not the
  instruction set; read the configuration line with `notes.md` when
  hand-ins are compared.
- A slow host is never provoked: the simulator refills the FIFO at once.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: see the last line of `selftest_output.txt` (`SELFTEST PASS`).

- Interface: `tx_words` gives exactly the words printed in the sheet; the
  generator reads them back to the sheet's frames in its own code.
- Examples: the sheet's checksums (8 and 4), bit strings and its table of
  32 edges for value 1500 equal the judge's, and the generator's, which are
  computed differently (nibble folding against a shift, a walking clock
  against an offset list). The judge's and the generator's checksums agree
  on all 4096 inputs.
- The decoder: the generator's ideal capture of every one of the 4096
  frames (every value, both telemetry bits, in 512 runs of 8 frames)
  decodes to exactly what `accept.decoder_wants` expects.
- Waveforms: 33 waveforms on 5 seeds. The 7 that must pass do: the ideal;
  every edge 2 cycles off (the limit); pauses of exactly 240 and 4800;
  first frame at cycle 480 and at 4800; P0 driven low at cycle 100. The 26
  broken ones all fail: a value bit flipped with the true checksum, a value
  bit flipped with a matching checksum, the telemetry bit flipped with a
  matching checksum, a checksum bit flipped, no checksum, least
  significant bit first, levels inverted (bidirectional DShot), 15 bits, 17
  bits, a fall 3 cycles late, a rise 3 cycles early, periods of 81 cycles,
  periods of 64 (750 kbit/s), a 1 high for 63, a 0 high for 27, pauses of
  239 and 4801, first frame at 479 and 4801, P0 low only at cycle 101, P0
  left high until just before the first frame, the line left high after the
  last frame, a stray pulse after the last frame, a one-cycle glitch in a
  pause, a frame missing, a frame repeated. The coding faults are caught by
  the decoder check (and the waveform check, whose ideal places depend on
  the bits); the pure timing faults (jitter, periods of 81, widths of 63 and
  27, pauses, start) only by the waveform check, as intended.
- RATE: for the ideal waveform the line equals the figure from the
  generator's own transitions on every seed.
- Hand-in rules: thirteen `run_args.txt` files; the two good ones are
  accepted, the eleven bad ones (`-tx`, `-t`, `-cycles`, `-inputs`,
  `-stimulus`, an ambiguous `-c`, two lines, a flag with no value, no
  `-mode`, P0 open-drain, only P1 push-pull) are setup failures.
- The real simulator: the kit's `pe_sim` with two programs that are not
  DShot firmware (one loops and never writes P0; one drives P0 low once and
  loops). The simulator accepted the command line and the word files, and
  all 15 cases of each failed cleanly, with no RATE line.

## What I read in the repository

`flex/PREREG2.md`, `flex/PREREG.md`, `flex/RESULTS2.md`, round 1's OOK
`TASK.md` and its `hidden/` files (`accept.py`, `README.md`,
`ideal_wave.py`, `selftest.py`), the opening and end of
`flex/census2/c2/TASK.md` and the decoder-folder lines of its
`hidden/accept.py`; the README's DShot row, the lines naming the outside
decoders, and the line saying which clocks the chip-level tests use;
`test/test.py`'s DShot test (`dshot_checksum` and `test_dshot`) for the
decoder, its option and channel; `test/sigrok.py`'s `vcd` and `decode` for
how decoding is run (the srzip conversion); the top of
`test/extra_decoders.sh`; and the decoder's own source in the extra
decoders folder; the opening of `flex/RESULTS.md` and the adjustment
section of round 1's `lpc/hidden/README.md`. The dcf77 template was not
opened (this is a transmitter). Nothing under `examples/`, `host/`, `bin/`, `hw/`, `src/`,
`model/` or `fpga/`, and no firmware, was opened or listed. The DShot test
shows the repository's own frames, clock and per-bit cycle counts; none of
them was used: the sheet's clock, cycle counts, word layout, examples and
test values are this examiner's own.

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes, with room.
A bit period is 80 cycles, so timing is loose for this chip, and every edge
falls on a whole cycle. The checksum, the only computation, is the XOR of
three nibbles, which is the remainder of the 12 bits modulo x^4 + 1; the
CRC register, which `isa.md` says takes any polynomial, uses its low bits
for a narrow CRC, and takes one bit from every OUT, can make it as the bits
are shifted out, and the document has a worked example of reading a
most-significant-bit-first CRC out for sending. The care needed is in the
word layout (the telemetry bit arrives in bit 15 but is sent twelfth, and
any OUT used to take the word apart also feeds the CRC register), in
keeping the two pulse widths and the checksum bits on exactly the same
80-cycle grid as the data bits, and in the reset-time high pulse.
