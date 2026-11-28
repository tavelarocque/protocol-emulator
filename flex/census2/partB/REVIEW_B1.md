# Review of round 2 Part B's task sheets and judges, part 1, before any attempt

Reviewer B1: read only (this file is the one thing written). Protocols:
jtag, dshot, usb_ls, spacewire, dht, can, i2c_ctrl, cec, pjon, tlc5620.
Paths are relative to the Part B folder (C in the brief) unless they name
the repository; `test.py` is `test/test.py` and `README` the repository's
README, both on origin/main. Line numbers are those of the files as they
stand.

What was checked, for every protocol: TASK.md against accept.py (every
check the judge makes and its numbers, every promise of the sheet against
the judge or README.md); host words against "payload only", with the two
required sentences, and every narrowing with its reason; the opening,
"Rules for this test" and the hand-in section against round 1's
`flex/census/ook/TASK.md`; hints about the instruction set; that the
decoders ran unchanged; every declared judge adjustment; the self-tests,
run here; kit integrity; feasibility on the documented instruction set
(no firmware written, not even a sketch); copying from the protocol's
chip-level test; the role against PREREG2's line and the kit; the judge
against the README's last column and the test; what the length comparison
must say; and limits stricter than the specification.

Also checked:

- Kits. Each of the ten kits holds exactly `TASK.md`, `isa.md`, `pe_sim`.
  Every `isa.md` has SHA-256 `97b80dc6...`, every `pe_sim` `82b00ea2...`.
  `pe_sim run -help` lists only thread configuration (`start` to
  `crc_in`), `-cycles`, `-inputs`, `-mode`, `-stimulus`, `-tx`: no bit
  sampler, no SYNC_BYPASS, no packet buffer.
- Opening and rules. Lines 1 to 24 of every sheet differ from ook's only
  in the title (line 1) and the "general knowledge of ..." clause (lines
  19-20), which names the protocol. The two sentences "The host sends only
  the words defined above." / "All line coding, framing and timing must be
  done by the firmware." stand on lines of their own: jtag 226-227, dshot
  131-132, usb_ls 218-219, spacewire 162-163, dht 172-173, can 311-312,
  i2c_ctrl 130-131, cec 221-222, pjon 198-199, tlc5620 126-127. Every
  hand-in section matches ook's apart from the program's name, the flags
  the test gives (`-stimulus`, and `-inputs` in dht and can), a
  required-modes clause, and the closing sentence about the receiver.
- No hints. No sheet mentions side-set, autopull, autopush, the CRC
  register, `clkdiv`, the sampler, the synchroniser, pages, timeouts of
  `wait` or any instruction. "A push-pull pin is high when the run begins"
  (dshot 108, pjon 95, spacewire 76, tlc5620 70) restates `isa.md` 73-78,
  as Part A's sheets did.
- Decoders. `git -C decoders_extra status` is clean (one commit, 5b72d88)
  before and after every run here. `dpkg -V libsigrokdecode4` reports no
  change to the packaged decoders (cec, i2c, jtag, am230x, can, tlc5620,
  usb_* are packaged). No judge of this part changes a decoder.
- Self-tests, run here (`python3 -B selftest.py`, default seeds, two at a
  time): every one ends `SELFTEST PASS`, exit 0. Good runs passing /
  broken ones failing: jtag 8/26 (seed 1), dshot 7/26 (seed 1, plus all
  4096 frames decoding as wanted), usb_ls 50/39 (seed 1), spacewire
  120/375, dht 18/36 (9 good and 18 faults on seeds 1 and 2), can 1/15
  (seed 1, 15 named faults), i2c_ctrl 11/30 (seed 1), cec 5/19 (seed 1),
  pjon 7/28 (seed 1), tlc5620 320 passing verdicts (4 good variants on
  every case of 5 seeds) / 28 faults failing on each of 5 seeds. Each
  also refuses the bad `run_args.txt` files and drives the real kit
  `pe_sim` with probe programs that fail cleanly. After all runs the
  SHA-256 of every file under the ten `kits/` and `hidden/` folders is
  unchanged and no temporary folder is left behind.
- `hidden/i2c_ctrl/` holds only README.md, accept.py, ideal_wave.py,
  selftest.py, selftest_output.txt; no copy of `test.py` and no file
  quoting it remains (searched for its helper names in every hidden folder
  and task sheet).

