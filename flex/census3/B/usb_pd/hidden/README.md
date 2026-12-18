# Hidden test: USB Power Delivery, the receiver

The examiner's side of round 3, Part B, for PREREG3 Part B line 11, "USB
Power Delivery: receiver of BMC packets, checking the CRC
(`usb_power_delivery`)", first in the order of `../../ORDER3.md`. The
programmer gets only the kit (`/Users/tavelarocque/census3-kits/usb_pd/`:
`isa.md`, `pe_sim`, `TASK.md`) and never sees this folder until the
firmware is handed in. No firmware for the chip was written for this test,
not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_rx.py` | an ideal USB PD receiver in Python that reads a stimulus file and prints "rx" lines, with named faults. Not chip firmware, and it shares no code with `accept.py` (its own BMC decoding, 4b5b table and bitwise CRC-32) |
| `selftest.py` | checks the judge: the interface, every result, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## The role, and why

RECEIVE, as PREREG3's line fixes it: the chip reads the CC line, decodes
BMC and 4b5b, finds each packet's SOP\*, header, data objects and CRC,
checks the CRC-32 and hands the content and the verdict to the host. It
answers nothing on the wire: the line asks for a receiver that checks the
CRC, not for a port that sends GoodCRC. The answer's deadline is kept as a
limit on when the verdict is due (tTransmit, 195 us after EOP).

Left out, each stated in TASK.md with its reason: Hard Reset and Cable
Reset (ordered sets with no header or CRC, so not packets); an SOP\* with
one wrong K-code (the specification lets a receiver accept three of four;
here all four are always right, so the tolerance is not tested); invalid
symbols, missing EOP, cut-off packets and noise (none occur: the only fault
is a damaged CRC); the analog front end. Nothing else is narrowed: all five
SOP\* kinds, 0 to 7 data objects, any header (the extended bit included),
the whole bit-rate range and the in-packet drift the specification allows.

No row of the README's protocol table and no chip-level test in
`test/test.py` is for USB PD (a search of both for `usb_power`, `power
deliv` and `usb_pd` finds nothing), so the clock and pins are this sheet's
own.

## Clock, pins and host words, as TASK.md states them

- Core clock 50 MHz, one cycle 20 ns. A unit interval is 151.5 to 185.2
  cycles.
- P0 is the CC line at logic level (the BMC front end's comparator
  output), an input, low when idle. The judge refuses a `run_args.txt` that
  makes P0 push-pull or open-drain. P1 to P7 read 0 and are ignored.
- No TX words: the host sends nothing.
- RX words, per packet: the SOP\* kind (0 SOP, 1 SOP', 2 SOP'', 3
  SOP'_Debug, 4 SOP''_Debug); the header; each data object as bits 15..0
  then 31..16; then 0x0000 if the CRC field matches the header and data as
  received, 0x0001 if not. Damaged packets are reported with their content
  as it arrived. All words from thread 0 or all from thread 1.
- Every word of a packet is due by 195 us (9750 cycles) after the ideal end
  of its EOP, and not before the ideal start of the first bit of its field
  less 8 cycles (a sanity bound no real receiver can break).
- The sheet says: "The host sends only the words defined above. All line
  coding, framing and timing must be done by the firmware." Payload only:
  the words carry the packet's addressee, header and data, and the CRC
  verdict, which the firmware must compute; never the CRC field, line
  levels or symbols.

## The decoder

sigrok's `usb_power_delivery`, the decoder PREREG3 names, as packaged with
sigrok-cli 0.7.2 (libsigrokdecode 0.5.3, `/opt/homebrew/share/
libsigrokdecode/decoders/usb_power_delivery/pd.py`). The judge removes
SIGROKDECODE_DIR from sigrok-cli's environment, so the packaged copy is
the one used. It runs `sigrok-cli -i FILE.vcd -I vcd -P
usb_power_delivery:cc1=CC1 -A usb_power_delivery
--protocol-decoder-samplenum`, with no option changed. Nothing in the
decoder is changed.

What the judge hands it, and every adjustment:

- The stimulus's P0, as a VCD with timescale 20 ns, so one sample is one
  cycle (sigrok reads it as 50 MHz). Only CC1; the optional CC2 is not
  given.
- The capture is extended 60,000 cycles (1.2 ms) past the last edge,
  because the decoder ends a packet only when its 1 ms idle timer fires
  after the last edge; the simulator's run is shorter.
- Nothing else. The decoder's comment says 600 kHz, but its numbers fit
  USB PD's 300 kbit/s: it calls an interval a half bit under 2.5 us and
  ends a packet after 5 us without an edge. At the extremes the judge uses
  (half bits up to 1.85 us + 0.3 us of jitter, whole bits from 3.03 us -
  0.3 us to 3.70 us + 0.3 us) every interval falls on the right side.

## What the judge does

For each of 15 cases (seven fixed, eight from the seed) it:

1. Builds the line: 1 to 6 packets, each a 64-bit preamble, the four
   K-codes of its SOP\*, the header, 0 to 7 data objects, the CRC-32
   (zlib's, over the header and objects little-endian) and EOP, 4b5b-coded
   and BMC-coded, the line low before each, ending with the specification's
   hold (one more unit interval high, then a fall, when the last edge leaves
   the line high). Each packet has its own rate from 270 to 330 kbit/s,
   some drift by up to 0.24 % after the preamble, and every edge is the
   rounded ideal place plus an integer offset of up to 7 cycles, so within
   7.5 cycles (150 ns) of it. Some packets are damaged after their CRC was
   made: one data symbol, never the header's count nibble, replaced by
   another, so the CRC field no longer matches. Gaps between packets are
   25 to 500 us.
2. Has sigrok's decoder read that line, and requires it to find exactly
   the packets sent: per packet the same SOP\* name, `H:` header, `[i]`
   data objects, `CRC:` field, an `EOP`, a `Bad CRC` warning on exactly the
   damaged ones, and no other warning (`Truncated`, `No EOP`, `Junk???`,
   `No start of packet found`, a reset). So every case is a real instance
   of USB PD as an independent decoder reads it.
3. Runs `RUN_DIR/pe_sim run RUN_DIR/usb_pd.s -stimulus FILE -cycles N` and
   the flags of `run_args.txt`, in RUN_DIR. N is the last packet's EOP end
   plus 11,750 cycles.
4. Requires the "rx" (or all "rx1") words to equal the expected words, in
   order, nothing extra or missing, each inside its window.

The fixed cases: the sheet's example (GoodCRC, Request at exactly 300
kbit/s); every SOP\* kind with 7, 0, 3, 1 and 5 objects; three packets at
270 kbit/s with edges alternately 7 cycles early and late (the longest and
shortest intervals) and 25 us gaps; the same at 330 kbit/s; a packet at
270 kbit/s getting 0.24 % faster and one at 330 getting 0.24 % slower;
damaged packets (in an object, in the header's first nibble, in the CRC
field) between good ones; the rate changing from packet to packet between
the extremes, one damaged. The random cases: 1 to 6 packets, a quarter
damaged, half drifting, a fifth with extreme jitter.

`run_args.txt` must be one line (empty allowed) of `-config`, `-config1`,
`-mode` (any number, P0 only `in`), `-sampler`, `-bypass` and `-thread1
usb_pd_t1.s` (the file must exist), each with a value and, but for
`-mode`, at most once. Flag names may be shortened as `pe_sim` allows
(an ambiguous prefix such as `-c`, `-s` or `-con` is refused, as `pe_sim`
would). `-stimulus`, `-inputs`, `-tx`, `-tx1`, `-cycles`, `-lines`,
`-help` or anything else is a setup failure. After the case lines it
prints, for the last case that passed, `RATE bytes=<header and data bytes
of the case's packets> cycles=<cycles from P0's first edge to its last>`.
A simulator error or an exception inside the judge is a failure, never a
pass.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`, under a
minute and a half).

