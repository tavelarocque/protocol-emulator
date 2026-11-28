# Hidden test: DMX512 transmitter (round 2, Part B)

This folder is the examiner's side of round 2, Part B, for PREREG2's line
14, "DMX512: transmitter" (census folder name `dmx512`). The programmer gets
only the kit (`../../kits/dmx512/`: `isa.md`, `pe_sim`, `TASK.md`) and never
sees this folder until the firmware is handed in. No firmware for the chip
was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal DMX512 transmitter as a waveform generator, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the sheet's example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

The judge uses sigrok-cli 0.7.2's packaged `dmx512` decoder, because the
repository's own chip-level test (`test_dmx512` in `test/test.py`) uses the
packaged decoders, not `extra=True`. `DMX512_DECODERS` in the environment,
if set, names a folder to use as `SIGROKDECODE_DIR` instead; unset, the
judge removes any `SIGROKDECODE_DIR` so the packaged decoder is used.
Nothing in the decoder was changed.

## Role: transmitter

The role is the line's: the chip is a DMX512 controller's output, driving
the data input of an EIA-485 line driver. One thread does the whole role;
nothing is left out. Protocol facts are from ANSI E1.11 (DMX512-A):
250 kbit/s (4 us a bit), line idle at mark (high); a packet is a BREAK
(low, transmitted at least 92 us), a MARK AFTER BREAK (at least 12 us),
then a start code and up to 512 data slots; a slot is one start bit, 8
data bits least significant bit first and two stop bits, no parity; mark
time between slots and mark before break from 0 to under 1 s; BREAK to
BREAK at least 1204 us.

## Clock, pins, limits

- Core clock 50 MHz, one cycle 20 ns, so a bit is 200 cycles and a slot
  2200. The README's table row for DMX512 gives the role (transmitter) but
  no pin, clock or rate; 50 MHz is the brief's ceiling and the clock most
  round-2 sheets used, and the rate is the standard's.
- P0 = DMX data, push-pull, required and checked in `run_args.txt` (a
  `-mode` that leaves P0 anything but `pp` is a setup failure).
- BREAK 4,600 to 50,000 cycles; MAB 600 to 50,000; every edge in a slot
  within +-4 cycles of 200k after that slot's start-bit fall, no
  accumulation; the next fall after a slot at least 2,204 cycles after its
  start-bit fall (MTBF and MBB at least 4 cycles); MTBF at most 5,000; MBB
  at most 100,000; BREAK to BREAK at least 60,200; first BREAK by cycle
  50,000; nothing else ever moves the line.
