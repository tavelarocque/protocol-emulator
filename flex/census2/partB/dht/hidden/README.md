# Hidden test: AM2302 / DHT22 and DHT11 reader

The examiner's side of round 2, Part B, for PREREG2's line 25, "AM2302 /
DHT22, DHT11: reader" (census folder name `dht`). The programmer gets only
the kit (`../../kits/dht/`: `isa.md`, `pe_sim`, `TASK.md`) and never sees
this folder until the firmware is handed in. No firmware for the chip was
written for this test, not even as a check, and no firmware of the
repository was read.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_rx.py` | an ideal reader in Python that stands in for `pe_sim run`: it reads the TX and stimulus files and prints `pins` and `rx` lines, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the sheet's example, every fault, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2 and 3 |
| `README.md` | this file |

## The role

The line names one part, a reader, and it is attempted whole; nothing is
left out. A reader of these sensors drives the line and reads the answer
on it: it pulls the shared open-drain data line low for the start signal,
lets go, and decodes the sensor's response, 40 bits and end. So in the
brief's terms the role is BOTH: the chip drives the line and reads a
scripted device's reply, and the task sheet fixes when the chip releases
each start signal so the script lines up. The repository's README row for
it ("reader: start pulse, 40 bits told apart by their length, and a flag
if the sensor stops answering") was used for the role only; its flag is
in the sheet because a reader that hangs on a missing sensor is not a
reader.

"AM2302 / DHT22, DHT11" is met with one firmware for both: the two
sensors use the same line protocol, and differ on the wire only in the
start signal they need (DHT11 at least 18 ms, AM2302 0.8 to 20 ms). The
sheet asks for 18 to 20 ms, which wakes both, and says why. The sensor
timing in the script is the AM2302 datasheet's ranges, which contain the
DHT11 datasheet's nominal values. Each case mixes readings "from" either
sensor; the difference shows only in how the decoder prints humidity and
temperature (its `device` option), and in the values chosen.

## Clock, pin, schedule

- Core clock 1 MHz, one cycle 1 us. The README's table gives no clock for
  this protocol, so it was chosen: the protocol's times are tens of
  microseconds (a 0 is 22 to 30 us high, a 1 68 to 75 us), and readings
  are 2 s apart, so 1 MHz keeps a run of five readings near 12 million
  cycles (about a second of simulation) while leaving 22 cycles or more
  for the shortest phase.
- P0 = DATA, open-drain, required and checked in `run_args.txt`. P1 to P7
  unused.
- Start signal 18000 to 20000 cycles low. Release of reading 0 at cycle
  30000 +-10; of reading k+1 at L(k) + 2010000 +-10, where L(k) is the
  last rising edge of the line in reading k (the sensor's final release;
  the rise after which it stopped; or, if it never answered, the ideal
  release R(k) itself, so errors do not add up). 2.01 s keeps every start
  signal more than 2 s after the one before (AM2302 datasheet: at least
  2 s between readings).
- The scripted sensor falls exactly 30 cycles after the ideal release, so
  20 to 40 us after the chip's actual release (DHT11 datasheet: 20 to 40
  us; AM2302: 10 to 200 us; the decoder needs at least 10). Then response
  low 75 to 85, high 75 to 85, each bit low 48 to 55 and high 22 to 30 (0)
  or 68 to 75 (1), end low 45 to 55, then released (AM2302 datasheet).
  The decoder's own windows (response 50 to 90, bit low 45 to 90, 0 high
  20 to 35, 1 high 65 to 80) contain all of these.
- A sensor may not answer, or may stop for good at the end of its response
  low or of the low phase of bits 1 to 39 (the line then stays high). It
  never stops while holding the line low or in bit 40.
- Run length N = L(last) + 2200000, past the time a further reading would
  be due, so a firmware that reads without being asked is caught.

## The host interface

- TX: one word 0x0001 per reading, nothing else.
- RX, a complete reading: five words, the bytes as they arrived (humidity
  high and low, temperature high and low, checksum), byte in bits 7..0,
  first bit in bit 7, bits 15..8 zero. The checksum byte is passed on as
  it arrived, right or wrong; checking it is the host's, as DCF77's
  parity was in round 1.
- RX, a reading the sensor did not complete: up to five byte words (not
  compared), then the flag 0x0100.
- Every word of reading k after the chip's release of that reading and by
  L(k) + 2000; each byte word of a complete reading no earlier than the
  rise that begins its byte's last bit.

The sheet says: "The host sends only the words defined above. All line
coding, framing and timing must be done by the firmware." The TX word says
only "read": the start signal and its length, the schedule, the bit
decision, the byte packing, the timeout and the flag are the firmware's.

## The decoder

sigrok-cli 0.7.2's packaged `am230x` (libsigrokdecode 0.5.3), because the
repository's chip-level test for this protocol decodes with
`trace.decode("am230x")` and no `extra=True`. It runs as
`sigrok-cli -i FILE -I vcd -P am230x:sda=SDA:device=am230x|dht11 -A am230x`
with SIGROKDECODE_DIR removed from the environment; `DHT_DECODERS`, if set,
names a decoder folder to use instead. Nothing in the decoder was changed.

What the judge requires of it, per reading: exactly `Start`, `Response`,
40 `Bit: b` lines, a `Byte: 0x..` after every eighth bit, `Humidity: ...`
after bit 16 and `Temperature: ...` after bit 32 (as the decoder computes
them for that device), `Checksum: OK` or `Checksum: not OK` as the script
intended, and `End`, in that order and nothing else. For a reading the
sensor stopped: exactly the part it sent (`Start`, `Response` if the
response high ended, the bits whose high phase ended, with their bytes
and values), and no `End`. For a sensor that never answered: nothing.

### The one adjustment: each reading is decoded on its own

The judge hands the decoder one window of the capture per reading, from
21000 cycles before that reading's ideal release to the same point of the
next reading (or the end of the run), each window starting with the line
high. The edges in it are those of the actual line, unchanged. Reason,
measured here: when the decoder meets a reading it cannot finish (a sensor
that never answered, or stopped), it resets on the next falling edge and
in doing so uses it up, and that edge is the next reading's start signal,
so it then misses a reading that is perfectly good. On whole captures of
the fixed cases "a sensor that does not answer, then one that does" and
"a sensor that stops part way" it reports 1 of 2 and 0 of 1 complete
readings. Decoded a reading at a time it reports every one. The
repository's own `test/sigrok.py` does the same for PS/2 (one frame per
call). The adjustment was in the judge before any programmer started.

## What the judge does

Eight fixed cases (the sheet's example at nominal times; an AM2302 below
zero then at 100 %; two DHT11 readings; all-zero and all-one bytes, one
with a wrong checksum; every time at its minimum, then at its maximum,
then by turns; a sensor that does not answer between readings that it
does, twice in a row once; a sensor that stops at bit 20, after its
response low, at bit 39 and at bit 1; wrong checksums passed on) and eight
seeded random ones (1 to 5 readings, either sensor, realistic or random
bytes, about 10 % wrong checksums, 12 % not answered, 12 % stopped at a
random point). For each:

1. **The stimulus first.** An ideal chip (start signal 19000 cycles,
   released exactly on time) plus the script must decode as above, and the
   script must keep the sheet's promises (first fall at R + 30, no level
   longer than 85 cycles inside a frame, nothing after L). A failure here
   is a `judge:` fault, never the programmer's.
2. It runs `RUN_DIR/pe_sim run RUN_DIR/dht.s -tx FILE -stimulus FILE2
   -cycles N` and the flags of `run_args.txt` (one line, `-config` and
   `-mode` only, P0 `od` required; anything else is a setup failure).
3. **Waveform check**, from the chip's P0 output: exactly one low pulse per
   reading and no other, each 18000 to 20000 cycles, each released within
   +-10 cycles of R(k); not low at the end.
4. **Decoder check** on the actual line (the chip's output AND the
   sensor's), one sample per cycle, a reading at a time.
5. **RX check**, reading by reading, with the time limits above, and
   nothing after the last reading's words.
6. `RATE bytes=<5 per complete reading> cycles=<first to last change of the
   line>` for the last passing case. The span includes the 2 s between
   readings, so it measures the schedule, not the firmware.

## What the judge does not check

- The values of the byte words a firmware pushes before the flag of a
  reading the sensor did not complete: only that there are at most five
  and bits 15..8 are zero. The host throws them away.
- How early the flag comes, beyond "after that reading's release".
- A sensor that stops while holding the line low, stops in bit 40, answers
  late, answers with a timing outside the AM2302 ranges, or a noisy line.
  The sheet promises none of these, so a firmware that breaks on them
  passes.
- DHT11 timing that differs from its nominal values (the script uses the
  AM2302's ranges for both sensors).
- How or when the chip samples the line: only the bytes it pushes.
- The bit decision is tested on 22 to 30 and 68 to 75 us; any threshold
  between 31 and 67 us passes.
- P1 to P7 (inputs, they drive nothing).
- The judge runs `RUN_DIR/pe_sim`, whatever it is; whoever runs it must
  put the real simulator there. `run_args.txt` may set configuration
  (`clkdiv`, `timeout`, `timeout_vector`, shift directions, autopush and
  so on): the chip's hardware, to be read with `notes.md` when hand-ins
  are compared.

## Validation

    python3 -B selftest.py 1 2 3

Result: `SELFTEST PASS`, 110 checks, nothing wrong (`selftest_output.txt`,
about 30 minutes on two cores; its last line, `exit 0`, was added by the
shell).

- Interface: the example's word 0x0001, R(0) = 30000, L(0) = 33984,
  N = 2233984, a second reading due at 2043984, the stimulus lines the
  sheet prints, bit 8 rising at 30772 and bit 40 at 33908, the five words,
  and the no-answer variant (stimulus `0 ff`, L(0) = R(0), next due at
  2040000) all equal the judge's. The sheet holds the host-words sentence
  and no em-dash.
- Results: the stand-in with 27 behaviours on 3 seeds, 81 verdicts. The 9
  that must pass do: the ideal; every release 10 early; 10 late; 10 early
  and late by turns; start signals of 18000 and of 20000; every word at
  the latest moment allowed; a stopped reading reported with the flag
  alone; the flag 1999 cycles after the last rise. The 18 broken ones all
  fail: one bit inverted; one release 11 late; one 11 early; a start
  signal of 17999; one of 20001; bytes put together LSB first; no flag;
  a flag after good readings too; the next reading timed from the release
  instead of the last rise; timed from the last bit's fall instead of the
  end's rise; the checksum computed instead of passed on; one reading more
  than asked for; bytes 2001 cycles late; the flag 2001 cycles late; a
  one-cycle low glitch on P0 inside a frame; a 1 only from 76 us high;
  five zero bytes instead of the flag; the last byte late.
- RATE: for the ideal the line equals the span worked out from the
  stand-in's own output on every seed.
- Hand-in rules: 4 good `run_args.txt` lines accepted; 10 bad ones (P0
  push-pull, P0 left an input, P1 open-drain only, `-tx`, `-stimulus`,
  `-cycles`, `-inputs`, an ambiguous `-c`, two lines, a flag with no
  value) are setup failures.
- The real simulator: the kit's `pe_sim` with two programs that are not
  reader firmware (one loops and writes no pin; one pulls P0 low and
  loops). It accepted the command line, the TX and stimulus files, and all
  16 cases of each failed cleanly, with no RATE line.

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes, and it
is a fair test, harder in its timekeeping than in its line protocol. The
line protocol is easy: wait for each rise, wait about 45 cycles, take the
pin into the ISR most significant bit first, and push every 8 bits; the
open-drain mode gives the shared line, and a timed `wait` on each edge
finds a sensor that stopped. What takes care is the schedule. The host
sends no numbers, so 19000 cycles for the start signal, about 45 for the
sample point, and 2010000 for the gap all have to be built from 5-bit
`set` values, delays, the `timeout` register or `clkdiv`, and the gap
needs two nested counters (or a counter around a timed wait). The release
must land within +-10 cycles of a place measured from the line's last rise
by three different routes (a complete reading, a reading cut off and
found by a timeout, a sensor that never answered, which is anchored to
the ideal release, not the last edge), so each route's cycle count has to
come out the same. One `timeout` value serves every timed wait, so the
stop-detection budget (more than 85, and early enough to flag within
2 ms) also shapes any delay built from it. The flag 0x0100 needs nine
bits in the ISR. A coarse `clkdiv` would make the release miss its
window after a sensor edge, so it must stay small. I expect a few tens
of instructions, inside one 64-word page.
