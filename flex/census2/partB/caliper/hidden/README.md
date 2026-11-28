# Hidden test: digital caliper data port, the caliper (sigrok decoder `caliper`)

This folder is the examiner's side for PREREG2 Part B line 31, "Digital
caliper data port: the caliper". The programmer gets only the kit
(`../../kits/caliper/`: `isa.md`, `pe_sim`, `TASK.md`) and never sees this
folder. No firmware for the chip was written for this test, not even as a
check; the repository's own caliper firmware, host driver and test stimulus
were not opened.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal caliper port as a waveform generator, standing in for `pe_sim`, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface and the sheet's example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1 and 2 |
| `README.md` | this file |

## The role

TRANSMIT. The line names one part, the caliper: the chip plays a cheap
digital caliper and sends its readings out of the data port. Nothing is
received, nothing is left out, and one thread does all of it.

Pins and clock: the README's protocol table gives the role but no pins or
clock for this protocol. The pins are the channels of the repository's
chip-level test as the decoder is wired there (CLK on P0, DATA on P1, both
push-pull, required by the judge). The clock is 50 MHz (20 ns a cycle), the
chip's top clock and the one the brief allows. The bit time (650 cycles,
13.0 us, 76.9 kHz) and the packet period (20 ms, the "fast mode" of these
calipers) are this examiner's, from public descriptions: shumatech.com's
"Chinese Scales" page (about 77 kHz measured, about 90 kHz nominal, LSB
first, readings every 300 ms or every 20 ms in fast mode) and robotroom.com's
caliper data port pages (13.02 us a bit measured; data changes in one
phase of the clock and is read on the other). The bit layout is the one
sigrok's decoder reads, from its source: 16 bits of magnitude LSB first,
sign in bit 20, inches in bit 23, counts of 0.01 mm or 0.0005 in.

Levels: the sheet uses the levels the decoder expects, which are those
after the inverting level shifter usually put between a 1.5 V caliper and a
3.3 V input: CLK idles high, each bit is a low pulse, DATA is read as CLK
rises. Both pins are high at reset, which is CLK's idle level, so there is
no reset pulse to explain.

## The host interface, as the task sheet states it

Per reading two words: the magnitude in counts (0 to 65535, all 16 bits),
then a flags word, bit 0 negative, bit 1 inches, bits 15..2 zero. Example
in the sheet: -25.40 mm and 1.2345 in are 0x09EC, 0x0001, 0x09A5, 0x0002.
The sheet says "The host sends only the words defined above. All line
coding, framing and timing must be done by the firmware." The bit order,
the places of the sign and unit bits, the zero bits, the clock and the
20 ms between packets are all the firmware's. Nothing is pushed back.

Narrowings, each stated in the sheet with its reason: the magnitude is 16
bits and bits 16 to 19, 21 and 22 are always 0, because the decoder reads
only 16 bits of magnitude (some calipers use bits 16 to 19 for more).

Limits stricter than the protocol needs, each stated in the sheet: every
CLK edge within +-2 cycles of its place counted from the packet's first
fall; DATA changing only from 25 cycles after a CLK fall to 100 cycles
before the rise, once per low half, never elsewhere; packets 990,000 to
1,010,000 cycles apart (20 ms +-1%, so the test knows how long to run, and
the shortest gap still exceeds the decoder's 10 ms resynchronising
silence); the first packet by cycle 1,000,000.

## What the judge does

Six fixed cases (the sheet's example; the sheet's two readings; zero; the
extremes: magnitude 65535 in millimetres and, negative, in inches,
negative zero, and 1; alternating bit patterns; one
reading six times, which the decoder's default "changes only: no" must
report six times) and eight seeded random cases of 1 to 6 readings, any
magnitude, sign and unit. `-cycles` is 1,100,000 + 1,010,000 (n - 1), as
the sheet says. For each case:

- It builds the TX words itself from the interface, runs `RUN_DIR/pe_sim`
  on `RUN_DIR/caliper.s` with `RUN_DIR/run_args.txt` (one line, `-config`
  and `-mode` only, P0 and P1 push-pull; anything else is a setup failure).
- **Waveform check**, from the printed changes of P0 and P1: both high at
  cycle 0; CLK edges alternate fall and rise, exactly 24 pulses per
  reading, CLK high at the end; no DATA change before the first packet;
  in every packet each fall at 650k and each rise at 650k + 325 (+-2)
  from the packet's first fall; the first packet by cycle 1,000,000;
  first-fall to first-fall 990,000 to 1,010,000; every DATA change inside
  a low half, at least 25 cycles after its fall and at least 100 before its
  rise, at most one per low half (so never while CLK is high, between
  packets or after the last); DATA at every CLK rise equal to the packet's
  bit, all 24 bits, so the reserved zeros and the sign and unit places are
  checked directly.
