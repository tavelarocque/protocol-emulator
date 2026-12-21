# Injector robustness scorecard: pre-registration

Written and committed before any sweep has run. Nothing below may change
after this commit except through the deviation log in `docs/scorecard.md`,
which records each change, when it was made and why. Results that disagree
with the predictions at the end are reported as they come out.

## The question

The same firmware sends the same frame. v2.6's output injector, separate
from the firmware, inverts one pad for a chosen window of clock cycles
(`docs/isa.md`, "The output injector"). When it does, what does a receiver
that someone else wrote do: catch the damage, lose the frame, take the
wrong data without complaint, or stop working?

The receivers are third-party open-source cores and decoders. The verdict
for each run comes from the receiver itself (its own error outputs, or what
it delivers) or from sigrok, never from a decoder or checker written in this
repository.

## Receivers

| # | Protocol | Receiver | Source, pinned | Licence | What it reports |
|---|---|---|---|---|---|
| 1 | CAN 2.0A | OpenCores CAN Protocol Controller (Igor Mohor), SJA1000-compatible, PeliCAN mode | github.com/freecores/can at `470f0e7ab174dfef01a05f5d5ad01f28f6f4dc17` | LGPL 2.1 or later | bus error interrupt (`IR.BEI`), error code capture register (`ECC`: bit, form, stuff or other error, and where), receive buffer |
| 2 | UART, 8N1 | `uart_rx` from Alex Forencich's verilog-uart | github.com/alexforencich/verilog-uart at `1b867e53af738e4a8bc7c839ca2f1c07f40382dc` | MIT | `frame_error`, `overrun_error`, the bytes it delivers |
| 3 | Low-speed USB | the `usbDevice` example of Steve Fielding's usbhostslave, already in `test/usbhostslave/` | freecores mirror at `3508a22f1c3df7cd3c86fd2e6e6a12e025c90305`, with the low-speed changes listed in `test/usbhostslave/README.md` | LGPL 2.1 or later | its handshake (ACK, or none), its receive status bits (`CRC_ERROR_BIT`, `BIT_STUFF_ERROR_BIT`), what it answers; a packet whose PID check fails is dropped with no handshake |
| 4 | I2C | `i2c_slave` from Alex Forencich's verilog-i2c | github.com/alexforencich/verilog-i2c at `a65be4045e898a52e791c6ee71f8f79a7cd2e129` | MIT | `bus_addressed`, the bytes it delivers (it has no error output) |
| 5 | SBUS | sigrok's `uart` decoder (even parity, 2 stop bits, inverted) with `sbus_futaba` stacked on it, exactly as `test_glitch_sbus` runs them | libsigrokdecode as CI installs it; `sbus_futaba` from `test/extra_decoders/` at the commit `test/extra_decoders.sh` fetches | GPL 3 or later | parity and frame errors, the bytes and channels it decodes |

The HDL cores are copied unmodified into `test/third_party/<name>/` with
their licence and a README giving the commit. If a core needs a change to
simulate, the change is marked in the source and listed in that README and
in the deviation log. All four compile with Icarus Verilog 13 as fetched
(checked before this commit).

The receivers are configured as follows, fixed here:

- **CAN:** chip clock and core clock 10 MHz, 250 kbit/s, 40 clocks a bit.
  Prescaler for a 200 ns time quantum, 20 quanta a bit (1 sync, TSEG1
  14, TSEG2 5), so the sample point is at 75%; SJW 1, single sampling,
  acceptance filter open. The bus is the wired AND of the chip's TXD pad and
  the core's transmit output, so the core acknowledges and sends error flags
  onto the same wire.
- **UART:** chip clock 10 MHz, 250 kbaud, 40 clocks a bit; `uart_rx` with
  `DATA_WIDTH` 8 and `prescale` 5 (it oversamples 8 times).
- **USB:** chip clock 12 MHz, low speed (1.5 Mbit/s, 8 clocks a bit), as
  `test_usb_get_descriptor` runs it. Only the host driver's first attempt
  at each transaction counts; its retries are off for the sweep.
- **I2C:** chip clock 10 MHz, the SCL rate `test_i2c` uses; the core's
  `FILTER_LEN` left at its default of 4, its address set to the target
  address below. SDA and SCL are open drain with pull-ups in the testbench.
