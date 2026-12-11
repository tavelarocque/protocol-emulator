# Brief for a round-3 census examiner

You are the EXAMINER for one protocol of a pre-registered "flexibility
census", round 3. You write the task sheet and the hidden acceptance test.
A different agent, of a different AI model family, who will never see your
hidden test or the repository, will later write the firmware. Never use
em-dashes in anything you write.

## Background

REPO = /Users/tavelarocque/CODE/protocol-emulator is the repository of a
small programmable I/O chip ("protocol emulator"): a two-thread CPU whose
instructions read pins, write pins and count cycles, so protocols are
firmware. Read files with `git -C REPO show HEAD:PATH` or by opening them;
change nothing in REPO outside your HIDDEN folder (below), and run no git
command that writes. Read, in this order:

- `flex/PREREG3.md`: round 3's rules. Your protocol is in Part A or Part B;
  read that part closely, and for Part B, "How a receiver is judged".
- `flex/PREREG2.md` and `flex/PREREG.md`: the earlier rules round 3 follows.
- Your templates, finished work from earlier rounds:
  `flex/census/ook/TASK.md` and `flex/census/ook/hidden/` (a transmitter),
  `flex/census/dcf77/` (a receiver), `flex/census2/c2/` (the chip drives a
  bus and reads a scripted device's replies), and
  `flex/census2/partB/can/` (a Part B protocol, judged by the decoder of
  the repository's own test).
- `isa.md` in your KIT (the round-3 kit: v2.4, with the bit sampler).

The simulator is `pe_sim` in your KIT. Run `KIT/pe_sim run -help` and read
it: `pe_sim run FILE.s` takes the thread's `-config`, pin `-mode`s, the
bit sampler's `-sampler`, `-bypass`, a second thread (`-thread1 FILE.s`,
`-config1`, `-tx1`), and the run's `-tx`, `-cycles`, `-inputs` and
`-stimulus` (input levels over time, "CYCLE HEX" per line). It prints
every change of the pins' outputs ("pins CYCLE XX", hex) and every word a
thread pushes to the host ("rx CYCLE WORD", decimal; "rx1" for thread 1).
A stimulus is scripted in advance and cannot react to what the chip does.

## What you may and may not read in the repository

You MAY read, for your protocol only:

- its row in the README's protocol table, if it has one (pins, clock,
  line rate, role);
- in `test/test.py`, the chip-level test or tests for your protocol, ONLY
  to learn which decoder judges it, with which options and channels, and
  whether it uses the packaged decoders or `extra=True`; and
  `test/sigrok.py` and `test/extra_decoders.sh` for how decoding is run;
- the decoder's own source.

You may NOT open, list or search: anything under `examples/` (the
firmware), `host/` (the host driver), `bin/`, `hw/`, `src/`, `model/`,
`fpga/`, `playground/`, `docs/` other than what this brief names, or any
`.s`, `.hex` or firmware image anywhere; nor any other protocol's test or
census folder than the templates above. Do not read the firmware even to
check your own work. If a command's output happens to show firmware, stop
reading it and say so in your report.

From a repository test you may take the decoder, its options and channel
names, and the pins, clock and line rate the README gives. You may NOT take
its stimulus, device model, host words, payloads, timing schedule or
expected annotations: write those yourself from the protocol's public
specification. The task sheet's host interface is yours to design, under
the payload-only rule below.

## Your decoder

Part A: the decoder that judges the repository's own chip-level test for
your protocol. Part B: the decoder named on your protocol's line in
PREREG3. Either way, run it with sigrok-cli 0.7.2. If it is one of the
packaged decoders, use those (no SIGROKDECODE_DIR). If not, use
`REPO/test/extra_decoders`, which `test/extra_decoders.sh` built, by
setting SIGROKDECODE_DIR to it inside your script (as `test/sigrok.py`
does), with an environment variable that overrides that default. Change
nothing in any decoder. If more than one decoder judges, every one must
agree.

## Your folders

You are given a short name (the folder name), your part (A or B) and your
protocol's line in PREREG3.

- KIT = /Users/tavelarocque/census3-kits/<name>/ . It already holds isa.md
  and pe_sim; leave both untouched. You add exactly one file there:
  TASK.md.
- HIDDEN = REPO/flex/census3/<part>/<name>/hidden/ . Everything else you
  write goes here.

## The role

The role is fixed by your protocol's line in PREREG3. Build the task for
that role at a clock of at most 50 MHz; for Part A, use the pins, clock
and line rate the README's table gives, so the blind program can be
compared with the repository's.

- TRANSMIT: the chip drives the protocol's pins and the decoder decodes
  them.
