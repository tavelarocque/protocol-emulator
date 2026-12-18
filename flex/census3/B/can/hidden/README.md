# Hidden test: CAN, the receiver that acknowledges

The examiner's side of round 3, Part B, list number 10 (drawn second in
`../../ORDER3.md`): "CAN: a receiver that removes stuff bits, checks the
CRC and acknowledges (`can`)". The programmer gets only the kit
(`/Users/tavelarocque/census3-kits/can/`: `isa.md`, `pe_sim`, `TASK.md`)
and never sees this folder until the firmware is handed in. No firmware
for the chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_rx.py` | an ideal CAN receiver in Python that stands in for `pe_sim`: it reads the stimulus file and prints `pins` and `rx` lines, with 17 named faults. Not chip firmware, and it shares no code with `accept.py` |
| `selftest.py` | checks the judge: the interface, the sheet's example and numbers, the ACK window against the decoder, every receiver, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `README.md` | this file |

## The role, and what is left out

RECEIVE, as PREREG3's "How a receiver is judged" says, with an answer on
the wire. The chip reads classic CAN data frames (ISO 11898-1, base and
extended format, DLC 0 to 8) sent by a scripted transmitter T, removes
the stuff bits, takes the fields apart, checks the CRC-15, pulls the line
low in the ACK slot of every frame whose CRC is right, and pushes each
frame's content and a status word to the host.

The chip is the only receiver on the bus, so its ACK is the only one, and
T behaves as ISO 11898-1 says a transmitter does when nobody
acknowledges: after a frame whose CRC the chip finds wrong (one data or
CRC bit flipped, the stuffing left consistent, so a pure CRC error), T
sends an error flag of 6 dominant bits from the ACK delimiter, then the 8
recessive bits of the error delimiter and the 3 of the intermission, and
sends the frame again at once (automatic retransmission; a retry may be
damaged again). The scripted T cannot react, so it is scripted for a chip
that behaves correctly: it acknowledges nothing it should not and every
frame it should; a chip that does otherwise is caught directly.

Left out, each stated in the sheet with its reason:

- **The receiver's own error flag.** ISO 11898-1 has a receiver that finds
  a CRC error send an error flag after the ACK delimiter. Here the chip
  only withholds its ACK and reports status 0. The decoder reads no error
  frames (`decode_error_frame` is a `TODO`), and the scripted T cannot
  answer it. The README's own CAN row (the repository's receiver) is the
  comparison, and a line of README prose read by round 2's examiner says
  that node "sends no error frames"; this was not checked further, since
  the firmware may not be read.
- **Other errors**, overload frames, error counters, bus-off: nothing else
  goes wrong on this bus.
- **Remote frames, DLC 9 to 15, identifiers with ID 10..4 all recessive**:
  the decoder cannot judge them, or reports them as errors (as in round 2).
- **Acceptance filtering**: every sound frame is acknowledged and reported.
- **Transmitting**: the line names the receiver only.

Nothing in the role is out of reach.

## Clock, pins, line rate

- The README's protocol table row for CAN ("a node: a transmitter that
  stuffs the bits, makes the CRC and arbitrates, and a receiver that
  checks the CRC and acknowledges, all on the chip | 59 + 91 | a node
  written from ISO 11898-1; sigrok's CAN decoder") gives no pins, clock or
  rate. The bit rate, 62.5 kbit/s, is the decoder option the repository's
  test passes (`nominal_bitrate=62500`), so the blind receiver can be
  compared with the repository's 91-instruction one. The clock, 10 MHz
  (one cycle 100 ns, 160 cycles a nominal bit), is chosen here, as in
  round 2's CAN sheet: a round number of cycles a bit, well under 50 MHz.
- One pin: P0, the bus line, open-drain (required, checked in
  `run_args.txt`). The chip reads the line on the same pin it pulls low,
  so its ACK is on the real wired-AND line that the decoder reads; a
  separate RXD pin would need a stimulus that reacts. P1 to P7 read 1
  outside and are ignored.

## Host words (TASK.md)

The host sends no words. For every attempt on the line, in order, the
chip pushes: the first 11 identifier bits (ID 10..0, or 28..18 of an
extended frame); the format (0x0000 base, 0x0004 plus ID 17..16 for
extended); for extended frames ID 15..0; the DLC; one word per data byte
(bits 7..0); the status, 0x0001 for a right CRC (acknowledged), 0x0000 for
a wrong one. The words follow the order of the fields on the wire, because
a receiver cannot hold a frame (a thread has two 16-bit scratch registers
and a 4-deep FIFO) and must stream it; they carry field values only:
no line levels, no stuff bits, no CRC. Every word of an attempt is due
between its SOF edge and the end of its intermission (after an error
frame, the end of the intermission that follows it). The sheet carries the
required sentence: "The host sends only the words defined above. All line
coding, framing and timing must be done by the firmware." If both threads
are used, all words must come from one thread (`rx` or `rx1`).

## The waveforms

- T's bit lasts Tb cycles, fixed in a run, from 158.4 to 161.6 (1 % slow or
  fast; fixed cases at both extremes and at nominal, random cases
  uniformly between). 1 % is ISO 11898-1's tolerance formula for this bus's
  bit timing: NBT 20 quanta of 8 cycles, sample point 70 % (the decoder's),
  PS1 = PS2 = 6, SJW = 4: min(6/(2(260 - 6)), 4/400) = 1.0 %. The largest
  tolerance ISO allows any classic CAN bit timing is 1.58 %; at that, by
  this examiner's arithmetic (with 2 cycles of jitter), no fixed ACK
  window exists that both the decoder (with its nominal clock)
  and a receiver resynchronising only on recessive-to-dominant edges, as
  ISO's do, can meet at both extremes (see "The ACK window"), so this test
  fixes the bus's bit timing to the decoder's sample point and uses its
  tolerance. The chip's clock is exact in the simulator, so all of it is
  T's; the relative error between two real nodes at opposite extremes
  (2 df) is not exercised.
- Every edge is at its place on T's grid, rounded, then moved up to 2
  cycles either way, independently.
- The first SOF falls between cycles 2000 and 4000 (more than 11 bits of
  idle line); frames follow back to back on T's grid or after idle time of
  up to 40 bits; after an error frame the retry follows at once.
- Fixed cases (10): the sheet's example (nominal, no jitter); the same
  damaged and sent again plus the extended example; every DLC 0 to 8 in
  both formats back to back; long runs and many stuff bits at each
  extreme; a damaged CRC bit in a DLC-0 frame and a damaged last data bit
  at the fast extreme; a frame damaged twice in a row at the slow
  extreme; CRCs that end in five equal bits (a stuff bit after the CRC) at
  both extremes, one damaged; long idle times. Random cases (8 per seed):
  1 to 3 or 3 to 6 frames, 40 % extended, any DLC, 25 % with run-heavy
  data, each frame damaged with probability 0.3 (and again with 0.2).

## The ACK window

The chip's P0 output must fall between A - 24 and A + 40 cycles, where A
is the start of the ACK slot on T's grid, and rise 144 to 176 cycles
later. It must not change at any other time. Where the numbers come from:

- The decoder resynchronises on every falling edge, with a nominal
  160-cycle bit and a sample point of 112 cycles. Its sample of the CRC
  delimiter comes up to 9 bits after the last falling edge (checked over
  20,000 random frames), so at the fast extreme it can fall as late as
  about 30 cycles before A (`selftest.py`, part 3: 30.0, jitter included). An ACK starting
  before that would be read as a dominant CRC delimiter. Hence A - 24.
- After the ACK's own falling edge the decoder samples at +112 (must be
  low) and +272 (must be high): hence 144 to 176 cycles, 0.9 to 1.1 bits.
- T samples at 70 % of its own bit: the ACK covers A + 0.7 Tb (at most
  A + 113) from the latest start A + 40 to the earliest end A + 120, and
  ends by A + 216, before T samples the ACK delimiter (A + 269 at least).
- A receiver with an exact clock that resynchronises only on
  recessive-to-dominant edges (as ISO's receivers do, and as
  `ideal_rx.py` does) places its ACK from 10.9 cycles early to 13.6 late
  over seeds 1 to 7 (379 ACKs), well inside the window.
- `selftest.py` part 4 puts an ACK at each of the window's four corners
  (earliest and latest start, shortest and longest) in every case of
  seeds 1 to 3 (216 runs): the decoder reads every one as intended.

## What the judge checks

For each case (10 fixed, 8 from the seed) it:

1. builds T's stimulus and first requires sigrok's decoder to read an
   ideal bus (the stimulus with an ideal chip's ACKs) as exactly the
   intended annotations, so the stimulus is a real CAN bus as an
   independent decoder reads it; a case that fails this is reported as a
   fault in the judge, not in the hand-in;
2. refuses a `run_args.txt` with anything but `-config`, `-mode`,
   `-sampler`, `-bypass`, `-config1` and `-thread1 can_t1.s` (each with a
   value; pe_sim's unambiguous prefixes accepted, ambiguous ones and
   `-flag=value` refused, as pe_sim refuses them), or without P0
   open-drain; it passes every accepted option on, and adds `-tx` (an
   empty file), `-stimulus`, `-cycles` and, with thread 1, `-tx1` (empty);
3. runs the hand-in and checks P0's output directly: released at cycle 0,
   one low pulse per sound attempt within its window, none in the ACK
   slot of a damaged attempt, no other change at any time;
4. hands the bus (P0's output AND T's level, one sample per cycle, VCD at
   10 MHz, channel `rxd`) to `sigrok-cli -P
   can:can_rx=rxd:nominal_bitrate=62500 -A can=fields:warnings` and
   requires its annotations to be exactly the intended list, in order,
   nothing extra: for each attempt SOF, identifier (and for extended
   frames IDE, extension, full identifier, SRR, RTR, RB1, RB0; for base
   IDE, RB0, RTR), DLC, every data byte as received, the CRC-15 sequence
   as sent, "CRC delimiter: 1", then "ACK slot: ACK", "ACK delimiter: 1",
   "End of frame" for a sound attempt, or "ACK slot: NACK", "ACK
   delimiter: 0" with its warning, "End of frame" with its warning (T's
   error flag) for a damaged one. The list is written from ISO 11898-1's
   field order and the decoder's annotation texts. The decoder does not
   check the CRC (`is_valid_crc` returns True), so the judge also requires
   the CRC it read to equal the CRC-15 of the bits it read for a sound
   attempt and to differ for a damaged one;
5. requires the RX words (thread 0's, or thread 1's if thread 0 pushes
   none, never both) to be exactly the sheet's words for every attempt,
   in order, nothing extra, each inside its window.

It prints `RATE bytes=<data bytes of sound attempts> cycles=<first to
last edge of the bus>` for the last passing case.

## What the judge does not check

- Where or how the chip samples the line, or whether it uses the bit
  sampler, timed waits or thread 1: only the words and the ACKs.
- The chip's behaviour on errors other than a CRC error, on remote
  frames, on DLC above 8, or on a sender at more than 1 % or with more
  than 2 cycles of edge jitter: none occur.
- That the chip sends an error flag: it must not (it may not pull P0 low
  except to acknowledge).
- P1 to P7, the program's length, its clock divider.
- That a word is pushed only after the bits it carries arrived: a
  scripted stimulus the chip cannot see in advance makes that moot.

## Adjustments to what the decoder is handed

None. The decoder reads the bus cycle by cycle as it is, with the
packaged decoder unchanged. The judge runs sigrok-cli with its own search
path, where the packaged decoders of sigrok-cli 0.7.2 are (here
`/opt/homebrew/share/libsigrokdecode/decoders/can/pd.py`); `CAN_DECODERS`
in the environment names another folder, given as `SIGROKDECODE_DIR`. The
repository's own CAN test uses the packaged decoders (not `extra=True`),
with `can:can_rx=rxd:nominal_bitrate=62500` and `can=fields:warnings`.

## Validation (before any firmware existed)

`selftest.py 1 2 3` (`selftest_output.txt`, 104 checks, all ok):

- The sheet's words for its three examples, its 75-row bit table (levels,
  cycles, field names, four stuff bits, ACK slot 63), CRC 0x13B7, check
  value 0x059E, stimulus file, N = 16000, A = 12080 and the window 12056
  to 12120, and the damaged example (bits 30 to 38, error flag 12240 to
  13200, retry at 14960, status due by 14960) all agree with the judge.
- ISO's formula gives 1.0 %; the CRC delimiter is never more than 9 bits
  after the last falling edge; the exact-clock sample of the CRC
  delimiter is at most 30.0 cycles before A at the fast extreme.
- The four corners of the ACK window are accepted by the decoder and the
  judge in all 216 case runs.
- 2 correct receivers pass on all three seeds (the ideal one, and the
  same pushing every word from thread 1). 16 broken ones fail on all
  three seeds: one data bit wrong (`wrong_bit`), stuff bits kept
  (`no_destuff`), no resynchronisation after SOF (`free_run`, fails 12 or
  13 of 18 cases, all those off nominal), ACK 45 cycles late or 30 early
  (`late_ack`, `early_ack`), ACK 140 or 180 cycles long (`short_ack`,
  `long_ack`), no ACK (`no_ack`), an ACK for a damaged frame
  (`ack_damaged`), status 1 for a damaged frame (`status_wrong`), no
  status for it (`no_status_bad`), one word too many (`extra_word`), the
  status 13 bits after the delimiter (`late_status`), a stray low pulse
  (`stray_pulse`), the extended flag left out (`ext_flag`), and words from
  both threads (`both_threads`).
- The RATE line equals the ideal receiver's own sound bytes and bus span.
- 16 bad `run_args.txt` files are refused (push-pull P0, no mode, `-cycles`,
  `-inputs`, `-tx`, `-tx1`, `-stim`, `-lines`, `-help`, an unknown flag,
  `-mode=0=od`, ambiguous `-c` and `-conf`, `-thread1` naming another
  file, `-thread1` with the file missing, two lines); one with every
  allowed flag, and one with unambiguous prefixes, are accepted.
- The kit's real `pe_sim`, given two programs that are not CAN firmware
  (one idle; one that pulls P0 low at once, run with `-sampler`,
  `-bypass`, `-config1` and `-thread1`), written to a temporary folder and
  deleted, runs every case; every case fails cleanly.

## What was read

From the repository: `flex/census3/EXAMINER3.md`, `flex/PREREG3.md`,
`flex/census3/B/ORDER3.md`, `flex/PREREG2.md`, `flex/PREREG.md`; the
templates `flex/census/ook/TASK.md`, `flex/census/dcf77/TASK.md`, the
first 80 lines of `flex/census/dcf77/hidden/README.md`,
`flex/census2/partB/can/TASK.md`, `flex/census2/partB/can/hidden/README.md`
and `accept.py`, and the first 200 lines of its `selftest.py`. Directory
listings of those template folders showed file names, among them the
hand-ins' `.s` files (`can.s`, `c2.s`, `dcf77.s`); none was opened. A listing of `flex/census3/` and `flex/census3/B/` showed
the other examiners' folder names; none was opened. `README.md`: lines
285 to 300 (the protocol table's header and its first rows, UART to CAN)
and a search for lines with "can" and "|", which printed table rows 261,
300, 338, 348 and 355. In `test/test.py`, a search for the CAN decoder
printed lines 2791, 2831, 2861, 2887, 2901 and 5645 (among them a host
driver call with an identifier and payload of the repository's test,
which were not used), and lines 2826 to 2834, the decoder call.
`test/sigrok.py`, lines 1 to 60 and 100 to 230, for how decoding is run.
`ls test/extra_decoders | head -3`. The decoder source,
`/opt/homebrew/share/libsigrokdecode/decoders/can/pd.py`. The kit's
`isa.md` in full and `pe_sim run -help`. Nothing under `examples/`,
`host/`, `bin/`, `hw/`, `src/`, `model/`, `fpga/`, `playground/` or
`docs/`, and no `.s`, `.hex` or firmware image, was opened; no command's
output showed firmware.

## Feasibility, in the examiner's view

Feasible on the documented chip, and harder than most of Part B. The bit
sampler was added for exactly this receiver (`isa.md`, v2.3): its
prescaler brings a 160-cycle bit into its range (20 samples of 8 cycles),
with `blank` 0 it restarts its phase on every edge, which follows T's 1 %
clock, `stuff` 5 removes stuff bits, and `shift` leaves P0 showing the
line. The CRC register with `crc_in` takes every bit IN shifts, so feeding
it the destuffed bits through the CRC sequence leaves 0 when the CRC is
right. What is left to firmware: counting fields in both formats with two
scratch registers, building the words, timing the ACK from the CRC
delimiter's bit (the sampler would take the ACK slot after a run of five
recessive bits for a stuff bit, so the firmware must count to the
delimiter and time the slot itself), and ignoring T's error flag (six
dominant bits, which the sampler passes on) until the line is idle again.
Without the sampler, `isa.md` itself says following stuff bits takes two
more registers than a thread has, so a one-thread firmware receiver would
not fit; two threads might.

## Changes after review

The reviewer found two values in `accept.py`'s fixed cases that are the
repository test's own: the data bytes 0xAA, 0x55, 0x00 (in the
extended-format frame 0x1FBFFFFF of the case "every length, both formats,
back to back"), which the repository's test sends in its frame 0x321, and
the base identifier 0x0F0 (in the "long runs and many stuff bits" cases),
which its test uses. Neither was taken from the test on purpose, but the
brief forbids its payloads and identifiers, so both were replaced with
values of the examiner's own that serve the same purpose: the bytes
0xC6, 0x39, 0x00 (still a three-byte frame with mixed runs) and the
identifier 0x1E0 (still long runs of equal bits, a frame of eight 0x00
bytes). Nothing else changed; neither value appears in TASK.md, so the
sheet is unchanged. `selftest.py 1 2 3` was run again: 104 checks, all
ok, 2 correct receivers pass and 16 broken ones fail on every seed;
`selftest_output.txt` is its new output.
