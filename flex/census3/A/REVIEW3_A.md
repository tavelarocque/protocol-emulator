# Review of round 3 Part A's task sheets and judges, before any attempt

Reviewer A: read only (this file is the one thing written). Protocols:
cjtag, j1850_vpw, sirc, sle4442, sdq. Paths are relative to the Part A
folder (`flex/census3/A/`) unless they name the repository or a kit;
"TASK" is the kit's sheet, `/Users/tavelarocque/census3-kits/<name>/TASK.md`,
"accept" is `<name>/hidden/accept.py`, "README.md" the judge's
`<name>/hidden/README.md`, `test.py` is `test/test.py` and "README" the
repository's README. Line numbers are those of the files as they stand.

What was checked, for every protocol: TASK.md against accept.py (every
check the judge makes and its numbers, every promise of the sheet against
the judge or README.md); host words against "payload only", with the two
required sentences, and every narrowing with its reason; the opening,
"Rules for this test" and the hand-in section against round 1's
`flex/census/ook/TASK.md`; hints about the instruction set; PREREG3's flag
rule, tested; that the decoders ran unchanged; every declared judge
adjustment; the self-tests, run here; kit integrity; feasibility on the
documented instruction set (no firmware written, not even a sketch);
copying from the protocol's chip-level test; the role against PREREG3's
line and the kit; the judge against PREREG3; what the length comparison
must say; and limits stricter than the specification.

Also checked:

- Kits. Each of the five kits holds exactly `TASK.md`, `isa.md`, `pe_sim`.
  Every `isa.md` has SHA-256 `7b73f596...`, every `pe_sim` `2897858c...`;
  the sheets are cjtag `fc3131ac...`, j1850_vpw `4ee1ccb8...`, sdq
  `bc99aa07...`, sirc `57ba75e3...`, sle4442 `78e79795...`. All match
  `flex/census3/KIT-hashes3.txt`.
- Opening and rules. Lines 1 to 25 of every sheet differ from ook's only
  in the title (line 1) and the "general knowledge of ..." clause (lines
  19-20; 19-21 in cjtag), which names the protocol. The two sentences "The
  host sends only the words defined above." / "All line coding, framing
  and timing must be done by the firmware." stand on lines of their own:
  cjtag 209-210, j1850_vpw 188-189, sirc 150-151, sle4442 226-227, sdq
  240-241. Every hand-in section matches ook's apart from the program's
  name and round 3's options. No sheet contains an em-dash.
- No hints. No sheet mentions side-set, autopull, autopush, the bit
  sampler, `clkdiv`, the CRC register, `crc_in`, `xor`, `wait`, `push` or
  any other instruction or setting (searched for each).
- Decoders. The `cjtag`, `sae_j1850_vpw`, `ir_sirc`, `ir_irmp`, `sle44xx`
  and `sdq` decoders the judges load are byte-identical to
  `test/extra_decoders.src/libsigrokdecode/decoders` (apart from
  `__pycache__`); that tree is at 71f45144 (the commit
  `test/extra_decoders.sh` fixes) with a clean `git status`, before and
  after every run here. No judge of this part changes a decoder.
- Flag rule (PREREG3), tested here with an idle program against all five
  judges (80 runs): every judge accepts `-config`, `-mode`, `-sampler`,
  `-bypass`, `-thread1 <name>_t1.s` with `-config1`, and all six together,
  and the kit's `pe_sim` runs each without a simulator error (the idle
  program then fails on the waveform, as it should). Every judge refuses
  `-tx`, `-tx1`, `-cycles`, `-inputs`, `-stimulus`, `-lines`, `-help`,
  `-thread1 other.s`, an unknown `-foo`, and a file without the required
  pin modes, each with a clear message. Small differences, none of them a
  fault: sirc and sdq refuse `-thread1 ./<name>_t1.s` while sle4442 and
  cjtag accept it (every sheet names the bare file); sle4442 also accepts
  the double-dash spelling of an allowed option.
