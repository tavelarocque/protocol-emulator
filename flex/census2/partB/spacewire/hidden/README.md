# Hidden test: SpaceWire sender (decoder `spacewire`, sigrok pull request 82)

The examiner's side of round 2, Part B, for PREREG2's line 42, "SpaceWire:
sender, data and strobe". The programmer gets only the kit
(`../../kits/spacewire/`: `isa.md`, `pe_sim`, `TASK.md`) and never sees
this folder until the firmware is handed in. No firmware for the chip was
written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, one line per case, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal SpaceWire sender as a generator of `pe_sim`-style output, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the sheet's example, every waveform, the whole judge end to end, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## The role, and what was left out

TRANSMIT. PREREG2's line names one part, the sender; "data and strobe"
are its two lines, so nothing in the line is left out. The repository's
README gives this engine as "45 + 13" instructions on two threads (one
makes the characters, the other puts the bits on D and S); the kit runs
one thread, so the blind program has to do both on it. When lengths are
compared, the blind one-thread program stands beside the repository's two
programs added together, and that difference should be said.

What the sheet narrows, with its reason given in the sheet: no link
initialisation handshake, no FCTs of the sender's own, no time-codes (the
chip has no receiving half to hear the other end or to hold a buffer to
announce), and the rate fixed at 10 Mbit/s. All of this is the sending
half of a link in its Run state with unlimited credit; the characters,
parity, data-strobe code, start-up levels and NULL rules are the
standard's (ECSS-E-ST-50-12C Rev.1, 5.4 and 5.5), read from the standard,
not from the repository.

## Clock, pins, line rate

Core clock 50 MHz (20 ns a cycle). Data on P0, Strobe on P1, both
push-pull; the judge refuses a hand-in whose `run_args.txt` does not make
both push-pull. 10 Mbit/s, so a bit is 5 cycles. The README's row says
"2 Mbit/s here, 10 at 50 MHz", which is 5 clocks a bit either way; 50 MHz
and 10 Mbit/s were chosen because 10 Mbit/s is the rate the standard has
every link start at.

## The host interface, as TASK.md states it

One word per byte, in order, packet after packet. Bits 7..0 the byte, bit
8 set on the last byte of a packet ended by EOP, bit 9 on the last byte of
one ended by EEP, bits 15..10 zero. The sheet's example: 0x12 0x34 (EOP)
and 0x56 (EEP) are 0x0012, 0x0134, 0x0256. The sheet says "The host sends
only the words defined above. All line coding, framing and timing must be
done by the firmware." Parity, flags, bit order, end-marker bits, NULLs and
the data-strobe code all have to come from the program. Every word is
waiting from the start (the simulator refills the FIFO at once), so the
sheet requires the characters back to back from the first data character
to the last end marker, as the standard's priority rule (N-chars before
NULLs) gives, and NULLs after that to the end of the run.

## The decoder

`spacewire` from sigrok's libsigrokdecode pull request 82 (Theo Hussey),
commit `04d7ea2c`, as `test/extra_decoders.sh` fetches it, in
DECODERS_EXTRA (`../../decoders_extra`, overridden by the environment
variable `SPACEWIRE_DECODERS`), run with sigrok-cli 0.7.2 and
`SIGROKDECODE_DIR` set to that folder. Nothing in it was changed. The
repository's test uses it with `extra=True`, channels `data=d:strobe=s`
and the rows `ctrl-char:data-char:code:time:warning`; the judge uses the
same. It is the only decoder that judges this protocol there.

What reading `pd.py` and running it showed, and what the judge allows for:

- It times nothing. It takes every change on either line as one bit, the
  bit being the level of Data, so the judge checks all timing itself and
  also that exactly one line changes per bit (a change of both in one
  cycle reads to the decoder as one bit).
- It waits in an idle state for the 7 bits `1110100` that end a NULL, and
  reports that first NULL as `NULL` alone, without its ESC and FCT. It
  never checks the first NULL's parity, so the judge does.
- It reports each character when the first bit of the next one arrives,
  so the run must go on past the last end marker; the judge's runs leave
  at least 2000 cycles (50 NULLs) after the latest end allowed.
- Every later NULL is `ESC`, `FCT`, `NULL`; a data character is `0x..`;
  EOP and EEP by name; a parity error is the warning `PE`; a data
  character after an ESC adds `Time`.

**No adjustment is made to what the decoder is handed.** The capture is
P0 and P1 exactly as printed, one sample per cycle at 50 MHz, from cycle 0,
the start-up high levels of the push-pull pins included. The fall of the
two lines to 0 before the first bit gives the decoder one or two junk
bits; they cannot form the NULL pattern, and every good waveform in the
self-test (both lines falling in one cycle, and Strobe 50 cycles after
Data) decodes correctly with them.

## What the judge checks

Seven fixed cases (0xA5 EOP, the sheet's example; 0x00 EEP; 0xFF 0x01
0x80; the sheet's words; every parity of 0 to 8 ones plus 0x55 0xAA; 64
bytes; six one-byte packets mixing EOP and EEP) and eight seeded random
ones (1 to 6 packets, up to 4 or up to 64 bytes, EOP twice as often as
EEP). Each run is `-cycles` 3000 + 5 x (bits of 16 NULLs and of the
characters) + 2000, as the sheet says. For each case:

- It builds the TX words itself, runs `RUN_DIR/pe_sim` on
  `RUN_DIR/spacewire.s` with `RUN_DIR/run_args.txt` (one line, `-config`
  and `-mode` only, P0 and P1 push-pull; anything else is a setup
  failure).
