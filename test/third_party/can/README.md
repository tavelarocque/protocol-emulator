# OpenCores CAN Protocol Controller

Test only, not part of the chip.

- [freecores/can](https://github.com/freecores/can/tree/470f0e7ab174dfef01a05f5d5ad01f28f6f4dc17) at `470f0e7ab174dfef01a05f5d5ad01f28f6f4dc17`
- Unmodified `rtl/verilog/*.v` and `bench/verilog/timescale.v`, flattened.
- LGPL 2.1 or later, as stated in the source headers. Upstream has no
  standalone licence file. The included LGPL 2.1 text is from GLib 2.90.2
  (`LGPL-2.1-or-later.txt`).

`repro/` holds a standalone testbench for the receive-buffer defect in
[docs/can-finding.md](../../../docs/can-finding.md). It leaves these files unmodified.
