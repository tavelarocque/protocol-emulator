# Notes: I2C target firmware

## What I read
- TASK.md, in full, in two parts (lines 1 to 150, then 150 to 292).
- isa.md, in full, in four parts (1 to 180, 180 to 360, 360 to 530, 530 to 699).
- `pe_sim run i2c_target.s -help` (run 3 below).
- Nothing outside this folder. I did not look for the `model/`, `hw/` or
  `docs/` files isa.md mentions. As far as I know no rule was broken.

## Hand-in
- `i2c_target.s`: the program, 63 instructions (63 words from `pe_sim asm`).
- `run_args.txt`:
  `-config start=23,in_base=0,out_base=0,out_count=1,set_base=0,set_count=1,threshold=8,in_msb_first=1,out_msb_first=1 -mode 0=od -mode 1=in`
  `start=23` is the address of the `idle` label (the program does not begin
  at address 0; see the design). If the layout ever changes, that number
  must change with it.

## Design
Pins: P0 SDA open-drain, P1 SCL input (the chip never writes P1, so its
output bit stays 1). `in pins` reads from P0, `set pins` and `out pins` write
P0 only (count 1).

Timing facts used everywhere (all confirmed in run 5): a line change at
cycle t is seen by `wait` at t+2, and a pin write by the instruction in cycle
c shows as `pins c+1`. So an instruction placed right after `wait 0 pin 1`
changes SDA at f+4, inside the allowed f+3 to f+9. Every SDA change in the
program comes 1 or 2 instructions after a `wait 0 pin 1`, so it lands at f+4
(f+5 for the address ACK). Bits are sampled one cycle after `wait 1 pin 1`,
i.e. at the line's level of f+16, while SDA is stable (it moves at f+5 and
SCL falls at f+25).

Shift directions: `in_msb_first=1` so received bits assemble MSB first and
`push` gives the plain byte; `out_msb_first=1` so the byte goes out MSB
first. A TX word holds its byte in bits 7..0 and MSB-first OUT starts at bit
15, so each byte starts with `out null, 8`.

Flow:
- `idle`: `wait 0 pin 0` (SDA falls; the only SDA fall while idle is a START).
- `start`/`addr`: clear ISR, read 8 bits at SCL rising edges (`jmp !isrf`,
  threshold 8). Compare without a 7-bit constant (set only takes 5 bits):
  `mov osr, isr`, `out null, 8`, `out x, 5` vs `set y, 20` (10100), then
  `out x, 2` vs `set y, 3` (11). Either mismatch goes to `nack`.
- Match: at the ACK clock's fall `set pins, 0`, then `out x, 1` gives R/W and
  the ISR builds `0x0100 | R/W` (`in y,1` with y=3 gives the leading 1,
  `in null,7`, `in x,1`), pushed. `jmp x-- read [6]` branches on R/W; the
  delay makes the write path start after SCL has risen in the ACK clock.
- Write (`w_ack`): at the next fall release SDA. In the next clock (first
  bit of a byte, or a STOP / repeated START), take `mov x, pins` at the
  rising edge, shift the bit into the ISR, then `mov y, pins` 7 cycles later
  (sees the line at g+23, after the controller's g+22 SDA move, before SCL's
  g+25 fall). If x != y, SDA moved while SCL was high: go to `ss`. Else read
  the other 7 bits, push the byte, ACK it (`set pins, 0`, then
  `jmp w_ack [14]` to get past the ACK clock's rise), loop.
- Read (`read`): `pull` one word per byte, `out null, 8`, eight
  `out pins, 1` at successive falls, release SDA at the ACK clock's fall,
  sample the controller's bit. ACK: pull the next word (so exactly one word
  per byte sent). NACK: fall into `endchk`. The ISR is not cleared between
  ACK samples: every earlier bit in it was 0, so its value is the new bit.
- `endchk`: wait for g and SCL's rise, wait to g+25, `ss`: clear the ISR,
  sample SDA once: 0 means a repeated START (go to `start`, no word), 1 means
  STOP. On STOP, Y says whether the transfer was ours: Y != 0 gives
  `in null, 9` after the 1 already in the ISR, so `push` sends 0x0200, and
  falls into `idle`; Y = 0 goes straight to `idle`. In the read path Y is 3
  (left by the address compare); in the write path Y is the pins value
  (0xFE/0xFF); `nack` sets Y = 0.
- `nack`: `set y, 0` and jump into the read path's ACK-sample code (`rdack`)
  to sit out clock 8 with SDA released; its ISR value is then non-zero (the
  address byte is still in it), so it always falls into `endchk`.

