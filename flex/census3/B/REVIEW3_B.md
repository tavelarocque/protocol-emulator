# Review of round 3 Part B's task sheets and judges, before any attempt

Reviewer for Part B, read only (this file is the one thing written).
Protocols, in the drawn order of `ORDER3.md`: usb_pd, can, j1850_vpw_rx,
uart, sirc_rx, wiegand, rc6, spdif, tdm_audio, ps2. `TASK` is the kit's
`/Users/tavelarocque/census3-kits/<name>/TASK.md`; `accept`, `README`,
`selftest` are the files in `B/<name>/hidden/`; `test.py` is
`test/test.py` and `README.md` the repository's README, both as they stand
at b13326d. Line numbers are those of the files as they stand.

What was checked, for every protocol: REVIEWER3.md items 1 to 9. TASK
against accept (every number the judge checks, every promise of the sheet);
host words against "payload only", with the two required sentences; hints
about the instruction set or the repository; the opening, "Rules for this
test" and hand-in sections against round 1's `flex/census/ook/TASK.md`;
PREREG3's flag rule, tested on the judge itself; copying from the
repository's chip-level test; the role against PREREG3's line, with every
left-out part checked against `isa.md` and `pe_sim run -help`; the decoder
unchanged and every adjustment to what it is handed; the self-tests, run
here; feasibility on the documented chip (no firmware written, not even a
sketch); limits stricter than the specification; and what the length
comparison must say.

Also checked:

- **Kits.** Each of the ten holds exactly `TASK.md`, `isa.md`, `pe_sim`.
  Every `isa.md` has SHA-256 `7b73f596...`, every `pe_sim` `2897858c...`,
  as `KIT-hashes3.txt` records. `pe_sim run -help` lists `-bypass`,
  `-config`, `-config1`, `-cycles`, `-inputs`, `-lines`, `-mode`,
  `-sampler` (enable pin invert sync_enable misses blank sample wrap sync
  prescale shift stuff), `-stimulus`, `-thread1`, `-tx`, `-tx1`.
- **Opening and rules.** Lines 1 to 26 of every sheet differ from ook's
  only in the title (line 1) and the "general knowledge of ..." clause
  (lines 19-20). The two sentences "The host sends only the words defined
  above." / "All line coding, framing and timing must be done by the
  firmware." stand on lines of their own: usb_pd 223-224, can 232-233,
  j1850_vpw_rx 165-166, uart 118-119, sirc_rx 143-144, wiegand 138-139, rc6
  160-161, spdif 150-151, tdm_audio 145-146, ps2 133-134. Every hand-in
  section names `<name>.s`, `run_args.txt`, `notes.md` and the optional
  `<name>_t1.s`, and lists exactly `-config`, `-mode`, `-sampler`,
  `-bypass`, `-config1`, `-thread1 <name>_t1.s`.
- **No hints.** No sheet names side-set, autopush, autopull, the sampler,
  the synchroniser, the CRC register, `clkdiv`, timeouts or any
  instruction, or says anything of the repository. Where a sheet defines a
  CRC (usb_pd's CRC-32, can's CRC-15, j1850's CRC-8) it is the protocol's
  own definition.
- **Decoders.** The packaged ones (`usb_power_delivery`, `can`, `uart`,
  `wiegand`, `ir_rc6`, `spdif`, `tdm_audio`, `ps2`) are
  `/opt/homebrew/share/libsigrokdecode/decoders`, every `pd.py` and
  `__init__.py` dated 2019-12-11 (the 0.5.3 release), nothing else in the
  folders but `__pycache__`. `ir_sirc` and `sae_j1850_vpw` in
  `test/extra_decoders` are identical (`diff -r`, apart from
  `__pycache__`) to `test/extra_decoders.src/libsigrokdecode` at the
  pinned 71f4514, whose work tree is clean. **No judge changes a decoder.**
- **Self-tests, run here** (`python3 -B selftest.py`, seeds as given
  below): every one ends in a pass, exit 0. After every run the SHA-256 of
  every file in the ten kits and ten hidden folders is unchanged, and no
  `.s`, `.hex` or temporary file is left in either.
- **Flag rule, tested** on each judge with a throwaway run folder holding
  the kit's `pe_sim`, a one-instruction loop (`loop: jmp loop`, not
  firmware for any protocol) as `<name>.s` and `<name>_t1.s`, a `notes.md`
  and the `run_args.txt` under test. Every judge got past setup (to its
  first case line, then failed cleanly) with each of `-config clkdiv=1`,
  `-mode` of an allowed pin, `-sampler enable=0`,
  `-sampler pin=0,blank=1,sample=2,wrap=3`, `-bypass 0x01`,
  `-config1 clkdiv=1`, `-thread1 <name>_t1.s`, and all of them on one line.
  Every judge refused at setup each of `-tx`, `-tx1`, `-cycles`,
  `-inputs`, `-stimulus`, `-lines` and `-thread1 other.s`. So all ten meet
  PREREG3's flag rule as EXAMINER3 words it. The pin-mode values are
  another matter (X1).

What I read in the repository: PREREG3.md, EXAMINER3.md, REVIEWER3.md, round
2's REVIEW_B1.md and REVIEWER_B.md, round 1's ook TASK.md, Part B's
ORDER3.md and examiner-reports.md, KIT-hashes3.txt, the README.md protocol
table rows for UART (288), PS/2 (299), CAN (300), Wiegand (304), RC-6 (313,
321), TDM (316), J1850 VPW (352) and SIRC (353), and in `test.py` the
chip-level tests of my protocols by line range: `test_uart_tx` (142),
`test_uart_duplex` (648), `test_thirdparty_uart` (780), `ps2_keyboard` to
`_ps2_identify_ok` (2476-2640), `test_can` and its frames (2793-2909),
`test_wiegand` (3335), `test_rc6_infrared` (3742), `test_wiegand_receive`
(3845), `test_tdm_audio` (7617), `test_j1850_vpw` (8266), `test_sony_sirc`
(8334), `test_rc6_on_chip` (10066), `test_sirc_irmp` (10266); also
`test/extra_decoders.sh` and the decoders' sources. A directory listing of
`test/` showed the names of the `.hex` images there; none was opened. No
firmware, host driver or `.s` file was opened. grep of `README.md` and
`test.py` for USB Power Delivery and S/PDIF finds nothing: neither has a
README row or a repository test.

