# Notes: SENT transmitter for the protocol emulator

## What I read

- `TASK.md`, all 196 lines, in two parts (lines 1 to 100, 100 to 196).
- `isa.md`, all 699 lines, in four parts (1 to 180, 180 to 360, 360 to 530, 530 to 699).
- The output of `./pe_sim run x -help` (run 1).

Nothing outside the folder was opened, listed or searched. No rule was broken that I know of.

## Design

The thread runs with `clkdiv=30`, so one thread tick is exactly one SENT tick (30 cycles) and every instruction plus its delay is a whole number of SENT ticks. Every edge therefore lands exactly on the tick grid, counted from the thread's first tick, and the only job is to make every pulse the right number of ticks on every path. The line is driven by a 1-bit side-set on P0 (`sideset_base=0, sideset_count=1`), so every instruction states the line level and an edge costs no instruction: the fall of a pulse is the first instruction marked `side 0`, the rise is the first marked `side 1` after it. Delays are then limited to 0 to 7 (8 ticks per instruction at most), and long stretches use Y loops.

Frame set-up happens in the high part of the previous pause (or in the idle time at the start of the run). It pulls word A, takes the status nibble into X with `out x, 4` (`out_msb_first=1`), copies the rest of A (D1 D2 D3 0) into the ISR, pulls word B, discards its zero top nibble with `out null, 4`, then swaps OSR and ISR through Y, so that the OSR holds D1 D2 D3 0 (count 0) and the ISR holds D4 D5 D6 0. It then writes `crc` to restart the CRC register, after every OUT that must not reach the CRC (the status nibble and B's zero nibble). The first `pull` of a frame is also the end-of-run mechanism: when no word comes it stalls with side 1, so the line stays high after the last pause and no further fall happens.

The calibration pulse is `set y,15 side 0 [4]` (5 ticks low) then a loop of 16 x 3 ticks and a 3-tick nop (56). The status pulse is 5 low, a 6-tick nop, then `jmp x-- st` taking S + 1 ticks (12 + S).

The six data pulses share one 17-instruction loop body, counted by Y = 5. Each nibble is sent bit by bit, MSB first, with `out x, 1`, which also feeds that bit to the hardware CRC (`crc_in` off: the CRC follows OUT, one bit per OUT instruction). After each bit, `jmp !x` skips a nop whose length is the bit's weight (8, 4, 2, 1 ticks: `[7]`, `[3]`, `[1]`, `[0]`), so the variable part of the pulse adds up to exactly D. The fixed part is 12 ticks. The body starts with a balanced 3-tick block that reloads the OSR from the ISR when the OSR is empty: with `threshold=12` the OSR counts as empty only after D1 D2 D3 have gone, that is before D4, and both paths of that block take 3 ticks. The first bit's out and test fall at ticks 3 and 4 (still low); its conditional nop and the instruction after it are both `side 1`, so the rise is at tick 5 whether or not the nop runs.

The CRC pulse reads `mov osr, crc`. With the polynomial written low power first, the register holds the CRC bit-reversed, so after `out null, 12` the four bits come out of the OSR (MSB first) as C bit 0, 1, 2, 3, and the same conditional-nop trick with weights 1, 2, 4, 8 gives 12 + C ticks with no bit reversal needed.

The pause pulse is 5 low, a Y loop of 13 x 8 ticks, a 2-tick `jmp frame`, and the 9 set-up ticks of the next frame: P = 120 ticks for every frame.

### CRC parameters

The polynomial x^4 + x^3 + x^2 + 1 without its top term is 1101; reflected (low power first) in 4 bits it is `crc_poly=0xB`. The seed needed care. The task defines C as the remainder of 0101, D1..D6, 0000 divided by 11101, which is the augmented form; the register implements the direct (non-augmented) bitwise form, where an init I gives the remainder of I x^24 + M x^4. So the direct init is 0101 x^4 mod P = x^6 + x^4 mod P = 0011, and reflected that is `crc_init=0xC`. My first guess was the reflected seed itself (0xA); a Python model of the register (before any pe_sim run) gave 15, 5 and 2 instead of the check values 5, 15 and 8, which showed the mistake. With 0xC the model matched the division on all three check values and on 20,000 random data sets.

## pe_sim runs

1. `./pe_sim run x -help`: printed the flag list (config field names, `-cycles`, `-inputs`, `-mode`, `-stimulus`, `-tx`).
2. `./pe_sim asm sent.s`: assembled without errors, 49 words.
3. Example words 0x6123, 0x0ABC, 0x940D, 0x027F through my checker script (one pe_sim run): all edges exact, pause 120 ticks, first fall at cycle 271, OK.
4. Same words, raw output: falls at 271, 1951, 2491, 2881, 3301, 3751, 4411, 5101, 5821, 6421, then 10021. Relative to 271 these are 0, 1680, 2220, 2610, 3030, 3480, 4140, 4830, 5550, 6150, exactly the table in TASK.md (CRC 8), and the next frame at 6150 + 30 x 120. Every rise 150 cycles after its fall.
5. One frame of all zeros (CRC 5): OK, the line rises after the pause and stays high.
6. Three frames: all 0xF data and status, all zero, all 0xF: OK.
7. One frame with data 5,3,14,5,3,14 (CRC 15): OK.
8. to 11. Four files of 8 random frames each: all OK, pauses 120.
12. and 13. Two files of 8 frames chosen so that the 16 frames have every CRC value 0 to 15 once and every status value once: all OK.

The checker (a Python script I wrote in this folder, deleted before hand-in along with its word files) ran `./pe_sim run sent.s -tx FILE -cycles (30000 + 32000 x frames)` with the arguments of `run_args.txt`, and checked: no transition before the first fall, first fall by cycle 20000, exactly 10 falls and 10 rises per frame, every fall and rise at its ideal place counted from the frame's first fall (computed from the CRC by long division, independent of the chip's CRC), pause 110 to 768 ticks and frame distance a whole number of ticks, and the line high at the end. Every edge was exact (0 cycles off), not only within +-2.

Total pe_sim runs: 13.

## Program length

49 instructions (one page, so no PAGE handling).

## What was confusing or seems wrong in isa.md

- `crc_init` is described only as "the value it starts from". It does not say that it is in the register's reflected order, nor that the register runs the direct (non-augmented) algorithm, so a seed given in the augmented form (as SAE J2716 gives 0101) must be moved through the polynomial and then reversed. The CRC-8 example uses a zero init, so it does not show either point.
- The CRC follows every OUT, including `out null`, and there is no way to drop bits from the OSR without an OUT, so a word with a padding field in the middle of the CRC'd data needs a workaround (here: shift B's zero nibble out before restarting the CRC, by holding B in the ISR). Not wrong, but worth a sentence.
- After `mov` reads `crc`, the text says the register stops following the data; it says writing `crc` starts it again from `crc_init`, but not in so many words that it then follows the data again. It does (the runs above depend on it).
- Minor: the side-set section says side-set values apply on stall cycles but not delay cycles; it might add that the pin simply holds its last value during delay cycles, which is what makes delays on side-set instructions usable.
