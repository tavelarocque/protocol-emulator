# Notes: DHT22 / DHT11 reader for the protocol emulator

## What I read

- `TASK.md`, in full (two parts: lines 1 to 130, 130 to 258).
- `isa.md`, in full (four parts: lines 1 to 180, 180 to 360, 360 to 530, 530 to 699).
- Nothing outside this folder.

Key facts I took from them:

- 1 instruction per cycle plus its delay field (0 to 15). Waits stall.
- `wait pol pin n timeout`: one per-thread budget (`timeout` config) and one
  `timeout_vector` for all timed waits. The budget loads when the wait starts
  stalling.
- Inputs pass a 2-cycle synchroniser: a level arriving in cycle t is seen in t + 2.
- `set` takes a 5-bit immediate, so big constants have to be built some other
  way. I build them in the ISR with `in x, 5` (with `in_msb_first`, the ISR
  shifts left) and copy with `mov x, isr`, which leaves the ISR alone, so the
  ISR can hold a loop constant across passes.
- `push` sends as many bits as the ISR count, right-justified.
- `jmp !osre` tests the OSR's shift count against `threshold`; `pull` resets it.
- A `set pins` executed in cycle c shows as `pins c+1`.

## Design

Hand-in: `dht.s` (51 instructions, all in page 0, start 0) and `run_args.txt`:
`-config in_msb_first=1,timeout=100,timeout_vector=33 -mode 0=od`
(address 33 is the label `vec`, checked against the `pe_sim asm` listing).

The firmware runs one fixed sequence per reading and never measures time
except through the program's own cycle count, so every release is exact.

1. Reset only: a nested X/Y loop of 10520 cycles, so the first release lands
   at 30000.
2. `again`: `pull` (one TX word per reading; with no word it stalls for
   ever, so no extra start signal), `set pins 0`, build 1216 in the ISR, a
   16-cycle-per-pass X loop, `set pins 1`. Start signal = 19478 cycles.
3. Pad to E + 51, then `wait 0 pin 0 timeout` (the sensor falls at E + 30, so
   a timeout means no answer).
4. `resp`: wait for the response's rise, pad, clear the ISR, timed wait for
   the fall into bit 1.
5. `bit` loop: wait for the rise that starts the high phase (L), wait 47
   cycles, `in pins, 1` (it sees the line as it was at L + 48; a 0 has gone low
   by L + 30 and stays low past L + 70, a 1 is high until at least L + 67, so
   the margin is 18 cycles either way), timed wait for the next fall,
   `jmp !isrf` counts 8 bits, `push`, `jmp y--` counts 5 bytes.
6. After 40 bits, `out null, 8` empties the OSR (the "complete" marker) and
   jumps back to `resp`, which waits for the End release and then times out.

Every timed wait starts stalling at exactly L + 51, where L is the last rising
edge (and for no answer, the release E, which equals R). So the timeout
vector always runs at L + 152 (measured), whatever happened. The vector
tests the OSR: still full (not complete) pushes 0x0100 (`mov isr, null`,
`in pins, 1` while the line is high, `in null, 8`, `push`); complete skips
it through a `jmp [3]` of equal length. Both meet at `common` at L + 157,
which builds K = 31098 in the ISR and runs 4 passes of `mov x, isr` plus a
16-cycle loop, then `jmp again [10]`, so the next release is L + 2010000.
T = 100 covers the longest wait for a real fall (36 cycles, after the
response high of 85) and puts the flag at L + 156, well inside L + 2000.

Registers: ISR = bits (and loop constants between readings), Y = bytes,
X = delay loops, OSR count = completion marker. A stopped reading can push
up to 4 complete bytes before its flag (allowed); the bit sampled after the
final rise is never pushed because the timeout fires first.

Arithmetic before the first run: predelay 4 + 22 x 478 = 10520; E = D +
19480 = 30000; common = L + 157 (guessed), next release = common + 19561 +
64 K + 10 = L + 2010000 with K = 31098 = 0x797A (chunks 30, 11, 26). The
guess was right on the first try.

## Test harness

`t.py` (mine, in this folder) builds the TX and stimulus files from
TASK.md's rules (response at R + 30, any times in the ranges as min, max,
nominal or random per edge, no answer, stops after the response low or after
bit 1 to 39), runs `pe_sim` once, and checks: exactly one start signal per
word, each 18000 to 20000 long, release within 10 of R(k), no other output
change, RX words equal to the bytes (or ending in 0x0100 with at most 5 byte
words before), each byte word not before its last bit's rise, all words
after the release and by L + 2000, no stray words.

## pe_sim runs

1. `pe_sim asm dht.s`: 51 words; confirmed `vec` is address 33.
2. `pe_sim run dht.s -help`: flag list (same as isa.md).
3. TASK.md's example (0x01 0xE7 0x00 0xEA 0xD2, nominal times): release at
   30000 exactly, start 19478 long, L = 33984 as in TASK.md, the five words
   right, last one at L - 23. PASS.
4. Four readings (complete nominal, no answer, stop at bit 5, complete at
   minimum times): every release exactly at R(k) (+0), flags at L + 156.
   PASS. This confirmed the guessed vector offset.
5. Five readings: all ones at maximum times, stop after the response low
   (max), stop at bit 39 (max, 4 byte words then the flag), stop at bit 8
   (min, no byte words: the fake 8th bit is not pushed), all zeros at
   minimum times. All releases +0. PASS.
6. to 25. Twenty random runs (seeds 1 to 20) of 1 to 5 readings mixing
   complete (random bytes, checksum right or wrong), no answer and stops,
   with min, max, nominal and random timing. All 20 PASS, all releases +0.

Total: 25 runs of `pe_sim`. No mistakes found in the program after the first
version; nothing had to be changed.

## Program length

51 instructions.

## Confusing or possibly wrong in isa.md

- The timeout's exact cycle is worded two ways ("stalls for T cycles at most,
  and if the pin is still wrong, jumps on the cycle after"): it was not clear
  whether the vector's instruction runs T + 1 or T + 2 cycles after the wait
  starts. I avoided depending on it by measuring (the vector ran at wait
  start + 101 with T = 100, judging from the push 4 instructions later).
- "A thread's own output, read back on a push-pull or open-drain pin, is
  never delayed" is unclear for open-drain with the output at 1, where the
  level is the external one. I did not need it: the release is timed by
  instruction count, not read back.
- "When a thread is started ... the ISR is empty" does not say its bits are
  0; I clear it with `mov isr, null` before every use that matters.
- The CRC reversal example made me look twice (`out null, 8` discards the
  OSR's top 8 bits, which are zeros, so 0x2F ends up on top), but on a second
  reading it is right. I did not use the CRC.
- Nothing else seemed wrong; everything I relied on (ISR shifting left with
  `in_msb_first`, `push` sending the count of bits, `mov x, isr` leaving the
  ISR alone, `!osre`, `!isrf`, delays on waits) behaved as described.

## Rules

I read and wrote only inside this folder. I wrote one helper script, `t.py`,
here, and deleted its temporary TX and stimulus files at the end. No rule
broken that I know of.
