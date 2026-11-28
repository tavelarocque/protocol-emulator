# Notes: HDMI-CEC initiator on the protocol emulator

## What I read

- `TASK.md`, in full, in two parts (lines 1 to 130, then 130 to the end).
- `isa.md`, in full, in four parts (1 to 180, 180 to 360, 360 to 530, 530 to the end).
- Nothing else. I did not open, list or search anything outside this folder.
  The only directory listing was `ls -la` of this folder itself, plus `file pe_sim`
  and `wc -l` on the two documents.

## Design

The key observation: every time in the sheet (150,000, 37,000, 8,000, 24,000,
15,000, 9,000, 6,000, 18,000, 168,000 cycles) is a multiple of 1,000 cycles.
So the thread runs with `clkdiv=1000`: one tick is 0.1 ms, and every edge is
placed by counting ticks (one per instruction plus its delay field). The
divider makes each instruction cost a whole tick, so timing is fully
visible in the source and nothing drifts: each edge lands exactly one cycle
after its place (the write of the instruction running in cycle c shows at
c + 1), well inside the +-200 window.

Configuration (`run_args.txt`): `clkdiv=1000, out_msb_first=1, threshold=16,
out_base=0, out_count=1, set_base=0, set_count=1, in_base=0`, `-mode 0=od`.

Registers:
- X: number of blocks of the message still to come after the current one.
- Y: the broadcast flag (1 directed, 0 broadcast), used as scratch inside the ACK bit
  and restored there.
- OSR: the byte. MSB first with threshold 16: after `pull`, `out null, 8` skips
  the 8 zero bits, and `jmp !osre` loops over the 8 information bits, so no
  bit counter register is needed.
- ISR: holds n briefly in the prologue, then the ACK bit and the RX word.

Bit coding: `set pins, 0` at the fall; at tick 6 `out pins, 1` writes the data
bit (a 1 releases the line, a 0 keeps it low); at tick 15 `set pins, 1`
releases it; the loop jump is at tick 23. EOM is the same with a branch on
X = 0 instead of `out`. ACK: low for 6 ticks, released, `in pins, 1` at tick 10
(1.0 ms after the fall, inside the follower's 0.85 to 1.25 ms window).

ACK interpretation: branch on the flag, then on the read level. Broadcast:
push the raw bit (1 = line high = accepted). Directed: push 1 if the line was
low (`set y,1; in y,16; push`) and 0 otherwise (`in null,16; push`). All four
paths are padded with delays to reach `ok` at tick 18 or `fail` at tick 19.

Message prologue (15 ticks): pull n into the ISR, pull the header, copy it to
Y, shift out the low nibble into X, restore the header into the OSR, compare
with 15 (`jmp x!=y`), set the flag (both branches 3 ticks), X = n, clear the
ISR, skip 8 bits, `jmp x--` to make X = n - 1.

End of message (accepted last block, X = 0, or a failed block, X = blocks not
sent): one loop of exactly 5 ticks per iteration that pulls and drops a word
while X is not 0 and idles otherwise, so its length does not depend on how many
words are dropped. With Y = 30 it runs 31 times, ending at tick 177 after the
last ACK's fall, and falls straight into the prologue so the next start bit
falls at tick 192 = 24 + 168. At reset the same loop with Y = 25 (X = 0) is the
initial wait, so the first start bit falls at tick 150. After the last message
the prologue's `pull` stalls forever with P0 released.

The RX FIFO: I worried that the simulator might not drain it and a 5th push
would stall; run 5 (16 pushes in one message) showed it is drained.

## Program length

63 instructions (one page, so no PAGE handling).

## pe_sim runs (16 invocations)

1. `pe_sim run x.s -help`: printed the flag list (no program run).
2. `pe_sim asm cec.s | wc -l`: 63 words, assembled first time.
3. `pe_sim asm cec.s | head -3`: first words c919, 0044, 8100.
4. The TASK.md example (0x40, 0x36, both acknowledged), stimulus identical to the
   one in TASK.md: PASS, 42 edges, every edge 1 cycle after its place, rx 1, 1.
5. One directed message of 16 blocks, all accepted: PASS, 322 edges, 16 words of 1.
6. Four messages: poll 0x3B unanswered, 0x50 7A 55 AA 01 failing at block 2,
   broadcast 0x4F of 4 blocks accepted, broadcast 0x0F 0x36 failing at block 1:
   PASS, rx 0 / 1 1 0 / 1 1 1 1 / 1 0 as the sheet says.
7. Directed 16 blocks failing at the header (15 words dropped), broadcast poll 0xFF,
   broadcast 16 blocks of 0x00 failing at the last block, directed 3 blocks failing
   at the last: PASS.
8. to 15. Eight random runs (1 to 4 messages, 1 to 16 random blocks, about 40%
   broadcast, a third with a random failing block): all PASS, worst edge error 1 cycle.
16. The example run to 3,000,000 cycles: no pin change after the last ACK's rise at
   657,001, so P0 stays released when the words run out; last rx at 667,000.

Runs 4 to 15 went through a small Python helper I wrote in this folder
(`check.py`): it built the TX file and the follower's stimulus file from the
rules in TASK.md, ran pe_sim once with `run_args.txt`, and compared every P0
edge (count, level, place within +-200) and the RX words with what the sheet
requires. I deleted it and its temporary files before handing in, so the
folder holds only what TASK.md asks for. Every check passed the first time; I
found no bugs in the program during testing.

## Mistakes I made

- In the first draft the drop/wait loop ended with a `jmp msg`, which would
  have cost one extra tick and put every later message 1,000 cycles late. I saw
  it before running anything and moved the loop so it falls into the prologue
  (and the reset wait now falls into the same loop).
- One comment in `cec.s` says the prologue "ends with the start bit's fall";
  strictly it ends just before it. Harmless.

## Things in isa.md that were confusing or that look wrong

- `push` after a write of the ISR: the text says `mov isr, x` then `push` "sends 0".
  I read that as pushing the word 0, but I avoided relying on it and used
  `in null, 16` then `push` instead.
- The relation between `threshold`, `out_msb_first` and a host word with fewer
  than 16 bits takes some care: with MSB first, bits always come from bit 15,
  so an 8-bit byte in bits 7..0 needs `out null, 8` first and a threshold of 16
  for `!osre` to count the 8 data bits. The document does say this, but only
  in one sentence under `out`.
- `jmp x--` decrements even when it falls through, so X wraps to 0xFFFF; the
  document states it, but it is easy to miss when a loop counter is reused.
- The side-set paragraph says side-set is applied in cycles where the
  instruction stalls but not delay cycles; I did not use side-set, so I could
  not check it.
- With `clkdiv`, "its first tick is the first cycle it is enabled" was the one
  thing I had to confirm by simulation (run 4): the first instruction runs at
  cycle 0 and the edges land at place + 1.
- Nothing I tested contradicted isa.md.

## Rules

I broke none that I know of. 16 pe_sim invocations, well under 80. No em-dashes.
