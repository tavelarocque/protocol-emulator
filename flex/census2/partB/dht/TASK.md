# Task: AM2302 / DHT22 and DHT11 sensor reader firmware for the protocol emulator

You are writing firmware for a small programmable I/O chip, the protocol
emulator. You have never seen its source. Everything you may use is in this
directory:

- `isa.md`: the instruction set, its timing and the assembler syntax. It
  mentions files elsewhere in a repository (`model/...`, `hw/...`,
  `docs/info.md`); you do not have them and must not look for them.
- `pe_sim`: the assembler and a simulator of the chip (the reference model
  the hardware is checked against every cycle). `./pe_sim asm FILE.s`
  assembles; `./pe_sim run FILE.s -help` explains how to run a program on
  thread 0 with a configuration, pin modes and words pushed to the TX FIFO,
  and prints every change of the pins' outputs, with the cycle number.

Rules for this test, which is measuring how easy the chip is to program:
- Read only the files in this directory, and write only here. Do not open
  anything elsewhere on the machine (no repository, no other firmware, no
  searching the filesystem). Your general knowledge of the AM2302 / DHT22
  and DHT11 sensors and of similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that reads an Aosong AM2302 (sold as the DHT22) or a
DHT11 temperature and humidity sensor over its single data wire, the job
the microcontroller next to such a sensor does: on each request from the
host, send the start signal, receive the sensor's 40 bits, and hand the
five bytes to the host, or a flag if the sensor does not answer. The
chip's core clock is 1 MHz: one cycle is 1000 ns = 1 us, and the thread
may run every cycle. (The protocol's times are tens of microseconds and
its readings two seconds apart; at 1 MHz a run is a few million cycles.)

The receiver is a logic analyser's decoder for these sensors (sigrok's
`am230x`) together with a test that checks the timing below. Everything
you need to know is here.

### The pin

| Pin | Signal | Mode | Driven by |
|---|---|---|---|
| P0 | DATA, the sensor's data line | open-drain (`-mode 0=od`) | chip and sensor, in turn |
| P1 to P7 | unused | input (the default) | nobody |

The mode is required. DATA has a pull-up resistor: when nobody pulls it
low it reads 1. The chip writing 1 to P0 releases it; writing 0 pulls it
low. The line idles high.

### A reading

A reading is the following, in this order, with no other edge on the line.
All times are in microseconds, which here are cycles.

| Part | Who pulls the line | Line | How long |
|---|---|---|---|
| Start signal | the chip | low | 18000 to 20000 us |
| The chip releases the line; the sensor waits | nobody | high | until the sensor pulls low (see "When the sensor answers") |
| Response | the sensor | low | 75 to 85 us |
| | nobody (sensor released) | high | 75 to 85 us |
| Each of 40 bits | the sensor | low | 48 to 55 us |
| | nobody | high | 22 to 30 us for a 0, 68 to 75 us for a 1 |
| End | the sensor | low | 45 to 55 us |
| Then | nobody | high | until the next reading |

So a bit is a low phase followed by a high phase, and the bit's value is
told only by how long the high phase lasts. The 40 bits are five bytes,
each sent most significant bit first, in this order: humidity high byte,
humidity low byte, temperature high byte, temperature low byte, checksum.
The checksum is meant to be the low 8 bits of the sum of the other four,
but checking it is the host's job, not the firmware's: the firmware passes
on the fifth byte exactly as it arrived, right or wrong. What the bytes
mean (an AM2302 sends tenths of a percent and tenths of a degree, with the
top bit of the temperature as its sign; a DHT11 sends whole numbers in the
high bytes) is also the host's business, and the test sends any values.

The sensor's times in the table are the AM2302 datasheet's ranges. The
DHT11's datasheet gives its nominal values (80 and 80 us of response, 50
us low per bit, 26 to 28 us high for a 0 and 70 us for a 1, 50 us at the
end), which fall inside them, so the same firmware reads either sensor
without being told which it is. That is also why the start signal is 18 to
20 ms, which is stricter than the AM2302's own range (0.8 to 20 ms): the
DHT11 needs at least 18 ms, and the AM2302 at most 20 ms, so a start
signal in that range wakes both.