- **Waveform check**, from P0 and P1's printed changes alone: each line
  that starts high falls once, both low by cycle 100, no other change
  until the first bit, which comes between cycle 1100 and 3000 (1100 is
  the standard's 19.2 us, 960 cycles, after cycle 100, the latest the
  lines may fall, rounded up; the sheet says so); from then
  every change moves exactly one line, is within +-1 cycle of t0 + 5k, and
  is at least 4 cycles after the one before; the bits (Data after each
  change) are exactly 1 to 16 NULLs, the packets' characters with their
  parity, back to back, then NULLs, with at least one NULL after the last
  end marker, and the last change no more than 10 cycles before the end
  of the run. The expected bits are built by `accept.encode`, with the
  first NULL's parity 0 as the standard has it (5.4.5: "set to zero so
  that the first transition is on the Strobe line").
- **Decoder check**, on its own: the annotations must be `NULL`, then 0
  to 15 more NULLs (`ESC`, `FCT`, `NULL` each), then exactly the packets'
  characters (`0x..` and `EOP` or `EEP`), then at least an `ESC` and only
  NULLs after it, the last maybe cut short by the end of the run; no `PE`
  and no `Time` anywhere.
- `RATE bytes=<payload bytes> cycles=<first change of P0 or P1 to the last>`
  for the last passing case. The first change is the fall from the reset
  level (cycle 1 or so) and the last is in the NULLs at the end of the
  run, so the span holds the start-up wait and the trailing NULLs, which
  the sheet fixes (about 1100 to 3000 cycles before and 2000 or so after).

## What the judge does not check

- Pins other than P0 and P1, and what `run_args.txt` configures.
- What the firmware does with a word that arrives after the FIFO has run
  dry and NULLs have begun: the test never sends one. A real link would
  go back to sending characters; this test cannot see whether the
  firmware would.
- What the firmware does with words that break the interface (bits 8 and
  9 both set, bits 15..10 set, an empty packet): never sent.
- A slow host: the simulator refills the FIFO at once.
- Anything an LVDS driver or a real receiver adds; edge places are judged
  on a 20 ns grid, which is all the simulator has.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, 519 checks, none wrong (`selftest_output.txt`).

- Interface: `tx_words` gives the sheet's words, and the sheet prints them.
- Example: the bits of the sheet's table equal `accept.encode`, and its
  Data and Strobe columns equal the generator's lines, which are made by a
  different rule (parity as a running count of ones, Strobe toggled
  whenever Data would not change).
- Waveforms: 3 runs per seed (the sheet's words; six one-byte packets; a
  random run of 2 to 6 packets) on 5 seeds, 33 waveforms each, 495
  verdicts, all as expected. The 8 that must pass do: the ideal; 1 and 16
  NULLs first; first bit at cycle 1100 and at 3000; both low at cycle
  100; Strobe falling 50 cycles after Data; every other change 1 cycle
  late (the limit). The 25 broken ones all fail: one data bit flipped,
  most significant bit first, a parity bit wrong (in a data character,
  and in a NULL after the packets), the first NULL's parity 1, no NULL
  first, 17 NULLs first, a NULL inside a packet, an FCT after a packet,
  EOP and EEP swapped, no end marker on the last packet, a packet
  missing, a packet twice, one change 2 cycles late and one 2 early, bits
  of 6 and of 4 cycles, every other change 2 cycles late, both lines
  changing on one bit, Data and Strobe swapped, first bit at 1099 and at
  3001, both low only at cycle 101, a glitch on Strobe before the first
  bit, the line stopping half way. The decoder check catches every coding
  fault but the first NULL's parity; the timing faults, the start-up
  faults and both lines changing at once are caught by the waveform check
  only, as intended.
- End to end: a stand-in `pe_sim` that prints the ideal waveform for the
  words it is given gets `ACCEPT PASS` from `accept.py` on all 15 cases,
  with the RATE line equal to the generator's own span (seed 1:
  `RATE bytes=112 cycles=11294`); with a wrong parity bit, or 6-cycle bits,
  all 15 cases fail.
- Hand-in rules: 12 `run_args.txt` lines; the 2 good ones are accepted,
  the 10 bad ones (`-tx`, `-t`, `-cycles`, `-inputs`, `-stimulus`, an
  ambiguous `-c`, P1 left as input, P1 open-drain, a bad mode, a flag with
  no value) refused.
- The real simulator: the kit's `pe_sim` with two programs that are not
  SpaceWire firmware (one loops and never writes, one drives P0 and P1 low
  once and loops) runs cleanly and fails all 15 cases of each, with no
  RATE line.

## Is a solution feasible on one thread?

Not shown: no firmware was written. My view from `isa.md` is yes, but it
is tight, and among the harder Part B sheets. Five cycles a bit leaves
room for about three instructions of work per bit and a cycle or two
over. What makes it fit is that every character has an even number of
bits (10 or 4), so the data-strobe phase is the same at the start of every
character: a character's code can be laid out with fixed `set pins`
constants for both lines, and a bit costs an `out`, a conditional `jmp`
and a `set`. The parity needs an exclusive-or the chip does not have, but
it can be carried in the flow of control (two copies of the data-bit code,
for an even and an odd count of ones so far), or taken from the CRC
register, which with a one-bit polynomial keeps a running parity of what
`out` shifts. The hard spot is the boundary after a data byte: in the few
cycles left there the program must know the parity, the end-marker flags
and whether another word came, to choose the next parity bit. With
autopull and a threshold that ends the word after its flag bits, and the
parity held in the program counter, that is about three instructions in
four free cycles. The program will be long (my rough count is 100 to 150
words, so more than one page), and the risk is a cycle miscounted on one
of many paths rather than anything the chip cannot do.
