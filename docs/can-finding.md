# A receive-buffer defect in the OpenCores CAN controller

In RTL simulation of the pinned version, the OpenCores CAN controller
can store a clean frame's data at the wrong offset. This happens when
the previous frame was abandoned with an error partway through. The
controller acknowledges the clean frame on the bus and raises a normal
receive interrupt. It hands the host the right identifier and length,
but some or all of the data bytes come from the abandoned frame.
Clearing one counter on error removes the effect in every case tried.

This defect is not new. Two users reported it on the OpenCores bug
tracker, in 2009 and in 2013, each with a patch. Neither patch was
applied, and the tracker still lists both reports as open
([Upstream](#upstream)). Here the injector scorecard ran into it again
independently, and the reproduction confirms it.

- Source: [freecores/can](https://github.com/freecores/can/tree/470f0e7ab174dfef01a05f5d5ad01f28f6f4dc17) at
  `470f0e7ab174dfef01a05f5d5ad01f28f6f4dc17` (2006-04-25), file
  [`rtl/verilog/can_bsp.v`](https://github.com/freecores/can/blob/470f0e7ab174dfef01a05f5d5ad01f28f6f4dc17/rtl/verilog/can_bsp.v), CVS revision 1.52 (2004-11-18). It is vendored
  unmodified as [test/third_party/can/can_bsp.v](../test/third_party/can/can_bsp.v),
  SHA-256 `2c3f6ed47e9f72a425c5b51980e2d0ac58640e540eb2b2a14ebe9dc2e5fc96e1`.
- Simulator: Icarus Verilog 13.0, `-g2005`. The tool versions are saved
  with the outputs in
  [out/versions.json](../test/third_party/can/repro/out/versions.json).
- Not run on an FPGA or in silicon. No later upstream revision exists;
  [Upstream](#upstream) lists the copies checked.

## How it was found

The [injector scorecard](scorecard.md#can-rejected-the-damaged-frame-then-returned-the-wrong-bytes-for-a-clean-one)
damaged a frame sent by the chip's firmware. The controller rejected the
damaged frame, as it should. Then, in ten runs (nine one-bit flips and
one held start-of-frame edge), it returned the wrong bytes for the clean
follow-up frame. The chip, its firmware and
the injector all sat in that loop, so the defect could have been ours. The
reproduction below removes all three.

## The code

The controller collects data bytes in an 8-entry buffer `tmp_fifo`,
indexed by `byte_cnt`
([lines 1017 to 1032](../test/third_party/can/can_bsp.v#L1017-L1032)):

```verilog
always @ (posedge clk or posedge rst)
begin
  if (rst)
    byte_cnt <= 3'h0;
  else if (write_data_to_tmp_fifo)
    byte_cnt <=#Tp byte_cnt + 1'b1;
  else if (sample_point & go_rx_crc_lim)
    byte_cnt <=#Tp 3'h0;
end

always @ (posedge clk)
begin
  if (write_data_to_tmp_fifo)
    tmp_fifo[byte_cnt] <=#Tp tmp_data;
end
```

`byte_cnt` clears only at reset or at the end of a CRC sequence
(`go_rx_crc_lim`). An error frame (`go_error_frame`,
[line 717](../test/third_party/can/can_bsp.v#L717)) leaves it where it
was. When the frame is copied into the receive FIFO, the data always
start at slot 0 ([line 1390](../test/third_party/can/can_bsp.v#L1374-L1392)):

```verilog
default : data_for_fifo = tmp_fifo[data_cnt - {1'b0, header_len}]; // data
```

So if an error stops a frame after k data bytes, the next frame writes its
bytes from slot k, while the FIFO reads them from slot 0. Its own CRC
sequence then clears `byte_cnt`, so the frame after that is stored
correctly.

## Reproduction

[test/third_party/can/repro/](../test/third_party/can/repro/) contains a
standalone testbench with no chip, firmware or injector. It configures the
vendored controller over its default 8051-style bus:

- PeliCAN mode with an open acceptance filter;
- 40 system clocks per bit, 20 time quanta per bit, sampling at 75%.

It then bit-bangs CAN 2.0A frames straight onto `rx_i`. The testbench
computes them from the specification: CRC-15 (polynomial `0x4599`), bit
stuffing, delimiters, the ACK slot and EOF. The bus is a wired AND of the
testbench and the controller's `tx_o`, so the controller drives its own
ACK and error flags. The testbench behaves as a compliant transmitter. If
it reads dominant while sending recessive, it sends an error flag and
stops.

1. **Damaged frame.** ID `0x123`, DLC 8, data `11 22 33 44 55 66 77 88`
   with byte K set to `00`. One wire bit is inverted: the stuff bit after
   the run of five 0s in byte K. The controller sees six equal bits and
   raises a stuff error. That is ECC `AA`: stuff error, while receiving,
   in the data field.
2. **Clean frame.** ID `0x456`, DLC 3, data `A1 B2 C3`.

A second case models a transmitter that falls silent. Frame 1 is ID
`0x123`, DLC 4, data `11 22 33 44`. The transmitter stops driving at the
first bit of the CRC sequence, and the controller raises a stuff error in
the CRC sequence (ECC `A8`). The scorecard saw both codes.

Run it with `test/third_party/can/repro/run.sh`. It needs `iverilog`, and
optionally `sigrok-cli` (the command line of sigrok, an open-source
logic-analyser suite whose decoders other people wrote). It exits non-zero if any run prints `FAIL` or
`TIMEOUT`, or if any result differs from the ones below. The full output is
saved in [out/all.txt](../test/third_party/can/repro/out/all.txt). Each run
writes the files in `out/` again, and the time stamps in three of them
change; `git checkout test/third_party/can/repro/out` puts them back.

### Results

In every run the testbench checks the following, and none of these checks
failed:

- the damaged frame raised a bus-error interrupt with a stuff-error code
  and stored nothing;
- the controller acknowledged the clean frame, raised a receive interrupt
  and stored exactly one message, with header `03`, ID `0x456`, DLC 3.

| Frame 1 stopped | `byte_cnt` after frame 1 | Stored data, vendored `can_bsp.v` | Stored data, patched copy |
|---|---:|---|---|
| in data byte 0 (control) | 0 | A1 B2 C3 | A1 B2 C3 |
| in data byte 1 | 1 | **11** A1 B2 | A1 B2 C3 |
| in data byte 2 | 2 | **11 22** A1 | A1 B2 C3 |
| in data byte 3 | 3 | **11 22 33** | A1 B2 C3 |
| in data byte 4 | 4 | **11 22 33** | A1 B2 C3 |
| in data byte 5 | 5 | **11 22 33** | A1 B2 C3 |
| in data byte 6 | 6 | **C3 22 33** | A1 B2 C3 |
| in data byte 7 | 7 | **B2 C3 33** | A1 B2 C3 |
| in the CRC sequence, DLC 4 | 4 | **11 22 33** | A1 B2 C3 |

For K = 6 and 7 the clean bytes wrap around the 8-entry buffer, so a clean
byte lands in slot 0 or 1. In the CRC case, every byte the host receives
comes from the rejected frame. Each time, the controller acknowledged the
clean frame on the bus, so the sender had no reason to retransmit it.

The testbench prints every `tmp_fifo` write. For K = 1 on the vendored
file:

```
   19675 ns  tmp_fifo[0] <= 11
  after frame 1: IR=80 ECC=aa RMC=0 byte_cnt=1
   50155 ns  tmp_fifo[1] <= a1
   53355 ns  tmp_fifo[2] <= b2
   56555 ns  tmp_fifo[3] <= c3
  acknowledged by the controller: yes
  after frame 2: IR=01 RMC=1 byte_cnt=0
  stored: info=03 ID=456 data=11 a1 b2
```

The waveforms for K = 1 are
[out/original.vcd](../test/third_party/can/repro/out/original.vcd) and
[out/patched.vcd](../test/third_party/can/repro/out/patched.vcd). They hold
the bus, the 8051 bus, `byte_cnt`, `tmp_data`, the eight `tmp_fifo` slots,
`data_cnt`, `data_for_fifo` and the error strobes.

### Outside decode of the frames

[decode.py](../test/third_party/can/repro/decode.py) passes the simulated
bus to sigrok's CAN decoder (sigrok-cli 0.7.2). It splits the trace at bus
idle and decodes each frame separately, because that decoder does not
recover from an error frame. The decoder reads frame 1 as ID `0x123`,
DLC 8, then stops at the error. It reads frame 2 as ID `0x456`, DLC 3,
data `A1 B2 C3`, with an ACK, and the clean frame's CRC sequence is
`0x33f9`. That decoder version checks neither CRC nor stuffing. Two
checks cover the CRC instead. First, the controller accepted the frame
without a CRC error. Second, the testbench's CRC algorithm gives `0x059E`
for the ASCII string `123456789`, the catalogued check value for
CRC-15/CAN.

## Upstream

Checked on 2026-12-20. Nothing was posted, filed or commented anywhere.

- **[OpenCores issue #18](https://opencores.org/projects/can/issues/18)**,
  "byte count when recovering from error frame", opened 2009-01-20 by
  `svhb`, labelled Bug, still open. It says that after an error frame
  `byte_cnt` is not reset at the receiving nodes, "This gives wrong data in
  the received message". It proposes also clearing on `rx_dlc`.
- **[OpenCores issue #29](https://opencores.org/projects/can/issues/29)**,
  "Corrupted data, bug found", opened 2013-03-07 by `tionex`, labelled
  Request, still open. It quotes lines 1017 to 1026 and explains the
  defect: an error in the middle of the data leaves `byte_cnt` set, and the
  next frame writes at the wrong index. It proposes clearing on
  `go_rx_data` instead.
- [OpenCores issue #27](https://opencores.org/projects/can/issues/27)
  (2010-06-17, open) reports received FIFO messages with a byte missing
  or extra, with no diagnosis. Its author had commented on issue #18
  minutes earlier. It may be the same defect; that is not shown.
- **Not fixed upstream.** The OpenCores SVN trunk's `can_bsp.v` is
  byte-identical to the vendored file, with Last-Modified 2004-11-22. On
  [freecores/can](https://github.com/freecores/can/tree/470f0e7ab174dfef01a05f5d5ad01f28f6f4dc17) the last commit to the
  file is [`4575e19`](https://github.com/freecores/can/commit/4575e198240fb00298d521873eede8fda8085f0e)
  (2004-11-22), and `470f0e7` was still the head of `master` on 2026-12-21. That repository's three GitHub issues do
  not mention the defect, and it has no pull requests.
- **Not fixed in copies.** These copies keep the same clear condition,
  `else if (sample_point & go_rx_crc_lim)`, at the head of each default
  branch on 2026-12-21:
  - [dpiegdon/verilog-can `can_bsp.v` lines 684 to 691](https://github.com/dpiegdon/verilog-can/blob/0744cb837db7a55c21d9d546fde1f30fc26de00f/can_bsp.v#L684-L691)
    at `0744cb8` (2021-04-17);
  - [texane/can_controller `firmware/hdl/rtl/verilog/can_bsp.v` lines 1018 to 1025](https://github.com/texane/can_controller/blob/e19911235e64cf021d780dee7e05b2c57e15b5e9/firmware/hdl/rtl/verilog/can_bsp.v#L1018-L1025)
    at `e199112` (2016-03-03);
  - [joaopedrobuzattim/SJA1000-FD-Receiver `hdl/can_bsp.sv` lines 921 to 928](https://github.com/joaopedrobuzattim/SJA1000-FD-Receiver/blob/e6dadddf00c1e969e42e2e9ebff27d2c053fa72b/hdl/can_bsp.sv#L921-L928)
    at `e6daddd` (2025-07-30), which widens the counter to 6 bits;
  - [otto-tom/can_axi4lite `hw_patches/can_bsp.patch`](https://github.com/otto-tom/can_axi4lite/blob/4f206343262a0032643138148753c057cb408f8e/hw_patches/can_bsp.patch)
    at `4f20634` (2025-03-04), whose one hunk against `can_bsp.v` changes
    only an address width.

  A research pass reported more forks and derivatives with the same code,
  including CTU's `sja1000-fdtol`. Only the four above were checked by hand.
  GitHub code search needs a sign-in and was not used, so other copies may
  exist.
- **Both upstream patches work.** Each was applied in turn to a copy of
  `can_bsp.v` and run through the reproduction. Like the patch below, each
  stores `A1 B2 C3` in all nine cases.

## The patch

[repro/can_bsp_patched.v](../test/third_party/can/repro/can_bsp_patched.v)
is a copy of the vendored file with one line changed. The vendored
original is untouched.

```diff
-  else if (sample_point & go_rx_crc_lim)
+  else if ((sample_point & go_rx_crc_lim) | go_error_frame)   // repro patch: also clear on error
```

With it, all nine cases store `A1 B2 C3`. The patch is a demonstration and
has not been reviewed as a fix. Clearing `byte_cnt` at start of frame would
also cover any path that abandons a frame without an error frame. Entering
reset mode partway through a frame may be one such path; it was not
examined.

## What this does and does not show

- It shows the defect in RTL simulation of the pinned version, in PeliCAN
  mode, for stuff errors in the data field and the CRC sequence. Other
  error types (bit, form, ACK) take the same `go_error_frame` path and the
  same counter, by reading the code. They were not run.
- Basic CAN mode shares `byte_cnt` by reading the code, but was not run.
- The defect needs an error after at least one data byte is stored and
  before the CRC sequence ends, with the number of stored bytes not a
  multiple of 8. It affects one frame, the next one received. The table's
  K = 0 row is the control.
- It is not a new discovery. It is an independent rediscovery, by
  fault injection, of a defect reported upstream in 2009 and 2013 and
  never fixed. The reproduction adds a demonstration with no chip in the
  loop, and a test of the upstream patches.
