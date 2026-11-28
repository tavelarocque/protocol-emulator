# Hidden test: I2C target

This folder is the examiner's side of round 2, Part B, line 5 of PREREG2's
list, "I2C: target" (census folder name `i2c_target`). The programmer gets
only the kit (`../../kits/i2c_target/`: `isa.md`, `pe_sim`, `TASK.md`) and
never sees this folder until the firmware is handed in. No firmware for the
chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal I2C target as pe_sim output (pins and rx lines), with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the sheet's example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output |
| `simcheck/pushloop.s` | a four-line program that is not I2C firmware, used once to see that `pe_sim` empties the RX FIFO at once |
| `README.md` | this file |

## Role: both (the chip is the target, a scripted controller drives the bus)

PREREG2's line is "I2C: target", one part, so nothing is left out. An I2C
target both receives (the address, the bytes written to it, START, repeated
START and STOP, the controller's ACK or NACK in a read) and drives SDA (its
ACKs, the bytes of a read), so the role is both. The controller is scripted
with `-stimulus`; it cannot react, so the sheet fixes its timing to the
cycle. The target follows SCL, so nothing about when the chip sends needs
fixing beyond "3 to 9 cycles after SCL falls".

## The judge's decoder: a deviation, and why

The brief says the judge is the decoder that judges the repository's own
chip-level test for the protocol. For the I2C target that test
(`test_thirdparty_i2c_controller` in `test/test.py`) uses no sigrok decoder
at all: it is judged by cocotbext-i2c's `I2cMaster` (the README's row says
"cocotbext-i2c's controller, 400 kHz"), a cocotb model that cannot run
under the census's rule of Python's standard library plus sigrok-cli. So
the judge is sigrok-cli 0.7.2's packaged `i2c` decoder (the one the
repository's own I2C controller tests decode with, packaged, not
`extra=True`), run with no SIGROKDECODE_DIR. `I2C_TARGET_DECODERS` in the
environment, if set, becomes SIGROKDECODE_DIR, for a run elsewhere. The
organiser should record this as a departure: the decoder is the natural
outside judge of I2C, but it is not the repository's judge of this
protocol.

`-P i2c:scl=SCL:sda=SDA -A i2c=start:repeat-start:stop:ack:nack:address-read:address-write:data-read:data-write:warnings`,
default `address_format` (shifted, 7-bit).

## What was taken from the repository

From the README's row: the role ("target") and the line rate (400 kHz),
and from its text that chip-level tests clock the chip at 10 MHz. From the
chip-level test, as the brief allows: that it judges with cocotbext-i2c and
no sigrok decoder, and the pins (SDA P0, SCL P1, both open-drain). Reading
that test also showed the repository's thread configuration and its host
words (the address pushed as the first TX word, an RX marker word, a
bit-reversed reply); none of that was used. Because the repository's host
pushes the target's address as a word, this sheet does not: the chip's
address is fixed (0x53), as most real targets' are, and the host words are
designed here from the role (TX: the bytes of reads; RX: 0x0100/0x0101 on
an ACKed address, each byte written, 0x0200 on a STOP after a transfer to
the chip). The controller's schedule, the cases and the address were
written from NXP UM10204, Fast-mode.

## Clock, pins, schedule

- Core clock 10 MHz, one cycle 100 ns; SCL 400 kHz, a period of 25 cycles,
  low 15 (tLOW 1.5 us, at least 1.3), high 10 (tHIGH 1.0 us, at least 0.6).
- P0 SDA open-drain (required); P1 SCL open-drain or input; P2 to P7
  inputs (required). Checked from `run_args.txt`; a pin given two modes is
  refused.
- The controller: first START at 200; SDA falls at S, SCL at S + 10
  (tHD;STA 1.0 us); clock j falls at S + 10 + 25j; its SDA changes 5 cycles
  after SCL falls (hold 0.5 us, setup 1.0 us); it releases SDA in the
  chip's clocks. After a transfer's last clock (fall at g): STOP is SDA low
  at g + 5, SCL up at g + 15, SDA up at g + 22 (tSU;STO 0.7 us), then 30
  cycles bus free (tBUF 3 us); repeated START is SDA released at g + 5, SCL
  up at g + 15, SDA down at g + 22 (tSU;STA 0.7 us). The run ends 200
  cycles after the last STOP.
