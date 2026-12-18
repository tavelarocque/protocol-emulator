# Hidden test: PS/2, the host receiving a keyboard's scan codes

The examiner's side of round 3, Part B, for PREREG3's line 15, "PS/2: host
receiving a keyboard's scan codes (`ps2`)", drawn tenth
(`flex/census3/B/ORDER3.md`). The programmer gets only the kit
(`/Users/tavelarocque/census3-kits/ps2/`: `isa.md`, `pe_sim`, `TASK.md`)
and never sees this folder until the firmware is handed in. No firmware
for the chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_rx.py` | an ideal PS/2 host receiver in Python that reads a stimulus file and prints "rx" lines as `pe_sim` would, with named faults. Not chip firmware, and it shares no code with `accept.py` |
| `selftest.py` | checks the judge: the interface, the stimulus against the sheet's timing, every result, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## The role

RECEIVE, as the line fixes it: the chip is the host and only listens. The
keyboard drives CLOCK and DATA; the chip drives neither. PS/2's
device-to-host direction needs no answer on the wire (there is no
acknowledge bit from the host), so nothing of the role is left out of what
the decoder judges. Two things a real host also does are left out, both
stated in the sheet with their reason:

- **No Resend on a parity error.** A real host answers a bad parity by
  sending 0xFE to the keyboard. That is host-to-device transmission, which
  is not the role, and a scripted keyboard could not react to it. The
  chip reports the error in bit 8 of the word instead.
- **No inhibit.** The host never holds CLOCK low, so no frame is cut off
  and resent. P0 and P1 must be inputs (checked in `run_args.txt`).

Limits stricter than the specification, each in the sheet with its reason:
idle time between frames at most 20 ms (the run's length; the sheet says
not to rely on it), and each word due within 100 us of the stop bit's
falling edge (the specification has no host-side deadline; this ties each
word to its frame).

## Clock, pins, host words

- Core clock 10 MHz, one cycle 100 ns, 10 cycles a microsecond. The
  README's protocol table row for PS/2 ("host, both directions", 11 + 21
  instructions, "sigrok's PS/2 decoder") gives no clock or pins; Part B
  does not require them. 10 MHz gives the stimulus 100 ns resolution to
  place edges inside the specification's microsecond limits, and keeps
  runs under 5 million cycles.
- P0 is CLOCK, P1 is DATA, both inputs; P2 to P7 read 0.
- No TX words. RX words on thread 0's FIFO: one per frame, in order; bits
  7..0 the byte as received (first data bit lowest), bit 8 set when the
  parity is wrong (an even number of ones in the 8 data bits and the
  parity bit), bits 15..9 zero. The sheet's examples: Enter pressed and
  released gives 0x005A, 0x00F0, 0x005A; with the 0xF0 frame's parity bit
  inverted, 0x005A, 0x01F0, 0x005A. Thread 1 must push nothing.
- Each word is due between the frame's tenth falling edge of CLOCK (the
  parity bit) and 1000 cycles after its eleventh (the stop bit).
- The sheet says: "The host sends only the words defined above. All line
  coding, framing and timing must be done by the firmware." Here that
  means finding each frame, taking the bits on the keyboard's clock,
  assembling the byte and checking the parity.

## The timing the stimulus uses

From the public PS/2 specification (the IBM PS/2 technical reference's
keyboard interface timing, as Adam Chapweske's widely used description of
the protocol gives it), all of it enforced on the stimulus and stated in
the sheet:

- every low phase of CLOCK 30 to 50 us, every high phase inside a frame
  30 to 50 us (10 to 16.7 kHz), each phase independent;
- DATA changes only while CLOCK is high, at least 5 us after the rise and
  5 to 25 us before the next fall;
- the start bit: DATA falls 5 to 25 us before CLOCK's first fall;
- idle (both lines high) at least 50 us from a frame's last rise to the
  next frame's DATA fall.

## The judge's decoder

PREREG3 names `ps2`. It is packaged with sigrok-cli 0.7.2 (libsigrokdecode
0.5.3), so the packaged one is used: `accept.py` removes
`SIGROKDECODE_DIR` from sigrok-cli's environment, and `PS2_DECODERS`, if
set and not empty, is passed as `SIGROKDECODE_DIR` instead. It runs
`sigrok-cli -i FILE.vcd -I vcd -P ps2:clk=clk:data=data -A ps2
--protocol-decoder-samplenum` on a VCD at 10 MHz (one sample per cycle),
channels named as the repository's test names them (`clk`, `data`). The
decoder is unchanged, so there is no diff. Its source, read in full, is
`/opt/homebrew/share/libsigrokdecode/decoders/ps2/pd.py` on this machine.

What it does, which shaped the judge:

- It takes a bit at every falling edge of `clk`, ignores a 1 when it is
  waiting for a start bit, and checks odd parity ("Parity OK" or "Parity
  error"). It does not check the stop bit (it only reports it) and has no
  idea of an idle bus or of timing.
- It emits a frame only at the falling edge after the stop bit, and takes
  that edge as a twelfth bit that it throws away.

**The one adjustment to what the decoder is handed** (its copy only; the
chip's stimulus is never changed): after each frame's last rising edge of
CLOCK, one extra low pulse of CLOCK, from 10 us to 20 us after that edge.
Without it the decoder would eat the next frame's start bit (`selftest.py`
was used to confirm this: without the pulse, sigrok misreads the second
frame of the fastest case). The idle time is at least 50 us, so the pulse
never touches a frame. The repository's `test/sigrok.py` does the same
thing a different way, by handing each frame alone followed by one more
falling edge.

## What the judge does

For each of 16 cases (eight fixed, eight from the seed) it:

1. builds the keyboard's frames and the stimulus file (bit 0 CLOCK, bit 1
   DATA, the first line `0 03`);
2. has sigrok's decoder read the two lines (with the adjustment above) and
   requires its annotations to be exactly, for every frame in order, the
   11 bits, "Start bit" at the frame's first falling edge of CLOCK,
   "Data: xx" with the intended byte, "Parity OK" or "Parity error" as
   intended, and "Stop bit", and nothing else. A case the decoder reads
   otherwise is a fault in the test (it is reported as `stimulus:`);
3. refuses a `run_args.txt` that is not one line of `-config`, `-mode`,
   `-sampler`, `-bypass`, `-config1` and `-thread1 ps2_t1.s` (each with a
   value; any unambiguous prefix, as `pe_sim` takes them), that has a
   `-mode` value not matching `^[0-7]=(pp|od|in)$` (case-insensitive; the
   sheet says so), that gives
   `-stimulus`, `-cycles`, `-inputs`, `-tx` or `-tx1`, that makes P0 or
   P1 push-pull or open-drain, or that names any `-thread1` file but
   `ps2_t1.s` or names it when it is missing. `-lines` and `-help` are
   refused as "anything else" (the brief lists the six flags above);
4. runs `RUN_DIR/pe_sim run RUN_DIR/ps2.s -stimulus FILE -cycles N` and
   the flags of `run_args.txt` (with `ps2_t1.s` as a full path), in
   RUN_DIR. N is the last rising edge of CLOCK plus 20000 cycles;
5. requires the `rx` words to equal the expected words, in order, none
   missing or extra, each inside its window, and no `rx1` word at all.

The fixed cases: Enter pressed and released on a steady 12.5 kHz clock
(36 us low, 44 us high, 12 us start setup, DATA anywhere in its window);
the fastest clock (30/30 us) with DATA changing at the earliest (5 us
after the rise), a 5 us start setup, every idle 50 us and the first frame
at 100 us; the slowest clock (50/50 us) with DATA 25 us before the fall, a
25 us setup, idles of 5 to 20 ms (20 ms reached) and the first frame at
2 ms; an asymmetric clock (30/50 and 50/30 us in turn) with DATA 5 us
before the fall, idles 50 us; wrong parity bits on four of eight frames
(0x29, 0x00, 0xFF, 0x80) with every phase random; the Pause key's eight
bytes back to back at 50 us idle; 24 bytes with every phase 30 or 50 us
at random and one wrong parity; and a single byte with a wrong parity.
The random cases have 1 to 24 frames of random bytes or real scan code
sequences, about one frame in eight with a wrong parity, a clock either
steady per frame or varying phase by phase, DATA changes, setups and
idles drawn from their whole ranges (15 % of idles at 50 us, 15 % from
3 to 20 ms).

After the case lines it prints, for the last passing case, `RATE
bytes=<frames> cycles=<first to last change of the lines>`. The rate is
the keyboard's, set by the stimulus, so this line measures nothing about
the firmware. A simulator error or an exception inside the judge is a
failure, never a pass.

## What the judge does not check

- Pins the chip drives, beyond requiring P0 and P1 to be inputs: an input
  pin drives nothing, so P0 and P1 cannot be pulled low, and P2 to P7 are
  not connected.
- Framing errors, glitches, a frame cut short, host inhibit, host-to-device
  commands: none are presented, so a firmware that does not check the stop
  bit, or that breaks on noise, still passes.
- Where in a bit the chip samples DATA. DATA is stable from 5 us before
  each falling edge to 5 us after the following rise, so sampling on the
  rise passes (a self-test entry shows it); sampling later than 5 us after
  the rise fails where DATA changes early.
- `run_args.txt` may set configuration registers and the bit sampler;
  those are recorded in the hand-in, not judged.
- The host is never slow: the simulator pops the RX FIFO every cycle.
- The judge runs `RUN_DIR/pe_sim`, whatever it is; whoever runs it must
  put the real simulator there.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`, about one
