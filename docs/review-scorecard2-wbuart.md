# Review: scorecard round 2, later addition (ZipCPU `rxuart`)

Independent review of `git log b83763f..7a992b7` (6 commits), reviewed on
branch `v29-scorecard2-wbuart-review` from `7a992b7`, on 2026-12-21. I did
not build this work. Everything below I checked myself. My scripts and
testbench are in [scorecard/review-wbuart/](../scorecard/review-wbuart/).

## Summary

No count, class or table changes. Every number in the row reproduces from
the raw records with my own script, and my full rerun of the sweep gives
records identical to the committed ones apart from timing fields. The
bench does what the addendum says. The vendored files match upstream byte
for byte.

One claim about upstream needs changing: the report says this work adds
that, with two stop bits, a parity error is valid at `o_wr`. Issue 14
already says so, in its 2026-11-23 comment. Two smaller wording changes
are needed as well: the "120 of 120" needs its qualification beside the
table, and the loss of the characters after a frame error should not be
presented as part of the defect.

| Check | Verdict |
|---|---|
| 1. Order of the addendum | Pass, within what git and the file system can show |
| 2. Rules against code | Pass |
| 3. Numbers, and a full rerun | Pass: all reproduced, and the rerun matches |
| 4. Nothing earlier changed | Pass |
| 5. Vendored files and licence | Pass |
| 6. Flag-timing defect | Agree it is a defect against the specification. One claim about upstream is wrong (M1) and one point is misplaced (M2) |
| 7. "120 of 120 caught" | Fair under the pre-registered rule. The qualification is next to the number in the opening but not beside the table or the prediction row (M3) |
| 8. Wording | Pass, with one phrase to soften (m1) |

## 1. Order

- `5c6c05e` (2026-12-21 19:48:22 -0700) adds `docs/scorecard2-addendum.md`
  and nothing else. `git diff 5c6c05e 7a992b7` on the addendum is empty.
  `git diff b83763f 7a992b7 -- docs/scorecard2-prereg.md` is empty. The
  pre-registration was last changed in `cdbf867`.
- The addendum says at the top that it was committed before any
  simulation of the core. Its section "Why this is an addendum" says the
  core was added after round 2's results were known, at the review's
  suggestion (finding M5), and that the prediction is not blind. The
  report's section "Later addition" says the same, with the date.
- **What git shows.** The addendum commit comes before the other five in
  the history, and its timestamp is earlier. The other five commits all
  carry the same author and committer time, 20:05:56, so they were
  committed together. Their timestamps say nothing about when the runs
  took place. `run-wbuart.json` reports a start of 02:50:48 UTC (19:50:48
  -0700), 2 min 26 s after the addendum commit. That value is
  self-reported.
- **What the file system adds** (the builder's worktree and scratch
  folders, read only). `test/third_party/wbuart32/` was created at
  19:48:29 and `scorecard/build/` at 19:49:36, both after the addendum
  commit. The Makefile compiles the core from the first, and every
  simulation builds in the second. `scorecard/results2/wbuart/` was
  created at 19:50:48. The builder's upstream clone dates from 19:41:08,
  and the earliest compiled simulation file in its scratch folder from
  19:57. Round 2's candidate probes in other worktrees (14:24) hold
  `wbuart32` sources but no outputs that mention `rxuart`. So nothing on
  disk shows a simulation before the addendum. File times can be changed,
  so this supports the order but does not prove it.
- **What cannot be checked.** The smoke run "came first; its records were
  deleted". Nothing of it remains. Given the times above, it fits between
  19:49:36 and 19:50:48.

## 2. Rules against code

