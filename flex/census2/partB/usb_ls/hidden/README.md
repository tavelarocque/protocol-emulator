# Hidden test: low-speed USB host

This folder is the examiner's side of round 2, Part B, line 8 of PREREG2's
list, "USB, low speed: host" (census folder name `usb_ls`). The programmer
gets only the kit (`../../kits/usb_ls/`: `isa.md`, `pe_sim`, `TASK.md`) and
never sees this folder until the firmware is handed in. No firmware for the
chip was written for this test, not even as a check.

| File | What it is |
|---|---|
| `accept.py` | the judge. `accept.py RUN_DIR [seed]`, exit status 0 only on a full pass, last line `ACCEPT PASS` or `ACCEPT FAIL` |
| `ideal_wave.py` | an ideal low-speed host as the simulator's output (pin changes and rx words), with 41 named faults. Not chip firmware |
| `selftest.py` | checks the judge: the interface, the encoders, the sheet's example, every waveform, the RATE line, the hand-in rules, the real simulator |
| `selftest_output.txt` | its output on seeds 1, 2, 3, 7 and 11 |
| `README.md` | this file |

## What was read in the repository

Only what the brief allows, from `origin/demo`: `flex/PREREG2.md`,
`flex/PREREG.md`, `flex/RESULTS.md`, `flex/RESULTS2.md`, the templates'
task sheets, hidden READMEs and judges (`flex/census/ook/`,
`flex/census/dcf77/`, `flex/census/lpc/hidden/`, `flex/census2/c2/`; no
`.s` file in them was opened), the README's protocol table and its notes on
clocks, the USB tests in `test/test.py` (to find the decoders),
`test/sigrok.py` and `test/extra_decoders.sh`. Nothing under `examples/`,
`host/`, `bin/`, `hw/`, `src/`, `model/` or `fpga/`.

From the README: role "host", 49 instructions, checked against
usbhostslave's device core and "sigrok's USB decoders"; "USB runs at
12 MHz". No pins are given, so the pins are this sheet's own. From
`test/test.py`: the decoders are the packaged ones (no `extra=True`), run as
the stack `usb_signalling:dp=dp:dm=dm:signalling=low-speed,usb_packet` and
the same with `,usb_request`. In reading the test's lines for that, the
names of the host driver's helpers passed by (a token builder, a data
packet builder, a CRC16 helper among the driver's planted bugs), which
suggests the repository's host driver builds the packets and their CRCs.
Nothing of that was used: the sheet's host words carry payload only, so this
task asks the firmware for more than the repository's firmware may do, and
a comparison of program lengths should say so.

## Role: host, which is "both"

A USB host sends tokens, data packets and handshakes and reads the device's
handshakes and data packets, on one half-duplex bus. One thread does it all
honestly: transmit and receive never overlap. Nothing of the line is left
out. The device is scripted with `-stimulus`, so the sheet fixes when the
chip sends and the script lines up.

## Clock, pins, the bus

