# Hidden test: SAE J1850 VPW transmitter (census round 3, Part A)

This folder is the examiner's side of round 3, Part A, for the protocol
`j1850_vpw`, PREREG3 Part A line 2: "SAE J1850 VPW: transmitter,
10.4 kbit/s (`sae_j1850_vpw`)". The programmer gets only the kit
(`/Users/tavelarocque/census3-kits/j1850_vpw/`: `isa.md`, `pe_sim`,
`TASK.md`) and never sees this folder until the firmware is handed in. No
firmware for the chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal J1850 VPW transmitter as a generator of `pe_sim`'s output lines, with named faults. Not chip firmware, and it shares no code with `accept.py` (its CRC is a long division, its symbols a table) |
| `selftest.py` | checks the judge: the interface, the sheet's example, every waveform, end to end through a fake `pe_sim`, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## Role, clock, pins

Transmitter, as the README's protocol table gives it ("transmitter,
10.4 kbit/s"). The table names no pin and no clock; the sheet uses P0
(push-pull, required) and a 10 MHz core clock (one cycle 100 ns, so 64 us
is 640 cycles), which is also the clock and pin the repository's own test
runs at, so the blind program can be compared with the repository's.
Active (dominant) is P0 high, passive is P0 low; the chip is the only node
and drives both levels.

## The judge's decoder

The repository's chip-level test (`test_j1850_vpw` in `test/test.py`)
judges with sigrok's newer `sae_j1850_vpw` decoder, from libsigrokdecode at
commit 71f45144 as `test/extra_decoders.sh` fetches it, run with
`extra=True`, as `sae_j1850_vpw:data=<channel>`. `accept.py` runs that same
decoder with sigrok-cli 0.7.2, `SIGROKDECODE_DIR` set to
`REPO/test/extra_decoders` (found relative to this folder; the environment
variable `SIGROK_EXTRA_DECODERS` overrides it), as
`sae_j1850_vpw:data=P0`. Nothing in the decoder was changed. The decoder
does not check the CRC; the judge does, by requiring the byte the decoder
reads last in each frame to be the CRC computed here.

## The host interface

One 16-bit word per header or data byte, in order, frame after frame. Bits
7..0 the byte, bit 8 set on the last byte of a frame, all other bits 0.
A frame is 4 to 11 words (3 header bytes, 1 to 8 data bytes). The firmware
pushes no words. The sheet's example: the frames 48 6B 10 41 00 and
6C 10 F1 22 11 9A are the words 0x0048, 0x006B, 0x0010, 0x0041, 0x0100,
0x006C, 0x0010, 0x00F1, 0x0022, 0x0011, 0x019A. The sheet says "The host
sends only the words defined above. All line coding, framing and timing
must be done by the firmware." The CRC, the SOF, the symbol levels and
lengths, the EOD/EOF and the inter-frame time all come from the program.

## What the judge does

Six fixed cases (the sheet's example; the sheet's two frames; the shortest
frames, mostly zeros and mostly ones; an 11-byte frame; alternating bits;
six 4-byte frames) and eight seeded random ones (1 to 6 frames, 4 to 6 or
4 to 11 bytes each). The run is `-cycles` 20000 plus, per frame, 20000 and
its nominal length, as the sheet says. For each case:

- It builds the TX words itself, runs `RUN_DIR/pe_sim run RUN_DIR/j1850_vpw.s
  -tx FILE -cycles N` plus `run_args.txt`, with RUN_DIR as the working
  folder (so `-thread1 j1850_vpw_t1.s` resolves there).
- **run_args.txt**: one line; any of `-config`, `-mode`, `-sampler`,
  `-bypass`, `-config1`, `-thread1 j1850_vpw_t1.s` (flags as `pe_sim` reads
  them: exact names or unambiguous prefixes), each with a value. `-tx`,
  `-tx1`, `-cycles`, `-inputs`, `-stimulus` are refused as the test's, and
  anything else (`-lines`, `-help`, ambiguous prefixes, stray words) is
  refused. P0 must end up push-pull (`-mode 0=pp`): `pe_sim` prints the
  output register, which is the wire only for a push-pull pin.
