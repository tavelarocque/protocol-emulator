# Flexibility census, round 3: results

The rules for round 3 were fixed in [`PREREG3.md`](PREREG3.md) and pushed before any round-3 protocol was attempted. This file reports what happened under those rules, failures included, and every place where the run did not follow them exactly. The evidence is in [`census3/`](census3/): the examiner and reviewer briefs, the kit hashes, and for each part ([`census3/A/`](census3/A/), [`census3/B/`](census3/B/)) every task sheet, every hidden test, the review made before any attempt, every hand-in with its programmer's own notes, and the organiser's judging log ([`census3/A/A-log.md`](census3/A/A-log.md), [`census3/B/B-log.md`](census3/B/B-log.md)).

Both parts are complete. **Part A: 5 of 5 passed. Part B: 10 of 10 passed**, against a prediction of 6 to 9.

## Part A in one paragraph

Part A attempted the five catalogue protocols that no blind programmer had written in rounds 1 or 2: Compact JTAG (cJTAG), SAE J1850 VPW, Sony SIRC infrared, the SLE 4442 smart card and Apple's SDQ. There was no draw. The repository runs all five with firmware and tests written with full access to the project. Each examiner wrote a task sheet and a hidden test from public sources and the outside decoder that judges the protocol. Each programmer was Google's Gemini (Gemini 4 Neon, through Antigravity), a model from a different company than the assistant that wrote the chip and its documents. It got nothing but the task sheet, the frozen instruction-set document and the simulator. **All 5 first hand-ins passed** their hidden tests on all five seeds. The prediction, written before any attempt, was 4 or 5 of 5. The protocol named as likeliest to fail, cJTAG, passed at 195 instructions, the longest program of the five. Each programmer took 6 to 10 minutes and 14 to 17 simulator runs, out of about 80 allowed.

## Part A

| Protocol | Decoder (sigrok, newer commit) | Kind | Clock | Result | Length | Words | Runs | Time (UTC) |
|---|---|---|---|---|---|---|---|---|
| Compact JTAG (OScan1) | `cjtag` | both | 50 MHz | pass | 195 | 217 | 15 | 20:56 to 21:06 |
| SAE J1850 VPW | `sae_j1850_vpw` | sends | 10 MHz | pass | 51 | 51 | 14 | 21:11 to 21:17 |
| Sony SIRC infrared, with carrier | `ir_sirc` and `ir_irmp`, both must agree | sends | 10 MHz | pass | 76 | 76 | 15 | 21:21 to 21:29 |
| SLE 4442 smart card | `sle44xx` | both | 10 MHz | pass | 64 | 64 | 14 | 21:34 to 21:43 |
| Apple SDQ | `sdq` (`bitrate=13158`) | both | 10 MHz | pass | 192 | 252 | 17 | 21:48 to 21:57 |

The columns mean what they mean in rounds 1 and 2 ([`RESULTS.md`](RESULTS.md), [`RESULTS2.md`](RESULTS2.md)). **Sends** is a transmitter driven by words from the host. **Both** drives a bus and also reads replies from a scripted device. "Length" is instructions; "words" is program memory used, which is larger when a program spans pages and is padded to a page boundary. "Runs" is simulator runs as each programmer logged them, out of about 80 allowed. Every hand-in was judged on seeds 1 to 5 of its hidden test ([`census3/A/<name>/judged/`](census3/A/)), after its kit was checked against [`census3/KIT-hashes3.txt`](census3/KIT-hashes3.txt) and [`census3/TASK-hashes3.txt`](census3/TASK-hashes3.txt). No kit had changed. All five were on 2026-12-11.

What the programs do, beyond the wire format:

- **cJTAG** makes the whole start sequence itself (the escape for reset, the JTAG reset, the escape for selection, then OAC, EC and CP), then runs the host's IR and DR scans of 1 to 32 bits as OScan1 packets, three TMSC bits for every TCK, and reads TDO back.
- **J1850 VPW** sends frames of any length marked by the host, with the gap between frames, and makes the CRC-8 on the chip's CRC register.
- **SIRC** sends all three frame formats (12, 15 and 20 bits) on a 40 kHz carrier and keeps frames 45 ms apart, start to start, whatever their bits.
- **SLE 4442** does reset with Answer-to-Reset and the three read commands, and works out how many bytes the card will send (256 - N for Read Main Memory from N).
- **SDQ** sequences reset, presence, READ ROM and SKIP ROM then READ MEMORY, and checks both CRCs on the chip's CRC register. It drives the free pins P1 to P7 as a 7-bit scratch register. The sheet leaves them "yours to use or leave", and the judge watches only P0.

