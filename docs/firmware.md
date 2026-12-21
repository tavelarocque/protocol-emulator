# Firmware

Every protocol engine, what it does and what it cost. The assembly is in
[`examples/`](../examples), one file per engine, generated from the source
the tests run: [`model/firmware.ml`](../model/firmware.ml). Each thread
has 256 words of program memory, in four pages of 64; every engine here
fits in one page except the Ethernet transmitter, the IEBus unit, the
Joybus controller and the SWire slave, which cross into a second; CAN's
transmitter, MVB, SMPTE timecode, the RC-6, EM4100, Qi, Kaseikyo, LEGO
Power Functions and RC-MM transmitters, RailCom's station and sender,
and KeeLoq's `keeloq_cipher`, which use two; OpenTherm, FDX-B and RailCom's detector, which use three; and RailCom's
locomotive decoder, which uses all four. The two
Ethernet programs are placed at addresses of their own, so they are not
in `examples/`; their source is in `model/firmware.ml` with the rest.

## Engines

| Engine | Instructions | What it does |
|---|---|---|
| UART TX | 15 | 8N1, bit time set by the host at run time |
| UART RX | 15 | mid-bit sampler; tolerates the sender's baud rate off by about 5%, the limit for that method; recovers from framing errors |
| SPI controller | 26 | mode 0, 9 cycles per bit, any speed |
| SPI controller, side-set | 26 | 2 cycles per bit: 5 Mbit/s at 10 MHz |
| SPI controller, modes 1 and 3 | 26 each | the same pins, configuration and host word as the SPI controller, with SCK idling low (mode 1) or high (mode 3); data driven on the leading edge and sampled on the trailing one |
| SPI device | 23 | mode 0 up to 625 kHz at 10 MHz; deselect seen even mid-byte |
| I2C controller, loops | 49 | writes only, timed by counter loops |
| I2C controller, divider | 30 | reads and writes, timed by the clock divider; clock stretching and timeouts; a repeated START where the host asks for one, as a register read needs |
| I2C target | 63 | the chip as a 7-bit-address device: address match, ACK, STOP and repeated START detection, stretching while either FIFO waits on the host |
| JTAG controller | 11 | any TMS/TDI sequence the host asks for, TDO back, TCK at 2 MHz |
| Arm SWD | 11 | a clock engine; the driver adds the SWD framing: line reset, the JTAG-to-SWD switch, parity, ACK, turnaround, posted AP reads |
| Low-speed USB host | 49 | sends a packet at exactly 8 clocks per bit with EOP, or receives one with clock recovery that re-aligns on every edge and detects EOP; the driver builds and checks packets, CRCs and the control-transfer logic |
| 1-Wire | 25 | reset and presence, read and write time slots at standard speed; the driver adds the ROM commands, the ROM search and CRC8 |
| WS2812 LEDs | 16 | written blind, see below |
| PS/2 host | 11 + 21 | a receiver on one thread that never stops listening and a transmitter on the other; the receiver tells the transmitter through a spare pin when a frame is under way, so a host byte never cuts one off too late for the device to notice |
| CAN | 91 + 59 | a node: it sends data frames, making each from the identifier and the data (bit stuffing, CRC-15 on the CRC register, arbitration, the ACK slot), and receives every other node's on the bit sampler (clock recovery, stuff bits taken out), checks the CRC and acknowledges, up to 1 Mbit/s (the core clock is 20 times the bit rate, or a multiple of that). It sends no error frames, and leaves frames with 29-bit identifiers alone |
| I2S transmitter | 11 | 16-bit stereo, bit clock and word select made by the chip, 2.5 MHz bit clock at 10 MHz; the next sample is fetched inside the last bit, so the clock never stretches while the host keeps up |
| DMX512 transmitter | 26 | break, mark after break, start code and slots at 250 kbit/s, two stop bits; the break is counted in the input shift register's bit counter, the only counter left free |
| Wiegand transmitter | 17 | any frame length; 50 us pulses exactly 1 ms apart, also across word boundaries |
| NEC infrared transmitter | 25 | the 38 kHz carrier included, so the pin drives an IR LED; leader, 32 bits by pulse distance, final burst |
| MDIO controller | 7 | clause 22 reads and writes, MDC up to 2.5 MHz; the data line is open-drain, and each word shifted out comes back as the word read meanwhile, so one loop serves both directions |
| DALI forward frame transmitter | 17 | 1200 bit/s Manchester code with every half bit exactly the same length; the bit loop exists twice, once for each level the bus may be holding while the next bit is fetched |
| RC-5 infrared transmitter | 37 | the 36 kHz carrier included; looks one bit ahead so that where a 1 meets a 0 their two bursts are one unbroken burst |
| Wiegand receiver | 16 | any frame length; looks at both lines at once by copying all eight pins and peeling off the first two, so pulses down to a microsecond are seen |
| NEC infrared receiver | 33 | on an IR receiver module's output; reads each bit once, 1.3 units after its burst; tolerates a remote 20% fast or slow, ignores repeat codes, and never lets a frame cut short put the host's pairs of words out of step |
| DALI receiver | 9 | through the bit sampler and its prescaler (v2.3): every edge taken and a sample every half bit, since a frame begins on an edge between bits; frames of any length, an answer 2.9 ms after a forward frame; a sender 15% fast or slow. With the transmitter on the other thread it makes a controller: the driver checks each frame it sends against what the receiver heard, then reads the answer |
| RC-5 infrared receiver | 9 | through the bit sampler as Ethernet uses it, at a five-thousandth of the speed; a remote 20% fast or slow; a transmission cut short is dropped |
| Microwire controller | 10 | chip select active high, a transfer of any number of bits, one bit each way on every clock; the divider must be 3 or more, since the device's answer passes the input synchroniser |
| HDMI-CEC initiator | 38 | start bit, blocks of ten bits, the follower's acknowledgement read in each ACK bit; a block that fails ends the message and the rest of it is dropped from the FIFO; seven bit times off the bus after a message. It does not listen before sending or give way to another initiator |
| Infrared burst sender | 7 | bursts of carrier and the silences between, each a whole number of carrier periods, as the host's words say; RC-6 sent with it is framed by the driver, where the RC-6 transmitter below makes the frame on the chip |
| Step and direction | 10 | for stepper motor drivers (A4988, DRV8825): a direction level and a pulse for each step, STEP high for two ticks of an exact period; a move is up to 32,768 steps at one speed, a ramp is moves one after another, and each is reported when its last step is made |
| AM2302 / DHT22 and DHT11 reader | 27 | the start pulse, as long as the host asks; then 40 bits, each read 40 to 45 us after the line rises, where a 0 is over and a 1 is not. Any level that lasts 300 us ends the reading: the host gets zeros for the bits not read and a flag, always four words |
| Level stream sender | 3 | each bit of each word is the pin's level for one cell, sixteen cells to a word with no gap between words; the line holds its level when the host has no more. Qi packets, EM4100 tags and Morse sent with it are framed by the driver, where the transmitters below make the frames on the chip |
| TDM audio transmitter | 18 | frames of any number of 16-bit slots on one data line, most significant bit first; frame sync high for the one bit before a frame's first; the clock pauses, low, when the host has no more |
| TLC5620 writer | 12 | 11 bits clocked into the DAC, a pulse on LOAD, and on request a pulse on LDAC, so several outputs can change together; a tick must be 100 ns or more |
| PWM, and RC servo pulses | 8 | high time and period each exact to the tick; the two counts live in the two shift registers, which leaves X free to count |
| NES gamepad | 7 | read as the console reads it: latch, then eight clocks, a button read as each clock falls |
| 10BASE-T Ethernet transmitter | 70 | a whole frame at 10 Mbit/s with a 40 MHz clock, 4 clocks a bit: preamble, start-of-frame delimiter, the frame played from the packet buffer, its CRC-32 from the CRC register, the idle signal. Frames up to the full 1514 bytes. Between frames, a link pulse of 100 ns every 16 ms, timed by ten waits that run out. The first program longer than a page |
| 10BASE-T Ethernet receiver | 14 | frames at 10 Mbit/s with a 40 or 50 MHz clock. The bit sampler recovers the sender's clock and decodes the Manchester code; the program takes each bit with one IN, counts it, lets the CRC register follow it, and at the end of the frame pushes the count and the CRC for the host to check. The packet buffer records the frame. Frames up to the full 1518 bytes with the check sequence |
| SBUS transmitter | 22 | Futaba's serial bus from a radio receiver: a UART turned upside down, the line resting low, every data bit sent as its opposite, even parity sent inverted, two stop bits low, 100 kbit/s; the firmware makes each character from a plain byte, the parity on the CRC register |
| DShot | 19 | a flight controller's command to a motor's speed controller: 16-bit frames of long and short pulses, the 4-bit checksum made on the CRC register from the host's 12 bits; DShot600 at 10 MHz, where it is tested, and DShot1200 at 20 or 40 MHz, each 4% fast. Bidirectional DShot is left out: its answer is GCR at another rate on the same wire |
| XY2-100 | 17 + 20 | the interface of laser galvanometer scanners, one axis on each thread: a 2 MHz clock, SYNC and 20-bit frames with each axis's even parity made on its own CRC register, back to back; one pin per line where the cable has RS-422 pairs |
| Digital caliper port | 21 | the 24-bit clock-and-data format cheap calipers send, the chip as the caliper: sign and unit bits placed by the firmware, the idle gap after each packet |
| MIPI I3C controller, SDR | 63 | START, the broadcast address 0x7E and its ACK, CCCs, ENTDAA (64 arbitrated bits per target, then the dynamic address with its parity), private writes with the T bit as odd parity from the CRC register, private reads ended by the target or by the controller, repeated START, STOP. SDA is open-drain throughout, with I3C's open-drain timing, because only the host sets a pin's mode and a frame cannot change it: SCL at 2 MHz, not SDR's 12.5 MHz |
| SAE J2716 SENT | 59 | a sensor's transmitter: calibration pulse, status and data nibbles as pulse widths of 12 to 27 ticks, the CRC-4 (seed 0101) made on the CRC register, a pause pulse; the standard's 3 us tick |
| SAE J1850 VPW | 55 | the GM and Chrysler OBD-II bus at 10.4 kbit/s: SOF, bytes as alternating 64 and 128 us symbols, the CRC-8 made on the CRC register, EOD; it sends, and does not wait for an idle bus or arbitrate |
| Sony SIRC infrared | 40 | 12, 15 or 20-bit frames: the start burst, bits by burst length, the 40 kHz carrier, frames exactly 45 ms apart |
| SLE 4442 card reader | 40 | reset and the answer to reset, a command between START and STOP with its 25th clock, the card's output, the clock that ends it; CLK at 40 kHz |
| Compact JTAG (IEEE 1149.7) | 55 | two pins: the escape and activation sequence into OScan1, then TDI, TMS and TDO multiplexed on TMSC, three TCKC cycles per JTAG clock |
| PJON over PJDL | 56 | a PJON packet on one wire in any of PJDL's four modes: sync pads, data bits, the CRC8 PJON uses for packets of 15 bytes or less; it sends, since the line's other nodes need it released to a pull-down |
| NXP LFAST with SIPI | 33 | LFAST frames at its low speed, 5 Mbit/s, 5 clocks a bit at 25 MHz: the sync pattern, the header, a SIPI frame and its CRC-16 made on the CRC register; it sends, and LVDS needs an external driver |
| MIL-STD-1553B bus controller | 53 + 23 | Manchester II at 1 Mbit/s with command and data syncs and odd parity made on the chip; it reads each command to know how many data words follow and waits for a quiet bus; the second thread hears every word, the terminal's answers included. A real bus needs a transceiver and a coupling transformer |
| ARINC 429 | 38 | bipolar return-to-zero on two pins, the label sent as the standard orders its bits, odd parity on the CRC register, the gap between words; 100 or 12.5 kbit/s exactly; the line needs a +-10 V driver |
| SpaceWire | 45 + 13 | characters with the standard's parity on one thread, data-strobe encoding on the other; NULLs, data and EOP. It sends no flow-control tokens of its own; real links are LVDS |
| ISO 7816-3 card reader | 62 + 2 | cold reset, the answer to reset at F 372, D 1, T=0 commands with procedure bytes, even parity, and the receiver's error signal with repetition; the other thread makes the card's clock. No PPS; the convention is set by the driver |
| KNX TP1 | 63 | 9600 bit/s, 35 us pulses for a 0, characters with even parity, the telegram's checksum made on the chip, and the receiver's ACK read back; the 30 V bus needs a transceiver |
| MVB (IEC 61375) | 113 | 1.5 Mbit/s Manchester with the start delimiters, master and slave frames and each block's check sequence made on the chip; a half bit is 12 clocks at 36 MHz, where the test runs it (at 40 MHz no whole number of clocks makes a bit); the end delimiter follows published descriptions, not the standard's text |
| SMPTE linear timecode | 78 | biphase mark, 80-bit frames with BCD time, user bits, the polarity bit computed ahead and the sync word, 25 frames a second; the host gives each frame's time |
| RC-6 infrared transmitter | 118 | the whole frame from the mode, toggle bit, address and command: the 36 kHz carrier, the leader, the double-width toggle bit, every half bit exactly 16 carrier periods and the carrier unbroken where two lit halves meet; two pages, one for each field |
| EM4100 tag | 119 | the header, ten rows each with its even parity, the four column parities and the stop bit, Manchester coded at 64 field periods a bit, frames back to back; the column parities kept in the CRC register as a 4-bit exclusive-or; two pages |
| Qi transmitter | 105 | the preamble, each byte with its start bit, odd parity and stop bit, and the checksum, at 2 kbit/s with a change at the start of every bit and in the middle of a 1; the checksum is the low byte of the CRC register, an 11-bit exclusive-or of the frames; two pages |
| Morse key | 19 | dots, dashes and the gaps inside letters, between letters and between words, each a whole number of units, from a word a letter |
| FrSky PXX1 | 35 + 44 | two chained threads: one passes each byte on while computing the frame's CRC-16 on the CRC register and v2.4's `xor`, then appends it; the other sends the frame between 0x7E flags with a 0 stuffed after five 1s, a 0 lasting 16 us and a 1 24 us, each starting with an 8 us low pulse |
| DCC (NMRA S-9.2) | 63 | a command station's track signal on two pins driven opposite: the preamble of 17 ones (14 or more required), a start bit before each byte, the error detection byte made on the chip as the exclusive-or of the bytes, the end bit; a 1 is two halves of 58 us, a 0 two of 100 us, exactly, at a 1 us tick. The host gives each packet's bytes and must keep the FIFO fed, idle packets included; the rails need an H-bridge |
| OpenTherm v2.2 | 137 | a room thermostat and a boiler at once: one program on two threads from two start addresses, each driving its own line and reading the other's. Each frame's parity bit is made on the chip in the CRC register, then the start bit, the 32 bits and the stop bit in Manchester code at 1000 bit/s, every half exactly 500 us at a 50 us tick; a frame received is timed from each bit's middle and checked (stop bit, even parity). The master waits up to 808 ms for an answer, and 103 ms after it; the slave answers a good request 21 ms after it at the soonest, and ignores a bad one. Three pages: sending, and a listener for each end. The 24 V line needs an OpenTherm interface at each end |
| Apple Desktop Bus | 45 + 61 | the host and a keyboard on one open-drain wire, three threads: the host sends the attention, the sync, the command byte, the stop bit and a Listen's data, and reads a Talk's reply of 2 to 8 bytes, ending it when the line stays high 300 us; the keyboard, at an address built into its image, finds each attention, answers Talk register 0 200 us after the stop bit with the keys its driver gave it, or not at all if it has none, and takes Listen register 2 (its lights). A cell is 100 us, a 1 35 us low and a 0 65, at a 5 us tick. A third thread holds a pin high while the keyboard has a reply, because a thread cannot look at its TX FIFO without waiting on it |
| Joybus (N64 and GameCube) | 33 + 87 | both ends of the controller bus on one open-drain wire, one on each thread: 4 us bits, a 0 3 us low and a 1 1 us low, the console's stop bit 1 us low and the controller's 2 us, at a 0.25 us tick. The console sends any command of 1 to 4 bytes and reads an answer of up to 16, reporting a controller that stops. The controller answers identify and reset with 09 00 03 made on the chip, and origin and poll with the state the host queued, about 5 us after the console's stop bit; it reads a console's 4 us bits and a GameCube's 5 us ones alike. It answers no other command, and hears nothing while the host has no state queued |
| IEBus mode 2 (NEC) | 57 + 72 | two threads on one open-drain bus. The master makes the 170 us start bit, the broadcast bit, the addresses, control, length and data fields with an even parity bit each, and every ACK slot, which it reads with a wait timeout and stops at the first not acknowledged; a 1 is 20 us low, a 0 32 us, every bit 39 us, at a 1 us tick. The unit, given its 12-bit address, finds a start bit anywhere through its timeout vector, reads each bit 27 us after its edge, checks each parity bit and acknowledges every field of a write to it by holding the line low, and passes the master address, control, length and bytes on; it leaves broadcasts alone. Writes only; no arbitration |
| RailCom (RCN-217) | 77 + 134 + 85 + 41 | four threads. The station is DCC's with the cutout: after each end bit the rails stay driven to 29 us, then both low to 471 us (TCS 26 to 32, TCE 454 to 488), then 14 preamble ones. The decoder reads the track from P's edges with a wait timeout, the bytes into the ISR and their exclusive-or into the CRC register, its state in PAGE (one timeout vector for four pages); it sorts the first byte as RCN-211 does (short, long, broadcast, accessory, reserved), compares the address with its own, needs three bytes and a good checksum, and signals the sender, which sends ADR1 and ADR2 by turns in channel 1 at 84 us after every locomotive packet, and in channel 2 at 198 us the host's answer or an ACK after one to its own address, at 250 kbit/s. The detector finds the cutout and reads both channels at their bits' middles, four words a cutout. The 4-of-8 coding is the host's |
| Kaseikyo infrared transmitter | 99 | the 48-bit frame from the maker code, device, subdevice and function: the 37 kHz carrier, the leader of 8 units lit and 4 dark, the parity nibble (the exclusive-or of the maker code's nibbles) and the check byte (of bytes 2 to 4) made on the chip with `xor`, every burst and silence a whole number of 432 us units of 16 carrier periods, and 173 units dark after the stop bit; two pages, the maker code's bits in the first |
| Denon and Sharp infrared transmitter | 32 | a key press from one word (address, command, the two extra bits): the 38 kHz carrier, 15 bits of a unit lit and 3 or 7 dark (a unit 264 us, 10 carrier periods), the stop bit and 165 units dark, then the second frame with the command and extra bits inverted on the chip; which frame has ended is kept in the ISR's count |
| LEGO Power Functions IR | 85 | the speed remote's messages from the host's first three nibbles: the LRC (0xF xor the three), the start bit, 16 bits and stop bit, each a mark of 6 periods of 38 kHz and a pause of 10, 21 or 39, and the message sent five times, (4 - Ch) tm after the word, then 5, 5, 6 + 2 Ch and 6 + 2 Ch tm apart (tm 16 ms), the channel read from the message; exact in carrier periods. Each 16 ms unit is one wait on the dark LED that always times out; two pages |
| RC-MM infrared | 78 | 12, 24 or 32-bit frames: the header (15 periods lit, 10 dark), each pair of bits a mark of 6 and a space of 10, 16, 22 or 28, the last mark, the 36 kHz carrier lit a quarter of each period, and frames of one length exactly 1000 periods (27.8 ms) apart, the time each frame owes counted as it goes; two pages |
| FDX-B (ISO 11784/11785) | 60 + 34 + 46 | an animal tag and a reader of it, on three threads. The tag sends its 128-bit telegram back to back at 134.2 kHz / 32 in differential bi-phase, every bit 38 ticks and every edge on tick 0 or 19: the header, a control bit after every byte and the CRC-CCITT of the 64-bit code, made on the CRC register, from the code and trailer bytes the host gives. The reader is two chained threads: one turns the line back into bits, timing each from its first edge and looking three quarters of the way through, and says when the line is lost; the other finds the header, checks every control bit and the CRC on its own CRC register, and hands over each good telegram's bytes and a mark, or a mark that what came was not one |
| MFM floppy disk writing (IBM System 34) | 58 + 3 | two chained threads: one turns the bytes the host gives into MFM cells (a transition in a clock cell only between two 0 bits), writes the three A1 sync marks with the clock between bits 3 and 2 left out where the host asks, starting the CRC register there, and the field's CRC-16-CCITT where it asks, turned round through the ISR; the other puts each cell on the write data line, a pulse 2 ticks low for a flux transition, a half cell 8 ticks (1 us at 500 kbit/s). The host gives every byte of the track, gaps and address marks included, and must keep the FIFOs fed or play the words from the packet buffer |
| BiSS-C (point to point) | 57 + 38 | a BiSS master and an encoder on two threads, wired MA to MA and SLO to SL. The master clocks MA, 8 ticks a period, and samples SL a quarter period before each rising edge; it clocks on until the ACK and the start bit come, up to a limit the host sets, so an encoder whole clocks away is still read; then CDS, the data channel (position, error and warning bits) and the CRC-6, which it checks on the CRC register; it waits for SL high before each frame and reports an encoder not ready, no answer or a wrong CRC. The encoder answers each rising edge after LAT: the ACK, the start bit, CDS 0, the position and flags the host gave, and the CRC-6 (0x43) made on the chip and sent inverted, then the stop bit, held through its timeout (12.5 to 40 us, every wait for MA timed); it sets SLO high only once the host has given its next answer. No register communication (CDM 0, CDS 0) |
| TI HDQ (bq27000) | 36 + 54 | two threads on one open-drain wire. The host sends a break (250 us low, 60 us recovery) before every command, then the command byte least significant bit first, the R/W bit last, and a write's data byte; it reads a read's answer 65 us into each bit and gives 0xFFFF if none comes. A 1 is 40 us low, a 0 115 us, every cell 210 us, at a 5 us tick. The gauge finds a break as a low of over 170 us through its timeout vector, gives its driver each command's address as soon as the seven bits are in, and answers a read exactly 300 us after its R/W bit with the driver's reply, if it came by 250 us and carries that address; for a write it gives the driver the command and the data. A thread cannot wait on its TX FIFO with a timeout, so it looks with autopull: an OUT that empties the OSR takes a word only if one is there |
| SVI2 (serial VID interface 2.0) | 53 + 52 + 58 + 36 | both ends at once, four threads, each end on pins of its own. The processor's side makes SVC from side-set, 16 ticks a period, polls the FIFO without ever stopping the clock, and sends a command as a START, three bytes (the fixed 11000 and the two domain select bits; PSI0_L and VID 7-1; VID 0, PSI1_L, TFN, load line and offset) each with an ACK bit it reads back, a clock with SVD low and a STOP; a second thread reads telemetry on SVT, 20-bit reports or VOTF complete, and passes them on only after their clock with SVT low and STOP. The regulator's side checks the fixed bits and the reserved 0 before acknowledging byte 1, holds SVD low through each ACK, and hands a command over only after its STOP; its other thread sends the reports the host gives it, a bit just after each falling edge of SVC. The regulator follows SVC through the input synchroniser at any CLKDIV. Each receiving thread misses what comes while its RX FIFO is full (two reports, or two commands) |
| WCH RVSWD (CH32V20x and CH32V30x debug) | 61 + 31 + 61 + 50 | both ends at once, four threads, each end on pins of its own, in the 52-bit frame of ch32fun's minichlink (WCH publishes none). The probe makes SWCLK from side-set, 16 ticks a bit, SWDIO changing a tick after each fall: a START, the 7-bit address, the op and their even parity, three bits let go, two 0s, 32 data bits and their parity (sent in a write, let go in a read), three let go, a 1, a 0, a clock with SWDIO low and a STOP; it takes a write's data before the START, so a frame never stops half way, and makes both parities on the CRC register (polynomial 1) from OUT. A second thread follows the probe's own pins and reads each read's answer, its parity checked on a CRC register that follows IN. The debug module's side follows SWCLK through the input synchroniser: one thread checks the header's parity, tells its host of each read at once and hands over a write only after its data parity, the clock with SWDIO low and the STOP; the other answers a read from the replies its host loads, one a read in order, dropping one loaded for another address, with the parity of what it means to send, and lets SWDIO go at bit 47. A read with no reply reads all ones, its parity wrong |
| KeeLoq (HCS300 and HCS301 code hopping) | 93 + 38 + 35 + 41 | four threads, the cipher computed on the chip. Thread 0 holds the high half of the 32-bit state, thread 3 the low half and the count of rounds, thread 2 the 64-bit key; they show each other t(n), t(n+1), t(n+9), t(n+16) and the key's bit on six pins, in step, 36 cycles a round. Thread 0 finds the NLF bit with a tree of branches on t(n+20), t(n+26) and t(n+31) that leaves 4 bits of the table, shifted by t(n+1) and t(n+9), and adds it, t(n+16), t(n) and the key's bit in its CRC register set up as a parity bit; the key thread sends the key from its OSR and turns its four words round through its CRC register, so the key is the same for every code word. After 528 rounds thread 3 sends its half to thread 0, which gives the hopping code, the serial number and buttons, VLOW and RPT to the sender through the chain. The sender makes the preamble (12 pulses of 1 TE), the header of 10 TE, the 66 bits (1 TE high and 2 low for a 1, 2 and 1 for a 0) and the guard time of 39 TE, at a tick of TE / 16 (TE 400 us is CLKDIV 1000 at 40 MHz); code words follow each other with exactly the guard time between. The host gives the key once and each code word's counter and buttons; the key's bits show on P0 while the cipher runs |
| ADAT (Alesis lightpipe, transmitter) | 63 + 5 | two chained threads. The first builds each 256-bit frame in the ISR from the host's nibbles: the 1 that ends the frame before, the sync's ten 0s and its 1, the four user bits, and the 1 before each of the 48 sample nibbles (eight channels of 24 bits, most significant first); three nibbles in every 80 bits cross a word's end and are taken in two parts, and X gives the 1s from its bit 0 while counting the three blocks of 80 bits. The second puts the words on the line NRZI coded, an OUT, an exclusive-or and a `mov pins`, 5 ticks every bit. So the frame rate is the clock over 1280 x CLKDIV: 31.25 kHz at 40 MHz, 15.625 or 6.25 kHz at CLKDIV 2 or 5; standard 48 kHz ADAT (12.288 Mbit/s) is not a whole number of 40 MHz clocks a bit and is not offered. The host gives 49 nibbles a frame, four to a word, playing them from the packet buffer at the higher rates; the line stops inside a frame if they stop |
| Telink SWire | 41 + 71 | two threads on one open-drain wire. A unit is 4 ticks, a bit 5 units, always beginning low: a 0 is 1 unit low, a 1 is 4. The master sends each frame its host gives, ten cells back to back (the cmd bit, a byte most significant bit first, and an end 1 unit low), and for a read pulls the line low 1 unit as a trigger and reads the slave's 8 cells, 2 units into each, giving 0xFFFF if none comes within 10 units. The slave reads every frame the same way and hands it to its host as it is, counts the address bytes after START (its host gives it 2 or 3) to find RW_ID, and answers each trigger about 4 units after it ends with the next byte its host loaded, or not at all if there is none; it looks for that byte with autopull, an OUT that empties the OSR taking a word only if one is there. It keeps up with frames back to back. A frame stopped part way is dropped through the timeout vector, in the program's second page, and the host told (0x200) |
| TM1637 (LED display driver) | 62 + 64 + 20 | both ends at once, three threads, each end on pins of its own, the framing from the TM1637 data sheet (V2.4). The controller makes CLK from side-set, 8 ticks a period, and sends each transaction as a START, bytes least significant bit first, each with a ninth clock whose ACK it reads, a clock with DIO low and a STOP; it reads DIO on every bit, so a key read is a byte sent as 0xFF, and the host gets what DIO carried. The TM1637's serial interface finds START, acknowledges every byte from the 8th falling edge of CLK to the 9th, looks for STOP only where a byte would begin, and answers a key read (a data command 01xx xx1x) with the newest key image its host gave, a bit after each falling edge. Its command decoder, fed by CHAIN, keeps the address mode and the address (C0H to C5H; C6H and above ignored) and hands its host each display register written and each display control. The TM1637 follows CLK through the input synchroniser: a controller's CLK must stay low and high at least 4 clocks, and with both ends on one chip a tick is at least 4 clocks. Updates stop the bus while 8 wait for the host |
| Onkyo RI (Remote Interactive) | 26 + 32 | a component sending 12-bit codes and one receiving them, on two threads with programs of their own, the sender driving P0 and the receiver reading P1. The sender makes every edge of a message exactly at a 50 us tick: a header of 3 ms high and 1 ms low, the bits most significant first, each a 1 ms pulse and then 1 ms low for a 0 or 2 ms for a 1, a footer pulse of 1 ms, then 20 ms low before the next header, kept even when the next code is waiting. The receiver takes a rise as a header's only if the line is still high 1.8 ms later, reads each bit 1.5 ms after its pulse ends, and hands a code over only when the line then stays low 3.6 ms after the footer (no 13th bit); every other wait in a message has a 2 ms limit, and one timeout vector tells the end of a message from one cut short. The times are those of docbender's OnkyoRI library for Arduino; an RI jack is 5 V logic |

Everything from the I2C target down to PS/2 was written after the hardware
was frozen at v1.4, as firmware alone. CAN began that way too; the node in
the table uses the bit sampler and the settings added for it since.

Eleven were written on v2.0, whose only hardware change is the program
memory: the I2S, DMX512, Wiegand, NEC, MDIO, DALI and RC-5 transmitters,
the Wiegand and NEC receivers, PWM and the NES gamepad. They too needed no
change to the RTL. The transmitters are each tested by
handing the recorded pins to sigrok's decoder for that protocol; the two
receivers by sources written from the protocol's rules, with remotes off
speed, frames cut short and, for NEC, repeat codes. MDIO also reads from a PHY
model written from the standard, one that takes the full 300 ns it is
allowed to answer.

The Ethernet transmitter is the first engine on v2.1, which added what it
needed and nothing about Ethernet: automatic refill of the OSR, the packet
buffer and a CRC register with the polynomial the host's to set
([`isa.md`](isa.md), revision history). On the reference model its frames
are taken by a receiver written from IEEE 802.3, and at chip level by one
whose CRC-32 is Python's `zlib`. Between frames it sends the link pulses
that tell a switch or a network card someone is there: the 16 ms between
them is ten waits on the thread's own TD+ pin, which it holds low, so
each wait runs out and lands on the timeout vector that counts it. The
chip's own receiver, listening to the same pin, takes none of them for
data.

The receiver is the first engine on v2.2, which added the bit sampler: the
one thing a thread could not do at 4 clocks a bit was find the bit, so
hardware does that and only that. The program is 14 instructions and has
nothing about Manchester code in it. On the reference model it takes
frames from a sender written from IEEE 802.3 whose clock is not the chip's
and whose edges are jittered, and thread 1 receives what thread 0 sends;
at chip level the sender is in the test bench, 100 ppm off and with 5 ns
of jitter on every edge, and its CRC-32 is `zlib`'s. The chip has one
packet buffer, so it sends a frame or receives frames, not both at once.

**Protocols that need no engine of their own.** Some protocols are an
existing engine at particular settings plus framing on the host, and are
tested the same way, with sigrok's decoder for the device stacked on its
decoder for the bus. The table lists the first twenty; the chip-level
tests cover 55 device protocols in all, listed in
[`flex/COUNTS.md`](../flex/COUNTS.md#device-protocols-on-shared-engines-55):

| Protocol | Engine | Judged by |
|---|---|---|
| MIDI | UART transmitter, 320 clocks per bit (31,250 baud) | sigrok's MIDI decoder reads the notes |
| MAX7219 LED driver | SPI controller, 16-bit frames | sigrok's MAX7219 decoder reads each register write |
| LIN, master frames | DMX512 transmitter (a UART that can send a break), 19,200 baud | sigrok's LIN decoder reads break, sync, identifier, data and checksum, and checks the parity and the checksum |
| Modbus RTU requests | UART transmitter; the CRC is the host's | sigrok's Modbus decoder reads the request and checks the CRC; the frame is the example in the Modbus specification |
| 24Cxx EEPROM | I2C controller | sigrok's 24xx decoder names a page write and a byte write; cocotbext-i2c's memory holds and returns the data |
| DS1307 real-time clock | I2C controller | sigrok's DS1307 decoder reads the date and time out of the bytes written and read |
| LM75 temperature sensor | I2C controller | sigrok's LM75 decoder reads the temperature |
| RTC-8564 real-time clock | I2C controller, read through a repeated START | sigrok's RTC-8564 decoder reads the time out of the bytes written and of the bytes read back |
| TCA6408A port expander | I2C controller, read through a repeated START | sigrok's TCA6408A decoder names the configuration, the outputs set and the inputs read, and has no warning |
| MXC6225XU accelerometer | I2C controller, read through a repeated START | sigrok's decoder for the part reads the X and Y values |
| A monitor's EDID, over DDC | I2C controller: the pointer, a repeated START, 128 bytes | sigrok's EDID decoder finds the header and the maker's letters, and the checksum adds up |
| SPI NOR flash commands | SPI controller | sigrok's flash decoder names the commands, the address and the data; picosoc's flash model answers |
| WS2801 LED pixels | SPI controller | sigrok's decoder for SPI LED strips reads the colours |
| nRF24L01 radio | SPI controller | sigrok's nRF24L01 decoder names each command and reads the register the device answered with |
| CC1101 radio | SPI controller | sigrok's CC1101 decoder reads the strobes, a register write and read, and the status byte |
| RFM12 radio | SPI controller, 16-bit commands | sigrok's RFM12 decoder reads the band and crystal load the configuration sets |
| MRF24J40 802.15.4 radio | SPI controller | sigrok's MRF24J40 decoder reads short- and long-address register accesses |
| ENC28J60 Ethernet controller | SPI controller | sigrok's ENC28J60 decoder reads a reset, a register write, a read and a bit set |
| ADF435x synthesiser | SPI controller, 32-bit writes | sigrok's ADF435x decoder reads the fields of each register |
| SD card, SPI mode | SPI controller | sigrok's SD card decoder reads CMD0 and CMD8 with their arguments and CRCs, and the card's answers |

One limit these tests turned up: the I2C controller started a transfer
only after a STOP, so it could not send the repeated START some devices
ask for between setting a register pointer and reading. It can now: a bit
in the host's word asks for one after a byte, and the four device tests
above read their registers that way.

For the last seven rows the device is a script of the bytes the part would
answer, not a model of the part. The drivers for them are the SPI
controller's `transfer`; nothing is added to the host library.

**The blind test.** The WS2812 driver was written by a programmer (an AI
agent) given only [`isa.md`](isa.md) and the simulator. It passed a hidden
test of the LEDs' data-sheet timing on its first submission, in about five
minutes. Loaded on the chip with its own encoder, it is also read by
sigrok's WS281x decoder. Task, notes and the hidden test:
[`examples/ws2812`](../examples/ws2812).

## Two programs at once

On v1.4 the two threads shared one memory of 64 words, so two programs
had to fit in it together. On v2.0 each thread has 256 words of its own,
and the host chooses with the LOAD register which memory a program is
written to. Left alone, LOAD writes both, so a v1.4 image with two
programs at different origins loads and runs as it always did. These are
such images:

- full-duplex UART, TX and RX on the two threads
- side-set SPI beside UART
- the bridge: divider I2C beside side-set SPI, with CHAIN carrying every
  byte read over I2C out over SPI, no host in the data path
- the USB host, PS/2 and CAN, each a pair of programs

## How the instruction set got here

Each revision came from building something.

| Building this | showed that | so |
|---|---|---|
| the I2C controller | 32 words was too small, and a wait timeout counted down in Y could never exceed one half bit-period | the memory doubled and timeouts got their own counter |
| SPI | toggling a clock with a separate instruction costs most of the bit time | side-set |
| the I2C-to-SPI bridge | the I2C controller's delay loops were a third of its size | a clock divider per thread |
| a review for silicon rather than simulation | the protocol pins had no input synchronisers | a two-flip-flop synchroniser per pin, bypassable |
| every SPI host | bit-reversing bytes was an interface wart | a shift direction per thread |
| the I2C target, and a CAN node that acknowledges | 64 shared words held one large program and nothing beside it, and a flip-flop memory could not be made larger | 256 words per thread in SRAM, and a PAGE register for jumps (v2.0) |
| 10 Mbit Ethernet, 4 clocks a bit at 40 MHz | there is no clock in which to fetch a word, no host port supplies 625,000 words a second, and firmware cannot compute a CRC-32 that fast | automatic refill, the packet buffer and a CRC register (v2.1) |
| Ethernet receive | a thread can take a bit it is handed, but at 4 samples a bit it cannot find the bit | the bit sampler, clock recovery in hardware (v2.2) |
| a CAN node that receives and acknowledges | the sampler recovered only fast bits, the transmitter needs the line as it is, and following stuff bits in firmware takes two more registers than a thread has | the sampler's prescaler, pin shift and stuff-bit removal (v2.3) |
| FrSky PXX1, which failed in the blind census | its CRC is computed a byte at a time from a table, which the bit-serial CRC register cannot do alone | a 1-cycle bitwise ALU (v2.4) |