## Summary

| Protocol | Verdict |
|---|---|
| usb_pd | OK |
| can | FIX (one identifier and three data bytes from the repository's test) |
| j1850_vpw_rx | FIX (pin-mode check, X1) |
| uart | OK |
| sirc_rx | OK |
| wiegand | FIX (pin-mode check, X1) |
| rc6 | FIX (earliest push times stricter than needed, with no reason) |
| spdif | FIX (pin-mode check, X1) |
| tdm_audio | FIX (pin-mode check, X1) |
| ps2 | FIX (fixed case 0 has the repository keyboard's bit timing; pin-mode check, X1) |

No BLOCK. Every FIX is small and changes nothing a programmer reads except
rc6's two sentences. spdif is the hardest of the ten (about 16 cycles a
bit at 50 MHz), hard but not shown impossible.

## Cross-cutting

**X1. Pin-mode values the judge does not parse as `pe_sim` does (FIX in
five judges).** `pe_sim run` takes a pin number in any form OCaml's
integer parser reads and a mode in any case. Checked here with `-lines`
and `-inputs 0x00`: `-mode 0x0=pp`, `-mode 00=pp`, `-mode " 0=pp"` and
`-mode 0=PP` all make P0 push-pull (`lines 0 01`), and `-mode +0=od` open
drain. Five judges match the value with a regex that misses some of
these, so a hand-in can make a pin the sheet says must stay an input
push-pull or open-drain and still be judged:

| Judge | Line | Gets through |
|---|---|---|
| j1850_vpw_rx | accept 426, `(\d+)=(pp\|od\|in)` | `0x0=pp`, `+0=od`, `0=PP` |
| wiegand | accept 353 | `0x0=pp`, `+0=od` |
| spdif | accept 369 | `0x0=pp`, `+0=od` |
| tdm_audio | accept 363 | `0x0=pp`, `+0=od` (sheet 48-49 says these are refused) |
| ps2 | accept 404 | `0x0=pp`, `+0=od` |

usb_pd (accept 448), uart (345-348), sirc_rx (382), rc6 (377-382) and can
(304-307) refuse every one of them. No hand-in would gain by it (a driven
input hides the stimulus), but the sheets state the rule and EXAMINER3
asks the judge to check the modes the sheet requires. **Fix, in each of
the five:** refuse any `-mode` value that does not match
`^[0-7]=(pp|od|in)$` case-insensitively (as usb_pd and can already do),
then apply the sheet's pin rule to the parsed pin and lower-cased mode;
rerun the self-test and save its output. Nothing in any sheet changes.

**X2. `-lines`, and mode letter case.** PREREG3 (118-119) says every
hidden test "accepts every option of the kit's `pe_sim run` in the
hand-in's arguments". `-lines` is such an option, and all ten judges
refuse it, as EXAMINER3's list (which omits it) directs. That is right:
it only changes what `pe_sim` prints, which the judge must parse, and the
sheets list the six options a hand-in may give. RESULTS3 should say so in
one line. usb_pd (accept 448) and sirc_rx (382) refuse `-mode 0=IN` or
`0=PP` in capitals, which `pe_sim` takes; `isa.md` documents lower case
only, so this costs nothing and is optional to change (with X1's
case-insensitive match).

**X3. Clocks and pins against the repository's tests.** None of the five
protocols with a README row gives a clock; README.md 408-410 says most
chip-level tests run at 10 MHz. Departures to report, none a block:
j1850_vpw_rx uses 10 MHz and P0, both equal to the repository test's
(the "CLKDIV 10 at 10 MHz" docstring, test.py 8267, which the examiner saw
in a search); tdm_audio's P0 BCLK, P1 FS, P2 DATA equal the test's
`pin_trace(clock=0, frame=1, data=2)` (test.py 7623), which is also the
decoder's channel order; can's 62.5 kbit/s is the test's decoder option
(test.py 2831), which EXAMINER3 allows. sirc_rx, wiegand and rc6 run at
1 MHz, usb_pd, spdif and tdm_audio at 50 MHz, the rest at 10 MHz, each
with its reason in its README. What matters for length is cycles a bit.

**X4. The length comparison.** README rows and what the blind task does
beside them:

| Protocol | README | Blind task, compared |
|---|---|---|
| usb_pd | none | No repository firmware; nothing to compare. |
| can | 59 + 91, a node (300) | Compare with the receiving program (the 91, if the order is the row's). The blind task adds extended frames (the repository's test sends base frames only), per-field words, and a status word for damaged attempts; it does no transmitting and sends no error flag of its own. |
| j1850_vpw_rx | 55, transmitter (352) | The repository has no J1850 receiver: not comparable. Compare with Part A's blind transmitter instead. |
| uart | 15 + 15, full duplex (288) | Compare with the receiver's 15. The repository's host sends two precomputed words, `divisor - 4` and `divisor // 2 - 1` (test.py 671-672, 801-802), and the word sets bit 8 for a high stop bit (677, 811). The blind firmware derives every time from one word D, flags framing errors and reports a break as one word. More work. |
| sirc_rx | 40, transmitter with carrier (353) | No repository receiver: not comparable. |
| wiegand | 17 + 16 (304) | Compare with the receiver's 16. The repository's host announces each frame's length (`expect(26)`, `expect(34)`, test.py 3887-3910) and splits the bits itself; the blind firmware finds the frame's end, tells 26 from 34, checks both parities and packs fixed words. Much more. Round 2's Part B also had a Wiegand task naming a receiver. |
| rc6 | 118, transmitter (313); 7 and 3 framed by the driver (321) | No repository receiver: not comparable. |
| spdif | none | Nothing to compare. |
| tdm_audio | 18, transmitter (316) | Not comparable: the blind task receives, finds the frame sync and slots with M unknown. |
| ps2 | 11 + 21, host both ways (299) | Compare with the repository's receiving program alone, whichever of the two it is. The blind firmware checks the parity on the chip and flags it in bit 8; how much of that the repository's host does is not visible without reading `host/`. |

**X5. Rules that differ between sheets, each consistent with its judge.**
Thread 1's words count in can (sheet 224), are ignored in wiegand and
tdm_audio, and fail the case elsewhere. rc6 and sirc_rx keep every pin an
input; the others leave the spare pins free, so a push-pull spare pin is
available as one bit of state in some tasks and not others. All are within
PREREG3; RESULTS3 may note them beside the results.

**X6. A test fault is marked.** Every judge prefixes a stimulus the
decoder reads otherwise with `stimulus:` (for example usb_pd accept 465,
spdif 385), as PREREG3's "a fault in the test, not in the hand-in" needs.
RESULTS3 should treat such a line as a test fault, not a failure of the
hand-in; running the seeds each self-test validated avoids the question.

## usb_pd: OK

1. Sheet against judge. 50 MHz, P0 the CC line and an input, P1 to P7 held
   0 and ignored (TASK 29, 41-50, 250; accept 51, 446-451, 469); 270 to
   330 kbit/s per packet (TASK 64-69; accept 53, 171); drift up to 0.24%
   inwards inside the 0.25% the sheet states (TASK 69-71; accept 56,
   176-179, 271-273); every edge within 7.5 cycles of its place (TASK
   72-78; accept 54, 192-203); preamble, the five SOP* kinds, the 4b5b
   table, nibble order and CRC-32 (TASK 84-152; accept 64-74, 85-133); the
   hold after EOP and gaps of 25 to 500 us (TASK 154-160; accept 189-191,
   214); damage never in the count nibble (TASK 162-168; accept 112-115);
   the words, one thread for all of them, the 195 us deadline and the
   earliest bound (TASK 193-221; accept 128-133, 209-210, 390-408).
2. Payload only. No TX words. The RX words carry the SOP* kind, the
   header, each data object in halves and the CRC verdict, which PREREG3
   requires; the CRC itself is not passed on.
3. Copying: none possible. No README row and no test; clock and pins are
   the sheet's own.
4. Judge: packaged `usb_power_delivery`, unchanged, SIGROKDECODE_DIR
   removed (accept 322). The one adjustment is 60,000 cycles of idle
   added to the decoder's capture so its 1 ms timer closes the last packet
   (accept 61, 319; README 80-82). It only touches the judge's own
   stimulus; the chip's words are compared directly. Sound.
5. Self-test, seeds 1 to 3: SELFTEST PASS. 4 correct variants pass on
   every seed (12 of 12: ideal, earliest, latest, all words from thread
   1); 12 broken ones fail on every seed (36 of 36), among them late by 10
   cycles, a header bit flipped, the CRC never checked, the verdict
   inverted, no clock recovery and too tight a half-bit threshold.
6. Stricter than the specification: none on the chip. The 150 ns edge
   spread and the 500 us gap bound limit the stimulus and are stated as
   the test's own.
7. Feasible, hard. A bit is 151 to 185 cycles; a half-bit interval is at
   most about 108 cycles and a whole bit at least about 136, jitter
   included, so one fixed threshold separates them at every rate without
   measuring it. The CRC-32 is the CRC register (`isa.md` 149-152 names
   Ethernet's) with `crc_in`; 4b5b decoding is comparisons; two threads of
   256 words give room; the 9750-cycle deadline is loose.
8. **REVIEW NOTE (GoodCRC).** Leaving it out is within the line. PREREG3's
   line 11 is "receiver of BMC packets, checking the CRC" and names no
   answer; the answers "How a receiver is judged" requires are the ones
   its lines name (CAN's acknowledge, the 1-Wire slave, the SPI reply).
   The sheet states the omission (TASK 31-32, 240-241) and keeps the
   deadline as the time the verdict is due. Its reason, "the chip here
   only receives", restates the omission rather than giving one. Optional
   wording for TASK 240-241: "PREREG3's line names a receiver that checks
   the CRC; GoodCRC is a packet of its own, with its own CRC-32, sent in
   BMC, which is a transmitter's job and not asked here." RESULTS3 should
   report it as a narrowing.

## can: FIX

1. Sheet against judge. The ACK window, A - 24 to A + 40 and 144 to 176
   cycles long, with a pulse more than 2 bits from any slot, in a damaged
   attempt's slot or a second pulse failing (TASK 157-165; accept 72-74,
   357-390); the six word kinds and their window, SOF edge to the end of
   the intermission (TASK 203-221; accept 182-193, 261-268); Tb 158.4 to
   161.6 cycles, jitter +-2, first SOF 2000 to 4000, 1 to 18 attempts, the
   retry at a + 18 (TASK 131-153, 186-190; accept 70-76, 167-179,
   630-643); `-tx1` only when thread 1 is used (TASK 365; accept
   584-585). P0 must be open-drain (TASK 44, 412), and the judge refuses
   `-mode 0=pp` and an empty line.
2. Payload only: identifier, format, extension, DLC, data, status; stuff
   bits, CRC, ACK and the response to a damaged frame are the firmware's
   (TASK 235-238).
3. Role: within PREREG3's line (removes stuff bits, checks the CRC,
   acknowledges). Left out with reasons that hold (TASK 334-354): the
   chip's own error flag (the packaged decoder reads no error frames, and
   a scripted sender cannot react), other errors, remote frames (the
   decoder reads a data field whatever RTR says), DLC above 8, an
   identifier with ID-10..4 all recessive, acceptance filtering.
