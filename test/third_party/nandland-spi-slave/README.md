# nandland SPI slave

Test only, not part of the chip. Used by round 2 of the injector scorecard
([docs/scorecard2-prereg.md](../../../docs/scorecard2-prereg.md)).

- [nandland/spi-slave](https://github.com/nandland/spi-slave/tree/e12af3489df78d30dd745b00d163a3848bdcea69) at `e12af3489df78d30dd745b00d163a3848bdcea69` (2022-01-31), checked 2026-12-21.
- Unmodified `Verilog/source/SPI_Slave.v` and `LICENSE` (MIT).
- Icarus Verilog needs `-g2012` for it: it drives `o_SPI_MISO`, declared
  `output reg`, with a continuous assignment, which Verilog 2005 does not
  allow. No change to the source.