- **`i_setup` = `31'h4D000064`**, against the header of `rxuart.v` and
  its code: bit 30 = 1 (no flow control, ignored: `r_setup` keeps bits 29
  to 0); bits 29:28 = `00`, 8 data bits; bit 27 = 1, two stop bits
  (`dblstop`); bit 26 = 1, parity (`use_parity`); bit 25 = 0, not fixed;
  bit 24 = 1, even (`o_parity_err <= (calc_parity != ck_uart)`); bits
  23:0 = 100. `half_baud` = 50 - 1 = 49 and `break_condition` = 100 x 16 =
  1,600, as stated. `INITIAL_SETUP` is set to the same value
  (`scorecard/scorecard.v`, `CASE_wbuart`).
- **Wiring.** `i_uart_rx` is `!sbus_line`, and `sbus_line` is the same
  `uio_oe[0] && uio_out[0]` that the `u16550` case uses, so an undriven
  pad gives an idle line. `i_reset` is `!rst_n`, on the chip clock.
- **Frame, positions, K/O/D, unreachable and no edge.** `recount.py`
  rebuilds the plan from the clean gate's wire on its own: position p
  starts 100 p clocks after the first edge of the pin register; K counts
  register edges up to it; O is the clocks since the last one; a hold
  needs an edge of the line at the bit start. Its plan equals
  `plan.json`, which equals `u16550`'s: 80 reachable flips (16
  unreachable), 40 holds (56 no edge), 80 nulls.
- **Classes and their order** (`classify.py`): a clean frame other than
  "no effect" stops the run. The follow-up frame is checked first: wrong
  bytes or any flag makes the cell "receiver hung". Then the armed
  frame: any flag means caught, nothing delivered means missed, wrong
  bytes mean silently accepted, otherwise no effect. This is the
  addendum's order. A byte delivered in a flagged clock still counts as
  delivered.
- **"Any flag in any clock".** The flags are registered on the rising
  edge. `sample` copies them on the falling edge into wire bits 1 to 3,
  and `changes()` records every value change of `sample`. A flag that is
  high for one clock therefore holds `sample` for a full clock and cannot
  be missed. The capture records `sample`'s value at its first clock, so a
  flag already high at the start would also count. Leakage: every clean
  frame in all 200 records has no flag at all, so nothing can carry over
  into an armed capture. A flag carried from an armed frame into its
  follow-up would make the cell "receiver hung", and none is. The late
  `o_wr`, 1,606 clocks after the line's last edge, falls inside the armed
  capture, which runs 3,200 clocks past the message.
- **Bytes and flags at `o_wr`.** `rx_event` is registered on the falling
  edge from `o_wr`, `o_data` and the three flags. Two `o_wr` in
  consecutive clocks with the same value would merge into one change, but
  `o_wr` pulses are at least a character apart. `verify.py` asserts that
  the flags kept with each event equal the wire's flags in that clock, and
  `recount.py` checks the same thing on its own: no mismatch.
- **Firing.** In all 200 points the injector fired, overlap was clear,
  and the pad and register changes in the armed wire are exactly
  [start, start + D] (my own check).

## 3. Numbers

`recount.py` classifies the 200 records from their raw wire and events
without the project's classifier. `recount.log` holds its output.

