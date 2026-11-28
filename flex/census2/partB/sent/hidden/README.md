# Hidden test: SAE J2716 SENT transmitter

This folder is the examiner's side of round 2, Part B, for PREREG2's line
33, "SAE J2716 SENT: transmitter, 3 us tick" (census folder name `sent`).
The programmer gets only the kit (`../../kits/sent/`: `isa.md`, `pe_sim`,
`TASK.md`) and never sees this folder until the firmware is handed in. No
firmware for this protocol was written for this test, not even as a check;
the only programs written are the two non-SENT ones of the self-test's last
step (one loops, one drives P0 low and loops), which exist only inside the
self-test's temporary folder.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal SENT transmitter as a waveform generator, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the CRC, the sheet's example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `README.md` | this file |

## Role, clock, pins

The role is the one the line names, a transmitter: the chip is the sensor
side of a SENT link and drives the line; nothing is received. No part of
the line is left out.

- Core clock 10 MHz, one cycle 100 ns. The README's protocol table gives
  no clock for SENT; the README says most chip-level tests run at 10 MHz
  and names the exceptions, and SENT is not one of them.
- P0, push-pull, idles high. The judge requires `-mode 0=pp` in
  `run_args.txt` and refuses any other mode for P0.
- Tick 3 us, exactly 30 cycles (the line in PREREG2 and the README's row).

## Where the decoder comes from

The repository's chip-level test for SENT (`test_sent_sensor` in
`test/test.py`) judges with `sae_j2716_sent:sent=...` with `extra=True`, so
the judge uses the decoder by enp6s0 (`sae_j2716_sent`, fetched by
`test/extra_decoders.sh` at commit `620dd1fa`) from DECODERS_EXTRA, with
`SIGROKDECODE_DIR` set inside the judge. `SENT_DECODERS` in the
environment overrides the folder. Default options: 6 data nibbles, tick
3.0 us, no SPC, the "J2716 Recommended" CRC, hexadecimal output. The
decoder is unchanged. Only that one decoder judges this protocol.

## Protocol facts, from SAE J2716 (not from the repository)

Pulses measured falling edge to falling edge, each low for 5 ticks then
high; a frame of a 56-tick calibration pulse, a status nibble, six data
nibbles and a CRC nibble, each 12 + value ticks (12 to 27); an optional
pause pulse of 12 to 768 ticks; the recommended CRC-4 (2010 revision),
polynomial x^4 + x^3 + x^2 + 1, seed 0101, over the data nibbles and then
one zero nibble, status excluded. The check values in the sheet (0 data
gives 5; 5, 3, 14, 5, 3, 14 gives 15) are also in the decoder's own CRC
tests, and the self-test checks the judge's CRC against the decoder's on
its test vectors and 100,000 random frames. The pause pulse, the first-frame
window, the host words and every payload are this examiner's own.

## The host interface

Two words a frame: word A = status in bits 15..12, D1, D2, D3 in 11..0;
word B = zero in 15..12, D4, D5, D6 in 11..0. The sheet's example: the
frames (6; 1, 2, 3, A, B, C) and (9; 4, 0, D, 2, 7, F) are the words
0x6123, 0x0ABC, 0x940D, 0x027F. Payload only: no CRC, no tick counts, no
calibration or pause, no line levels. The sheet says "The host sends only
the words defined above. All line coding, framing and timing must be done
by the firmware."

## Narrowing, and limits stricter than the specification (all stated in the sheet with the reason)

- Six data nibbles only: the decoder is set for six.
- Only the recommended CRC; no SPC; no serial message channel (the status
  nibble is four bits from the host, sent as given).
- A pause pulse is required, 110 to 768 ticks, the firmware's choice: the
  decoder closes a frame only at a pulse longer than 100 ticks.