- Core clock 12 MHz (the README's figure for its USB test), one cycle
  83.33 ns, so one low-speed bit (1.5 Mbit/s) is exactly 8 cycles.
- The chip talks to D+ and D- through a USB 1.1 transceiver with separate
  single-ended inputs and outputs (VPO, VMO, OE#, VP, VM), the usual way a
  logic device drives USB. P0 = VPO, P1 = VMO, P2 = OE#, all push-pull and
  required; P3 = VP, P4 = VM, required inputs. A chip pin can be push-pull,
  open-drain or input but cannot switch at run time, and a USB host must
  both drive D+ high and let go of it, so two bare pins cannot be a USB
  port on this chip: the transceiver is the honest wiring, and the reset
  level of the outputs (all 1) is OE# off, an idle bus.
- The judge works out the bus every cycle: where OE# is low, D+ and D- are
  VPO and VMO; where it is high, they are the device's levels (J when it is
  not sending: the pull-up). VP and VM in the stimulus show only the device
  and the idle J; the sheet says they do not echo the chip's own packets.

## The protocol facts, and their sources

From the USB 2.0 specification, chapters 7 and 8 (low-speed signalling,
packets, CRCs) and the decoders' own tables: LSB first; SYNC 00000001;
PIDs with their complement nibble (OUT 0xE1, IN 0x69, SETUP 0x2D, DATA0
0xC3, DATA1 0x4B, ACK 0xD2, NAK 0x5A, STALL 0x1E); token ADDR 7, ENDP 4,
CRC5 x^5+x^2+1 preset ones, complement sent; data 0 to 8 bytes at low
speed, CRC16 x^16+x^15+x^2+1 the same way; bit stuffing after six 1s,
counted from the SYNC's last 1, even before the EOP; NRZI from J;
low-speed J = D- high. Timing: a host's (downstream) low-speed source
jitter is 25 ns to the next transition, under one 83 ns cycle, so the
chip's transitions inside a packet must be exact; the low-speed EOP at the
source is 1.25 to 1.50 us of SE0 (15 to 18 cycles) then J for a bit time;
a low-speed device's bit rate is 1.5 Mbit/s within 1.5%; inter-packet
delay at least 2 bit times, a response within 6.5 bit times.

## The schedule (what the sheet fixes so the script lines up)

- Transaction 0's token: first transition at cycle 3000, +-2. Every later
  token: 1500 cycles after the cycle in which the device's last SE0 of the
  transaction before ends on the bus, +-2. (A first version put every
  token at the absolute cycle 3000 (k + 1); the review before any attempt
  found that, after a reply of random start and drifting length, the chip
  would have to measure the device's packet with no timer to land on it,
  and asked for this anchor, which the chip can count from: the bus goes
  from SE0 to J.) A SETUP's or OUT's data packet: 32 cycles after the token's ideal SE0 end
  (place + 8n + 16), +-2. Inside a packet, exact.
- OE#: one low window per packet of the chip; falls 1 to 16 cycles before
  the first transition with J on VPO/VMO; rises 8 to 12 cycles after the
  SE0 ends; never low while the device drives (from its first transition
  to 9 cycles after its SE0 ends); high at the end.
- The device answers 20 to 50 cycles after the ideal SE0 end of the chip's
  last packet in the transaction (random per transaction), its bit time
  7.88 to 8.12 cycles for the whole run (random per run; the fixed cases
  include both extremes), edges rounded to the nearest cycle, EOP of two of
  its bits, then J for one.
- After a DATA packet from the device, the chip's ACK: first transition 16
  to 52 cycles after the device's SE0 ends; OE# not before 9 cycles after.
- Run length N = the device's last SE0 end + 1500, where another token
  would go.

Narrowings, each stated with its reason in the sheet: no SOF, keep-alive,
bus reset or hub (the host controller's frame timer, not its packet
engine; runs are short and never idle 3 ms); the device always answers
with good CRCs, so no time-outs or retries; the reply delay of 20 to 50
cycles, inside USB's 2 to 6.5 bit times, so the bus always has two idle bit
times between packets given the chip's +-2 and its EOP of up to 18 cycles;
SETUP only to endpoint 0. The 32-cycle data gap and the 1500-cycle gap
before each later token are the test's schedule, not limits of USB.

## The host interface

- SETUP: 0x1000 + (ENDP << 7) + ADDR, then 8 byte words.
- OUT: 0x2000 + (T << 11) + (ENDP << 7) + ADDR (T 1 for DATA1), then n
  (0 to 8), then n byte words.
- IN: 0x3000 + (ENDP << 7) + ADDR.
- RX: for every packet the device sends, its PID's four type bits (ACK
  0x0002, NAK 0x000A, STALL 0x000E, DATA0 0x0003, DATA1 0x000B); after a
  DATA PID, 0x0100 + byte for each data byte, not the CRC. Nothing else.

The sheet says "The host sends only the words defined above. All line
coding, framing and timing must be done by the firmware." The words carry
no PID byte, no check bits, no CRC, no stuffing, no line level and no time:
the firmware makes the PIDs from the command, both CRCs, the stuffing,
NRZI, EOPs, OE# and the schedule, and decodes the device's packets itself,
taking out stuff bits and the CRC.

## What the judge does

Eight fixed cases (the sheet's example; a GET_DESCRIPTOR control read of
18 bytes with a NAK; a control write NAKed once; interrupt IN with NAK,
DATA0, DATA1, STALL; interrupt OUT with ACK, NAK, ACK, STALL and an empty
packet; bit stuffing everywhere, ADDR 127, ENDP 15, 0xFF bytes; a device
1.5% slow; one 1.5% fast) and eight seeded random runs (1 to 4 or 5 to 12
transactions, then completing the last transfer, so up to 19), mixing
control reads and writes with NAKs, interrupt INs and OUTs with NAK and
STALL, random addresses, endpoints, bytes, delays and device clock. For
each case:

