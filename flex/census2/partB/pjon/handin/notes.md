# Notes: PJON over PJDL mode 4 sender

## What I read

- `TASK.md`, in full, in two parts (lines 1 to 120, then 120 to the end).
- `isa.md`, in full, in four parts (lines 1 to 180, 180 to 360, 360 to 529,
  529 to the end).
- `pe_sim run x.s -help` (run 1) for the flags.
- Nothing outside this folder. I ran `python3` (the interpreter on the
  machine) for two helper scripts I wrote here; I did not open or list
  anything outside the folder.

## Design

Hand-in: `pjon.s` (59 instructions, one page, so no PAGE handling) and
`run_args.txt`: `-config clkdiv=20,crc_poly=0x97 -mode 0=pp`.

**Timing by clock divider.** Every run length in PJDL mode 4 (600 and 260
cycles), and so every transition, is a multiple of 20 cycles. With
`clkdiv=20` one tick is 20 cycles: a data bit is 13 ticks, a padding bit 30,
a sync pad 43, a byte 147. That fits the 4-bit delay field (16 ticks per
instruction at most), so no instruction is spent on delay loops inside a
frame and X and Y are free for data. Every pin write happens on a tick, so
each transition lands exactly on its ideal place (error 0 in every test).
Each instruction in the source is annotated with its tick after the rise R
of the pad it belongs to.

**Bytes.** Each byte is: `set pins, 1` (rise at R), glue, `set pins, 0` at
R+30, glue, then the bit loop `out pins, 1 [11]` / `jmp !osre loop` at
R+43 + 13k (threshold 8, so `!osre` ends it after 8 bits), which falls out
at exactly R+147 into the next byte's `set pins, 1`. The glue (loading the
OSR, counters, CRC restart, pulls) runs inside the pad's high and low parts
and never writes the pin.

**CRC in hardware.** The CRC register with `crc_poly=0x97`, `crc_init=0` is
exactly PJON's CRC8: it takes the first bit of every OUT, and every data bit
goes out LSB first through one `out pins, 1`. So:
- the CRC is restarted (`mov crc, null`) just before the frame, after the
  two glue OUTs (`out null, 8` and `out x, 4`) that extract n, because every
  OUT feeds it;
- the meta CRC is read with `mov osr, crc` after the length byte; a read
  stops the register following data;
- the CRC of the four bytes rx, header, length, meta CRC is 0 (a reflected
  CRC with init 0 and no final xor, followed by its own value, leaves 0), so
  restarting from 0 during the sender's pad gives the CRC from the receiver
  ID on; the end CRC is read with `mov osr, crc` after the last payload bit.

**Length n + 6 with only decrements.** After `pull` of word 1, `mov isr, osr`
keeps it (the rx byte is sent later from the ISR copy), `out null, 8` and
`out x, 4` give X = n. Then Y = 9 - n (loop decrementing X and Y until X is
0), then X = 15 - Y = n + 6 (loop decrementing X and Y until Y is 0). This
runs in the gap, so its n-dependent duration does not matter.

**Payload count.** X holds L = n + 6. The sender and payload bytes share one
bit loop; after it, a common pad does `set pins, 1 [14]` then
`jmp x!=y more` with Y = 6: if X differs, `more` decrements X and pulls the
next payload byte; otherwise it falls into the end CRC. Both branches reach
`set pins, 0` at exactly R+30. The sender's pad (CRC restart, pull) jumps
into the shared bit loop during its low part.

**Frame initializer.** A loop of 4 pads (Y = 3), the fourth being the rx
byte's own pad; the OSR already holds word 1 and the CRC is restarted before
it.

**Start and gaps.** `set pins, 0` is the first instruction (tick 0, shows at
cycle 1). Before each frame: a 512-tick loop (10240 cycles), then `pull` of
word 1 and the length arithmetic. Measured: first rise at cycle 11041, gap
from the end of one frame to the next rise 11060 cycles (limits 10000 to
50000). When the words run out the thread stalls on that `pull` with P0 low.
After the last byte, `set pins, 0` at R+147 ends the frame low (no change if
the last bit was 0).

## Helpers (written here)

- `check.py WORDS SIMOUT`: computes the packet bytes and CRC8 (checked:
  `123456789` gives 0xC2, and the example packet gives exactly
  `23 02 08 D6 07 A5 3C 57`), builds the ideal run list of each frame, and
  compares every P0 transition from `pe_sim` output with its ideal place
  (+-2 cycles, from the frame's first rise), the low-by-cycle-100 rule, first
  rise window, gaps, and no stray transitions after the last frame.
- `gen.py SEED FILE`: random runs of 1 to 4 packets with edge values (rx 0
  and 254, sender 1 and 254, payload bytes 0x00 and 0xFF, n = 9 for every
  packet with seed 1, n = 1 with seed 2), and prints N as the test computes
  it.

## pe_sim runs (11 in total)

1. `pe_sim run x.s -help`: printed the flags list.
2. `pe_sim asm pjon.s`: assembled without error, 59 words.
3. Example packet (0x0223, 0x0007, 0x00A5, 0x003C), N = 126100: P0 low at
   cycle 1, frame rise at 11041, then 11641, 11901, 12501, 12761, 13361,
   13621, 14221, 14481, 15001, 15781, 16041, 16561, i.e. 0, 600, 860, 1460,
   1720, 2320, 2580, 3180, 3440, 3960, 4740, 5000, 5520 after the rise, the
   same as the table in TASK.md; 50 transitions, all exact; checker PASS.
4. to 11. Random runs, seeds 1, 2, 3 (4 packets each), 10 to 14 (1 to 4
   packets): every frame PASS with worst error 0 cycles, gaps 11060, first
   rise 11041, no stray transitions. Covered n = 1 and n = 9, rx 0 and 254,
   sender 1 and 254, payload 0x00 and 0xFF, end CRCs ending in a 1 bit (the
   final fall) and in a 0 bit.

No mistakes were found by the runs; the program passed on its first run.

## Program length

59 instructions.

## Confusing or possibly wrong in isa.md

- Nothing I found to be wrong; the simulator matched the text everywhere I
  relied on it (CRC rule, `!osre` with threshold 8, the `pins c+1` print
  convention, clkdiv's first tick at cycle 0).
- Easy to miss: every OUT feeds the CRC register, including `out null` and
  `out x`, so OUTs used only to unpack a word corrupt a running CRC. I had to
  do all unpacking before restarting the CRC.
- "It stops following the data" after a `mov ..., crc`: it says a write
  starts it again, but not in so many words that the stop lasts until that
  write. I assumed so and wrote the CRC before every use.
- With `.side_set`, every instruction must give a side value and side-set
  wins over `out pins`, so there is no optional side-set as in PIO; that
  ruled out using it for the pad rise on a jump.
- There is no add or invert in `mov`, so n + 6 needs two decrement loops; a
  small arithmetic op would help header fields like PJON's length.
- isa.md refers to `model/...`, `hw/...` and `docs/info.md`, which are not
  here (as TASK.md says); I did not look for them.

No rule broken that I know of.
