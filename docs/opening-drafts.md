# Opening drafts

Three versions of the README's and the submission's first three sentences,
for Tave to choose from or rewrite. The README and `submission.md` carry
draft A for now, as a placeholder. Each draft keeps to what the evidence
supports today; the notes under each say which facts it rests on and what
to watch.

## Draft A: the claim first (in the README now)

> **A protocol chip that can lie on purpose.** The same firmware sends the
> same frame twice, and the second time a hardware injector, separate from
> the firmware, flips one chosen bit at the pad; sigrok, which this project
> did not write, reports the error. Flexibility was measured the same way:
> in a pre-registered blind census judged by outside decoders, 60 of 62
> programs written blind passed their hidden tests.

Rests on: `test_glitch_sbus` (sigrok's parity error on the flipped byte);
`flex/RESULTS*.md` (60 of 62).

## Draft B: flexibility first

> **Four CPU threads on one small chip run protocols as programs, not
> gates.** All 68 protocols in sigrok's and DSView's catalogues that fit
> 8 pins run on it in simulation, and in a pre-registered blind census 60
> of 62 hand-ins passed, each judged by an outside decoder. It can also lie
> on purpose: a hardware injector, separate from the firmware, flips one
> chosen bit at the pad while the firmware sends the same frame, and sigrok
> reports the error.

Rests on: `flex/COVERAGE.md` (68 of 68), `flex/RESULTS*.md` (60 of 62),
`test_glitch_sbus`. Leads with the competition's first criterion,
flexibility, and keeps the injector as the second beat.

## Draft C: the question first

> **How do you test the device at the other end of the wire? Make the chip
> that talks to it lie.** Here the same firmware sends the same frame, and
> an injector beside the pads, separate from the firmware, flips one chosen
> bit of it; sigrok reports the error. The four threads that send it run
> 68 of 68 catalogue protocols as programs, and a pre-registered blind
> census, judged by outside decoders, passed 60 of 62 hand-ins.

Rests on the same three sources. Closest to a talk's opening; the question
costs a sentence.

## Points to check in any wording

- **"Outside decoders, never our own code, decide whether the receiver
  caught it."** True today for SBUS (sigrok). For CAN it is not yet: in
  `examples/glitch` the CAN verdict comes from the CAN node model and from
  `flex/can_check`, both written in this repository (they share no code
  with the firmware, but they are ours). The scorecard
  (`docs/scorecard-prereg.md`) judges every receiver by its own error
  outputs or by sigrok, so once it has run, a sentence about receivers in
  general can carry this claim, citing the scorecard.
- **"Judged by sigrok."** The census was judged by sigrok's decoders and
  DSView's (FrSky PXX1). "Outside decoders"
  is exact; "sigrok" alone is slightly narrow.
- **"Protocols nobody here chose."** True of 26 of 27 (the outside lists).
  The 60 of 62 includes 20 of this repository's own protocols rebuilt
  blind, so "60 of 62 programs for protocols nobody here chose" would
  overclaim. "60 of 62 programs written blind" is exact.
- **"The firmware cannot see it."** True in the sense of `docs/isa.md`: a
  thread reading a push-pull pin reads the pin register, not the pad. On an
  open-drain pin a thread reads the line, so there it can see the fault.
  "Separate from the firmware" is exact everywhere.
- **"68 of 68"** is the protocols in both catalogues that fit 8 pins; 4 of
  the 72 are parallel buses of 11 to 16 lines. Say "that fit 8 pins".
- No em-dashes, and no mention of Claude or AI in the README.
