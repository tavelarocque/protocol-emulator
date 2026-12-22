# FPGA-CAN

Test only, not part of the chip. Used by round 2 of the injector scorecard
([docs/scorecard2-prereg.md](../../../docs/scorecard2-prereg.md)).

- [WangXuan95/FPGA-CAN](https://github.com/WangXuan95/FPGA-CAN/tree/49e4413d2cd74747e42d00c2f079e4d8253147b3) at `49e4413d2cd74747e42d00c2f079e4d8253147b3` (2023-09-15), checked 2026-12-21.
- Unmodified `RTL/*.v` and `LICENSE` (GPL 3).
- Its top module is called `can_top`, like the OpenCores controller in
  [../can/](../can/); the scorecard compiles one or the other, never both.
