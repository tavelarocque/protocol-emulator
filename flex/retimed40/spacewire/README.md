# spacewire at 40 MHz

At 10 Mbit/s the bit grid is four clocks. Each data bit needs
a pin write, a shift and a conditional jump. The fourth instruction
branches, counts or reads parity. Read CRC just after shifting bit 7,
before driving it. This frees one slot in the old five-clock handoff
for flag extraction, autopull and both branches.

The host still supplies bytes with EOP and EEP flags in bits 8 and 9.
The pin pair encodes the bit and its even or odd position. The CRC
register accumulates parity for the next character.