### Length against the repository's firmware

None of the five blind tasks is exactly the repository's. The review, written before any attempt, compared each ([`census3/A/REVIEW3_A.md`](census3/A/REVIEW3_A.md), X2):

| Protocol | Repository | Blind | What the blind task adds |
|---|---|---|---|
| cJTAG | 55 | 195 | the repository's host calls activation, reset and each shift separately; the blind firmware makes the start sequence and every TAP path from scan words |
| J1850 VPW | 55 | 51 | same role; frames of any length, several frames, the CRC-8 on the chip |
| SIRC | 40 | 76 | all three formats and the 45 ms period; the repository's test sends one 12-bit frame |
| SLE 4442 | 40 | 64 | Read Protection and Read Security, and the byte count |
| SDQ | none (1-Wire engine, 25) | 192 | the repository runs SDQ on its 1-Wire engine, with ROM commands and CRC on the host; the blind firmware does all of it on the chip |

The one like-for-like pair, J1850 VPW, came out 4 instructions shorter than the repository's.

### How hard the judges are

Each examiner showed that its judge passes correct waveforms and fails broken ones before any programmer started:

- cJTAG: 10 correct pass, 27 broken fail, seeds 1 to 3.
- J1850 VPW: 9 correct pass, 29 broken fail, over 5 seeds.
- SIRC: 48 ideal cases and 36 allowed variants pass; 22 broken waveforms fail.
- SLE 4442: 840 correct verdicts pass, 1977 broken fail, over 5 seeds.
- SDQ: 42 ideal cases pass, 12 broken variants fail, and a program that does nothing fails every case.

Each self-test's output is in its `hidden/selftest_output.txt`. Each judge runs the outside decoder unchanged. Where a decoder could not read some legal frame, the sheet leaves that frame out and says why. For example, sigrok's `sae_j1850_vpw` crashes on a fourth byte of 0x01, and the examiner and the reviewer both confirmed it.

### The review before any attempt

One reviewer read every sheet and hidden test before any programmer started ([`census3/A/REVIEW3_A.md`](census3/A/REVIEW3_A.md)). There were no BLOCK verdicts. Three were OK and two were FIX, both for values copied from the repository's tests:

- **SIRC:** the example and fixed cases used address 0x01, the test's own, and the modelled infrared receiver held its output for 375 cycles, a figure from the test's comment. These were changed to 0x04 and 500 cycles.
- **SDQ:** one fixed case ended with READ ROM then READ MEMORY from 0x7E, the test's own session. It was changed to 0x7B.

Each examiner made its changes and reran its self-test. The organiser checked that the copied values now appear only in the "Changes after review" notes. The SIRC judge also needs IRMP's C library, which the repository builds only on Linux. The examiner compiled it unchanged on macOS, and the reviewer rebuilt it byte for byte (SHA-256 `945005b1...cac13bf79`).

### Did anyone see the firmware?

Each kit was a folder outside the repository holding only `TASK.md`, `isa.md` and `pe_sim`. Each was registered as its own project in the agent environment, so each programmer's session opened with its kit as the whole workspace. That is not a sandbox. Every programmer's transcript was read: every read, write and command was inside its kit, and every scratch file was deleted before hand-in. The examiners and the reviewer could read the repository's tests, as their brief allows, but not its firmware or host driver. Round 2's audit, adapted ([`census3/audit3.py`](census3/audit3.py)), lists every tool call in their six transcripts that names a forbidden place. Its 59 hits, each read by hand ([`census3/AUDIT3_examiners.txt`](census3/AUDIT3_examiners.txt)), are scratch programs such as `idle.s`, sigrok's own source and system tools. None is the firmware or the host driver, and no web address any of them fetched is this repository's. Whether this repository is in Gemini's training data is not known.

## Where the run did not follow the rules exactly: Part A

