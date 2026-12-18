# Hidden test: UART receiver, 8N1, rate set by the host

The examiner's side of round 3, Part B, for PREREG3 Part B line 1: "UART:
receiver, 8N1, rate set by the host, the sender's clock up to 3% off
(`uart`)". The programmer gets only the kit
(`/Users/tavelarocque/census3-kits/uart/`: `isa.md`, `pe_sim`, `TASK.md`)
and never sees this folder until the firmware is handed in. No firmware for
the chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_rx.py` | an ideal 8N1 receiver in Python that stands in for `pe_sim`: it reads the judge's TX file and stimulus file and prints "rx" lines, with named faults. Not chip firmware, and it shares no code with `accept.py` |
| `selftest.py` | checks the judge: the interface, every result, the RATE line, the hand-in rules, the real simulator, sigrok on many more lines |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## The role

RECEIVE, as PREREG3's Part B fixes it, and nothing is left out of the line:
8N1, the rate set by the host at run time, the sender's clock up to 3% off.
The chip drives no pin. One pin is used, and the slowest bit (10000 cycles)
and the fastest (32 cycles) are both far inside what the chip can time, so
the protocol is not out of reach.

## Clock, pins and host words, as TASK.md states them

- Core clock 10 MHz, one cycle 100 ns. Chosen here: the README's protocol
  table row for UART gives no pins, clock or rate, and its judge is
  cocotbext-uart, not the decoder PREREG3 names.
- P0 is the line, an input (required: a `-mode` making P0 push-pull or
  open-drain is refused). P1 to P7 are not connected; the stimulus holds
  them at 1 and the judge ignores every pin output.
- TX: one word, D, the nominal bit time in cycles, 32 to 10000 (312,500 to
  1,000 baud; 87 is 115,200 and 1042 is 9,600). It is configuration, like
  a UART's divisor register: it is not a line level, a pre-coded bit or
  anything the protocol computes, and the firmware must derive every
  timing from it. If a thread-1 program is handed in, thread 1 gets the
  same word through `-tx1`.
- RX: one word per frame on thread 0, in order: bits 7..0 the byte, bit 8
  set when the stop bit was low (framing error), bits 15..9 zero. A break
  is one word, 0x0100. Thread 1 must push nothing. The sheet's example:
  'H', 'i', a break, 0x80 with a low stop bit, '!' give 0x0048, 0x0069,
  0x0100, 0x0180, 0x0021.
- Each word is due between the cycle its frame's stop bit begins and 2 D
  cycles after the frame ends (10 T after the falling edge; for a break,
  where the line goes high).
- The sheet says: "The host sends only the words defined above. All line
  coding, framing and timing must be done by the firmware."

UART's only check is the stop bit, so the damaged cases are frames with a
low stop bit and breaks; the sheet says what the chip reports for each.
There is no answer on the wire.

Narrowings, each in the sheet with its reason: 8N1 only (the PREREG3 line);
D from 32 to 10000 (covers 1,200 to 230,400 baud; 32 is the chosen top); the
3% is the sender's whole error and the line is otherwise clean (no glitches
or false start bits; the PREREG3 line names only the clock); the 2 D
deadline is the test's choice.

## The judge's decoder

sigrok's `uart`, as packaged with sigrok-cli 0.7.2 (libsigrokdecode 0.5.3;
on this machine `/opt/homebrew/share/libsigrokdecode/decoders/uart/pd.py`),
unchanged, so there is no `PORT.diff`. `accept.py` runs it with sigrok-cli's
own search path: it removes `SIGROKDECODE_DIR` from the environment, and
`UART_DECODERS` overrides that (a folder to use, or empty to leave the
environment as it is). The call is

    sigrok-cli -i p0.vcd -I vcd -P uart:rx=P0:baudrate=B:data_bits=8:parity=none:stop_bits=1.0:bit_order=lsb-first:format=hex
               -A uart=rx-data:rx-warnings:rx-break --protocol-decoder-samplenum

What it is handed, and every adjustment:

- The stimulus line itself (P0 only), as a VCD with `$timescale 100 ns`,
  one sample per cycle, every change at the cycle the stimulus file gives,
  ending at the run's last cycle. Nothing is shifted, inverted or
  filtered.
- B is the nominal rate the host set, 10,000,000 / D, rounded to a whole
  baud because the decoder's option is an integer (at most 0.05% off,
  at D = 10000). The decoder is not told the sender's real rate: it reads
  every line at the nominal rate, as a receiver would, which shows the 3%
  lines are readable at all.

What the decoder does, which shaped the judge: it samples each bit at the
middle of a nominal bit counted from the falling edge, reports a "Frame
error" when the stop bit reads 0, and a "Break condition" when the line
was low for at least one nominal frame (10 D). So a frame with a low stop
bit and data 0x00 (ten low bits, 10.3 D with a slow sender) would also
read as a break: the judge never makes one, and the sheet says so.

## What the judge checks

For 9 fixed cases and 8 seeded random ones it:

1. Builds the line: 8N1 frames with every edge at the whole cycle nearest
   `start + k T`, T from 0.97 D to 1.03 D (one T per case); idle of 0 to
   20 D cycles between frames (back to back often); frames with a low stop
   bit (high again at 10 T, then high for at least D); breaks of 12 D to
   40 D cycles (then high for at least D); the first start bit at cycle
   1000 to 1000 + 3 D. Random cases draw D log-uniformly from 32 to 10000,
   T at either 3% extreme 30% of the time and uniformly between otherwise,
   and 1 to 14 events (1 to 5 above D = 2500), about 10% of frames with a
   low stop bit and 6% breaks.
2. Requires sigrok, at the nominal rate, to read exactly one data
   annotation per frame or break, equal to the case's byte (0x00 for a
   break), a "Frame error" exactly on frames with a low stop bit and on
   breaks, a "Break condition" exactly on breaks, and no other warning.
   Each annotation is given to the frame whose span (falling edge to end,
   plus D/2) holds its middle.
3. Refuses a `run_args.txt` of more than one line, or with any flag but
   `-config`, `-mode`, `-sampler`, `-bypass`, `-config1` and
   `-thread1 uart_t1.s` (prefixes resolved as `pe_sim` resolves them,
   ambiguous ones refused, each flag with a value), or with P0 made
   anything but an input. `-thread1` must name `uart_t1.s`, which must
   exist; the judge passes its full path and adds `-tx1`.
4. Runs `RUN_DIR/pe_sim run RUN_DIR/uart.s -tx FILE -stimulus FILE2
   -cycles N` and the hand-in's flags, in RUN_DIR, with N the last frame's
   end + 4 D + 2000.
5. Requires the "rx" words to be exactly the expected words, in order,
   none missing and none extra (also in the 4 D + 2000 cycles after the
   last frame), each pushed from the cycle its stop bit begins to 2 D after
   its frame ends; and no "rx1" line at all.

The fixed cases: 115,200 baud with an exact sender ("Hello, UART!");
D = 32 with the sender 3% fast and 3% slow, 12 frames back to back each;
D = 10000 with the sender 3% fast and 3% slow (the slow one starting at the
latest allowed cycle); framing errors with the sender 3% slow (low stop bit
after a data bit 7 of 1 and of 0, back to back with good frames); breaks of
12 D, 40 D and 15 D with the sender 3% fast, two breaks in a row; D = 33 (3%
fast) and D = 47 (3% slow) with everything mixed, back to back.

After the case lines it prints, for the last passing case,
`RATE bytes=<words> cycles=<P0's first change to its last>`. A simulator
error or an exception in the judge is a failure, never a pass.