What I read in the repository: PREREG2.md and PREREG.md, census2's
REVIEWER.md and REVIEW2.md, round 1's ook TASK.md, the README's protocol
table rows for my ten and its paragraph on test clocks (README 408-410),
and in `test.py` the chip-level tests of my protocols. Reading by line
ranges, I also saw a few lines of neighbouring tests: the end of an x2444m
test (4560-4567), the end of a stepper test and the start of the Qi test's
docstring (7300-7307, 7418-7420), `test_thirdparty_uart` and
`test_separate_programs` (777-903, between the two I2C tests), CAN planted
bug helpers and a DALI helper (2869-2960), and the end of a planted-bug
harness (3000-3010). In the USB tests, `check_usb_image` (3089-3095) names
two facts of the repository's USB firmware image (the instruction at its
timeout vector and its first instruction). Nothing of that was used, and
none of it reaches a programmer. No firmware, host driver or `.s` file was
opened. A `find` for `*.s` showed `hidden/i2c_target/simcheck/pushloop.s`
(not my protocol, not opened); its reviewer should look at it.

## Summary

| Protocol | Verdict |
|---|---|
| jtag | OK |
| dshot | OK |
| usb_ls | FIX (schedule after a receive) |
| spacewire | FIX (wording only) |
| dht | OK |
| can | OK (role narrowed; report it) |
| i2c_ctrl | FIX (payloads from the repository's test) |
| cec | OK |
| pjon | OK |
| tlc5620 | FIX (a fixed case from the repository's test; wording) |

No BLOCK. One sheet, usb_ls, asks for something I cannot show possible:
an exact absolute schedule after receiving a packet whose start and length
the chip does not know, with no timer in the kit. The fix is small and is
below; I would not hand that sheet out unchanged.

## Cross-cutting

**X1. Judges that are not the README's last column.** The README names
cocotb models for JTAG ("cocotbext-jtag and an IEEE 1149.1 device", README
204) and the I2C controller ("cocotbext-i2c's EEPROM", README 202). For
both, the same firmware is also judged in the repository by sigrok-cli's
packaged decoder: `jtag` in `test_jtag_stm32` and `test_jtag_ejtag`
(`JTAG_BUS`, test.py 1347, 1414, 1527), and `i2c` in `test_eeprom_24xx`
(test.py 5071-5103, `trace.decode("i2c")` on `firmware("i2c")`, the
firmware of `test_thirdparty_i2c_eeprom`). So each judge is the nearest
honest outside judge and is in fact the repository's own sigrok judge for
that firmware. RESULTS2.md should still report both as departures from the
README's column, with that sentence.

**X2. Clocks that are not the repository test's.** README 408-410: most
chip-level tests run at 10 MHz, USB at 12. dshot (48 MHz), jtag (50 MHz),
dht (1 MHz) and spacewire (50 MHz) differ. Each is defensible (below), and
what matters for program length is cycles per bit, not the clock, but
RESULTS2.md should list each with its reason.

**X3. The length comparison.** What the blind task does beside the
repository's (README row's count; host as the test shows it):

| Protocol | README | Blind task, compared |
|---|---|---|
| jtag | 11, one thread | The repository's host calls `reset`, `shift_ir`, `shift_dr` (test.py 1213-1220); 11 instructions cannot walk four TMS paths, so its host likely supplies the TMS and TDI bits. The blind firmware makes every TMS path, packs TDO bits into words, keeps the slot grid: much more. |
| dshot | 19 | Same tick structure (8 ticks a bit, high 3 or 6) at 48 MHz with a divider of 10 as the repository's at 10 MHz with 2 (test.py 7720-7728). The repository's host sends 12 bits a frame; the blind word has the telemetry bit at bit 15, a little more work. |
| usb_ls | 49 | The repository's host builds tokens and data packets and their CRCs (`pe.usb_token`, `pe.usb_data`, the planted bug "CRC16 sent uninverted" in the driver's `usb_crc16`) and decodes the received levels (planted bug "received levels read inverted" in its `usb_decode`), test.py 3131-3133, 3209-3214. The blind firmware does CRC5, CRC16, stuffing, NRZI, decoding, unstuffing and CRC stripping: not the same task. |
| spacewire | 45 + 13, two threads | One thread here, at 10 Mbit/s, 5 cycles a bit (the README's "10 at 50 MHz"). |
| dht | 27 | Same job; the blind sheet adds the 2.01 s schedule and the 18 to 20 ms start for DHT11 (the repository's start is 1.25 to 1.35 ms, test.py 7396); the host converts values in both. |
| can | 59 + 89 | Compare with the transmitter alone (presumably the 59). The repository's host appears to send the frame's bits packed (bit count, then 15 bits a word: the planted-bug helper `_can_words_sixteen_bits`, test.py 2869-2875); the blind firmware also builds SOF, RTR, SRR, IDE, r1, r0 and DLC from payload fields. Receiver left out. |
| i2c_ctrl | 30 | The repository's host sends a word per byte with stop and restart flags, takes a report per word and bit-reverses read bytes (`rev8`, test.py 747-775); the blind firmware takes whole transactions, adds status words and the 25 to 35 ms timeout. |
| cec | 38 | The repository's host gives destination and payload with the initiator address configured (test.py 4657-4658); the blind host gives the header block. Comparable. |
| pjon | 56, "any of PJDL's modes" | Mode 4 only here; the repository's host sends receiver ID, header byte, length, sender ID and payload (test.py 4695-4700); the blind firmware also makes the header (fixed 0x02) and length bytes. |
| tlc5620 | 12 | The repository's host call takes the same fields (`write(d, value, double, update)`, test.py 7667-7669). Comparable. |

## jtag: OK

1. Fairness. Every check in hidden/jtag/accept.py is in the sheet with the
   same numbers: TCK low by 100 (accept 311-316; sheet 126-128); every
   rise and fall +-2 of 2000 + 50s and 2025 + 50s (accept 330-336; sheet
   117-134); exactly one pulse per command slot, none in idle slots or
   after (accept 320-327; sheet 135-137); TMS, and TDI on shift pulses,
   unchanged from E - 1 to F - 1 and at their level in cycle E (accept
   337-350, `range(e - 1, f)`; sheet 138-143); the decoder's states, bits
   and bit strings (`want_annotations`, accept 404); rx words exact
   (accept 471; sheet 215-219, any time, in order). The TAP's TDO timing
   (accept 199-224) is the sheet's (147-155), and every IR capture in the
   fixed cases starts 1, 0 as the sheet promises (157-159).
2. Payload only. The words name a TAP operation and its data (reset, IR
   scan of n bits, DR scan of n bits, idle of m clocks), as SVF's STATE,
   SIR, SDR and RUNTEST do; no TMS bit, no level and no timing is in a
   word, and the firmware makes every TMS path (sheet 229-232). REVIEW
   NOTE answered: this is payload.
3. Narrowings with reasons that hold: no Pause states (the packaged
   decoder counts one bit too many through them, sheet 102-105); every
   command through Run-Test/Idle (105-107); scans to 32 bits; a fixed slot
   grid because the TAP is scripted (112-116).
4. Copying: none. The test's IDCODEs, USER values (0xCAFEF00D,
   0x12345678), 4-bit IR codes and BYPASS pattern (test.py 1213-1235) are
   not in the sheet or the judge (accept 542-570). Pins from
   `jtag_session`'s channel map, as allowed.
5. Judge: X1. Clock: 50 MHz with a 1 MHz TCK is the examiner's choice
   (README.md 56-60 gives "the brief's limit" as its reason, which is not
   one); the slot is 50 cycles, which at the repository's 10 MHz would be
   a 200 kHz TCK, a legal JTAG rate. Report under X2; no change needed.
6. Feasible, comfortably: 50 cycles a slot, side-set for TCK, `out pins`
   and `in pins` for TDI and TDO; the work is keeping the paths equal
   (README.md 249-275 agrees).

## dshot: OK

1. Fairness. P0 low by 100, frames as bursts split by 160 quiet cycles
   (the longest quiet inside a frame is 50), every rise and fall +-2 of 80k
   and 80k + 30 or + 60 from the frame's first rise, exactly 32 edges, the
   pause 240 to 4800 after the 1280-cycle frame, the first frame 480 to
   4800, high at the end (accept 218-272; sheet 69-114). The decoder's
   bits, value and checksum texts (accept 98-105, 195-215). `-mode 0=pp`
   required (accept 117-137; sheet 152-153).
2. Payload only: the 11-bit value and the telemetry bit; the checksum is
   the firmware's (sheet 134-136).
3. Copying: none. The test's frames (1046, 13 with telemetry, 2047, 0;
   test.py 7738) are not used; the judge's 0 and 2047 (accept 315-316) are
   DShot's disarm and full throttle, the protocol's own extremes. The
   duty ratios 37.5% and 75% are DShot's.
