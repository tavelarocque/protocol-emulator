# Notes: DMX512 transmitter

## What I read

- `TASK.md`, in full, in two parts (lines 1 to 90, then 90 to the end).
- `isa.md`, in full, in four parts (lines 1 to 180, 180 to 360, 360 to 530, 530 to the end).
- The help text of `pe_sim run` (run 2 below).
- Nothing outside this folder. I listed the folder once (`ls -la`, `wc -l`) at the start and checked that `python3` exists with `which`. No rule was broken as far as I know.

## Design

The key choice is `clkdiv=200`. The thread then takes one tick every 200 cycles, which is exactly one DMX bit (4 us at 50 MHz), and every instruction costs one tick plus its delay ticks. All pin writes happen in a tick, so every edge lands on a multiple of 200 cycles from every other edge (plus the same 1-cycle offset of the write for all of them). Within a slot each bit is one instruction in consecutive ticks, so every edge sits exactly at 200k from its start-bit fall: zero error, nothing can add up. The 4 cycles of slack are never used.

A slot is unrolled: `set pins, 0` (start bit), eight `out pins, 1` (LSB first, the default shift direction), `set pins, 1` (first stop bit). The second stop bit is the tick of `out x, 1`, which takes bit 8 of the word (the last-byte flag) into X. The next tick is `jmp !x next`. If X is 0 (more bytes) it goes to `next: pull`, then `set pins, 0` of the next slot: start bits 13 ticks apart, 2,600 cycles, MTBF 400 cycles. If X is 1 (last byte) it falls to `jmp pkt`, and `pkt: pull` then the BREAK's `set pins, 0`: 14 ticks after the last start bit, 2,800 cycles, MBB 600 cycles.

`pkt: pull` comes before the BREAK, so the line stays high (idle mark) until a packet's first word is in the OSR, and after the last word the thread stalls on that `pull` forever with the line high. The pull of the next byte only stalls if the host is slow, which only lengthens an MTBF by 200 cycles a tick (the simulator never makes it stall mid-packet).

Padding of short packets is fixed, in the BREAK and MAB, so no counting of slots is needed. BREAK: `set pins, 0 [15]` (16 ticks), `set x, 8` (1), `jmp x-- brk [15]` nine times (144), 161 ticks = 32,200 cycles (limit 4,600 to 50,000). MAB: `set pins, 1 [15]` (16), `set x, 6` (1), seven loops (112), `jmp slot` (1), 130 ticks = 26,000 cycles (limit 600 to 50,000). A start-code-only packet then takes 161 + 130 + 14 = 305 ticks = 61,000 cycles BREAK to BREAK (minimum 60,200), and longer packets 2,600 cycles more per data slot. The first BREAK falls at cycle 201 (the first `pull` finds the FIFO empty at cycle 0 and gets its word on the next tick), well before 50,000.

Configuration (`run_args.txt`): `-config clkdiv=200,out_base=0,out_count=1,set_base=0,set_count=1 -mode 0=pp`. Threshold stays at the default 8 with no autopull; `out` past the threshold still shifts, which is how `out x, 1` reads bit 8.

## Testing method

I wrote a small Python checker in this folder (`check.py`, deleted before hand-in so that the folder holds exactly the asked files). It turns packets into words with bit 8 on each last byte, runs `pe_sim run dmx512.s -tx FILE -cycles N $(run_args.txt)` with N as TASK.md defines it, takes the edges of P0 from the `pins` lines, and checks every limit of the table: first BREAK by 50,000, BREAK length, MAB, each in-slot edge within 4 cycles of 200k from its start-bit fall, next fall at least 2,204 after a start-bit fall, start-bit spacing 2,204 to 7,200, MBB 2,204 to 102,200 after the last start bit, BREAK to BREAK at least 60,200, no stray edges after the last packet, line high at the end, and a mid-bit decode of every byte against what was sent. Each checker invocation is one `pe_sim` run.

## pe_sim runs

1. `pe_sim asm dmx512.s`: 22 words, assembled without error. Checked a few encodings by hand: `jmp !x next` is 0x0048 (cond 1, address 8), `out x, 1` 0x6081, `set pins, 0 [15]` 0xDE00.
2. `pe_sim run dmx512.s -help`: the flag list (config field names, -cycles, -inputs, -mode, -stimulus, -tx).
3. Checker, fixed packets (0x00, 0x01, 0xC3), (0x17), (0x17, 0x41): OK. BREAK falls at 201, 66,401, 127,401; every BREAK 32,200 cycles; BREAK to BREAK 66,200 and 61,000.
4. Raw run of the TASK.md example packet alone. Edges at 201 (fall), 32,401, 58,401, 60,201, 61,001, 61,201, 61,401, 62,801, 63,601, 63,801, 64,201, 65,001, then nothing to the end. Relative to slot 0's fall the pattern matches the example in TASK.md (rise at +1,800; slot 1 at +2,600 with edges at +200, +400, +1,800; slot 2 with edges at +200, +600, +1,400), with my longer MTBF.
5. Checker, seed 1, 5 random packets of 513, 70, 269, 10, 276 bytes: OK, 6,216 edges.
6. Checker, seed 2, packets of 1, 2, 513, 151, 2 bytes: OK.
7. Checker, seed 3, packets of 513, 513, 1, 513, 513 bytes: OK, 11,312 edges.
8. Checker, one packet: start code 0xFF alone: OK, 4 edges.
9. Checker, packets 513 x 0x00, 513 x 0xFF, 0x55/0xAA alternating (513), 0xFF alone, 0x00 alone: OK.

9 runs of `pe_sim` in total. No mistakes were found in the program; the only bug was in my checker (an operator-precedence slip in the MBB test and a slow level lookup), fixed before run 3.

## Program length

22 instructions (22 words, all in page 0).

## Confusing or possibly wrong in isa.md

- `jmp !x` means "jump if X = 0"; the `!` reads naturally as "not X", which is right, but next to `!osre` ("OSR not empty") the two uses of `!` mean different things (zero test versus negated flag). Not wrong, just easy to misread.
- The assembler's `-config` default of `threshold` 8 matters for `out` past the threshold: isa.md says such an `out` "still shifts", which I relied on for bit 8. It behaved as described.
- isa.md says a thread's first tick with `clkdiv` above 1 is the first cycle it is enabled; the simulator matched this (the first `pull` ran at cycle 0, stalled one tick, and the BREAK's write showed at cycle 201, as "a write made in cycle c shows as pins c+1" says).
- It does not say in which cycle the simulator's host makes the first TX word visible; from run 3 it is not visible to an instruction in cycle 0. That only cost one tick here.
- Nothing in isa.md looked wrong for what this program uses.
