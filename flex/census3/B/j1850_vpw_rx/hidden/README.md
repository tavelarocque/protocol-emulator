# Hidden test: SAE J1850 VPW receiver

The examiner's side of round 3, Part B, for PREREG3 Part B line 18, "SAE
J1850 VPW: receiver (`sae_j1850_vpw`)", drawn third in
`flex/census3/B/ORDER3.md`. The programmer gets only the kit
(`/Users/tavelarocque/census3-kits/j1850_vpw_rx/`: `isa.md`, `pe_sim`,
`TASK.md`) and never sees this folder until the firmware is handed in. No
firmware for the chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_rx.py` | an ideal J1850 VPW receiver in Python that reads a stimulus file and prints "rx" lines, with named faults. Not chip firmware, and it shares no code with `accept.py` |
| `selftest.py` | checks the judge: the interface, every result, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## The judge's decoder

PREREG3 names `sae_j1850_vpw`. It is not in sigrok-cli 0.7.2's package
(libsigrokdecode 0.5.3); the repository's own chip-level test runs it with
`extra=True`, as `sae_j1850_vpw:data=vpw`, from `test/extra_decoders`,
which `test/extra_decoders.sh` fetched from libsigrokdecode at commit
`71f4514`. `accept.py` sets `SIGROKDECODE_DIR` to `REPO/test/extra_decoders`
(found from its own path); `J1850_DECODERS` in the environment overrides
it, and an empty value leaves sigrok-cli's own search path. The decoder is
unchanged. It runs as `sae_j1850_vpw:data=P0` with the annotation classes
`sof:byte:ifs:warn`, on a VCD of P0 at 10 MHz (timescale 100 ns, so one
sample per chip cycle).

What this decoder does and does not do, which shaped the sheet and the
judge:

- It reads the line active high (its SOF must be a high pulse), 1x and 4x
  speed, the speed chosen by the SOF's length. It measures every symbol in
  whole microseconds, truncated (`int()` of the sample count over the
  rate): a short is 24 to 96 us, so up to 96.9 us, a long 97 to 169 us, an
  SOF 164 to 244 us. SAE J1850 says a long is "more than 96 us", so between
  96 and 97 us the decoder and the standard disagree; the sheet's ranges
  (short 35 to 96 us, long 97 to 163 us, SOF 164 to 239 us, whole
  microseconds) are where both agree. At 10 MHz the truncation is exact for
  every width the test uses (it errs only at 249 and 251 us).
- It does not check the CRC ("TODO Verify checksum's correctness"). The
  judge computes the CRC itself.
- `handle_databytes` uses `ss` and `es`, which are not defined there, when
  the fourth byte of a frame (its "mode") is 0x01: sigrok-cli stops with a
  Python error. No frame here has a fourth byte of 0x01 (the sheet says
  so).
- A frame of fewer than 5 bytes gets the warning "Short data phase". Every
  frame here has a three-byte header, 1 to 8 data bytes and the CRC: 5 to
  12 bytes.
- It cannot read an in-frame response (it would take the normalisation bit
  and the response for more bytes). Every frame's header has K = 1 (no
  response).
- It finds EOF after 240 us without an edge and does not tell EOF from IFS.
- Started inside a frame, it resynchronises only on an SOF, and while
  doing so it takes an active symbol of 41 to 60 us for a 4x SOF and
  decodes nonsense at 4x until the line is idle. So in a run that joins a
  frame part way, the judge ignores every annotation from cycle 0 to that
  frame's last edge, inclusive; the frames after it are read correctly
  (shown on every such case, 748 of them, below).

Adjustments to what the decoder is handed: none to the line. The VCD is
the stimulus itself, P0's level from cycle 0 (low, or the level of the
joined frame), every change at its cycle, and a last timestamp at the end
of the run. The only adjustment is the one above: annotations of a joined
frame are not looked at.

## The role, and what is left out

RECEIVE, as PREREG3's line says. On J1850 a receiver answers on the wire
only with an in-frame response, which a frame asks for in its header and
which is optional; every frame here forbids it, so the chip drives no pin.
It must: measure every symbol, tell short from long and passive from
active, find the SOF (a rise after at least 280 us of passive line), find
the end of the frame (passive for longer than 163 us), assemble the bytes
most significant bit first, check the CRC-8, and hand the host the bytes
without the CRC byte, which means holding each byte back until it knows
the byte is not the last.

Left out, each stated in the sheet with its reason:

- **4x mode** (16 and 32 us symbols): a manufacturer's extension for
  programming modules, not ordinary SAE J1850 traffic.
- **In-frame responses**: optional in the protocol, the answering nodes'
  part, and unreadable by the decoder.
- **Whole microseconds**: "more than 34 us" taken as 35, "more than 96 us"
  as 97, "more than 163 us" as 164 (see the decoder above).
- **Frames of fewer than 5 bytes, and a fourth byte of 0x01**: the decoder.
- **A clean line**: no noise pulses, no break symbol, no truncated frame or
  odd bit count, no arbitration visible (one sender at a time). The other
  nodes are scripted and cannot react.

Not left out: the full receiver tolerance of the standard on every
symbol, each drawn independently (a 96 us short next to a 97 us long), the
shortest interframe separation (280 us), runs that join a frame part way
(including inside its SOF, with 229 us or more of SOF still to come, which
looks like an SOF to a receiver that does not wait for an idle line), and
damaged CRCs.

## Clock, pins and host words, as TASK.md states them

- Core clock 10 MHz, one cycle 100 ns (1 us = 10 cycles). Not from the
  README: its J1850 VPW row gives only the role (transmitter, 10.4 kbit/s)
  and the judge, and Part B's role is the receiver. 10 MHz makes the 1 us
  that separates the widest short from the narrowest long 10 cycles, and
  keeps a run near a million cycles.
- P0 is the input, high = active. It must stay an input (`-mode 0=pp` or
  `0=od` is refused). P1 to P7 are not connected and ignored; the stimulus
  holds them at 0.
- No TX words. RX words, for each whole frame: one per byte before the CRC
  byte, the byte in bits 7..0; then 0x0100 if the CRC byte is right,
  0x0101 if it is wrong. Nothing for a frame the run joined. The sheet's
  example, `48 6B 10 41 0D 32 BA`, gives 0x0048, 0x006B, 0x0010, 0x0041,
  0x000D, 0x0032, 0x0100.
- A byte's word no earlier than the edge ending that byte's last bit; the
  end word no earlier than the frame's last edge; every word of a frame no
  later than 280 us (2800 cycles) after the frame's last edge, which is
  the earliest the next SOF can rise.
- Only thread 0's words (`rx`) count; any `rx1` line fails the case.
- The sheet says: "The host sends only the words defined above. All line
  coding, framing and timing must be done by the firmware." The words
  carry payload only: the CRC byte is checked on the chip and never sent.

## What the judge does

For each of 18 cases (ten fixed, eight from the seed) it:

1. Builds the line: 1 to 5 whole frames (a three-byte header with H = 0
   and K = 1, 1 to 8 random data bytes, the CRC-8), each symbol's width
   chosen by the case's rule inside the sheet's ranges. The run starts
   idle (first SOF 500 us to 2 ms in) or inside a frame (in an active
   symbol, a passive one, or early in a 239 us SOF); frames are 280 us to
   3 ms apart (280 us in 30 % of gaps); after the last frame the line is
   passive for 1 ms. Some frames have one bit of a data byte or of the CRC
   byte turned over after the CRC was made.
2. Requires sigrok's decoder to read exactly those frames: for each, "1x
   SOF" from the SOF's rise to its fall, every byte (CRC byte included) as
   sent, in order, and "EOF" starting at the frame's last edge, with no
   warning and nothing else (outside a joined frame).
3. Runs `RUN_DIR/pe_sim run RUN_DIR/j1850_vpw_rx.s -stimulus FILE
   -cycles N` with the flags of `run_args.txt`, from `RUN_DIR`. N is the
   last edge plus 10000 cycles.
4. Requires the "rx" words to equal the expected words, in order, none
   missing, none extra, each inside its window, and no "rx1" line.

The fixed cases: the sheet's example at nominal widths; every symbol at
the bottom of its range with 280 us gaps; every symbol at the top of its
range, 12-byte frames, 3 ms gaps; shorts of 96 us and longs of 97 us
(with a damaged CRC byte); shorts of 35 us and longs of 163 us (with a
damaged data byte); five frames, three of them damaged; joined early in an
SOF; joined in an active symbol; joined in a passive symbol, with a 280 us
gap; every symbol at one end of its range or the other, at random. The
random cases: 1 to 5 frames, each damaged with probability 0.2, joined
with probability 0.3, every symbol at one end of its range in a quarter of
them, uniform over the range otherwise.

`run_args.txt` must be one line (empty allowed) of `-config`, `-config1`,
`-mode`, `-sampler`, `-bypass` and `-thread1 j1850_vpw_rx_t1.s` (with
`./` allowed, and the file present), each with a value; flag names may be
shortened as `pe_sim` allows (an exact name first, then an unambiguous
prefix). Anything else (`-stimulus`, `-cycles`, `-inputs`, `-tx`, `-tx1`,
`-lines`, `-help`, an ambiguous prefix, a flag without a value, two lines,
P0 not an input, another thread-1 file) is a setup failure. After the case
lines it prints, for the last case that passed, `RATE bytes=<header and
data bytes of its whole frames> cycles=<cycles from its first whole
frame's SOF rise to its last edge>`. The rate is the line's, not the
firmware's: a receiver cannot change it. A simulator error or an exception
inside the judge is a failure, never a pass.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`, about two
minutes).

The stand-in simulator (`ideal_rx.py` behind a wrapper named `pe_sim`)
reads the judge's stimulus file and decodes it from the edges alone, two
cycles late and high in cycles 0 and 1 as a thread sees it, with its own
CRC code: it never sees the bytes the judge put in. So a correct result
passes only if the judge's line, the judge's expected words, the
stand-in's reading of the sheet and sigrok's decoder all agree.

- Interface: the judge's example case gives the sheet's seven words, the
  CRC check value 0x4B and the example's CRC byte 0xBA, and the sheet
  prints them, the example's edges, its deadline (69200), its N (76400)
  and the host-words sentence.
- Results: 16 results on 5 seeds, 80 verdicts, all as expected. The three
  that must pass do: the ideal (each byte when the next byte's first
  symbol ends, the end word 200 us after the last edge); every word at the
  earliest the sheet allows; every word at the latest. The 13 broken ones
  all fail: one bit wrong (18 of 18 cases); short and long split at 100 us
  (15 of 18) and at 90 us (15 of 18), the timing tolerance broken both
  ways; the frame taken to end after 150 us of passive line (15 of 18);
  the end word one cycle late (18 of 18); a byte one cycle early (18 of
  18); the CRC byte reported (18 of 18); the CRC not checked (6 to 12 of
  18, the cases with a damaged frame); a joined frame reported (4 to 6 of
  18, the joined cases); a word dropped, a word twice, two words swapped,
  a word from thread 1 (18 of 18 each). No verdict came from the stimulus
  check: sigrok agreed with the line in every case. Separately, the
  stimulus check alone passed on every case of seeds 1 to 300 (2400
  random cases, 748 of them joined, and the fixed ones).
- RATE: for the ideal the line equals the figure from the last case's own
  frames, on every seed (seed 1: `RATE bytes=28 cycles=327959`).
- Hand-in rules: seven good `run_args.txt` files (empty; `-config`; three
  `-mode`s with P0 an input; shortened `-mo`, `-sa`, `-by`; `-sampler`,
  `-bypass` and `-config`; `-thread1` with `-config1`; `-th ./NAME_t1.s`)
  were accepted, sixteen bad ones (`-stimulus`, `-s`, `-cycles`,
  `-inputs`, `-tx`, `-tx1`, `-lines`, `-help`, `-mode 0=pp`, `-mode 0=od`,
  `-c`, `-conf`, `-thread1 other.s`, `-thread1` with the file missing, two
  lines, a flag without a value) were each refused as a setup failure.
- The real simulator: the kit's `pe_sim` behind a wrapper, with a
  one-instruction program that loops on itself (not J1850 firmware,
  written into a temporary folder and removed), once alone and once with
  the same program as `-thread1 j1850_vpw_rx_t1.s -config1 clkdiv=3`. It
  accepted the command line, the stimulus file and the thread-1 path, and
  all 18 cases failed cleanly ("0 words pushed"), with no RATE line.

## What the judge does not check

- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must
  put the real simulator into the run folder themselves.
- `run_args.txt` may set configuration registers (`clkdiv`, `timeout`,
  `timeout_vector`, the CRC settings, the bit sampler and so on). Those are
  the chip's hardware, not the instruction set; read `notes.md` and the
  line when hand-ins are compared.
- A clean line only: no noise or glitches, no break, no 4x, no in-frame
  response, no frame cut short or of an odd bit count, no line idle for
  more than 3 ms between frames. The sheet promises none of them, so a
  firmware that breaks on them still passes.
- The short/long decision is tested only at the sheet's ranges: any
  threshold between 96.0 and 97.0 us passes, and the end of a frame may be
  decided anywhere between 163 and 280 us of passive line.
- Frames are reported only by their words: the judge does not check that
  the firmware rejects a malformed frame, since none is sent.
- Pins other than P0 are not looked at, and P0's output register is not
  either (P0 must be an input, so the chip cannot drive it).
- The host is never slow: the simulator pops the RX FIFO every cycle.

## Is a fully on-chip solution feasible?

Not shown: no firmware was written. My view from `isa.md` is yes, with two
points that need care. Time is plentiful: the shortest symbol is 350
cycles. The tight point is the 10-cycle window between a 96 us short and a
97 us long: a `wait ... timeout` stalls for exactly its budget, and the
two-cycle synchroniser delays both edges of a symbol alike, so one timed
wait with a budget near 965 cycles decides short or long to the cycle; a
counting loop of a few cycles a pass also fits in the window. The same
budget, waited out twice on a passive line (about 193 us), finds the end
of a frame (anywhere between 163 and 280 us works), and the idle line
before an SOF. One `timeout` and one `timeout_vector` serve every timed
wait, so the program must know at the vector which wait expired (state in
a register or a second level of waits). The second point is the CRC with
the byte held back: the CRC register (`crc_poly` 0xB8, the polynomial
written low power first, `crc_init` 0xFF) can take the bits, and a right
frame leaves a fixed residue, but with `crc_in` every `in` feeds it, so
moving the held byte into the ISR to push it would also feed it; the
programmer has to feed the CRC by `out` instead, or keep the held byte
out of the ISR's path, or compute the CRC another way (the v2.4 `xor` and
`and` help). X, Y, the ISR and the OSR are all likely to be in use. I
expect 40 to 80 instructions, within one or two pages, on one thread.

## What was read

In the repository: `flex/census3/EXAMINER3.md` (the brief),
`flex/PREREG3.md`, `flex/PREREG2.md`, `flex/PREREG.md`;
`flex/census/ook/TASK.md`; `flex/census/dcf77/TASK.md` and its
`hidden/README.md`, `hidden/accept.py` and `hidden/selftest.py`;
`flex/census2/partB/can/TASK.md` and the first 150 lines of its
`hidden/README.md`; the README's J1850 VPW row (one `grep` line); the
lines of `test/test.py` that a `grep -n -i "j1850\|vpw"` printed (the J1850
test's decoder string `sae_j1850_vpw:data=vpw`, its annotation rows and
`extra=True`; the grep also printed the test's docstring line "a tick of
1 us, CLKDIV 10 at 10 MHz", a line naming the host driver call and the
name of the firmware image it loads, `j1850_tx`, and the name of the
test's CRC function; nothing of its stimulus, frames or schedule was
used); `test/extra_decoders.sh`; parts of `test/sigrok.py` (the VCD
writer and `decode`); and `test/extra_decoders/sae_j1850_vpw/pd.py`.
Directory listings of the template folders (`ls -R`) showed file names,
including the hand-ins' `.s` file names, but no `.s` file was opened.
`flex/census2/c2/` was not read beyond its listing: its role (the chip
drives the bus and reads replies) does not arise here. No firmware, host
driver or other protocol's test or census folder was opened, and no
firmware appeared in any output. Part A's `j1850_vpw` folders were not
opened.

## Changes after review

The reviewer (`flex/census3/B/REVIEW3_B.md`) found that the judge let
`-mode` values such as `0x0=pp`, `+0=od` and `0=PP` through, and `pe_sim`
obeys them, so P0 could be made an output although the sheet requires it
to stay an input. `accept.py` now refuses any `-mode` value that does not
match `^[0-7]=(pp|od|in)$` (case ignored, as `pe_sim` ignores it), and
then refuses P0 in any mode but `in`. Probed on the kit's `pe_sim`: it
also obeys `00=pp` and ` 0=pp` (leading space), both now refused.

`selftest.py` gained seven hand-in rule cases: `-mode 0x0=pp`, `+0=od`,
`0=PP`, `00=pp`, `' 0=pp'` and `0=Od` are each refused as a setup failure,
and `-mode 0=IN -mode 1=PP` is accepted. Rerun on seeds 1, 2, 3, 7 and 11:
`SELFTEST PASS`, nothing wrong; the 80 fault verdicts are unchanged, and
there are now 8 good and 22 bad `run_args.txt` files, all as expected
(`selftest_output.txt`). Nothing else changed: not the sheet, the cases or
the checks on the words.