4. REVIEW NOTE (clock): the repository's test runs at 10 MHz, a bit of 8
   ticks of 2 cycles, 625 kbit/s, 4% fast of DShot600 (test.py 7720-7728).
   At 10 MHz a DShot600 bit is 16.67 cycles, so 48 MHz (80 cycles, every
   time whole) is a fair choice within the 50 MHz limit, stated in the
   sheet (34-36). Lengths compare well (X3).
5. The srzip capture is a format, not an adjustment: the decoder reads the
   sample rate only from a session file (as the repository's test does).
6. Optional wording: the first frame's earliest rise, cycle 480 (sheet
   111-112), has no stated reason; "(six bit periods of quiet line, so the
   receiver sees the frame start)" or similar would do.
7. Feasible, easily.

## usb_ls: FIX

1. Fairness. Every check of hidden/usb_ls/accept.py is in the sheet: one
   OE# window per chip packet, falling 1 to 16 before the first transition
   with J driven and rising 8 to 12 after the SE0 (accept 65-67, 377-446;
   sheet 131-140); first transition at its place +-2, or the ACK 16 to 52
   after the device's SE0 ends with OE# not before 9 (accept 63-71,
   395-406; sheet 120-125, 141-146); every transition exactly on the
   8-cycle grid and the SE0 15 to 18 (sheet 126-130, 105-107); the three
   decoders' packets and requests with no error (accept 504-650); rx words
   in order (sheet 201-208). README.md 186-199 lists what is not checked
   (the chip's CRC checking, push times).
2. Declared adjustment (README.md 166-184; accept 591-625): in the
   decoders' copy only, each device packet is redrawn at exactly 8 cycles
   a bit from its own first transition, later events shifted by the
   difference. Necessary (0.7.2's `usb_signalling` loses a device slow by
   0.8% or more), and it cannot pass a wrong waveform: the device packets
   are the judge's own stimulus, first checked to decode (accept 696-702),
   and the chip's packets are passed unchanged and timed on the real bus.
3. Payload only: PID kind, ADDR, ENDP, the data toggle and bytes. REVIEW
   NOTE: T in OUT is the host's choice of DATA0 or DATA1 (data toggle
   synchronisation is the host's business in USB), not a line level or a
   computed field; acceptable. The CRCs are the firmware's, which the
   repository's are not (X3): the length comparison must say the tasks
   differ.
4. Narrowings with reasons that hold: no SOF, keep-alive, reset or hub;
   SETUP to endpoint 0; no time-outs or retries; the reply delay 20 to 50
   (sheet 172-181).
5. Copying: the GET_DESCRIPTOR request bytes (accept 834) equal the test's
   (test.py 3118), and the judge's descriptor shares its first 8 bytes
   with the test's (accept 825-826, test.py 3115-3117); all of those are
   fixed by the USB specification for a low-speed 1.1 device (request,
   bLength, type, bcdUSB 1.10, class 0, bMaxPacketSize0 8). Fine.
6. **Fix: the absolute schedule after a receive.** The sheet places every
   token at cycle 3000 (k + 1), +-2 (lines 120-125; accept 169, 203-204).
   After a transaction in which the device answered, the chip can only
   meet that if it knows, to +-2 cycles, how long the device's packet and
   the gap before it lasted: the device starts 20 to 50 cycles after the
   chip's packet, at random each time (sheet 158-162), and its bit time is
   7.88 to 8.12 cycles, up to about 14 cycles of drift over a long packet
   (sheet 164-170). The kit has no timer, so the firmware would have to
   count cycles through a receive loop that follows the device's edges,
   with X, Y, the ISR and the OSR already needed for unstuffing, the bits,
   and holding back the last two bytes (the CRC). USB does not ask for an
   absolute grid (a host sends the next token when it likes, after the
   inter-packet gap), and the scripted device does not need one: its
   replies are placed from the chip's ideal places, which the judge can
   compute just as well from a chained schedule. README.md 250-280 does
   not mention this. I cannot show it impossible without designing
   firmware, which I may not do; I cannot show it possible either. Change:
   anchor every token after the first to the bus, as i2c_ctrl re-anchors
   at a stretch. For example, in TASK.md 120-125: "Transaction 0's token
   has its first transition at cycle 3000. Transaction k + 1's token has
   its first transition exactly G cycles after the cycle in which the
   device's last SE0 of transaction k ends on the bus, within +-2 cycles"
   (G of the examiner's choosing, say 1500, which keeps the README's idle
   time for a software CRC5); update the example (233-250), N (260-261),
   accept.py `schedule` (169) and `run_cycles` (203-204), `ideal_outputs`,
   the self-test's example and N checks, and README.md 82-107 and 250-280;
   rerun the self-test. The chip sees that SE0 end on VM's rise with a
   fixed latency, so it can count from there exactly.
7. Feasible after the fix, and still the hardest of my ten (README.md
   250-280 is right about CRC5 in software and receiving at 8 cycles a
   bit). One more point for the examiner to weigh: stripping the CRC
   (sheet 205-206) forces a 16-bit hold-back, because the end of the data
   is known only at the EOP. If the organiser wants this task nearer the
   repository's, letting the firmware push the two CRC bytes as it
   received them (as dht passes its checksum through) would remove that,
   with accept.py `rx_words` (221-232) to match. Not required.

## spacewire: FIX (wording only)

1. Fairness. Both lines low by 100 and never rising before (accept
   235-254; sheet 76-78); first bit 1100 to 3000 (accept 256-260); exactly
   one line changing per bit, each change +-1 of t0 + 5k, at least 4
   cycles apart (accept 261-275; sheet 110-114); the bit stream NULLs, the
   packets back to back, NULLs to the end, the last change within 10
   cycles of the run's end (accept 276-319; sheet 82-97); the decoder's
   characters with no parity error (accept 325-358). All stated; the
   example (sheet 128-141) is checked by the self-test.
2. Payload only: the byte and the end-marker choice (EOP or EEP), which is
   content; parity, flags, NULLs and coding are the firmware's (sheet
   165-167).