In `pe_sim`'s output: if `pins` shows P0 as 0 from cycle F and as 1 again
from cycle E, the chip's start signal is low from F to E, its length is
E - F, and E is the cycle at which the chip releases the line.

### When readings happen

The sensor is scripted in advance and cannot react to the chip: it does
not watch the line. So the sheet fixes when the chip releases each start
signal, and the script answers at the matching time.

Readings are numbered k = 0, 1, 2, ... in the order the host asks for them.
Each one has an ideal release cycle R(k):

- R(0) = 30000.
- R(k + 1) = L(k) + 2010000, where L(k) is the cycle of the last rising
  edge of the line in reading k: for a reading the sensor completes, the
  sensor's release at the end of its End part; for a reading the sensor
  stops part way (below), the last rising edge before it stopped; and for
  a reading the sensor never answers, R(k) itself (the ideal release, not
  the chip's actual one).

The chip must release the line at a cycle E within 10 cycles of R(k):
R(k) - 10 <= E <= R(k) + 10, counted as above. The limit is on the place,
so an error must not add up from one reading to the next. The start signal
before it must be 18000 to 20000 cycles long, so its falling edge is fixed
by the release you choose. The 2010000 cycles (2.01 s) are there because
the AM2302 datasheet asks for at least 2 s from one reading to the next
(the DHT11 asks for 1 s): measured from the line's last rising edge they
keep every start signal more than 2 s after the one before.

Apart from its start signals, the chip must leave the line released (its
P0 output at 1) for the whole run: before the first reading, while the
sensor answers, between readings and after the last one. Exactly one start
signal per word the host sends; none before its time and none for a word
that has not been sent.

### When the sensor answers

- In a reading the sensor answers, it pulls the line low exactly 30 cycles
  after R(k), the ideal release. With the chip's release within 10 cycles
  of R(k), that is 20 to 40 us after the chip lets go, which is what the
  DHT11 datasheet gives and inside the AM2302's 10 to 200 us.
- From that fall until the sensor's final release, no level on the line
  lasts longer than 85 cycles, as the table shows.
- A sensor may not answer at all: then the line stays high from the chip's
  release until the chip's next start signal.
- A sensor may stop part way: at the end of its response's low phase, or at
  the end of the low phase of one of bits 1 to 39, it releases the line and
  never pulls it low again in that reading. The line then stays high from
  that rising edge until the chip's next start signal (more than 1.9 s).
  So the last rising edge before it stopped is L(k), and a high level that
  lasts much longer than 85 cycles is how the firmware knows.
- A sensor never stops while it holds the line low, and never stops in
  bit 40.

A reading the sensor does not complete, whether it never answered or
stopped part way, is reported to the host with the flag below.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX
FIFO (4 deep) and reads 16-bit words back from the RX FIFO. What the words
mean is fixed by this sheet:

- One TX word per reading: 0x0001, meaning "take a reading". Nothing else
  is ever sent. The reading it asks for happens at its place in the
  schedule above, however early the word arrives.
- For a reading the sensor completes, the firmware pushes five RX words:
  the five bytes in the order they arrived (humidity high, humidity low,
  temperature high, temperature low, checksum), each with the byte in bits
  7..0 (the first bit of the byte to arrive in bit 7) and bits 15..8 zero.
- For a reading the sensor does not complete, the firmware pushes the flag
  word 0x0100 as that reading's last word. Before the flag it may push up
  to five byte words of that reading (bits 15..8 zero), as it would have
  for a complete one, or none; the host throws those away and the test
  does not compare them.
- Nothing else is pushed: the words of reading 0, then those of reading 1,
  and so on.

Timing of the RX words: every word of reading k is pushed after the chip
releases that reading's start signal and no later than L(k) + 2000 (2 ms
after the line's last rising edge in that reading). Each byte word of a
complete reading is pushed no earlier than the rising edge that begins the
high phase of that byte's last bit.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The start signal, its length, the schedule of releases, telling a 0 from a
1, putting the bits into bytes, noticing that the sensor has stopped and
the flag are the firmware's: the host's word only says "read", and nothing
in it says what the line does or when.

### An example

One reading of an AM2302 at 48.7 % and 23.4 degrees: humidity 487 =
0x01E7, temperature 234 = 0x00EA, checksum 0x01 + 0xE7 + 0x00 + 0xEA =
0x1D2, low byte 0xD2. The sensor uses the nominal times (80, 80, then 50
low and 26 or 70 high per bit, 50 at the end). The host sends one word,
0x0001.

| Cycle | Line | What |
|---|---|---|
| 11000 or so, anywhere from 9990 to 12010 | falls | the chip's start signal begins (18000 to 20000 cycles before its release) |
| 30000 (within +-10) | rises | the chip releases: R(0) = 30000 |
| 30030 | falls | the sensor's response, low |
| 30110 | rises | response, high |
| 30190 | falls | bit 1 begins (low) |
| 30240 | rises | bit 1, high |
| 30266 | falls | bit 1 was a 0 (26 us high); bit 2 begins |
| 30316, 30342 | rises, falls | bit 2, a 0 |
| ... | | bits 3 to 7, each a 0 (76 us a bit) |
| 30772, 30842 | rises, falls | bit 8, a 1 (70 us high): the first byte is 0x01 |
| ... | | bits 9 to 39 |
| 33908 | rises | bit 40, high; the last byte's word may be pushed from here |
| 33934 | falls | bit 40 was a 0; the End part, low |
| 33984 | rises | the sensor releases: L(0) = 33984 |

The 40 bits hold 16 ones and 24 zeros, so they take 16 x 120 + 24 x 76 =
3744 cycles from 30190 to 33934, and the End part adds 50.

The firmware pushes 0x0001, 0x00E7, 0x0000, 0x00EA, 0x00D2, all by cycle
35984 (L(0) + 2000). Had the host sent a second word, the second reading's
release would be due at 33984 + 2010000 = 2043984. The stimulus file for
this reading starts

    0 ff
    30030 fe
    30110 ff
    30190 fe
    30240 ff
    30266 fe

and ends `33934 fe` then `33984 ff`. Had the sensor not answered at all,
the stimulus would be the single line `0 ff`, the firmware would push only
0x0100, by cycle 32000 (R(0) + 2000, since then L(0) = R(0) = 30000), and
a second reading would be due at 2040000.

### How the test runs it

The test writes the run's TX words to one file, one per line, and the
sensor's levels to another, and runs
`./pe_sim run dht.s -tx FILE -stimulus FILE2 -cycles N` followed by the
arguments in `run_args.txt`, from reset, once for each run. The stimulus
file has lines `CYCLE HEX`, bit 0 of HEX being the sensor's level on P0 (1
where it does not pull the line low) and the other bits 1. N is L(k) of
the last reading plus 2200000, so the run goes on after the last reading
past the time a further one would have been due: the chip must not start
one. A run is 1 to 5 readings; each from either sensor, with any bytes, the
checksum right or wrong, the sensor's times anywhere in the ranges of the
table (all at their least, all at their most, and mixed), and some readings
not answered or stopped part way.

In the simulator, the TX FIFO is refilled as soon as it has room, so you
do not need to worry about the host being slow, and the RX FIFO is read as
soon as a word arrives.

## What to hand in (all in this directory)

1. `dht.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx`, `-stimulus`, `-inputs` or `-cycles`: the test gives those.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that plays in sensors you have not seen, decodes
the line the way the receiver above would, measures where every start
signal falls, and compares the words you push with the bytes the sensor
sent.
