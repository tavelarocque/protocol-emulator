# Hidden test: NXP LFAST with SIPI, sender

This folder is the examiner's side of round 2, Part B, for PREREG2's line
39, "NXP LFAST with SIPI: sender". The programmer gets only the kit
(`../../kits/lfast/`: `isa.md`, `pe_sim`, `TASK.md`) and never sees this
folder until the firmware is handed in. No firmware for the chip was
written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal LFAST/SIPI sender as a waveform generator, with named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the sheet's example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `decoder_limits.py` | measures which commands and tags the decoders read back, behind the one exclusion below |
| `README.md` | this file |

## The role, and what of the line is attempted

The line names one part, a sender, and that is attempted whole: the chip
sends SIPI request frames over LFAST, with everything both layers put on
the wire (sync pattern, LFAST header, SIPI header, address, data, CRC-16,
sleep bit). Nothing of the line is left out. The README's protocol table
gives "sender, 5 Mbit/s at 50 MHz" and the decoders "sigrok's newer LFAST
and SIPI decoders"; the repository's chip-level test (`test_lfast_sipi` in
`test/test.py`, read only for its decoder call) judges with
`lfast:data=data,sipi` and `extra=True`, its `data` channel being the
chip's pin P0. So: core clock 50 MHz (one cycle 20 ns), 5 Mbit/s (10
cycles a bit), P0 push-pull, the line idle low, one thread.

The decoders are sigrok's own `lfast` and `sipi` from libsigrokdecode at
`71f45144`, in the folder `test/extra_decoders.sh` builds, used unchanged
with `SIGROKDECODE_DIR` set to it inside `accept.py`. The folder is named by
the environment variable `LFAST_DECODERS`, whose default is this
workspace's `flexB/decoders_extra`.

## The host interface

Per SIPI frame, a command word (bits 4..0 command code, 7..5 tag, 9..8
channel, 15..10 zero), then two address words for a read, two address and
two data words for a write, sixteen data words for a streaming write,
nothing for a trigger or a JTAG ID request. The sheet's example, a write
and a JTAG ID request, is the six words 0x02A6, 0x0003, 0x4A5C, 0x1357,
0x9BDF, 0x0312. The sheet says "The host sends only the words defined
above. All line coding, framing and timing must be done by the firmware."
Nothing in the words says how long a frame is: the firmware must work out
the frame's length, and so the LFAST header, from the command, place the
channel in the SIPI header with its reserved zeros, and make the sync
pattern, the CRC-16/CCITT-FALSE over the SIPI frame, the sleep bit and the
gaps. This interface was designed from the specification for this test; the
repository's host driver was not read.

## What the judge does

Six fixed cases (the sheet's example; a read with every field zero; a
write with every field ones; reads and writes of every width; trigger,
JTAG ID and two streaming writes; six JTAG ID requests back to back) and
eight seeded random ones (1 to 6 frames, any of the nine commands, random
tag, channel, address and data). Runs of `-cycles` 5000 plus, per frame, its
length and 2000, as the sheet says. For each case:

- It builds the TX words itself from the interface and runs
  `RUN_DIR/pe_sim` on `RUN_DIR/lfast.s` with `RUN_DIR/run_args.txt` (one
  line, `-config` and `-mode` only, and it must make P0 push-pull with one
  `-mode 0=pp`; anything else is a setup failure).
- **Waveform check**, from P0's printed changes: P0 driven low by cycle
  100; the first frame's first rise between cycle 200 and 5000; for each
  frame in turn, its first change a rise, its first bit exactly 10 cycles,
  every change within +-1 cycle of its ideal place counted from that rise,
  and exactly the ideal number of changes (the ideal is computed from the
  frame's bits, so this checks every bit of every field, the sleep bit and
  the return to low); gaps of 200 to 2000 cycles from the end of a frame's
  sleep bit to the next first rise; no stray change before, between or
  after the frames; P0 low at the end.
