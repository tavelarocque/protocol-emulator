# Hidden test: SBUS transmitter, the line inverted

This folder is the examiner's side of round 2, Part B, for PREREG2's line 28,
"SBUS: transmitter, the line inverted". The programmer gets only the kit
(`../../kits/sbus/`: `isa.md`, `pe_sim`, `TASK.md`) and never sees this
folder until the firmware is handed in. No firmware for the chip was
written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal SBUS transmitter as a waveform generator, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the sheet's example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## Role, pins, clock

The role is the line's whole role, a transmitter: the chip is the SBUS
output of a radio control receiver and drives the line to a flight
controller. Nothing of the line is left out. SBUS is a UART at 100000
bit/s, 8 data bits, even parity, 2 stop bits, inverted (idle low, start bit
high), in frames of 25 bytes: header 0x0F, 16 channels of 11 bits packed
least significant bit first into 22 bytes, a flags byte (channel 17,
channel 18, frame lost, failsafe), footer 0x00.

The README's protocol table gives only the role for SBUS. The pin is P0
(push-pull, the only output), the channel the repository's test names; the
clock is 10 MHz, which the README gives for most chip-level tests and does
not list SBUS among the exceptions, so one cycle is 100 ns and one bit 100
cycles. The line rate, 100000 bit/s, is SBUS's.

## The host interface

17 words a frame: 16 channel words (bits 10..0 the value, 0 to 2047, the
rest 0), then one flags word (bit 0 channel 17, bit 1 channel 18, bit 2
frame lost, bit 3 failsafe, the rest 0). The sheet's example is printed
with its words, and the self-test checks them. The sheet says "The host
sends only the words defined above. All line coding, framing and timing
must be done by the firmware." Header, footer, the packing of the 11-bit
channels into bytes, the flags byte's layout, start, parity and stop bits,
the inversion and the frame rate are the firmware's. This interface was
designed from SBUS's public description and the decoder; the repository's
host driver, firmware and test stimulus were not read.

Narrowings, each stated in the sheet with its reason: SBUS2 (telemetry
slots, other footers) is out, the footer is always 0x00; the bytes of a
frame are back to back (as receivers send them) and every edge within
+-2 cycles of its place, both stricter than a UART receiver needs, so that
every edge has one place to check; the frame period is anywhere from 7 ms
(high-speed mode) to 14 ms (normal), start to start.

## The decoders

The repository's chip-level test for SBUS judges with
`uart:rx=sbus:baudrate=100000:parity=even:stop_bits=2.0:invert_rx=yes`
stacked with `sbus_futaba`, from the extra decoders (`extra=True`). This
judge uses the same stack and options, with the channel named `P0`, from
`SBUS_DECODERS`, which defaults to the copy of what
`test/extra_decoders.sh` fetches (libsigrokdecode at `71f45144`), with
`SIGROKDECODE_DIR` set to it. Nothing in the decoders was changed. They
run under sigrok-cli 0.7.2.

## What the judge does

Six fixed cases (all zero; all 2047 with every flag; the sheet's example;
0x555 and 0x2AA in two frames; typical values with each flag alone, four
frames; a walking one, five frames) and eight seeded random ones (1 to 5
frames; channels from the full 0 to 2047 range or from 172 to 1811; random
flags). Each run is `-cycles` 70000 plus 140000 a frame, as the sheet says.
For each case:

- It builds the TX words itself from the interface and runs
  `RUN_DIR/pe_sim` on `RUN_DIR/sbus.s` with `RUN_DIR/run_args.txt` (one
  line, `-config` and `-mode` only, `-mode 0=pp` required, no other pin made
  push-pull or open-drain; anything else is a setup failure).
- **Decoder check.** P0's printed changes, exactly as printed, the reset
  level included, become a VCD at 10 MHz. `sigrok-cli` runs the stack with
  `-A sbus_futaba,uart=rx-data:rx-warnings:rx-breaks:rx-parity-err`. The
  `sbus_futaba` annotations must be exactly, frame after frame, `0x0f`, the
  16 channel values, the four flags, `0x00`: nothing extra, so no warning
  (unexpected header or footer, invalid data, unprocessed or excess bits,
  break). The UART data bytes must be exactly the 25 bytes of every frame,
  and there must be no UART frame error, parity error or break.
- **Waveform check**, for what the decoders do not hold to (they sample in
  the middle of each bit and accept gaps between bytes): P0 driven low by
  cycle 100; transitions grouped into bursts (more than 2000 cycles of
  silence splits them; inside a frame the longest is 1000), one burst per
  frame; every transition within +-2 cycles of its ideal place counted from
  the frame's first rise, and exactly the right number of them, which fixes
  the bytes back to back, the inversion and every bit's level; the first
  frame's rise between cycle 5000 and 70000; 70000 to 140000 cycles from
  each frame's first rise to the next; P0 low at the end of the run, no
  stray transition.
