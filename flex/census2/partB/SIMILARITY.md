# Round 2, Part B: blind programs against the repository's firmware

Run by the organiser after the hand-ins, the only reader of `examples/` in
Part B. 19 of the 20 programs: usb_ls's hand-in is a declared 3-instruction
placeholder with no protocol in it, so there is nothing to compare.

## Could a programmer have seen the firmware?

No, on three independent checks.

- Programmers: `audit_paths.py` read all 21 programmer transcripts (the
  20 that handed in and the interrupted USB attempt) and listed every path
  named by a file tool and every absolute path, `~`, `..`, `find`,
  `locate`, `grep -r`, `ls /` or `$HOME` in a shell command. No command and
  no file-tool path named anything outside the programmer's own kit folder;
  the remaining hits are awk and sed patterns and echoed text
  (AUDIT_paths.txt). The script reads commands and file-tool paths, not the
  contents of the checking scripts the programmers wrote or the output they
  saw. Caliper's `ls -la` of its own
  folder showed the `..` entry, which it did not follow, as it said.
- Examiners: all 20 examiner transcripts were searched for any repository
  command naming `examples/`, `host/`, `bin/`, `hw/`, `src/`, `model/`,
  `fpga/`, a `.s` or a `.hex` file. One hit: caliper's examiner listing
  round 1's task sheets with `grep -v` to leave the `.s` and `.hex` files
  out. No firmware was read.
- Memory: the repository was created on GitHub on 2026-11-01, and every
  firmware file compared here first appears between 2026-11-12 (jtag, usb,
  can_tx, can_rx, i2c, i2c_target) and 2026-11-25, all after the model's
  training data ends.

## How alike are they?

`similarity.py` compares each blind program with the repository's firmware
for its protocol, and, as a baseline, with every other protocol's firmware.
`ops` is the difflib ratio on the mnemonic sequence, `full` on whole
normalised instructions (delays dropped, jump targets as L), `run` the
longest run of identical normalised instructions. "Repo" is the
script's count of instruction lines, which equals the README's count for
every protocol but CAN (91 against 89). `full` is 0.00 where one
program uses side-set on every line and the other does not (dshot, sent,
i2c_target): read `ops` there.

| Protocol | Blind | Repo | ops | ops, best other | full | full, best other | run | run, best other |
|---|---|---|---|---|---|---|---|---|
| tlc5620 | 13 | 12 | 0.72 | 0.35 | 0.80 | 0.25 | 5 | 1 |
| dmx512 | 22 | 26 | 0.33 | 0.44 | 0.25 | 0.29 | 2 | 2 |
| caliper | 23 | 21 | 0.77 | 0.44 | 0.59 | 0.19 | 11 | 3 |
| pjon | 59 | 56 | 0.43 | 0.41 | 0.54 | 0.24 | 5 | 3 |
| dshot | 29 | 19 | 0.38 | 0.57 | 0.00 | 0.36 | 0 | 3 |
| cec | 63 | 38 | 0.48 | 0.38 | 0.44 | 0.23 | 4 | 4 |
| sbus | 42 | 22 | 0.28 | 0.47 | 0.22 | 0.30 | 2 | 3 |
| arinc429 | 44 | 38 | 0.68 | 0.45 | 0.49 | 0.33 | 5 | 5 |
| sent | 49 | 59 | 0.37 | 0.41 | 0.00 | 0.20 | 0 | 3 |
| dht | 51 | 27 | 0.41 | 0.41 | 0.31 | 0.27 | 3 | 3 |
| spacewire | 87 | 58 | 0.25 | 0.34 | 0.23 | 0.22 | 6 | 5 |
| jtag | 46 | 11 | 0.25 | 0.31 | 0.07 | 0.18 | 1 | 2 |
| xy2_100 | 54 | 37 | 0.24 | 0.35 | 0.09 | 0.19 | 2 | 2 |
| i2c_target | 63 | 63 | 0.32 | 0.34 | 0.00 | 0.18 | 0 | 2 |
| lfast | 63 | 33 | 0.40 | 0.31 | 0.40 | 0.23 | 6 | 3 |
| ltc | 62 | 78 | 0.51 | 0.37 | 0.29 | 0.22 | 3 | 3 |
| wiegand | 186 | 33 | 0.18 | 0.24 | 0.15 | 0.18 | 3 | 5 |
| i2c_ctrl | 154 | 30 | 0.17 | 0.25 | 0.15 | 0.06 | 2 | 2 |
| can | 197 | 91 | 0.26 | 0.23 | 0.12 | 0.14 | 2 | 4 |