The stand-in simulator (`ideal_rx.py` behind a wrapper named `pe_sim`)
reads the judge's stimulus file and decodes it from the edges alone, with
an adaptive bit time, its own 4b5b table and a bitwise CRC-32: it never
sees what the judge put in. So a correct result passes only if the judge's
line, the judge's expected words, the stand-in's reading of the sheet and
sigrok's decoder all agree.

- Interface: the sheet's example words (0x0000 0x0161 0x0000, 0x0000
  0x1082 0xB12C 0x1304 0x0000, and the damaged one ending 0x1344 0x0001),
  both CRCs, the CRC-32 check value from both implementations, and that
  TASK.md carries the host-words sentences and no em-dash.
- Results: 16 results on 5 seeds, 80 verdicts, all as expected. The 4
  that must pass do, 20 of 20: words 3 cycles after the edge ending their
  field (the ideal); each word at the first edge of its field (the
  earliest); every word just inside 195 us after the EOP (the latest); all
  words from thread 1. The 12 broken ones fail, 60 of 60: the CRC word 10
  cycles past 195 us (timing limit); one header bit inverted (wrong bit);
  the CRC never checked (fails only the cases with damage, 4 to 7 of 15);
  the CRC verdict inverted; the CRC field pushed as words; SOP'' reported
  as SOP'; no clock recovery, bits on a fixed 300 kbit/s grid (tolerance:
  fails 14 of 15, all but the sheet's example at exactly 300 kbit/s); a
  half bit taken as any interval under 2.0 us (tolerance: fails the cases
  with slow packets, 8 to 10 of 15); the last word dropped; a word extra;
  the halves of a data object swapped; words from both threads. No verdict
  came from the stimulus check: sigrok agreed with the line in every case.
  Separately, the stimulus check alone passed on all 647 distinct cases of
  seeds 1 to 80.
