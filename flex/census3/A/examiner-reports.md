# Round 3, Part A: the examiners' reports, with the organiser's notes

Each examiner was a fresh Claude session given [`../EXAMINER3.md`](../EXAMINER3.md),
its protocol's short name and its line in PREREG3, on 2026-12-11. The
reports are summarised here from each examiner's own report back; the full
record of what each judge checks is its `hidden/README.md`. A REVIEW NOTE
is a question the reviewer must answer.

## cjtag

Role BOTH: the chip is the probe. It sends the activation (escape for
reset, JTAG reset, escape for selection, then OAC 1100b, EC 1000b, CP
0000b), then runs the host's IR and DR scans as OScan1 packets and reads
TDO from a scripted target. Left out: other scan formats, delays,
deselection, a busy target. 50 MHz, TCKC 1 MHz on a fixed grid within 2
cycles; P0 TCKC push-pull, P1 TMSC open-drain. Host words `0x1000+n` (DR)
or `0x2000+n` (IR), n 1 to 32, then TDI bits least significant first; RX
words are TDO in the same layout. Judge: sigrok's newer `cjtag`, unchanged.
Validation: 10 correct pass, 27 broken fail, on seeds 1 to 3. Feasible but
long. Exposure: a search of `test/test.py` showed the repository test's
IDCODE, IR values, expected strings and its pins P0 and P1; none used, the
pins coincide.

- REVIEW NOTE: the escapes are fixed at 8 and 6 TMSC edges because the
  decoder recognises selection only at exactly 6. Is that narrowing stated
  in TASK.md with its reason, and does IEEE 1149.7 allow it?
- REVIEW NOTE: the README's cJTAG row gives no clock; the examiner chose
  50 MHz. Say whether that affects comparison with the repository.

## j1850_vpw

Role TRANSMIT; the chip is the only node. Left out: arbitration (nothing
contends), in-frame responses, 1-byte headers, 4x speed, the break (the
decoder reads only 3-byte headers at 1x); a fourth byte of 0x01 is left
out because the decoder crashes on it (confirmed by the examiner). 10 MHz,
P0 push-pull, high active. Host words: one per byte, bits 7..0 the byte,
bit 8 marks a frame's last byte; the firmware computes the CRC-8. Judge:
sigrok's newer `sae_j1850_vpw`; pulse limits 62 to 66, 126 to 130 and 198
to 202 us checked directly. Validation: 9 correct pass, 29 broken fail,
over 5 seeds. Exposure: the test's docstring showed its payload, timing and
expected annotations; none used.

- REVIEW NOTE: check the decoder crash on a fourth byte of 0x01 yourself,
  and that leaving it out is stated in TASK.md.

## sirc

Role TRANSMIT with carrier, all three frame formats (12, 15, 20 bits).
10 MHz, P0 push-pull, 40 kHz carrier, 600 us units, frames 45 ms apart.
Host words per frame: bit count, command, address, and the extended byte
for 20-bit frames. Judges: `ir_sirc` and `ir_irmp`, both of which must
agree, reading P0 through a modelled 40 kHz receiver. IRMP's C library is
built by the repository's script only on Linux; the examiner compiled it
unchanged on this Mac into HIDDEN as `libirmp.dylib` (`build_irmp.sh`
rebuilds it). Validation: 48 ideal cases and 36 allowed variants pass; 22
broken waveforms fail.

- REVIEW NOTE: the README gives no pins or clock for SIRC, and the examiner
  took 10 MHz and P0 from the repository test's docstring. The brief allows
  pins, clock and line rate from the README only. Is anything beyond the
  pins and clock the same as the test's? This is reported as a departure.
- REVIEW NOTE: check `build_irmp.sh` builds IRMP from sigrok's source at
  the fixed commit without changes, and that the modelled receiver cannot
  pass a waveform without a correct carrier.

## sle4442

Role BOTH: the chip is the reader. Reset with Answer-to-Reset, Read Main
Memory (30h), Read Protection Memory (34h), Read Security Memory (31h).
Left out: the four write commands, their processing mode and the break.
10 MHz, CLK 40 kHz on 250-cycle slots, edges within 5 cycles; P0 RST, P1
CLK push-pull, P2 I/O open-drain. Host words: 0x0100 reset; 0x0200 plus
the control byte, then a word with data in bits 15..8 and address in 7..0.
RX: one word per byte from the card. Judge: `sle44xx`, unchanged.
Validation: 840 correct verdicts pass, 1977 broken verdicts fail, 5 seeds.
Exposure: the repository test showed its clock, CLK rate, pins, scenario
and expected annotations; the examiner took only the decoder, but its pins,
clock and rate match the test's.

- REVIEW NOTE: as for SIRC, pins, clock and CLK rate equal the test's
  where the README gives none. Check that the scenario, addresses, data
  and card contents are not the test's.

## sdq

Role BOTH: the chip is the SDQ host. Reset, presence, READ ROM, and SKIP
ROM then READ MEMORY with field CRC from any address to the end, checking
every CRC itself. Left out: EPROM writes (12 V), page-CRC reads, status
memory. 10 MHz, P0 open-drain, 76 us slots. Host words: 0x0100 READ ROM;
0x0200+A READ MEMORY from A. RX: the data bytes, then 0x8000 + 1 (first
CRC wrong) + 2 (data CRC wrong), or 0x8004 when nothing answers. Judge:
`sdq:bitrate=13158`, as the repository's test runs it. Validation: 42
ideal cases pass, 12 broken variants fail, an idle program fails every
case. The blind task does more than the repository's (on-chip CRC and
sequencing over the 1-Wire controller with no firmware of its own), so
lengths are not like for like.

- REVIEW NOTE: clock, pin and slot time come from the SDQ test, where the
  README gives none. Check nothing else is the test's.
- REVIEW NOTE: the examiner's report back named a way to compute the CRC
  on the chip. Check that TASK.md gives no such hint.
