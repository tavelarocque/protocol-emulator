# dshot at 40 MHz

600 kbit/s needs 200/3 clocks per bit. Use divider 1 in place of 2.
The judge has no divider requirement. Three cells take 67, 66 and 67
clocks. Five or six instructions per bit give edges at 0, 25 and 50.
The rise error and fall error stay within one third of a clock.

Keep the census reversal of the 11-bit value and telemetry flag. Read
the checksum during the first checksum high pulse. Four triplets send
the payload. A final triplet and one more pulse send the checksum.
