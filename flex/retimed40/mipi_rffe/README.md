# mipi_rffe at 40 MHz

2.5 MHz gives 16 clocks. Each half uses eight. The ordinary TX
and RX loops issue four instructions each. The parity cell has to
choose from eight states. A chain of single decrements replaces the
census test and decrement pairs. Even the longest path fits in 16.

Keep the header, address and payload layout for all seven commands.
The SSC starts at cycle 400. The chip releases the read park at +14
and takes over the last park at +8. Six idle periods precede the next
SSC. Parity uses polynomial 1 with initial value 1.