3. Narrowings with reasons that hold: no link handshake, no own FCTs, no
   time-codes (no receiving half; sheet 101-105); fixed rate.
4. Copying: none (the test's packet 00 5B FF 80 42 with 3 and 2 NULLs,
   test.py 9078-9083, is not used).
5. REVIEW NOTE: "45 + 13" is README 266, as the organiser found. The repo
   runs two threads at 2 Mbit/s (10 at 50 MHz); the blind task is one
   thread at 10 Mbit/s; report the comparison as such (X3).
6. **Fix (wording): the earliest first bit.** Sheet 79-81 gives the
   standard's 19.2 us (960 cycles) and then asks for cycle 1100 at the
   earliest, with no reason. Add the reason after "cycle 1100" (for
   example "that is, the standard's 19.2 us counted from cycle 100, the
   latest the lines may go low, rounded up"), or lower `START_MIN` (accept
   58) and the sheet to 960 and rerun the self-test.
7. Feasible, tight: 5 cycles a bit on one thread. Every character has an
   even number of bits, so the data-strobe phase is the same at each
   character start and a bit costs an `out`, a branch and a `set`; parity
   in the flow of control or the CRC register (README.md 185-205 agrees).

## dht: OK

1. Fairness. One low pulse per reading, 18000 to 20000 long, released
   within +-10 of R(k), released everywhere else (accept 426-450; sheet
   108-121); the decoder's start, response, bits, bytes, values, checksum
   verdict and end per reading (accept 196-245, 333-350); rx words and
   their windows (accept 453-513; sheet 151-170). README.md 155-175 lists
   what is not checked (bytes before a flag, as the sheet says).