- **SBUS:** chip clock 10 MHz, 100 kbaud, 100 clocks a bit, as
  `test_glitch_sbus` runs it.

No run clocks the chip above 40 MHz.

## Frames

The firmware is the repository's own image for each protocol, unchanged:
`can.hex`, `uart_tx.hex`, `usb_host.hex`, `i2c_controller.hex`,
`sbus_tx.hex`.

| Receiver | The frame the firmware sends | The positions swept |
|---|---|---|
| CAN | standard frame, identifier `0x123`, 3 data bytes `01 02 03` (the glitch example's frame) | every bit time on the wire, stuff bits included, from start of frame to the last bit of end of frame |
| UART | the 16 ASCII bytes `The quick brown ` | every bit time of every character: start, 8 data, stop (160 positions) |
| USB | the DATA0 packet of a SETUP transaction carrying GET_DESCRIPTOR (device) | every bit time from the first SYNC bit to the end of the packet's EOP, stuff bits included; injected on D+ only |
| I2C | a write of the 2 bytes `5A A5` to target address `0x2A` | SDA in each SCL period: START, 7 address bits and R/W, ACK, 2 x (8 data bits and ACK), STOP (29 positions); injected on SDA only |
| SBUS | the glitch example's 25-byte message (channels `992 1500 172 992 1811 172 992 992 1200 800`, then six of `992`) | every bit time of bytes 0 to 7, the header and the first 7 channel bytes (96 positions) |

SBUS is limited to its first 8 bytes for run time. Positions are numbered
from 0 at the first bit swept.

## Faults

Two fault types, both made by the injector alone with the firmware
unchanged:

- **Flip.** The pad is inverted for exactly one bit time, starting where
  the bit starts, so that one bit goes out as its opposite. Settings: K is
  the number of edges of the pin register (either direction) up to and
  including the last one at or before the bit's start; O is the number of
  clocks from that edge to the bit's start; D is one bit time.
- **Hold.** The edge that starts the bit is held back by 60% of a bit time
  (O = 0, D = 60% of a bit time rounded to the nearest clock: CAN 24, UART
  24, USB 5, SBUS 60, I2C 60% of its SCL period). This is the injector's own
  "holds the edge back" use (`docs/isa.md`). It applies only where the bit
  starts with an edge on the wire; elsewhere the cell is marked "no edge"
  and not counted.

The injector cannot force a level, so a stuck-at fault is out of scope. On
the open-drain I2C pin the injector inverts what the pad drives, as the RTL
defines it.

The settings for each run are computed from the clean run's record of the
pin register's edges. A position is **unreachable** if it needs K above
255, or O or D above 255 clocks; it is marked so and not counted. With the
clocks above every D fits; unreachable cells come from long runs of one
level (O) and, for SBUS, from more than 255 edges before the bit (K).

## Runs

Each point (receiver, position, fault) is one sequence on the chip's RTL,
simulated with cocotb and Icarus Verilog, as the rest of the test suite
runs it:

1. reset the chip and the receiver, load the firmware, configure both;
2. a clean frame, which the receiver must take correctly;
3. arm the injector with the point's settings, then the same frame again;
4. after the line has been idle long enough for the receiver to finish
   (CAN: 3 frame times, to cover error flags and recovery; the others: 20
   bit times), the same frame a third time with the injector disarmed.

Several points may share one simulation, back to back, as long as each
point's step 4 passes before the next one starts; a point whose step 4 fails
ends that simulation, and the next point starts again from reset. The
simulation is deterministic, so each point runs once.

The record of each run keeps the injector's status after step 3 (fired,
overlap), every error output of the receiver, what it delivered, and the
wire, so the classification below can be checked against it.

## Outcomes

Each counted point gets exactly one outcome, taken in this order:

1. **Receiver hung:** step 4's clean frame is not taken correctly.
2. **Caught:** the receiver reports an error for the faulted frame by its
   own means:
   - CAN: `IR.BEI` set, or an error recorded in `ECC`, during the frame
     or its error flag;
   - UART: `frame_error` or `overrun_error` during the frame;
   - USB: a CRC or bit-stuffing error in the device's receive status, or
     no handshake to the DATA0 packet (which is also what a failed PID
     check gives). No handshake is the response
     USB specifies for a damaged packet, so it counts as caught; the
     record shows which of the two happened;
   - I2C: never; the core has no error output;
   - SBUS: sigrok reports a parity error or a frame error on any byte of
     the faulted message.
