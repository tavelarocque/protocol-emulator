# Notes: LTC sender for the protocol emulator

## What I read

- `TASK.md`, in two parts (lines 1 to 110, then 110 to the end).
- `isa.md`, in four parts (lines 1 to 180, 180 to 360, 360 to 540, 540 to the end).
- `pe_sim run x.s -help` (the help text for `run`).
- Nothing outside this folder. `which python3` printed the interpreter's path; I did not go there.

## Design

The clock divider stays at 1, so a tick is one cycle. Every bit takes exactly 500 cycles. Every path through the program is padded by hand so that the start transition of bit n is written 500n cycles after the first one, and a 1's middle transition 250 cycles after its start. Long waits are `jmp x-- self [15]` loops (16 cycles a pass). Short ones use the delay field.

**Line level.** No instruction inverts a pin, and I had no register to spare, so the level is kept on P0 itself. `mov x, pins` reads it back (a thread's own output is never delayed). `jmp x-- next` flips bit 0 of X, because a decrement always flips the lowest bit. `mov pins, x` then writes bit 0 to P0 (`out_count` 1, `out_base` 0). That makes a 3-instruction toggle. The idle level is the reset level, high. P0 never changes before time zero.

**Registers.** The OSR holds the word being sent. `threshold=4` makes `jmp !osre` false after each nibble. The ISR holds the other word. The frame interleaves two words a nibble at a time (w1/w2 for bits 0 to 31, w3/w4 for bits 32 to 63), so at each nibble end the OSR and ISR are swapped through X. `mov osr` resets the OSR count. Y counts the nibbles left in the frame: 20 at nibble 0, decremented at each nibble end. X is scratch: the toggle, the data bit, delay loops, and constants for `jmp x!=y`.

**Bit code** (t = cycle of the start transition): toggle at t=0, `jmp !y fs` at t=1, pad to t=246, `out x, 1`, `jmp !x zero`, then for a 1 a toggle at t=250. Both paths reach `post` at t=251. At `post`: if the nibble is not done, pad, then go to the next bit at t=498. Otherwise decrement Y and compare it with 12 and 4:
- Y=12 (end of bit 31): pull w3 and w4, compute the polarity bit (below), set OSR = w3', ISR = w4.
- Y=4 (end of bit 63): build the sync constant 0xFBFC in the ISR with `in`. The OSR gets 0xFBFC (nibbles C, F) and the ISR 0xFBFC>>4 (nibbles F, B), so the normal swaps send C F F B = 0011 1111 1111 1101.
- Otherwise swap (after nibble 19 too, where it does no harm).

**Frame start.** After nibble 19, Y is 0. The next bit's start transition is then made by the shared code, and `jmp !y fs` (t=1) branches to `fs`. That code restarts the CRC, pulls w1 and w2 (OSR = w1, ISR = w2), sets Y=20 and pads to the fetch at t=246. So the transition at 40000m is always made first, and only then does the firmware pull. When the host words have run out, that `pull` stalls for ever: the closing transition has been made and the line is left alone. At reset Y is 0. The first instruction is `wait 0 pin 0 timeout` with `timeout=3000` and `timeout_vector=6` (the `bit` label). P0 reads 1, so it times out into the same path. Time zero comes at cycle 3004.

**Polarity bit (bit 59).** Bit 59 is w3's bit 15, always 0 in the host word. It has to make the 80 bits even, but it is sent before user group 8. So I worked it out as bit59 = 1 xor par(bits 0..31) xor par(w3) xor par(w4), with the 1 coming from the 13 ones of the sync word. The CRC register with `crc_poly=1` and `crc_init=1` is a one-bit parity accumulator: R' = R xor b. It follows every OUT, and the only OUTs in bits 0 to 31 are the data bits, so at the end of bit 31 it holds 1 xor par(0..31). Then I feed all 16 bits of w3 and of w4 with two `out null, 1` loops, and `mov x, crc` gives the bit. To insert it: `in y, 15` (Y = w3) puts w3<<1 in the ISR, and `in x, 1` shifts the bit in at the top. That leaves w3 with bit 15 = polarity bit. `fs` restarts the CRC every frame (`mov crc, null`).

## Program length

**62 instructions** (addresses 0 to 61, one page, so PAGE never matters).

`run_args.txt`: `-config threshold=4,crc_poly=1,crc_init=1,timeout=3000,timeout_vector=6 -mode 0=pp`

## pe_sim runs (17 in all)

To check runs I wrote a small Python script, `check.py`, in this folder, and ran it with python3. Each call ran pe_sim once. It built the four words per frame (checked against the example's 0x4512, 0x051E, 0x0123, 0xA37C) and the ideal 80 bits per frame. Without pe_sim, I checked its bits against TASK.md's example table: they matched, with 38 ones and 118 transitions. It then listed every P0 change and checked:
- time zero is in 2000..20000, with no change before;
- the transitions match the ideal list exactly in number, each within 2 cycles, including the closing one;
- no other pin bit changes and nothing goes to RX.

I deleted the script and its words file before handing in, since only the three files are asked for.

1. `pe_sim run x.s -help`: printed the flag list (x.s does not exist; only the help was wanted).
2. `pe_sim asm ltc.s`: 62 words. Address 6 is `mov x, pins` (`bit`), which confirmed `timeout_vector=6`.
3. The example frame 01:23:45:12, user bits E150C73A: PASS, time zero 3004, 119 transitions (118 + closing), worst error 0, last change at 43004.
4. Seed 1, 6 frames: PASS, 727 transitions, error 0, ends at 243004.
5. Seed 2, 6 frames: PASS, 739 transitions, error 0.
6. Seed 3, 6 frames: PASS, 729 transitions, error 0.
7. Seed 4, 1 frame: PASS, 119 transitions, error 0.
8. Seed 5, 2 frames: PASS, 243 transitions, error 0, ends at 83004.
9. Edge list of 6 frames (00:00:00:00 all zero, 23:59:59:24 all F, 00:00:00:01, 20:00:00:00 with UB8 only, 12:34:56:07 with 80000001, 19:09:29:19 with 13579BDF): PASS, 657 transitions, error 0. Both values of bit 59 occur.
10. 23:59:59:24 all F, twice, then all zero: PASS, 371 transitions.
11. to 14. Seeds 11 to 14, 6 frames each: all PASS.
15. Seed 15, 3 frames: PASS.
16. Seed 16, 4 frames: PASS.
17. Seed 17, 5 frames: PASS.

Every timing error measured was 0 cycles. Every transition was on its ideal place relative to time zero.

## Mistakes along the way

None showed up in the runs: the first version passed. During design, before any run, I threw out two ideas. One was autopull, to detect the end of the words: with threshold 4 it would refill the OSR after every nibble. The other was a first layout of 73 words, which crossed into a second page. I cut it to 62 by restarting the CRC at frame start instead of feeding the line level to it, by building the sync constant with X, by sharing the start-transition code for frame start (`jmp !y fs`), and by letting `cont` jump into the swap path's delay.

## Rules

I kept to the folder. I used python3 (outside the folder) as a calculator and test runner for my own script, which lived in this folder. If that counts as using something outside the folder, I am saying so here. I made 17 pe_sim runs, within the limit of about 80.

## Things in isa.md that were confusing or seem wrong

- The CRC section says "`mov` reads it and restarts it" (line 154). The `mov` section says a read leaves the high half in the low half and the register stops following the data, and that a *write* restarts it from `crc_init`. These disagree about what a read does. I relied on the `mov` section: one read per frame, then a write to restart. It worked, and the register follows OUTs again after the write, though the text never says that outright.
- `crc_poly` is "written low power first". The rule (shift right, XOR the polynomial when the bit differs from bit 0) is clear enough that `crc_poly=1` gives a one-bit parity. The phrase "low power first" was not needed and was confusing next to it.
- There is no non-blocking way to test the TX FIFO without autopull. The sentence "jmp !osre never stalls, so it can tell first whether a word came" applies only with autopull on, and autopull would refill on every OUT that reaches the threshold. That makes it unusable when the threshold is used for nibbles. For an end-of-data condition, the only clean way out was to make the final transition first and then let `pull` block.
- The wait timeout wording ("stalls for T cycles at most ... jumps on the cycle after") is consistent with what I saw: the start wait at cycle 0 with T=3000 led to the first transition being printed at cycle 3004.
- "No instruction inverts a pin" is true, but `jmp x-- next` flips bit 0 of X, so a pin toggle costs three instructions with the level read back from the pin. A note on this would help.