- Self-tests, run here (`python3 -B selftest.py`, at most two at a time):
  every one ends `SELFTEST PASS`, exit 0. cjtag (seed 1, 37 s): 10 good
  runs pass, 27 broken fail, each on 13 cases; 6 good and 15 bad
  `run_args.txt` handled; the real `pe_sim` with an idle program fails
  cleanly. j1850_vpw (seeds 1 to 3): 9 good, 29 broken, 441 verdicts, end
  to end passes; 5 good and 16 bad `run_args.txt`. sirc (seeds 1 to 3):
  48 ideal and 36 allowed variants pass, 22 broken fail (129 verdicts, 3
  skipped as not applicable); IRMP's repetition rules checked. sle4442
  (seeds 1 to 3): 504 passing and 1197 faulty verdicts as expected,
  ACCEPT PASS end to end. sdq (seeds 1 to 3): 42 ideal cases pass, 12
  faults fail (among them sample_late, no_crc_check, crc_forwarded,
  ignore_presence); 3 accepted and 13 refused `run_args.txt`. After all
  runs the SHA-256 of every file under the five kits and five `hidden/`
  folders is unchanged, and no `.s` file or copy of a `test.py` helper is
  in any of them.
- CRC examples, recomputed here: J1850's CRC-8 is 0x4B for "123456789"
  and 0xBE for the j1850 sheet's example frame; SDQ's CRC-8 is 0xA1 for
  "123456789", and the sdq example's ROM, command and memory CRCs (0xEE,
  0x76, 0x6F) are right.

What I read in the repository: PREREG3.md, census3's EXAMINER3.md,
REVIEWER3.md, KIT-hashes3.txt and Part A's examiner-reports.md; round 2's
REVIEWER_B.md and REVIEW_B1.md; round 1's ook TASK.md; the README's
protocol table rows for my five (338, 345-348, and the 1-Wire row, 289,
for SDQ), its paragraph on IRMP (379-382), and one line seen in a grep
(128); in `test.py` the chip-level tests of my protocols (the cJTAG test
around 1540-1700, J1850 around 8280, SIRC around 8340-8350 and
10265-10275, SLE 4442 around 8460-8480, SDQ around 8615-8635);
`test/sigrok.py` and `test/extra_decoders.sh`. Reading by line ranges I
may have seen a few lines of neighbouring tests; nothing of them was
used. No firmware, host driver, `.s` or `.hex` file was opened, nor
anything under `examples/`, `host/`, `bin/`, `hw/`, `src/`, `model/` or
`fpga/`.

## Summary

