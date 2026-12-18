# Round 3, Part B: the examiners' reports, with the organiser's notes

Each examiner was a fresh Claude session given [`../EXAMINER3.md`](../EXAMINER3.md),
its protocol's short name and its line in PREREG3, on 2026-12-14 and 15,
after the draw ([`ORDER3.md`](ORDER3.md)) was pushed (b13326d, 23:44:17
UTC). Each kit holds `isa.md` and `pe_sim` as recorded in
[`../KIT-hashes3.txt`](../KIT-hashes3.txt), checked when the kit was built.
Two short names differ from the protocol's because Part A used them:
`j1850_vpw_rx` and `sirc_rx`. The reports are summarised here from each
examiner's own report back; the full record of what each judge checks is
its `hidden/README.md`. A REVIEW NOTE is a question the reviewer must
answer.

## usb_pd (1 in the order)

Role RECEIVE: BMC packets with SOP*, header, data objects and CRC-32. Left
out, with reasons in the sheet: Hard Reset and Cable Reset, an SOP* with
one wrong K-code, invalid symbols, and sending GoodCRC back. 50 MHz; P0 the
CC line, an input. 270 to 330 kbit/s, drift up to 0.24% in a packet, every
edge within 150 ns of its place. Host words: none in; per packet the SOP*
kind, the header, each data object as two halves, then 0x0000 (CRC good) or
0x0001 (bad). Judge: sigrok's packaged `usb_power_delivery`, unchanged.
Validation: 4 correct variants and 12 broken ones, each on 5 seeds; sigrok
read 647 cases of seeds 1 to 80 as intended. No README row or repository
test for USB PD was found, so clock and pins are the sheet's own.

- REVIEW NOTE: a real receiver answers each good packet with GoodCRC, and
  PREREG3 says that where the chip must answer on the wire the decoder
  reads the answer. The examiner left GoodCRC out, keeping only its 195 us
  deadline for the words. PREREG3's line says "receiver of BMC packets,
  checking the CRC" and names no answer. Is leaving it out within the line,
  and is it stated with its reason?

## can (2)

Role RECEIVE: removes stuff bits, checks CRC-15 and acknowledges, base and
extended data frames, DLC 0 to 8. A scripted transmitter sends them; on a
bad CRC it sends ISO's error flag and resends. Left out: the chip's own
error flag (the decoder cannot read error frames), other errors, remote
frames, DLC above 8. 10 MHz, 62.5 kbit/s, P0 open-drain; the sender up to
1% off with 2 cycles of jitter. The chip's ACK is checked on P0 for start
and length. Host words: none in; per frame the identifier, a format word,
the extended identifier's low part, DLC, one word per byte, then status.
Judge: sigrok's packaged `can`, as the repository's own test runs it; the
judge checks the CRC itself. Validation: 2 correct receivers pass and 16
broken ones fail, seeds 1 to 3. Opened README lines 285 to 300 and the
decoder call in `test/test.py`.

- REVIEW NOTE: a scripted transmitter cannot react, yet the chip must
  acknowledge. Is the ACK checkable as fixed by the sheet, and does a
  missing ACK fail?
- REVIEW NOTE: on a bad CRC a real receiver sends an error flag; here the
  scripted sender does. Is the narrowing stated and within the line?

## j1850_vpw_rx (3)

