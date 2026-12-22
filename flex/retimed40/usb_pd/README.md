# usb_pd at 40 MHz

At 270 to 330 kbit/s a bit takes 148.15 to 121.21 clocks. Even
allowing 0.25% drift and two 150 ns displacements, half a bit ends by
86.3 clocks and a whole bit takes at least 108.9. Sample at +98.
Both edges see the same input synchronizer delay.

The census receiver sampled at +122. Each polarity now takes 32 issued
instructions including 23 loop jumps. Delays put the next WAIT at +103.
P1 and P2 carry data and strobe. The unmodified thread 1 framer has
100 clocks of low strobe for its longest path (87 instructions). It
returns the original SOP, header, data and CRC status on RX1.
