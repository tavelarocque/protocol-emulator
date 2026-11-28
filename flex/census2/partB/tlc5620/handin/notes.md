# Notes: TLC5620 firmware

## What I read
- TASK.md, in full (170 lines).
- isa.md, in full, in four parts (lines 1-180, 180-360, 360-540, 540-699).
- `pe_sim run x.s -help` (run 1).
Nothing outside this folder was opened, listed or searched.

## Design
Pin roles, all push-pull:
- P0 CLK: side-set (`sideset_base=0`, `sideset_count=1`), so every instruction
  says the CLK level and the delay field keeps 3 bits (0 to 7).
- P1 DATA: `out pins, 1` (`out_base=1`, `out_count=1`), with `out_msb_first=1`
  and `threshold=16`.
- P2 LOAD, P3 LDAC: `set pins` (`set_base=2`, `set_count=2`): value bit 0 is
  LOAD, bit 1 is LDAC. 3 = both high, 2 = LOAD low, 1 = LDAC low.

The host word is shifted out MSB first: `out null, 4` drops bits 15..12,
`out y, 1` puts bit 11 (the update flag) in Y, and the next 11 `out pins, 1`
give bits 10..0, which are exactly A1 A0 RNG D7..D0 in wire order. So the host
word needs no rearranging.

Per bit: `out pins, 1 side 1 [4]` changes DATA and raises CLK in the same
cycle, then `jmp x-- bit side 0 [4]` drops CLK 5 cycles later. CLK period is
exactly 10 cycles (rise to rise and fall to fall), the minimum allowed. DATA
changes only at the rising edge, so it is stable for 5 cycles before each fall
and 5 after.

After the 11th fall at cycle f: LOAD low at f+5 for 3 cycles, then high. If Y
is 1, LDAC goes low 2 cycles after LOAD rises, for 3 cycles, then high. Then
back to `pull`, which stalls with side 0 (CLK low) when the FIFO is empty, so
after the last word the lines stay CLK low, LOAD and LDAC high.

Start-up: the first instruction `set pins, 3 side 0 [3]` drives CLK low in
cycle 1 (LOAD and LDAC stay high). The first write's first fall is at cycle 14
(13 cycles after the start-up fall, at least 10 needed).

Measured from the example (run 3): bits 0 1 1 1 0 1 0 0 1 0 1 on rises
9..109, falls 14..114, LOAD low 119-121, second write rises 128..228 with
bits 1 0 0 0 0 1 1 1 1 0 0, LOAD low 238-240, LDAC low 243-245, then idle
`fc` (CLK 0, DATA 0, LOAD 1, LDAC 1). Each write without update takes 119
cycles from its first rise to LOAD rising (124 to LDAC rising with an
update); the last rise of one write to the first rise of the next is 19
cycles without an update and 24 with one; all far inside the 1000-cycle
limits.

## Files handed in
- `tlc5620.s`: the program, 13 instructions.
- `run_args.txt`: `-config out_base=1,out_count=1,set_base=2,set_count=2,sideset_base=0,sideset_count=1,out_msb_first=1,threshold=16 -mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp`

## pe_sim runs (18 in total)
1. `run x.s -help`: printed the flag list (config fields, -cycles, -inputs,
   -mode, -stimulus, -tx).
2. `asm tlc5620.s`: 13 words (c603 8100 6184 6101 c08a 7801 0885 c402 c003
   00c1 c401 c003 0001). I decoded c603, 7801, 0885 by hand to confirm the
   side bit sits at the top of the delay field and the delays are right.
3. `run` on the TASK example (0x03A5, 0x0C3C), raw output read by hand: bits,
   LOAD and LDAC exactly as in the TASK example, timing as listed above.
4. Same example piped into a checker script I wrote (check.py, see below): OK.
5. to 16. Twelve cases through the checker, each with `-cycles 2000+2000*n`
   and the exact run_args: 16 x 0x0FFF; 0x0000; 0x0800; 0x07FF; 0x0FFF;
   0x0555 0x0AAA 0x0D55 0x02AA; random runs of 16, 16, 3, 7, 1 and 12 words.
   All OK.
17. Mutant with the LOAD pulse cut to 2 cycles: checker reported "LOAD pulse
   short" (shows the checker catches that).
18. Mutant with a 9-cycle CLK period: checker reported "clk edges too close"
   (shows the checker catches that).

The checker rebuilt per-cycle levels from the `pins` lines and tested every
rule in TASK.md: start-up fall by cycle 100 and before any rise, CLK fall and
rise spacing of 10 (start-up fall included), exactly 11 falls per write, DATA
equal at f-1 and f and equal to the expected bit, LOAD at least 1 cycle after
the 11th fall and low at least 3, CLK low and not rising while LOAD is low,
LOAD and LDAC never low together, exactly one LDAC pulse (at least 3 cycles,
after LOAD rises, high again by the next write's first rise) per update bit
and none otherwise, the three 1000-cycle limits, no edges after the last
write's end, and the final state. The checker, the test word files and the
two mutant programs were scratch files in this folder; I deleted them before
handing in so the folder holds only what TASK.md asks for.

## Mistakes found
None in the program; it passed on the first assembly. The mutants were
deliberate, to test the checker.

## Program length
13 instructions.

## Confusing or possibly wrong in isa.md
- Nothing I found to be wrong for this task; the simulator behaved as the
  document says (side-set at the top of the delay field, side-set applied
  during stalls so `pull` holds CLK low, `out_msb_first` taking from bit 15
  whatever `threshold` is, a write in cycle c showing as `pins c+1`).
- The start-up advice ("enable the thread before making the pin push-pull")
  cannot be followed under `pe_sim run`, where the modes are set from cycle 0,
  so a push-pull CLK is high for one cycle. TASK.md allows for this.
- isa.md refers to files I do not have (`model/isa.ml`, `model/firmware.ml`,
  `docs/info.md`, `hw/top.ml`), and says the model wins where it disagrees;
  I could only check the prose against pe_sim.
- The bit sampler section talks about 40 MHz and 50 MHz clocks while this
  task's chip runs at 10 MHz; not relevant here, but the clock is not fixed by
  the ISA.
- Small point: whether the one-cycle hold after a program-memory write (Host
  interface section) applies under `pe_sim run` is not said; in pe_sim the
  first instruction executed in cycle 0 (its write showed at `pins 1`).

## Rules
No rule broken that I know of. All reads, writes and runs stayed in this
folder. 18 pe_sim runs.