minute).

The stand-in simulator (`ideal_rx.py` behind a wrapper named `pe_sim`)
reads the judge's stimulus file and decodes it from the edges alone; it
never sees the bytes the judge put in. So the ideal passing means the
judge's stimulus, its expected words, the stand-in's reading of the sheet
and sigrok's decoder all agree.

- Interface: `accept.word` gives both of the sheet's examples, and the
  sheet prints them, its frame of 0x5A, and the host-words sentence; the
  sheet has no em-dash.
- Stimulus: on seeds 1 to 20 (and the five above), every case's stimulus
  file, read separately from the judge's generator, keeps every timing
  rule of the sheet, and each seed's cases reach every extreme (30 and
  50 us phases, 5 and 25 us setup, DATA 5 us after the rise and 5 and
  25 us before the fall, 50 us and 20 ms idle, first frame at 100 us and
  2 ms, a wrong parity). sigrok's decoder reads every case of seeds 1 to
  20 as intended.
- Results: 16 behaviours on 5 seeds, 80 verdicts, all as expected. The
  four that must pass do, on every case: the ideal (word 2 cycles after
  the stop bit's fall), the earliest allowed push (at the parity bit's
  fall), the latest allowed (100 us after the stop bit's fall), and taking
  bits on CLOCK's rise. The twelve broken ones all fail: one word 100.1 us
  late; one word a cycle early; one data bit inverted; the byte assembled
  most significant bit first; wrong parity never reported; even parity
  instead of odd; a receiver that ignores CLOCK and samples every 80 us
  from the start bit (a timing tolerance broken: it fails the fastest,
  slowest and varying-clock cases, 10 to 12 of 16); one that takes DATA
  6 us after CLOCK rises (fails where DATA changes at 5 us); one that
  ignores CLOCK for 100 us after a frame (fails the 50 us idles); the last
  word dropped; one word extra; every word also on thread 1. No verdict
  came from the stimulus check.
- RATE: for the ideal, the line equals the figure worked out from the
  last case's own stimulus, on every seed.
- Hand-in rules: six good `run_args.txt` files (empty; `-config`;
  shortened `-mo`, `-th`, `-samp`, `-by`; `-sampler` with `-bypass`;
  `-config1` with `-thread1 ps2_t1.s`, `./ps2_t1.s`) were accepted, eighteen
  bad ones were each refused as a setup failure (`-stimulus`, ambiguous
  `-s`, `-cycles`, `-inputs`, `-tx`, `-tx1`, `-lines`, `-help`, ambiguous
  `-c`, P0 open-drain, P1 push-pull, the mode values `0x0=pp`, `+0=od` and
  `01=Od`, `-thread1 other.s`, `-thread1
  ps2_t1.s` with no such file, two lines, a flag with no value).
- The real simulator: the kit's `pe_sim` behind a wrapper, with a
  one-instruction program that loops on itself (not PS/2 firmware), once
  with only pin modes and once with every allowed flag (`-config`,
  `-mode`, `-sampler`, `-bypass`, `-config1`, `-thread1` with the same
  idle program). It accepted every command line and stimulus file, and
  all 16 cases failed cleanly ("0 words pushed"), with no RATE line.

## What was read

From the repository: `flex/census3/EXAMINER3.md` (the brief),
`flex/PREREG3.md`, `flex/PREREG2.md`, `flex/PREREG.md`; the templates
`flex/census/ook/TASK.md`, `flex/census/dcf77/TASK.md`,
`flex/census/dcf77/hidden/README.md`, `accept.py` and `selftest.py`, the
first 50 lines of its `selftest_output.txt`;
`flex/census2/partB/can/TASK.md` (its first 2 KB were shown) and
`hidden/README.md`, the first 80 lines and `args_problem` of its
`accept.py`. File listings of those template folders showed the names of
hand-in `.s` files (`dcf77.s`, `can.s`); none was opened. `flex/census2/c2/`
was listed but nothing in it was opened. `README.md`: a search for "ps2"
printed the protocol table's PS/2 row (line 299) and one line of prose
(line 368). `test/test.py`: a search for "ps2" printed its matching lines,
and lines 2586 to 2602 were read for the decoder call; those lines show
the repository test's expected frames (host commands and keyboard
replies) and its parity-forcing check. None of its bytes was taken: an
earlier draft used the 'A' key (0x1C) and the codes 0xAA and 0xFA, which
also appear there, and they were replaced by Enter (0x5A), Space (0x29)
and others before the final self-test. 0xF0 (the break prefix) remains,
as every set-2 key release has it. `test/sigrok.py` was read (lines 1 to
60 and 100 to 273), for how decoding is run; nothing was copied, the
extra-pulse idea aside, which is described above. `test/extra_decoders.sh`
was not needed (the decoder is packaged). The decoder's source as above.
Nothing under `examples/`, `host/`, `bin/`, `hw/`, `src/`, `model/`,
`fpga/`, `playground/` or `docs/`, and no `.s`, `.hex` or firmware image,
was opened. The kit's `isa.md` and `pe_sim run -help` were read. No
firmware was seen in any output.