- The chip: its SDA output may change only from f + 3 to f + 9 after a
  fall f of SCL (300 ns: the internal hold the specification requires of a
  device, stated in the sheet as the reason; 900 ns: tVD;DAT and tVD;ACK,
  Fast-mode). Between those windows it holds the level the clock needs: 0
  only for its ACKs and the 0 bits of the bytes it sends, 1 everywhere
  else. If P1 is open-drain, the chip's SCL output is 1 throughout.

Narrowings, each stated in the sheet with its reason: 7-bit addresses only
and no reserved address sent (0x08 to 0x77 only); no clock stretching (a
scripted controller cannot wait, and the simulated host never lets a FIFO
fill); no STOP or repeated START inside a byte; after a NACK the controller
always ends the transfer; writes of 0 to 8 bytes, reads of 1 to 8; one
controller.

## What the judge does

Eleven fixed cases (a probe of the chip; a probe of another address; the
sheet's register read; a three-byte write; a two-byte read; all zeros and
all ones both ways; all seven addresses one bit away from 0x53 in both
directions, ended by STOP and by repeated START; the address shifted,
reversed and in an unrelated form, and a write whose data are 0xA6 and
0xA7; eight bytes each way; repeated STARTs between every kind of transfer;
reads followed by a write and by a read after another address) and eight
seeded random ones (1 to 4 or 1 to 10 transfers, each a write of 0 to 8
bytes or a read of 1 to 8 to the chip, or a write or read to another
address, ended by STOP or, 35 percent of the time, repeated START; the last
by STOP). For each case:

- **The input is checked first.** The judge's own ideal target (SDA set 4
  cycles after each fall of SCL, the rx words at their ACKs and STOPs) plus
  the scripted controller must pass every check below, including the
  decoder's, so the stimulus is a real I2C bus to sigrok's decoder. A
  failure there is reported as `judge:`, never as the hand-in's.
- It builds the TX words (the bytes of the chip's reads) and the stimulus,
  runs `RUN_DIR/pe_sim run RUN_DIR/i2c_target.s -tx -stimulus -cycles` with
  the flags of `run_args.txt` (one line, `-config` and `-mode` only).
- **Waveform check**, from the chip's printed outputs: every change of its
  SDA output in a window f + 3 to f + 9; its SDA output in each hold
  between windows equal to the wanted level (the chip's bit in a clock, 1
  outside clocks); released at the end; its SCL output, if open-drain,
  never 0.
- **Decoder check.** SDA on the wire is the AND of the chip's output and
  the controller's level, SCL likewise (the chip's SCL output only if P1 is
  open-drain). Both go into a VCD at 10 MHz, one sample per cycle, exactly
  as the AND gives them. The annotations must equal, in order and nothing
  extra: `Start` or `Start repeat`, `Write`/`Read`, `Address write: XX` or
  `Address read: XX`, `ACK` or `NACK`, every `Data write: XX`/`Data read:
  XX` with its `ACK`/`NACK`, and `Stop`.
- **RX check.** The rx words equal the sheet's words for the run, in order,
  nothing extra.
- `RATE bytes=<data bytes written to and read from the chip>
  cycles=<the chip's first to last output change>` for the last passing
  case.

The judge makes **no adjustment** to what it hands the decoder: the VCD is
the wired-AND of the two sides, cycle by cycle. (Unlike round 1's `lpc`
and round 2's `c2`, nothing needed moving: sigrok's i2c decoder samples
SDA in the sample of SCL's rising edge, and the sheet keeps SDA still for
6 cycles before every rise.)

Decoder behaviour relied on, checked by the self-test: the decoder takes
the rising edge of SCL after an ACK that is followed by STOP or repeated
START as the first bit of a byte and then sees the STOP or repeated START
(its `FIND DATA` state), giving `Stop` or `Start repeat` with no byte;
the bare stimulus, with no chip, decodes as NACKs and `FF` reads, so the
decoder's verdict depends on the chip's own SDA.

## What the judge does not check

- The decoder looks for START and STOP only between bytes; inside a byte,
  an SDA change while SCL is high is invisible to it. The waveform check's
  windows catch any such change (a self-test fault), so nothing is missed.
