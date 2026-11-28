# Review of round 2 Part B's task sheets and judges, part 2, before any attempt

Reviewer: read only (this file is the one thing written in C). Protocols:
arinc429, xy2_100, wiegand, ltc, caliper, sbus, i2c_target, sent, lfast,
dmx512. Paths are relative to C (`flexB/`) unless they name the
repository; `test.py` is `test/test.py` on origin/main, `README` the
repository's README on origin/main. Line numbers are those of the files as
they stand.

What was checked, for every protocol: REVIEWER.md's items 1 to 8 (TASK.md
against accept.py, every check and its numbers and every promise of the
sheet; host words against "payload only", the two sentences, every
narrowing and every limit stricter than the specification with its reason;
the opening, "Rules for this test" and hand-in section against round 1's
`flex/census/ook/TASK.md`; no decoder change; every declared judge
adjustment; the self-test, run here; kit integrity; feasibility on the
documented instruction set and one thread of the kit's simulator, with no
firmware written, not even a sketch); and the Part B checks: no copying
from the protocol's chip-level test, the role against PREREG2's line, the
judge against the README's last column and the test, comparability with
the repository's firmware for the length comparison, and stricter limits.
Repository files read: `flex/PREREG2.md`, `flex/PREREG.md`,
`flex/census2/REVIEW2.md`, `flex/census2/REVIEWER.md`,
`flex/census/ook/TASK.md`; README's protocol table rows for the ten
protocols, its paragraph on decoders (lines 276-292) and its test-clock
sentence (lines 407-409); in `test.py` the bodies of `test_arinc429`
(8950-9015), `test_xy2_100` (7782-7843), `test_wiegand` (3334-3362),
`test_wiegand_receive` (3844-3889), `test_ltc_timecode` (4963-5023),
`test_caliper` (7845-7880), `test_sbus` (7565-7612), the I2C target's
`test_thirdparty_i2c_controller` (904-967) with `marker` (815-824) and the
two-thread test lines 1150-1170, `test_sent_sensor` (8184-8251),
`test_lfast_sipi` (4732-4774), `test_dmx512` (3293-3331). Nothing under
`examples/`, `host/`, `bin/`, `hw/`, `src/`, `model/`, `fpga/`, and no `.s`
or `.hex` file of the repository was opened.

Also checked:

