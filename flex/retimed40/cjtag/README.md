# cjtag at 40 MHz

One 1 MHz TCKC period takes 40 clocks. Each side-set half takes
20. The repeating shift path issues four instructions per low half
and four to six per high half. One OScan1 packet takes 120 clocks.
The scan dispatcher fits inside the high half before a new header.

Keep the census startup at cycle 1000 and both escape edge counts.
Shorten the escape spacings and both halves of every scan slot from
the old 50-clock grid. Keep the host scan header, inverted TDI chunks
and returned TDO words. TDO is released at +1 and sampled at the rise.
