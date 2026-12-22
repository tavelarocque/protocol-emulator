# FPGA-CAN bit timing, standalone

Written for the review of scorecard round 2
([docs/review-scorecard2.md](../../../../docs/review-scorecard2.md)). It
uses no chip, no firmware and no injector. It drives the vendored core in
`..`, unmodified, with CAN 2.0A frames built from the specification
(CRC-15, bit stuffing, ACK, EOF) on a wired-AND bus.

- `tb_timing.v` runs the FPGA-CAN core at 10 MHz, 40 clocks a bit. By
  default it uses the scorecard's parameters (PTS 29, PBS1 4, PBS2 6).
  `run.sh` also runs it at the proportions of the core's README table
  (27, 4, 8). Frame 0 is the scorecard's frame (identifier 0x123, data
  `01 02 03`). Frame 1 (data `83 C0`) has the longest gap CAN allows
  between recessive-to-dominant edges, ten bit times. The testbench moves
  one edge late or early by whole clocks, or changes the transmitter's bit
  time by a clock offset, at four phases against the core clock.
  `+trace` prints every sample point of one frame.
- `tb_reference.v` gives the same frames to round 1's OpenCores controller
  (`../../can/`, unmodified), as a receiver that resynchronises as the
  CAN specification describes. It uses the same bit time and sample point:
  BRP 0 (one time quantum is two clocks), TSEG1 14, TSEG2 5, sample after
  30 clocks. The synchronisation jump width (SJW) is 4 time quanta, the
  most CAN 2.0 allows, and 1 for the setting round 1 used.
- `run.sh` builds both, runs them with up to 8 simulations at once, writes
  the logs and two traces to `out/` with the tool versions in
  `out/versions.json`, and exits non-zero if any result differs from the
  expected one. It also checks that the 14 holds scorecard round 2 records
  as caught are exactly the 14 falling edges of frame 0.

## Results (RTL simulation of the pinned version)

| Test | FPGA-CAN 29/4/6 | FPGA-CAN 27/4/8 | OpenCores, SJW 4 | OpenCores, SJW 1 |
|---|---|---|---|---|
| One falling edge late, smallest delay that loses frame 0 | 10 clocks at every edge | 12 clocks | 11 clocks at SOF, 29 at every other edge | |
| Falling edge 24 clocks late (the scorecard's hold) | lost at all 14 edges | | lost at SOF only | |
| One rising edge late, smallest losing delay | 31 clocks | 29 clocks | | |
| One falling edge early, smallest losing advance | 10 clocks | 12 clocks | | |
| Clock offset, frame 1, largest with no loss | 1.55% | 2.00% | 2.50% | 0.75% |
| Clock offset, frame 0, largest with no loss | 2.00% | 2.60% | 3.15% | 0.65% |

The clock offset is the transmitter's against the receiver's, so 1.55% is
two nodes each about 0.78% off nominal. `out/trace_hold35.log` shows the
scorecard's hold 35: the core takes its sample for bit 36 inside bit 37.
`out/trace_offset.log` shows frame 1 from a transmitter 1.6% fast: the
core ignores the falling edge of bit 31, which arrives inside the four
clocks after its sample point, and its sample point slides into the next
bit.