4. Judge: packaged `can:can_rx=rxd:nominal_bitrate=62500`, `-A
   can=fields:warnings`, as test.py 2831 runs it; nothing adjusted in what
   it is handed (accept 43-44; README 200-208). The stimulus is decoded
   first, with ideal ACKs (accept 543-547). The decoder does not check the
   CRC, so the judge recomputes it (accept 506-515); the ACK on P0 is
   checked directly.
5. Self-test, seeds 1 to 3: SELFTEST OK, 104 checks. 2 correct receivers
   pass on every seed (6 runs); 16 broken ones fail on every seed (48
   runs): wrong_bit, no_destuff, free_run, late, early, short and long
   ACK, no_ack, ack_damaged, status_wrong, no_status_bad, extra_word,
   late_status, stray_pulse, ext_flag, both_threads. The output equals
   `selftest_output.txt`.
6. **REVIEW NOTE (the ACK).** Checkable, and a missing ACK fails. The sheet
   fixes A on the sender's own grid (A = t0 + a Tb), the scripted sender
   is written for a chip that acknowledges, and the judge checks P0's
   output against the window directly while the decoder, reading the
   wired-AND bus, must also see "ACK slot: ACK". A missing ACK fails twice
   ("no ACK for attempt 0" and the decoder's NACK), in the self-test's
   `no_ack` and in the do-nothing probe runs here. The window's reasons
   (TASK 167-175) hold, and the self-test has the decoder read all four
   corners of it.
7. **REVIEW NOTE (the error flag).** Stated (TASK 177-194, 336-341) and
   within the line, which names no error signalling. The scripted sender
   flags from the ACK delimiter, which is what ISO 11898-1 has a
   transmitter do on an ACK error, which is what a receiver withholding
   its ACK causes. One consequence the sheet states: P0 may go low only to
   acknowledge (TASK 163-165), so firmware that sends ISO's receiver error
   flag fails. That is stricter than ISO with its reason given; RESULTS3
   should report it as a narrowing.
8. Feasible, hard. `isa.md` 755-770 says the sampler's prescaler, shift
   and stuff removal were made for this receiver: with prescale 8 a bit is
   20 samples (under the 32 limit), `stuff` 5 destuffs, `shift` keeps the
   raw line on P0, and the CRC register with `crc_in` reads 0 over a right
   frame. Left to the firmware: counting fields in both formats and timing
   the ACK from the CRC delimiter.
9. **Fix: payloads from the repository's test.** accept 669,
   `(E, 0x1FBFFFFF, [0xAA, 0x55, 0x00])`, carries the first three data
   bytes of the test's frame 0x321 [0xAA, 0x55, 0x00, 0xFF] (test.py
   2793, 2837); it came into the judge from round 2's template, but it is
   still the test's payload. accept 671, `(B, 0x0F0, [0x00] * 8)`, uses
   the test's identifier 0x0F0 (test.py 2803, there the CRC-error frame
   with 0xDE 0xAD). The test's other frames, 0x123, 0x0F1, 0x7FF, 0x100,
   0x2C3, 0x555 and their bytes, are not used. Change accept 669's bytes to
   ones of the examiner's own (for example [0x5A, 0xA5, 0x00]) and accept
   671's identifier to another with long runs that the repository's CAN
   test does not use (for example 0x1E0); rerun `selftest.py 1 2 3` and
   save its output. The sheet's example 0x2C5 [0x1F, 0x80, 0x7E] is near
   the test's 0x2C3 [0x81, 0x7E, 0x00] but not the same; leave it.

