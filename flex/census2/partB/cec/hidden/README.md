# Hidden test: HDMI-CEC initiator

This folder is the examiner's side of round 2, Part B, for PREREG2 line 23,
"HDMI-CEC: initiator, reading each block's acknowledgement" (census folder
name `cec`). The programmer gets only the kit (`../../kits/cec/`: `isa.md`,
`pe_sim`, `TASK.md`) and never sees this folder until the firmware is
handed in. No firmware for the chip was written for this test, not even as
a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal CEC initiator as a waveform and rx-word generator, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the sheet's example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## Where the role, pins, clock and decoder come from

What was read in the repository, and only that: the README's protocol
table row for HDMI-CEC ("initiator: sends messages, reads each block's
acknowledgement, stops at a block that fails"), the README's note that most
chip-level tests clock the chip at 10 MHz, the lines of `test/test.py`'s
`test_hdmi_cec` that say how sigrok is run, and `test/sigrok.py`. From
them: the judge is sigrok-cli 0.7.2's packaged `cec` decoder (the test
calls `trace.decode("cec")` without `extra=True`, so no SIGROKDECODE_DIR),
on one channel, `cec`, which the test takes from bit 0 of the protocol
pins, so P0; `sigrok.Trace` samples at its default 10 MHz. The test also
asserts that the decoder warns about nothing, which this judge does too.
The test's follower model, host calls, addresses, payloads and timing were
not taken into the task sheet or this test: the sheet's interface,
example, follower script and schedule are written here from the HDMI
specification's CEC chapter (HDMI 1.3a Supplement 1 / HDMI 1.4 CEC): bit
timing, block structure, EOM, the ACK convention and its inversion for
broadcasts, signal free time, the 16-block limit.

The judge uses the packaged decoder folder by default; `CEC_DECODERS` in
the environment names another folder to use as SIGROKDECODE_DIR instead
(for example a copy, if the packaged one moves). The decoder is used
unchanged.

## Role chosen: both (the chip is the initiator and reads every acknowledgement)

The line names one part, the initiator, and the README row adds what it
does: sends messages, reads each block's acknowledgement, stops at a block
that fails. That is one thread's job and nothing is left out. On the wire
the chip drives every bit; a scripted follower pulls the line low in the
ACK bits it answers; the chip reads those from P0 and reports one word per
block. So the kind is "both", and the task sheet fixes when every edge
happens so the script lines up.

