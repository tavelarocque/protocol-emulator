# Hidden test: PJON over PJDL sender (census round 2, Part B, line 38)

This folder is the examiner's side of Part B for PREREG2's line 38, "PJON
over PJDL: sender". The programmer gets only the kit (`../../kits/pjon/`:
`isa.md`, `pe_sim`, `TASK.md`) and never sees this folder until the
firmware is handed in. No firmware for this protocol was written, not even
as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal PJON-over-PJDL sender as a waveform generator, in `pe_sim`'s output format, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the sheet's interface and example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `README.md` | this file |

## Role

A transmitter: the chip drives the PJDL line and the decoders decode it.
PREREG2's line names one part, the sender, and that part is attempted
whole. The repository's README describes its sender as working in "any of
PJDL's modes"; this task fixes mode 4 (data bit 26 us, padding bit 60 us).
Every device on one PJDL bus uses the same mode, so a mode-4 sender is a
complete sender; the repository's own chip-level test is judged in mode 4,
so the two programs remain comparable. Modes 1 to 3 are the part left out.
Synchronous acknowledgement is also left out: it needs the sender to read
the line after the frame, which is not what the line in PREREG2 asks for.

Clock 10 MHz (100 ns a cycle), so a data bit is 260 cycles and a padding
bit 600. The repository's README row gives no clock or pin; P0 and 10 MHz
were chosen here (at most 50 MHz, as the brief requires; the durations
divide the clock exactly). P0 push-pull; the judge requires `-mode 0=pp`.

## The host interface (in TASK.md)

Per packet: one word with the receiver ID (0 to 254) in bits 7..0 and the
payload length n (1 to 9) in bits 11..8; one word with the sender ID (1 to
254); then n words, one payload byte each in bits 7..0. All other bits 0.
The sheet's example, 35 to 7 with payload A5 3C, is 0x0223, 0x0007, 0x00A5,
0x003C. The count n is a fact about the payload, needed because the length
field comes before the payload and the 4-deep FIFO cannot hold a packet; the
firmware must turn it into the length field (n + 6) itself. The header byte
(fixed 0x02: local mode, sender ID present, no acknowledgement, CRC8, 8-bit
length), the length, the meta CRC8, the end CRC8, the frame initializer, the
synchronization pads, every edge and the gaps are the firmware's. The sheet
says "The host sends only the words defined above. All line coding, framing
and timing must be done by the firmware."

This is not the repository's host interface. Its chip-level test (seen
while finding the decoder) has the host send the receiver ID, the header
configuration, the length, the sender ID and the payload. Here the host
sends neither the header nor the length. The header value 0x02 is the same
flag choice that test makes; it was chosen here from PJON's specification
as the plainest packet that carries a sender ID, and the narrowing is
stated in the sheet. No payload, ID, stimulus or schedule of that test was
used: the sheet's example and the judge's cases are this examiner's own.

Narrowings, all stated in the sheet with reasons: mode 4 only; header 0x02
only; payload 1 to 9 bytes (packets of 7 to 15 bytes, the range PJON allows
with a CRC8); receiver IDs 0 to 254, sender IDs 1 to 254; 1 to 4 packets a
run. Limits stricter than the specification, stated as such: every edge
within +-2 cycles of its ideal place from its frame's first rise (the
specification gives durations without a tolerance); gaps of 1 to 5 ms
between frames, and the first frame 1 to 5 ms into the run (these replace
PJDL's listen-before-send, since nothing else is on the line and the chip
does not read it); P0 driven low by cycle 100.

## The decoders

The repository's chip-level test for this protocol (`test_pjon_pjdl` in
`test/test.py`) judges with `pjdl:data=data:mode=4,pjon`, reading the
`pjon` annotations, with `extra=True`. So the judge uses DECODERS_EXTRA
(`../../decoders_extra`, the libsigrokdecode that `test/extra_decoders.sh`
fetches, commit `5b72d88` of that copy), with `SIGROKDECODE_DIR` set to it
inside the script, under sigrok-cli 0.7.2. The folder is named by the
environment variable `PJON_DECODERS`, which overrides the default. Nothing
in the decoders was changed.

Both stacked decoders must agree with what was sent:

- `pjdl`: its frame annotations (row `frames`), one per frame, must be
  exactly `INIT` and the packet's bytes in hex, in order, nothing extra.
- `pjon`: its annotations must be exactly, per packet, `RX_ID r` (`BC` for
  0), `CFG - - - - - - tx_info -`, `LENGTH n+6 (PAYLOAD n)`,
  `META_CRC xx`, `TX_ID s`, `PAYLOAD ..`, `END_CRC xx` and the relation
  line `RX r - TX s - DATA ..`, and nothing else: any warning (a CRC
  mismatch, a suspicious length, a flag combination) is an extra
  annotation and fails the case.

## What the judge does

Seven fixed cases (the sheet's example; a zero payload; nine bytes of 0xFF
to receiver and sender 254; a broadcast; payload lengths 1 to 4 in one run;
lengths 5 to 8 in one run; alternating bit patterns) and eight seeded
random ones (1 to 4 packets, random IDs, 1 to 9 random bytes). Runs of
`-cycles` 50000 plus, per packet, 50000 and its frame's length, as the sheet
says. For each case:

- It builds the TX words itself from the interface, runs `RUN_DIR/pe_sim`
  on `RUN_DIR/pjon.s` with `RUN_DIR/run_args.txt` (one line, `-config` and
  `-mode` only, `-mode 0=pp` required; anything else is a setup failure).
