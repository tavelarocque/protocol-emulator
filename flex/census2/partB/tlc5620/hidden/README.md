# Hidden test: TLC5620 DAC, clocked data, LOAD and LDAC

This folder is the examiner's side of round 2, Part B, line 27 of
`flex/PREREG2.md`: "TLC5620 DAC: clocked data, LOAD and LDAC". The
programmer gets only the kit (`../../kits/tlc5620/`: `isa.md`, `pe_sim`,
`TASK.md`) and never sees this folder until the firmware is handed in. No
firmware for the chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal TLC5620 interface as a waveform generator (pe_sim's output format), with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the sheet's example, every waveform, the RATE line, the hand-in rules, the real simulator, and the whole path end to end |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## Role: transmitter

The line names one part, the DAC's four-wire interface driven by the chip
(clocked data, LOAD and LDAC), so nothing is left out. The chip drives
CLK, DATA, LOAD and LDAC; nothing is read back (the TLC5620 has no data
output). The repository's README row gives no pins, clock or line rate for
this protocol, so the sheet fixes them: P0 CLK, P1 DATA, P2 LOAD, P3 LDAC,
all push-pull, in the decoder's own channel order; core clock 10 MHz (one
cycle = 100 ns); CLK at most 1 MHz, the datasheet's limit.

## What I read in the repository

`flex/PREREG2.md`, `flex/PREREG.md`, `flex/RESULTS.md` (its opening and
census table), the templates `flex/census/ook/TASK.md` and
`flex/census/ook/hidden/{accept.py,README.md}`, `flex/census2/c2/TASK.md`
(its opening) and lines of `flex/census2/c2/hidden/accept.py` and
`flex/census2/eth_an/hidden/accept.py` found by grep for pin modes and the
decoder folder, the README's protocol table header and TLC5620 row,
`test/test.py`'s `test_tlc5620_dac` (to learn the decoder, its channel
names, and that it uses the packaged decoders), `test/sigrok.py` (its
head) and `test/extra_decoders.sh`. The packaged decoder source,
`/usr/share/libsigrokdecode/decoders/tlc5620/pd.py`. The kit's `isa.md`
(pins, reset levels, simulator section, assembler syntax). No firmware,
host driver, `.s` or `.hex` file was opened.

Reading the test function to its decoder line also showed its list of
writes, its use of a clock divider, and its LOAD and LDAC pulse widths.
None of them is used here: the sheet's example, the cases, the host word
layout and every timing limit come from the TLC5620 datasheet (TI SLAS081)
and my own choices, and the sheet's clock and limits differ from that
test's.

## The host interface

One 16-bit word per write: bits 7..0 the code D7 to D0, bit 8 the range
(1 = x2), bits 10..9 the DAC (0 = A to 3 = D), bit 11 "pulse LDAC after
this write", bits 15..12 zero. The sheet's example: DAC B x2 0xA5 then DAC
C x1 0x3C with an update are 0x03A5 and 0x0C3C. These are the fields of the
DAC's command, which is payload (which DAC, which range, which code, and
when to update); the line coding (11 clock pulses, DATA set up and held
around each fall, the LOAD pulse, the LDAC pulse and all the intervals)
is the firmware's. The sheet says "The host sends only the words defined
above. All line coding, framing and timing must be done by the firmware."

Narrowing, stated in the sheet with its reason: only the 11-bit format
with LDAC-controlled updates; LDAC held low (LOAD-controlled update) and
the two-byte 8-clock format are not used.

## The decoder

sigrok's `tlc5620`, packaged with sigrok-cli 0.7.2
(`/usr/share/libsigrokdecode/decoders/tlc5620/`), as the repository's
own test uses it (no `extra=True`):
`-P tlc5620:clk=clk:data=data:load=load:ldac=ldac -A tlc5620`, default
reference 3.3 V. By default the judge removes `SIGROKDECODE_DIR` from the
environment so the packaged decoders are used; `TLC5620_DECODERS`, if set
and not empty, is passed as `SIGROKDECODE_DIR` instead. Nothing in the
decoder was changed.

## What the judge does

Eight fixed cases (one write of 0x00 to A, x1, no update; one write of
0xFF to D, x2, with update; the sheet's example; all four DACs then one
update; an update after every write; 0x55 and 0xAA both ways; one DAC
written 8 times; 16 writes) and eight seeded random ones (1 to 4 or 1 to
16 writes, any DAC, range, code, update about 40 percent of the time).
Runs of `-cycles` 2000 + 2000 per write. For each case:

- It builds the TX words itself, runs `RUN_DIR/pe_sim` on
  `RUN_DIR/tlc5620.s` with `RUN_DIR/run_args.txt` (one line, `-config`
  and `-mode` only, and P0 to P3 must be `-mode N=pp`; anything else is a
  setup failure).
- **Decoder check.** The printed register changes of P0 to P3, exactly as
  printed (start-up levels included), become a four-wire VCD at 10 MHz,
  one sample per cycle. The decoder's annotations must equal, in order and
  with nothing extra, for each write: `DAC select: DACx`, `Gain: xN`,
  `DAC value: V`, its eleven bits, `Falling edge on LOAD`,
  `Setting DACx register value to N.NNV`; and for each update:
  `Falling edge on LDAC`, `Updating voltages: DACA=... DACB=... DACC=...
  DACD=...` with the values the writes so far left (`?` for a DAC not yet
  written). So no `Command too short`, no `Setting DACx voltage` (which
  the decoder prints when LDAC is low at the LOAD fall), no extra update.