- **Decoder check.** P0's changes become a VCD at 50 MHz and
  `sigrok-cli -P lfast:data=P0,sipi -A lfast=sync:header_pl_size:header_ch_type:header_cts:payload:ctrl_data:sleep:warning,sipi`
  reads it. Every annotation of both decoders but the per-bit row is
  compared with the wanted list, frame after frame: from `lfast` "Sync OK",
  the payload size, "Data Channel A", CTS "0", every payload byte in hex,
  "No LVDS sleep mode request"; from `sipi` the tag, the command's name,
  the channel, the address and data bytes and "CRC OK". Anything else (a
  warning, a wrong sync value, "Bit time too short", a CRC mismatch, an
  extra or missing frame) fails. The wanted bytes come from the judge's own
  bit-by-bit CRC; the decoder checks the CRC again with Python's
  `crc_hqx`.
- `RATE bytes=<payload bytes> cycles=<P0's first change to its last>` for
  the last passing case. The payload bytes are what the host's words carry:
  each SIPI header's 2 bytes plus its address and data bytes, not the CRC.
  As in round 1, the first change counted is the fall from the reset level
  (cycle 1 or so), so the span includes the wait before the first frame
  and every gap.

### The one adjustment to what the decoder is shown

A push-pull pin is high from reset until the firmware first writes it
(`isa.md`), so every hand-in's P0 starts high and falls within 100 cycles.
The `lfast` decoder takes the first edge it sees as a frame's start and
learns the bit time from the next one; shown that reset fall, it measured
a "bit" of hundreds of samples and lost every frame of an ideal run
("Bit time too short", "Wrong Sync Value"), checked here before the judge
was written. So in the copy handed to the decoder (`accept.for_decoder`),
P0 is shown low from cycle 0 up to its first change, and from there exactly
as printed. That is the level the line has on the chip when the host
follows `isa.md`'s advice and makes the pin push-pull only after the
firmware has driven it low. The waveform check, which reads the capture as
printed, holds the start-up high to 100 cycles and requires the line low
from then until the first frame. Nothing else is changed.

### The one exclusion from the cases, measured here

The `lfast` decoder waits for the end of the LFAST header with a timeout of
9.4 bit times after each edge. Every LFAST header here ends in 1000, so
when the SIPI frame begins with seven or more zero bits, the run of equal
bits after the header's last 1 is ten bits or more, the timeout fires
inside the header and the decoder drops the frame. That happens for
exactly two of the nine commands and only with tag 0: "Read byte" (0x00)
and "Read 2 bytes" (0x01). `decoder_limits.py` sends three random frames
of every command with every tag, ideal and with +-1 cycle jitter, and the
decoder loses those two pairs and no other ("DECODER LIMITS AS
accept.decodable SAYS"). The frames are valid LFAST and SIPI, so the judge
does not count them against a hand-in: it never sends them
(`accept.decodable`), and the task sheet says so, with the reason, before
any programmer starts.

## What the judge does not check

- Anything between changes: the simulator prints every change, a pulse
  shorter than a cycle cannot exist, and the levels follow from the
  changes.
- Pins other than P0: the sheet uses P0 alone and the judge reads only its
  bit of the output register.
- What the firmware does with words that break the interface, or with the
  two excluded command and tag pairs: the judge never sends them.
- The judge runs `RUN_DIR/pe_sim`, whatever it is. Whoever runs it must put
  the simulator into the run folder themselves.
- `run_args.txt` may hold configuration constants (`clkdiv`, `crc_poly`,
  `crc_init`, `out_msb_first` and so on). That is the chip's hardware, not
  the instruction set; read the configuration line with `notes.md` when
  hand-ins are compared.
- A slow host is never provoked: the simulator refills the FIFO at once.
- LFAST's real electrical layer (an LVDS pair, its common mode, the
  320 Mbit/s mode) and the start-up handshake are out of scope, as the
  sheet says.

