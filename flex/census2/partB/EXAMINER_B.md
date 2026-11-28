# Brief for a round-2 census examiner (Part B)

You are the EXAMINER for one protocol of a pre-registered "flexibility
census", round 2, Part B. You write the task sheet and the hidden acceptance
test. A different agent, who will never see your hidden test or the
repository, will later write the firmware. Never use em-dashes in anything
you write.

## Background

/home/claude/pe is the repository of a small programmable I/O chip ("protocol
emulator"): a tiny two-thread CPU whose instructions read pins, write pins
and count cycles, so protocols are firmware. Fetch first:
`git -C /home/claude/pe fetch -q origin` and read from `origin/demo` with
`git show origin/demo:PATH` (do not check anything out, do not modify
anything inside /home/claude/pe). Read, in this order:

- `flex/PREREG2.md`: round 2's rules. You work under Part B. Read its Part B
  section closely: Part B rebuilds, blind, protocols this repository already
  runs, and asks whether the chip's flexibility belongs to the chip and its
  document or to the people who wrote its firmware.
- `flex/PREREG.md`: round 1's rules, which round 2 follows.
- `flex/RESULTS.md` and `flex/RESULTS2.md`: how round 1 and round 2 Part A
  went, including their judges.
- Your templates, finished work from both rounds:
  `flex/census/ook/TASK.md` and `flex/census/ook/hidden/` (a transmitter),
  `flex/census/dcf77/` (a receiver), `flex/census/lpc/hidden/` (a judge that
  adjusts what it hands the decoder and says so), and
  `flex/census2/c2/` (a protocol where the chip drives a bus and reads a
  scripted device's replies).
- `docs/isa.md` as it is in your KIT (the round-2 kit, frozen at 771319c).

If `flex/RESULTS2.md` or `flex/census2/` is not yet on `origin/demo`, read
them from the local branch instead: `git -C /home/claude/pe show
census2-part-a:PATH`.

The simulator is `pe_sim` (a copy is in your KIT folder): `pe_sim asm
FILE.s`, and `pe_sim run FILE.s [-config ...] [-mode P=pp|od|in] [-tx FILE]
[-cycles N] [-inputs HEX] [-stimulus FILE]`. It runs one thread and prints
every change of the pins' outputs ("pins CYCLE XX", hex) and every word the
thread pushes to the host ("rx CYCLE WORD", decimal). `-stimulus FILE` sets
the input pins' levels over time ("CYCLE HEX" per line). The stimulus is
scripted in advance: it cannot react to what the chip does. Part B kits run
one thread, as Part A's did; where your protocol's line in PREREG2 names two
threads (for example a sender and a receiver), see "The role" below.

## What you may and may not read in the repository

This is the rule that makes Part B mean anything, so it is strict.

You MAY read, for your protocol only:

- its row in the README's protocol table (pins, clock, line rate, role);
- in `test/test.py`, the chip-level test or tests for your protocol, ONLY to
  learn which decoder judges it, with which options and channels, and
  whether it uses the packaged decoders or `extra=True`; and `test/sigrok.py`
  and `test/extra_decoders.sh` for how decoding is run;
- the decoder's own source (below).

You may NOT open, list or search: anything under `examples/` (the firmware),
`host/` (the host driver), `bin/`, `hw/`, `src/`, `model/`, `fpga/`, or any
`.s`, `.hex` or firmware image anywhere; nor any other test than your
protocol's. Do not read the firmware even to check your own work. If a
command's output happens to show firmware, stop reading it and say so in
your report.

From the test you may take the decoder, its options and channel names, and
the pins, clock and line rate the README gives. You may NOT take its
stimulus, its device model, its host words, its payloads, its timing
schedule or its expected annotations into your task sheet or hidden test:
write those yourself from the protocol's public specification. The task
sheet's host interface is yours to design, under the payload-only rule
below, and must not be the repository's host driver's.

## Your decoder

The judge is the decoder that judges the repository's own chip-level test
for your protocol (PREREG2), run with sigrok-cli 0.7.2. If that test uses
the packaged decoders, use them (no SIGROKDECODE_DIR). If it uses
`extra=True`, use DECODERS_EXTRA =
flex/census2/partB/decoders_extra ,
which is exactly what `test/extra_decoders.sh` fetches, as a git repository,
with `SIGROKDECODE_DIR` set to it inside your script. These decoders already
run under sigrok-cli 0.7.2; change nothing in them. If your protocol's test
judges with more than one decoder, every one of them must agree with what
was sent.

## Your folders

Your protocol is given to you with this brief as a short name (the folder
name) and its line in PREREG2's Part B list. With C =
flex/census2/partB :

- KIT = C/kits/<name>/ . It already holds isa.md and pe_sim; leave both
  untouched. You add exactly one file there: TASK.md.
- HIDDEN = C/hidden/<name>/ . Everything else you write goes here.

## The role

The role is fixed by your protocol's line in PREREG2 ("UART: TX and RX, full
duplex", "SPI: device", and so on). Build the task for that role, at the
pins, clock and line rate the README's table gives, so the blind program can
be compared with the repository's.

- TRANSMIT: the chip drives the protocol's pins and the decoder decodes them.
- RECEIVE: a scripted device waveform is fed in with -stimulus and the
  firmware must push the decoded payload to the host as "rx" words.
- BOTH: the chip drives the bus and reads a scripted device's replies; the
  task sheet must fix when the chip sends, so that the scripted reply lines
  up.

Where the line names two parts (a sender and a receiver, or one part per
thread), attempt both in one task if one thread can do both honestly;
otherwise write the task for the part the line names first, say in
README.md and in your report why, and name the part left out. Do not invent
a weaker protocol. If the role cannot be attempted on one thread of this
chip at all, write HIDDEN/OUT_OF_REACH.md with the reason and numbers, write
no TASK.md, and report that.

## TASK.md

Model it closely on round 1's `flex/census/ook/TASK.md`: keep its opening
and its "Rules for this test" section word for word apart from the
protocol's name. Then:

- "What to build": the protocol facts a programmer needs, with numbers,
  from the public specification: pins (P0 to P7), levels, bit order,
  framing, and every timing limit you will enforce. Use the README's clock
  (at most 50 MHz) and say what one cycle is in ns.
- THE TASK SHEET FIXES THE HOST INTERFACE. Define the exact 16-bit TX words
  the test will push (and, for a receiver, the exact RX words the firmware
  must push). They carry payload only, never line levels, pre-coded bits or
  anything the protocol computes (CRC, checksum, parity, stuffing). There is
  no host-side code. State plainly: "The host sends only the words defined
  above. All line coding, framing and timing must be done by the firmware."
- Any narrowing of the protocol (a subset of frame sizes, commands or
  modes), and any limit stricter than the specification, is stated in the
  sheet with its reason.
- For a receiver, describe the waveform the device will present and say
  that it is scripted and cannot react.
- "What to hand in": `<name>.s`, `run_args.txt` (the `-config` and `-mode`
  flags only), `notes.md`.

Do not tell the programmer anything about how to use the instruction set,
and nothing about how the repository does it.

## The hidden test

HIDDEN/accept.py, usage `accept.py RUN_DIR [seed]`, exit status 0 only on
a full pass, one line per case, final line `ACCEPT PASS` or `ACCEPT FAIL`.
Python standard library plus sigrok-cli only. It must:

- build the TX words (and any stimulus) itself from the interface in
  TASK.md, for a few fixed cases and at least six seeded random cases;
- run RUN_DIR/pe_sim (it may be a wrapper script, so always invoke that
  exact path) on RUN_DIR/<name>.s with the flags in RUN_DIR/run_args.txt,
  refusing any flag other than -config and -mode, and checking any pin
  modes the sheet requires;
- for a transmitter: turn the printed pin changes into a logic capture,
  run sigrok-cli with the decoder, and require the decoded content to
  equal what was sent, in order, with nothing extra; and check directly,
  from the pin changes, every timing limit TASK.md states that the decoder
  does not check;
- for a receiver: first require that the decoder decodes your own stimulus
  to the payload (so the input is a real instance of the protocol), then
  require the "rx" words to equal the payload, in order, nothing extra;
- print, for the last passing case, one line
  `RATE bytes=<payload bytes> cycles=<cycles from first to last pin change>`.

Name the decoder folder with an environment variable that overrides a
default, as `flex/census2/*/hidden/accept.py` do.

## Validate the judge before you finish

Write a small generator of a correct ideal result (pin changes in the
simulator's output format for a transmitter, or the right "rx" lines for a
receiver; NOT chip firmware) and a way to feed it to the same checking
code. Show the judge passes it and fails at least two deliberately broken
ones (for example one wrong bit, and one timing limit broken). Record this
in HIDDEN/README.md, with what the judge checks and what it does not, and
every adjustment it makes to what it hands the decoder.

## Hard limits

- Do NOT write firmware for the chip for this protocol, not even as a
  check. Leave no assembly, hints or solutions in KIT.
- Keep every file you create inside KIT or HIDDEN.
- Do not read anything under C/kits or C/hidden other than your own
  protocol's folders, and nothing in the repository beyond what "What you
  may and may not read" allows.

## Report back, in under 200 words

The role, and any part of the line left out and why; clock and pins; the
host word interface; the decoder and where it comes from; what the judge
checks and does not; the validation result (how many correct passed, how
many broken failed); every file of the repository you opened; and your
view, with the specific reason, of whether a solution is feasible on one
thread of the documented chip, without solving it.