## j1850_vpw_rx: FIX (X1 only)

1. Sheet against judge. Symbol ranges (TASK 67-71; accept 58-60); gaps and
   the first frame (TASK 179-188; accept 62-63); word windows, a byte's
   word no earlier than its last edge and every word no later than the
   frame's last edge + 2800 (TASK 156-163; accept 230-238, 386-402); end
   words 0x0100 and 0x0101 with the CRC byte held back (TASK 150-154,
   168-171); a frame joined part way reports nothing (TASK 181-186; accept
   191-212); SOF after at least 280 us passive (TASK 93-95). The example's
   arithmetic was checked here: CRC-8 of `123456789` 0x4B, the example's
   CRC 0xBA, residue 0xC4, cycles 19680, 66400 and 76400.
2. Payload only: no TX words; the RX words are the bytes and a CRC verdict.
3. Role: "receiver". 1x only is within the line, since 4x is a
   manufacturer's extension (TASK 196-199). Every header's K bit asks for
   no in-frame response, which is the answering node's part, optional in
   J1850, and unreadable by the decoder (TASK 109-113, 200-202). Both hold.
4. Judge: `sae_j1850_vpw` from `test/extra_decoders` (accept 54, override
   `J1850_DECODERS`), unchanged. One declared adjustment (accept 352-353;
   README 56-67): annotations up to and including a joined frame's last
   edge are ignored, because the decoder resynchronises badly (it can read
   a 41 to 60 us symbol as a 4x SOF). It cannot pass a wrong waveform: the
   stimulus is the judge's own, every whole frame after the joined one
   must decode exactly, and the chip is judged on its words. The CRC is
   checked by the judge (accept 236), since the decoder leaves it as a
   TODO.
5. Self-test, seeds 1 and 4: SELFTEST PASS. 6 of 6 good runs pass, 26 of
   26 broken fail, among them a wrong bit, the 1/0 threshold at 100 us and
   at 90 us, EOD taken at 150 us, a word one cycle late and one early, the
   CRC byte reported, the CRC not checked, a joined frame reported, an
   `rx1` word.
6. **REVIEW NOTE (the fourth byte).** Stated with its reason (TASK
   207-211), and a real decoder fault: `handle_databytes` (pd.py 112-123)
   formats a `(byte, ss, es)` tuple for mode 1, and with no data uses
   undefined `ss`/`es`, so sigrok-cli stops; frames under 5 bytes get
   "Short data phase" (pd.py 178-180). The repository's own test meets the
   same fault (test.py 8277-8280). Acceptable: the chip does not interpret
   the header, so firmware that handles 5 to 12 bytes handles any.
7. Stricter than the specification: whole microseconds narrow only the
   stimulus; the 280 us word deadline is the IFS, with its reason.
