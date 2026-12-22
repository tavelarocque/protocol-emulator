# Opening drafts

The README's and the submission's first paragraph, and the tour's header.
The final wording is Tave's, at the top; the drafts it replaced are kept
below it for the record.

## Final: Tave's approved wording, Dec 22

The README, whose three numbers sit in a table under it:

> **A protocol emulator that can also act as the faulty part.** Each
> protocol on this chip is a program, and an injector beside the pads,
> separate from that program, changes one selected bit while the program
> stays exactly the same. Pointed at receivers written by other people, it
> rediscovered a flaw in the OpenCores CAN controller that was reported in
> 2009 and never fixed (in RTL simulation of the pinned version).
>
> All results are from simulation, layout and static timing. There is no
> silicon and no FPGA.

The submission summary, the judge card and the tour, which have no such
table, say "five receivers" and end with the census:

> In a pre-registered blind census judged by outside decoders, 26 of 27
> protocols selected from external lists passed, 20 of them at full wire
> speed with the chip clocked at or below its 40 MHz limit.

It replaces "while the program sends the exact same frame", which was wrong
for the 22 of 68 CAN flips where the chip stopped sending
([`scorecard-sigrok.md`](scorecard-sigrok.md)). It rests on the evidence
listed under the next heading.

## Tave's wording, Dec 21 (replaced)

> **A protocol emulator that can also act as the faulty part.** Each
> protocol on this chip is a program, and an injector beside the pads,
> separate from that program, changes one selected bit while the program
> sends the exact same frame. Pointed at five receivers written by other
> people, it rediscovered a flaw in the OpenCores CAN controller that was
> reported in 2009 and never fixed (in RTL simulation of the pinned
> version). In a pre-registered blind census judged by outside decoders, 26
> of 27 protocols selected from external lists passed, 20 of them at full
> wire speed with the chip clocked at or below its 40 MHz limit.

Rests on: `docs/scorecard.md` and `docs/can-finding.md` (the five receivers
and the CAN defect, OpenCores issues #18 and #29); `flex/RESULTS*.md` (26
of 27); `flex/REJUDGE40-RESULTS.md` (20 of 27 at the task's full wire rate:
13 judged at their task sheet's clock of 40 MHz or less, 7 re-judged at
40 MHz).

## Earlier drafts

## Draft A: the claim first

> **A protocol chip that can lie on purpose.** The same firmware sends the
> same frame twice, and the second time a hardware injector, separate from
> the firmware, flips one chosen bit at the pad; sigrok, which this project
> did not write, reports the error. Flexibility was measured the same way:
> in a pre-registered blind census judged by outside decoders, 60 of 62
> programs written blind passed their hidden tests.

Rests on: `test_glitch_sbus` (sigrok's parity error on the flipped byte);
`flex/RESULTS*.md` (60 of 62).

## Draft A2: draft A with the scorecard (the placeholder before Tave's wording)

> **A protocol chip that can lie on purpose.** The same firmware sends the
> same frame twice, and the second time a hardware injector, separate from
> the firmware, flips one chosen bit at the pad. Aimed at every reachable bit
> of one test frame for each of five receivers this project did not write, it
> caught a defect reported upstream in 2009 and never fixed: in RTL
> simulation of the pinned version, the OpenCores CAN controller stores the
> clean frame after a damaged one with stale bytes. Flexibility was measured
> the same way, in a pre-registered blind census judged by outside decoders:
> 26 of 27 protocols chosen by outside lists, 60 of 62 hand-ins overall.
> Re-judged at the chip's 40 MHz clock, 25 of 27 and 57 of 62 still pass, 20
> and 47 of them at the full wire rate their task asked for.

Rests on: `docs/scorecard.md` (five third-party receivers, every reachable
position of one test frame, 10 CAN follow-ups stored wrong), `docs/can-finding.md` (the
reproduction with no chip), `flex/RESULTS*.md` (26 of 27, 60 of 62),
`flex/REJUDGE40-RESULTS.md` (the 40 MHz counts). "Nobody here chose"
belongs only to the 26 of 27. It drops "sigrok
reports the error" for the SBUS glitch; the figure under it still shows it.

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

## Draft D: the finding first

> **The same firmware, one flipped bit, and a third-party CAN controller
> stores the next clean frame wrong.** This chip's hardware injector,
> separate from the firmware, flips one chosen bit at the pad. In a
> pre-registered scorecard over every reachable bit of one test frame for each of
> five receivers this project did not write, the OpenCores controller, in RTL simulation of the
> pinned version, rejected the damaged frame, then acknowledged the clean
> one after it and stored stale bytes, a defect reported upstream in 2009
> and never fixed. Flexibility was measured the same
> way: in a pre-registered blind census judged by outside decoders, 60 of 62
> programs written blind passed their hidden tests.

Rests on `docs/scorecard.md`, `docs/can-finding.md` and `flex/RESULTS*.md`.
The strongest hook, and the riskiest: it leads with someone else's bug, so
the chip itself arrives in the second sentence. The defect is known
upstream, so the hook is the method, not a discovery.

## Points to check in any wording

- **"Outside decoders, never our own code, decide whether the receiver
  caught it."** The scorecard now carries this. It judges each of its five
  receivers by that receiver's own outputs: four open-source HDL cores, and
  sigrok's decoders for SBUS. Cite `docs/scorecard.md`. The glitch demo in
  `examples/glitch` is different. There the CAN verdict comes from the CAN
  node model and `flex/can_check`, both written in this repository. They
  share no code with the firmware, but they are ours. So do not attach the
  sentence to the demo's CAN result.
- **The CAN finding.** Always say "in RTL simulation of the pinned version"
  (freecores/can `470f0e7`). Never "on hardware", "in silicon" or "on an
  FPGA". The scorecard count is 10 (9 flips and the SOF hold). The
  reproduction is wrong in 8 of 8 cases on the vendored file and in none
  with the patched copy; the ninth case is a control that is right on both.
  It is known: OpenCores issues #18 (2009) and #29 (2013) describe it,
  both still open with patches never applied (`docs/can-finding.md`,
  Upstream). Say "reported upstream in 2009 and never fixed" or "caught
  again". Never "discovered", "new", "unknown" or "zero-day". Do not say
  what it would do in a car or a product.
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