- **Decoder check.** P0's printed changes, exactly as printed, become a VCD
  at 10 MHz (timescale 100 ns). The decoder is run twice, once for the rows
  `sof:byte:ifs:warn` and once for `prio:dest:src:mode:data:csum:warn`. The
  first must be exactly, for each frame in order, `1x SOF`, every byte of
  the frame and then its CRC as two hex digits, `EOF`; the second, for
  each frame, the three header bytes and the mode byte, the remaining data
  bytes as one space-separated annotation (none for a frame with only a
  mode byte), and the CRC as the checksum. Nothing extra, no warning (an
  "Unknown condition" is a warning), and nothing on sigrok-cli's error
  output (where a decoder exception shows), exit status 0.
- **Waveform check**, for what the decoder does not hold to (it accepts a
  short symbol of 24 to 96 us and a long one of 97 to 169 us, and an SOF of
  164 to 244 us): P0 driven low by cycle 100; edges grouped into bursts
  (more than 2500 cycles without an edge splits them), one burst per
  frame; in each burst every pulse, edge to edge, within the J1850
  transmitter limits for what it should be (SOF 1980 to 2020 cycles, short
  620 to 660, long 1260 to 1300, the level and length that each bit of the
  frame and its CRC need), and exactly 8n + 2 edges for n bytes with the
  CRC; the first SOF's rise between cycle 4000 and 20000; between frames
  3000 to 20000 cycles of passive bus from the last fall to the next rise;
  at least 3000 cycles of passive bus after the last frame before the run
  ends; P0 low at the end; no `rx` or `rx1` line.
- `RATE bytes=<host bytes> cycles=<P0's first change to its last>` for the
  last passing case. As in round 1, the first change counted is the fall
  from the reset level (cycle 1 or so), so the span includes the wait
  before the first frame (at least 4000 cycles) and every gap. The CRC
  bytes are not counted in `bytes`.

### What the judge hands the decoder, and its adjustments

- The capture is P0's changes exactly as `pe_sim` prints them, from cycle 0
  (the reset level, high) to the end of the run, one sample per cycle.
  There is no adjustment: no edge is moved, added or removed.
- The start-up high pulse (P0 is push-pull and the output register resets
  to ones) is at most 100 cycles (10 us) long by the waveform check. The
  decoder ignores it: it is far shorter than any SOF (164 us at 1x, 41 us
  at 4x), so the decoder keeps searching for an SOF. Every passing ideal
  waveform in the self-test includes it.
- The decoder needs 240 us of passive bus after a frame to report `EOF`;
  the run always gives at least 20000 cycles (2 ms) after the last frame.

## What the judge does not check

- Arbitration, in-frame responses, the break, 1-byte headers and the 4x
  speed: the sheet leaves them out and says why (the chip is alone on the
  line; the decoder reads only 3-byte headers; the task is 1x).
- Frames whose mode byte (the 4th byte) is 0x01: the decoder raises an
  exception at the end of such a frame (`handle_databytes` formats a
  (byte, start, end) tuple as a byte, or uses undefined `ss`/`es`), which
  was confirmed here. The sheet says so and the test never sends one.
- Frames whose first header byte has bit 4 = 1 or bit 3 = 0: the test's
  header bytes always have H = 0 (3-byte header) and K = 1 (no IFR). The
  chip does not interpret the header, so this only keeps the frames honest
  J1850; it does not ease the task.
- The 2 ms upper bound on the gaps and the 4000 to 20000 cycle window for
  the first SOF are the test's, not J1850's, so the run length is known;
  the sheet says so.
- P1 to P7: ignored.
- What the firmware does with words that break the interface: never sent.
- The judge runs `RUN_DIR/pe_sim`, whatever it is; whoever runs it must put
  the kit's simulator there.
- `run_args.txt` may hold configuration constants (`clkdiv`, `crc_poly`,
  `crc_init`, `crc_invert`, `crc_in`, `out_msb_first` and so on). That is
  the chip's hardware, not the instruction set; read the configuration line
  with `notes.md` when hand-ins are compared.
