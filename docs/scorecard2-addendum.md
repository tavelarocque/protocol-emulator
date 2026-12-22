# Injector robustness scorecard, round 2: addendum for ZipCPU `rxuart`

Written and committed alone, before the core has been simulated at all
(not a clean frame, not a gate, not a sweep). Before this commit the
core's source was read and compiled with Icarus Verilog (elaboration
only). Nothing below may change after this commit except through the
deviation log in [docs/scorecard2.md](scorecard2.md), which records each
change, when it was made and why.

## Why this is an addendum

This receiver was added after round 2's results were known. Round 2's
[independent review](review-scorecard2.md) (finding M5) named it as a
suitable UART receiver with error outputs that the round had missed. It
is therefore not part of the original
[pre-registration](scorecard2-prereg.md), which stays as it was, and the
round's pre-registered result remains the five cores and two sigrok
decoders reported in [docs/scorecard2.md](scorecard2.md). The prediction
below was written with the results of the other UART rows in view: the
16550 row (`u16550`) on the same stream, the ultraembedded row
(`ueuart`) and round 1's UART and SBUS rows. It is not a blind
prediction.

Everything not stated here is as in the pre-registration: the fault
model, the run sequence, the outcome classes and their order, the
controls, at most 10 workers, and the reporting rules.

## The receiver

| Key | Protocol | Receiver | Source, pinned | Licence | What it reports |
|---|---|---|---|---|---|
| `wbuart` | UART 8E2 (the SBUS stream) | ZipCPU `rxuart` (Dan Gisselquist), the receiver of `wbuart32` | github.com/ZipCPU/wbuart32 at `f43a6b83c3a70fb2ac0696a45c5545b233fb860b` (2024-01-29), file `rtl/rxuart.v` (last changed in `3baafc7db12e5e307f3dd3aa69d31816bdfb7c07`, 2024-01-12) | GPL 3 or later (source header) | `o_parity_err`, `o_frame_err`, `o_break`; the bytes it delivers (`o_wr`, `o_data`) |

- **Licence, exactly.** The header of `rtl/rxuart.v` says the file may be
  redistributed and modified "under the terms of the GNU General Public
  License as published by the Free Software Foundation, either version 3
  of the License, or (at your option) any later version", and then
  "License: GPL, v3". The repository's `LICENSE` file is the unmodified
  text of the GNU General Public License, version 3 (674 lines). The
  README says that licences other than GPLv3 can be bought from the
  author's company.
- **Vendoring.** `rtl/rxuart.v` is copied unmodified into
  `test/third_party/wbuart32/` with the `LICENSE` file and a README giving
  the URL, the full commit, the licence and the date checked, and is
  compared byte for byte with the pinned source. If it needs any change to
  simulate, the change is marked in the source and listed in that README
  and in the deviation log. It compiles with Icarus Verilog 13.0 with
  `-g2012` (checked before this commit): it declares `localparam`s in its
  parameter port list, which Verilog 2005 does not allow.
- **Not `rxuartlite.v`.** The same repository's lighter receiver has no
  error outputs. The wrapper `wbuart.v` (bus registers and FIFO) is not
  used either: the scorecard judges the receiver module.

## Configuration

Chosen to match `u16550` cell for cell. The 16550's results were known
when this was chosen.

- **Parity on, even, two stop bits (8E2).** The core supports parity,
  and its parity and framing outputs are the reason to add it. 8N1 would
  repeat what the `ueuart` row already shows: nothing covers a data bit.
  8E2 also uses the same firmware (`sbus_tx.hex`), frame, bit time,
  positions, flips and holds as the `u16550` row, so the two rows compare
  directly.
- **Chip:** clock 10 MHz, `sbus_tx.hex` at 100 kbaud, 100 clocks a bit,
  as `u16550` and round 1's SBUS row.
