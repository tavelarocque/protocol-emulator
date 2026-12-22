# ac97 at 40 MHz

BIT_CLK at 12.288 MHz gives 3.255 clocks on average, three or four
per bit. Every slot uses WAIT and one or two instructions. The shortest
path skips both high ticks. The longest still catches the next rise.
SYNC and data change two clocks after a fall, before the next one.

The census four-instruction paths are split across padding slots.
Branch on command versus read to emit tag bit 13 directly. Fetch the
next word in bit 18 and use bit 19 for loop control. Count the empty
slots in groups of 31, 32, 32, 32 and 32 before the next SYNC.
CTRL, DATA, LEFT and RIGHT are unchanged.