- Low time fixed at 5 ticks (the specification asks at least 4, names 5).
- Tick exactly 30 cycles and every edge within +-2 cycles of its ideal
  place (the specification allows a tick 20 percent off): the chip's clock
  is exact and the test measures firmware timing.

## What the judge does

Eight fixed cases (all zeros; all fifteens; the sheet's example; the
sheet's two-frame words; status 0 to 7 and 8 to 15 in eight-frame runs;
sixteen frames chosen so that every CRC value appears, in two runs of
eight) and eight seeded random runs of 1 to 3 or 1 to 8 frames. Each run
is `-cycles` 30000 + 32000 per frame, as the sheet says. For each case:

- It builds the TX words itself, runs `RUN_DIR/pe_sim` on
  `RUN_DIR/sent.s` with the flags of `run_args.txt` (one line, `-config`
  and `-mode` only, P0 push-pull; anything else is a setup failure).
- **Waveform check**, from P0's printed changes, at 10 MHz: P0 high at
  cycle 0 and unchanged until the first frame, which falls by cycle 20000;
  exactly 10 pulses per frame sent; for each frame, every fall and rise
  within +-2 cycles of its ideal place counted from the frame's first fall
  (ticks 56, 12 + S, 12 + D1..D6, 12 + CRC, CRC computed by the judge, rises
  150 cycles after the ideal fall); from each frame's first fall to the
  next frame's, a whole number of ticks within +-2 cycles giving a pause of
  110 to 768 ticks; after the last pause pulse rises, no further change and
  the line high at the end. This check alone already fixes every nibble
  value and the CRC.
- **Decoder check.** The decoder must print, for each frame in order, a
  calibration line with a measured tick within 0.05 of 3.0 samples, then
  `Status: 0XS`, six `Data: 0XD`, `CRC: 0XC` and `SENT frame of length 9`;
  nothing else, no malformed or invalid frame, no extra frame.
- `RATE bytes=<payload bytes> cycles=<P0's first change to its last>` for
  the last passing case. A frame carries 7 nibbles of payload (status and
  six data), so bytes = 7 x frames / 2, rounded down. The span runs from
  the first frame's first fall to the last pause pulse's rise.

### Every adjustment made to what the decoder is handed

Both are the ones the repository's own test makes, for the reasons its
docstring gives and which I checked in the decoder's source:

- **Resampled to 1 MHz.** The decoder sets its end-of-frame threshold as
  `1e6 x 100 x tick_time / samplerate` samples, which is 100 ticks only at
  1 MHz (at 10 MHz it would be 10 ticks and every pulse would end a frame).
  The judge hands it P0's level at every tenth cycle. Every edge of a
  correct waveform is a whole number of ticks (3 us) from its frame's
  start, so the pulses keep their lengths to within one sample; the
  waveform check, at the full 10 MHz, holds the real timing.
- **One falling edge appended after the end of the run** (only if the line
  is high there). The decoder closes a frame at the falling edge that ends
  a pause pulse longer than 100 ticks. The sheet has the line stay high
  after the last frame's pause pulse, as a sensor does when it stops, so
  without that edge the last frame would never be printed.

## What the judge does not check

- The last frame's pause length: it lasts until the end of the run by the
  sheet's rule; the judge checks only its 5-tick low time and that the run
  went on at least 110 ticks after it began.
- What the firmware does with words outside the interface: never sent.
- A slow host: the simulator refills the FIFO at once.
- `run_args.txt` may hold configuration constants (`clkdiv`, `crc_poly`,
  `crc_init`, `out_msb_first` and so on). That is the chip's hardware, not
  the instruction set; read the configuration line with `notes.md` when
  hand-ins are compared. In particular `crc_poly` and `crc_init` are
  constants of the protocol, not payload.
- The judge runs `RUN_DIR/pe_sim`, whatever it is; whoever runs it puts the
  simulator into the run folder.

## Validation

    SELFTEST_JOBS=3 python3 -B selftest.py 1 2 3