Layout: read, endchk/ss, idle/start/address, write, nack. The STOP push
falls into `idle` and the address code falls into the write code, which
saves two jumps; the price is `start=23` in the config. The first version
I wrote was 64 words; I cut it to 63 with that layout, by dropping a
`mov isr, null` in the read path (reason above), and by replacing a
`wait 1 pin 1` in `w_ack` with delays on the two jumps into it.

Detecting STOP and repeated START uses the controller's fixed timing (SDA
moves at g+22, SCL falls at g+25) rather than a race between two waits. The
TASK says the timing is fixed, so I took that; a controller with other
timing could break the write path's two-sample test and the 8-cycle delay in
`endchk`.

## Test method
I wrote a throwaway Python helper in this folder (`gen_check.py`, deleted
before hand-in along with its generated stimulus and TX files) that builds a
run from a list of transfers exactly as TASK.md's controller timing
describes (it reproduced the example's stimulus lines), writes the TX words,
calls `pe_sim run` once with `run_args.txt`, and checks: every change of P0's
output is in some [f+3, f+9]; P0's output equals the expected bit from f+10
to the next fall +2 in every clock and is 1 everywhere else; P1's output is
always 1; the RX words equal the expected list. Random runs: 1 to 10
transfers, 60% to 0x53, the rest to other addresses including near misses
(0x52, 0x51, 0x57, 0x43, 0x13, 0x29), writes of 0 to 8 bytes, reads of 1 to
8, STOP or repeated START ends.

## pe_sim runs (46 in all)
1. `pe_sim asm`: assembled, 63 words (first version as written).
2. `pe_sim asm | wc -l`: 63 (same command line as 1; I counted it as a run).
3. `pe_sim run i2c_target.s -help`: flag list (config field names, -mode,
   -stimulus, -tx, -cycles, -inputs).
4. TASK.md's example via the helper: OK, RX 0x100, 0x10, 0x101, 0x200.
   Generated stimulus matched the example's first lines.
5. Example, raw output: ACK pulled at 415 (f=410), released 439 (f=435),
   data ACK 639, release 664 (g=660), read ACK 897, released 921 (bit 7 of
   0xC5), low at 971 for bit 5 (f=967), then 1046, 1071, 1096; rx 256 at
   420, 16 at 630, 257 at 902, 512 at 1173. Exactly the example's numbers.
6. to 30. Random seeds 1 to 25: all OK (mixes of writes, reads, probes,
   foreign addresses, STOPs and repeated STARTs, up to 30 RX words a run).
31. Edge run 1: writes of 0x00, 0xFF, 0x80 0x7F; read 0x00 0xFF; probe ended
   by Sr; 0x52 read and write; reads of 0xFF and 0x7F: OK.
32. Edge run 2: addresses 0x08, 0x77, 0x13; 8-byte read
   01 00 80 FE 55 AA FF 00; 8 bytes 0x00 and 8 bytes 0xFF written, each
   ended by Sr; 0x2A read; read 0x80 then Sr; write 0x01: OK.
33. Edge run 3: a lone probe of 0x53 (0x100, 0x200): OK.
34. Mutation check of the helper: added `[6]` to the data-ACK `set pins, 0`.
    Still OK, which is right: a delay comes after the write, so it moves
    nothing. My mutation was badly chosen, not a helper bug.
35. Mutation check, second try: `[6]` on the `wait 0 pin 1` before that
   ACK: the helper reported SDA changes at f+10 (645, 870, ...), so it does
   catch late edges. The mutated copy was deleted.
36. to 45. Random seeds 101 to 110: all OK.
46. `pe_sim asm | wc -l`: 63 words, final.

Mistakes found: none in the firmware during testing; the only miss was the
useless first mutation (run 34).

## Program length
63 instructions (one 64-word page, so no `set page` needed).

## Confusing or possibly wrong in isa.md
- `jmp` has no pin condition (PIO has `jmp pin`), so a branch on one pin
  costs an IN into the ISR then `mov x, isr`, or a `mov x, pins` that also
  carries every other pin. Not wrong, but it shaped most of the design.
- `set` takes only 5 bits, so there is no way to load the 7-bit address
  0x53; I compared it in two pieces through the OSR. Again a limitation, not
  an error.
- isa.md says, in the timeout_vector row and under `jmp`, that a wait
  timeout does not change PAGE; I did not use timeouts, so I did not test it.
- "A thread's own output, read back on a push-pull or open-drain pin, is
  never delayed" is a little unclear for open-drain with the output at 1:
  the read is then the external level, which I assumed (and the runs agree)
  goes through the 2-cycle synchroniser.
- The `pins` line semantics ("the value at the start of that cycle; a write
  in cycle c shows as pins c+1") was easy to misread, but the runs matched
  it exactly.
- I found nothing in isa.md that the simulator contradicted.