- **Core clock:** the chip's 10 MHz clock, divisor 100 (100,000 baud
  exactly). This is the simplest faithful choice: `i_setup[23:0]` is a
  whole number of clocks per bit, and 100 is exact. Transmitter and
  receiver therefore share a clock, with no frequency offset.
- **Reset:** `i_reset` (synchronous, active high) is the chip's reset,
  inverted. The clock runs through reset.
- **Line:** SBUS rests low, so `i_uart_rx` is the inverse of the chip's
  pad, as in front of any SBUS UART and as for `u16550`. Before the
  firmware drives P0 the undriven pad reads as low, as in the round's
  deviation 3, so the core sees an idle (high) line from reset.
- **`i_setup` = `31'h4D000064`**, and the `INITIAL_SETUP` parameter set to
  the same value so that the reset values agree. Field by field, from the
  source's header comment and its code:

| Bits | Value | Meaning (source) |
|---|---|---|
| 30 | 1 | "True if we are not using hardware flow control." There is none. The module ignores this bit (`r_setup` keeps only bits 29 to 0). |
| 29:28 | `00` | data bits per word: `00` is 8 bits (`state` starts at `RXU_BIT_ZERO`). |
| 27 | 1 | two stop bits (`dblstop`): the state machine goes `RXU_STOP` then `RXU_SECOND_STOP`. |
| 26 | 1 | a parity bit exists (`use_parity`): `RXU_BIT_SEVEN` goes to `RXU_PARITY`. |
| 25 | 0 | parity not fixed (`fixd_parity` 0): it follows the data. |
| 24 | 1 | with parity not fixed, 1 selects even parity (`parity_even`): the error is `calc_parity != ck_uart`. |
| 23:0 | `0x000064` (100) | clocks per baud. From it the code derives `half_baud` = 100/2 - 1 = 49 and `break_condition` = 100 x 16 = 1,600 clocks. |

## How the core samples, from the source

These timings follow from the code (`rxuart.v`) and are what the
prediction rests on.

- The input passes three flip-flops (`q_uart`, `qq_uart`, `ck_uart`).
  `chg_counter` counts clocks since `ck_uart` last changed and stops at
  `break_condition` (1,600).
- **Start.** In `RXU_IDLE` a character starts when `ck_uart` has been low
  for about 50 clocks without a change (`half_baud_time`). The sample of
  data bit 0 is then 100 clocks later, and each later bit 100 clocks
  after that: about 51 to 52 clocks after each bit's start on the pad. No
  edge inside the character moves these samples.
- **Parity.** `calc_parity` is the XOR of the 8 data samples. At the parity
  sample `o_parity_err` is set to `calc_parity != ck_uart`. It stays set
  through both stop bits and clears when the state machine reaches
  `RXU_BREAK`, `RXU_RESET_IDLE` or `RXU_IDLE`.
- **First stop bit.** At its sample, `o_data` takes the 8 data bits and
  `pre_wr` is set. If the line is low, `o_frame_err` is set for one clock
  and the state goes to `RXU_RESET_IDLE`; `o_wr` is not asserted then.
- **Second stop bit.** At its sample `o_wr` is asserted for one clock, and
  in the same clock `o_frame_err` is high if this stop bit is low, and
  `o_parity_err` is still high if the parity was wrong. A low second stop
  bit also sends the state to `RXU_RESET_IDLE`. Unlike the 16550, which
  checks only the first stop bit, this core checks both.
- **`RXU_RESET_IDLE`.** The state after reset and after any frame error.
  The core leaves it only when the line has been high, with no change, for
  1,600 clocks (16 bit times, `line_synch`). Until then it receives
  nothing. Inside the SBUS message the bytes follow back to back, so after
  a frame error the rest of the message is lost. After the message's last
  edge the line stays high for at least 2,737 clocks in every capture of
  the `u16550` records, which use the same firmware and timing, so the
  core should recover inside the faulted frame's capture.
