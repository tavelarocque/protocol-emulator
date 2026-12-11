# Hidden test: TI SDQ controller reading a BQ2022A

This folder is the examiner's side of round 3, Part A, for the protocol
`sdq`, PREREG3 Part A line 5: "TI SDQ: controller reading a BQ2022A's ROM
and memory (`sdq`)". The programmer gets only the kit
(`/Users/tavelarocque/census3-kits/sdq/`: `isa.md`, `pe_sim`, `TASK.md`)
and never sees this folder until the firmware is handed in. No firmware
for the chip was written for this test, not even as a check (the only
program run on the real simulator is a one-instruction idle loop, written
to a temporary folder by `selftest.py` to show the plumbing fails it).

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal SDQ host in Python, given only the TX words and the stimulus, printing `pins` and `rx` lines as `pe_sim` would; named faults. Not chip firmware, and it shares no code with `accept.py` |
| `selftest.py` | checks the judge: the CRC, the sheet's example, every stimulus through the decoder, the ideal host on every case, every fault, `accept.py` end to end behind a `pe_sim` wrapper, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `README.md` | this file |

## The judge's decoder

The repository's chip-level test for SDQ (`test_sdq_bq2022a` in
`test/test.py`) judges with sigrok's newer `sdq` decoder from
libsigrokdecode's source, through `extra=True`, as `sdq:bitrate=13158`,
on one channel named `sdq` sampled at 10 MHz; it compares the Break and
Byte annotations and leaves out the Bit ones. `accept.py` runs exactly
that decoder and option with sigrok-cli 0.7.2, from
`REPO/test/extra_decoders` (built by `test/extra_decoders.sh`, libsigrokdecode
at commit 71f4514), by setting `SIGROKDECODE_DIR`; `SDQ_DECODERS` in the
environment overrides the folder. The decoder is unchanged.

What the decoder does, which shaped the sheet: it times every low pulse;
longer than 1.2 bit times (912 samples at 10 MHz with bitrate 13158) is a
Break, longer than half a bit time (380) is a 0, anything shorter a 1; eight
bits make a byte, least significant first; a Break clears a partial byte.
It does not check CRCs and does not tell the host's pulses from the
device's. So the reset and the presence pulse each read as a Break, and
the device's 0s and presence pulse must be longer than SDQ's own minima
(below).

**Adjustments to what the decoder is handed: none.** The capture is the
wire: the chip's P0 output (from the `pins` lines) AND the scripted
device's level (from the stimulus), a wired-AND with a pull-up, one sample
per cycle (VCD timescale 100 ns), signal named `sdq`. The judge requires
the decoder's non-Bit annotations to be exactly `Break`, `Break` and the
transaction's bytes (`Byte: 0x..`) for every transaction (a single `Break`
for one no device answered), in order, nothing extra, and the number of
Bit annotations to be exactly 8 per byte (so a stray pulse that makes no
whole byte is still caught).

## Role: both

The chip is the SDQ host: it drives the reset and every slot's start and
the bits it writes, and reads the presence pulse and the device's bits. The
BQ2022A is scripted with `-stimulus`, so the sheet fixes when every pulse
of the chip's belongs. Nothing in the line was left out: the chip reads the
ROM (READ ROM) and the memory (SKIP ROM, READ MEMORY/Field CRC from any
address to the end), and also checks every CRC and the presence pulse.

Protocol facts are from TI's BQ2022A data sheet, SLUS724F (January 2022):
the timing table (tc 60 to 120 us; tWSTRB 1 to 15 us; tWDH 60 us to tc;
trec 1 us, 5 us for memory commands; tRSTRB 1 to 13 us; tODHO 17 to 60 us;
tRST 480 us min; tPPD 15 to 60 us; tPP 60 to 240 us; tRSTREC 480 us),
READ ROM 33h (family code 09h, 48-bit serial, CRC), SKIP ROM CCh, READ
MEMORY/Field CRC F0h with address low then high byte, the CRC of command
and address, data to the end of the 1024-bit field and the CRC of the data
read, LSB first throughout, CRC X^8 + X^5 + X^4 + 1. The CRC's start value
0 is the usual one for this polynomial (the data sheet's generator circuit
has its registers reset); the check value 0xA1 for `123456789` is stated
in the sheet so the programmer can verify.

