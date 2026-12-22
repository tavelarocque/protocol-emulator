# lfast at 40 MHz

5 Mbit/s leaves eight clocks. The old ten-clock sync and field
loops now use eight. Two instructions send each ordinary bit. Five
fit at the header boundary and three shift each CRC bit. The initial
zero ISR and Y start at cb to drive low before the first idle wait.

The census command classifier, tag and channel packing are retained.
Each data word is still 16 bits. A timed wait on low P0 inserts 301
clocks before preparation, inside the 160 to 1,600 clock gap.
