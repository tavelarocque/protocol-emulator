# flexray at 40 MHz

10 Mbit/s gives four clocks per cell. Ordinary OUT and branch take
two instructions. The CRC loop and header handoffs use all four.
The census five-clock loop had ten clocks across both BSS bits.
Here the tails of bytes 1 and 4 do length bookkeeping, leaving eight
clocks per BSS pair. Page 1 handles payload pairs and the CRC trailer.

The four header words and packed payload are unchanged. The host
provides the header CRC. The engine computes the channel A frame CRC.