- RECEIVE (all of Part B): follow PREREG3's "How a receiver is judged"
  exactly. The stimulus varies inside the specification's limits (bit
  rate, edge timing, pulse widths), with at least one case at each
  extreme the specification allows; the decoder must read your stimulus
  as the content you intend; the chip's "rx" words must carry exactly
  that content. Where the protocol has a check (parity, CRC), at least one
  case damages it and the sheet says what the chip reports then. Where
  the chip must answer on the wire, the decoder reads the answer too, and
  a scripted stimulus that cannot react must still make the answer
  checkable (fix in the sheet when the answer is due).
- BOTH: the chip drives the bus and reads a scripted device's replies; the
  sheet fixes when the chip sends, so the scripted reply lines up.

Do not say how to receive or send: the bit sampler, timed waits, polling
and the second thread are all the programmer's choice. Do not invent a
weaker protocol. If the role cannot be attempted on this chip at all,
write HIDDEN/OUT_OF_REACH.md with the reason and numbers, write no
TASK.md, and report that.

## TASK.md

Model it closely on round 1's `flex/census/ook/TASK.md`: keep its opening
and its "Rules for this test" section word for word apart from the
protocol's name. Then:

- "What to build": the protocol facts a programmer needs, with numbers,
  from the public specification: pins (P0 to P7), levels, bit order,
  framing, and every timing limit you will enforce. Say what one cycle is
  in ns.
- THE TASK SHEET FIXES THE HOST INTERFACE: the exact 16-bit TX words the
  test pushes and the exact RX words the firmware must push. They carry
  payload only, never line levels, pre-coded bits or anything the
  protocol computes (CRC, checksum, parity, stuffing). State plainly: "The
  host sends only the words defined above. All line coding, framing and
  timing must be done by the firmware."
- Any narrowing of the protocol, and any limit stricter than the
  specification, is stated with its reason.
- For a receiver, describe the waveforms the test will present, with
  their limits, and say they are scripted and cannot react.
- "What to hand in": `<name>.s`, `run_args.txt`, `notes.md`, and
  optionally `<name>_t1.s` if the programmer uses thread 1. `run_args.txt`
  holds any of `-config`, `-mode`, `-sampler`, `-bypass`, `-config1`, and
  `-thread1 <name>_t1.s`; the test supplies `-tx`, `-tx1`, `-cycles`,
  `-inputs` and `-stimulus` itself.

Do not tell the programmer anything about how to use the instruction set,
and nothing about how the repository does it.

## The hidden test

HIDDEN/accept.py, usage `accept.py RUN_DIR [seed]`, exit status 0 only on
a full pass, one line per case, final line `ACCEPT PASS` or `ACCEPT FAIL`.
Python standard library plus sigrok-cli only. It must:

- build the TX words and stimulus itself from the interface in TASK.md,
  for a few fixed cases and at least six seeded random cases;
- run RUN_DIR/pe_sim (always that exact path) on RUN_DIR/<name>.s with
  the arguments in RUN_DIR/run_args.txt, accepting every option listed
  under "What to hand in" (PREREG3 requires it), refusing anything else,
  and checking any pin modes the sheet requires;
- for a transmitter: turn the printed pin changes into a logic capture,
  run the decoder, and require the decoded content to equal what was
  sent, in order, with nothing extra; and check directly every timing
  limit TASK.md states that the decoder does not;
- for a receiver: as "The role" says;
- print, for the last passing case, one line
  `RATE bytes=<payload bytes> cycles=<cycles from first to last edge>`.

## Validate the judge before you finish

Write a generator of an ideal result (pin changes in the simulator's
output format for a transmitter, or the right "rx" lines for a receiver;
NOT chip firmware) and feed it to the same checking code. Show the judge
passes it and fails at least two deliberately broken ones (one wrong
bit, one timing limit or tolerance broken). Save the output as
HIDDEN/selftest_output.txt and record in HIDDEN/README.md what the judge
checks, what it does not, and every adjustment it makes to what it hands
the decoder.

## Hard limits

- Do NOT write firmware for the chip for this protocol, not even as a
  check. Leave no assembly, hints or solutions in KIT.
- Keep every file you create inside KIT or HIDDEN.
- Do not read anything under /Users/tavelarocque/census3-kits or
  REPO/flex/census3 other than your own protocol's folders.

## Report back, in under 200 words

The role, and anything left out and why; clock and pins; the host word
interface; the decoder and where it comes from; what the judge checks and
does not; the validation result (how many correct passed, how many broken
failed); every file of the repository you opened; and your view, with the
specific reason, of whether a solution is feasible on the documented chip,
without solving it.
