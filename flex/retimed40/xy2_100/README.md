# xy2_100 at 40 MHz

2 MHz gives 20 clocks. The census 12/13 split becomes 10/10,
with CLK on side-set. The inner loop issues ten instructions per pair
of axis bits. Seven fit in the low half. Both data pins update on
the rise and SYNC can follow one clock later.

Keep X and Y as separate host words. CRC polynomial 2 tracks alternating
parities. The last OUT rotates them and tests for a new pair by autopull.
With no pair, finish the parity slot and hold the closing rise.