- Kits. Each of the ten kits holds exactly `TASK.md`, `isa.md`, `pe_sim`
  (no hidden files). Every `isa.md` has SHA-256 `97b80dc6...`, every
  `pe_sim` `82b00ea2...`. `pe_sim run -help` lists the `-config` keys
  `start out_base out_count set_base set_count in_base threshold
  timeout_vector timeout sideset_base sideset_count clkdiv out_msb_first
  in_msb_first autopull autopush crc_poly crc_init crc_invert crc_in`: no
  bit sampler and no SYNC_BYPASS (the organiser's CAN finding). None of my
  ten needs either.
- Opening and rules. Lines 1 to 24 of every sheet differ from ook's only in
  the title (line 1) and the "general knowledge of ..." clause (lines
  19-20; ltc's runs to line 21, so its blank line 24 moves down one). Every
  sheet has the two sentences on lines of their own (arinc429 168-169,
  xy2_100 160-161, wiegand 197-198, ltc 186-187, caliper 136-137, sbus
  141-142, i2c_target 260-261, sent 156-157, lfast 206-207, dmx512
  148-149). Every hand-in section matches ook's apart from the program's
  name, the flags the test gives (`-stimulus`, `-inputs` for wiegand and
  i2c_target), a required-modes clause (xy2_100, wiegand, ltc, sbus,
  lfast), and the closing sentence describing the receiver.
- Hints. A search of every sheet for side-set, autopull, autopush, the CRC
  register, `crc_`, clkdiv, divider, sampler, synchroniser, page, threshold,
  ISR, OSR, register and instruction names finds only "push-pull" and
  ordinary words, except i2c_target lines 172-173 (the synchroniser): FIX
  below.
- Decoders. `git -C decoders_extra status` is clean (one commit, 5b72d88,
  "as fetched by test/extra_decoders.sh at demo 21090fb") before and after
  every run here. No Part B decoder in my ten is changed or ported. The
  packaged ones (wiegand, i2c, dmx512) are run with no SIGROKDECODE_DIR.
- Self-tests, run here one or two at a time, seed 1 (wiegand's ideal also on
  seeds 7 and 11), each in a copy of its hidden folder in my own scratch
  space (the self-tests make temporary folders beside themselves; the
  copies kept `hidden/` untouched, and its SHA-256 list is the same after as
  before). Every one ends `SELFTEST PASS`, with no verdict against its
  expectation. Good waveforms passing / broken failing on seed 1: arinc429
  8/26, xy2_100 10/26, wiegand 10/28, ltc 3/15, caliper 8/28, sbus 8/27,
  i2c_target 6/25 (on 19 cases each), sent 7/27, lfast 7/27, dmx512 11/27.
  Each also runs the kit's real `pe_sim` with two programs that are not
  the protocol's firmware, and every case fails cleanly (i2c_target's idle
  program passes its case 1, a probe of another address, where doing
  nothing is right). lfast's `decoder_limits.py 1` was run too: "DECODER
  LIMITS AS accept.decodable SAYS".

## Summary

| Protocol | Verdict |
|---|---|
| arinc429 | OK |
| xy2_100 | OK |
| wiegand | OK |
| ltc | OK (one optional correction) |
| caliper | OK |
| sbus | OK (length comparison: tasks differ) |
| i2c_target | FIX (one sentence to delete; decoder departure to report) |
| sent | FIX (one clause, wording only) |
| lfast | OK |
| dmx512 | FIX (one clause, wording only) |

No BLOCK: nothing any sheet asks is beyond the documented chip on one
thread of the kit's simulator. The hardest, in my view, are xy2_100 (two
16-bit words and two parities out together, 25 cycles a bit), wiegand
(one program for both ends, the receiver's bookkeeping) and i2c_target
(telling a data bit from a STOP or repeated START inside a 10-cycle SCL
high); none is near impossible.

## Notes for the length comparison (all ten)

The clock: arinc429, wiegand, sbus, i2c_target and sent use 10 MHz (README
lines 407-409: "Most chip-level tests clock the chip at 10 MHz"); lfast
uses 50 MHz (its README row says so); ltc uses 1 MHz (README: "KNX and
SMPTE timecode below 10"). Three use 50 MHz where the repository's test
runs at 10 MHz: xy2_100 (test.py 7783-7785: 5 core clocks a bit at 10 MHz),
caliper (7846-7848: CLKDIV 16 at 10 MHz) and dmx512 (3307: 920 cycles for
92 us). For caliper and dmx512 the clock changes only delay constants. For
xy2_100 it matters: the blind program has 25 cycles a bit on one thread
for both axes, the repository's has 5 a bit on two threads ("17 + 20"). At
5 cycles a bit one thread could not carry both axes, so the choice is
needed, but RESULTS2 should state it beside the lengths. The differences in
scope are under each protocol (sbus, lfast, wiegand and i2c_target differ
most).

## arinc429: OK

1. Fairness. Every check of `hidden/arinc429/accept.py` is in the sheet
   with the same numbers: both pins low by cycle 100 and the capture's
   start there (accept 192-197, 281-283; sheet 112-116); one pulse per bit
   on the pin the bit names, with the odd parity of `word_bits` (accept
   78-90, 285-298; sheet 60-67, 76-80, 104-106); every rise +-2 of 100(k-1)
   from the word's first rise (accept 299-302; sheet 91-99); pulses 48 to
   52 (accept 303-306; sheet 100-103); never both high after the start, no
   pulse straight into another (accept 245-260; sheet 104-106); gaps 400 to
   2000 (accept 313-318; sheet 107-111); first word 500 to 5000 (accept
   307-311; sheet 115-116); nothing after, both low at the end (accept
   262-265; sheet 117-119); no RX word (accept 365-367; sheet 31-32); P0
   and P1 `pp`, P2 to P7 inputs (accept 153-169; sheet 44-50). The "run
   ended too soon" check (accept 320-322) cannot fire within the sheet's
   limits (N leaves at least 2000 cycles).
2. Payload only: label as its number, SDI, data split 6 + 13, SSM; the
   label's reversal on the line, the parity, pulses and gaps are the
   firmware's (sheet 171-174). The +-2 limit is stricter than the
   specification's 1 percent and says why (sheet 96-99, as round 1's ook).
3. Judge: the two decoders and options of `test_arinc429` (test.py
   8983-8992), `extra=True`, unchanged. Declared adjustments (README
   95-113). The capture starts at the first both-low cycle, as the
   repository's test does (test.py 8981, `start=`). **REVIEW NOTE (the
   probe pulse): it cannot hide a wrong first word.** FrancescoTalotta's
   decoder reads the raw capture, first word included, with its parity
   (accept 349-350); the pin check reads every bit of every word, the first
   included, and its parity (accept 290-298); Aleksandr-Kai's raw run must
   give exactly words 2 onwards, as the repository's test asks (test.py
   8999-9001), and its probed run must give exactly every word, so a probe
   that decoded as anything would fail. The probe sets only that decoder's
   half-bit estimate (50 cycles), and the pin check holds the chip's pulses
   to 48-52 whatever the probe says.
