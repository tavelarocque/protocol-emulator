# Hidden test: CAN, the transmitting node

This folder is the examiner's side of round 2, Part B, for the protocol
`can`, PREREG2 Part B line 12: "CAN: a node that stuffs the bits, makes the
CRC and arbitrates, and a receiver that checks the CRC and acknowledges".
The programmer gets only the kit (`../../kits/can/`: `isa.md`, `pe_sim`,
`TASK.md`) and never sees this folder until the firmware is handed in. No
firmware for the chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal CAN transmitting node as a waveform and rx-word generator in `pe_sim`'s output format, with named faults. Not chip firmware, and it shares no code with `accept.py` |
| `selftest.py` | checks the judge: the interface, the sheet's example, the sheet's claim about free points, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `README.md` | this file |

## The judge's decoder

The repository's own chip-level CAN test judges with the CAN decoder
packaged with sigrok-cli 0.7.2 (libsigrokdecode 0.5.3), not with
`extra=True`, as `can:can_rx=rxd:nominal_bitrate=62500` with the
annotation rows `can=fields:warnings`. `accept.py` runs exactly that, on a
VCD at 10 MHz with one channel named `rxd`. It sets `SIGROKDECODE_DIR` to
the packaged folder, `/usr/share/libsigrokdecode/decoders`;
`CAN_DECODERS` in the environment overrides it (an empty value leaves
sigrok-cli's own search path). The decoder is unchanged, so there is no
`PORT.diff`.

Nothing is adjusted in what the decoder is handed: it reads the bus (the
chip's P0 output AND the scripted nodes' levels) cycle by cycle as it is.

What this decoder does and does not do, which shaped the sheet and the
judge:

- It does not check the CRC (`is_valid_crc` returns True). The judge
  recomputes every frame's CRC-15 and requires the decoder's "CRC-15
  sequence" annotation to equal it.
- It does not decode error or overload frames (both are `TODO`), so the
  sheet has no errors on the bus.
- It reads a data field after the DLC of every frame, remote frames too,
  so it cannot judge a remote frame with DLC above 0: the sheet sends data
  frames only.
- It warns on DLC above 8 in classic CAN and on base identifiers whose
  bits 10..4 are all 1 (ISO forbids those): the sheet excludes both.
- It resynchronises on every recessive-to-dominant edge and samples at
  70 %, and it handles a stuff bit after the last CRC bit (its
  `is_stuff_bit` still looks at the bit after the CRC's fifteenth); a fixed
  case has such a frame.

## Role chosen, and the part left out

The line names two parts: a transmitting node (stuffing, CRC,
arbitration) and a receiver (checking the CRC, acknowledging). In the
repository they are two programs on the chip's two threads (the README's
table gives "59 + 89" instructions), and the receiver uses the bit
sampler's v2.3 settings (prescaler, shift and hardware removal of stuff
bits), which `isa.md` says were added for it. The Part B kit runs one
thread, and `pe_sim` cannot configure the bit sampler at all (its `-help`
lists only thread configuration). So on the kit, a receiver would have to
follow stuff bits in firmware, which `isa.md` itself says "takes a run
counter, a field counter, the last level and a scratch register at once,
which is two more than a thread has", on the same thread that must also be
the transmitter, with arbitration readback, while the other node's frame
is on the bus. That is not something one thread of this document can be
asked to do honestly. The task is therefore the part the line names first,
the transmitting node, and the receiver (checking the CRC of the other
node's frames and acknowledging them) is left out. The sheet says so; on
this bus a scripted node C acknowledges every frame.

The transmitting part is attempted in full where it can be judged: base
and extended format data frames, DLC 0 to 8, dynamic stuffing including the
stuff bit after a CRC that ends in five equal bits, the CRC-15, the
delimiters, ACK slot and EOF, and arbitration against a real competing
node: reading the line at every recessive bit of the arbitration field
(SRR and IDE of extended frames included), letting go from the bit where
arbitration is lost, and finding the next free point by itself.

Narrowings, each stated in the sheet with its reason:

- **Single shot.** A chip frame that loses arbitration is not sent again;
  the chip reports the loss to the host (one RX word per frame, 1 sent, 0
  lost). This is the single-shot mode real CAN controllers offer. It is a
  narrowing of CAN's default automatic retransmission, made because a
  retry needs the lost frame's identifier and control bits kept on the
  chip (35 bits for an extended frame, beside the stuffing state), which
  would make the task about storage, not arbitration, and because the
  report gives the host what it needs to retry. Node B, scripted, does
  retransmit, so the chip meets the same competitor again.
- **Data frames only, DLC 0 to 8, no forbidden identifiers**: the decoder
  (above).
- **No errors, no error or overload frames, no resynchronisation**: every
  node keeps to one bit grid and nothing goes wrong, because scripted
  nodes cannot react to the chip. The chip therefore need not check the
  ACK slot (node C always acknowledges) and need not check the line
  outside the arbitration field.
- **+-2 cycles on every edge**, much stricter than ISO's clock tolerance:
  the nodes are scripted on a fixed grid. 2 cycles is 1.25 % of a bit.

## Clock, pins, schedule

- The README's protocol table row for CAN gives the role and the judge but
  no pins, clock or line rate. The bit rate, 62.5 kbit/s, is the decoder
  option the repository's test passes. The clock, 10 MHz (one cycle
  100 ns, 160 cycles a bit), is chosen here: 62.5 kbit/s is a round 160
  cycles at 10 MHz, and a slow clock keeps runs short. (A search of
  `test/test.py` for the decoder call printed, among its matches, a
  comment giving the repository test's clock as 10 MHz and its pin
  numbers; see "What was read".)