## Feasibility, in the examiner's view

Feasible on one thread of the documented chip, with room to spare. The
line is slow: the shortest CLOCK phase is 30 us, 300 cycles, and DATA is
stable for at least 40 us around each falling edge, so a thread that
waits for CLOCK to fall (`wait 0 pin 0`), reads DATA with `in pins, 1`
(`in_base` 1) and waits for it to rise again has hundreds of cycles to
spare per bit, and the two-cycle input synchroniser costs nothing. The
work is a start-bit check, 11 bits, and the parity: the CRC register with
`crc_in`, `crc_poly` 1 and `crc_init` 0 keeps the parity of every bit
IN shifts ("bit 0 is the parity of the bits taken so far", `isa.md`), and
the v2.4 `xor`/`not` or a branch turns it into bit 8 of the word. The
awkward point is building a word whose bit 8 is a computed flag, not the
received parity bit: the ISR shifts right by default, so 8 data bits and
one more bit land in order, but that ninth bit must be the flag, which
means reading the parity before shifting it in, or moving the ISR through
X and Y. A few tens of instructions, inside one 64-word page; the bit
sampler is not needed.

## Changes after review

The reviewer's verdict was FIX, with two changes, both made:

1. Fixed case 0 used 40 us low, 40 us high and DATA 15 us before each
   fall, which is the repository keyboard's bit timing. It now uses this
   examiner's own numbers, inside the sheet's limits: 36 us low, 44 us
   high (still 12.5 kHz), a 12 us start setup (was 15 us), and DATA
   anywhere in its allowed window, drawn at random.
2. The judge accepted `-mode` values such as `0x0=pp` and `+0=od`, which
   `pe_sim` parses as pin 0, so P0 or P1 could have been driven. Every
   `-mode` value must now match `^[0-7]=(pp|od|in)$`, case-insensitive,
   or the hand-in is refused, and P0 and P1 must still be `in`. The
   sheet now states the form. `selftest.py` gained three refused values
   (`0x0=pp`, `+0=od`, `01=Od`).

The self-test was rerun on seeds 1, 2, 3, 7 and 11: `SELFTEST PASS`, the
same 20 passing and 60 failing verdicts, all 24 hand-in rule checks as
expected (`selftest_output.txt`).