8. Feasible. At 10 MHz the shortest symbol is 350 cycles and the closest
   short and long (96 and 97 us) are 10 cycles apart, both edges through
   the same synchroniser: a timed wait or a counting loop resolves it.
   The CRC register with `crc_in` takes every IN, so holding a byte back
   through the ISR needs care; several ways exist (the v2.4 bitwise ops,
   OUT from a register, thread 1). Hard, not impossible.
9. Copying: none in payloads (the test's 68 6A F1 03, test.py 8287, is not
   used; the sheet's 48 6B 10 41 0D 32 is a standard OBD-II speed reply).
   Clock and pin are the test's (X3).
10. **Fix:** X1, at accept 426 (`-mode 0x0=pp`, `+0=od` and `0=PP` pass);
    rerun the self-test.

## uart: OK

1. Sheet against judge. D 32 to 10000 (TASK 53-55; accept 51); T from
   0.97 D to 1.03 D, edges rounded (TASK 56-63; accept 52, 91); idle 0 to
   20 D, at least D high after a low stop bit or a break, never a 0 byte
   in a frame with a low stop bit, breaks of 12 to 40 D, the first fall
   from cycle 1000 to 1000 + 3 D (TASK 64-78; accept 53-56, 168-175); the
   words, the break word, the window from the stop bit's start to 2 D
   after its end, no thread-1 words (TASK 96-112; accept 98-104, 287-305);
   N (TASK 149; accept 111).
2. Payload only: one TX word D, the nominal bit time, which is the host's
   setting of the rate PREREG3's line gives it ("rate set by the host"),
   not a level or a computed field. RX: byte, framing-error flag, break.
3. Judge: packaged `uart` at round(10^7 / D) baud, SIGROKDECODE_DIR removed
   (override `UART_DECODERS`, accept 207-217); no adjustment (README
   73-83). The README row's judge is cocotbext-uart, but PREREG3's line
   names `uart`, so this is not a departure.
4. Self-test, seeds 1 to 3: SELFTEST PASS, 85 checks. 3 correct variants
   pass on every seed (9 of 9: ideal, sampling at 0.4 D, pushing near the
   deadline); 9 broken ones fail on every seed (27 of 27): a bit flipped,
   sampling at 0.8 D, re-arming late, no framing error, several words per
   break, too late, a word dropped, a word extra, a word from thread 1.
   sigrok read all 329 lines of seeds 1 to 40 as intended. The self-test
   also refuses the prefixes `-s`, `-c`, `-conf` and `-t`.
5. Stricter than the specification: the 2 D deadline and D's range, both
   with reasons that hold (TASK 130-138).
6. Feasible. At D = 32 a sample offset between 0.27 D and 0.7 D meets every
   bit at 3%: about 6 cycles of margin either way. Back to back with a
   fast sender the stop sample comes 6 to 9 cycles before the next fall,
   so the push and re-arm must be quick. The repository's own receiver
   runs at D = 16.
7. **REVIEW NOTE (copying).** Nothing follows the repository's test. Its
   625 kbaud (D = 16, test.py 784-785) and 2% slow sender are not used: D
   runs from 32 and the sender is 3% off, as PREREG3 sets it. Its host
   words (two precomputed numbers, test.py 671-672, 801-802) and its word
   layout (bit 8 set for a high stop bit, 677, 811) are not this sheet's.
   Its payloads, 0x00 0xFF 0x5A 0x81 0xC3 0x0F (674, 684), "Hi, JS!" (802)
   and "\x00\xffOK" (809), are not sequences of the judge, whose fixed
   cases use "Hello, UART!" and common bit patterns (0x00, 0xFF, 0x5A,
   0xC3 appear singly). The sheet's example uses 'H', 'i', '!' (TASK
   114-116), three bytes of "Hi, JS!"; it is not a judged case and is a
   match by chance. Optional: change it (for example to 'O', 'k', '?') and
   the self-test's example with it. The examiner's exposure (firmware
   constant names in a search) is declared in README 198-201, and none of
   it is used.

## sirc_rx: OK

1. Sheet against judge. The limits table (TASK 65-70; accept 65); unit 540
   to 660 us and +-50 us per edge; repeats 75 units apart, at most 200 ms,
   at least 5800 us of silence (accept 56-63, checked in the generator at
   163-185); first fall 1000 to 20000; words `(bits << 8) | command` and
   `(ext << 8) | address` (accept 103), each from the frame's first fall
   to its last rise + 4000 (accept 357); no `rx1`. The sheet's three
   examples are fixed case 0.
2. Payload only: no TX words; the RX words carry the content and the bit
   count, which the firmware finds.
3. Judge: `ir_sirc` from `test/extra_decoders` (accept 52, override
   `SIRC_DECODERS`), active-low, unchanged, no adjustment. The judge asks
   for the bits, fields and warnings rows, so a decoder error fails the
   case; every range stays inside the decoder's own +-30% window.