2. REVIEW NOTE (the +-10 windows): stricter than any reader needs, and the
   sheet says why (93-95, 108-115): the sensor is scripted and answers 30
   cycles after the ideal release, so a release within +-10 gives the
   DHT11's 20 to 40 us and stays inside the AM2302's 10 to 200 us. Holds.
   The 2.01 s and the 18 to 20 ms start have their reasons too (78-85,
   112-115).
3. REVIEW NOTE (checksum passed through): stated plainly (71-76) and the
   judge requires the byte as sent, right or wrong (fault `fixcheck`
   fails). Acceptable for a reader.
4. Declared adjustment (README.md 108-122; accept 314-321): each reading is
   decoded in its own window, because am230x misses the reading after a
   failed one. Necessary, and safe: the windows cover the whole run from
   9000 on, and the pin check counts every pulse of the chip's output, so
   nothing outside a window can hide.
5. Copying: none (the test's 65.2 % and -10.1 degrees and its 1.25 to 1.35
   ms start, test.py 7370, 7396, are not used).
6. Clock: 1 MHz where the repository's test runs at 10 MHz (X2); the
   reason (README.md 43-48: a five-reading run of 12 million cycles) holds.
7. Feasible: tens of cycles a phase, timed waits for the stop, nested
   loops for 2 s.

## can: OK (role narrowed; report it)