| Number in the report | Recount |
|---|---|
| Clean gate 10 of 10 | 10 of 10 |
| Flips 80: caught 80 (100.0%), all other classes 0 (0.0%), unreachable 16 | same |
| Holds 40: caught 40 (100.0%), others 0, no edge 56 | same |
| Nulls 80 of 80 no effect | same |
| 200 points fired, overlap clear, window as requested | same |
| `o_break` never set | 0 of 600 captures |
| Bit-kind table (flags by kind, flag at `o_wr`, bytes delivered) | every cell the same: start 4 frame and 4 parity-and-frame, 3 with a flag at `o_wr`, a correct prefix then one misframed byte, late for 5; data all 25 with one wrong; parity all 25 correct; first stop a correct prefix, late; second stop a correct prefix with the flag at `o_wr` |
| Second count 69 of 80 and 30 of 40 | 69 and 30 |
| 21 caught cells with no flag in any `o_wr` clock | 21: flips 0, 10, 24, 46, 48, 58, 70, 72, 82, 84, 94 and holds 0, 10, 24, 46, 48, 58, 70, 72, 84, 94 |
| 33 cells with a frame error (20 flips, 13 holds), at most the bytes up to the faulted one | 33 (20, 13), at most 8 bytes |
| `u16550` delivered 24 or 25 in those cells | 25 in 23 cells, 24 in 10 |
| Late byte 1,606 clocks after the line's last edge | all 21 at 1,606. Of the other 99 non-null cells, 87 deliver their last byte 154 clocks after the last edge, and in 12 (second-stop failures) the last `o_wr` comes before the message ends |
| Flip 46: `2E` at clock 37,637, nothing from bytes 4 to 24 | same |
| Every counted cell as `u16550`; 72 unreachable or no-edge cells the same | 120 of 120 (I classify `u16550` from its LSR reads); same plan, so the same 72 |
| `u16550` second-stop flips: 4 framing, 2 parity, on the next character | LSR `E9` (framing) at 47, 59, 83, 95; `E5` (parity) at 11, 71 |
| Round 2 with the addition: 587 nulls, 587 flips, 320 holds, 1,494 points | same |

**Full rerun.** I extracted `7a992b7` into a scratch folder, removed the
wbuart records, and ran `python run.py --full --jobs 10 --receivers
wbuart` (10 workers, 18 CPUs, 209.9 s). The new folder has the same 203
files. Leaving out the `seconds`, `batches` and `gate` timing fields, every
record equals the committed one. `recount.py` on the rerun prints the same
numbers. The committed records were not touched.

## 4. Nothing earlier changed

- `git diff --name-status b83763f 7a992b7` modifies only
  `docs/scorecard2.md`, `scorecard/README.md` and seven bench files;
  everything else is added. No file under `scorecard/results/` or
  `scorecard/results2/` other than the new wbuart files, and no figure
  other than the new `wbuart.svg`, is touched.
- `verify.py --full` passes for round 1's five receivers, round 2's seven
  and `wbuart`. `plot.py`, `plot.py 2` and `plot.py wbuart` rebuild every
  figure byte-identical (`git status` clean afterwards).
- The bench changes are additive: a `wbuart` branch in the bench, the
  verifier and the Makefile; `ADDENDUM` kept apart from `ROUND2`; its own
  run summary and versions file. The pre-registered receivers' code paths
  are unchanged. The `run.py` round check now tests membership of
  `ROUND1` rather than `ROUND2`, which is equivalent for the old
  receivers.
- The original five-core and two-decoder table, totals (507 nulls, 1,294
  points) and predictions are unchanged and come before the new section,
  which is headed "Later addition" and opens with "Not part of the
  pre-registered round". The opening paragraph's edits ("as
  pre-registered", "the pre-registered round, with five") are wording
  only.

## 5. Vendored files and licence

- `rxuart.v`, `txuart.v`, `ufifo.v`, `wbuart.v` and `LICENSE` are
  byte-identical to `ZipCPU/wbuart32` at
  `f43a6b83c3a70fb2ac0696a45c5545b233fb860b` (fetched read only through the
  GitHub API). `rtl/rxuart.v` was last changed in `3baafc7d` (2024-01-12),
  as stated. Upstream `master` is still at `f43a6b8`.
- Each file's header says GPL version 3 "or (at your option) any later
  version" and "License: GPL, v3". `LICENSE` is the GPL 3 text (674
  lines), and GitHub reports the repository as GPL-3.0. The upstream
  README offers other licences on request. All of this is stated
  correctly in the addendum and in `test/third_party/wbuart32/README.md`.

## 6. The flag-timing defect

**The project's repro.** `test/third_party/wbuart32/repro/run.sh` passes
("All expected results seen"), and its two logs come out identical to the
committed ones. Only `out/versions.json` differs, because I ran it with a
different Python, so I restored it. I read both testbenches. They are
correct, with one nit (n3).