| Protocol | Verdict |
|---|---|
| cjtag | OK |
| j1850_vpw | OK |
| sirc | FIX (an address and the receiver model from the repository's test) |
| sle4442 | OK (pins, clock and CLK rate are the test's: report as a departure) |
| sdq | FIX (a fixed case repeats the test's session) |

No BLOCK. Every task is feasible on the documented chip; cjtag is the
longest.

## Cross-cutting

**X1. Pins and clocks from the tests.** Every pin choice in Part A
coincides with its repository test's (cjtag P0 TCKC and P1 TMSC; j1850_vpw
P0; sirc P0; sle4442 P0 RST, P1 CLK, P2 I/O; sdq P0), and every clock is
the tests' 10 MHz except cjtag's 50 MHz. The README gives no pins and no
clock for any of the five. RESULTS3 should report these as departures, as
the organiser's notes already do for sirc, sle4442 and sdq; for j1850_vpw
and cjtag the pins coincide too.

**X2. The length comparison.** What the blind task does beside the
repository's (README row's count):

| Protocol | README | Blind task, compared |
|---|---|---|
| cjtag | probe, OScan1, 55 | The repository's host calls `activate()`, `reset()` and the shifts separately (test.py around 1659). The blind firmware makes the whole start sequence (both escapes, the JTAG reset, OAC, EC, CP) and every TAP path itself from scan words: more. |
| j1850_vpw | transmitter, 10.4 kbit/s, 55 | Same role; the blind task adds frames of any length marked by bit 8, several frames with the IFS between them, and the CRC-8 on the chip. Comparable, a little more. |
| sirc | transmitter with carrier, 40 | The repository's test sends one 12-bit frame (test.py 8346-8349); the blind firmware does all three formats and keeps the 45 ms period across frames: more. |
| sle4442 | reader, 40 | The blind task adds Read Protection and Read Security and computes the byte count 256 - N itself: more. |
| sdq | on the 1-Wire controller, no new firmware (1-Wire row: 25) | Not like for like. The 1-Wire controller's framing is in the host driver (README 128: "1-Wire, JTAG and MDIO engines with the framing in the driver"); the blind firmware sequences reset, presence, both commands and every CRC check on the chip. |

## cjtag: OK

1. Fairness. Sheet and judge agree on every number: the TCKC grid (TASK
   55-79; accept 337-372); TMSC changing only from F + 1 to R - 1 (accept
   374-414); the escapes (TASK 81-111; accept 384-399); release of TMSC
   from F + 10 (TASK 128-134; accept 429-435); the scripted target (TASK
   160-169; accept 200-219); host words `0x1000 + n` and `0x2000 + n`
   with TDI bits least significant first (TASK 178-207; accept 177-195);
   the decoder's modes and bit strings (accept 463-519); rx words (accept
   522-531).
2. Payload only: a scan's kind, length and TDI bits. No TMS bit, level or
   timing is in a word. Both sentences present (209-210).
3. Judge: sigrok's `cjtag`, unchanged; nothing is adjusted in what it is
   handed. The grid and TMSC timing are checked directly.
4. REVIEW NOTE (escapes at 8 and 6). Stated with a reason: TASK 109-111
   fixes them so that "every edge has one place", which holds (the judge
   pins every TMSC edge). The deeper reason is the decoder: its `pd.py`
   285-295 takes 8 or more edges as a reset and exactly 6 as a selection,
   so 7 is ignored. IEEE 1149.7 allows 8 or more for reset and 6 or 7 for
   selection, so 8 and 6 are inside the standard. Optional: add the
   decoder's reason to the sheet in one clause.
5. REVIEW NOTE (50 MHz). The clock is the examiner's, not the test's (the
   test runs 10 MHz with TCKC about 2.3 MHz, 13 cycles per JTAG clock of
   three TCKC periods). Instruction counts stay comparable: what differs
   is cycles per TCKC period, about 50 here against about 4.3 there, so
   the blind firmware has slack but needs delays. Report under X1.
6. Copying: none. The test's IDCODE 0x15A0E83D (test.py 1543) and its
   session (`shift_dr(0, 32)`, `shift_ir(0b1111, 4)`,
   `shift_dr(0b1011, 4)`, around 1659) are not used. The sheet's 0x4BA00477
   is a public Arm debug-port IDCODE, and reading a 32-bit DR with TDI 0
   is generic. Pins coincide (X1).
7. Feasible but long. The trap is a TMSC change in the same cycle as a
   TCKC edge; the sheet's window (F + 1 to R - 1) makes the rule clear.

## j1850_vpw: OK

1. Fairness. The pulse limits are J1850 VPW's transmitter limits (62-66,
   126-130, 198-202 us), checked directly; IFS at least 300 us; the 2 ms
   maximum gap has a stated reason. The decoder's annotations, CRC
   included, are checked (accept), and the sheet's example CRC 0xBE is
   right.
2. Payload only: one word per byte, bit 8 marking a frame's last byte; the
   CRC is the firmware's. Both sentences present (188-189).