4. Self-test, seeds 1 and 4: SELFTEST PASS. 8 of 8 good runs pass, 28 of 28
   broken fail (early, late, a flipped bit, threshold faults, frame end
   after 700 us, a 15-bit frame split as 20, a missing bit count, a dropped
   repeat, thread 1's words).
5. **REVIEW NOTE (tolerances).** Reasonable, and stated as the sheet's own
   (TASK 86-91; README 28-38): SIRC publishes nominal times only. A unit
   within 10% covers RC-clocked remotes (resonator remotes are far
   closer); +-50 us per edge, about two carrier periods at 40 kHz, is the
   order of a receiver module's pulse-width distortion.
6. **REVIEW NOTE (0x15 and 0x01).** No fixed case uses command 0x15 with
   address 0x01. Case 3 has address 0x15 in a 20-bit frame with command
   0x2A, which is not the test's pair. The random cases could draw them
   only by chance, which is fine.
7. Copying: none. The repository's test (test.py 8334-8380) is a 10 MHz
   transmitter, active-high, sending 0x15/0x01; this is a 1 MHz receiver,
   active-low, with the examiner's own payloads. P0 is the same pin, which
   is trivial.
8. Role and feasibility: 12, 15 and 20 bits mixed in every run; no check
   exists, so no damaged case. At 1 MHz the shortest piece is 440 cycles
   and one timed wait of about 900 separates a 0 from a 1 and a space from
   the frame's end. The work is assembling up to 20 bits and splitting
   bits 12 to 19 by a length known only at the end. Comfortable.

## wiegand: FIX (X1 only)

1. Sheet against judge. Pulse width 20 to 100 us, interval 200 us to 20 ms,
   gap 50 to 150 ms, first pulse 2 to 50 ms (TASK 53-57, 85-87, 163;
   accept 50-53); three words a frame, due from the first pulse to 40 ms
   after the last pulse begins (TASK 101-136; accept 54, 93-97, 157-158,
   301-318); thread 1's words ignored (TASK 102; accept 290-298); N is the
   last pulse + 60 ms; no `-tx` (TASK 176; accept 374-375); P0 and P1
   inputs. The examples check: 0x413039 gives parity bits 0 and 1,
   0x12345678 gives 1 and 1, N = 120000.
2. Payload only: the data cut at a fixed place, and a status word; parity
   bits, length and the frame's end are the firmware's (TASK 141-144).
3. **REVIEW NOTE (flags).** Tested: it accepts every listed option, alone
   and together (with `-mode 2=pp` too), and refuses `-tx`, `-tx1`,
   `-cycles`, `-inputs`, `-stimulus`, `-lines`, `-thread1 other.s`,
   `-mode 0=od` and `-mode 1=pp`. Not checking spare pins, thread 1's
   words or the configuration's values is what the sheet promises (TASK
   45, 102), not a gap. It also requires `notes.md` in the hand-in (accept
   395), which the sheet asks for. The one hole is X1. Minor, no change
   needed: `-thread1 ./wiegand_t1.s` is refused (exact match, accept 357),
   which the sheet's wording allows; the refusal message for `-tx` says
   "the test gives it", though this test gives no TX words.
4. **REVIEW NOTE (`bitwidth_ms=32`).** Fair, and the only setting that
   reads every case. The decoder offers 1, 2, 4, 8, 16 and 32 ms and ends
   a frame one bit width after the last pulse; intervals reach 20 ms, so
   1 to 16 would split frames, and gaps of at least 50 ms keep 32 from
   joining them. It is an option, not a change to the decoder; it only
   reads the judge's own stimulus, and tightens nothing for the chip. The
   judge requires the decoder's frames and bits to equal the case's
   (accept 268-285); the self-test shows that catching a moved pulse and
   frames 25 ms apart.
5. Role: 26 and 34 bits with both parities; left out with reasons that
   hold (TASK 146-156): other lengths, both lines low, noise. The gap and
   the 40 ms deadline are the sheet's own, stated, and needed by a
   scripted run.
6. Self-test, seeds 1 to 3: SELFTEST PASS (about 3.5 minutes). 4 correct
   results pass on every seed (12: ideal, earliest, at the deadline, rx1
   too); 13 broken ones fail on every seed (39), among them one bit
   inverted, a frame ended at 15 ms and pulses under 25 us missed. Output
   equals `selftest_output.txt`.
7. Copying: none. The test's facility 0x9C and card 0xB1E5, 0x2A5C3F19B,
   0x01/0x0203, and its 50 us/1 ms, 20 us/250 us, 100 us/500 us timings
   (test.py 3335-3362, 3845-3912) are not used.
8. Feasible. Pulses are at least 20 cycles at 1 MHz; the frame's end fits
   one timed wait. The work is bookkeeping: the 26/34 split is known only
   at the end, with two scratch registers, the ISR, the OSR and the CRC
   register as a parity. README 39-40 has `clkdiv`'s direction backwards
   (a divider slows a thread); harmless, nothing reaches a programmer.
9. **Fix:** X1, at accept 353 (`-mode 0x0=pp` and `+0=od` pass); rerun the
   self-test.

## rc6: FIX

1. Sheet against judge. Unit 440.0 to 448.9 cycles (TASK 50-53; accept
   54-55); mark ends -138 to +166 (TASK 98-101; accept 56-57); the table
   of stretch lengths (TASK 106-114; accept 275-276, checked on every
   case by `check_limits`, 279-298); first time zero 2000 to 20000, gaps
   of 20 units to 125 ms, N = end + 10000 (TASK 125-137, 203; accept 65,
   155, 296); two words a frame and their windows (TASK 141-158; accept
   128-143); no `rx1` (TASK 148; accept 344-347). The example (TASK
   174-196) was checked by hand: every mark, 0x2A5C, the stimulus lines and
   N = 38111.
2. Payload only: toggle, address, command. "Only `=in`" for `-mode` (TASK
   40-41, 220) is enforced (accept 377-382) and fair: PREREG3 says the
   chip drives a pin only where the protocol requires an answer.
3. Role: the whole of mode 0; RC-6 mode 0 has no check, as the sheet says
   (TASK 84-86).
4. Judge: packaged `ir_rc6`, SIGROKDECODE_DIR removed (accept 246),
   `polarity=active-low`, unchanged. It reads only the judge's stimulus.
5. Self-test, seeds 1 and 2: SELFTEST PASS. 2 good behaviours pass all 16
   cases of each seed; 12 broken ones fail on each seed, among them
   `late`, `early`, `bit` and `strict` (a tolerance broken). 6 hand-in
   folders accepted, 15 refused.
6. **REVIEW NOTE (duplicates and the 20-unit gap).** Both sound. The
   decoder calls `handle_bit` after every edge while 6 bits are held
   (pd.py 83-96), so it emits Synchronisation, Startbit, Field and Toggle
   again at identical samples. The judge drops only an exact repeat of a
   (start, end, text) triple (accept 260-264). Two frames never share
   sample positions, so a held key's repeated frame is never dropped and a
   missing frame still changes the sequence; and it touches only the check
   of the judge's own stimulus, never the chip's words. The decoder times
   out after six half-bits (pd.py 145), and README 77-86 measures frames 8
   to 15 units apart being lost; real repeats are 188 units apart, so 20
   widens the gap only for the decoder. The gap is in the sheet (TASK
   130-134) and README (77-86); the duplicate-dropping is in README
   110-114 and accept 260-263, not in the sheet, which is right since it
   concerns only the judge's stimulus check.