Role RECEIVE at 1x only (4x is a manufacturer's extension); every frame's
header forbids an in-frame response, so the chip drives nothing. Frames of
5 to 12 bytes; the fourth byte is never 0x01, because the decoder warns on
shorter frames and crashes on that byte. 10 MHz, P0 an input. Host words:
none in; one word per header or data byte, then 0x0100 (CRC right) or
0x0101 (wrong). Symbols span the standard's receiver limits; some cases
damage the CRC or join a frame part way. Judge: `sae_j1850_vpw` from
`test/extra_decoders`, unchanged. Validation: 3 correct pass and 13 broken
fail, 5 seeds.

- REVIEW NOTE: the fourth-byte rule is a decoder limitation. Is it stated
  in the sheet with its reason, and is the narrowing acceptable?

## uart (4)

Role RECEIVE, 8N1, rate set by the host, sender up to 3% fast or slow.
10 MHz, P0 an input. Host words: one TX word D, the nominal bit time in
cycles (32 to 10000); one RX word per frame, bits 7..0 the byte, bit 8 a
framing error; a break is one word 0x0100. Judge: sigrok's packaged `uart`,
unchanged. Validation: 3 correct pass and 9 broken fail on 5 seeds; sigrok
read 329 lines of seeds 1 to 40 as intended. Exposure: a search of
`README.md` and `test/test.py` for "uart" printed firmware constant names
and the repository test's 625 kbaud; the examiner used none of it and
opened no firmware.

- REVIEW NOTE: check that nothing in the sheet or judge follows the
  repository's test (rate, payloads, expected words).

## sirc_rx (5)

Role RECEIVE of the demodulated signal, 12, 15 and 20 bits mixed in each
run. SIRC has no check, so there is no damaged-check case. The public
specification gives nominal times only; the sheet sets the remote's unit
at 540 to 660 us and each edge up to 50 us off. 1 MHz, P0 an input, low
during a burst. Host words: none in; per frame `(bits<<8)|command`, then
`(extended<<8)|address`. Judge: `ir_sirc` from `test/extra_decoders`,
active-low. Validation: 4 correct pass and 14 broken fail on 3 seeds.
Exposure: `test/test.py` lines 8345 to 8385 showed the repository's SIRC
transmitter test, its command and address (0x15, 0x01) and its expected
annotations; none used.

- REVIEW NOTE: are the tolerances the sheet sets (unit and edge spread)
  reasonable for real SIRC remotes, and stated as the sheet's own?
- REVIEW NOTE: does any case use 0x15 and 0x01?

## wiegand (6)

Role RECEIVE of 26 and 34-bit frames, checking both parities. Left out:
other lengths, cut-short frames, both lines low, noise. The 50 to 150 ms
gap between frames is the examiner's choice (the standard sets none).
1 MHz; P0 DATA0 and P1 DATA1, inputs. Host words: none in; per frame the
first 16 data bits, the rest, then a status word (34-bit flag, leading and
trailing parity errors). Judge: sigrok's packaged `wiegand` with
`bitwidth_ms=32` (the repository's test uses 1). Validation: 4 correct
pass and 13 broken fail on 3 seeds. Exposure: a search of `test/test.py`
showed the receive test's timings; not used.

- REVIEW NOTE: the examiner reports the judge does not check spare pins,
  thread 1's words, or `run_args.txt` configuration choices. EXAMINER3
  requires the judge to accept every listed option and refuse anything
  else. Does it?
- REVIEW NOTE: is `bitwidth_ms=32` a fair setting, and is it the only one
  that reads every case?

## rc6 (7)

Role RECEIVE of the demodulated signal, mode 0; RC-6 mode 0 has no check,
so no damaged-check case. 1 MHz; P0 the module's active-low output; every
pin an input. Host words: none in; per frame the toggle bit, then
address<<8 | command. Judge: sigrok's packaged `ir_rc6`, active-low. The
judge drops exact duplicate annotations (the decoder repeats its header),
and frames are at least 20 units apart because the decoder loses frames
spaced 6 to 15 units; both stated. Unit 444.444 us within 1%, mark ends
-138 to +166 us. Validation: 10 correct runs pass and 60 broken fail;
sigrok read 488 cases of seeds 1 to 60 as intended.

- REVIEW NOTE: are the duplicate-dropping and the 20-unit gap adjustments
  sound, and stated in the sheet and README?

## spdif (8)

Role RECEIVE at 48 kHz only (the hardest of the three common rates). Left
out: other rates, variable pitch, glitches mid-stream. 50 MHz, P0 an
input; half a bit is 8.14 cycles. Host words: none in; two per subframe,
from the run's first B preamble: bits 15..0, then bits 23..16 with V, U, C,
a parity-wrong flag, a second-subframe flag and a block-start flag. Judge:
sigrok's packaged `spdif`, unchanged; the README records three changes to
what it is handed, without which it misread every case. Validation: 15
correct runs pass and 85 broken fail. The examiner thinks it feasible but
tight: about 4 cycles to spare in a 16-cycle bit.

- REVIEW NOTE: check the three changes to what the decoder is handed: do
  they let a wrong stream pass?
- REVIEW NOTE: half a bit is 8.14 cycles at 50 MHz. Is the task within the
  chip's documented 50 MHz limit, and is it fair?

## tdm_audio (9)

Role RECEIVE: M slots of 16 bits per frame (1 to 8, not told to the
chip); the host's one TX word sets N, and the chip reports slots 1 to N.
TDM has no check. 50 MHz; P0 BCLK, P1 FS, P2 DATA, inputs. BCLK 512 kHz to
3.072 MHz, high 40 to 60%; DATA and FS change 0 to 2 cycles after BCLK
falls; FS high for 1 to 16M-1 bits. Judge: sigrok's packaged `tdm_audio`,
unchanged. Validation: 3 correct pass and 13 broken fail on 5 seeds;
sigrok agreed on 640 streams. Exposure: `test_tdm_audio`'s sample values
were seen; one example value that matched by chance was changed.

- REVIEW NOTE: confirm no case uses the repository test's values.

## ps2 (10)

Role RECEIVE: the chip is the host and only listens. Left out: Resend on a
parity error (host to device, and a scripted keyboard cannot react) and
host inhibit. 10 MHz; P0 CLOCK and P1 DATA, inputs. Host words: none in;
one per frame, bits 7..0 the byte, bit 8 a parity error. Judge: sigrok's
packaged `ps2`, unchanged; the judge adds one CLOCK pulse after each frame
to the decoder's copy, without which the decoder eats the next frame's
start bit. Validation: 20 of 20 correct runs pass and 60 of 60 broken
fail. Exposure: `test/test.py` showed that test's expected bytes; the
examiner swapped out the ones it had matched (0x1C, 0xAA, 0xFA); 0xF0, the
key-release prefix, remains.

- REVIEW NOTE: is the extra clock pulse given only to the decoder's copy,
  and can it hide a wrong frame?