- **The stimulus first.** The judge's own ideal host plus the scripted
  device must pass every check below; a failure there is a `judge:` fault.
- It builds the TX words and the stimulus from the interface, runs
  `RUN_DIR/pe_sim` on `RUN_DIR/usb_ls.s` with `RUN_DIR/run_args.txt` (one
  line, `-config` and `-mode` only, P0 to P2 pp and P3, P4 inputs required;
  anything else is a setup failure).
- **Waveform check** on the real bus: the OE# windows, one per packet of
  the chip, none overlapping the device's; each packet's first transition
  at its place +-2 (or the ACK inside its window); OE# lead 1 to 16 with J
  driven; then every transition exactly as the stuffed NRZI bits want on
  the 8-cycle grid, the SE0 exactly at 8n, 15 to 18 cycles of it, J after,
  no stray change, OE# 8 to 12 after; OE# high at the end.
- **Decoder check.** D+ and D- become a sigrok session file at exactly
  12 MHz, one sample per cycle (a VCD cannot say 12 MHz: its time unit
  would be 83 ns). `sigrok-cli -P usb_signalling:dp=dp:dm=dm:signalling=low-speed,usb_packet,usb_request`
  reads it, packaged decoders, no `SIGROKDECODE_DIR` (the variable
  `USB_LS_DECODERS`, if set, names another folder). usb_signalling may
  report no SE1, error, keep-alive or reset; usb_packet no SYNC, CRC5 or
  CRC16 error, and its packets (`SETUP ADDR 0 EP 0`, `DATA0 [ 00 05 ... ]`,
  `ACK`, ...) must be exactly the wanted ones in order; usb_request no
  error, and its requests (`SETUP in: [ setup ][ data ] : ACK`,
  `SETUP out: ...`, `BULK in: [ .. ] : ACK`, `BULK in: [ ] : STALL`, ...;
  the decoder calls interrupt transfers BULK) exactly the wanted ones.
- **RX check.** The rx words exactly as the sheet says, in order.
- `RATE bytes=<payload bytes> cycles=<first to last change of P0 to P2>`
  for the last passing case. Payload bytes: setup bytes, OUT data and IN
  data. The span includes every slot's idle time.

### The decoder adjustment

sigrok 0.7.2's `usb_signalling` follows a sender's clock only a little at
each transition (0.1% of its bit width and 1% of a bit of phase per 0 bit)
and not at all through runs of 1s. Measured here before the judge was
written (`selftest` style, one IN of 8 bytes, four data patterns): a device
fast by up to 1.5% decodes; a device slow by 0.8% or more loses the 0xFF
pattern (long stuffed runs) and reports a bit stuff error and a CRC16
error. USB allows a low-speed device 1.5% either way, and the sheet asks the
firmware to follow it. So the judge adjusts what it hands the decoder, and
only that: in the decoder's copy, each of the device's packets is shown at
exactly 8 cycles a bit, the same bits from the same first transition, and
everything after it is moved by the difference in length (at most about 14
cycles), so every gap before and after each packet stays as it was. The
chip's packets are passed as they are, and their timing is checked on the
real bus. The device's real drifting edges are in the stimulus the chip
reads, and they are built by the judge from the same bits. The adjustment
was in the judge before any programmer started; with an exact device clock
it changes nothing.

## What the judge does not check

- What VPO and VMO do while OE# is high: the transceiver ignores them.
- When the rx words are pushed: only their order.
- Whether the chip checks the device's CRC16 or PID check bits: the device
  is always right, so a firmware that ignores them passes. A busy or silent
  device, time-outs and retries are never exercised.
- How the chip samples VP and VM, as long as it gets every packet right.
- What the firmware does with words that break the interface: never sent.
- The levels the chip writes to P3 to P7 (inputs, they drive nothing).
- The judge runs `RUN_DIR/pe_sim`, whatever it is.
- `run_args.txt` may hold configuration constants (`clkdiv`, bases,
  `crc_poly`, shift directions and so on). That is the chip's hardware, not
  the instruction set; read it with `notes.md` when hand-ins are compared.

## Validation

    python3 -B selftest.py 1 2 3 7 11

Result: `SELFTEST PASS`, nothing wrong (`selftest_output.txt`).

- Interface: `tx_words` and `rx_words` give the words printed in the
  sheet's examples (the SET_ADDRESS SETUP, the OUT to ADDR 5, ENDP 2, the
  IN from ADDR 5, ENDP 1 with DATA0 and with NAK), and the sheet contains
  them, the PID bytes, the PID words and the payload-only sentence.