- `RATE bytes=<payload bytes> cycles=<P0's first change to its last>` for
  the last passing case. The payload bytes are a frame's 23 bytes of
  channels and flags. The first change counted is the fall from the reset
  level, so the span includes the wait before the first frame and the
  gaps between frames (at least 4 ms each).

### Adjustments to what the decoder is handed

None. The capture is P0's output exactly as `pe_sim` prints it, from cycle
0, the reset level included. The short high level before the firmware
drives P0 low reads, on the inverted line, as a logical low of at most 100
cycles; the UART decoder starts on a rising edge of the raw line and sees
none there, and it is far too short to be a break (1200 cycles), so it
produces no annotation; the `low100` waveform checks that.

## What the judge does not check

- Anything between transitions: a pulse shorter than one cycle cannot
  exist in this simulator, and the levels are fully fixed by the
  transitions.
- What the firmware does with words that break the interface: the judge
  never sends them.
- P1 to P7's output bits: they are inputs (the judge requires that), so
  they drive nothing.
- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must put
  the simulator into the run folder themselves.
- `run_args.txt` may hold configuration constants (`clkdiv`, `threshold`,
  `autopull`, `crc_poly` and so on). That is the chip's hardware, not the
  instruction set; read the configuration line with `notes.md` when
  hand-ins are compared.
- A slow host is never provoked: the simulator refills the FIFO at once.
- Frames are sent only while words last: SBUS receivers send without end,
  and the sheet asks for the line to stay low once the words run out.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`).

- Interface: `tx_words` gives exactly the 17 words printed in the sheet's
  example, and the sheet contains that text; the flags word's bits are
  checked one by one.
- Example: the 25 bytes the sheet prints equal the judge's `frame_bytes` and
  the generator's own packing (a big integer cut into bytes); the 14
  transitions of the sheet's table for the first three bytes equal the
  judge's `ideal_offsets`, the sheet's total (94) equals its count, and the
  generator's transitions, computed differently, equal it too.
- Waveforms: 35 waveforms on 5 seeds, 175 verdicts, all as expected. The 8
  that must pass do: the ideal; every transition 2 cycles off (the limit);
  periods of exactly 70000, exactly 140000 and alternating between them;
  first frame at cycle 5000 and at 70000; P0 driven low at cycle 100. The
  27 broken ones all fail: one channel bit flipped (parity made to match);
  one parity bit flipped; odd parity; no parity; one stop bit; bytes most
  significant bit first; channels packed most significant bit first;
  frame lost and failsafe swapped; header 0x00; footer 0x04; no footer; the
  line not inverted; one transition 3 cycles late, one 3 early; bits of
  101 and of 98 cycles; a gap of 1 bit and of 13 bits between two bytes;
  periods of 69999 and 140001; first frame at 4999 and at 70001; P0 low only
  at cycle 101; a stray pulse after the last frame; a one-cycle glitch
  between frames; a frame missing; a frame repeated. The decoder check alone
  catches the coding faults; the timing faults (including the one-bit gap
  between bytes, which a UART accepts) are caught by the waveform check
  only, as intended.
- RATE: for the ideal waveform the line equals the figure from the
  generator's own transitions on every seed.
- Hand-in rules: sixteen `run_args.txt` files; the three good ones are
  accepted, the thirteen bad ones (`-tx`, `-t`, `-cycles`, `-inputs`,
  `-stimulus`, an ambiguous `-c`, two lines, a flag with no value, no
  `-mode 0=pp`, P0 open-drain, P1 push-pull, P7 open-drain, a bad mode
  value) are setup failures.
- The real simulator: the kit's `pe_sim` with two programs that are not
  SBUS firmware (one loops and never writes P0; one drives P0 low once and
  loops). The simulator accepted the command line and the word files, and
  all 14 cases of each failed cleanly, with no RATE line.

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes. A bit is
100 cycles, so there is time for many instructions per bit, and `clkdiv`
or delays place every edge exactly. The inversion needs no inverting
instruction: branch on the bit and write the opposite level with `set
pins`. The packing that looks hard is cheap: with `threshold` 11 and
`autopull`, the OSR hands out the 16 channel words as one continuous field
of 176 bits, and the 17th word (the flags) follows by itself, so the
firmware only counts 8 bits a byte and puts start, parity and stop around
them; the header and footer can be loaded into the OSR from a register.
Parity is the delicate part, since the chip has no exclusive-or: a 1-bit
polynomial on the CRC register, restarted each byte, follows every bit
`out` shifts and reads back as the parity, or the parity can be kept in
the flow of control. The registers are tight (bit, bit count, byte count)
but the ISR, which a transmitter does not otherwise use, can hold one of
them between bytes. The care needed
is in keeping every bit exactly 100 cycles across the byte boundaries,
where the paths differ.
