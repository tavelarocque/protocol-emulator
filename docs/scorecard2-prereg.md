# Injector robustness scorecard, round 2: pre-registration

Written and committed before any sweep of round 2 has run, and before any
clean gate. Nothing below may change after this commit except through the
deviation log in `docs/scorecard2.md`, which records each change, when it
was made and why. Results that disagree with the predictions at the end
are reported as they come out.

Round 1 is [docs/scorecard-prereg.md](scorecard-prereg.md) and
[docs/scorecard.md](scorecard.md). This round asks the same question of
seven more receivers, with the same fault model, the same controls and
the same outcome classes. Round 1's files and results are not changed.

Two earlier delegate runs of this task, on another provider, were stopped
by that provider's content filter before they committed anything. Nothing
from them is used here.

## The question

The same firmware sends the same frame. v2.6's output injector, separate
from the firmware, inverts one pad for a chosen window of clock cycles
(`docs/isa.md`, "The output injector"). When it does, what does a receiver
that someone else wrote do: catch the damage, lose the frame, take the
wrong data without complaint, or stop working?

The verdict for each run comes from the receiver itself (its own error
outputs, its register interface, its bus response or what it delivers) or
from sigrok, never from a decoder or checker written in this repository.

## Receivers

| # | Key | Protocol | Receiver | Source, pinned | Licence | What it reports |
|---|---|---|---|---|---|---|
| 1 | `u16550` | UART 8E2 (the SBUS stream) | OpenCores UART 16550 (Jacob Gorban, Igor Mohor), the copy FuseSoC packages | github.com/olofk/uart16550 at `dbc4d72fd5d12423cce84a3520900b3d79bfcd9b` (2024-04-09) | LGPL 2.1 or later | line status register (LSR): overrun, parity error, framing error, break interrupt; the bytes read from its receive buffer register |
| 2 | `ueuart` | UART 8N1 | ultraembedded `uart` (the Wishbone UART's core module) | github.com/ultraembedded/cores at `cf4d771b5fbfa5ba9a34d58b127af54832c17545` (2021-07-01), directory `uart/` (last changed in `80241c773f54492e72e98d7a45ca174ab637840b`) | GPL 2 or later | `rx_err_o` (bad stop bit, or a start bit high at its mid-point sample), the bytes it delivers |
| 3 | `fpgacan` | CAN 2.0A | WangXuan95 FPGA-CAN `can_top` | github.com/WangXuan95/FPGA-CAN at `49e4413d2cd74747e42d00c2f079e4d8253147b3` (2023-09-15) | GPL 3 | it has no error output and sends no error frames; it acknowledges a frame only if the CRC matches and the identifier passes its filter, and delivers only such frames (`rx_valid`, `rx_data`, `rx_id`) |
| 4 | `spi` | SPI mode 0 | nandland `SPI_Slave` (Russell Merrick) | github.com/nandland/spi-slave at `e12af3489df78d30dd745b00d163a3848bdcea69` (2022-01-31), `Verilog/source/SPI_Slave.v` | MIT | the bytes it delivers (`o_RX_DV`, `o_RX_Byte`); it has no error output |
| 5 | `i2cslave` | I2C | OpenCores `i2cSlave` (Steve Fielding) | github.com/freecores/i2cslave at `ffe84e97cf28f93a82f8d1fc56c48c33921867e3` (2009-01-28), `rtl/` | LGPL 2.1 or later | the writes its serial interface makes into its register file (`writeEn`, `regAddr`, data); it has no error output |
| 6 | `lin` | LIN 2 | sigrok's `uart` decoder with `lin` stacked on it | libsigrokdecode 0.5.3 as installed (Homebrew), the same as round 1 | GPL 3 or later | the UART decoder's frame errors; the LIN decoder's parity check of the protected identifier, its checksum check and its "Error" state; the identifier, data and checksum it decodes |
| 7 | `dmx` | DMX512 | sigrok's `dmx512` decoder | libsigrokdecode 0.5.3, as above | GPL 3 or later | its "Invalid break length", "Invalid start bit" and "Invalid stop bit" errors; the start code and slot values it decodes |

The HDL cores are copied unmodified into `test/third_party/<name>/` with
their licence and a README giving the URL, the commit and the date
checked. If a core needs a change to simulate, the change is marked in
the source and listed in that README and in the deviation log. All five
compile with Icarus Verilog 13.0 as fetched (checked before this commit):
`SPI_Slave.v` needs `-g2012`, since it drives an output declared `reg`
with a continuous assignment, which Verilog 2005 does not allow; the
other four compile with `-g2005`.

Rows 6 and 7 are decoders, like round 1's SBUS row, because no widely used
HDL receiver for LIN or DMX512 with error reporting was found (below).

### Considered and not used

- **CTU CAN FD.** VHDL only. Icarus Verilog does not simulate VHDL, and
  the bench is one Icarus process per batch.
- **Richard Herveille's OpenCores I2C core** (`freecores/i2c`). It is a
  controller, so the chip would be the target. As a target the chip drives
  SDA only in ACK slots and read data, so the injector (which counts edges
  of the chip's own pin register) cannot reach most positions, and the
  core's arbitration check runs only on bits it drives itself. No I2C
  target core with error outputs was found; `i2cSlave` is the second I2C
  target without one, after round 1's.
- **1-Wire slaves.** The Verilog 1-Wire slave cores found on GitHub have no
  users to speak of, and some have no licence.
- **PS/2.** The chip's PS/2 firmware (`ps2.hex`) is a host, and the PS/2
  cores found (`freecores/ps2` and others) are hosts too.
- **DMX512 core.** The `freecores/dmx512` mirror is empty at its HEAD.
- **Manchester decoders.** None widely used with error outputs was found.
- **USB.** The low-speed device cores found have no licence file
  (`pbing/USB`) or are tested at full speed only (ultraembedded
  `usb_device`); the chip's USB host is low speed, and full speed would
  need more than 40 MHz.

## Configuration

Fixed here. No run clocks the chip above 40 MHz.

- **`u16550`:** chip clock 10 MHz, `sbus_tx.hex` at 100 kbaud, 100 clocks
  a bit, exactly as round 1's SBUS row. The core runs on its own 16 MHz
  clock, divisor 10 (100,000 baud exactly), LCR `0x1F` (8 data bits, even
  parity, 2 stop bits), FIFOs enabled and reset, trigger level 1, all
  interrupts off, modem inputs inactive. SBUS rests low, so the core's
  `srx_pad_i` is the inverse of the chip's pad, as the inverter in front
  of any SBUS UART is. A testbench Wishbone master (8-bit bus) reads the
  LSR in a loop and, whenever its data-ready bit is set, the receive
  buffer, and keeps every LSR value with the byte read after it.
- **`ueuart`:** chip clock 10 MHz, `uart_tx.hex` at 250 kbaud, 40 clocks a
  bit, as round 1's UART row. `bit_div_i` 39 (40 clocks a bit),
  `stop_bits_i` 0 (one stop bit), `rd_i` held high, so `rx_ready_o` and
  `rx_err_o` are one-clock pulses.
- **`fpgacan`:** chip clock and core clock 10 MHz, `can.hex` at 250 kbit/s,
  40 clocks a bit, as round 1's CAN row. Parameters `default_c_PTS` 29,
  `default_c_PBS1` 4, `default_c_PBS2` 6 (40 clocks a bit, sample point
  about 75%); the identifier filter left at its default (`0x123`, mask
  `0x7FF`, which passes the frame's identifier); `tx_valid` low, so it
  never transmits a frame of its own. The bus is the wired AND of the
  chip's TXD pad and the core's `can_tx`, as in round 1.
- **`spi`:** chip clock and core clock (`i_Clk`) 10 MHz, `spi_fast.hex` as
  `SpiController` drives it, SCK 250 kHz (40 clocks a bit), mode 0,
  `SPI_MODE` 0. Injected on MOSI (P1) only. MISO goes to the chip's P2
  and is not judged.
- **`i2cslave`:** chip clock 10 MHz, `i2c_controller.hex` as round 1 runs
  it but with the thread clock divider at 2, so SCL runs at about 263 kHz
  (Fast-mode) instead of about 526 kHz; the core on its own 48 MHz clock,
  which its shipped `i2cSlave_define.v` assumes (`CLK_FREQ` 48), and its
  shipped address `0x3C`. SDA and SCL are open drain with pull-ups in the
  testbench; `myReg4` to `myReg7` tied to 0.
- **`lin`:** chip clock 2 MHz, `dmx_tx.hex` through `LinMaster` at
  19,200 baud (104 clocks a bit, 19,231 baud), as `test_lin` sends it but
  slower clocked so that a bit fits the injector's 255-cycle window.
  Decoder `uart:rx=lin:baudrate=19200,lin` (8N1, LIN 2 checksum), as
  `test_lin` stacks it.
- **`dmx`:** chip clock 10 MHz, `dmx_tx.hex` through `DmxTx`, 250 kbit/s,
  40 clocks a bit. Decoder `dmx512` with its defaults, given each capture
  from its first sample.

## Frames

The firmware is the repository's own image for each protocol, unchanged.

| Receiver | The frame the firmware sends | The positions swept |
|---|---|---|
| `u16550` | round 1's SBUS message (25 bytes, channels `992 1500 172 992 1811 172 992 992 1200 800`, then six of `992`) | every bit time of bytes 0 to 7 (96 positions), as round 1 |
| `ueuart` | the 16 ASCII bytes `The quick brown ` | every bit time of every character: start, 8 data, stop (160 positions), as round 1 |
| `fpgacan` | standard frame, identifier `0x123`, 3 data bytes `01 02 03` | every bit time on the wire, stuff bits included, from start of frame to the last bit of end of frame, as round 1 |
| `spi` | one selection carrying the 4 bytes `5A A5 3C C3` | every bit time of the 32 data bits on MOSI |
| `i2cslave` | a write to address `0x3C` of the 3 bytes `00 5A A5` (register pointer 0, then two data bytes) | SDA in each SCL period: START, 7 address bits and R/W, ACK, 3 x (8 data bits and ACK), STOP (38 positions) |
| `lin` | break, sync, identifier `0x23` (protected `0xA3`), data `11 22 33 44`, checksum `0xB1`, as `test_lin` | every bit time of the 7 characters after the break and its mark: start, 8 data, 2 stop (the firmware sends two), 77 positions |
| `dmx` | break, mark after break, start code `00`, slots `5A A5 3C C3` | every bit time of the 5 characters: start, 8 data, 2 stop (55 positions) |

For `lin` and `dmx` the break and the mark after it are not swept: they
are runs of one level many bit times long, so most of their positions
would be unreachable (O above 255).

For `spi` a bit starts when the controller sets MOSI for it: half an SCK
period before the SCK rising edge that samples it. For `i2cslave`, data
and ACK bits start where the firmware drives SDA ahead of the SCL rise (in
round 1, seven thread ticks before it; here that is 14 clocks), and START
and STOP at their SDA transitions, as in round 1's deviation 3, scaled by
the divider.

Positions are numbered from 0 at the first bit swept.

## Faults

The same two fault types as round 1, made by the injector alone with the
firmware unchanged:

- **Flip.** The pad is inverted for exactly one bit time, starting where
  the bit starts. K is the number of edges of the pin register (either
  direction) up to and including the last one at or before the bit's
  start; O is the number of clocks from that edge to the bit's start; D is
  one bit time.
- **Hold.** The edge that starts the bit is held back by 60% of a bit time
  (O = 0, D = 60% of a bit time rounded to the nearest clock). It applies
  only where the bit starts with an edge on the wire; elsewhere the cell
  is "no edge" and not counted.

| Receiver | Pin | Bit time (clocks) | Flip D | Hold D |
|---|---|---:|---:|---:|
| `u16550` | P0 | 100 | 100 | 60 |
| `ueuart` | P0 | 40 | 40 | 24 |
| `fpgacan` | P1 (TXD) | 40 | 40 | 24 |
| `spi` | P1 (MOSI) | 40 | 40 | 24 |
| `i2cslave` | P0 (SDA) | 38 (the modal SCL period) | 38 | 23 |
| `lin` | P0 | 104 | 104 | 62 |
| `dmx` | P0 | 40 | 40 | 24 |

The settings come from the clean run's record of the pin register's
edges. A position is **unreachable** if it needs K above 255, or O or D
above 255 clocks; it is marked so and not counted. On the open-drain I2C
pin the injector inverts what the pad drives, as the RTL defines it.

## Runs

As round 1. Each point (receiver, position, fault) is one sequence on the
chip's RTL, simulated with cocotb and Icarus Verilog:

1. reset the chip and the receiver, load the firmware, configure both;
2. a clean frame, which the receiver must take correctly;
3. arm the injector with the point's settings, then the same frame again;
4. after the line has been idle long enough for the receiver to finish
   (CAN: 3 frame times; the others: at least 20 bit times), the same frame
   a third time with the injector disarmed.

Several points may share one simulation, back to back, as long as each
point's step 4 passes; a point whose step 4 fails ends that simulation,
and the next point starts again from reset. The simulation is
deterministic, so each point runs once.

The record of each run keeps the injector's status after step 3 (fired,
overlap), every error output of the receiver, what it delivered, and the
wire.

The bench is round 1's (`scorecard/`), extended, not forked. Round 2's
records go to `scorecard/results2/`, with the tool versions from
`test/tool_versions.py` and `run.json` as `scorecard/run.py` writes it.
At most 10 workers.

## Outcomes

The same classes as round 1, with round 1's names and definitions. Each
counted point gets exactly one, taken in this order:

1. **Receiver hung** (shown in the documents as **failed follow-up**, as
   round 1 does): step 4's clean frame is not taken correctly.
2. **Caught:** the receiver reports an error for the faulted frame by its
   own means:
   - `u16550`: any LSR value read during the frame with overrun, parity
     error, framing error or break interrupt set (LSR bits 1 to 4);
   - `ueuart`: an `rx_err_o` pulse during the frame;
   - `fpgacan`: the core does not acknowledge the faulted frame (its
     `can_tx` never goes dominant during the capture). Withholding the
     acknowledgement is the only signal this core has, and the response
     CAN specifies for a receiver whose CRC does not match, so it counts as
     caught, as round 1 counted USB's missing handshake;
   - `spi`: never; the core has no error output;
   - `i2cslave`: never; the core has no error output;
   - `lin`: the UART decoder reports a frame error, or the LIN decoder
     reports a bad identifier parity, an invalid checksum or its "Error"
     state, anywhere in the faulted capture;
   - `dmx`: the decoder reports any of its errors anywhere in the faulted
     capture.
3. **Silently accepted:** no error, and what the receiver delivered
   differs from what the firmware was told to send (different bytes, an
   extra or missing byte, a different identifier, register address or
   length).
4. **Missed:** no error, and the receiver delivered nothing for the faulted
   frame.
5. **No effect:** no error, and the receiver delivered exactly what the
   firmware was told to send.

What is compared, per receiver:

- `u16550`: the bytes read from the receive buffer, against the 25
  message bytes;
- `ueuart`: the delivered bytes, against the 16 characters;
- `fpgacan`: the identifier and the data bytes delivered, against `0x123`
  and `01 02 03`;
- `spi`: the delivered bytes, against `5A A5 3C C3`;
- `i2cslave`: the list of register writes (address, data), against
  `(0, 5A), (1, A5)`;
- `lin`: the identifier, data bytes and checksum decoded, against `0x23`,
  `11 22 33 44`, `0xB1`;
- `dmx`: the start code and slot values decoded, against `00 5A A5 3C C3`.

"No effect" is not a failure. Cells that are "unreachable" or "no edge"
are shown in the heatmap and left out of every percentage.

## Controls

As round 1. These must pass before a receiver's sweep counts:

- **Clean gate.** 10 clean frames in a row, each one "no effect".
- **Null injection.** At every reachable position, the injector armed with
  D = 0. Every point must be "no effect".
- **Firing.** Every faulted run must end with the injector's fired flag
  set and overlap clear. A run with overlap set is a planning error: it is
  fixed and the receiver's whole sweep runs again, and the deviation log
  says so.

If a receiver fails the clean gate at the configuration above, one
fallback each is allowed and logged: `ueuart`, `fpgacan` and `spi` at half
the bit rate (80 clocks a bit; for `fpgacan`, parameters 59, 8 and 12).
The others have no fallback. If a receiver still fails, it is dropped and
reported as dropped, with the reason.

## Reporting

`docs/scorecard2.md` will give, for each receiver, a heatmap (position by
fault type, each cell coloured by outcome, unreachable and "no edge" cells
marked), a summary table in round 1's format, the commands that reproduce
it, and the deviation log. Every point is reported, including misses,
silent acceptances and failed follow-ups. If a bug in the sweep is found
after results exist, it is fixed, the affected receiver's whole sweep runs
again, and both the fix and the old numbers go in the deviation log.

A failed follow-up, a silent acceptance where a core claims to check, a
hang, or anything else that looks like a defect rather than a design
limit, is reproduced standalone with no chip, firmware or injector, from
frames built from the protocol's specification, as
`test/third_party/can/repro/` does, before it is reported as a defect of
the core; the upstream tracker and forks are then searched for earlier
reports.

## Predictions

Written now, scored in `docs/scorecard2.md`. They are not pass marks.

| Receiver | Flip | Hold |
|---|---|---|
| `u16550` | Caught for every data and parity bit (even parity sees any single flip) and every first stop bit (framing error). A flipped second stop bit is not checked by a 16550 (it checks the first stop bit only); it starts the next character early, so the error, if any, shows on the next character. Start bits caught or missed. Caught at 90% or more overall. | Caught wherever the 60% hold covers the bit's mid-point sample, which is every data or parity bit that starts with an edge. |
| `ueuart` (no parity) | As round 1's UART: every data bit silently accepted; every stop bit caught (`rx_err_o`); start bits mostly caught (start high at its mid-point), some silently accepted. | Data bits silently accepted where the hold covers the mid-point sample (all eligible ones); start and stop bits as for flips. |
| `fpgacan` | Caught (no acknowledgement) at 90% or more of the counted positions from start of frame to the CRC delimiter. No effect in the acknowledge slot. No effect for flips after the ACK slot (ACK delimiter, end of frame): the core has delivered the frame by then and checks no form there. | Mostly no effect (75% sample point after a 60% hold; falling edges resynchronise). The SOF hold not predicted. |
| `spi` | Every flip silently accepted. | Every eligible hold silently accepted: MOSI changes half a period before the sampling edge, and the 60% hold lasts past it. |
| `i2cslave` | Caught never. Address bits missed; R/W missed (a read, no write); data bits silently accepted (a flip in the first data byte moves the writes to other registers); ACK flips no effect (the core drives the ACK low anyway); START and STOP flips missed or cut short. | As round 1's I2C: holds of bits that change while SCL is low cross the SCL rise and make a START or STOP, so most holds lose or cut the write. |
| `lin` | Caught for every flip of a data, identifier or checksum bit (the checksum covers all of them, the parity also the identifier); sync flips caught; start and stop flips caught by frame errors or by the misframing they cause. Caught at 90% or more. | Caught wherever the hold covers the UART decoder's mid-bit sample. |
| `dmx` (no checksum) | Every data bit silently accepted; stop bits caught ("Invalid stop bit"); start bits caught or silently accepted. | Data bits silently accepted (the decoder takes the majority level over the bit, and the hold makes 60% of it the previous level); start and stop bits as for flips. |

## What this will not show

- Only digital faults on one pin: whole clock cycles, no voltages, edge
  rates or noise.
- Simulation of RTL, not silicon. The chip is designed for tapeout and has
  not been fabricated.
- Each receiver as configured above. Other settings (another sample point,
  another filter, parity off, another clock) could change its row.
- How good the receivers are in general. The scorecard says what each one
  did with these frames and these faults.
