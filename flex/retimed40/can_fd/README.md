# can_fd at 40 MHz

500 kbit/s and 2 Mbit/s give 80 and 20 clocks. A timed WAIT
on the rate pin adds 60 ticks on the nominal path. The longest fast
refill path uses all 20 instructions. A decrement now tests for no
more data at the same time. Read back the stuff counter into OSR
before the first fixed bit to save one more tick.

The census base and extended layouts, DLC mapping, stuff count, CRC-17
and ACK result stay intact. P1 holds the rate and P2 to P7 count stuff.
The BRS and delimiter slots last 68 and 32 clocks on a switch.
Sample ACK at +40. A missing ACK adds six dominant bits. The first SOF
stays at cycle 2000 and each following SOF follows the intermission.
