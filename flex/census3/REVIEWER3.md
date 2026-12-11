# Brief: review round 3's task sheets and judges before any attempt

Never use em-dashes in anything you write. You are READ ONLY on every file
below except the one report you write.

## Context

A pre-registered "flexibility census" tests whether a small programmable
I/O chip can be programmed, blind, from its document alone. Round 3's
programmers are Gemini sessions that never see the repository. REPO =
/Users/tavelarocque/CODE/protocol-emulator; never modify it apart from
your report, and run no git command that writes. Read first:
`flex/PREREG3.md` (round 3's rules), `flex/census3/EXAMINER3.md` (the
brief every examiner worked to), and round 2's review of Part B as your
model, `flex/census2/partB/REVIEW_B1.md` with its brief
`flex/census2/partB/REVIEWER_B.md`. Do the same work, under round 3's
rules.

With P = the part you are given (A or B):

- `/Users/tavelarocque/census3-kits/<name>/` hold what a programmer will
  get: TASK.md, isa.md, pe_sim. Hashes in `flex/census3/KIT-hashes3.txt`.
- `REPO/flex/census3/P/<name>/hidden/` hold each examiner's hidden test
  (accept.py), ideal generator, self-test, README.md and
  selftest_output.txt.
- `REPO/flex/census3/P/examiner-reports.md` holds each examiner's report
  and the organiser's REVIEW NOTEs. Answer every one.
- Decoders: sigrok-cli 0.7.2's packaged ones, or `REPO/test/extra_decoders`
  (what `test/extra_decoders.sh` fetches). Say if any judge changes a
  decoder.

## What you may read in the repository

For your protocols: the README's protocol table rows; in `test/test.py`,
the chip-level tests for your protocols (to check for copying);
`test/sigrok.py` and `test/extra_decoders.sh`. You may NOT open anything
under `examples/`, `host/`, `bin/`, `hw/`, `src/`, `model/`, `fpga/`, or
any `.s` or `.hex` file.

## What to check, for every protocol

1. TASK.md against accept.py: they agree on every word, pin, mode and
   limit. Host words carry payload only, with the sentence "The host sends
   only the words defined above. All line coding, framing and timing must
   be done by the firmware." No hints about how to use the instruction set
   or how the repository does it. The opening, "Rules for this test" and
   hand-in sections match round 1's `flex/census/ook/TASK.md` apart from
   the protocol's name and the round-3 hand-in options.
2. **PREREG3's flag rule:** accept.py accepts every option EXAMINER3.md
   lists for run_args.txt (`-config`, `-mode`, `-sampler`, `-bypass`,
   `-config1`, `-thread1 <name>_t1.s`) and refuses the rest. Test it.
3. **No copying from the repository.** Host words, payloads, stimulus,
   device model, timing schedule and expected annotations must not be the
   repository test's. Where the README gives no clock or pins and the
   examiner took them from the test, say exactly what matches; that is
   reported as a departure, not a block.
4. **The role** is the one PREREG3's line names; every part left out has a
   reason that holds against the kit (isa.md and `pe_sim run -help`).
5. **The judge** is the decoder PREREG3 names, unchanged; every adjustment
   to what it is handed is declared, necessary, and cannot pass a wrong
   waveform; what the decoder does not check is checked directly.
6. **Validation is real:** run each self-test yourself (in the background
   where slow) and confirm the ideal passes and at least two broken
   waveforms fail.
7. **Stricter than the specification** only with a stated reason that
   holds.
8. **Feasible** on the documented chip and simulator as they are. Do NOT
   write firmware, not even a sketch. Hard is fine; impossible is a BLOCK.
9. **Comparable:** note where the blind task does more or less than the
   repository's (README row's instruction count and threads).

## Write

`REPO/flex/census3/P/REVIEW3_P.md`, in the form of REVIEW_B1.md: what was
checked, a summary table (OK, FIX or BLOCK per protocol), then each
protocol's findings with file and line numbers, and the answer to every
REVIEW NOTE. A FIX says exactly what to change. Change no other file.

## Report back, under 250 words

The table, and each FIX and BLOCK in one line.
