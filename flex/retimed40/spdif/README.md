# spdif at 40 MHz

At 48 kframes/s each bit takes 13.021 clocks. A UI takes 6.510.
With the judge's 1000 ppm and one-clock displacement before rounding,
one, two and three UI occupy 4 to 9, 11 to 16 and 17 to 22 clocks.
Sample at +9 and arm WAIT at +11. Six or seven instructions handle
a regular bit. The old receiver needed 14 clocks to rearm.

Restore the saved eleven bits in ISR and shift in parity status and
preamble flags. This cuts four clocks off the census packing path.
Both words still go to RX0. The locked receiver waits for the first
preamble transition at +16. The initial hunt saves polarity before
timeout and verifies both long pulses of B. A WAIT at +18 can catch
a 17-clock pulse one clock late. The next decision at +10 still
separates one and two UI. Five UI span at least 30 clocks, so the
next two UI after such a short pulse take at least 13 clocks.