1. Fairness. The chip's P0 output edge by edge against the ideal node,
   +-2 from cycle 0, nothing else (accept 381-450; sheet 183-193); the
   decoder's fields and no warning, the CRC recomputed (accept 452-497;
   sheet 105-114); rx words and windows (accept 498-510; sheet 297-303).
   The stimulus is first decoded (accept 512-519). The frame, stuffing,
   arbitration and free-point rules (sheet 70-181) are the judge's
   `raw_bits`, `stuff`, `contest`, `schedule` (accept 98-230).
2. Payload only: DLC, format, identifier, data. Every fixed bit, stuff
   bit, the CRC and the ACK field are the firmware's (sheet 314-317).
3. Narrowings with reasons that hold (sheet 319-333): no remote frames
   (the packaged decoder reads a data field after the DLC whatever RTR
   says, `can/pd.py` 270-293); DLC 0 to 8; no identifier with its first 7
   bits recessive (the decoder warns, now stated); no errors or
   resynchronisation (scripted nodes, one grid); single shot (lines
   161-168).
4. REVIEW NOTE (the receiver left out). Checked against the kit: `pe_sim
   run -help` has no sampler keys, and `isa.md` 684-690 says that
   following stuff bits in firmware "takes a run counter, a field counter,
   the last level and a scratch register at once, which is two more than
   a thread has". That count is of registers; the run state could live in
   the program counter, as REVIEW2 argued for can_fd, and on this sheet's
   single grid no clock recovery is needed. So a receiver on one thread is
   not shown impossible. But the line names a node that both transmits and
   receives; one thread doing both would also need a second CRC mode
   (`crc_in` is one setting per hand-in) and the other node's frame decoded
   while it transmits, which is more than the repository asks of either of
   its threads. The brief's rule (the part named first when one thread
   cannot honestly do both) applies, and the reason in README.md 51-69
   holds. RESULTS2.md should report the narrowed role, the kit limit the
   organiser confirmed, and compare the length with the transmitter
   program only (X3). Honest so stated.
5. Copying: none (test.py 2812-2860's frames 0x123, 0x321, 0x0F1, 0x7FF,
   0x100, 0x2C3 are not used; accept 628-659). 62.5 kbit/s comes from the
   test's decoder option, which the examiner brief allows.
6. Feasible: 160 cycles a bit, stuffing state in the flow of control, the
   CRC through the CRC register (`isa.md` 149-152 names CAN), the line read
   at the sample point.

## i2c_ctrl: FIX

1. Fairness. Every limit of the sheet (lines 189-221, 238-258) is in
   hidden/i2c_ctrl/accept.py as README.md 100-148 lists it, and the
   self-test meets each edge of it (dat3, dat34, to_min, to_max, lat8,
   latm8 pass; their neighbours fail). README.md 150-163 lists what is not
   checked (waits where nobody stretches, fSCL after a stretch, push times
   but the timeout's).
2. Payload only: address, direction, count, repeated-START request, bytes;
   the address byte, acknowledges, conditions, timeout and status are the
   firmware's (sheet 133-138). The repeated-START flag is the host's
   choice of transaction joining, not a line level.
3. Narrowings with reasons that hold (sheet 140-156): a fixed grid
   (scripted target), stretches only between bytes after an ACK, 7-bit
   addresses 0x08 to 0x77, 1 to 15 bytes, STOP after a NACK, SMBus's
   timeout.
4. **Fix: payloads from the repository's test.** The judge's case "a
   timeout in a read" reads the bytes 0xDE, 0xAD, 0xBE (accept 751), the
   data of `test_thirdparty_i2c_eeprom` (test.py 747) and of
   `test_eeprom_24xx`'s page write (5081). The sheet's example (lines 66,
   124-128, 262-295), also the judge's first case (accept 734) and the
   self-test's EXAMPLE (selftest 46), is a pointer write to 0x50, a
   repeated START and a two-byte read from 0x50: the repository's third
   session against its EEPROM at 0x50 (test.py 765-775). 0x50 is the usual
   24Cxx address, but the brief rules out the same addresses and payloads.
   Change the three read bytes in accept 751 to others, and the example's
   target address (sheet 66, 124-128, 262-277, the table's address bits in
   rows 271 and 277, the words 0x1150 and 0x02D0; accept 734 and 742-743;
   selftest 46 and its interface checks) to an address the repository's
   I2C tests do not use, keeping the target's bytes and stretch; rerun the
   self-test. The stimulus does not change (it carries only the target's
   bits), but the self-test checks it, so rerun.
5. REVIEW NOTEs: the length comparison must say the repository's host
   works per byte and bit-reverses read bytes (X3); no copy of `test.py`
   remains (above). Judge: X1.
6. Feasible: 104 cycles a clock; the 25 ms timeout needs a loop of timed
   waits (a `timeout` is at most 65535 cycles); room to spare.

## cec: OK

1. Fairness. Every chip edge +-200 of its place from cycle 0, nothing
   else, P0 released elsewhere (accept 273-330; sheet 121-158); the
   decoder's sequence with no warning (accept 336-385); rx words (accept
   395; sheet 204-211). The stimulus is decoded first (accept 386-393).
   README.md 165-180 lists the unchecked ACK sampling time and push time.