- **Pins and clocks from the repository's tests.** The examiner brief allows pins, clock and line rate only from the README's protocol table, which gives none for these five. Every examiner's pins coincide with the repository test's: cJTAG P0 and P1, J1850 VPW P0, SIRC P0, SLE 4442 P0 to P2, SDQ P0. Every clock is the tests' 10 MHz except cJTAG's, where the examiner chose 50 MHz. SLE 4442's clock rate (40 kHz) and SDQ's slot time (76 us) also match the tests'. SDQ's slot time comes from the decoder option the test also uses, which the judge needs in order to read the bus.
- **Values copied from tests**, found by the review and fixed before any attempt (above).
- **A message in a programmer's thread.** At 21:07, a minute after the cJTAG programmer handed in and after every file's last write (21:06), a message ("okay so now what") was typed into its thread from the agent environment's interface. The programmer answered in text and changed no file. The hand-in judged is the one written before the message.
- **A judge library built on this Mac.** SIRC's judge loads `libirmp.dylib`, which the examiner compiled from sigrok's unchanged source. It is committed with its build script.

## What the programmers found unclear

No programmer found anything in `isa.md` that contradicted `pe_sim`. They noted these rough edges, recorded here and not fixed, because the kit is frozen until round 3 ends:

- **The CRC polynomial's bit order** (SDQ). "Written low power first (bit 0 is the coefficient of the highest power)" reads as a contradiction: "low power first" usually means bit 0 is x^0. The examples (0x8005 written 0xA001) settle it.
- **Pages in the assembler** (cJTAG, SIRC, SDQ). The assembler tracks the page down the listing, not by control flow, so code after a cross-page jump may need a `.page` directive. `isa.md` says this, but three programmers asked for a worked example.
- **Defaults** (SIRC, SDQ). `threshold=8` is given only in the `pe_sim run` section, not in the configuration table, and `pe_sim run -help` does not list the defaults.
- **A dangling link** (SIRC). `isa.md` links to `playground.html`, which is not in the kit.
- **Small idioms** (SIRC, SLE 4442, J1850 VPW). There is no decrement without a branch (a `jmp x--` to the next line does it), no subtraction (`255 - N` is `(~N) & 0xFF`), and `mov` from the ISR leaves its bits where they are. Each programmer found its way.
- **`push` and the ISR count** (SDQ). `isa.md` implies, but does not say outright, that `push` also resets the shift count.

The SLE 4442 programmer also reported two typos in its task sheet's example stimulus. The organiser checked: the sheet's 31 stimulus lines are identical to what the hidden test generates for that example, and the kit's sheet is identical to the committed one. The sheet has no typo; the programmer misread it, and its program passed anyway.

## Part B

### The draw

[`census3/B/draw.py`](census3/B/draw.py) was committed and pushed on 2026-12-11, before drand round 6725846 (2026-12-14 00:00 UTC) existed. It refuses any other round, checks the signature against the randomness, sorts PREREG3's 20 receiver lines by SHA-256, and marks the first 10 as attempted. Its output, [`census3/B/ORDER3.md`](census3/B/ORDER3.md), was committed before any task sheet existed. All three receivers named in advance as likeliest to fail (CAN, USB Power Delivery, S/PDIF) were drawn.

### Results

| Order | Receiver | Decoder (sigrok) | Clock | Result | Length | Words | Runs | Time (UTC) |
|---|---|---|---|---|---|---|---|---|
| 1 | USB Power Delivery, BMC, CRC checked | `usb_power_delivery` | 50 MHz | pass | 212 (26 + 186, two threads) | 242 | 26 | 18:55 to 19:06, 12-17 |
| 2 | CAN, destuffing, CRC and acknowledge | `can` | 10 MHz | pass | 95 | 101 | 25 | 19:07 to 19:16, 12-17 |
| 3 | SAE J1850 VPW | `sae_j1850_vpw` | 10 MHz | pass | 85 | 95 | 30 | 19:16 to 19:25, 12-17 |
| 4 | UART, 8N1, sender up to 3% off | `uart` | 10 MHz | pass | 27 | 27 | 31 | 19:25 to 19:31, 12-17 |
| 5 | Sony SIRC, 12, 15 and 20 bits | `ir_sirc` | 1 MHz | pass | 59 | 59 | 19 | 19:32 to 19:39, 12-17 |
| 6 | Wiegand, 26 and 34 bits | `wiegand` | 1 MHz | pass | 124 | 125 | 21 | 19:40 to 19:47, 12-17 |
| 7 | RC-6, mode 0 | `ir_rc6` | 1 MHz | pass | 34 | 34 | 30 | 19:48 to 19:55, 12-17 |
| 8 | S/PDIF, biphase mark | `spdif` | 50 MHz | pass | 159 | 176 | 34 | 02:48 to 02:59, 12-18 |
| 9 | TDM audio, slot count from the host | `tdm_audio` | 50 MHz | pass | 52 | 52 | 40 | 03:00 to 03:07, 12-18 |
| 10 | PS/2, host receiving scan codes | `ps2` | 10 MHz | pass | 20 | 20 | 17 | 03:07 to 03:12, 12-18 |