4. No copying: the test's four words, its exactly-400 gap and its host call
   `tx.send(label, data, sdi=, ssm=)` are not in the sheet or the judge;
   the cases (accept 408-425) are new. Pins come from the test's channel
   names `hi`, `lo`; 10 MHz is the README's default and the test's
   ("CLKDIV 5 at 10 MHz").
5. Role: sender, the whole line. Comparable: the repository's 38
   instructions do the same work (label reversal, parity, 4 bit times of
   NULL, per the test's docstring).
6. Feasible: 100 cycles a bit; the label reversal through the ISR in the
   NULL gap and the parity in the flow of control or the CRC register with
   polynomial 1 from 0 are both documented routes.

## xy2_100: OK

1. Fairness. CLK low by 100 and at least 10 cycles before the first rise,
   which is by 1000 (accept 245-259; sheet 111-115); rises +-1 on the
   25-cycle grid (accept 262-267; sheet 60-63); high and low 10 to 15
   (accept 268-277; sheet 64-65); 20 rises a pair plus the closing one,
   then no CLK edge (accept 278-284; sheet 116-126); SYNC, X, Y never
   within 5 cycles of a fall, at most once between falls, after the closing
   rise at most once and by 10 cycles (accept 287-309; sheet 54-59,
   122-125); every sampled level equal to the ideal frame (accept 310-320;
   sheet 73-89); decoder text per axis exact (accept 327-346). Modes in the
   hand-in (sheet 182-184; accept 121-152).
2. Payload only: one 16-bit position per axis; control bits, both
   parities, SYNC, CLK and the closing edge are the firmware's (sheet
   163-165).
3. **REVIEW NOTE (pins and narrowing).** The pins are the channel order of
   the test's trace (`pin_trace(dut, clk=0, sync=1, x=2, y=3)`, test.py
   7795), which the brief allows. The narrowing to the 16-bit position
   frame (sheet 130-132) holds: plain XY2-100 has only that frame (18-bit
   and command frames are the XY2-100-E extension), and a stronger reason
   exists in the decoder, which puts a "Careful: ..." warning annotation on
   every 18-bit position frame and every command frame
   (`decoders_extra/xy2-100/pd.py` lines 128 and 140), so a judge that
   allows no warning could not take them. It is not the test's scope
   copied: the test also sends only 16-bit frames, but its points, its
   two-thread split and its "one more point" ending (test.py 7790-7801) are
   not used; the sheet's closing rising edge (119-126) is the sheet's own.
   Optional: add the decoder's warning to README line 24-27 as the reason.
4. Stricter limits (the grid, 10 to 15, 5-cycle setup and hold) are stated
   with their reason (sheet 133-138: the standard gives no numbers).
5. Judge: `xy2-100:clk=clk:sync=sync:data=X` and `=Y` with the test's
   annotation classes (test.py 7822-7824), no adjustment.