- Stricter than E1.11, each with its reason in the sheet: the +-4 cycle
  place limit (E1.11 allows a 2 percent rate error, which a cycle-counted
  program on an exact clock does not need); the upper limits on BREAK,
  MAB, MTBF and MBB (so the test knows how long to run); MTBF and MBB at
  least 4 cycles where E1.11 allows 0 (the decoder's quirk below).
  Packets carry 0 to 512 data slots, as in E1.11: a first version of the
  sheet asked for at least one with no reason, the pre-attempt review
  said so, and since neither the standard nor the judge needs it, a
  packet may now be the start code alone.

## The host interface

One 16-bit word per byte of a packet, start code first, packet after
packet. Bits 7..0 are the byte, bit 8 is 1 on the last byte of a packet,
all other bits 0. The sheet's example: the packets (0x00; 0x01, 0xC3) and
(0x17; 0x41) are the words 0x0000, 0x0001, 0x01C3, 0x0017, 0x0141. The
start code is payload: the host chooses it, and the cases use 0x00 and
others. The sheet says "The host sends only the words defined above. All
line coding, framing and timing must be done by the firmware." The BREAK,
MAB, start and stop bits, MTBF, MBB and the padding of short packets to
1204 us all have to come from the program. This interface was written for
this sheet; the repository's host driver was not read.

## What the judge does

Seven fixed cases (one slot of 0x00; one slot of 0xFF; the sheet's words;
alternating and edge bit patterns; a full packet of 512 slots; five short
packets with five start codes, which all need padding; three packets that
are a start code alone) and eight seeded random ones (1 to 5 packets of 0
to 24 slots, and two cases of 1 or 2 packets of 0 to 512 slots), each with a random start code half the time.
Runs of `-cycles` 50,000 plus, per packet, 200,000 and 7,200 per byte, as
the sheet says. For each case:

- It builds the TX words itself from the interface, runs `RUN_DIR/pe_sim`
  on `RUN_DIR/dmx512.s` with `RUN_DIR/run_args.txt` (one line, `-config`
  and `-mode` only, P0 push-pull; anything else is a setup failure).
- **Decoder check.** P0's printed changes become a VCD at 50 MHz. Every
  fall that begins a low run longer than 88 us (what the decoder itself
  calls a BREAK) starts a packet; there must be exactly one per packet
  sent. Each packet, from its BREAK's fall to the next BREAK's fall (or
  the end of the run), is read on its own by
  `sigrok-cli -P dmx512:dmx=P0 -A dmx512`. Its annotations must open with
  `Break`, `MAB`; its data annotations (`v / 0xhh`) must equal the packet's
  bytes, start code first, in order, nothing extra; its labels must be
  `Start code`, `Channel 1`, ... in order; one `Start bit` and two
  `Stop bit` per slot; no annotation containing `nvalid` (invalid start
  bit, stop bit or break length).
- **Waveform check**, everything on the sheet, from P0's own edges: P0
  high at cycle 0; the first BREAK by cycle 50,000; BREAK and MAB lengths;
  each slot's edges, exactly the right number, each within +-4 cycles of
  its ideal place counted from the slot's own start-bit fall; the next fall
  after each slot at least 2,204 cycles after its start-bit fall; MTBF at
  most 5,000; MBB at most 100,000; BREAK to BREAK at least 60,200; no edge
  after the last packet (so the line ends high).
- `RATE bytes=<bytes, start codes included> cycles=<P0's first change to
  its last>` for the last passing case. P0 starts high, so the first change
  is the first BREAK's fall and the last is the last slot's last edge.

### What the judge hands the decoder, and why

The packaged decoder (libsigrokdecode 0.5.3, `dmx512/pd.py`) was read and
measured here, and two of its habits shape the judge:

- **Each packet is shown to it on its own.** After a BREAK the decoder
  counts slots and looks for the next BREAK only after 512 data slots.
  After a shorter packet it reads the next BREAK as one more slot (all
  zeros, invalid stop bits) and then, because that slot uses up 44 us of
  the BREAK, may not find the BREAK at all. So the judge cuts the capture
  at each BREAK's fall and hands the decoder one packet at a time, from
  that fall to the next BREAK's fall. The line between packets is still
  judged, edge by edge, by the waveform check. (The repository's test was
  read only for which decoder it uses; its docstring and code also show it
  shows each packet to the decoder on its own from its break. The judge's
  cut was worked out from the decoder's source above and is the only cut
  that source allows; it is recorded here because it was seen.)
- **A mark of 0 after a slot is misread, so the sheet asks for 4 cycles.**
  The decoder times a slot from its start-bit fall without resynchronising
  and ends the second stop bit in the sample exactly 2,200 cycles later;
  it then takes the level in that sample as the mark to wait out. With an
  MTBF of 0, that sample is already the next start bit, so it waits for
  the line to rise and decodes every later slot from the wrong place
  (measured: `Invalid start bit`, and 0x01 read as 0x80). With the packet
  cut at the next BREAK, an MBB of 0 likewise leaves the last slot's
  second stop bit outside the capture. E1.11 allows 0 for both; the sheet
  asks for at least 4 cycles and says why. The `mtbf0` waveform shows the
  decoder failing, and `mtbf4` and `mbb4` show 4 cycles are enough.

Nothing else is changed: the capture is P0 exactly as printed, sample for
cycle.

## What the judge does not check

- Anything between edges: a pulse shorter than one cycle cannot exist in
  this simulator.
- What the firmware does with words that break the interface: the judge
  never sends them.
- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must
  put the simulator into the run folder.
- `run_args.txt` may hold configuration constants (`clkdiv` and so on).
  That is the chip's hardware, not the instruction set; read it with
  `notes.md` when hand-ins are compared.
- Bit 8 tells the firmware which byte ends a packet; it need not count
  bytes, but it must still make the BREAK, MAB, stop bits, marks and the
  1204 us padding.
- A slow host is never provoked: the simulator refills the FIFO at once.
- Pins other than P0 are not looked at.
- E1.11's electrical limits (EIA-485 levels, rise times) are not in a
  logic-level simulation.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`). It takes
about 25 minutes on two cores: the decoder reads every sample of a slot
in Python, and the 512-slot packets are over a million samples each. (A
first run was stopped from outside, with exit status 144, before it
printed any verdict; the run recorded is the second, complete one.)

- Interface: `tx_words` gives exactly the words printed in the sheet's
  example, and the sheet contains that text.
- Example: the 12 edges in the sheet's table equal the judge's ideal
  (`slot_edges`, from bit levels) and the generator's own edges (a toggle
  rule), and 0xC3's bit order is the sheet's.
- Waveforms: 38, 109 verdicts, all as expected. The 11 that must pass do,
  on all 5 seeds: the ideal; every slot edge 4 cycles off (the limit);
  MTBF of exactly 4 and of 5000; BREAK of exactly 4600 and 50000; MAB of
  600 and 50000; MBB of exactly 4 (short packets padded in the MAB) and
  100000; first BREAK at cycle 50000. The 27 broken ones all fail, on
  seeds 1 and 2: one data bit flipped, most significant bit first, the
  line inverted, one stop bit, no start code, one edge 5 cycles late, one
  5 early, bits of 201 and of 196 cycles, MTBF of 3, MTBF of 0, MBB of 3,
  MTBF of 5001, BREAK of 4599, 50001 and 80 us, MAB of 599 and 50001, MBB
  of 100001, BREAK to BREAK of 60199, first BREAK at 50001, a one-cycle
  glitch, a stray pulse after the last packet, a slot dropped, a slot
  repeated, a packet dropped, a packet repeated. The decoder check alone
  catches the coding faults (bit, order, inversion, stop bit, start code,
  MTBF 0, 80 us BREAK, glitch, extra or missing slot or packet, and bits of
  196 cycles); the timing faults are caught by the waveform check only, as
  intended.
- RATE: for the ideal waveform the line equals the figure from the
  generator's own edges on every seed (seed 1:
  `RATE bytes=631 cycles=1413100`).
- Hand-in rules: 14 `run_args.txt` files; the 3 good ones are accepted,
  the 11 bad ones (no `-mode` for P0, P0 open-drain, P0 set back to input,
  `-tx`, `-t`, `-cycles`, `-inputs`, `-stimulus`, an ambiguous `-c`, two
  lines, a flag with no value) are setup failures.
- The real simulator: the kit's `pe_sim` with two programs that are not
  DMX512 firmware (one loops and never writes P0; one drives P0 low once
  and loops). The simulator accepted the command line and the word files,
  and all 15 cases of each failed cleanly, with no RATE line.

## Is a solution feasible on the full instruction set?

Not shown: no firmware was written. My view from `isa.md` is yes. A bit
is 200 cycles, so a clock divider (for example 8 or 25, both dividing 200
and every limit) makes a bit a few ticks and puts every edge on time; a
slot is an asynchronous serial character, least significant bit first,
which `out pins, 1` from a pulled word gives directly in the default shift
direction; the two stop bits, the MTBF, the BREAK and the MAB are `set
pins` with constant delays and loops on X or Y; the flag in bit 8 is the
ninth bit out of the word and picks between the next slot and the end of
the packet. The one thing to plan is BREAK to BREAK: a short packet must
be padded to 1204 us without counting its slots, which a fixed MBB of
about 1.1 ms after every packet does (the sheet allows up to 2 ms), or a
fixed long BREAK plus MAB. The README's table puts the repository's own
program at 26 instructions, so it fits in a page with room to spare.

## Files of the repository opened

`flex/PREREG2.md`, `flex/PREREG.md`, `flex/RESULTS.md`, `flex/RESULTS2.md`,
`flex/census/ook/TASK.md` and `flex/census/ook/hidden/` (README, accept,
ideal_wave, selftest, selftest_output), the head of
`flex/census2/c2/hidden/README.md` and the decoder-folder and pin-mode
lines of `flex/census2/c2/hidden/accept.py`, the README's protocol table
(its DMX512 row and the table's header), `test/test.py` lines 3293 to
3340 (`test_dmx512`, which ends in the first lines of the next test,
Wiegand), `test/sigrok.py`, `test/extra_decoders.sh`. A file listing of
the template folders showed the names of two firmware files of other
protocols (`flex/census/dcf77/full/dcf77.s`, `flex/census2/c2/handin/c2.s`);
neither was opened. The first lines of `flex/census/lpc/hidden/README.md`
and `flex/census/dcf77/hidden/README.md` were read as templates. No
firmware, host driver or other test was opened.
