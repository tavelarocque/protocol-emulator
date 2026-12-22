# OpenCores i2cSlave

Test only, not part of the chip. Used by round 2 of the injector scorecard
([docs/scorecard2-prereg.md](../../../docs/scorecard2-prereg.md)).

- [freecores/i2cslave](https://github.com/freecores/i2cslave/tree/ffe84e97cf28f93a82f8d1fc56c48c33921867e3) at `ffe84e97cf28f93a82f8d1fc56c48c33921867e3` (2009-01-28), checked 2026-12-21. Steve Fielding's OpenCores project.
- Unmodified `rtl/i2cSlave.v`, `rtl/i2cSlave_define.v`,
  `rtl/serialInterface.v`, `rtl/registerInterface.v` and `rtl/timescale.v`.
  The shipped defines are used as they are: address `0x3C`, `CLK_FREQ` 48.
- LGPL 2.1 or later, as stated in the source headers. Upstream has no
  standalone licence file. The included LGPL 2.1 text is the same file as
  [../can/COPYING.LESSER](../can/COPYING.LESSER).