- A slow host is never provoked: the simulator refills the FIFO at once.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS` (`selftest_output.txt`).

- Interface: `tx_words` gives exactly the words printed in the sheet; both
  CRC implementations give 0x4B for `123456789` and agree on 3000 random
  messages; the sheet's CRC 0xBE for its example is the judge's.
- Example: all 19 rows of the sheet's symbol table equal the judge's symbol
  lengths and the generator's edges; 50 edges, the frame ends at 48080.
- Waveforms: 38 waveforms on 4 runs per seed, 5 seeds, 735 verdicts, all as
  expected. The 9 that must pass do: the ideal; every pulse at its upper
  limit (SOF 202, short 66, long 130 us); every pulse at its lower limit;
  every symbol jittered at random by up to +-2 us; gaps of exactly 3000
  and exactly 20000; the first SOF at cycle 4000 and at 20000; P0 driven
  low at cycle 100. The 29 broken ones all fail: one bit flipped (with the
  CRC of the right frame), bytes least significant bit first, the CRC not
  complemented, the CRC from 0 instead of 0xFF, no CRC, an extra byte,
  the line inverted, one short symbol 61 us, one 67 us, one long symbol
  125 us, one 131 us, the SOF 197 us and 203 us, a frame missing, a frame
  repeated, a stray active pulse after the last frame, a one-cycle glitch
  in a gap, the line left active, a word pushed to the host, the last
  symbol missing, gaps of 2999 and 20001, the first SOF at 3999 and
  20001, P0 low only at cycle 101, P0 left high until the first frame,
  every short symbol 61 us, every long symbol 131 us, the SOF 197 us
  throughout. The decoder check catches the coding faults (bit, order,
  CRC, inversion, missing or extra byte, frame or glitch); the timing
  faults pass the decoder and are caught by the waveform check only.
- End to end: `accept.py` on a run folder whose `pe_sim` is a wrapper
  printing `ideal_wave`'s output for the words it is given passes on all
  five seeds (all 14 cases each), and its RATE line equals the figure from
  the generator's own edges (seed 1: `RATE bytes=28 cycles=291839`). The
  same wrapper with a flipped bit, with every short symbol 67 us, and with
  a word pushed to the host fails all 14 cases.
- Hand-in rules: 5 good `run_args.txt` lines accepted (prefixes, thread 1,
  sampler, bypass), 16 bad ones refused (`-mode 0=od`, P0 not push-pull,
  each of the test's flags, `-lines`, `-help`, ambiguous `-c` and `-t`, a
  flag with no value, a wrong thread-1 file name, a stray word), and a
  two-line file refused; `-thread1` with no `j1850_vpw_t1.s` present is
  refused.
- The real simulator: the kit's `pe_sim` with two programs that are not
  J1850 firmware (one loops and never writes P0; one drives P0 low once
  and loops). It accepted the command line and the word files, and all 14
  cases of each failed cleanly, with no RATE line.

## What the examiner read in the repository

`flex/PREREG3.md`, `flex/PREREG2.md`, `flex/PREREG.md`, `flex/census3/EXAMINER3.md`;
the templates `flex/census/ook/TASK.md` and `flex/census/ook/hidden/`
(README, accept.py), `flex/census2/partB/can/TASK.md`, its hidden
README and the opening of its accept.py; the README's protocol table
(the J1850 row and its header); in `test/test.py`, `test_j1850_vpw` (lines
8266 to 8312) and the grep hits naming J1850; `test/sigrok.py`;
`test/extra_decoders.sh`; the decoder `test/extra_decoders/sae_j1850_vpw/`.
That test's docstring and body show its frame, its timing schedule and its
expected annotations. None of them was used: the sheet's frames, example,
limits and the judge's expected annotations were written from the J1850
public description (NXP/Freescale's S12 BDLC block guide, which quotes the
J1850 VPW symbol tables, CRC and frame length) and from the decoder's
source. The clock (10 MHz) and the pin (P0) match that test.

## Is a solution feasible on the full instruction set?

Not shown: no firmware was written. My view from `isa.md` is yes. Every
length is a whole number of microseconds, so `clkdiv` 10 gives 1 us ticks
and symbols of 64, 128 and 200 ticks from counted loops, with a +-2 tick
tolerance per pulse that does not add up across a frame. The level of
each bit alternates, so the program keeps the level in its flow of
control (two paths, active and passive) and picks short or long from the
bit. The CRC register does J1850's CRC-8 (`crc_poly` 0xB8, `crc_init`
0xFF, `crc_invert`), but it takes a bit from every OUT, the bit-8 flag and
the unused top bits included, so the programmer must keep the unpacking
out of the CRC (for example with `crc_in` and feeding the bits through
IN) and must send the read-back CRC in the right order (it comes bit 0
first, the first bit to send). Those two points, not the timing, are where
I expect a blind attempt to go wrong.
