# Receiver scorecard

Use the project's cocotb environment, Icarus Verilog 13, sigrok-cli and
the pinned decoders in `test/extra_decoders`. From the worktree root,
with the virtual environment active, run the following commands.

```sh
cd scorecard
python verify.py
python run.py --jobs 16
python verify.py
```

The first command after changing directory audits the saved smoke records
without simulation. The runner repeats the ten-frame gates and the smoke
sample by default. Use `--receivers can uart` to limit receivers,
`--gate-only` for calibration or `--reuse-gate` to use recorded gates.
A failed gate automatically tries the permitted CAN or UART fallback once.
Log any fallback or failure in [the deviation log](../docs/scorecard.md).
The full run, outside Phase A, requires explicit `--full` on both scripts.
Runs replace matching JSON files. Preserve earlier records before rerunning.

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
