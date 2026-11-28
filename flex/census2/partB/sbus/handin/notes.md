# Notes: SBUS transmitter

## What I read

- `TASK.md`, all of it, in two parts (lines 1 to 90, 90 to 170).
- `isa.md`, all of it, in four parts (lines 1 to 180, 180 to 360, 360 to 530, 530 to 699).
- `./pe_sim run x.s -help` (run 1 below).

Nothing outside the folder was opened. Besides `pe_sim` I ran `python3 -I` for a
checker script and to write TX word files, all inside the folder; those helper files
were deleted at the end so the folder holds only the hand-in.

## Design

Configuration (`run_args.txt`): `-config clkdiv=4,autopull=1,threshold=11,crc_poly=1,crc_init=0 -mode 0=pp`.
`set_base` 0 and `set_count` 1 are the defaults, so `set pins` drives P0 only. P1 to P7 stay inputs.

Timing. With `clkdiv=4` one tick is 4 cycles, so one bit (100 cycles) is 25 ticks and
every delay field (up to 15) covers a good part of a bit. Every pin write in the program
executes on a tick that is a whole number of bits (25k ticks) after the frame's rising
edge, on every path through the code, so there is no drift and no error at all
(measured: 0 cycles off on every transition).

Data path. The channel words are 11 bits and the field is their concatenation least
significant bit first, which is exactly what the OSR gives with `threshold=11` and
`autopull`: `out x, 1` repeated 176 times streams channels 1 to 16 with no gaps, and the
autopull after the 16th channel loads word 17 (flags), whose low 8 bits are byte 23. So
bytes 1 to 23 are one loop over 8 bits each. The 3 unused bits of word 17 are thrown away
by the explicit `pull` at the start of the next frame (pull always takes a new word).
The header 0x0F and footer 0x00 are fixed waveforms written with `set pins` and delay loops.

Inversion. No instruction inverts a pin, so each bit is `out x, 1` then `jmp !x`, with
`set pins, 0` for a 1 and `set pins, 1` for a 0, the two paths padded to the same length.

Parity. The CRC register with `crc_poly=1`, `crc_init=0` holds r in {0,1}; each OUT bit b
makes it (b != r) ? 1 : 0, i.e. r XOR b, so after the 8 data bits it is the even-parity
bit. `mov x, crc` reads it, `mov crc, null` restarts it for the next byte.

Counters. Y counts the 23 bytes (`set y, 22`, `jmp y--`). The bit counter is the ISR's
shift count: `mov isr, null`, `in null, 3`, then one `in null, 1` per data bit, and
`jmp !isrf` loops until the count reaches the threshold 11 (8 bits). The threshold is shared
with the OSR, hence the preload of 3.

Frame rate and start. The loop is: `pull` (stalls with the line low once the host has no
more words, so nothing moves after the last frame), a gap of 14337 ticks (X = 7 << 11 =
14336, built with `set y, 7`, `in y, 5`, `mov x, isr`, since `set` has only 5 bits), then
the frame. First rise at cycle 57369 (window 5000 to 70000), frame to frame 87172 cycles
(window 70000 to 140000). P0 is driven low at cycle 1.

Per byte (ticks from the start bit S): start write S, data bit k write at S+25k (out at
S+25k-2), parity `mov x, crc` at S+223 and write at S+225, stop write at S+250, next byte
at S+300. Header writes at E0, +25, +125, +250; footer at F and F+250.

## pe_sim runs

1. `run x.s -help`: printed the flags (config fields, -cycles, -inputs, -mode, -stimulus, -tx).
2. `asm sbus.s | wc -l`: 42 words, assembled without error.
3. `asm sbus.s | head -3`: c000, 8100, c107 (sane encodings).
4. Checker, 1 frame (the sheet's example): driven low at cycle 1, rise at 57369, 94 transitions, max error 0, bytes decode to the expected 25, PASS.
5. Checker, seed 2, 5 frames (example first): all 5 frames exact, periods 87172, PASS.
6. Checker, seed 3, 5 frames (random, all-0, all-2047, 0/2047 mixes): PASS, max error 0.
7. Checker, seed 4, 3 frames: PASS.
8. Checker, seed 5, 2 frames: PASS.
9. Raw run of the example, head: `pins 1 fe`, then 57369 ff, 57469 fe, 57869 ff, 58369 fe, 58569 ff, 58869 fe, 59069 ff, ... exactly the sheet's 0, 100, 500, 1000, 1200, 1500, 1700, ... table.
10. Raw run of the example, tail: last change 87169 fe (frame end minus the 2 stop bits), nothing after.
11. to 16. Checker, seeds 11 to 16 with 2, 3, 4, 5, 1 and 2 frames: all PASS, periods 87172.

16 runs in total. The checker (my own Python, independent of the program) built the bytes
from the words by the sheet's packing (asserted against the sheet's example bytes and its
94 transitions), built the ideal waveform, ran pe_sim once, and checked: low by cycle 100,
first rise window, every transition's place within 2 cycles of 100k after the frame's
rise, the transition count, a mid-bit UART decode (start, parity, stops, values), the
frame-to-frame window, no extra transitions, line low at the end, and that no other pin's
register bit changed (only 0xfe/0xff seen).

## Mistakes

None found by testing: the first version passed every check. No rule broken as far as I know.

## Program length

42 instructions (one page, so no PAGE handling).

## Confusing or possibly wrong in isa.md

- "Every instruction takes exactly one clock cycle, plus its delay field" (design goals) is
  only true with `clkdiv` 0 or 1; with a divider it is ticks. Stated later, but the opening
  claim reads as absolute.
- `threshold` is one field for both the OSR and the ISR. That is implied by the table but easy
  to miss; it means the ISR count cannot be an independent 8-bit counter next to an 11-bit OSR
  without a preload.
- The CRC section does not say plainly that, after `mov dst, crc` has made it stop following
  the data, a write of `crc` makes it follow the data again (it does, by test), nor whether an
  `out` that triggers autopull still feeds its bit (it does).
- No instruction inverts a pin and there is no `mov` with invert, so an inverted line needs a
  branch per bit. Not wrong, just costly; worth a sentence for inverted protocols.
- The UART TX example refers to `model/firmware.ml`, which is not available here.
- `set` takes 5 bits and delays at most 15, so any wait longer than a few hundred ticks needs
  a trick (here `in y, 5` then `mov x, isr`); the document does not show one.
