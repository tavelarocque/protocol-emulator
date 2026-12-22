# SPI mode 2, checked

[`spi_mode2.s`](../spi_mode2.s) is the SPI controller for mode 2: the clock
idles high and both ends sample on its falling edge. With modes 0, 1 and 3
beside it, the chip has a controller for each of the four.

[`check.py`](check.py) runs it on the reference model against a simulated
device, and hands the pins to two judges: one written there from the
definition of the mode, and sigrok's SPI decoder set to mode 2.

```
dune build && python3 examples/spi_mode2/check.py
```

It sends 125 bytes each way in 23 sessions at ten bit rates, inverts one
MOSI bit on the wire to show that sigrok's reading follows it, and plants
eight bugs in the program or its settings. All eight are caught, seven of
them by sigrok as well.

`dune runtest` runs it too, where it uses sigrok if `sigrok-cli` is
installed. CI runs it again with sigrok required. The mode has no chip-level test: the other three modes do
([`test/test.py`](../../test/test.py)), and the RTL is checked against the
reference model on every cycle. Its planted bugs are not in the project's
total.