2. Payload only: block count and block bytes (the header byte is the
   host's, as the addresses are content); EOM, ACK sending and reading,
   the broadcast inversion, stopping and dropping are the firmware's
   (sheet 224-227).
3. Narrowings with reasons that hold: no line-free check, arbitration,
   error signal or retries (one initiator, scripted follower; sheet
   112-119); +-200 cycles with its reason (151-155).
4. REVIEW NOTE ("OPC: Invalid"): the packaged decoder's summary text looks
   each opcode up in its table and prints "Invalid" for one it lacks
   (`cec/pd.py` 137); the test sends any bytes, so a valid-by-the-sheet
   opcode often reads "Invalid". The judge skips only the `HDR: ` summary
   text in its warning check and compares that text only for its start and
   its `| R: ACK/NACK` end (accept 331-374), while every byte is compared
   exactly through the decoder's per-block byte annotations and the
   frame's byte string (accept 343-353). A wrong opcode fails there. Sound.
5. Copying: none (test.py 4657-4662's 0x14 0x04, 0x15 0x8F, 0x1F 82 10 00
   are not used; accept 451-471).
6. Feasible, easily: milliseconds a bit at 10 MHz.

## pjon: OK

1. Fairness. P0 low by 100, frames split by 4000 quiet cycles (inside a
   frame at most 2680), each transition +-2 of its place from the frame's
   first rise, the right count, first frame 10000 to 50000, gaps 10000 to
   50000, low at the end (accept 270-318; sheet 67-101); PJDL's frame bytes
   and PJON's fields with no warning (accept 241-267); `-mode 0=pp`
   (accept 168-190). The example's bytes and CRCs are right (checked here:
   CRC8 of `123456789` 0xC2, meta 0xD6, end 0x57).
2. Payload only: receiver ID, count, sender ID, payload; header, length,
   both CRCs, pads and timing are the firmware's (sheet 201-204).