- RATE: for the ideal result the line equals the figure worked out from
  the last case's own stimulus, on every seed (seed 1: `RATE bytes=6
  cycles=30119`).
- Hand-in rules: six good `run_args.txt` lines accepted (empty,
  `-config`, shortened `-mo` with `-mode 0=in`, `-sampler` with `-bypass`,
  `-thread1` with `-config1`, shortened `-th ./usb_pd_t1.s -sa -b`);
  twenty bad ones refused, each as a setup failure (`-thread1` with the
  file missing, `-stimulus`, `-s`, `-tx`, `-tx1`, `-cycles`, `-cy`,
  `-inputs`, `-lines`, `-con`, `-mode 0=pp`, `-mode 0=od`, `-thread1
  other.s`, `-c`, a flag with no value, `-config` twice, `-help`,
  `--config`, two lines, `-mode 9=pp`).
- The real simulator: the kit's `pe_sim` with a one-instruction loop (not
  USB PD firmware), once with `-config -sampler -bypass` and once with
  `-thread1 usb_pd_t1.s -config1 -mode 1=pp`. It accepted the command
  lines and the stimulus, and all 15 cases failed cleanly ("0 words
  pushed"), with no RATE line.

## What the judge does not check

- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must
  put the real simulator into the run folder.
- `run_args.txt` may set configuration registers, the bit sampler and the
  CRC register's settings. Those are the chip's hardware, not the
  instruction set; read `notes.md` and the line when hand-ins are
  compared.
- A clean signal only: no glitches, no noise, no invalid symbols, no
  resets, no SOP\* with a bad K-code, no edge further than 150 ns from its
  place. A firmware that breaks on those still passes.
- The CRC is damaged only by replacing one data symbol with another valid
  one; a damaged count nibble (which would change the packet's length) is
  never sent.
- Pins other than P0's mode are not looked at; what the chip drives on P1
  to P7 is ignored.
- The host is never slow: the simulator pops the RX FIFO every cycle.
- Gaps are at most 500 us and runs start with the line low, so behaviour
  after long idle or with the line high at reset is not tested.

## Is a fully on-chip solution feasible?

Not shown: no firmware was written. My view from `isa.md` is yes, but it
is a hard one and could fail, as PREREG3's prediction expects. What makes it
possible: at 50 MHz a bit is 150 to 185 cycles, so a thread has dozens of
instructions per bit; edges can be timed with timed waits, counted loops
or the bit sampler with a prescaler (a unit interval is 25 to 31 samples
at prescale 6, inside its 5-bit counts); and the CRC-32 need not be
computed in firmware, because the per-thread CRC register follows every
`in` with `crc_in` and the polynomial and initial value are settings. What
makes it hard:

- 4b5b decoding with no table memory and 5-bit immediates: a chain of
  about 16 compares or a jump tree per symbol, tens of words, run between
  two bits.
- With `crc_in` every `in` feeds the CRC, so the 5 line bits of a symbol
  must be gathered without `in` (X and Y with `or`, or the flow of
  control), and only the 4 decoded data bits shifted in, one `in` each,
  which also builds the 16-bit words.
- Four registers (X, Y, ISR, OSR) for the symbol, the nibble, the count of
  nibbles still to come (8n + 8 from the header's bits 14..12) and the
  CRC comparison; the received CRC field can be checked nibble by nibble
  against two reads of the CRC register, or the register's residue against
  a constant that 5-bit immediates make awkward to build.
- 256 words in pages of 64; a program of 100 to 200 words crosses pages.

The likeliest failures are running out of registers, a 4b5b decoder too
slow for the bit after it, and counting the CRC symbols into the data
words. The timing itself (a 22 % range of bit rates, 150 ns jitter) is
easy at 50 MHz.