Narrowings, all stated in the sheet with their reason (one initiator, one
scripted follower): no arbitration and no line-free check before sending
(nobody else ever starts a message); no error-notification pulses; no
retries (the host sees which block failed and decides; the README row says
the initiator stops at a failed block); and edges within +-200 cycles
(+-20 us) of fixed places, far tighter than the specification's ranges,
because a scripted follower cannot follow a drifting initiator. The places
are the specification's nominal values: start bit low 3.7 ms of 4.5 ms,
data bits 2.4 ms, a 0 low 1.5 ms, a 1 low 0.6 ms, ACK sent as a 1, and the
signal free time of 7 bit periods ("present initiator sends another
frame") between messages. The first start bit is at 15 ms, more than the
5 bit periods a new initiator needs.

## Clock, pin, schedule

- Core clock 10 MHz, one cycle 100 ns.
- P0 = the CEC line, open-drain (required, checked in `run_args.txt`).
  P1 to P7 unused.
- Message m starts at S(m), S(0) = 150,000. Start bit falls at S, rises
  at S + 37,000. Bit j after it falls at S + 45,000 + 24,000 j and rises
  15,000 (a 0) or 6,000 (a 1, every ACK bit included) after its fall. Block
  b is bits 10b to 10b + 9: 8 bits MSB first, EOM, ACK.
- A message that sends k blocks: S(m + 1) = S(m) + 45,000 + 240,000 k +
  168,000. N = S(M) for M messages.
- The follower: in an ACK bit it answers, it pulls P0 low from place + 1,000
  to place + 15,000. It answers when a directed block is accepted and when
  a broadcast block is rejected.

## The host interface

- TX, per message: the block count n (1 to 16), then n words, one byte
  each (bits 7..0), the header block first.
- RX: one word per block sent, 1 accepted, 0 failed (broadcast sense
  applied), in order, nothing else.
- After a failed block the message's remaining words are still in the
  stream; the firmware must take and drop them.

The sheet says "The host sends only the words defined above. All line
coding, framing and timing must be done by the firmware." The words carry
the bytes and the message length. EOM is not in any word: the firmware
makes it from n by counting. The start bit, bit timing, ACK bits, reading
and interpreting the line (including the broadcast inversion), stopping
and dropping words, and the gaps are the firmware's.

## What the judge does

Six fixed cases (the sheet's example; two polling messages, one answered
and one not; two broadcasts, one accepted and one rejected at block 2;
directed messages failing at the header, in the middle and at the last
block, then one accepted; two 16-block messages of all ones and all zeros;
a 16-block message failing at its last block, then a broadcast rejected at
its header) and eight seeded random ones (1 to 4 messages, 1 to 16 blocks,
about 30 percent broadcasts, about 40 percent with a failing block at a
random place). For each case:

- **The stimulus is checked first.** An ideal initiator (every edge on its
  place) plus the scripted follower must decode, through the same decoder
  check, to exactly the wanted annotations. A failure here is a `judge:`
  fault, never the programmer's.
- It builds the TX words and the stimulus from the interface, runs
  `RUN_DIR/pe_sim` on `RUN_DIR/cec.s` with `RUN_DIR/run_args.txt` (one
  line, `-config` and `-mode` only, P0 od required; anything else is a
  setup failure).
- **Waveform check**, from the chip's P0 output (the `pins` lines, bit 0):
  released at cycle 0; exactly the scheduled edges, in order, each the
  right direction and within +-200 cycles of its place; nothing more (no
  bit after a failed block, no glitch between messages or after the
  last). Each low and high time is fixed by the places, so this covers the
  start bit's length, every bit's low time and period, EOM values, the ACK
  sent as a 1, stopping at the failed block and the signal free time.
- **Decoder check.** The line (the chip's output AND the follower's) is
  written as a VCD at 10 MHz, one sample per cycle, and
  `sigrok-cli -P cec:cec=cec -A cec` reads it. Its annotations must be,
  in order and with nothing extra: per message `ST`; per block sent its 8
  bit values, the byte (`0x..`), `EOM=N` or `EOM=Y`, `ACK` or `NACK` (the
  decoder applies the broadcast inversion itself); then the frame's bytes
  (`40:36`) and its result text, which must start `HDR: ` and end
  `| R: ACK` (every block accepted) or `| R: NACK`. Nothing in the
  decoder's warning row may appear (`Invalid pulse`, `Expected ...`,
  `ERROR`, `exceeds`, `below`, the same words the repository's test
  forbids).
- **RX check.** The `rx` words must be exactly one per block sent, 1 or 0
  as above, in order, nothing extra.
- `RATE bytes=<blocks sent> cycles=<first to last pin change>` for the
  last passing case. The span runs from the first start bit's fall to the
  last ACK bit's rise, so it includes the 16.8 ms gaps.

### Adjustments to what the decoder is handed

None to the waveform. Two things in how its output is read:

- The decoder's result text names the opcode from its own table and says
  `OPC: Invalid` for an opcode missing from it. That is not a warning about
  the line, so the warning check skips result texts (those starting
  `HDR: `), and the middle of a result text is not compared; its `HDR: `
  start and its `| R: ACK/NACK` end are.
- The decoder only sees the line, which the follower also pulls; its
  `ACK`/`NACK` are the follower's answers as read on the line, and the
  chip's own ACK-bit timing is checked from the chip's output by the
  waveform check.

### Decoder behaviour the judge relies on, measured here

- It classifies a pulse by its low time (start 3.5 to 3.9 ms, 0 1.3 to
  1.7, 1 0.4 to 0.8) and checks each bit's period (2.05 to 2.75 ms) except
  for ACK bits, where it checks only the minimum and then waits up to
  4.1 ms for the next fall. The run ends at least 16.8 ms after the last
  bit, so the last ACK is always processed.
- It inverts the ACK bit when the header's low nibble is 0xF, the same rule
  as the sheet's.
- After a NACK it ends the frame and waits for a start bit, so bits sent
  after a failed block would also show as decoder warnings.

## What the judge does not check

- When the chip reads P0 in an ACK bit: only that the words it pushes are
  right. Any read from about 0.6 ms (after its own release) to 1.5 ms sees
  the follower's answer; a read while the chip still pulls the line low,
  or after the follower lets go, gets the wrong answer in some cases and
  fails.
- When the rx words are pushed, beyond their order: any time in the run,
  although the sheet says after each ACK bit.