- **Waveform check**, for what the decoder does not hold to: CLK high at
  cycle 0 and driven low by cycle 100, that being the only CLK fall outside
  a write; CLK at most 1 MHz: any two falls (the start-up fall included)
  at least 10 cycles apart, and any two rises (the datasheet gives no high
  or low time, so none is checked); exactly 11 CLK
  falls per write (the decoder keeps only the last 11 bits before LOAD, so
  extra clocks pass it); at each CLK fall at cycle f, DATA at the bit's
  level in cycles f - 1 and f (50 ns setup and valid time, rounded up);
  LOAD falls at least 1 cycle after the 11th fall; LOAD and LDAC low at
  least 3 cycles (250 ns) and never low together; LDAC falls no earlier
  than LOAD's rise; the next write's first CLK rise no earlier than LOAD's
  rise; exactly one LDAC pulse after each write with bit 11 and none after
  the others, high again no later than the next write's first CLK rise;
  first write's first rise by cycle 1000; each write at most 1000 cycles
  from first CLK rise to its end (LOAD's rise, or LDAC's if it has one);
  at most 1000 cycles between writes; no CLK pulse after the last LOAD; CLK
  low, LOAD and LDAC high at the end.
- `RATE bytes=<DAC codes written, one per write> cycles=<first change of
  P0 to P3 to the last>` for the last passing case. The first change is
  the start-up fall of CLK.

### Adjustments to what the decoder is handed

None. The capture is the simulator's output as printed. One property of
the decoder is relied on and was measured: the start-up fall of CLK (from
the push-pull reset level, which the sheet requires by cycle 100) is a CLK
falling edge, so the decoder records one extra bit before the first write.
It keeps only the last 11 bits at a LOAD fall, as the real DAC does, so
the first write still decodes correctly; every passing ideal waveform in
the self-test shows it. Because of the same rule, a first write with only
10 clocks can decode correctly when its first bit equals DATA's level at
the start-up fall; the waveform check's count of exactly 11 falls catches
that (seen in the self-test's `ten_clocks` lines marked waveform only).

## What the judge does not check

- DATA away from CLK falls: the sheet lets it do anything there.
- P4 to P7, and their modes.
- What the firmware does with words outside the interface: never sent.
- A slow host: the simulator refills the FIFO at once.
- `run_args.txt` may hold configuration constants (`clkdiv`, `set_base`,
  `out_msb_first` and so on). That is the chip's hardware; read it with
  `notes.md` when hand-ins are compared.
- The judge runs `RUN_DIR/pe_sim`, whatever it is.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`).

- Interface and example: `tx_words` gives the sheet's 0x03A5 and 0x0C3C,
  the bits and decoder lines printed in the sheet equal the judge's, and
  the sheet holds the two required sentences and no em-dash.
- Waveforms: 620 verdicts on 5 seeds, all as expected. Six passing
  variants, each on all 16 cases of each seed (480 passes): the ideal,
  which meets every limit exactly (CLK at 1 MHz, high 5 and low 5, DATA changing in the
  cycle before the rise, LOAD 1 cycle after the 11th fall and 3 low, LDAC
  falling in LOAD's rise cycle and 3 low); CLK driven low at cycle 100;
  every slack limit at its edge (first write at cycle 1000, gaps of 1000,
  slow 80-cycle clock); DATA moving between falls; CLK high 1 and low 9,
  and high 9 and low 1 (1 MHz, no phase limit). 28 broken ones, each
  once per seed (140 fails, all caught): one data bit flipped, code least
  significant bit first, wrong DAC, DATA with no setup (decoder passes it,
  waveform catches), DATA with no hold, CLK falls 9 apart (high 4 low 5, and high 5 low 4), 12 clocks
  (decoder passes it), 10 clocks, LOAD low 2, LOAD in the 11th fall's
  cycle, CLK rising during LOAD, LDAC missing, LDAC extra, LDAC overlapping
  LOAD, LDAC low 2, LDAC rising after the next write's first CLK rise,
  LDAC held low through LOAD, CLK low only at cycle 101, first write at
  1001, a gap of 1001, a write of 1054 cycles, a stray LOAD pulse, a stray
  CLK pulse, CLK left high, a 1-cycle LDAC glitch, a write missing, a write
  repeated.
- RATE equals the generator's own span on every seed.
- Hand-in rules: 2 good `run_args.txt` accepted; 10 bad refused at setup
  (`-tx`, `-t`, `-cycles`, `-inputs`, `-stimulus`, ambiguous `-c`, two
  lines, a flag without value, P3 left an input, P1 open-drain).
- The real simulator: the kit's `pe_sim` with two programs that are not
  TLC5620 firmware (one loops and never writes a pin; one drives P0 low
  once and loops): all 16 cases of each fail cleanly, no RATE line.
- End to end: `accept.main` with a stand-in `pe_sim` that prints the ideal
  waveform for the words it is given: `ACCEPT PASS` with a RATE line.

## Is a solution feasible on one thread?

Not shown: no firmware was written. My view from `isa.md` is yes, easily.
The bus is a plain synchronous shift: `out` a bit to DATA, a clock pulse
by side-set or `set`, eleven times; then two short pulses. With
`out_msb_first` and the word laid out as the sheet fixes it, bits 10..0
are exactly A1, A0, RNG, D7..D0 in order, after the flag bit 11 is taken
out (or tested) first, so the 11 bits need no rearranging. Every limit is
a minimum of a few cycles at 10 MHz, and the maxima (1000 cycles) are far
away, so a `clkdiv` of a few and the delay field give a 10-cycle period.
The only branch is on bit 11, for the LDAC pulse. The one care point is
start-up: CLK must be driven low within 100 cycles of reset.