3. REVIEW NOTE (fourth byte 0x01). Confirmed here by running the
   unchanged decoder on a frame whose mode byte is 0x01: with a data byte
   after it, a TypeError (a tuple formatted as a number, `pd.py` line
   122); with none, a NameError (`ss` not defined, `pd.py` 119-123 in
   `handle_databytes`). Both happen at `handle_eof`, after the EOF
   annotation. Mode 0x03 decodes cleanly. The sheet states the narrowing
   with its reason (TASK 207-209 and 216), and the judge rerolls 0x01
   (accept 374-375).
4. Copying: none. The test's frame `[0x68, 0x6A, 0xF1, 0x03]` (test.py
   8284) is not used. P0 and 10 MHz coincide (X1).
5. Optional wording. The first frame's window, cycles 4000 to 20000 (TASK
   119-123), has no stated reason; "(so the line is seen idle first)" or
   similar would do. Hand-in item 3 (TASK 237) says the test gives `-tx1`;
   it does not, and nothing says thread 1 gets no words. Say "the test
   gives `-tx`; thread 1 receives no words".
6. Feasible, comfortably.

## sirc: FIX

1. Fairness. Sheet and judge agree: 40 kHz carrier on a 250-cycle grid,
   every rise +-2, 63 to 125 cycles high (accept 66-69), 600 us units,
   frames 45 ms start to start, the first rise between cycles 1000 and
   50000, P0 low by 100 and at the end; both decoders must read every
   frame.
2. Payload only: bit count, command, address, extended byte. Both
   sentences present (150-151).
3. FIX (a): address 0x01 is the test's. The test sends command 0x15,
   address 0x01 (test.py 8349 and 10273). The sheet's example uses
   address 0x01 (TASK 105-107, the address rows of the table 119-123, and
   the word 0x0001 in 145-148), and the judge's fixed cases use it (accept
   463, 467, 471: "the task sheet's example", "the task sheet's three
   formats", "a key held"), as does the self-test (selftest.py 65, 67, 76,
   92). README.md 243 says the test's address "is not used anywhere here";
   that is wrong. Address 1 is SIRC's TV address, so this is weak copying,
   but the brief forbids the test's payload and the fix costs nothing.
   Change: replace address 0x01 by one of the examiner's own in all those
   places, for example 0x04 (one 1 bit, so every frame keeps its length);
   redo the example's address rows (119-123) and words (145-148); correct
   README.md 98 and 243; rerun the self-test.