- **Decoder check.** The printed changes of P0 and P1, exactly as printed,
  become a VCD at 50 MHz, one sample per cycle (`$timescale 20 ns`).
  `sigrok-cli -i FILE -I vcd -P caliper:clk=clk:data=data`, with
  `SIGROKDECODE_DIR` set to the extra decoders (environment variable
  `CALIPER_DECODERS` overrides the default folder), must print exactly one
  annotation per reading, in order, each equal to what the decoder prints
  for that reading (`decoder_text`: the magnitude, negated if negative,
  divided by 100 or by 2000, then `mm` or `in`, as the decoder formats it),
  and nothing else: a timeout warning or any other line fails.
- `RATE bytes=<3 per reading: the 24-bit packet> cycles=<first change of P0 or P1 to the last>`
  for the last passing case. The first change is the first packet's first
  CLK fall, since both pins start at their idle level, so the span covers
  the packets and the 20 ms periods between them.

### Adjustments to what the decoder is handed

None. The capture is the chip's two lines, cycle for cycle. The decoder's
options are its defaults (`timeout_ms` 10, `unit` keep, `changes` no), as
in the repository's own test, which calls it with no options and with
`extra=True`.

## What the judge does not check

- The levels on other pins; only P0 and P1 are read, and their modes.
- Whether the chip pushes anything to the host: the sheet says nothing is
  pushed, and the judge ignores `rx` lines.
- What the firmware does with words that break the interface: the judge
  never sends them.
- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must put
  the simulator into the run folder.
- `run_args.txt` may hold configuration constants (`clkdiv`,
  `sideset_base` and so on). That is the chip's hardware, not the
  instruction set; read it with `notes.md` when hand-ins are compared.
- A slow host is never provoked: the simulator refills the FIFO at once.

## Validation

    python3 -B selftest.py 1 2

Result in `selftest_output.txt`. It checks the interface (the sheet's
example words, the example's 24 bits and decoder text, `-cycles`, all
against the sheet's own text), then runs the full judge, end to end, on 36
waveforms from `ideal_wave.py` on two seeds (72 verdicts, 14 cases each).

The 8 that must pass: the ideal; every CLK edge 2 cycles off (the limit);
DATA 25 cycles after the fall and 100 before the rise (both limits);
periods of exactly 990,000 and 1,010,000; first packet at cycle 1 and at
cycle 1,000,000.

The 28 that must fail: one magnitude bit flipped; the sign flipped; the
unit flipped; the magnitude MSB first; reserved bit 16 set (the decoder
does not see it; the waveform check does); the sign in bit 21; DATA
inverted; CLK inverted (idle low); a packet of 23 bits and one of 25; one
rise 3 late; one fall 3 early; bits of 651 cycles; bits of 600; a 300/350
duty cycle; DATA changing with the CLK fall, 24 cycles after it, and 99
before the rise; DATA changing while CLK is high; a 20-cycle DATA glitch
inside a low half; a DATA change between packets; DATA low before the
first packet; periods of 989,999 and 1,010,001; the first packet at
1,000,001; a reading missing; a reading repeated; a stray CLK pulse after
the last packet.

Then the RATE line against the generator's own edges, twelve
`run_args.txt` files (two accepted; P1 not push-pull, P1 open-drain,
`-tx`, `-t`, `-cycles`, `-inputs`, `-stimulus`, an ambiguous `-c`, two
lines and a flag without a value refused), and the kit's real `pe_sim`
with two programs that are not caliper firmware (one loops and writes
nothing; one drives P0 low once and loops), every case of which fails
cleanly with no RATE line.

The verdicts and which check objected are in `selftest_output.txt`.

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes, with
room. Every edge sits on a 25-cycle grid (325 = 13 x 25, 650 = 26 x 25,
and a DATA change 25 cycles after the fall is allowed), so `clkdiv` 25
makes the timing a matter of counting ticks, and side-set can move CLK in
the same instruction that shifts a DATA bit out. The bit order is the
OSR's default, least significant first: the magnitude word shifts out 16
bits as they are, and the flags word gives the sign as its next bit and
the unit as the one after, with constant zeros between, so no register is
needed to hold the flags. The 20 ms period is about 40,000 ticks at that
divider, a nested loop on X or Y with delays, inside a window of +-400
ticks. The care needed is in keeping every bit's two edges on their
places across the word fetches and the fixed-zero bits.
