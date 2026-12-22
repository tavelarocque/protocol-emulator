# Receiver scorecard

From the worktree root with Python 3, audit the complete saved records and
regenerate the [report](../docs/scorecard.md) figures and table offline.

```sh
cd scorecard
python verify.py --full
python plot.py
```

For simulation, use the project's cocotb environment, Icarus Verilog 13,
sigrok-cli and the pinned decoders in `test/extra_decoders`. With the virtual
environment active, repeat the full experiment from `scorecard/`.

```sh
python run.py --full --jobs 16 --receivers can uart i2c usb sbus
python verify.py --full
python plot.py
```

Runs replace matching JSON files. Preserve earlier records before rerunning.
Omit `--full` on both the runner and verifier for smoke tests. Use
`--receivers can uart` to limit receivers, `--gate-only` for calibration or
`--reuse-gate` to use recorded gates. A failed gate automatically tries the
permitted CAN or UART fallback once. Log any fallback or failure in
[the deviation log](../docs/scorecard.md#deviation-log).

Each batch uses a separate Icarus build under `build/`. Default parallelism
leaves two CPUs free. A batch holds four points (one for USB). A failed
follow-up ends the process and any remaining points restart from reset.
The driver uses the suite's four-clock SPI half-period and loads unchanged
images. CAN queues one frame without arbitration retries. USB completes
GET_DESCRIPTOR on the first attempt at each transaction or stops on failure.
See the [USB and I2C qualifications](../docs/scorecard.md#deviation-log).

## Reading a record

`results/<receiver>/gate-*.json` holds the gate. The last frame supplies
`plan.json` so the initial USB VO value after reset cannot change K.
Each point has clean, armed and follow-up captures, the injector status,
the expected input, settings, outcome and elapsed seconds. The settings
`count`, `offset`, `length` are K, O, D. Run
`python classify.py results/can/flip-034.json` to reclassify a point.
`timing.json` includes the gate and all worker batch durations.

`wire` starts at cycle zero and records changes as pairs of chip clock
index and packed value. Bit 9 is the logical pin register, bit 8 the pad
register, bit 0 the observed target wire. Other bits in ascending order
are as follows.

| Receiver | Bits starting at 1 | Receiver evidence |
|---|---|---|
| CAN | receiver TX | PeliCAN IR, ECC, status, counters and raw receive buffers starting with frame information and identifier |
| UART | frame error, overrun | valid AXI transfers and latched errors |
| USB | D-, host drive, device drive, FSE0 | SIE receive status bytes, transmitted PIDs, EP0 FIFO writes, host answers |
| I2C | SCL, slave SDA release, slave SCL release, addressed | AXI transfers and bus_addressed |
| SBUS | unused | UART bytes and warnings, stacked channel annotations |

UART and I2C events carry valid above the data byte, with I2C last in bit
8 and valid in bit 9. USB events are sampled on the device clock and
timestamped in chip clocks. Only device status, handshake and request
bytes decide the USB verdict. Host descriptor readback is a diagnostic.
All frame times are in chip clocks. Wall times are in seconds.

For CAN, `ir` bit 7 is BEI. `ecc`, `sr`, `rxerr`, `txerr` and `rmc` are the
register values before draining the FIFO. `rmc_history` starts with RMC
and includes a fresh read after every CMR.RRB. Each entry in `delivered`
is one complete receive buffer. `tmp_writes` records the clock, temporary
byte index and data at each write, with `byte_cnt_before` and
`byte_cnt_after` bracketing the frame. These internal probes explain the
follow-up failures. Only the receiver's register interface decides the
CAN verdict.

For USB, bit 0 is D+ and bits 9 and 8 observe VO before and after injection.
The verifier checks both rails for the entire DATA0, including the two
SE0 bit times when FSE0 masks VO.

## Round 2

Round 2's receivers write to `results2/` and its figures to
`../docs/img/scorecard2/`. The [report](../docs/scorecard2.md) gives the
commands. Pass the round 2 receivers to `run.py` and `verify.py`, and `2`
to `plot.py`. One run cannot mix receivers from both rounds.

`wbuart` (ZipCPU `rxuart`) was added to round 2 after its results were
known ([addendum](../docs/scorecard2-addendum.md)). It runs on its own,
writes `results2/run-wbuart.json` and `results2/versions-wbuart.json`
instead of `run.json` and `versions.json`, and is drawn with
`python plot.py wbuart`. `python wbuart_evidence.py` breaks its row down
by bit kind and compares it with `u16550` cell by cell.

| Receiver | Bit 0 | Bits starting at 1 | Receiver evidence |
|---|---|---|---|
| u16550 | SBUS line before the inverter | unused | LSR reads with their clock, bytes read from RBR |
| ueuart | serial line | `rx_err_o` | delivered bytes |
| fpgacan | bus level | core TX | delivered identifier and data, `acked` |
| spi | MOSI | SCK, CS_n | delivered bytes |
| i2cslave | SDA | SCL, slave pulling SDA low | register writes, `host` firmware reports |
| lin, dmx | line | unused | sigrok annotations: `fields`, `errors`, `delivered` |
| wbuart | SBUS line before the inverter | `o_parity_err`, `o_frame_err`, `o_break` | delivered bytes, each `o_wr` with the three flags in that clock |

Events carry valid in their top bit. FPGA-CAN events are valid, last,
the 11-bit identifier and one data byte. i2cSlave events are valid, the
register address and the data byte. wbuart events are valid, break,
frame error, parity error and the data byte.

## sigrok's decoders on the saved frames

`sigrok_replay.py` replays the saved captures through sigrok's stock
decoders ([report](../docs/scorecard-sigrok.md)). Its records are in
`results-sigrok/`. These two need only Python 3.

```sh
python3 sigrok_replay.py --audit --summary   # add --batch 2 for round 2's frames
python3 check_inputs.py
```

`sigrok_can_remote.py` checks the CAN decoder on a remote frame and needs
sigrok-cli. `review-sigrok/` holds the independent reviewer's own scripts.