- Encoders: accept.py's CRC5 and CRC16 (a reflected loop) equal
  ideal_wave.py's textbook register on 2000 random inputs each; the sheet's
  CRC5 examples (ADDR 0/ENDP 0, 42/1, 5/2), CRC16 examples (no bytes; 0x12,
  0x34), the ADDR 127 token raw and on the line, and the ACK on the bus are
  what both compute; a stuff bit is inserted right before the EOP.
- Example: the sheet's table (3000, 3256, 3304, 4072, 4118, 4246, 4262,
  4271, 5762, 6018, 6074, 6330, 6346, 6355, 6362, 6398), N = 7846 and the
  stimulus lines equal the judge's schedule and stimulus.
- The judge's own ideal bus passes all 16 cases of seed 1, and, checked
  separately, all 304 random runs of seeds 2 to 39.
- Waveforms, on 5 seeds, 5 runs a seed (a run made for the faults, the
  stuffing case, both clock extremes, one random case): 250 verdicts on
  10 passing variants each (the ideal; every scheduled packet 2 early; 2 late; the ACK
  16 after the device's SE0 with OE# exactly 9 after it; the ACK at 52;
  OE# 1 before; 16 before; SE0 15 with OE# 8 after; SE0 18 with OE# 12
  after and 2 late; rx words all at the end) all pass. The 41 faults all
  fail on every seed: a data bit flipped, a line bit flipped, CRC16 or CRC5
  not inverted, no stuffing, stuffing after seven, bytes MSB first, SETUP
  sent as DATA1, a wrong address, a SYNC of seven bits, one transition a
  cycle late, one a cycle early, a token 3 late, 3 early, the token after a reply 3 late and 3
  early, a data packet 3
  late, bits of 9 cycles, SE0 of 14 and of 19, OE# 17 before and 0
  before, OE# 13 and 7 after, OE# low through the device's reply, OE#
  held low from token to data, the ACK 15 and 53 after, no ACK, an ACK
  after a NAK, VPO and VMO changing a cycle apart, SE1 driven, OE# low at
  the end, a stray packet in a gap, an rx byte wrong, the CRC pushed, a PID
  word missing, an extra word, the device's bits read one late, the 0x100
  flag missing, an IN token sent as OUT. Coding faults are caught by the
  decoders and the waveform check, timing faults by the waveform check,
  reading faults by the rx check (`selftest_output.txt` lists which).
- RATE: for the ideal, the judge's span equals the generator's on every
  run.
- Hand-in rules: 3 good `run_args.txt` lines accepted; 12 bad ones refused
  (P2 missing, P2 od, P0 od, P3 pp, P4 od, `-tx`, `-stimulus`, `-cycles`,
  `-inputs`, a flag with no value, `-t`, an ambiguous `-c`).
- The real simulator: the kit's `pe_sim` with two programs that are not USB
  firmware (one loops and writes no pin; one drives OE# low once and loops)
  through `accept.py` itself: the simulator took the command line, word
  and stimulus files, all 16 cases of each failed cleanly, no RATE line.

## Is a solution feasible on one thread of the documented chip?

Not shown: no firmware was written. My view from `isa.md` is yes, but this
is likely one of the hardest sheets of Part B, for three reasons. Transmit
is comfortable: 8 cycles a bit, side-set or `set pins` for the two data
lines and OE#, the line state kept in the flow of control, Y counting 1s
for stuffing, and the CRC register giving USB's CRC16 directly (its
document names 0xA001). The first hard part is that a thread has one CRC
polynomial, fixed by the host, while USB needs CRC5 for tokens and CRC16
for data: one of them has to be made in software, with no exclusive-or
instruction. The 11 token bits and the 1290 or more idle cycles before each
token make a software CRC5 possible (by branching on bits, or by deriving
the five parities), but it costs words and registers. The second is
receiving at 8 cycles a bit from a device up to 1.5% off: the firmware has
to re-time itself on the device's transitions (timed waits, whose single
time-out vector must serve both line states), decode NRZI, drop stuff bits,
find the EOP (SE0 needs both VP and VM), push the PID and the bytes, and
hold back the last two bytes because they are the CRC, all with X, Y, the
ISR and the OSR. The third is fitting all of it, likely over two or three
pages. None of it needs a feature the document does not describe.