3. Narrowings with reasons that hold: mode 4 only (a bus has one mode, so
   a mode-4 sender is a complete sender; PREREG2's line says "sender", the
   README row's "any of PJDL's modes" is the repository's scope, X3);
   header 0x02 and 1 to 9 bytes (CRC8 up to 15 bytes; sheet 143-151).
4. REVIEW NOTE (CRC hint): the sheet defines PJON's CRC8 by its reference
   code (131-141), which is the protocol's own definition and needed; it
   says nothing of the CRC register, `crc_poly` or restarting it. "In its
   reflected form" (131) also happens to match `crc_poly`'s form, as
   REVIEW2 noted of mipi_dsi; optional to drop, since the code defines it.
5. Copying: none in payloads (test.py 4695-4700's receiver 42, sender 1,
   payload 0x68 are not used). The header 0x02 is the repository test's
   too, but it is the minimal header with a sender ID and the sheet gives
   its reason. The judge's `crc8` docstring (accept 80-82) is worded almost
   as the test's `pjon_crc8` (test.py 4682-4684); it describes the same
   public function and reaches no programmer. Fine.
6. Feasible: 260 cycles a bit; the CRC register with PJON's polynomial
   gives the CRC8, and restarting it after the meta CRC gives the end CRC.

## tlc5620: FIX

1. Fairness. CLK low by 100, phases of 5, exactly 11 falls a write, DATA
   at its level in cycles f - 1 and f, LOAD at least 1 after the 11th fall
   with CLK low through it, LOAD and LDAC pulses of 3 and never together,
   one LDAC pulse per update request and none else, the time limits,
   nothing after the last write (accept 296-414; sheet 70-106); the
   decoder's annotations exactly (accept 243-278). All stated.
2. REVIEW NOTE (the update bit): bit 11 says whether the outputs change
   after this write, which is the host's choice of when to update, as the
   repository's own host call has it (`update=`, test.py 7669). Where and
   how long LDAC pulses, and its order against LOAD and CLK, are the
   firmware's (sheet 129-130). Payload, like st7789's bit 9 in Part A.
3. Narrowing with its reason: the 11-bit format with LDAC-controlled
   updates only (sheet 108-112); holds.
4. **Fix: a fixed case from the repository's test.** accept.py 473-474,
   "all four, then one update", writes DAC A 0x40 x1, B 0x80 x2, C 0xC0
   x1, D 0x01 x2 with an update. The repository's test writes A 64 x1, B
   128 x2, C 255 x1, D 1 x2 with an update (test.py 7662-7663): three of
   four writes are the same DAC, code, range and update. Change the codes
   and ranges of that case to values of the examiner's own, and rerun the
   self-test.
5. **Fix (wording): the CLK phase limit.** Sheet 75-77 reads the
   datasheet's 1 MHz as each phase at least 500 ns; the datasheet's own
   pulse-width minimums are far shorter, so an uneven clock of 1 MHz the
   part accepts fails here, and the sheet gives no reason. Add one ("each
   phase on its own, so that every edge is checked by itself"), or check
   each period (rise to rise and fall to fall) at 10 cycles and each phase
   at 1 (accept 64, 321-330) and rerun the self-test. Lines 88-89 ("CLK
   stays low while LOAD is low") are presented as the datasheet's; if the
   datasheet's figure is the source, say so, otherwise mark it "(test)"
   with a reason.
6. Feasible, easily.

## Smaller notes

- Several of these need an exclusive-or the instruction set does not have
  (usb_ls CRC5, spacewire and can parity or stuffing state, pjon's second
  CRC through a restart). As in round 1 and Part A, a failure there is the
  instruction set being tested, not a sheet problem.
- The kit's simulator has no bit sampler (organiser's check under can).
  Of my ten, can's receiver and usb_ls's receive path are where the
  repository's firmware may lean on hardware or the host that a Part B
  programmer cannot use; RESULTS2.md should say so beside their results.
- Every README's feasibility section says plainly that no firmware was
  written.

## Re-review of usb_ls: OK

Read only, as before; kits/usb_ls still holds exactly TASK.md, isa.md
(97b80dc6) and pe_sim (82b00ea2).

1. The rule is clear and agrees with the judge. TASK.md 121-129: token 0
   at cycle 3000 +-2; the token of transaction k + 1 1500 cycles after the
   cycle in which the device's last SE0 of transaction k ends (the bus J
   again), +-2; data packets 32 cycles after their token's ideal SE0 end.
   accept.py `FIRST` 3000, `NEXT_GAP` 1500, `PLACE_TOL` 2 (62-65), and
   `schedule` sets the next place from `dev["se0_end"]` (202);
   `run_cycles` (206-209) is the sheet's N (264-266). The example's
   arithmetic is right: 4262 + 1500 = 5762; the DATA1 at 6034 + 40 = 6074,
   its SE0 6330 to 6346, OE# from 6355, the ACK window 6362 to 6398, N =
   6346 + 1500 = 7846. The device sends exactly one packet per
   transaction, so "the device's last SE0" is never ambiguous.
2. Feasible as to timing. The end of the SE0 is VM rising while VP stays
   low, a single stimulus change at the anchor cycle. Through the input
   synchroniser a thread sees it a fixed 2 cycles later (`isa.md` 87-99),
   so a `wait 1 pin 4` entered while the SE0 is on (it lasts about 16
   cycles, two device bits, after the receive loop has seen both lines
   low) releases at a fixed offset from the anchor, with no uncertainty;
   no polling loop is needed. From there the ACK (16 to 52 later), its
   EOP and OE# are the chip's own fixed timing, and the rest of the 1500
   cycles is an exact count in a register freed after the receive. So +-2
   is reachable, with a margin of 2 cycles either way to spare. The hard
   parts left are those README.md 258-277 names (software CRC5, receiving
   at 8 cycles a bit with re-timing, unstuffing, holding back the CRC
   bytes); hard, not shown impossible. README.md 82-91 records the change
   and why.
3. Self-test run here (`python3 -B selftest.py`, seed 1): SELFTEST PASS,
   exit 0; 50 good runs pass, 41 broken ones fail, among them the new
   "next token 3 late" and "next token 3 early" (5779 and 5773 against the
   place 5776) and "stray packet in a gap". The folder is unchanged by the
   run.
