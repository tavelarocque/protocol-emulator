# fsi at 40 MHz

2.5 MHz leaves eight clocks per half. The transmit loop issues
seven or eight instructions for a regular bit. Field boundaries can
use all 16. Start building the command in the high half before START.
Keep the census operation, address and write data words and CRC feed.

The old receiver assembled the echoed ID and status together, then
masked the ID. Clock past the two ID bits and collect only the status.
This leaves enough time for the ACK and access-size branches. Read
data at offset four and push the original status and data format.
Count the four response CRC clocks and 20 idle clocks before restarting.