## Clock, pins, schedule

- Core clock 10 MHz, one cycle 100 ns; P0 = SDQ, open-drain (required and
  checked in `run_args.txt`); P1 to P7 unused, their modes free. The
  README's SDQ row gives no pins, clock or line rate ("on the 1-Wire
  controller"); the repository's SDQ test samples the wire on P0, runs at
  10 MHz and gives the decoder a 76 us bit time, so the sheet uses those,
  for comparison with the repository.
- Transaction 0's reset falls at cycle 2000; every reset is 5000 cycles
  (500 us); slot k of a transaction is at T + 10000 + 760k (500 us of
  recovery after the reset, 76 us slots, no gaps); the next reset falls
  2000 cycles after the last slot (T + 12000 if no device answered).
- Run length: where the next reset would fall, plus 2000 cycles.

## The host interface

TX: 0x0100 for READ ROM; 0x0200 + A for READ MEMORY from A. RX, for each
transaction: the data bytes (7 ROM bytes without the CRC, or the 128 - A
memory bytes), one per word, then a status word 0x8000 + 1 (first CRC
wrong) + 2 (data CRC wrong), or only 0x8004 when no device answered. No
CRC byte, command or line level crosses the interface, so the CRCs are
computed and checked by the firmware. Thread 1, if used, gets an empty
`-tx1` and must push nothing.

## What the judge checks

For each case (6 fixed, 8 seeded random; 1 to 5 transactions each):

1. The stimulus is real: an ideal host plus the scripted device decodes,
   through the same decoder, to exactly the wanted annotations (if not,
   the case reports a judge fault, never a hand-in failure).
2. `run_args.txt`: one line, only `-config`, `-mode`, `-sampler`,
   `-bypass`, `-config1`, `-thread1 sdq_t1.s` (exact names or unique
   prefixes, as `pe_sim` accepts), each with a value; P0 must be `od`;
   `sdq_t1.s` must exist when named. `-tx`, `-tx1`, `-cycles`, `-inputs`,
   `-stimulus`, `-lines`, `-help` and anything else are refused.
3. The chip's P0 output, directly: its low pulses must be exactly the
   schedule's, one reset per transaction and one pulse per slot, in order.
   Every falling edge within +-3 cycles of its place (the place counted
   from cycle 0, so errors cannot add up); the reset's rise within +-3 of
   T + 5000; low time 10 to 150 cycles for a write 1, 600 to 700 for a
   write 0, 10 to 130 for a read strobe; no other low at any time
   (between slots, around the presence pulse, before the first reset,
   after the last slot), and P0 released at the end. Because a write 1
   and a write 0 have disjoint low times, this also checks every bit the
   chip writes.
4. The decoder on the wire, as above.
5. The `rx` words: exactly the sheet's, in order, nothing extra; no `rx1`
   words.

The device varies inside its limits: presence delay 150 to 600 cycles and
length 1000 to 2400; each read-0 from P + 5 to an end between P + 400 and
P + 600. One fixed case uses every minimum, one every maximum; random cases
draw them per transaction (presence) and per bit (read-0). Fixed cases
cover the sheet's example, a 1-byte read, the whole memory (A = 0, about
0.9 M cycles), all-ones and all-zeros ROM and memory, each kind of
damaged CRC (ROM, command/address, data, both), and no device on two
resets (READ ROM, READ MEMORY from 0x7D) followed by a device (READ ROM,
READ MEMORY from 0x7B). Random cases draw family codes (09h most
often), serials, memory, addresses (half of them in 0x60 to 0x7F to keep
runs short), damaged CRCs and absent devices.

RATE is printed for the last passing case: bytes = data bytes delivered to
the host; cycles = first to last change of the chip's P0 output.

## What the judge does not check

- When the chip samples the wire. It is judged only through the words it
  pushes: the device's 0 is on the wire from P + 5 to at least P + 400,
  and the presence pulse at least from T + 5600 to T + 6150, so any
  sampling inside those windows gives the same words.