## What the judge does not check

- The judge runs `RUN_DIR/pe_sim`, whatever it is: whoever runs it must put
  the kit's simulator in the run folder.
- `run_args.txt` may set configuration registers, the bit sampler and
  SYNC_BYPASS (`-bypass` takes P0's two-cycle synchroniser away, which on
  silicon is unsafe for an asynchronous line; in the simulator it only
  removes a fixed delay). Those are hardware settings; read `notes.md` and
  the line when hand-ins are compared. None of them can follow a rate that
  changes per run, which is what the host's word is for.
- A clean line only: no glitches, noise, false start bits, slow edges or
  jitter beyond the half-cycle rounding of each edge; the sender's T is
  constant within a run. No parity, no other frame formats, no rate change
  within a run.
- Pins the firmware drives (other than P0's mode) are not looked at.
- The host is never slow: the simulator pops the RX FIFO every cycle.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, 111 checks, none wrong (`selftest_output.txt`,
about a minute).

- Interface: `accept.word` gives the sheet's example words, and TASK.md
  prints them and the host-words sentence.
- Results: 12 behaviours on 5 seeds, 60 verdicts, all as expected. The
  three that must pass do: the ideal receiver; one sampling 0.4 D into each
  bit instead of 0.5 D; one pushing 11.5 D after the falling edge (near the
  deadline). The nine broken ones all fail: one bit inverted (one wrong
  bit); sampling 0.8 D into each bit (the 3% tolerance broken: fails the
  fast-sender cases); waiting to the nominal end of the stop bit before
  looking for the next start bit (fails back-to-back frames from a fast
  sender); never reporting a framing error; not waiting for the line to go
  high after a low stop bit (several words per break); pushing 12.5 D after
  the falling edge (the deadline broken); the last word dropped; one word
  extra; a word from thread 1. No verdict came from the stimulus check.
- RATE: equal to the figure from the last case's own stimulus, every seed.
- Hand-in rules: 11 allowed `run_args.txt` lines accepted, 25 refused
  (every test-given flag, ambiguous and unknown flags, `-lines`, `-help`,
  P0 as push-pull or open-drain in five spellings, a wrong or missing
  thread-1 file, a flag without a value, a bare value); end to end, every
  hand-in flag at once passes the ideal receiver, and three bad files are a
  setup failure.
- The real simulator: the kit's `pe_sim` with a one-instruction program
  that loops on itself (not UART firmware), on thread 0 alone and with a
  thread-1 program, `-config1`, `-sampler`, `-bypass` and `-mode 1=pp`:
  the command lines, TX files and stimulus files were accepted and all 17
  cases failed cleanly ("0 words pushed"), with no RATE line.
- sigrok on the line: the fixed cases and the random cases of seeds 1 to
  40, 329 lines, all read as the cases mean them.

## What was read

In the repository: `flex/census3/EXAMINER3.md`, `flex/PREREG3.md`,
`flex/PREREG2.md`, `flex/PREREG.md`; the templates
`flex/census/ook/TASK.md`, the first 80 lines of
`flex/census/ook/hidden/selftest.py`, `flex/census/dcf77/TASK.md`,
`flex/census/dcf77/hidden/README.md` and `accept.py`,
`flex/census2/partB/can/TASK.md` and the first 150 lines of its
`hidden/README.md` (the folder listings of `flex/census2/c2` and these, but
no `.s` file); `test/sigrok.py`. A `grep -i uart` of `README.md` (which
gave the table row) and of `test/test.py`: its matching lines included
names of firmware constants (an origin, a timeout vector) and the 625 kbaud
of a third-party test; none of that was used, and no firmware was opened.
A listing of `flex/census3/` showed its file names; nothing else there was
opened. Outside the repository: the kit's `isa.md` and `pe_sim run -help`,
and the packaged `uart` decoder's `pd.py`.

## Is a solution feasible on the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes, with
care at the fast end. Everything is counting from one falling edge: wait
for P0 low, wait half a bit, then nine times a full bit, sampling each.
The counts come from D at run time through X/Y loops, as `isa.md`'s own
table says the chip does ("counter loops on X/Y with the count supplied by
the host at run time"); half of D comes from shifting it through the OSR;
the loop overhead has to be taken off D with `jmp x--` steps, as there is
no subtract; the ISR threshold can count the 8 data bits. There is no jump
on a pin, so the stop-bit test needs a read of the pins into a register or
a timed wait with a zero budget; a break needs only a wait for the line to
go high. The bit sampler and `clkdiv` are fixed in `run_args.txt` and
cannot follow a rate set per run, so they help little. The hard case is
D = 32 with the sender 3% fast and frames back to back: the stop bit's
middle comes about 0.2 D (6 cycles, plus the rounding) before the next
start bit, so the stop check, the push and the return to the start-bit
wait must take only a few cycles, and the overhead correction has to be
exact to a cycle or two. A program of 20 to 30 instructions should do it.