6. Comparable: see the clock note above (50 MHz, 25 cycles a bit, one
   thread, against the repository's 5 a bit on two threads). Optional: say
   in README lines 31-35 why 50 MHz and not the README's default 10 MHz.
7. Feasible: about a dozen instructions a bit fit in 25 cycles. The
   README's parity route holds: with `crc_poly` 2 the register's step is
   r1' = b XOR r0, r0' = r1, so bits fed alternately build two separate
   parities (checked here on 2000 random sequences of 38 bits).

## wiegand: OK

1. Role: both parts of the line, on one thread, by turns. That holds: a
   Wiegand link carries frames one way only, so one device never sends and
   receives at once. Nothing is left out.
2. Fairness. Sending: every edge of P0 and P1 on the absolute schedule +-10,
   the right line, exactly the scheduled edges, high at 0 and at the end
   (accept 333-368; sheet 101-126). Receiving: three words a frame, values
   and window from the first fall to 10 ms after the last (accept 381-396;
   sheet 157-172). Modes (accept 217-245; sheet 51-59, 225-226). The
   stimulus is first decoded to the reader's frames and parsed to the
   expected words (accept 311-330), as the brief asks.
3. Payload only: command words name the format and carry facility code and
   card number; parity bits, bit order, lines and schedule are the
   firmware's; RX words are fields and a status of two parity verdicts.
4. Narrowings with reasons that hold: a fixed sending schedule (a scripted
   reader is placed after it, sheet 102-105); reader intervals to 3 ms (the
   decoder ends a frame after 4 ms, 143-146); clean, complete frames
   (150-153).
5. Judge: the packaged `wiegand` decoder, as `test_wiegand` (test.py 3354,
   no `extra=True`). The option `bitwidth_ms=4` (accept 82) is not the
   test's `bitwidth_ms=1`: the sheet's own 2 ms spacing (not the test's
   1 ms) needs it, and 4 is the decoder's default. An option, not a change.
   **REVIEW NOTE (downsample=50): it cannot let a mistimed pulse pass.**
   The decoder's coarser view (accept 292) only adds a check: every edge is
   held to +-10 cycles of its place at full resolution, with the exact
   count, by `check_waveform` (accept 333-368). Nor can it fail a correct
   run: the chip's pulses are 780 to 820 cycles (15 or more samples), the
   reader's at least 200 (4 samples), with at least 1000 cycles of mark
   between.
6. No copying: the test's 0x9C/0xB1E5, 50 us pulses 1 ms apart, the raw
   34-bit word 0x2A5C3F19B and the cut-short frame are not used.
7. Comparable: the repository runs two programs (17 + 16); its host tells
   the receiver how many bits to expect, gets raw bits back for a 34-bit
   frame and the receiver throws away a short frame (test.py 3858-3888).
   The blind program holds both ends, splits fields and checks both
   parities in firmware, and never sees a broken frame. The tasks differ
   both ways; RESULTS2 should say so.
8. Feasible, long (README 235-266 agrees): `mov` from `pins` and a compare
   watch both inputs; the OSR is free while receiving, and the CRC register
   with polynomial 1 gives each half's parity.

## ltc: OK (one optional correction)

1. **REVIEW NOTE (clock).** README row 271 gives no clock ("sender, 25
   frames a second | 78 | ..."); README lines 408-409 say only "KNX and
   SMPTE timecode below 10" MHz. 1 MHz is inside that, and is justified:
   2000 bit/s gives whole-cycle half bits (250), the same as round 1's ook
   at 1 MHz. The test's 400 kHz (test.py 4966-4968) is not in the table and
   was rightly not taken. For the comparison the clock changes only delay
   constants (the test's half bit is 100 clocks, here 250).
2. Fairness. At most one change by cycle 100, none until time zero, time
   zero 2000 to 20000 (accept 287-301; sheet 125-130); the exact list of
   transitions +-2 from time zero, none missing or extra, the closing one
   included (accept 304-330; sheet 103-124); frames start at one level
   (accept 331-335; sheet 81-83); modes (accept 177-205; sheet 206-207).
   The stricter +-2 has its reason (sheet 121-123), the closing transition
   too (110-115).
3. Judge: `ltc:data=data`, the test's (test.py 5009), decoders_extra.
   Declared adjustment (README 95-107): a synthetic sync word in front, so
   the first frame is read. Cannot pass a wrong waveform: the pin check's
   exact transition list fixes every bit of every frame, the first
   included, and run (b) decodes the capture as driven (accept 359-364).
4. Payload only: BCD digits and user groups; flags, polarity bit, sync
   word, field interleaving, bit order and biphase mark are the firmware's.
   BCD is the timecode's own notation, not a computed check.
5. No copying: the test's times from 23:59:59:22, its user bits 1 2 3 4 A
   B C D and its three-frame schedule are not used.
6. Optional correction, sheet lines 78-79: "(At 30 frames a second the
   polarity bit is bit 27 and BGF0 is bit 59; at 25 they swap, as above.)"
   is not right for 30 fps: there bit 27 is the polarity bit, bit 43 BGF0
   and bit 59 BGF2 (at 25 fps: 27 BGF0, 43 BGF2, 59 polarity, as the
   sheet's table has it). Nothing is judged by it (all flags are 0), but a
   programmer who knows LTC may doubt the sheet. Replace with "(At 30
   frames a second the polarity bit is bit 27 instead and the binary group
   flags move; this test runs at 25.)" or delete it.
7. Comparable: the repository's 78 instructions make the same code, sync
   and polarity bit; its host "sends each frame's time" (test.py 4980-4982)
   in a form not known here.
8. Feasible: 500 cycles a bit. The polarity bit needs group 8's ones
   before bit 59 is sent; word 4 is already in hand from bit 36, so this is
   bookkeeping, not a limit.

## caliper: OK

1. Fairness. CLK and DATA high at 0, CLK alternating, 24 pulses a reading,
   ending high (accept 199-218; sheet 102-106); every CLK edge +-2 of its
   place (accept 220-231; sheet 76-84); first packet by 1,000,000, packets
   990,000 to 1,010,000 apart (accept 232-240; sheet 96-104); DATA changes
   only in a low phase, 25 cycles after the fall to 100 before the rise,
   once at most, and never before the first packet (accept 216-217,
   243-262; sheet 85-91); DATA at every rise equal to the packet's bit,
   reserved bits included (accept 264-275; sheet 58-72); decoder text
   exact (accept 297-330). Modes required (accept 151-155; sheet 41-42).
2. Payload only: magnitude and two flags; bit order, the places of sign and
   unit, the zeros, the clock and the 20 ms are the firmware's. The DATA
   window, stricter than the decoder needs, has its reason (sheet 92-95).
3. Judge: `caliper` from decoders_extra, as the test (`extra=True`), no
   adjustment.
4. No copying: the test's 12.34 mm, -0.5 mm, 0.5005 in, its 128-cycle bits
   and 64 bit times of rest are not used.
5. Comparable: 50 MHz against the test's 10 MHz (constants only). The
   blind firmware also keeps the 20 ms period itself; the test asks only
   for 64 bit times of rest between packets (test.py 7871-7872). Repository:
   21 instructions.
6. Feasible, with room: `clkdiv` 25 puts every edge on a tick.

## sbus: OK (length comparison: tasks differ)

1. Fairness. P0 low by 100, first frame 5000 to 70000, every transition of
   a frame +-2 of its ideal place from the frame's first rise, the exact
   count, periods 70,000 to 140,000, low at the end (accept 252-304; sheet
   80-105); the decoders' SBUS fields and UART bytes exact, no warning,
   parity error or break (accept 223-249); modes (accept 139-165; sheet
   161-162). The stricter +-2 and back-to-back bytes have their reason
   (sheet 89-93).
2. Payload only: 16 channel values and the four flags. Packing into 22
   bytes, header, flags byte, footer, parity, stop bits, inversion and frame
   period are the firmware's (sheet 144-146). I checked the example: the
   25 bytes (sheet 113) and its 94 transitions are right.
3. Judge: `uart:...:invert_rx=yes,sbus_futaba`, the test's options
   (test.py 7598-7599), decoders_extra, no adjustment.
4. No copying: the test's channel list (992, 1500, 172, ...) is not used;
   172/992/1811 in the sheet's example are SBUS's own minimum, centre and
   maximum, public values.
5. **Comparable: the tasks differ.** The test's docstring says "The host
   hands over the message's 25 bytes; the firmware makes every character
   on the wire" (test.py 7569-7571). Here the firmware also packs sixteen
   11-bit channels into 22 bytes and adds header, flags byte, footer and the
   7 to 14 ms period. That follows the payload-only rule, but the
   repository's 22 instructions do less, and RESULTS2 must say so, as the
   organiser noted for usb_ls.
6. Feasible: 100 cycles a bit; the packing is a bit stream LSB first with
   the framing put in every 8 bits; each byte's parity from the CRC
   register with polynomial 1, restarted per byte.

## i2c_target: FIX

1. **Fix: the sheet hints at the chip.** TASK.md lines 172-173, "The chip
   sees the lines through its input synchroniser (`isa.md`), two cycles
   late.", points the programmer to a mechanism of the chip that bears on
   meeting the f + 3 to f + 9 window. REVIEW2's standard is that no sheet
   mentions the synchroniser (or any other part of the instruction set).
   Delete that sentence (line 172 then ends "low only to send a 0."). No
   judge change, no self-test change.
2. **REVIEW NOTE (the judge): a departure, to be reported.** README row 203
   says "I2C | target | 63 | cocotbext-i2c's controller, 400 kHz", and
   `test_thirdparty_i2c_controller` (test.py 904-967) is judged by
   cocotbext-i2c's `I2cMaster`, with no sigrok decoder. That model drives
   the bus and reacts to the chip inside a cocotb simulation of the RTL;
   it cannot judge `pe_sim`'s printed output under "standard library plus
   sigrok-cli". sigrok-cli 0.7.2's packaged `i2c` decoder, beside a scripted
   Fast-mode controller, is the nearest honest outside judge: it is the
   decoder the repository stacks its I2C device decoders on (README rows
   235-241), and its verdict depends on the chip's SDA (the bare stimulus
   decodes as NACKs and FF reads, self-test step 1). RESULTS2 must report
   it as a departure from PREREG2's "the decoder that judges the
   repository's own chip-level test".
3. Fairness. Every change of the chip's SDA in a window f + 3 to f + 9 of
   some SCL fall, the held level between windows, released at the end, SCL
   never pulled low if open-drain (accept 338-381; sheet 146-168); the
   wired-AND bus decoded exactly (accept 313-336, 432-442); rx words exact,
   in order (accept 444-454; sheet 244-258). The controller's schedule
   (sheet 111-144) lies inside UM10204 Fast-mode (tHD;STA 1.0, tLOW 1.5,
   tHIGH 1.0, setup 1.0, tSU;STO and tSU;STA 0.7, tBUF 3.0 us); the chip's
   window is the specification's 300 ns hold and 0.9 us tVD. Modes
   (accept 253-277; sheet 40-44). One unstated refusal: a pin given two
   `-mode` flags is a setup failure (accept 253-266); harmless, optional
   to add to the hand-in.
4. Narrowings with reasons that hold (sheet 97-109): no stretching (a
   scripted controller cannot wait), 7-bit addresses 0x08 to 0x77, no STOP
   inside a byte, the transfer ends after a NACK, 0 to 8 and 1 to 8 bytes.
5. No copying: the test's address 0x3C (pushed by the host), its marker
   words `(address << 1 | rw) << 8`, its bit-reversed replies and its
   payloads are not used; 0x53, the 0x0100/0x0101/0x0200 words and the
   cases are the examiner's.
6. Comparable: the repository's 63 instructions take the address from the
   host (test.py 925), stretch SCL while the RX FIFO is full (940-951),
   and are fed bit-reversed reply bytes (959, `rev8`); they push no STOP
   word. The blind program has a fixed address, never stretches, sends
   plain bytes most significant bit first and reports STOPs.
7. Hidden folder: `simcheck/` holds `pushloop.s` (four lines that push a
   constant; not I2C firmware, as README line 15 says), `empty.txt` and
   `st.txt`; the README's table names only the first. Optional: list all
   three.
8. Feasible: a `wait` on SCL then a pin write lands at f + 4. The tight
   spot is the first SCL high after an ACK (10 cycles, the STOP or repeated
   START 7 cycles after the rise); the fixed schedule makes it a timed
   second look at SDA or a timed `wait` on it.

## sent: FIX (wording only)

1. **Fix: the fixed low time has no reason.** TASK.md lines 52-53: "(SAE
   J2716 asks for a low time of at least 4 ticks and names 5 as the usual
   one; this sheet fixes 5.)" states a limit stricter than the
   specification without a reason, and the judge holds every rise to 150
   cycles +-2 (accept 263-266; README 74 lists it among the stricter limits
   without one either). Add the reason: after "this sheet fixes 5" insert
   ", so that every rising edge, like every falling one, has one place the
   test can check". No judge change.