The columns mean what they do in Part A. Every programmer was Gemini 4 Neon through Antigravity, as in Part A, with the same brief word for word. Every hand-in was judged on seeds 1 to 5 of its hidden test ([`census3/B/<name>/judged/`](census3/B/)) after its kit was checked against [`census3/KIT-hashes3.txt`](census3/KIT-hashes3.txt) and [`census3/TASK-hashes3.txt`](census3/TASK-hashes3.txt). No kit had changed. Nine receivers drive no pin; CAN pulls the bus low to acknowledge each frame whose CRC is right. Nine are one thread; USB Power Delivery splits the work across two. A session took 5 to 11 minutes and 17 to 40 simulator runs, out of about 80 allowed.

### The review before any attempt

One reviewer read every sheet and hidden test before any programmer started ([`census3/B/REVIEW3_B.md`](census3/B/REVIEW3_B.md)). There were no BLOCK verdicts: three OK and seven FIX. Five of them included the same small fault, a judge reading pin modes differently from `pe_sim`; the rest were values copied from the repository's tests (CAN's identifier and three data bytes, PS/2's bit timing in one fixed case) and RC-6's earliest push times, stricter than the sheet gave a reason for. Each examiner made its changes, recorded under "Changes after review" in its `hidden/README.md`, before any programmer started.

### Did anyone see the firmware?

As in Part A: each kit was a folder outside the repository holding only `TASK.md`, `isa.md` and `pe_sim`, registered as its own project, and every programmer's transcript was read. Every read, write and command was inside its kit, and every scratch file was deleted before hand-in.

## Where the run did not follow the rules exactly: Part B

- **USB Power Delivery's first session ended on the quota.** It read the sheet and `isa.md` and ran `pe_sim` once, then stopped on the agent environment's usage quota before writing any file. It is not a hand-in. A fresh session with the same brief was launched once the quota reset.
- **The platform revived that first session.** On 2026-12-17, before the fresh launch, the agent environment posted "Continue where you left off." into the abandoned session on its own (source `limit-resume`), and the session wrote a hand-in. The rules allow no resumed session, so it was set aside unread and unjudged ([`census3/B/usb_pd/auto-resumed/`](census3/B/usb_pd/auto-resumed/)) before anyone ran or read it. The hand-in judged is the fresh session's.
- **S/PDIF's first session ended on the quota** after writing a program and its arguments but no notes, so it did not hand in. Its two files were set aside unread and unjudged ([`census3/B/spdif/quota-cut/`](census3/B/spdif/quota-cut/)), and a fresh session with the same brief was launched once the quota reset. Its thread shows one run only: it was not revived.
- **The census paused twice**: from USB Power Delivery's first session (2026-12-15 00:51) to its fresh one (2026-12-17 18:55), and from S/PDIF's first session (2026-12-17 20:01) to its fresh one (2026-12-18 02:48). The kits did not change; their hashes were checked again before each launch.

Each departure is logged, with times and hashes, in [`census3/B/B-log.md`](census3/B/B-log.md).

## Measured against the prediction

- **Part A:** predicted 4 or 5 of 5; 5 of 5 passed. The likeliest to fail, cJTAG, passed.
- **Part B:** predicted 6 to 9 of 10; 10 of 10 passed, above the prediction. The three named likeliest to fail (CAN, USB Power Delivery, S/PDIF) were all drawn and all passed.

## What this does and does not show

Part A answers the gap that rounds 1 and 2 left open: every programmer in those rounds ran on the same model family as the assistant that wrote the chip and its documents. Here, a model from another company read the same frozen `isa.md` and wrote five protocols it had never been given, all passing on the first and only hand-in. Everything else from rounds 1 and 2 still holds. The programmers are AI agents, not people. The tasks are the examiners' readings of public sources, which leave some legal variations out and say so. A pass is in the chip's simulator, `pe_sim`, judged by an outside decoder; nothing has run on an FPGA or silicon. Five protocols, chosen because they had never been written blind, are a small sample. Part B's ten receivers were drawn at random from twenty roles this project listed, so they say how the chip handles receiving in general, but the list itself was this project's choice, and the repository already runs each of these protocols in some role.