- **A byte with a first-stop frame error.** `pre_wr` stays set through
  `RXU_RESET_IDLE`, because nothing there clears it. One clock after the
  core returns to `RXU_IDLE`, `o_wr` is asserted with the `o_data` saved at
  the stop bit, and both error flags are low by then. So that byte is
  delivered about 16 bit times after the line goes quiet, with no error
  flag in its `o_wr` clock.
- **`o_break`.** High while the line has been low for at least 1,600
  clocks (16 bit times). It is a level, not tied to `o_wr`. The longest low
  run in any faulted frame here is 11 bit times (a start bit, eight low
  data bits, a low parity bit and a flipped first stop bit), so `o_break`
  should never be set. A break would send the core to `RXU_BREAK`, which it
  leaves as soon as the line is high, without the 16-bit wait.

## Frame and positions

Exactly `u16550`'s. The firmware sends round 1's SBUS message (25 bytes,
channels `992 1500 172 992 1811 172 992 992 1200 800`, then six of
`992`). The positions swept are every bit time of bytes 0 to 7 (96
positions). Position 12b + j is byte b, bit j, with j = 0 the start bit,
1 to 8 data bits 0 to 7, 9 the parity bit, 10 the first stop bit and 11
the second stop bit. Positions are numbered from 0 at the first bit swept.

## Faults

As the pre-registration, on P0, with the settings taken from the clean
gate's record of the pin register's edges:

| Receiver | Pin | Bit time (clocks) | Flip D | Hold D |
|---|---|---:|---:|---:|
| `wbuart` | P0 | 100 | 100 | 60 |

A position is **unreachable** if it needs K of 0 or above 255, or O or D
above 255 clocks. Holds apply only where the bit starts with an edge on
the wire; elsewhere the cell is "no edge". Since the chip, firmware and
timing are those of `u16550`, the plan should be the same: 80 reachable
flips (16 unreachable), 40 holds with an edge (56 "no edge"), 80
reachable nulls.

## Outcomes

The pre-registration's classes, in its order:

1. **Receiver hung** (shown as **failed follow-up**): step 4's clean
   frame is not taken correctly, that is, the delivered bytes are not
   exactly the 25 message bytes, or an error output is asserted during
   its capture.
2. **Caught:** `o_parity_err`, `o_frame_err` or `o_break` is high in any
   clock of the faulted frame's capture. This follows the module's own
   description ("On parity or frame errors, the o_parity_err or
   o_frame_err lines will be asserted. Likewise, on a break condition,
   o_break will be asserted. These lines are self clearing."), and is the
   same kind of rule as the `ueuart` row's (an `rx_err_o` pulse during the
   frame). A byte delivered in the same clock as an error flag still
   counts as delivered, but the frame is caught.
3. **Silently accepted:** no error, and the delivered bytes differ from
   the 25 message bytes (a different byte, an extra or a missing one).
4. **Missed:** no error, and nothing delivered.
5. **No effect:** no error, and exactly the 25 message bytes delivered.

What is compared: the bytes on `o_data` at each `o_wr` clock in the
capture, in order, against the 25 message bytes.

**A second count, reported but not used to classify.** The author's own
wrapper, `wbuart.v`, keeps a parity or framing error only if it is high
in a clock where the receiver's strobe (`o_wr`) is high; its comment says
the flags "are valid only when rx_stb is valid". The report will also
count, for each fault type and bit kind, the caught cells in which an
error flag was high in an `o_wr` clock. This shows what a consumer that
samples the flags with `o_wr` would see. It does not change any cell.

**Fallback:** none, as for `u16550`. If the core fails the clean gate it
is dropped and reported as dropped, with the reason.

## Controls

As the pre-registration:

- **Clean gate.** 10 clean frames in a row, each "no effect".
- **Null injection.** At every reachable position, the injector armed
  with D = 0. Every point must be "no effect".
- **Firing.** Every faulted run must end with the injector's fired flag
  set and overlap clear, and match the requested pad window.