2. The other stricter limits have reasons that hold: the tick at exactly 30
   cycles with +-2 edges (sheet 104-108); a pause of at least 110 ticks,
   always present (74-77: the decoder closes a frame only at a pulse over
   100 ticks, `decoders_extra/sae_j2716_sent/pd.py` 336-339); six data
   nibbles (166-167).
3. **REVIEW NOTE (the two adjustments from the repository's test).** Both
   are judge plumbing the repository's test also uses, for the reasons its
   docstring gives (test.py 8191-8201), and both are disclosed (README
   109-125). The 1 MHz view (accept 139-151) is needed because the
   decoder's threshold `1e6 x 100 x tick / samplerate` (pd.py 338-339) is
   100 ticks only at 1 MHz. The appended fall (accept 154-166) lies after
   the run's end, so it is never the chip's, and the decoder needs it to
   print the last frame. Neither can pass a wrong waveform: the pin check
   at 10 MHz holds every fall and rise to +-2 of its exact place, the
   5-tick lows, the pause range and nothing after the last pause pulse
   (accept 234-291). They are not stimulus, payload or schedule, so taking
   them is not copying; RESULTS2 should say they came from the repository's
   test.
4. Fairness otherwise: start high and unchanged until the first fall by
   20000 (accept 239-247; sheet 112-114); 10 pulses a frame (251-253);
   decoder exact with a measured tick within 0.05 of 3.0 (199-231). The
   last frame's pause length is unjudged, as README 129-131 says and the
   sheet implies (116-118).
5. Payload only: status and six data nibbles; calibration, offsets, CRC,
   pause are the firmware's. CRC check values verified here (0 gives 5;
   5, 3, 14, 5, 3, 14 gives 15; the example gives 8), and the example's
   falls (sheet 126-137) are right.
