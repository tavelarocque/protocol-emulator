# Flexibility census, round 3: rules set before it runs

This file is committed and pushed before any round-3 protocol is attempted
and before its order is drawn. It follows the rules of rounds 1 and 2
([`PREREG.md`](PREREG.md), [`PREREG2.md`](PREREG2.md)) except where it says
otherwise, and its results go in `flex/RESULTS3.md`, failures included.

## Why a third round

Three gaps in the first two rounds, each found by reading their results:

- **Receiving.** Of the 47 blind hand-ins, 26 only transmit, 19 also read
  the line and 2 only receive. Round 2's kit could not configure the bit
  sampler, which `isa.md` documents for receiving.
- **Five catalogue protocols were never written blind.** Round 2's rule
  left out protocols the repository already ran, and nine of the newer
  sigrok decoders had been given firmware two days before round 2's rules
  were pushed ([`RESULTS2.md`](RESULTS2.md), "Part A's list"). Four of the
  nine were later drawn for round 2's Part B; five never were.
- **One model family.** Every programmer in rounds 1 and 2 ran on the
  same AI model family as the assistant that wrote the chip and its
  documents. A programmer from another family tests the documents without
  that shared background.

Round 3 has two parts, one for each of the first two gaps, and the third is
answered by who the programmers are.

## Part A: the five never written blind

All five are attempted, so there is no draw. Each is attempted in the role
the README's protocol table gives it, judged by the decoder that judges the
repository's own test:

1. Compact JTAG (IEEE 1149.7): probe, OScan1 (`cjtag`)
2. SAE J1850 VPW: transmitter, 10.4 kbit/s (`sae_j1850_vpw`)
3. Sony SIRC infrared: transmitter, with carrier (`ir_sirc`)
4. SLE 4442 memory card: reader (`sle44xx`)
5. TI SDQ: controller reading a BQ2022A's ROM and memory (`sdq`)

As in round 2's Part B, the examiner writes the task sheet and hidden test
from the protocol's public specification and the decoder, may read the
repository's chip-level test for that protocol, and does not read or copy
its firmware, test stimulus or host driver. The blind program's length is
reported beside the repository firmware's.

## Part B: receivers

The population is the 20 receiving roles below. In each, the chip reads a
line or lines driven by something else and hands the host what it decoded;
it drives a pin only where the protocol requires an answer (an acknowledge,
a clock the receiver supplies). Each line names the decoder that judges it.

1. UART: receiver, 8N1, rate set by the host, the sender's clock up to 3% off (`uart`)
2. SPI: device, mode 0, receiving each byte and replying with the host's next word (`spi`)
3. I2S: receiver, 16-bit stereo, clocked by the sender (`i2s`)
4. TDM audio: receiver, the host choosing the slot count (`tdm_audio`)
5. NEC infrared: receiver of the demodulated signal, the remote up to 15% fast or slow (`ir_nec`)
6. RC-5 infrared: receiver of the demodulated signal (`ir_rc5`)
7. RC-6 infrared: receiver of the demodulated signal, mode 0 (`ir_rc6`)
8. Sony SIRC infrared: receiver of the demodulated signal, 12, 15 and 20 bits (`ir_sirc`)
9. DALI: receiver of forward frames (`dali`)
10. CAN: a receiver that removes stuff bits, checks the CRC and acknowledges (`can`)
11. USB Power Delivery: receiver of BMC packets, checking the CRC (`usb_power_delivery`)
12. S/PDIF: receiver of biphase-mark audio frames (`spdif`)
13. Miller code: receiver (`miller`)
14. EM4100: reader of a tag's Manchester stream, checking the parities (`em4100`)
15. PS/2: host receiving a keyboard's scan codes (`ps2`)
16. Wiegand: receiver, 26 and 34 bits (`wiegand`)
17. DMX512: receiver, the break, the start code and the slots (`dmx512`)
18. SAE J1850 VPW: receiver (`sae_j1850_vpw`)
19. Digital caliper data port: reader (`caliper`)
20. 1-Wire: a slave answering a ROM search and a read (`onewire_link`)

Ten are drawn. The draw uses the randomness of the first round of drand's
default mainnet chain published at or after 2026-12-14 00:00 UTC. The 20
lines above, each exactly as written after its number, are sorted by the
SHA-256 of that value in hex, a colon, and the line; the first 10 are
attempted, in that order.