- Real-device reactions: the device does not listen, so a chip that sends
  a wrong command is caught by the waveform check and the decoder, not by
  a confused device. A bus held low, a device that answers late or not at
  all in the middle of a transaction, and slot lengths other than 76 us
  are not tested.
- P1 to P7, and anything the chip does on them.
- Writing the EPROM, READ MEMORY/Page CRC and the status memory (left out
  of the task: programming needs a 12 V pulse).

## Narrowings in the sheet, each stated there with its reason

- One slot length (76 us; TI 60 to 120) and fixed places +-300 ns: the
  device is scripted.
- Device read-0 40 to 60 us (TI 17 to 60) and presence 100 to 240 us (TI
  60 to 240): the decoder's thresholds of 38 us and 91.2 us.
- Write 0 at most 70 us (TI: up to tc), to keep TI's 5 us recovery in
  memory commands.
- The host always reads to the end of memory and every byte even after a
  bad CRC: the schedule is fixed.

## Validation

`selftest.py 1 2 3` (output in `selftest_output.txt`, `SELFTEST PASS (0
wrong)`):

- the ideal host passes all 42 cases (14 per seed), directly and through
  `accept.py` end to end (`ACCEPT PASS` on seeds 1, 2, 3, and with
  `-thread1` and `-config1`);
- each of 12 named faults fails at least one case: a wrong written bit
  (`flip_write`), a fall 4 cycles late (`late_fall`), a 761-cycle slot
  (`drift`), a 599-cycle write 0 (`short_w0`), a 131-cycle read strobe
  (`long_read`), a reset rising 4 cycles late (`reset_rise`), reading the
  device after it let go, so wrong bytes (`sample_late`), never reporting
  a bad CRC (`no_crc_check`), pushing the CRC bytes (`crc_forwarded`),
  carrying on with no device (`ignore_presence`), a stray pulse
  (`stray_pulse`) and a word from thread 1 (`rx1`); five of them also
  through `accept.py` end to end (`ACCEPT FAIL`);
- 3 allowed `run_args.txt` lines are accepted and 13 bad ones refused;
- the real `pe_sim` from the kit runs, and an idle program fails every
  case.

## What the examiner read in the repository

`flex/census3/EXAMINER3.md`, `flex/PREREG3.md`, `flex/PREREG2.md`,
`flex/PREREG.md`; the templates `flex/census/ook/TASK.md`,
`flex/census2/c2/TASK.md`, `flex/census2/c2/hidden/accept.py`, the first
60 lines of `flex/census2/c2/hidden/README.md`, the first 80 lines of
`flex/census2/partB/can/hidden/README.md` (and directory listings of the
template folders); README.md lines 320 to 345 (the SDQ row and its
neighbours); in `test/test.py`, a grep for "sdq" and lines 8600 to 8680
(`test_sdq_bq2022a`, and the start of the next section); `test/sigrok.py`,
`test/extra_decoders.sh`, the listing of `test/extra_decoders/` and
`test/extra_decoders/sdq/`. Nothing under `examples/`, `host/`, `bin/`,
`hw/`, `src/`, `model/`, `fpga/`, `playground/`, no `.s` or `.hex`.

That test's docstring and body also show the repository's own device
timing (a 0 held 45 us, a presence pulse of 120 us), its ROM and memory
values and its read address. None of them is used: the device's timing
here varies over ranges taken from TI's table and the decoder's
thresholds, and the ROM, memory and addresses are this test's own. The
10 MHz clock, the 76 us slot (the decoder option) and P0 are taken from it
on purpose, as the brief allows, for comparison.

## Changes after review

The review (`../../REVIEW3_A.md`, sdq, item 4) found that the fixed case
"no device, then a device" ended with READ ROM then READ MEMORY from
0x7E, the same commands from the same address as the repository's test.
Its last transaction now reads from 0x7B, an address of this test's own;
"What the judge checks" above names the case's addresses. Nothing else
changed. `selftest.py 1 2 3` was run again and `selftest_output.txt`
overwritten: `SELFTEST PASS (0 wrong)`.
