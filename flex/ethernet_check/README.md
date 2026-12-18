# Independent digital 10BASE-T TX check

Run with Python 3.8 or newer. The checker uses only the standard library and
reads no project code. The self-test synthesizes half-cell levels from bytes
and uses zlib as a separate FCS oracle. The checker uses its own bitwise CRC.

From the repository root, with the simulation environment on PATH for make:

```sh
python3 flex/ethernet_check/selftest.py
(cd test && make COCOTB_TEST_MODULES=test COCOTB_TESTCASE=test_ethernet FST=-vcd)
python3 flex/ethernet_check/eth10_check.py test/tb.fst \
  --plus 'tb.uio_out[0]' --minus 'tb.uio_out[1]' \
  --oe-plus 'tb.uio_oe[0]' --oe-minus 'tb.uio_oe[1]' --pulses
```

The generic harness names the dump `tb.fst`. The override selects **text VCD**
despite that suffix. The parser reads Icarus-style VCD with one change per
line, exact hierarchical scalar or vector bit names, and optional active-high
enables. It combines simultaneous changes before evaluating differential drive.

For plain text, run `python3 flex/ethernet_check/eth10_check.py trace.txt`.
Use one change per line with increasing nanosecond timestamps. Commas or
spaces separate time, TD+ and optionally TD-. For example, the first three
bits of a preamble can start like this:

```text
0,0,0
5000,0,1
5050,1,0
5150,0,1
5250,1,0
```

With a pair, equal levels or both outputs disabled indicate idle. Active
halves must be complementary. With TD+ alone, low doubles as idle and the
initial low half-cell is invisible. The reported start then refers to the
first rising midpoint. Single-ended capture cannot verify the other pin or
distinguish a final low drive from idle. Include the return to idle in the
capture. Changes separated by more than 1 us form separate bursts.

Each frame produces one JSON line. Exit 0 requires at least one frame and
no failing frames. Exit 1 means a failed or absent frame, and 2 indicates
input or usage errors. Field conventions and checks follow
[IEEE 802.3 clauses 3, 4 and 7](https://lhcb.web.cern.ch/computing/DAQ/Event-Building/LHCb%20Eventbuilding%20Private/docs/802.3-2000.pdf)
and [clause 14](https://studylib.net/doc/27710632/ieee-computer-society---ieee-standard-for-ethernet--ieee-...).

* Intervals must be within 8 ns of 50 or 100 ns, allowing opposite 4 ns
  displacements. The worst deviation is the largest absolute interval
  residual in ns. The period is twice the elapsed time divided by the
  inferred number of half-cells. The rate check allows 100 ppm plus 8 ns
  total endpoint uncertainty. Every bit needs a midpoint transition.
* The 56 alternating bits and SFD must precede an octet-aligned frame of
  at least 64 bytes including FCS. Frame size excludes preamble and SFD.
  The type/length is numeric. Length values through 1500 separate data and
  pad. For EtherTypes the payload includes any pad. The FCS fields show the
  numeric reflected CRC in hex, with the low byte transmitted first.
* A positive TP_IDL hold must last at least 200 ns from the last rising
  transition and end in idle. This is the requested digital minimum.
  Analog voltage and pulse masks, cable effects, interframe spacing, and
  higher-layer protocol validity are outside the check.
* `--pulses` reports isolated 60 to 150 ns positive pulses and flags
  consecutive spacings outside 8 to 24 ms. These are candidate link pulses.
  The spacing diagnostic does not affect frame validity.