- **Decoder check.** P0's printed changes, exactly as printed, the
  start-up high level included, become a VCD at 10 MHz, and sigrok-cli
  runs both decoders on it, as above.
- **Waveform check**, for what the decoders do not hold to (PJDL's decoder
  allows 10 percent or 1.5 us on every duration and resynchronises on every
  pad): P0 driven low by cycle 100; the first rise between cycles 10000 and
  50000; transitions grouped into bursts (more than 4000 cycles of silence
  splits them; the longest still time inside a frame is 2680), one burst per
  packet; every transition within +-2 cycles of its ideal place counted from
  its burst's first rise, and exactly the right number of them (so a final
  data bit 1 falls on time); gaps from a frame's end to the next rise of
  10000 to 50000 cycles; P0 low at the end of the run with enough silence
  after the last frame to see it.
- `RATE bytes=<payload bytes> cycles=<P0's first change to its last>` for
  the last passing case. As in round 1, the first change is the fall from
  the reset level, so the span includes the wait before the first frame
  and every gap.

### Adjustments made to what the decoders are handed

None. The capture is P0's changes exactly as `pe_sim` prints them, one
sample a cycle. The start-up high level of a push-pull pin (a few cycles)
is in it; the PJDL decoder starts by waiting for the line to be low, so it
ignores it, and the waveform check limits it to 100 cycles.

## What the judge does not check

- The line as a bus: nothing else drives it, the chip's medium access
  (listening before it sends) is replaced by the fixed gap rule, and no
  collision or acknowledgement is tested.
- Words that break the interface: the judge never sends them.
- Anything between transitions: the levels are fully fixed by the
  transitions in this simulator.
- `run_args.txt` may hold configuration constants (`clkdiv`, `crc_poly`,
  `crc_init`, `out_msb_first` and so on). That is the chip's hardware, not
  the instruction set; read the configuration line with `notes.md` when
  hand-ins are compared. In particular `crc_poly=0x97` with `crc_init=0`
  makes the chip's CRC register compute PJON's CRC8 directly, which the
  sheet neither says nor forbids.
- The judge runs `RUN_DIR/pe_sim`, whatever it is.
- A slow host is never provoked: the simulator refills the FIFO at once.

## Validation

    python3 -B selftest.py 1 2 3

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`).

- Interface and example: `tx_words` gives exactly the words printed in the
  sheet, and the generator reads them back into the same packets with its
  own parser; the example's 8 bytes, its 13 tabulated transitions, its 50
  transitions in all, its length of 26100 cycles and the positions quoted
  after the table equal the judge's ideal; the generator's edges, built a
  different way (a time cursor over runs), equal it too; the sheet's CRC8
  check value 0xC2 is what the judge's CRC8 and the generator's (written as
  the chip's CRC register runs) give.
- Waveforms: 35 waveforms on 3 seeds, 105 verdicts, all as expected. The 7
  that must pass do: the ideal; every edge 2 cycles off (the limit); first
  frame at cycle 10000 and at 50000; gaps of exactly 10000 and 50000; P0
  driven low at cycle 100. The 28 broken ones all fail: one payload bit
  flipped, bytes most significant bit first, the meta CRC wrong, the end
  CRC wrong, the end CRC without the meta CRC byte, the length field n
  instead of n + 6, header 0x00 with no sender ID, initializers of 2 and 4
  pads, no pad before the first byte, one edge 3 cycles late, one 3 early,
  data bits of 27 and 25 us, padding bits of 59 and 62 us, first frame at
  9999 and 50001, gaps of 9999 and 50001, P0 low only at cycle 101, P0
  never driven low before the first frame, a one-cycle pulse after the last
  frame and one in a gap, a frame missing, a frame repeated, the whole line
  inverted, the line left high after the last frame. The decoder check
  alone catches every coding and content fault (and 25 and 27 us bits); the
  timing faults it allows (edges 3 cycles off, 59 and 62 us pads, starts,
  gaps, glitches) are caught by the waveform check, as intended. The gap and
  gap-glitch faults fail only the cases with more than one packet (7 of 15
  on seed 1), which is enough.
- RATE: for the ideal waveform the line equals the figure from the
  generator's own edges on every seed (seed 1: `RATE bytes=16 cycles=157437`).
- Hand-in rules: twelve `run_args.txt` files; the two good ones are
  accepted, the ten bad ones (no `-mode 0=pp`, `-mode 0=od`, `-tx`, `-t`,
  `-cycles`, `-inputs`, `-stimulus`, an ambiguous `-c`, two lines, a flag
  with no value) are setup failures.
- The real simulator: the kit's `pe_sim` with a one-instruction program
  that loops on itself and never writes P0 (not PJON firmware; written in a
  temporary folder and removed). The simulator accepted the command line
  and the word files, and all 15 cases failed cleanly, with no RATE line.

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes. Every
duration is a multiple of 2 us, so a clock divider of 20 makes a data bit
13 ticks and a padding bit 30, short enough for the delay field. The
chip's CRC register, by the rule `isa.md` states (compare the bit with bit
0, shift right, add the polynomial), with polynomial 0x97 from 0 and the
bits shifted out least significant first, is PJON's CRC8 exactly, and the
line is least significant bit first too. The meta CRC is read from it (a
read freezes it); because a reflected CRC from 0 with no final inversion
gives 0 over a message followed by its own CRC, restarting the register
after the meta CRC and feeding it the sender ID and payload gives the end
CRC. The length n + 6 needs arithmetic the chip has only as decrements, but
two counted loops on X and Y do it. The care needed is that every `out`,
also one used to take a word apart, feeds the CRC register, and that the
tick counts of the paths are equal.