3. **Silently accepted:** no error, and what the receiver delivered
   differs from what the firmware was told to send (different bytes, an
   extra or missing byte, a different identifier, length or request).
4. **Missed:** no error, and the receiver delivered nothing for the
   faulted frame (for example, I2C not addressed, or a UART start bit
   lost with nothing delivered in its place).
5. **No effect:** no error, and the receiver delivered exactly what the
   firmware was told to send.

The comparison in 3 to 5 is between the receiver's output and the firmware's
input bytes, not with any decoder of this repository's.

"No effect" is not a failure: some bits carry nothing the receiver uses
(for example, the CAN acknowledge slot, which the receiver itself drives
dominant). Cells that are "unreachable" or "no edge" are shown in the
heatmap and left out of every percentage.

## Controls

These must pass before a receiver's sweep counts:

- **Clean gate.** 10 clean frames in a row, each one "no effect".
- **Null injection.** At every reachable position, the injector armed with
  D = 0 (the count runs and ends, nothing is inverted). Every point must be
  "no effect". This shows the sweep makes no effect of its own.
- **Firing.** Every faulted run must end with the injector's fired flag set
  and overlap clear. A run with overlap set is a planning error: it is
  fixed and the receiver's whole sweep runs again, and the deviation log
  says so.

If a receiver fails the clean gate at the configuration above, one fallback
each is allowed and logged: CAN at 125 kbit/s (80 clocks a bit), UART at
125 kbaud (`prescale` 10). If it still fails, the receiver is dropped and
reported as dropped, with the reason.

## Reporting

`docs/scorecard.md` will give, for each receiver:

- a heatmap: position (x) by fault type (y), each cell coloured by
  outcome, unreachable and "no edge" cells marked;
- a summary table: for each fault type, the count and share of caught,
  silently accepted, missed, hung and no effect, and the counts of
  unreachable and "no edge" cells;
- the commands that reproduce it, and the deviation log.

The code goes in `scorecard/` (the sweep, the classifier and the plots),
and the per-point records in `scorecard/results/`. Every point is reported,
including misses, silent acceptances and hangs. If a bug in the sweep is
found after results exist, it is fixed, the affected receiver's whole sweep
runs again, and both the fix and the old numbers go in the deviation log.

## Predictions

Written now, scored in `docs/scorecard.md`. They are not pass marks.

| Receiver | Flip | Hold |
|---|---|---|
| CAN | Caught at 90% or more of the counted positions from start of frame to the CRC delimiter (CRC, stuff, bit and form errors). No effect in the acknowledge slot. No error for a flip in the last bit of end of frame, which a receiver treats as an overload condition and not an error. | Mostly no effect: a 60% hold ends before the 75% sample point, and resynchronisation absorbs one late edge. |
| UART (no parity) | Silently accepted for most data bits; caught (frame error) for stop bits; start bits missed or silently accepted. | Silently accepted where the bit's mid-point sample falls inside the hold, which is most data bits that start with an edge. |
| USB | Caught at 90% or more: D+ inverted alone makes SE0 or SE1, which breaks NRZI decoding, bit stuffing or CRC16. | Mostly caught. |
| I2C | Caught never. Address bits missed; data bits silently accepted; some flips make a START or STOP and the transfer is missed or cut short. | Fewer effects than flips, since SDA changes while SCL is low and a 60% hold may end before SCL rises. |
| SBUS | Caught for every data and parity bit (even parity sees any single flip); stop bits caught as frame errors; start bits caught or missed. | Caught or no effect, depending on whether the 60% hold covers the bit's mid-point sample. |

## What this will not show

- Only digital faults on one pin: whole clock cycles, no voltages, edge
  rates or noise.
- Simulation of RTL, not silicon. The chip is designed for tapeout and has
  not been fabricated.
- Each receiver as configured above. Other settings (another sample point,
  parity on, a different filter) could change its row.
- How good the receivers are in general. The scorecard says what each one
  did with these frames and these faults.