**My own testbench** (`tb_review_rxuart.v`, on the unmodified core; the
line changes on the falling edge, the outputs are read after each rising
edge). Output in `review_rxuart.log`:

- With bit 24 set, even-parity characters give no flag and odd-parity
  characters are flagged. With bit 24 clear, odd parity is accepted. So
  `rxuart` checks the polarity its header gives, and our 8E2 setting
  checks SBUS's even parity. The clean gate shows the same.
- 8E2: a data-bit or parity-bit fault raises `o_parity_err`, still high
  at `o_wr`, and the next character arrives. A low second stop bit gives
  `o_frame_err` in the `o_wr` clock. A low first stop bit gives a
  one-clock `o_frame_err` with no `o_wr`, then the byte about 16 bit times
  after the line goes quiet with all flags low, and the character after
  it is lost. If the parity is also wrong, both flags are cleared before
  that late `o_wr` (as in cells 84).
- 8N1 and 8E1: a low stop bit behaves the same way. In 8E1 a parity error
  clears in the very clock in which `o_wr` is high.
- After 30 idle bits, two clean characters are received with no flag, in
  every case. Nothing leaks into the next frame.

**Defect, or a reasonable reading?** It is a defect against the
specification. `doc/src/spec.tex` at the pinned commit says it twice: in
the port table ("o_wr: True if a word was received. At this time,
o_data, o_break, o_parity_err, and o_frame_err will also be valid") and in
the text ("while the strobe is high, the o_frame_err will indicate
whether or not there was a framing error"). The author's own code
comments intend the same thing. The `pre_wr` comment delays `o_wr`
precisely so that a second-stop frame error is known when it rises. The
`o_wr` comment says the parity error is set "so ... we should be good to
go here". `wbuart.v` says the flags "are valid only when rx_stb is
valid". The module header ("On parity or frame errors, the o_parity_err
or o_frame_err lines will be asserted ... These lines are self clearing")
gives no timing. It fits the addendum's any-clock rule, but it does not
contradict the specification. No reasonable reading of the specification
covers an `o_wr` that shows `o_frame_err` low for a character whose stop
bit was low, or 8E1 never showing a parity error at `o_wr`. The report's
heading, "Flag timing differs from the core's specification", is accurate
and neutral.

**Issue 14 (all six posts read, read only).** These sentences in the
report are correct: opened 2026-11-13 by another user; the author replied
"Investigating ..." the same day; still open; upstream has no commit after
`f43a6b8`; 64 forks. The issue's parity-polarity point (part 1) concerns
`txuart`, which sends odd parity for bit 24 = 1. The scorecard does not
use `txuart`, and `rxuart` with bit 24 set checks even parity, so our
row is not affected.

What the issue already covers: part 2 (8E1: the parity error is cleared
before `o_wr`), part 3 (one stop bit: a frame error pulses for one clock,
and `rx_stb` comes later with the flag low; `wb_rx_data` uses the live
`rx_ferr`; `r_rx_ferr` is never read), and the **2026-11-23 comment**:
with two stop bits, the parity error does reach RXDATA (8 and 7 data
bits), because `o_wr` comes while `o_parity_err` is still high. So the
report's "This work adds the two-stop-bit details: parity errors ... are
valid at `o_wr`" is not new (M1). What is new from this work, as far as I
can see: with two stop bits, a second-stop frame error is valid at `o_wr`;
a first-stop frame error is not (part 3's mechanism, in the two-stop
setting); and a parity error in the same character is lost along with
it. The loss of the following characters comes from the core's
resynchronisation after a frame error (source: "On frame error, wait 4 ch
idle"). It is designed behaviour, not part of the spec mismatch (M2).

On the 64 forks: many are on older upstream versions, so their files
differ from the pinned ones without any change of their own. Three have
commits of their own. `epsilon537` reformats an older base and keeps the
same flag and `o_wr` logic. `S34m1n4t0r` has two commits on a
2021 base ("support iverilog", a bus acknowledge) with the same flag and
`o_wr` logic as that base. `lja1589767265-coder` holds a different design without
`rxuart.v`. I did not audit every fork's older base. "None of the 64 forks
changes the logic" is plausible, but it is broader than what I could
confirm (m6).

## 7. Is "120 of 120 caught" fair?

Yes, as the result of the pre-registered rule. Changing the rule after
reading the specification would have been worse, and the report says it
did not. The opening paragraph puts the qualification right after the
number. But the main table (line 315) and the prediction row "Every
counted cell as `u16550`: Met. 120 of 120" (line 374) stand alone. The 21
cells appear only in the bit-kind table's column and, about 90 lines
later, in the "Flag timing" section. "Compared with the 16550" says
"every counted cell caught" without saying that the criteria differ:
`u16550` is judged from LSR reads made with each byte, which is what
software sees, while `wbuart` is judged by a probe on every clock.
Suggested fix: M3.

## Findings

### Major

None changes a count or a class.

**M1. Upstream: the report claims as new something issue 14 already says.**
`docs/scorecard2.md:435-438` and
`test/third_party/wbuart32/repro/README.md:89-92`. The 2026-11-23 comment
on issue 14 already says that with two stop bits the parity error is high
at `o_wr` and reaches RXDATA. Also, `repro/README.md:81-83` summarises the
issue as "the parity flag cleared before `o_wr` with one stop bit, so
RXDATA's P cannot be set" and leaves out that correction. Suggested
wording for `scorecard2.md`:

> A comment of 2026-11-23 on the issue adds that with two stop bits the
> parity error is still high at `o_wr` and reaches RXDATA. This work adds,
> for two stop bits: a frame error on the second stop bit is also valid
> at `o_wr`, while one on the first stop bit is not (as the issue found
> for one stop bit), and a parity error in the same character is then
> lost with it.

`repro/README.md` needs the same change, with "with one stop bit (corrected
on 2026-11-23: with two stop bits it does reach RXDATA)" added to the
issue summary.

### Medium

**M2. The loss of following characters is listed as part of the defect.**
`docs/scorecard2.md:437-438` ("and the characters that follow it back to
back are lost") and `repro/README.md:92`. After a frame error the core
waits 16 idle bit times on purpose (`rxuart.v`, state machine: "On frame
error, wait 4 ch idle"; the specification gives the same 16-interval wait
after a reset). This is a design choice, and the report already covers it
correctly under "Compared with the 16550". Drop it from the "this work
adds" sentence, or write: "The characters that follow are lost while the
core resynchronises, as its source intends; that is a difference from the
16550, not part of the mismatch."

**M3. "120 of 120" without its qualification beside the table and the
prediction row.** `docs/scorecard2.md:315-316`, `:374`, `:379-380`.
Suggested note under the main table:

> Caught here means a flag was high in some clock. The core's
> specification says the flags are valid when `o_wr` is high. Judged that
> way, 21 of these 120 (11 flips, 10 holds) would be silently accepted:
> see [Flag timing](#flag-timing-differs-from-the-cores-specification).

For line 374: "**Met.** 120 of 120 under the addendum's rule; 99 of 120
with a flag at `o_wr`." For lines 379-380: "... every counted cell caught,
though `u16550` is judged from its LSR reads and this core from its flags
in any clock."

### Minor

**m1. "The specification says the opposite of what the code does"**
(`docs/scorecard2.md:428`) overstates. With two stop bits, parity and
second-stop errors do match the specification. Suggested: "In these cases
the code does not do what the specification says, so this is a defect
against the core's own documentation, not a documented limit."

**m2. Prediction row for the second count** (`docs/scorecard2.md:375`).
The addendum (`docs/scorecard2-addendum.md:244-245`) named as exceptions
"any start cell whose only error is a first-stop failure". In flip and
hold 84 a parity error also fired, and still no flag was high at
`o_wr`, because it was cleared before the late `o_wr`. The numerical
bound was met, but the description was not quite right. Suggested
addition: "In flip and hold 84 a parity error came first, but it was
cleared with the first-stop failure, so these cells too had no flag at
`o_wr`; the addendum had expected only cells whose only error was a
first-stop failure."

**m3. Opening, "This was already reported upstream"**
(`docs/scorecard2.md:26`). Issue 14 reports the mechanism for one stop
bit. Suggested: "The same behaviour was reported upstream for one stop
bit."

**m4. The 21 cells** (`docs/scorecard2.md:404-405`). In 10 of them, the
start cells, the last byte delivered is a misframed, wrong byte with no
flag at `o_wr`. Suggested: "Each delivered fewer than 25 bytes with no
flag in any `o_wr` clock, and in the 10 start cells the last of them was
wrong."

**m5. The author's later reply.** On 2026-11-15 the author wrote that a
fix for the first point was nearly ready and that resolving the issue
might take another week or two. For completeness, after "Investigating
...": "and on 2026-11-15 said a fix might take a week or two".

**m6. Forks** (`docs/scorecard2.md:433-434`, `repro/README.md:87-89`).
Suggested: "no fork has a change of its own to the flag or `o_wr` logic
of `rxuart.v` or `wbuart.v` (checked read only, 2026-12-21)", which is
what can be shown.

### Nits

- **n1.** 1,606 clocks (`scorecard2.md:354`, from the wire's last line
  edge) and 1,607 (`repro/README.md:46-47`, from the testbench's own
  counter) measure from different points. Say so, or write "about 1,600"
  in one of them.
- **n2.** `test/third_party/wbuart32/README.md:8-10` says "not the
  `wbuart.v` bus wrapper", yet the folder contains `wbuart.v`, which the
  last bullet explains. Suggested: "The scorecard uses only `rxuart.v`."
- **n3.** `repro/tb_rxuart.v` and `tb_wbuart.v` set `rx` with a blocking
  assignment just after a rising edge. In principle this races with the
  core sampling at the same edge. My race-free testbench agrees to within
  one clock, so no conclusion changes. Driving `rx` on the falling edge
  would remove the race.
- **n4.** "What the addition does not show" does not repeat "RTL
  simulation, not silicon; not fabricated". The document's general
  section covers it, and the addendum says it, so this is optional.
- **n5.** `scorecard2.md` does not mention issue 14's parity-polarity
  point. One sentence would close the question for readers: it concerns
  `txuart`, which is not used, and `rxuart` with bit 24 set checks even
  parity, as the clean gate and the reviewer's testbench show.

## Wording (check 8)

- No "discovered", "new bug", "unknown" or "zero-day" in the new text. No
  em-dashes in any changed file.
- "in RTL simulation of the pinned version" is in `scorecard2.md:411` and
  the repro README. No claim of fabrication or hardware: the addendum
  says "Simulation of RTL, not silicon. The chip is designed for tapeout
  and has not been fabricated", and the report's general section says the
  same.
- The injector is described in the unchanged method paragraph
  (`scorecard2.md:31-32`: "the on-chip injector changes one output pin
  while the same firmware sends the same message"). The new text does not
  describe it again.
- Neutral toward the core's author, apart from m1.
- Every relative link and anchor in the five changed documents resolves
  (checked by script).

## What I could not check

- Whether the runs and the smoke run happened after the addendum. Git
  timestamps cannot show this (five commits share one second), and file
  times support it without proving it. The smoke run left no records.
- Every one of the 64 forks' older base versions, for flag logic (see
  m6).
- The claim that the core was compiled before the addendum, not
  simulated: I found no simulation output before 19:48:22, but a compile
  leaves no trace.
- Anything outside RTL simulation.