6. No copying: the test's frames and its 120-tick pause are not used; the
   5-tick low is the specification's nominal value, which the test also
   uses.
7. Comparable: the repository's 59 instructions on one thread compute the
   CRC on the chip too (test.py 8186-8187). Same scope.

## lfast: OK

1. Fairness. P0 low by 100, first frame 200 to 5000, each frame's first
   change a rise, first bit exactly 10, every change +-1 of its place,
   exact count, gaps 200 to 2000, no stray change, low at the end (accept
   294-351; sheet 112-134); both decoders' annotations exact (266-292).
   Modes (182-219; sheet 227-228). The stricter limits have reasons that
   hold: the first bit (the decoder times every bit by it, 117-121), +-1
   (the shared reference clock, 120-121), the gap bounds (122-127).
2. Payload only: command, tag, channel, address, data. The LFAST header
   (chosen from the command), the sync pattern, the channel's place, the
   CRC-16 and the sleep bit are the firmware's. Checked here: the sheet's
   CRCs 0x29B1, 0xDC7F, 0x18D8, and the 57 bits and 28 changes of its
   second frame.
3. **REVIEW NOTE (the excluded commands).** Measured: `decoder_limits.py`
   run here loses exactly Read byte and Read 2 bytes with tag 0, ideal and
   jittered, and no other command and tag; the reason (ten or more equal
   bits after the LFAST header's last 1) is in the sheet (149-153) and in
   README 109-123. It only removes two inputs, which the firmware need not
   treat differently, so it cannot pass a wrong waveform.
   **REVIEW NOTE (low before the first change).** `for_decoder` (accept
   221-229) replaces only the reset high, whose end is necessarily a fall,
   with low; the pin check reads the capture as printed (low by 100, low
   until the first rise, at least 200; the self-test's `neverlow` and
   `low101` fail). The repository's own trace shows the pin the same way
   (`uio_out & uio_oe`, test.py 4740-4741, low until driven).
4. No copying: the test's 0x40001000, 0xDEADBEEF, tags 1 to 3 and its
   three frames are not used.
5. Comparable: the repository's 33 instructions; its host builds each
   frame (`L.write_frame`, `L.read_frame`, `L.id_frame`, test.py 4744-4745)
   and its docstring credits the chip with only the sync pattern, the CRC
   and the sleep bit. The blind firmware also chooses the LFAST header from
   the command and places the channel in the SIPI header, so it does more.
6. Feasible: 10 cycles a bit; CRC-16/CCITT-FALSE is the CRC register's
   documented MSB-first case; the frame's head is the careful part.

## dmx512: FIX (wording only)

1. **Fix: "at least one data slot" has no reason.** TASK.md lines 109-111
   ("here a packet has at least one", also 43-44, 145-146, 155) narrow
   E1.11 without saying why, and README line 55 lists it among limits "each
   with its reason in the sheet". There is no decoder reason: run here, the
   generator's waveform for the packets (0x00) and (0x00, 0x05), the first
   a start code alone, passes both the decoder check and the waveform
   check of this judge. Either allow 0 data slots (sheet 43-44 "n from 0
   to 512", 109-111, 145-146 "at least one word", 155, `tx_words` and a
   case, then rerun the self-test), or, simpler and enough, give the
   reason in the sheet after "here a packet has at least one": ", because
   a packet with no data slot sets no level, so this test never sends one"
   and say the same in README line 55. The narrowing only removes inputs.
2. **REVIEW NOTE (per-packet splitting): it cannot pass a wrong waveform.**
   The waveform check (accept 269-346) walks P0's own edges over the whole
   run: BREAK 4600 to 50000, MAB 600 to 50000, every slot edge +-4 and the
   exact count, the next fall at least 2204 after a slot, MTBF at most
   5000, MBB at most 100000, BREAK to BREAK at least 60200, nothing after.
   The cut points (`decoder_breaks`, 208-216) are falls that begin a low
   run over 88 us; a data slot is low at most 1800 cycles, so no slot can
   make one, and their number must equal the packets sent (248-250). An
   80 us BREAK fails both checks (self-test). The repository's test shows
   the decoder each packet on its own the same way (test.py 3310-3314).
3. The other stricter limits have reasons that hold (sheet 95-108): +-4
   (exact clock), MTBF and MBB of at least 4 cycles (the decoder's
   2200-cycle sample, measured by the `mtbf0` fault), the upper bounds (run
   length).
4. Payload only: the bytes and the last-byte flag; BREAK, MAB, framing,
   marks and the 1204 us padding are the firmware's.
5. No copying: the test's packets (0x00 0xFF 0x55 0x81 0x7E, 0x10 0x20)
   are not used.
6. Comparable: 50 MHz against the test's 10 MHz (constants only); the
   repository's 26 instructions, host `dmx.send(slots)`, same scope.
7. Feasible, with room: 200 cycles a bit; a fixed long MBB pads every
   packet.

## Smaller notes

- No judge here lets a hand-in pass while doing less than its sheet asks:
  every judge checks every promised limit from the pins. Only i2c_target
  leaves the times of the rx words open (README 150-151), and its sheet
  promises none.
- As in round 2 Part A, parity and CRCs (arinc429, xy2_100, wiegand, ltc,
  sbus, sent, lfast) have no exclusive-or instruction to use: the CRC
  register, one polynomial per hand-in, or the flow of control. A failure
  there is the instruction set being tested, not a sheet problem.
- caliper and dmx512 state push-pull in their pin descriptions (caliper
  41-42, dmx512 29 and 160) and the judges require it, so the round-2 pxx1
  fault (modes never checked) does not recur in my ten.
