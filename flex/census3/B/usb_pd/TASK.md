# Task: USB Power Delivery receiver firmware for the protocol emulator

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
  searching the filesystem). Your general knowledge of USB Power Delivery
  and of similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware that receives USB Power Delivery (USB PD) packets from the CC wire
of a USB Type-C cable, checks each packet's CRC, and hands each packet's
content to the host. The chip's core clock is 50 MHz: one cycle is 20 ns
(1 us = 50 cycles), and a thread may run every cycle. The program runs on
thread 0 and may use thread 1 as well. The chip only receives: it answers
nothing on the wire (no GoodCRC) and drives no pin that matters.

The receiver this is judged against is a logic analyser's USB PD decoder
(sigrok's `usb_power_delivery`), reading the same line, together with a
test that checks what the chip reports. Everything you need to know is
here.

### The pin

| Pin | Signal | Mode |
|---|---|---|
| P0 | the CC line, at logic level | input (the default), required |
| P1 to P7 | not connected | anything; the test holds their inputs at 0 and ignores what the chip drives on them |

The CC wire's analog signal (about 1.1 V swing on a DC level) passes
through a BMC receiver front end, a comparator, before the chip. P0 is that
comparator's output: a clean logic signal with no glitches. When nothing is
being sent, P0 is low. P0 must stay an input: `run_args.txt` must not make
it push-pull or open-drain.

### Bit coding: BMC

USB PD sends its bits in Biphase Mark Coding (BMC), least significant bit
first throughout (below).

- Every bit begins with a transition: the line changes level at the start
  of every bit, whatever the bit is.
- A 1 has a second transition in the middle of the bit. A 0 has none.
- So the line's level carries nothing; only where the transitions fall
  does. A 0 is one interval of a whole bit time between transitions; a 1 is
  two intervals of half a bit time.

The bit rate is that of the USB PD specification: 270 to 330 kbit/s
(fBitRate; nominal 300 kbit/s). One bit, the unit interval, lasts 3.03 to
3.70 us, that is 151.5 to 185.2 cycles; half a bit 75.8 to 92.6 cycles.

- Each packet has one bit rate, which may be anywhere in that range and
  differ from the packet before. Within a packet, after its preamble, the
  rate stays within 0.25 % of the rate of the preamble (pBitRate): it may
  drift by up to that much, steadily, from the preamble to the end.
- Every edge is within 150 ns (7.5 cycles) of its ideal place. The ideal
  places: the starts of the bits fall on the packet's bit grid, one unit
  interval apart, and the middle transition of a 1 falls halfway between the
  start of that bit and the start of the next. (The specification sets the
  transmitter's edges by an eye mask on the analog wire, which the front end
  turns into this logic signal; 150 ns is this test's limit for the logic
  signal.)

### The packet

A packet is, in the order sent:

1. **Preamble**: 64 bits, alternately 0 and 1, starting with a 0 and ending
   with a 1. The line is low before it, so its first edge (the start of its
   first bit) is a rise.
2. **SOP\***, the start of packet: four K-codes (20 bits), below.
3. **Header**: 16 bits, sent as 4 data symbols (20 bits).
4. **Data objects**: 0 to 7 of them, each 32 bits, sent as 8 data symbols
   (40 bits). The header says how many (below).
5. **CRC**: 32 bits, sent as 8 data symbols (40 bits).
6. **EOP**, the end of packet: one K-code (5 bits).

Everything after the preamble is 4b5b-coded: each 4-bit value (a nibble) is
sent as a 5-bit data symbol, and K-codes are 5-bit symbols that no nibble
maps to. In this table the line bits of each symbol are written in the
order they are sent, left to right:

| Nibble | Line bits | | Nibble | Line bits |
|---|---|---|---|---|
| 0x0 | 0 1 1 1 1 | | 0x8 | 0 1 0 0 1 |
| 0x1 | 1 0 0 1 0 | | 0x9 | 1 1 0 0 1 |
| 0x2 | 0 0 1 0 1 | | 0xA | 0 1 1 0 1 |
| 0x3 | 1 0 1 0 1 | | 0xB | 1 1 1 0 1 |
| 0x4 | 0 1 0 1 0 | | 0xC | 0 1 0 1 1 |
| 0x5 | 1 1 0 1 0 | | 0xD | 1 1 0 1 1 |
| 0x6 | 0 1 1 1 0 | | 0xE | 0 0 1 1 1 |
| 0x7 | 1 1 1 1 0 | | 0xF | 1 0 1 1 1 |

| K-code | Line bits |
|---|---|
| Sync-1 | 0 0 0 1 1 |
| Sync-2 | 1 0 0 0 1 |
| Sync-3 | 0 1 1 0 0 |
| RST-1 | 1 1 1 0 0 |
| RST-2 | 1 0 0 1 1 |
| EOP | 1 0 1 1 0 |

(The specification writes each 5-bit code with its first bit on the right:
0x0 is 11110 there.)

**Order of the nibbles.** The header is a 16-bit number and is sent least
significant nibble first: bits 3..0, then 7..4, then 11..8, then 15..12.
Each data object is a 32-bit number, sent the same way, bits 3..0 first and
bits 31..28 last. So is the CRC.

**The SOP\* kinds.** The four K-codes of the SOP\* say whom the packet is
for. The test sends five kinds, each with all four K-codes correct:

| Kind | K-codes, in the order sent | Kind number |
|---|---|---|
| SOP | Sync-1, Sync-1, Sync-1, Sync-2 | 0 |
| SOP' | Sync-1, Sync-1, Sync-3, Sync-3 | 1 |
| SOP'' | Sync-1, Sync-3, Sync-1, Sync-3 | 2 |
| SOP'_Debug | Sync-1, RST-2, RST-2, Sync-3 | 3 |
| SOP''_Debug | Sync-1, RST-2, Sync-3, Sync-2 | 4 |

**The header.** Bits 14..12 of the header are the Number of Data Objects,
0 to 7: that many data objects follow the header. The other bits (message
type, message ID, power and data roles, specification revision, the
extended bit 15) may have any values here; the chip passes them on and need
not interpret them.

**The CRC.** CRC-32 as in IEEE 802.3 (Ethernet): polynomial 0x04C11DB7,
initial value 0xFFFFFFFF, input and output reflected, final value XORed
with 0xFFFFFFFF. It covers the header and the data objects, and nothing
else (not the preamble, SOP\*, the CRC itself or EOP), taken as bytes in
the order sent: the header's low byte, its high byte, then each data
object's four bytes from the least significant up, each byte least
significant bit first. That is exactly the order in which those bits are
sent. The 32-bit result is sent least significant nibble first, like a
data object. The CRC of the nine bytes `123456789` is 0xCBF43926.

**The end.** Every bit ends where the next one begins, with a transition,
and so does the EOP's last bit: there is always an edge at the end of it.
If that edge leaves the line high, the line stays high for one more unit
interval and then falls. After that the line is low until the next packet.
Between the last edge of one packet and the first edge of the next there
are at least 25 us (1250 cycles; tInterFrameGap), and in this test at most
500 us.

**Damaged packets.** In some packets one data symbol (in the header, a data
object or the CRC field, but never the header's last symbol, which holds
the Number of Data Objects) has been replaced by another valid data symbol
after the CRC was made. Such a packet is still well formed, but its CRC
field does not match its header and data objects. The chip reports it like
any other packet, with the content as it arrived, and says that the CRC
failed (below).

### An example

The packet SOP, header 0x0161 (a GoodCRC message), no data objects. Its
CRC is 0x4A38788F. On the line, after the 64 preamble bits:

| Symbol | Line bits |
|---|---|
| Sync-1, Sync-1, Sync-1 | 0 0 0 1 1, three times |
| Sync-2 | 1 0 0 0 1 |
| header nibbles 0x1, 0x6, 0x1, 0x0 | 1 0 0 1 0, 0 1 1 1 0, 1 0 0 1 0, 0 1 1 1 1 |
| CRC nibbles 0xF, 0x8, 0x8, 0x7 | 1 0 1 1 1, 0 1 0 0 1, 0 1 0 0 1, 1 1 1 1 0 |
| CRC nibbles 0x8, 0x3, 0xA, 0x4 | 0 1 0 0 1, 1 0 1 0 1, 0 1 1 0 1, 0 1 0 1 0 |
| EOP | 1 0 1 1 0 |

That is 149 bits. If it starts at cycle 5000 at exactly 300 kbit/s (a bit
is 166.67 cycles), bit k starts at cycle 5000 + 166.67 k, and the EOP's
last bit ends at cycle 29833, where the line falls for the last time.

A second packet: SOP, header 0x1082 (a Request: Number of Data Objects 1),
one data object 0x1304B12C, CRC 0x4CF08389.

### What the chip sends to the host

The host sends nothing: there are no TX words. It reads 16-bit words from
the RX FIFO, as soon as each arrives. The words are fixed by this sheet.
For each packet, in the order the packets come:

1. The SOP\* kind number, 0 to 4 (table above).
2. The header, all 16 bits.
3. For each data object, in order: its bits 15..0, then its bits 31..16.
4. The CRC word: 0x0000 if the CRC field received equals the CRC-32 of the
   header and data objects received, 0x0001 if it does not.

That is 3 + 2n words for a packet of n data objects, and no other word: not
the CRC field, nothing for the preamble or EOP. The words carry the content
as it arrived, also in a damaged packet.

So the two packets of the example give the eight words 0x0000, 0x0161,
0x0000, then 0x0000, 0x1082, 0xB12C, 0x1304, 0x0000. Had the second
packet's data object arrived as 0x1344B12C, with the same CRC field, its
words would be 0x0000, 0x1082, 0xB12C, 0x1344, 0x0001.

All the words come from one thread: every word from thread 0's RX FIFO, or
every word from thread 1's.

Timing: every word of a packet must be pushed no later than 195 us (9750
cycles) after the end of that packet's EOP (the last edge described in "The
end", not counting the extra fall one unit interval later). That is
tTransmit, the time within which a USB PD port must start its GoodCRC
answer, so a receiver must know the CRC's verdict by then. No word may be
pushed before the start of the first bit of the field it carries (less 8
cycles): a word cannot be known sooner.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

Here the host sends nothing at all, and does nothing with the words but
record them: finding the bits, the preamble and the SOP\*, the 4b5b
decoding, counting the data objects, the CRC check and finding the end of
each packet are the firmware's.

### What this test leaves out, and why

- Hard Reset and Cable Reset: these are ordered sets with no header and no
  CRC, signals rather than packets. Only packets are sent.
- An SOP\* with one K-code wrong: the specification lets a receiver accept
  an SOP\* when three of its four K-codes are right. Here all four are
  always right, so that tolerance is neither needed nor tested.
- Invalid symbols, a missing EOP, cut-off packets and noise: none occur.
  The only fault is a damaged CRC, as above.
- The answer: a real port sends GoodCRC after a good packet. The chip here
  only receives; the 195 us limit is what the answer would need.
- The analog side (voltages, the front end's filter, the line's DC level):
  the front end's, not the chip's.

### How the test runs it

A run is 1 to 6 packets, each of any SOP\* kind, with 0 to 7 data objects,
any header and data, any bit rate in the range, and some damaged. The test
writes the signal to a file of `CYCLE HEX` lines (bit 0 of HEX is P0; bits
1 to 7 are always 0) and runs
`./pe_sim run usb_pd.s -stimulus FILE -cycles N` followed by the arguments
in `run_args.txt`, from reset, in this directory, once for each run. The
line is low from cycle 0, and the first packet's first edge comes between
cycle 2000 and cycle 20000. N is the end of the last packet's EOP plus
11750 cycles. The signal is written in advance and played in: it cannot
react to anything the chip does. To build your own test signals, write such
a file yourself; for a run that starts like the example, it begins

    0 00
    5000 01
    5167 00
    5250 01
    5333 00

(the preamble's first bit, a 0, from cycle 5000; its second, a 1, from
cycle 5167, with its middle transition at 5250).

## What to hand in (all in this directory)

1. `usb_pd.s`: the program for thread 0.
2. `usb_pd_t1.s`: only if you use thread 1, its program.
3. `run_args.txt`: one line with the extra arguments for `pe_sim run`. It
   may hold `-config`, `-mode`, `-sampler`, `-bypass`, `-config1`, and
   `-thread1 usb_pd_t1.s`, and no other flag. Not `-stimulus`, `-inputs`,
   `-tx`, `-tx1` or `-cycles`: the test gives those (here only `-stimulus`
   and `-cycles`). The line may be empty if you need no flag.
4. `notes.md`, as above, ending with: the program's length in instructions
   (both threads, if you use two), and anything about the chip that was
   confusing or that you think is wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that plays in signals you have not seen, checks
that a logic analyser's USB PD decoder reads those signals as the same
packets, and compares every word the chip pushes, and when, with what the
signal carries.