7. Copying: none. The repository's tests send address 0x04, command 0x0C,
   toggle 1 at 10 MHz with their own module model (test.py 3742-3790,
   10066-10105); the judge never uses that pair (accept 201-217).
8. Feasible, easily: the shortest stretch is 273 cycles and the 1, 2 and 3
   unit ranges are about 100 cycles apart.
9. **Fix: earliest push times stricter than needed, with no reason.** Word
   1 may not be pushed before the trailer bit's middle edge (unit 18), nor
   word 2 before the last command bit's middle edge (unit 51), each "where
   P0 shows it", which for a 1 is a mark's end up to 166 cycles late (TASK
   153-156; accept 131-132, `edge_at(18)` and `edge_at(51)`). A bit's value
   is known from its first half, which starts at unit 16 for the
   double-width trailer and unit 50 for the last bit. So a correct
   receiver that decides on the first half and pushes at once fails, and
   the sheet gives no reason. Change the earliest times to time zero +
   round(16 T) for word 1 and time zero + round(50 T) for word 2 in
   accept 131-132, TASK 153-156 (and the example's windows, 194-195) and
   README 40-43; rerun the self-test (its `early` fault, at unit 49, still
   fails). Or keep the bounds and give a reason the sheet can defend.

## spdif: FIX (X1 only)

1. Sheet against judge. 48 kHz, UI 8.138 cycles at 50 MHz (TASK 36-40;
   accept 53-55); 1000 ppm and edge jitter up to 1 cycle before rounding
   (TASK 75-86; accept 56-57, 157-175), from which the sheet's 6-11, 14-19
   and 22-27 cycle levels follow (checked); joining outside a B preamble,
   2 to 190 lead frames, the first B, the reported frames, one last edge,
   4000 quiet cycles (TASK 93-105; accept 126-190); the words (TASK
   119-136; accept 77-85), whose example 0x3456, 0x2212, 0xDCBA, 0x1DFE
   checks by hand; the window from the first edge to the end + 600 (TASK
   143-148; accept 339); thread 1 pushes nothing (accept 345-347).
2. Payload only: no TX words; the RX words carry the sample, V, U, C and
   the parity verdict; the parity bit itself is not passed on.
3. Copying: none possible (no README row, no test). Role: the receiver the
   line names; one rate (the fastest common one), Level II accuracy and a
   clean signal, stated with reasons (TASK 110-115).
4. Judge: packaged `spdif`, unchanged. Per reported subframe it compares
   the preamble letter, start cycle, 24-bit sample, V, U, C and P, and
   the count from the first B (accept 298-316); it checks directly what
   the decoder does not: the parity verdict, the subframe and block flags,
   the timing.
5. **REVIEW NOTE (the three changes).** None can pass a wrong stream. (a)
   Two samples a cycle (10 ns VCD steps): a time base only. (b) The capture
   starts one sample before the first edge, because the decoder measures
   its first width from sample 0: a constant shift on the decoder's copy,
   mapped back (accept 239-242, 283). (c) No jitter before cycle 1100
   (accept 58, 168): in the stimulus the chip sees as well, inside the
   sheet's "up to 1 cycle", and every reported subframe starts after cycle
   2083, so all of them carry jitter. Also, records before the first B
   are ignored; they carry nothing reported. The decoder reads only the
   judge's stimulus; the chip's words are compared with the test's own
   content.
6. **REVIEW NOTE (50 MHz, fair).** Within limits: 50 MHz is EXAMINER3's
   cap and the clock `isa.md` gives sampler figures for (244-246, 326).
   48 kHz alone is stated with its reason. Fair, and the hardest of the
   ten.
7. Feasible: not shown, not impossible, very tight. Through the
   synchroniser a 1 UI level lasts 6 to 11 cycles and a 2 UI one at least
   14, so a read 11 to 13 cycles after a bit's starting edge decides the
   bit, and the loop must re-arm by about cycle 15, leaving about three
   single-cycle instructions beside a wait and a read. The sampler in NRZ
   mode at one UI (about 16 samples) can hand a level every 8 cycles
   instead, with v2.4's `xor`. 192,000 words a second is about 260 cycles
   a word; the simulator takes them as they come. The examiner's "about 4
   cycles to spare" agrees. PREREG3 names it likely to fail.
8. Self-test, seed 1: SELFTEST PASS. 3 correct results pass, 17 broken ones
   fail (flipbit, late601, short10, long25 and others).
9. Smaller: TASK 31 "the chip drives no pin" is stricter than the judge,
   which looks only at P0's mode; harmless.
10. **Fix:** X1, at accept 369 (`-mode 0x0=pp` and `+0=od` pass, P0 then
    driven, while TASK 174 forbids it); rerun the self-test.

## tdm_audio: FIX (X1 only)

1. Sheet against judge. BCLK 512 kHz to 3.072 MHz, high 40 to 60%, changes
   0 to 2 cycles after BCLK falls (TASK 53-67; accept 48-50, 124-134); FS
   one bit ahead, high 1 to 16M - 1 bits (TASK 75-85; accept 103-118); the
   lead-in (TASK 96-102; accept 145-146, 228); tail and partial slots
   (TASK 105-113; accept 104-115); the window, rise to floor(16 T) after
   (TASK 139-143; accept 149, 317); N (TASK 213; accept 151). The
   example's lines, words and windows check, and the self-test checks them
   too.
2. Payload only: one TX word, N in bits 3..0, the host's choice of slot
   count that PREREG3's line names; the RX words are samples. Thread 1 gets
   the same word through `-tx1` (TASK 126-127).
3. Role: the receiver the line names, M from 1 to 8 not told to the chip;
   16-bit slots, one variant, the clock range, stated with reasons (TASK
   191-205).
4. Judge: packaged `tdm_audio`, unchanged; sample = cycle; `channels=M` is
   unused by this decoder version, as README 119-122 says. Every slot's
   text and end sample must equal the case's (accept 282-295); window,
   slot selection and lead-in are checked directly.
5. Self-test, seed 1: SELFTEST PASS. 3 correct results pass, 13 broken ones
   fail.
6. **REVIEW NOTE (the repository's values).** Confirmed: test_tdm_audio's
   samples (0x8001, 0x1234, 0xFFFF, 0x0000, 0xA5A5, 0x5A5A, 0x7FFE,
   0xC003; test.py 7624) appear nowhere in TASK, accept, ideal_rx or
   selftest as a sequence; 0xFFFF and 0x0000 are only in the all-ones and
   all-zeros extremes (accept 168, 212), the format's own. The example's
   0x3C69, 0xA501, 0x8000, 0x0FFF are the examiner's. The pins equal the
   test's (X3).
7. Feasible. At 3.072 MHz a bit is 16.3 cycles, each BCLK phase at least
   about 5, DATA stable 3 cycles before the rise: room for two waits and a
   few instructions. The crux is FS's rise (not its level) with M unknown,
   which needs FS's last level kept from bit to bit; the `fslevel` case
   enforces it.
8. **Fix:** X1, at accept 363 (`-mode 0x2=od` and `+1=pp` pass, though TASK
   48-49 says they are refused); rerun the self-test.

## ps2: FIX

1. Sheet against judge. Phases 30 to 50 us; DATA at least 5 us after the
   rise and 5 to 25 us before the fall; start setup 5 to 25 us; idle 50 us
   to 20 ms; first frame 100 us to 2 ms (TASK 65-91; accept 67-75); the
   word (TASK 114-119; accept 98-100); the window from the tenth fall to
   the eleventh fall + 1000 cycles, with its reason (TASK 125-130; accept
   191, 358); no `rx1` (TASK 130-131; accept 350); P0 and P1 inputs (TASK
   38-40; accept 403-407).
2. Payload only: byte and parity-error flag; no TX words.
3. Role: a listening host. Resend on a parity error and host inhibit are
   left out with reasons that hold (TASK 41-43, 103-107): both are host to
   device, and a scripted keyboard cannot react.
4. Judge: packaged `ps2`, SIGROKDECODE_DIR removed unless the override is
   set (accept 298-300), unchanged.
5. **REVIEW NOTE (the extra CLOCK pulse).** Given only to the decoder's
   copy: it is added in `write_vcd` (accept 270-292), while the chip's
   stimulus comes from `case.changes` (accept 193-194, 427), which has no
   pulse. The decoder (pd.py 85-115) closes a frame only on a twelfth fall
   and discards that bit; the pulse, at the last rise + 10 to 20 us, falls
   in the idle time (at least 50 us) with DATA high, so it is only ever
   that discarded bit. It cannot hide a wrong frame: the decoder reads
   only the judge's stimulus, the start bit is pinned to the frame's first
   fall (accept 323), and a frame short of a pulse would misalign the next
   one.
6. Self-test, seed 1: SELFTEST PASS. 4 good behaviours pass all 16 cases;
   12 broken ones fail, among them `late` (100.1 us), `early` (one
   cycle), `fixedrate` and `latesample`. Stimuli of seeds 1 to 20 keep the
   sheet's timing and decode as intended. 6 hand-in folders accepted, 15
   refused.
7. **REVIEW NOTE (0xF0).** 0xF0 is scan set 2's break prefix, sent on every
   key release: a protocol fact, acceptable. The repository's other bytes
   (0xFA, 0xAA, 0xAB, 0x83, 0x1C; test.py 2566, 2571) appear in no fixed
   case or scan sequence (accept 199-247); only random bytes can hit them.
8. Feasible, easily: phases are at least 300 cycles; the parity from the
   CRC register (poly 1) or `xor`.
9. **Fix: fixed case 0 has the repository keyboard's bit timing.** accept
   218-221, "a key pressed and released, steady 12.5 kHz clock, DATA
   mid-phase", is CLOCK low 40 us and high 40 us with DATA changing 15 us
   before each fall (`mid` of the 5 to 25 us window, accept 179) and a 15
   us start setup. The repository's keyboard model sends exactly that:
   DATA set, 15 us, CLOCK low 40 us, high 25 + 15 us (test.py 2493-2506),
   and its session ends with a key pressed and released (2566). Both are
   the specification's midpoints, but this is the test's timing schedule
   in the same shape of case, which EXAMINER3 rules out. Change case 0's
   numbers to the examiner's own (for example low 35 us, high 45 us,
   setup 10 us, DATA `late`), update README 133, rerun the self-test and
   save its output.
10. **Fix:** X1, at accept 404 (`-mode 0x0=pp` and `+0=od` pass); with the
    above.

## Smaller notes

- can (accept 415-417), spdif (accept 263) and tdm_audio (accept 263-264)
  pass the caller's environment to sigrok-cli without removing
  SIGROKDECODE_DIR, so a shell that has it set (as `test/sigrok.py`'s
  users might) would run the newer decoders instead of the packaged ones.
  Run them with it unset, or pop it as the other seven do.
- wiegand's card number 0x3039 (12345) also appears in round 2's Wiegand
  sheet; it is a common example number and not the repository test's.
- Every README's feasibility section says plainly that no firmware was
  written. Several tasks need an exclusive-or or a parity (can's stuffing
  and CRC, ps2's and spdif's parity, wiegand's two parities); v2.4's
  bitwise ops and the CRC register both serve, and a failure there is the
  instruction set being tested, not a sheet problem.
- PREREG3 predicted CAN, USB PD and S/PDIF as the likeliest failures, and
  all three were drawn. Of them only spdif's margin is thin; can has the
  sampler built for it, and usb_pd's bit is 151 cycles or more.