- Arbitration, line-free checks, retries and error pulses: not exercised.
- What the firmware does with words that break the interface: never sent.
- The levels the chip writes on P1 to P7 (inputs, they drive nothing).
- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must put
  the simulator into the run folder.
- `run_args.txt` may hold configuration constants (`clkdiv`, `timeout`,
  bases, shift directions and so on). That is the chip's hardware, not the
  instruction set; read the configuration line with `notes.md` when
  hand-ins are compared.

## Validation

    python3 -B selftest.py 1 2 3 7 11

See `selftest_output.txt` and the summary below.

Result: `SELFTEST PASS`, nothing wrong.

- Interface: `tx_words` and `rx_words` give exactly the words printed in
  the sheet for its three examples (0x0002, 0x0040, 0x0036 and 1, 1; the
  unanswered poll 0x0001, 0x003B and 0; the message failing at its third
  block, with three blocks sent and words 1, 1, 0).
- Example: the sheet's table (every fall and rise named in it), its bits,
  its stimulus file and N = 843,000 equal the judge's schedule and
  stimulus; the ideal line decodes as `40:36`, STANDBY, `R: ACK`.
- Waveforms: 64 verdicts on 5 seeds, all as expected. The 5 that must
  pass do, on every seed (25 verdicts): the ideal; every edge 200 cycles
  late; every edge 200 early; falls and rises alternately 200 late and
  200 early; rx words all pushed at the end of the run. The 19 broken ones
  all fail on seed 1, and five of them (flipped bit, one bit 201 cycles
  late, not stopping, broadcast read as directed, not dropping the rest of
  a failed message) again on seeds 2, 3, 7 and 11 (39 verdicts): one
  information bit flipped; bytes LSB first; one bit 201 cycles late; a bit
  period of 24,001 cycles (caught only where it adds up past 200, in the
  16-block case); start bit low 3.6 ms and a 0 low 1.4 ms (both inside the
  decoder's windows, caught by the place check); EOM never set; EOM in
  every block; ACK sent as a 0; going on after a failed block; broadcast
  acknowledgements read as directed ones; the raw line level pushed; an rx
  word missing; an extra one; a signal free time of 6 bit periods; the
  first start bit at 14 ms; a one-cycle glitch after the last message; the
  rest of a failed message read as a new one; a one-cycle release inside
  each ACK bit. Timing faults are caught by the waveform check, coding
  faults by it and the decoder, reading faults by the rx check.
- RATE: for the ideal, the line equals the span of the generator's own
  output on every seed (seed 1: `RATE bytes=17 cycles=4746000`).
- Hand-in rules: 14 `run_args.txt` files; the 4 good ones are accepted;
  the 10 bad ones (P0 push-pull, P0 not set, P0 input, `-tx`,
  `-stimulus`, `-cycles`, `-inputs`, an ambiguous `-c`, two lines, `-s`)
  are refused.
- The real simulator: the kit's `pe_sim` with two programs that are not
  CEC firmware (one loops and writes no pin; one pulls P0 low once and
  loops). The simulator accepted the command line, word files and stimulus
  files, and all 14 cases of each failed cleanly, with no RATE line.

The first run of the self-test found one fault, in the generator and not
the judge: when `pushlate` pushed every word in the same cycle, its sort
put the words in the wrong order. Fixed by keeping their order; the
judge did not change.

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes, and it
is a fair test. Every place is a multiple of 1,000 cycles, so with
`clkdiv` 1000 (one tick = 0.1 ms) a write lands one cycle after a tick,
well inside +-200; a bit is 24 ticks, a 0 low 15 ticks and a 1 low 6, the
start bit 37 of 45, the gap 168, and the delay field (up to 15 ticks)
times most of them in one or two instructions, leaving X and Y for the
block counter and other state. P0 is both the `set`/`out` pin and the
`in`/`wait` pin; reading the ACK at about 10 ticks is one `in pins, 1` or
a `wait` with timeout 0, whose vector is a branch on the line's level.
The work is in three places: keeping every path of a bit (0, 1, EOM, ACK,
the block boundary with its `pull`, the message boundary) the same number
of ticks; deciding broadcast from the header's low nibble without an AND
instruction (shifting the header out bit by bit and following the last
four bits in the flow of control, or comparing against a register); and,
after a failure, pulling and dropping the rest of the message's words
before the next count word. At 10 MHz there are 2,400 instructions of time
per bit, so speed is no issue; the risk is registers and path lengths,
which a programmer can trade against program length in 256 words.
