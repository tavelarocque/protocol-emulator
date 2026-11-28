# Notes: CAN transmitter firmware for the protocol emulator

## What I read
- TASK.md, in full, in three parts (lines 1-130, 130-260, 260-378).
- isa.md, in full, in four parts (lines 1-175, 175-350, 350-530, 530-700).
- Nothing outside this folder.

## pe_sim runs
(numbered; every invocation of pe_sim counts, including asm and -help)

1. `pe_sim run x.s -help`: flag list (config field names, -cycles, -inputs, -mode, -stimulus, -tx).
2. `pe_sim asm t/t1.s`: assembled a small semantics test (checked the encodings print).
3. `pe_sim run t/t1.s ...`: semantics test. Showed: an instruction at cycle c shows in `pins` at c+1;
   `mov pins, x` with out_base=1,out_count=7 writes P1..P7 only; `in pins,4` with in_base=0 puts P0 in
   bit 0 of the value; `push` with an empty ISR pushes 0; six pushes in a row did not stall, so the
   simulator's host drains the RX FIFO; a stimulus change at cycle 100 was seen by a `wait` at cycle 103
   (wait ran on odd cycles; consistent with the 2-cycle synchroniser), and with timeout=0 the vector's
   first instruction ran in the next cycle (104); `mov x, pins` reads input pins P4..P7 as 1.
4. `pe_sim asm can.s`: first full program assembles (211 words with page padding).
5. Example frame of TASK.md alone (id 0x0A5, DLC 2): every P0 change exact, rx 1 at 10642. OK.
6. TASK.md arbitration example (lose to B's 0x0A4, then the extended frame 0x12345678): the loss and
   the free point were right, but the extended frame was garbage. Mistake: after a loss the lost frame's
   unread words (its data words, and IDlo when lost in the first extended segment) stayed in the TX
   FIFO and were taken as the next control word. Fixed by draining them in LOST (balanced loop).
7. Same test after the fix: all right except the CRC delimiter edge was 1 cycle early (23759 for
   23760). Mistake in my cycle count: the delimiter's `set pins` must run at P+160, not P+159.
8. Random scenario seed 24 (6 chip frames, 2 B frames, two losses): all exact, rx right.
9-11. Seeds 26, 37, 19 (losses in a row, base and extended, DLC 0 to 8): all exact.
12. Targeted scenario A: chip loses at SRR (extended vs base with the same base ID), at ID0 of an
    extended frame (last bit of the IDlo segment), at ID0 of a base frame (last bit of the first
    segment), wins at RTR against an extended frame with its base ID, then loses inside IDlo. All exact.
13. Targeted scenario S: heavy stuffing in the arbitration field (ID 0, ID 0x3E0, data 00/FF). All exact.
14-16. Three scenarios built by a search over random frames so that every kind of segment end (first
    segment, W1, IDlo, CTL, a 16-bit data word, a lone last byte, the CRC) occurs both followed and not
    followed by a stuff bit, at both levels (the two impossible cases excepted). All exact.
17-20. Seeds 25, 30, 35, 10 (several losses each): all exact.
21-25. Seeds 74, 118, 90, 87, 28 (28: B keeps sending after the chip's last frame): all exact.
26-27. Targeted loss scenarios L1, L2: losses in W1 with DLC 8 and DLC 0 (drain IDlo + 4 words, IDlo only), in IDlo with DLC 7, at ID0 of a base frame with DLC 8, at the first ID bit (ID10 just after SOF), at SRR with DLC 1, base DLC 1 and DLC 0 losses, each followed by frames that must come out right. All exact.
28-31. Seeds 41, 52, 63, 77: all exact.
32. `pe_sim asm can.s`: final image is 234 words (197 instructions plus the nops `.align` puts at
    the ends of pages 0 to 2).

32 pe_sim runs in all. Every scenario after run 7 matched the ideal waveform exactly (worst offset 0
cycles) and every rx word was right and inside its window.

## How I tested
I wrote a small independent reference in Python (in a scratch folder `t/` here, deleted before hand-in
so that only the three requested files remain): it builds each frame from the host words' meaning
(CRC-15 by the shift-register rule of TASK.md, stuffing, the 10 recessive tail bits), plays the free
points, arbitration (first differing stuffed bit, loser releases from that bit on, B retries, chip is
single shot), writes the TX words and the B+C stimulus, and lists the ideal P0 changes and the rx words
with their windows. A checker compared every P0 change in pe_sim's output (+-2 allowed, but I looked at
the exact offset) and the rx words. The reference reproduces TASK.md's numbers: CRC 0x1659 and the
64-bit example frame bit for bit, CRC("123456789") = 0x059E, B's 54-bit frame, the 11120 free point,
and the example's stimulus and N = 14720.

## Design
Configuration (run_args.txt): out_msb_first=1 (OUT takes bits from the top), in_msb_first=0 (ISR shifts
right, so OSR and ISR shift opposite ways, which is what the CRC reversal needs), threshold=16,
out_base=1/out_count=7 (`mov pins` writes P1..P7 only), set_base=0/set_count=1 (`set pins` writes P0
only), in_base=0, timeout=0 with timeout_vector=192 (the loss handler), crc_poly=0x4CD1 (0x4599
reversed in 15 bits), crc_init=0, crc_in=0 (the CRC follows OUT), start=128. P0 open drain, P1..P7
push-pull (used as storage; the test ignores them).

Every bit costs exactly 160 cycles from one `set pins` to the next; all paths are balanced with delay
fields and short X loops, so nothing drifts.

Who holds what while a frame is on the line:
- OSR: the current segment's bits, MSB first. Each data bit is taken with `out x, 1`, so the hardware
  CRC sees exactly the frame bits; stuff bits are written with `set pins` and never reach the CRC.
- ISR shift count: the segment counter. A segment of n bits starts with the count at 17-n; after each
  bit `jmp !isrf` says whether the segment goes on (then `in null, 1`).
- Y: the stuffing run counter (3 after a level change or a stuff bit, `jmp y--` on each equal bit; when
  it falls through the run is 5 and the next slot is a stuff bit of the opposite level).
- PC: the level of the last bit sent, as two copies of the bit loop (L0, L1).
- P1..P4 (output register): R, data bytes not yet loaded (DLC at first); P5..P6: the phase
  (0 data or CRC next, 1 frame over, 2 CTL next, 3 IDlo next). Read back with `in pins`, written with
  `mov pins, x`.

Segments: base frame: [ID word after skipping 4 bits: SOF + ID10..0, 12 bits] [CTL 7 bits] [data words
of 16 bits, or 8 for a lone last byte] [CRC 15]. Extended: [W1 = SOF ID28..18 SRR IDE ID17 ID16, built
in the ISR before SOF, 16 bits] [IDlo word, 16] [CTL] [data] [CRC]. The CTL segment (000 then DLC) is
built from P0..P4 in the ISR. Skips by OUT happen only before the CRC is restarted with `mov crc, null`
just before SOF, or after the CRC has been read.

When a segment ends the handler runs inside the slack of the bit's own slot (from 10 cycles after the
slot start), dispatches on the phase, loads the next segment and presets the count. It then learns the
level of the last bit by `in pins, 1` into the freshly cleared ISR (counted into the preset) and jumps
into L0 or L1. Reading P0 is safe there because a 1 that was overridden would already have been caught
by the arbitration check. The CRC: `mov osr, crc` gives the register with the first bit to send in
bit 0; 16 rounds of `out x,1 / in x,1` reverse it into the ISR (whose count ends the loop), and the
reversed word is sent as a 15-bit segment; the junk 16th bit is simply never sent.

