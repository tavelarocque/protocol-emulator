# Brief: review round 2 Part B's task sheets and judges before any attempt

Never use em-dashes in anything you write. You are READ ONLY on every file
below except the one report you write.

## Context

A pre-registered "flexibility census" tests whether a small programmable
I/O chip can be programmed, blind, from its document alone. Part B rebuilds
20 protocols this repository already runs, drawn at random, with programmers
who never see the repository's firmware. Read `flex/PREREG2.md` (round 2's
rules, Part B) and `flex/PREREG.md` (round 1's) with
`git -C /home/claude/pe show origin/main:PATH` (never modify /home/claude/pe).
Your model is the review of Part A, `flex/census2/REVIEW2.md`, and its brief
`flex/census2/REVIEWER.md`, both on origin/main: read them first and do the
same work for Part B, plus the Part B checks below.

With C = flex/census2/partB :

- `C/EXAMINER_B.md` is the brief every examiner worked to. Read it.
- `C/kits/<name>/` hold what a programmer will get: TASK.md, isa.md, pe_sim.
- `C/hidden/<name>/` hold each examiner's hidden test (accept.py), ideal
  generator, self-test, README.md and selftest_output.txt.
- `C/decoders_extra/` is a git repository of the decoders
  `test/extra_decoders.sh` fetches (one commit, as fetched). Judges that use
  `extra=True` decoders run from it; the others use sigrok-cli 0.7.2's
  packaged decoders.
- `C/examiner-reports.md` holds each examiner's report and the organiser's
  REVIEW NOTEs and ORGANISER CHECKs. Every REVIEW NOTE for your protocols is
  a question you must answer.

Your protocols are listed with this brief.

## What you may read in the repository

You may read, for your protocols: the README's protocol table rows and
any README paragraph about test clocks; in `test/test.py`, the chip-level
tests for your protocols (you need them to check for copying); `test/sigrok.py`
and `test/extra_decoders.sh`. You may NOT open anything under `examples/`,
`host/`, `bin/`, `hw/`, `src/`, `model/`, `fpga/`, or any `.s` or `.hex`
file: the firmware stays unread by everyone in Part B except the organiser,
who compares it after the hand-ins.

## What to check, for every protocol

1. Everything in REVIEWER.md's list (items 1 to 8): TASK.md against accept.py;
   host words carry payload only, with the two required sentences; no hints;
   the opening, "Rules for this test" and hand-in sections match round 1's;
   no decoder change (every Part B decoder must run unchanged: say if
   `git -C C/decoders_extra status` shows anything); declared judge
   adjustments necessary and unable to pass a wrong waveform, with the pins
   judged directly where the decoder is bypassed; validation real (run each
   self-test yourself, in the background where slow, and confirm it passes
   with at least two broken waveforms failing); kit integrity (exactly
   TASK.md, isa.md, pe_sim; isa.md SHA-256 starts 97b80dc6, pe_sim 82b00ea2);
   feasibility on the documented instruction set, on one thread of the
   simulator as it is (do NOT write firmware, not even a sketch). Hard is
   fine; impossible is a BLOCK.
2. **No copying from the repository.** Compare TASK.md and accept.py with
   the protocol's chip-level test: the task sheet's host words, payloads,
   stimulus, device model, timing schedule and expected annotations must not
   be the test's. Pins, clock and line rate may match the README's row.
   Similar facts that come from the public specification are fine; the same
   arbitrary choices (the same payload bytes, the same addresses, the same
   pause lengths, the same word layout) are not.
3. **The role.** The task is the role PREREG2's line names. Where part of
   the line is left out, the reason must hold: check it against the kit
   (isa.md and `pe_sim run -help`), not against the examiner's word.
4. **The judge is the right one.** It must be the decoder that judges the
   repository's chip-level test for the protocol (README's last column and
   the test). Where that judge is not a sigrok decoder (I2C controller and
   I2C target: cocotbext-i2c models), say whether the substitute is the
   nearest honest outside judge, and say it must be reported as a departure.
5. **Comparable with the repository.** Note, for the organiser's length
   comparison, where the blind task does more or less than the repository's
   firmware (the README row's instruction count and thread count, and what
   the README or test shows the host doing). Do not read the firmware.
6. **Stricter than the specification** only with a stated reason that holds
   (for example a fixed schedule for a scripted device).

## Write

`C/REVIEW_B<part>.md` (the part number is given with this brief), in the
form of REVIEW2.md: what was checked, a summary table (OK, FIX or BLOCK per
protocol), then for each protocol the findings with file and line numbers,
and the answer to every REVIEW NOTE. A FIX says exactly what to change. Do
not change any other file.

## Report back, under 250 words

The table, and the FIX and BLOCK items in one line each.