4. FIX (b): the receiver model's hold, 375 cycles (1.5 carrier periods),
   is the test's. README.md 147-148 says "The 1.5-period figure is the one
   a comment in the repository's test gives"; the test has
   `ir_receiver(dut, 0, 375)  # 1.5 carrier periods` (test.py 8346 and
   10271). That is the device model the decoders read through. Change:
   pick the examiner's own figure, for example 500 cycles (two carrier
   periods; a mark of n units then reads as 6000 n + 250 cycles, still far
   inside both decoders' tolerances), in accept 69 (`HOLD`) and its
   docstring (accept 22-23), TASK 37-38, and README.md 143-153 (drop the
   sentence about the test's comment); rerun the self-test to show both
   decoders still read every frame and the faults still fail.
5. REVIEW NOTE (beyond pins and clock). Yes: the address 0x01 and the
   1.5-period receiver hold, both fixed above. The command values, the
   formats, the timing schedule and the expected annotations are not the
   test's. P0 and 10 MHz are a departure (X1).
6. REVIEW NOTE (`build_irmp.sh`, the receiver). The script builds IRMP
   from `extra_decoders.src` at 71f45144, which is unchanged (clean
   `git status`); it differs from the repository's Linux build only by
   `-undefined dynamic_lookup` and the Homebrew Python include path.
   Rebuilt here with the same install name, it gives a byte-identical
   `libirmp.dylib` (SHA-256 `945005b1...cac13bf79`). The receiver model
   cannot pass a waveform without a correct carrier: it reacts only to
   rises, and the waveform check pins every rise to +-2 of a 250-cycle
   grid with 63 to 125 cycles high; the self-test's faults "steady level"
   and "39.84 kHz carrier" fail.
7. Optional. The sheet says the firmware pushes no words (TASK 142-143),
   but the judge does not count a pushed word as a fault (declared,
   README.md 162-163); either check it or say "any word pushed is
   ignored". The duty limits (63 to 125 cycles high) and the start window
   (1000 to 50000) have no stated reason.
8. Feasible, comfortably.

## sle4442: OK (pins, clock and CLK rate are the test's: report as a departure)

1. Fairness. Sheet and judge agree on the CLK slots, edges and I/O timing
   (TASK 141-164; accept `check_waveform` 327-450), the decoder's
   annotations, which start with "Interrupt" (accept 474-517), and the rx
   words, one per byte from the card (accept 541-546).
2. Payload only: reset, or a command's control, address and data bytes.
   Both sentences present (226-227).
3. Judge: `sle44xx`, unchanged; nothing adjusted.
4. REVIEW NOTE (scenario, addresses, data, contents). Not the test's. The
   test fills memory with A2 13 10 91 followed by (37 a + 11) (test.py
   8468) and reads main memory from 0xF8 (8479); the card answers 2 us
   after a falling edge. The sheet's example is reset then Read Main from
   0xFC; contents follow (73 a + 29); the card's delay varies 1 to 2 us.
   The ATR A2 13 10 91 is the SLE 4442's standard Answer-to-Reset, which
   any reader must expect (as round 2 allowed usb_ls's standard
   descriptor). Pins P0, P1, P2, 10 MHz and the 40 kHz CLK equal the
   test's: a departure (X1).
5. Feasible, comfortably; the work is the 256 - N byte count and
   open-drain I/O.

## sdq: FIX

1. Fairness. Sheet and judge agree on the schedule (TASK 100-135; accept
   161-184 and 315-347), the device's timing ranges (TASK 137-161), the
   narrowings with their reasons (TASK 163-180: no EPROM writes at 12 V,
   no page-CRC reads, no status memory) and the status word (TASK
   220-238).
2. Payload only: `0x0100` READ ROM, `0x0200 + A` READ MEMORY from A. Both
   sentences present (240-241).
3. Judge: `sdq` with `bitrate=13158` (a 76 us slot), unchanged; the
   option is a decoder option, allowed.
4. FIX: one fixed case repeats the test's session. The test does
   `read_rom()` then `read_memory(0x7E)` (test.py 8632); the judge's case
   "no device, then a device" ends with `tr_rom(EXAMPLE_ROM)` then
   `tr_mem(EXAMPLE_MEM, 0x7E)` (accept 531-533), the same commands from
   the same address. README.md 201 says "the addresses are this test's
   own"; for 0x7E it is not. Change: use another start address in accept
   533, for example 0x7B, correct README.md 201 if needed, and rerun the
   self-test.
5. REVIEW NOTE (nothing else from the test). Apart from 0x7E above,
   nothing: the test's ROM 09 5A 3C 81 00 24 7E and its memory (29 a + 3)
   (test.py 8621) are not used, and its device timing (a 0 held 45 us,
   presence 120 us) is replaced by ranges from TI's table. P0 and 10 MHz
   are the test's: a departure (X1). The 76 us slot comes from the
   decoder option the test also uses, which a judge needs to read the bus.
6. REVIEW NOTE (a CRC hint). None. TASK 71-75 gives the polynomial, the
   start value, the bit order, the check value 0xA1 and that a block
   followed by its CRC leaves zero. It names no instruction, register or
   setting. The zero-residue sentence is a public property of any such
   CRC; optional to drop it.
7. Feasible. `crc_in` is one setting per thread, so the written bytes
   must also pass through `in`, or the CRC be computed in software with
   `xor`; both are possible on the documented chip.

## Smaller notes

- The 1-Wire controller row (README 289) gives 25 instructions; the SDQ
  row says no new firmware. The length comparison for sdq must say both.
- No judge wrote into its own folder during the runs here (hashes
  unchanged).