## Records

The bench in `scorecard/` is extended, not forked. Records go to
`scorecard/results2/wbuart/`, with this run's tool versions in
`scorecard/results2/versions-wbuart.json` and its run summary in
`scorecard/results2/run-wbuart.json`. Round 1's and round 2's existing
records and files are not changed. The record of each frame keeps every
change of the three error outputs, every `o_wr` with its data and the
flags in that clock, and the wire.

## Prediction

Written now, scored in `docs/scorecard2.md`. Not a pass mark. Counts are
of reachable cells (flips) and cells with an edge (holds), taken from the
`u16550` plan, which this row should share.

| Bit kind | Flip | Hold |
|---|---|---|
| Start (8 flips, 8 holds) | Caught. The start bit reads as idle, so the core takes the next falling edge inside the character as its start and samples every later bit in the wrong place. With characters back to back, a one-bit misframe puts the second-stop sample on the next start bit, which is low. Which flag fires depends on the data; a misframe that passes every check is possible but not expected. | Caught. The start edge comes 60 clocks late. If data bit 0 is low, the samples move to about 11 clocks into the following bit, so the byte is read shifted and the second-stop sample lands on the next start bit. If data bit 0 is high, the start bit lasts only 40 clocks, too short for a start, and a later edge is taken as one. |
| Data (55 flips, 25 holds) | Caught by `o_parity_err`, high in the `o_wr` clock. One wrong data sample changes the parity. The byte is delivered wrong, with the flag. | Caught by `o_parity_err`. The sample about 51 clocks into the bit sees the previous level, which the hold extends to 60 clocks. |
| Parity (5 flips, 2 holds) | Caught by `o_parity_err`, high in the `o_wr` clock. The byte is delivered correct, with the flag. | Caught by `o_parity_err`, as for data. |
| First stop (6 flips, 5 holds) | Caught by `o_frame_err`, a one-clock pulse with no `o_wr`. The core goes to `RXU_RESET_IDLE`, loses the rest of the message, and delivers this byte about 16 bit times after the message ends with no flag. | Caught as for the flip: the sample sees the parity bit's low level. |
| Second stop (6 flips, no holds: never an edge) | Caught by `o_frame_err`, high in the `o_wr` clock of the same character (the 16550 caught these on the next character). The core then loses the rest of the message. | No edge. |
| Overall | 80 of 80 caught. | 40 of 40 caught. |

Also predicted:

- No failed follow-up: the idle time after each frame is longer than the
  16 bit times `RXU_RESET_IDLE` waits.
- `o_break` never set, in any capture.
- All 80 nulls no effect.
- Compared with `u16550`, every counted cell the same (caught). The
  difference is in how: the second stop bit is caught on its own
  character here, and after any frame error this core delivers nothing
  more from the message, where the 16550 resynchronises on the next
  falling edge.
- The second count (a flag high in an `o_wr` clock): every cell except
  the first-stop flips (6) and first-stop holds (5), and any start cell
  whose only error is a first-stop failure. So at most 74 of 80 flips and
  35 of 40 holds.

## What this will not show

- It is not part of the pre-registered round, and its prediction was
  written knowing the other UART rows' results.
- One configuration: 8E2 at 100 clocks a bit, with the receiver on the
  transmitter's clock, so with no frequency offset and a fixed phase.
  Other settings could change the row. In particular, with one stop bit
  the source asserts `o_wr` one clock after the stop sample, in the clock
  where the flags clear; that mode is not run here.
- The receiver module only. Not `wbuart.v`'s FIFO and registers, so not
  what software reading them would see. The second count follows only the
  wrapper's rule for keeping the flags.
- Only digital faults on one pin, in whole clock cycles. Simulation of
  RTL, not silicon. The chip is designed for tapeout and has not been
  fabricated.
- How good the core is in general. The row says what it did with these
  frames and these faults.