Twelve of the nineteen are no more like their own protocol's firmware, on
`ops` and `full` together, than like some other protocol's. Seven are
closer on both: tlc5620, caliper, pjon, cec, arinc429, lfast and ltc. That
is expected of two correct programs for one protocol on one instruction
set, so the test for copying is what they share. Every run of four or more
shared instructions in those seven was read by hand (ltc has none). All but one are the instruction set's common
idioms: a shift-out loop (`out pins, 1` then `jmp !osre`), a bit reversal
through X (`out x, 1`, `in x, 1`, `jmp y--`), a fixed preamble of `set
pins` toggles, and a two-way branch on one data bit. The two-way branch is
shared word for word by the blind SpaceWire and the blind ARINC 429 with
each other's firmware too, which shows it is an idiom rather than a copy.

The one long match is caliper: its first 11 instructions equal the
firmware's. Both turn two host words (the magnitude, then a word with the
sign in bit 0 and the unit in bit 1) into the packet's eight upper bits
with the same `in null`/`out x`/`in x` sequence. The task sheet fixes that
host-word layout, and with it, on this instruction set, the packing is close
to forced. The layout itself was the examiner's: the chip-level test does
not show it (it calls `motion.Caliper` in `host/`, which examiners could
not open), and it is the obvious reading of the test's docstring, "the
reading in counts, its sign and its unit". This is reported as convergence
through the task sheet, not as copying.

SENT's 120-tick pause equals the firmware's. The blind program's notes
derive it from its own loop (5 + 13 x 8 + 2 + 9 ticks), and the sheet
allowed 110 to 768. Coincidence, with no route for it to be anything else.

## Why some blind programs are much longer

Lengths compare only where the tasks do the same work. They do not for
the four longest, and each reason is in the firmware's own header:

- JTAG (46 vs 11): the firmware's host sends a (TMS, TDI) pair for every
  clock and walks the TAP state machine itself. The blind task's host sends
  commands (reset, IR scan, DR scan, idle) and the firmware walks the TAP.
- I2C controller (154 vs 30): the firmware moves one 9-clock byte at a
  time and its host builds the transaction (it sends 0xFF to read and
  supplies the ACK). The blind task's firmware takes one header word and
  runs the whole transaction: address, direction, count, repeated START,
  NACK handling with the leftover words thrown away, and SMBus's 25 ms
  timeout (the firmware has a timeout of its own, for a stuck clock).
- Wiegand (186 vs 17 + 16): the firmware's host works out the parity bits,
  and the two ends are two programs on two threads. The blind firmware
  computes and checks parity and runs both ends on one thread, chosen by
  the host. The difference runs both ways: the firmware's receiver is told
  how many bits to expect and copes with a frame cut short, which the
  blind task never sends.
- CAN (197 vs 89 for the transmitter, the README's count; the script
  counts 91 instruction lines in `can_tx.s`): the firmware's host sends the
  frame's bits already laid out, identifier to end of data, 15 to a word,
  and sends one frame at a time. The blind firmware builds the frame from
  fields (a control word with DLC and format, the identifier in one or two
  words, data bytes two to a word), and handles base and extended format.
  Both throw away the unread words of a frame that lost arbitration, and
  the firmware also reads the acknowledge slot, which the blind task need
  not. The blind arbitration check is early (4 cycles into the bit instead
  of at the sample point), a limit the judge declared: its stimulus
  changes the line only at bit starts.

Where the reviews found the tasks the same (tlc5620, dmx512, caliper,
sent, ltc, arinc429, dshot, cec, dht), the blind programs total 356
instructions against the firmware's 318, 12 % more, from 21 % shorter
(ltc 62 vs 78) to 89 % longer (dht 51 vs 27). i2c_target (63 vs 63) and
pjon (59 vs 56) are not the same work: the reviews record differences
both ways for the first and more framing in the blind task for the
second. RESULTS2.md has the full table with each difference.