Arbitration: every bit sent as 1 (data or stuff) is followed by `wait 1 pin 0 timeout` with timeout 0.
If the line is 0 the thread jumps to the loss handler with the line already released. The handler pushes
0x0000, throws away the lost frame's words still in the TX FIFO (IDlo if lost in W1, then ceil(R/2) data
words, in a loop balanced to a fixed length), clears P1..P7 so that `mov x, pins` reads just the line,
and samples once a slot. Six recessive samples in a row can only be the ACK delimiter and EOF1..5 of
the winner's frame (before the ACK slot the line is never recessive more than 5 slots), so the free point
is exactly 6 slots later. A won frame ends with the CRC delimiter `set pins, 1`, a push of 0x0001, and
the next SOF 13 slots after the delimiter. The next frame's set-up (pull the control word, write R and
phase, build the first segment, restart the CRC) takes a fixed 31 cycles for both formats, and a pull
that finds the FIFO empty (no frames left) stalls for ever with the line released.

Pages: the bit loop, the dispatch and the data/odd-byte handlers are page 0; CTL, IDlo, CRC and the end
of frame are page 1; start, the long delay and the next-frame set-up are page 2; the loss handler is
page 3. Cross-page moves are `set page, n` then `jmp`.

One deviation from a literal reading of TASK.md: the chip reads the line for arbitration 4 cycles after
the slot start (the `wait` runs at P+5, which sees the line as it was 2 cycles earlier), not at the
112-cycle sample point. Since every node changes the line only at slot starts, the value read is the
same; doing it early leaves the rest of the slot for the segment handlers.

## Mistakes found
- Run 6: after a lost frame its unread words stayed in the TX FIFO and were read as the next control
  word. Fixed by draining them in the loss handler.
- Run 7: the CRC delimiter's rising edge was one cycle early (I had put its `set pins` at P+159 instead
  of P+160). Fixed.

## Program length
197 instructions (234 words in the image, counting the alignment nops between pages).

## What was confusing or looks wrong in isa.md
- The CRC register takes a bit from every OUT, including `out null` used only to skip bits, so a skip in
  the middle of a frame corrupts the CRC. isa.md says it ("every OUT the thread executes"), but it is easy
  to miss and is the main constraint on how a frame can be laid out. With `crc_in` the same is true of
  every IN.
- Threshold is shared by the OSR and the ISR, so `!osre` and `!isrf` cannot count different lengths.
- `jmp` has no pin condition; branching on a pin needs `in pins` into the ISR (then `mov x, isr`) or a
  `wait ... timeout` to the single per-thread vector. Reading `pins` returns all eight pins, and input
  pins read 1, so `mov x, pins` is only a clean test of P0 when P1..P7 are driven 0.
- isa.md v2.3's history says a CAN transmitter needs the sampler's shift, and that stuffing in firmware
  takes more registers than a thread has; that is about a receiver. A transmitter fits in one thread
  without the bit sampler (which `pe_sim run` cannot configure anyway: none of its settings are in
  `-config`).
- The `wait ... timeout` text says with T = 0 it jumps "at once"; in practice the wait uses its own cycle
  and the vector's first instruction runs in the next one (run 3). That is consistent with "jumps on the
  cycle after" but "at once" reads as if it took no cycle.
- `pe_sim run -help` does not say that the RX FIFO is drained by the simulated host; run 3 showed it is.
- Nothing I found contradicted the documented behaviour.

No rule was broken: I read and wrote only inside this folder.