(`SELFTEST_JOBS` is how many judges run at once; the machine is shared,
so three seeds were run rather than five.)

Result in `selftest_output.txt` (last line `SELFTEST PASS`, nothing
wrong): see that file for every verdict. In summary:

- Interface: `tx_words` gives exactly the words printed in the sheet, and
  the generator, written apart, reads them back to the same frames.
- CRC: judge (bit register), decoder (its own table, from the decoder
  folder) and generator (a table built from polynomial division) agree on
  the decoder's test vectors, the sheet's three check values and 100,000
  random frames; the legacy CRC differs from it on all 7 vectors.
- Example: the falls in the sheet's table equal the judge's ideal places
  and the generator's.
- Waveforms: 34 waveforms on 3 seeds, 102 verdicts. The 7 that must pass do: the ideal;
  every edge 2 cycles off (the limit; each frame's first fall is left in
  place, since every place is counted from it, so its neighbours are 2
  off relative to it); pauses of 110, of 768, and varying
  from frame to frame; first frame at cycle 1 and at cycle 20000. The 27
  broken ones all fail: a data nibble off by one, the CRC nibble off by one,
  the legacy CRC, the CRC over the status too, the data words swapped, the
  status always 0, one fall 3 cycles late, one rise 3 early, low times of 4
  and 6 ticks, ticks of 31 and 29 cycles, a 55-tick calibration pulse,
  nibbles of 11 + value, pauses of 100, 109, 769 and 150.5 ticks, no pause,
  first frame at 20001, a dip before the first frame, a one-cycle glitch, the
  line falling and staying low after the last frame, an extra pulse after
  it, a frame repeated, a frame missing, the line inverted. The decoder check also objects to 18 of the 27: every fault of value
(nibble, CRC, legacy CRC, status, word order, missing, extra or repeated
frame, no pause, pause of 100, the extra pulse, the inversion), the dip
before the first frame and the glitch, and ticks of 29 or 31 cycles (by
its tick figure) and the 55-tick calibration. The other 9 (an edge 3
cycles off either way, low times of 4 and 6 ticks, pauses of 109, 769 or
half a tick, the late start, the line left low at the end) are timing the
decoder rounds away or does not see, and only the waveform check catches
them, as intended.
- RATE: for the ideal waveform it equals the figure from the generator's
  own edges on every seed.
- Hand-in rules: 13 `run_args.txt` files; the 2 good ones are accepted,
  the 11 bad ones (P0 open-drain, P0 with no mode, P0 given two modes,
  `-tx`, `-t`, `-cycles`, `-inputs`, `-stimulus`, an ambiguous `-c`, two
  lines, a flag with no value) are setup failures.
- The real simulator: the kit's `pe_sim` with two programs that are not
  SENT firmware. It accepted the command line and the word files, and all
  16 cases of each failed cleanly, with no RATE line.

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes. Every
edge is on a 3 us grid, so `clkdiv` 15 or 30 makes a tick one or two thread
ticks and puts each edge exactly; the shortest pulse, 12 ticks, leaves
roughly a dozen or more instructions to compute the next length. A pulse
of 12 + n ticks is a fixed low part and a loop on X. The CRC fits the CRC
register: SAE J2716's augmented CRC with seed 0101 is the same as a plain
shift-register CRC of x^4 + x^3 + x^2 + 1 started from 0011, fed the 24
data bits most significant first, and the register is configured for that
with a reversed polynomial and start value, read with `mov` and its 4 bits
reversed through the ISR as `isa.md` shows. The care needed: the register
takes one bit from every `out`, so the data have to be shifted one bit at
a time (and the status nibble kept out of it, or the register restarted
after it), and the nibble's value has to be put back together for its
tick count, which with only X and Y is where the design work lies; plus
the word fetch between the two words of a frame. The repository runs this
protocol on one thread (its table gives 59 instructions), so the question
is the document, not the chip.
