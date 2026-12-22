# qspi at 40 MHz

The task sets windows. Two clocks per serial bit or quad nibble suffice
for OUT and a side-set jump or NOP. Byte handling extends some gaps.
The maximum allowed is 16 clocks between rises inside a transaction.

This adapts the census WREN and QPP loops. The page timer now loads
17 instead of 21. Its 34,817 iterations of four clocks plus eight clocks
of overhead give 139,276 clocks (3.4819 ms). The old 172,044 exceeded
4 ms. Address bytes and the last-byte flag are unchanged.