**How a receiver is judged.** A decoder cannot judge a receiver by reading
its output, so the hidden test turns round 1's method around. Each case's
stimulus is a waveform the examiner generates, varied inside the limits
the protocol's specification allows (bit rate, edge timing, pulse widths),
and the outside decoder must read that waveform as the content the case
intends; a case whose waveform the decoder reads otherwise is a fault in
the test, not in the hand-in. The chip's words to the host must then carry
exactly that content, in the format the task sheet sets. Where the
protocol has a check (a parity, a CRC), at least one case damages it, and
the sheet says what the chip reports then. Where the chip must answer on
the wire (CAN's acknowledge, the 1-Wire slave, the SPI reply), the decoder
also reads the answer. Before any firmware exists, the examiner shows the
test passing an ideal receiver written in Python and failing at least two
broken ones, as in rounds 1 and 2.

The task sheet does not say how to receive: the bit sampler, timed waits
and polling are all open to the programmer.

## Who writes what

As in rounds 1 and 2, every examiner, the reviewer and every programmer is
a fresh AI session, and no one writes firmware for a protocol before its
programmer hands in.

- **Examiners and reviewer:** Anthropic's Claude, as in rounds 1 and 2,
  under round 2's briefs with the changes this file makes. One reviewer
  reads every task sheet and hidden test before any programmer starts.
- **Programmers:** Google's Gemini (Gemini 4 Neon, through Antigravity),
  one at a time. This is the change that answers the third gap. Each gets
  round 2's programmer brief ([`census2/PROGRAMMER.md`](census2/PROGRAMMER.md))
  word for word, with its own folder.

## What is frozen

The chip is v2.4. The kit is `docs/isa.md` and `pe_sim` at the commit this
file is pushed in: `pe_sim run` now takes `-sampler`, which round 2's kit
lacked. Nothing in the kit changes after the first round-3 attempt. If a
fault is found in the kit during round 3, it is reported and fixed only
after round 3 ends. Every hidden test accepts every option of the kit's
`pe_sim run` in the hand-in's arguments; round 1's tests, written before
`-sampler` existed, would reject it.

Each kit folder lives outside the repository, holds only `TASK.md`,
`isa.md` and `pe_sim`, and is registered as its own project in the agent
environment, so each programmer's session opens with its kit as the whole
workspace rather than in the repository. That is still not a sandbox: the
programmer could name a path outside it. Each programmer's notes record
what it read and ran, and every transcript is audited for paths outside
the folder, as in round 2.

## The pilot

Before this file was pushed, one Gemini programmer was given round 1's
DCF77 task sheet, unchanged, in a kit built as above, to check that the
brief, the kit and the separate workspace work with Gemini. It handed in
a 16-instruction program after 12 simulator runs, about six minutes, and
passed round 1's hidden test on all five of its seeds; its transcript
names no path outside the kit. The pilot is in
[`census3/pilot-dcf77/`](census3/pilot-dcf77/) and is not counted.

## What counts

As in rounds 1 and 2: a protocol passes if the first and only hand-in
passes the hidden test on the full chip. An attempt stopped from outside
before any hand-in does not count and is run again with a new programmer,
and is reported.

## Prediction

Written before the draw:

- Part A: 4 or 5 of the 5 pass. These protocols are known to fit the chip.
  Likeliest to fail: Compact JTAG's OScan1, which scans three bits for
  every TCK of the wrapped JTAG.
- Part B: 6 to 9 of the 10 pass. Likeliest to fail, if drawn: CAN
  (destuffing, the CRC and the acknowledge in time), USB Power Delivery
  (BMC, 4b5b and a 32-bit CRC) and S/PDIF (biphase mark at audio rates).

## What this cannot show

Everything in rounds 1 and 2 holds: the programmers are AI agents, not
people; everything runs on the reference model, not hardware. A change of
model family is not independence: Gemini may know the RP2040's PIO, these
protocols and their public implementations, as Claude does. Part A's five
and several of Part B's receivers are protocols the repository already
runs, so, as in round 2's Part B, they test the documents and the
programmer, not whether the protocol fits the chip. The examiners and
reviewer are of the same family as the assistant that wrote the chip.