## Validation

    python3 -B selftest.py 1 2 3 7 11
    python3 -B decoder_limits.py 3

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`), and
`DECODER LIMITS AS accept.decodable SAYS`.

- Interface and example: `tx_words` gives exactly the six words the sheet
  prints; a streaming write is 17 words and a read 3; the judge's bit-loop
  CRC gives the sheet's check value 0x29B1, as `crc_hqx` does; the sheet's
  SIPI bytes and CRCs (0xDC7F, 0x18D8), its 57 bits for the JTAG ID frame
  and its 28 changes equal the judge's ideal and the generator's (computed
  differently); every command's LFAST header is the sheet's.
- Waveforms: 34 waveforms on 5 seeds, 170 verdicts, all as expected. The 7
  that must pass do: the ideal; every change after the first bit 1 cycle
  off, alternately early and late (the limit); gaps of exactly 200 and 2000;
  first frame at cycle 200 and at 5000; P0 driven low at cycle 100. The 27
  broken ones all fail: one data bit flipped after the CRC was made, the
  CRC from 0 (XMODEM), the CRC bytes swapped, the CRC over the LFAST header
  too, bytes least significant bit first, the line inverted, sync 0xA84A,
  a wrong payload size code, channel type 0101, CTS 1, sleep bit 1, the
  SIPI channel unshifted, one change 2 cycles late, one 2 early, every
  first bit 11 cycles, bits of 11 cycles, gaps of 199 and 2001, first frame
  at 199 and at 5001, P0 low only at cycle 101, P0 left high until just
  before the first frame, a stray pulse after the last frame, a one-cycle
  glitch in a gap, the last CRC missing, a frame missing, a frame repeated.
  The decoder check alone catches every coding fault; the pure timing
  faults (2 cycles late or early, 11-cycle bits, gaps, start, the reset
  level) only the waveform check catches, as intended. The 11-cycle first
  bit is within +-1 cycle of its place, so only the "exactly 10" rule and
  the decoder catch it.
- RATE: for the ideal waveform the line equals the figure from the
  generator's own changes on every seed (seed 1: `RATE bytes=26
  cycles=4879`).
- Hand-in rules: fourteen `run_args.txt` files; the three good ones are
  accepted, the eleven bad ones (no `-mode 0=pp`, `0=od`, P0 set twice,
  `-tx`, `-t`, `-cycles`, `-inputs`, `-stimulus`, an ambiguous `-c`, two
  lines, a flag with no value) are setup failures.
- The real simulator: the kit's `pe_sim` with two programs that are not
  LFAST firmware (one loops and never writes P0; one drives P0 low once and
  loops). The simulator accepted the command line and the word files, and
  all 14 cases of each failed cleanly, with no RATE line.

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes, with care
but not at the limit. A bit is 10 cycles, so a thread at full speed has up
to 10 instructions a bit and the delay field or `clkdiv` can make every
bit exactly 10 cycles. The payload goes out one `out pins, 1` a bit with
`out_msb_first` and `autopull`, which also feeds the CRC register one bit
an instruction; CRC-16/CCITT-FALSE is the register's documented
MSB-first case (the polynomial reversed, 0x8408, from 0xFFFF), and a write
of `crc` restarts it, so the sync pattern, the LFAST header and any `out`
used to take the command word apart can be kept out of it. The CRC reads
back bit-reversed with its first bit in bit 0, and `isa.md`'s 16-step
reversal loop is too slow to fit between two bits, so the programmer has
to send it another way, for example from the ISR, one `mov pins` and one
`in null, 1` a bit. The real work is in the frame's head: deciding from
three bits of the command which of four lengths and LFAST headers to use,
placing the channel with its reserved zeros in the SIPI header's second
byte while every one of those bits still passes through the CRC, and doing
it with X, Y, the ISR and the OSR alone, inside the 10-cycle bits, with
every path equal in length. The README's table lists the repository's own
firmware at 33 instructions; its interface was not read, so how much of
that work its host does is not known here.