- One pin: P0, the bus line, open-drain (required, checked in
  `run_args.txt`). The chip writes 0 for dominant and 1 to release, and
  reads the line itself on the same pin, so its arbitration readback sees
  the real wired-AND of all nodes: with a separate RXD pin, a stimulus
  scripted in advance could not include the chip's own bits. P1 to P7 are
  unused and ignored; the stimulus holds them at 1.
- Bit slot s is cycles 2000 + 160 s to 2000 + 160 (s + 1). The first free
  point is slot 0. After every frame (SOF to the last EOF bit) come 3
  intermission bits, and the next free point is the slot after them.
- At every free point, the chip starts its next frame while it has one
  (each chip frame is tried once), and node B starts its next frame while
  it has one (node B retries). Of two, the one sending dominant at the
  first differing bit wins; the loser releases the line from that bit to
  the next free point. After the chip's frames run out, node B's remaining
  frames go on alone.
- Node B drives its bits exactly at slot starts: all of its frame if it
  wins, its bits up to the loss if it loses. Node C pulls the line low for
  the ACK slot of every frame that goes out. The stimulus is their AND on
  bit 0.
- The run is N = start of the last free point's slot + 2000 cycles.

## What the judge checks

For 9 fixed cases and 8 seeded random ones (the random ones alternate
small and large runs: 1 to 3 or 1 to 6 chip frames, 0 to 2 or 0 to 4
node B frames, node B's identifiers usually one or two bits from a chip
frame's, or the same base identifier in the other format), it:

1. computes the schedule and requires the decoder to decode the ideal bus
   (an ideal chip plus the stimulus) as exactly the frames that win, so the
   scripted nodes make a real CAN bus;
2. refuses a `run_args.txt` with any flag but `-config` and `-mode`, or
   without P0 open-drain;
3. runs the hand-in and requires P0's output to be released at cycle 0 and
   to have exactly the ideal edges, in order, each the same direction and
   within +-2 cycles of its ideal place counted from cycle 0. That checks,
   from the pins, every bit level and every stuff bit, the CRC bits, the
   delimiters and EOF, the SOF at every free point, letting go at the very
   bit where arbitration is lost (a dominant bit after it is an extra
   edge), staying off the line until the next free point and after the
   last frame, and that no error accumulates;
4. hands the bus to sigrok's decoder and requires its field and warning
   annotations to be exactly the wanted list, in order, with no warning:
   for each frame that goes out, SOF, identifier (and for extended frames
   the extension, full identifier, SRR, RB1), IDE, RB0, RTR, DLC, every
   data byte, the CRC-15 sequence (which must equal the judge's own
   CRC-15), the delimiters, "ACK slot: ACK" and EOF. The wanted list is
   written from ISO 11898-1's field order and the decoder's annotation
   texts, not taken from the decoder's output;
5. requires the RX words to be exactly one per chip frame, 1 or 0 as the
   schedule says, in order, nothing extra, each pushed between the start
   of its frame's SOF slot and the start of the next free point's slot.

It prints `RATE bytes=<data bytes of the chip's frames that went out>
cycles=<first to last change of the pins>` for the last passing case.

## What the judge does not check

- Where in a bit the chip samples the line. Only the consequence is
  checked: the edges it makes after reading it. Node B's level is stable
  across each whole slot, so any sampling instant inside the slot (after
  the input synchroniser's 2 cycles) reads the same bit.
- Behaviour after a bit error, a stuff error, a missing ACK, or bus-off:
  none happen.
- P1 to P7, the program's length, its clock divider, and what it does
  inside the TX FIFO.
- A sender whose clock differs from the chip's: everyone is on one grid.

## Validation (before any firmware existed)

`selftest.py 1 2 3` ran the judge end to end on stand-in hand-ins whose
`pe_sim` is a wrapper around `ideal_wave.py`. The ideal node is written
apart from the judge: it reads the TX words back into frames by the
sheet's rules, reads nodes B and C from the stimulus file, makes its own
CRC (a different formulation) and stuffing, decides arbitration by
reading the line at the sample point of each recessive arbitration bit,
and finds each free point by counting 11 recessive samples. Its passing
therefore also checks the judge's schedule, stimulus and words.

Result (`selftest_output.txt`): the ideal waveform passes on all three
seeds, and each of the 15 broken waveforms fails on all three seeds: one
data bit wrong (`wrong_bit`), the last CRC bit wrong (`bad_crc`), one stuff
bit left out (`no_stuff`), one edge 3 cycles late or early (`late_edge`,
`early_edge`), every bit 161 cycles (`drift`), going on after losing
arbitration (`no_backoff`), one dominant bit too many after losing
(`late_backoff`), starting the next frame one bit early (`early_free`),
sending a lost frame again (`retransmit`), pulling the ACK slot of its
own frame low (`ack_drive`), reporting a lost frame as sent (`rx_wrong`),
reporting it after its window (`rx_late`), one RX word too many
(`rx_extra`), and a stray dominant bit after the last frame
(`stray_pulse`). The sheet's interface examples, its 64-row example
table, its CRC and check value, its stimulus file, N and arbitration
example all agree with the judge; over 20,000 random frames the line is
never recessive for more than 5 bits before the ACK slot, as the sheet
says; the RATE line matches the ideal generator's output; bad
`run_args.txt` files are refused; and the real `pe_sim`, given two programs
that are not CAN firmware (one idle, one that pulls P0 low), runs every
case and every case fails cleanly.

## What was read

From the repository, at `origin/demo`: `flex/PREREG2.md`, `flex/PREREG.md`,
`flex/RESULTS.md`, `flex/RESULTS2.md`, the templates
`flex/census/ook/TASK.md`, `flex/census2/c2/TASK.md`,
`flex/census2/c2/hidden/accept.py`, the head of
`flex/census2/c2/hidden/README.md` and `selftest.py`, and
`flex/census2/can_fd/TASK.md` (round 2 Part A's CAN FD sheet, for
consistency with it: the bus as one open-drain pin and the host words
follow its pattern; its hidden test was not opened). File listings of
`flex/census/` and `flex/census2/` were filtered to leave out `.s` files
and hand-ins. `README.md`: the protocol table's header and the CAN row;
a search of it for "can" also printed two lines of its prose about the
CAN node ("CAN is a node. It sends, with bit stuffing, CRC and
arbitration done" and "CAN's own. It sends no error frames."). In
`test/test.py`, searches for the CAN test printed its matching lines,
among them comments naming the repository test's pins and 10 MHz clock,
a constant holding one frame's bit string, the identifiers and payloads
of the frames it sends and the start of its expected annotations; and
lines 2826 to 2836, the decoder call. None of those identifiers,
payloads, timings or pin numbers was used here (the one fixed case that
happened to share an identifier with them was changed before the final
self-test). `test/sigrok.py` was read in full, for how decoding is run;
its `can_frames` and `can_crc15` were not copied. Nothing under
`examples/`, `host/`, `bin/`, `hw/`, `src/`, `model/` or `fpga/`, and no
`.s`, `.hex` or firmware image, was opened. The kit's `isa.md` and
`pe_sim -help` were read. The decoder source read is
`/usr/share/libsigrokdecode/decoders/can/pd.py`.

## Feasibility, in the examiner's view

Feasible on one thread of the documented chip. The CRC register gives CAN's CRC-15 directly
("CAN (its 15-bit polynomial reversed, from zero, with the bytes shifted
most significant bit first)"), it takes the bit of every OUT, and the read
gives the CRC bit-reversed with the first bit to send lowest. Stuffing on
transmit needs a run count and the last level beside the bit and a field
count, which is tight with two scratch registers, but the repository's
transmitter does it as one program of 59 instructions (the README's row),
and Part A's blind CAN FD
programmer did the same and more (two bit rates, the stuff count, a
CRC-17) on one thread. What is new here is the readback: an open-drain pin
reads the line, so arbitration is one read per recessive bit and a branch,
and the free point after a loss can be found with a counted loop or a
timed wait. The single-shot rule removes the one part that might not fit,
keeping a lost extended frame's 35 bits for a retry.
