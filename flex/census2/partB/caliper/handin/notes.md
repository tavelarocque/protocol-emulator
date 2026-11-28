# Notes: caliper data port firmware

## What I read

- `TASK.md`, in full (166 lines, one read).
- `isa.md`, in full, in four parts (lines 1 to 180, 180 to 360, 360 to 530, 530 to 699).
- `./pe_sim run x.s -help` output (counted as run 1 below).
- Nothing outside this folder. My first command was `ls -la` of this folder; its output includes the usual `..` line for the parent directory. I did not look into it.

## Design

Configuration (in `run_args.txt`): `clkdiv=25`, side-set of 1 bit on P0 (CLK), `out pins` 1 pin at P1 (DATA), `threshold=16`, `timeout=39368`, `timeout_vector=0`, `start=0`; P0 and P1 push-pull.

With `clkdiv` 25 one tick is 25 cycles (500 ns). Every edge the sheet asks for is a multiple of 25 cycles from the packet's first fall (650 = 26 x 25, 325 = 13 x 25, 1,000,000 = 40,000 x 25), so with every instruction's length counted in ticks the edges land exactly on their places and no error can add up. A bit is 26 ticks: CLK low for 13, high for 13. DATA is written by `out pins, 1` 5 ticks (125 cycles) after the fall, the middle of the allowed 25 to 225 cycle window. CLK is driven only by side-set, and every instruction outside the low halves says `side 1`, which writes the level the pin already has, so CLK never moves outside a packet.

Before each packet the thread prepares both halves of the 24 bits. It pulls the magnitude and keeps it in Y. It pulls the flags word and builds bits 16 to 23 in the ISR (which shifts right by default, new bits at the top): 4 zeros, the sign (`out x, 1` then `in x, 1`), 2 zeros, the unit, then 8 more zeros so that exactly 16 bits have gone in and the first one sits at bit 0. Then `mov osr, y` and X = 15.

The packet is two copies of the same 4-instruction bit loop. The first sends 16 magnitude bits from the OSR. In the high half of bit 15, the exit path (`mov osr, isr`, `set x, 7`, same 5 ticks as the loop's back jump) loads the upper byte, and the second loop sends bits 16 to 23. In each loop `jmp !x` sits at the rise (tick 13) and `jmp x--` (always taken there) closes the loop, so the exit decision is made in the high half and the next fall still comes exactly on tick 26.

After bit 23 rises, the thread runs `wait 0 pin 0 timeout`. P0 is the thread's own CLK output, high and read back undelayed, so the wait never succeeds; it times out after the `timeout` register's ticks and jumps to `timeout_vector` = 0, the prep code, which starts the next reading. When the words run out, the first `pull` stalls forever (with `side 1`, so CLK stays high and nothing moves).

Tick budget from a packet's first fall (tick 0): bit 23 starts at 598, its `jmp !x gap` runs at 611 for 8 ticks, the wait runs at 619 and lasts T + 1 ticks, the 12 prep instructions take 12 ticks, so the next fall is at 632 + T ticks. T = 39,368 gives 40,000 ticks = 1,000,000 cycles. Measured: exactly 1,000,000. The first fall is at cycle 301 (12 prep ticks plus the one-cycle display offset), well before 1,000,000, and neither line moves before it.

Program length: 23 instructions (one page, no page handling needed).

## pe_sim runs (8 in total)

1. `run x.s -help`: the run flags and config field names. Confirmed `-config` takes the field names of the configuration table.
2. `asm caliper.s`: assembled to 23 words. I checked several encodings by hand (`nop side 0 [4]` = 0xE800, `out pins,1 side 0 [7]` = 0x6E01, `jmp !x loexit side 1 [7]` = 0x1E50 with loexit at 16, `wait 0 pin 0 timeout side 1` = 0x3010); all as expected.
3. `run` with the sheet's example, 0x09EC, 0x0001, 0x09A5, 0x0002, 2,110,000 cycles. Checked with my own decoder/timing checker (`check.py`, written in this folder, deleted before hand-in): packets `-25.40mm` and `1.2345in`, first fall 301, spacing 1,000,000, all falls at 650k and rises at 650k + 325 exactly, DATA changes only at 125 cycles after a fall, the edge sequence matches the sheet's description (DATA falls in bit 0, rises in bit 2, ...). PASS.
4. `run` with 6 readings (0xFFFF/3, 0/1, 0/0, 0x5555/2, 0xAAAA/1, 0x8001/3), 6,150,000 cycles: decoded `-32.7675in`, `-0.00mm`, `0.00mm`, `10.9225in`, `-436.90mm`, `-16.3845in`, all correct, spacings all 1,000,000, nothing after the last packet. PASS.
5. `run` with 1 reading (0/0), 1,100,000 cycles: one packet, last event at 15,576, PASS.
6. to 8. `run` with three random runs (seeds 1, 2, 3: 2, 1 and 2 readings, cycles per the sheet's formula): all PASS.

The checker tested: edge counts, every CLK edge within 2 cycles of its place from the packet's first fall, packet spacing in 990,000 to 1,010,000, first fall no later than 1,000,000, every DATA change inside fall + 25 to rise - 100, at most one per low half, DATA stable at the rises, decoded 24-bit value equal to the expected one, no push to RX, and no other pins changing.

## Mistakes found

None found in testing; the first program passed every check, and the measured spacing matched the tick budget worked out above, which also confirms my reading of the wait timeout (a wait that times out takes T + 1 ticks before the vector's instruction).

## Confusing or possibly wrong in isa.md

- The timeout's total length is stated a little indirectly ("stalls for T cycles at most, and if the pin is still wrong, jumps on the cycle after"). I read it as T + 1 ticks for the wait, then the vector's instruction; the simulator agreed.
- It is not said explicitly that a wait with `timeout` counts its budget in ticks under `clkdiv`; it is said in the `clkdiv` row ("delays and wait timeouts count in ticks"), which is easy to miss, and it is what makes a single wait able to cover 20 ms here.
- The bit sampler section mixes 40 MHz and 50 MHz clocks; harmless here, but the chip in TASK.md runs at 50 MHz.
- `isa.md` cites files not supplied (`model/isa.ml`, `model/firmware.ml`, `sim/test_ethernet_rx.ml`, `docs/info.md`, `hw/top.ml`); the UART example is described but its code is not shown, so there is no worked side-set plus delay-loop example to copy.
- Nothing I tested contradicted the document.