- When the rx words are pushed: only their order. A firmware that pushes
  late passes, as long as it still meets the bus timing.
- A busy target, clock stretching, the general call, 10-bit addresses,
  a STOP inside a byte, more than one controller: never sent.
- What the firmware does with the TX FIFO beyond the bytes on the bus: a
  word taken too many after a NACK shows up only if a later read follows
  (the self-test's fault "a TX word taken after each NACK" fails on every
  case with two reads or more).
- The levels the chip writes on P2 to P7 (inputs, they drive nothing), and
  its P1 output bit when P1 is an input.
- `run_args.txt` may hold any configuration constants (`clkdiv`, bases,
  shift directions, timeouts); that is the chip's hardware, recorded in
  the hand-in.
- The judge runs `RUN_DIR/pe_sim`, whatever it is.

## Validation

    python3 -B selftest.py 1 2 3

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`).

- Interface and example: the judge's schedule for the sheet's register
  read has the sheet's falls (210 to 635, g = 660, repeated START at 682,
  692 to 1117, g = 1142), its STOP (1147, 1157, 1164), its run length
  1364, its first eleven stimulus lines, the TX word 0x00C5 and the RX
  words 0x0100, 0x0010, 0x0101, 0x0200; the probe words are as printed.
  The bare stimulus, with no chip, does not decode as the wanted bus.
- Waveforms: 31 waveforms on 3 seeds, 19 cases each, 1414 verdicts, all as
  expected. The 6 good ones pass on all 57 cases: the ideal; every change
  3, or 9, or alternately 3 and 9 cycles after SCL falls; SCL left as an
  input; every rx word pushed at the end. The 25 broken ones fail on every
  case they apply to: a sent bit flipped, the chip's address not ACKed,
  another address ACKed, a written byte not ACKed, SDA pulled low in the
  controller's ACK clock, an ACK held a clock too long, SDA left low at the
  end, every change 2 or 10 cycles after the fall, one change 10 after, a
  one-cycle glitch while SCL is high, SDA low in a START's hold, SCL
  stretched, bytes sent LSB first, a TX word taken after each NACK, a
  sniffer that never drives SDA, and nine rx faults (a STOP word missing,
  one after a repeated START, one after another address, an address word
  missing, a read marked as a write, a byte wrong, bit 15 set, a word too
  many, another address reported). Timing faults are caught by the
  waveform check, bus faults by both the decoder and the waveform check,
  word faults by the rx check.
- RATE: the span equals the ideal's own first-to-last SDA change on every
  case (seed 1's last case: `RATE bytes=4 cycles=875`).
- Hand-in rules: 4 good `run_args.txt` lines accepted, 12 bad refused (P0
  push-pull, P0 left as input, P1 push-pull, P2 driven, P3 open-drain, a
  pin given twice, `-tx`, `-stimulus`, `-cycles`, `-inputs`, the ambiguous
  `-c`, an unknown flag).
- The real simulator: the kit's `pe_sim` with two programs that are not I2C
  firmware (one idles; one pulls P0 low once). The command lines, the
  empty and non-empty TX files and the stimulus files were accepted, and
  every case failed cleanly, except that the idle program passes case 1,
  a probe of another address, where doing nothing is the right answer.
  Both end `ACCEPT FAIL`.

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes, and the
repository's own target (63 instructions, with stretching and a host-given
address) says the chip can. At 10 MHz a bit is 25 cycles, and the chip
sees SCL fall 2 cycles late, so a `wait` on SCL followed by `out pins`
changes SDA 4 cycles after the fall, inside 3 to 9. The tight part is the
start of each byte after an ACK: SCL is high for 10 cycles and the
controller's STOP or repeated START comes 7 cycles after the rise, so the
firmware must sample SDA at the rise and again before SCL falls (or wait
for the fall with a timeout) to tell a data bit from a STOP or repeated
START; the exact schedule makes that deterministic. There is no branch on
a pin, so each decision (address match, ACK or NACK from the controller,
STOP or data) costs a few instructions through a register or a timed wait
with timeout 0; with two scratch registers, the constant 0x53 (or 0xA6)
must be built with `set` and shifts or kept in one register. I expect 50 to
90 instructions, possibly over one page.
