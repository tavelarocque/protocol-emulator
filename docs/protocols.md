# Protocols

Every protocol with a program of its own in this repository: its role, its size in
instructions, and what judges it. Until December 2026 this table was in the README,
so the census records (for example [`flex/RESULTS2.md`](../flex/RESULTS2.md)) call it
"the README's table".

Assembly for each is in [`examples/`](../examples); descriptions and limits
are in [`docs/firmware.md`](firmware.md). Each thread has 256 words;
the largest engines are OpenTherm, 137 instructions for both ends, and
RailCom's locomotive decoder, 134 spread over all four pages of its
memory; the EM4100 tag uses 119, the MVB train bus 113, and Ethernet
transmit 70.
The 60 passing blind-census hand-ins across the three rounds and the
pilot's 3 programs are not in this table: their programs, task sheets and hidden
tests are in [`flex/census/`](../flex/census), [`flex/census2/`](../flex/census2),
[`flex/census3/`](../flex/census3) and [`flex/pilot/`](../flex/pilot), and CI
(`census_rtl`) runs all 63 on the
Hardcaml RTL against the reference model.

| Protocol | Role | Instructions | Checked against |
|---|---|---|---|
| UART | TX and RX, full duplex | 15 + 15 | cocotbext-uart |
| SPI | controller, to 5 Mbit/s | 26 | picosoc's SPI flash |
| SPI | device | 23 | cocotbext-spi's controller |
| I2C | controller, with stretching, timeouts and repeated START | 30 | cocotbext-i2c's EEPROM |
| I2C | target | 63 | cocotbext-i2c's controller, 400 kHz |
| JTAG | controller | 11 | cocotbext-jtag and an IEEE 1149.1 device |
| Arm SWD | host | 11 | a target written from ADIv5; sigrok's SWD decoder |
| USB, low speed | host | 49 | usbhostslave's device core; sigrok's USB decoders |
| 1-Wire | controller, with ROM search | 25 | sockit_owm's slave model, three on one wire; sigrok's 1-Wire decoders |
| 10BASE-T Ethernet | transmitter with link pulses, and receiver, 10 Mbit/s | 70 + 14 | a receiver and a sender written from IEEE 802.3, the sender's clock 100 ppm off and its edges jittered; `zlib`'s CRC-32 |
| WS2812 | driver | 16 | a hidden data-sheet timing test; sigrok's WS281x decoder |
| PS/2 | host, both directions | 11 + 21 | a device written from the protocol's rules; sigrok's PS/2 decoder |
| CAN | a node: a transmitter that stuffs the bits, makes the CRC and arbitrates, and a receiver that checks the CRC and acknowledges, all on the chip | 59 + 91 | a node written from ISO 11898-1; sigrok's CAN decoder |
| I2C to SPI | bridge, no host in the data path | 30 + 26 | the I2C and SPI oracles together |
| I2S | transmitter, 16-bit stereo | 11 | sigrok's I2S decoder |
| DMX512 | transmitter | 26 | sigrok's DMX512 decoder |
| Wiegand | transmitter and receiver | 17 + 16 | sigrok's Wiegand decoder; a reader written from the protocol's rules |
| NEC infrared | transmitter, 38 kHz carrier included; receiver | 25 + 33 | sigrok's NEC decoder; a remote written from the protocol's rules, 15% fast and slow |
| MDIO | controller, reads and writes | 7 | a PHY written from IEEE 802.3 clause 22; sigrok's MDIO decoder |
| DALI | controller: forward frames on one thread, and on the other a receiver, through the bit sampler, that reads the gear's answers | 17, 9 | sigrok's DALI decoder |
| RC-5 infrared | transmitter, 36 kHz carrier included; receiver, through the bit sampler | 37, 9 | sigrok's RC-5 decoder; sigrok's IRMP decoder |
| PWM, RC servo | generator | 8 | sigrok's PWM decoder; exact to the cycle |
| NES gamepad | host | 7 | a pad's shift register written from its data sheet; sigrok's gamepad decoder |
| Microwire | controller, any number of bits; a 93C46 EEPROM on it | 10 | an EEPROM written from the datasheet; sigrok's Microwire and 93xx decoders |
| HDMI-CEC | initiator: sends messages, reads each block's acknowledgement, stops at a block that fails | 38 | a follower written from the specification's timing limits; sigrok's CEC decoder |
| RC-6 infrared | transmitter, 36 kHz carrier included: leader, mode, double-width toggle bit, address and command made on the chip | 118 | a receiver written from RC-6's rules; sigrok's RC-6 decoder |
| Step and direction | for stepper motor drivers: moves and ramps, every step exact to the tick | 10 | a DRV8825's inputs written from its timing table; sigrok's stepper motor decoder |
| AM2302 / DHT22, DHT11 | reader: start pulse, 40 bits told apart by their length, and a flag if the sensor stops answering | 27 | a sensor written from the datasheet, at every timing it allows; sigrok's AM230x decoder |
| TDM audio | transmitter, any number of 16-bit slots to a frame | 18 | a codec's receiving side written from the format's rules; sigrok's TDM decoder |
| TLC5620 DAC | its four-wire interface: clocked data, LOAD and LDAC | 12 | the DAC's digital side written from its datasheet; sigrok's TLC5620 decoder |
| Qi | the packets a power receiver sends a charger: preamble, each byte's start, parity and stop bits, and the checksum made on the chip | 105 | a demodulator written from Qi's rules; sigrok's Qi decoder |
| EM4100 | a tag's 64 bits: header, row and column parities and stop bit made on the chip, frames back to back | 119 | a reader written from the tag's rules; sigrok's EM4100 decoder |
| Morse | the host gives each letter's dots and dashes; every mark and gap timed on the chip | 19 | a listener written from the code's rules; sigrok's Morse decoder |
| RC-6, Qi, EM4100, Morse again | framed by the driver instead, on an infrared burst sender and a sender of levels at a fixed rate, which know no code | 7, 3 | the same judges |
| MIDI | on the UART transmitter | no new firmware | sigrok's MIDI decoder |
| LIN | master frames, on the DMX512 transmitter | no new firmware | sigrok's LIN decoder |
| Modbus RTU | requests, on the UART transmitter | no new firmware | sigrok's Modbus decoder, which checks the CRC |
| 24Cxx EEPROM, DS1307 clock, LM75 sensor | on the I2C controller | no new firmware | sigrok's decoder for each; cocotbext-i2c's memory |
| RTC-8564 clock, TCA6408A port expander, MXC6225XU accelerometer, a monitor's EDID | on the I2C controller, each read through a repeated START | no new firmware | sigrok's decoder for each; cocotbext-i2c's memory |
| SPI NOR flash, WS2801 LEDs | on the SPI controller | no new firmware | sigrok's decoder for each; picosoc's flash |
| MAX7219 | on the SPI controller | no new firmware | sigrok's MAX7219 decoder |
| nRF24L01, CC1101, RFM12 and MRF24J40 radios; ENC28J60 Ethernet controller; ADF435x synthesiser; SD card in SPI mode | on the SPI controller | no new firmware | sigrok's decoder for each, reading the commands sent and the bytes a scripted device answers |
| ATSHA204A crypto chip (wake, a Read command with its CRC-16, sleep), PCA9571 port expander | on the I2C controller | no new firmware | each part written from its data sheet as a cocotbext-i2c device; sigrok's decoder for each |
| XFP optical module (identifier and alarm thresholds); HDCP's handshake on an HDMI link (Bcaps, An, Aksv, Bksv, Ri', with no cipher) | on the I2C controller, through a repeated START | no new firmware | cocotbext-i2c's memory laid out as the part's map; sigrok's decoder for each |
| CFP optical module's ID registers | on the MDIO controller, in clause 45 frames the driver builds | no new firmware | a clause 45 device written from IEEE 802.3 and the CFP agreement; sigrok's MDIO and CFP decoders |
| AVR in-system programming of an ATmega168 (enable, signature, fuses) | on the SPI controller, RESET on a fourth pin | no new firmware | the part written from its data sheet; sigrok's AVR ISP decoder |
| ADE7758 energy meter (register writes and reads); X2444M NOVRAM (writes and store; its reads answer on an edge the controller does not sample) | on the Microwire controller | no new firmware | each part written from its data sheet; sigrok's decoder for each |
| PAN1321 Bluetooth module's AT commands; an Amulet display's ASCII protocol | on the UART, both ways | no new firmware | each device scripted from its manual, answering; sigrok's decoder for each |
| ARM ITM trace over SWO, bare and inside TPIU frames | on the UART transmitter | no new firmware | a TPIU formatter written from ARM CoreSight; sigrok's ITM and TPIU decoders |
| DS2408 switch, DS2432 EEPROM, DS28EA00 thermometer | on the 1-Wire controller | no new firmware | each part's commands written from its data sheet, on sockit_owm's slave model; sigrok's decoder for each |
| An STM32's boundary-scan TAP and Cortex-M3 debug port, chained; a MIPS EJTAG session | on the JTAG controller | no new firmware | each TAP written from IEEE 1149.1 and the part's manual; sigrok's decoder for each (for EJTAG, its instruction and processor-access rows: its register rows label the scan before) |
| nRF905 radio, AD5626 DAC, AD7920 ADC, LTC2422 ADC | on the SPI controllers | no new firmware | each part written from its data sheet; sigrok's newer decoder for each |
| LTC2607 DAC (with its global address), MCP23017 port expander | on the I2C controller | no new firmware | each part written from its data sheet as a cocotbext-i2c device; sigrok's newer decoder for each |
| ADXL345 accelerometer (SPI mode 3), ST25R3916 NFC reader (SPI mode 1) | on two new SPI controllers, one for each mode | 26 each | sigrok's newer decoder for each, on its SPI decoder in that mode |
| Wii Nunchuk | on the I2C controller | no new firmware | sigrok's newer Nunchuk decoder |
| Bosch SSI32, ADNS-5020 mouse sensor | on the SPI controller | no new firmware | sigrok's newer decoder for each |
| ST7735 display controller | on the SPI controller, D/C on a fifth pin whose mode the host sets | no new firmware | sigrok's newer ST7735 decoder |
| TI SDQ: a BQ2022A's ROM and memory | on the 1-Wire controller, whose timing SDQ shares | no new firmware | the part scripted from TI's data sheet; sigrok's newer SDQ decoder |
| SBUS (radio control receiver to flight controller) | transmitter, the line inverted | 22 | a receiver written from SBUS's rules; sigrok's newer SBUS decoder |
| DShot (flight controller to ESC) | transmitter, DShot600 | 19 | a DShot decoder published by hyp0dermik |
| XY2-100 (laser galvanometer scanners) | controller, both axes at 2 MHz | 17 + 20 | sigrok's newer XY2-100 decoder |
| Digital caliper data port | the caliper | 21 | sigrok's newer caliper decoder |
| MIPI I3C, SDR | controller with ENTDAA, SCL at 2 MHz, SDA open-drain throughout | 63 | four targets written from the I3C Basic specification; an I3C decoder published by xyphro |
| SAE J2716 SENT (automotive sensors) | transmitter, 3 us tick | 59 | a SENT decoder published by enp6s0 |
| SAE J1850 VPW (OBD-II) | transmitter, 10.4 kbit/s | 55 | sigrok's newer J1850 VPW decoder, and the CRC checked here |
| Sony SIRC infrared | transmitter, with carrier | 40 | sigrok's newer SIRC decoder; sigrok's IRMP decoder |
| SLE 4442 memory card | reader | 40 | the card written from its data sheet; sigrok's newer SLE44xx decoder |
| Compact JTAG (IEEE 1149.7) | probe, OScan1 | 55 | a target written from IEEE 1149.7; sigrok's newer cJTAG decoder |
| PJON over PJDL | sender, any of PJDL's modes | 56 | sigrok's newer PJDL and PJON decoders |
| NXP LFAST with SIPI | sender, 5 Mbit/s at 25 MHz | 33 | sigrok's newer LFAST and SIPI decoders |
| MIL-STD-1553B | bus controller at 1 Mbit/s, with a second thread reading every word back | 53 + 23 | a remote terminal written from the standard; sigrok's 1553 decoder from pull request #28 |
| ARINC 429 | sender, 100 kbit/s | 38 | two ARINC 429 decoders, by Aleksandr-Kai and by FrancescoTalotta |
| SpaceWire | sender, data and strobe, 2 Mbit/s at 10 MHz, 5 clocks a bit | 45 + 13 | sigrok's SpaceWire decoder from pull request #82 |
| ISO 7816-3 smart card | reader, with the card's clock on the other thread | 62 + 2 | a card written from ISO 7816-3; two ISO 7816 decoders, by svenso and by arthursimas1 |
| TPM 2.0 over SPI (TCG TIS) | on the SPI controller, wait states polled in one selection | no new firmware | the TPM written from the TCG specifications; sigrok's TPM decoders from pull request #88, and ghecko's |
| KNX TP1 | sender that reads the receiver's ACK | 63 | a device written from the TP1 rules; two KNX decoders, by mwalle and by the selfbus project |
| MVB (IEC 61375 train bus) | master and slave frames, 1.5 Mbit/s | 113 | a receiver written from published descriptions (the standard's text was not available); yeckel's MVB decoder |
| SMPTE linear timecode | sender, 25 frames a second | 78 | sigrok's timecode decoder from pull request #136 |
| DCC (NMRA S-9.2, model railways) | a command station's track signal, both rails | 63 | two DCC decoders: sigrok's from pull request #129, and littleyoda's |
| OpenTherm (boilers and room thermostats) | the thermostat and the boiler at once, one program on two threads, each reading the other's line | 137 | sigrok's OpenTherm decoder from pull request #120 |
| Apple Desktop Bus (ADB) | host and a keyboard at once on one wire, three threads | 45 + 61 | a reader written from Apple's ADB specification; tmk's ADB decoder |
| Joybus (N64 and GameCube controllers) | a console and a GameCube controller on one wire, one on each thread | 33 + 87 | two Joybus decoders: loopj's, and kipcode66's for the GameCube |
| IEBus mode 2 (NEC, car audio) | a master and a unit on one bus, the unit's ACKs read by the master | 57 + 72 | a reader written from the IEBus rules; sigrok's IEBus decoder from pull request #106 |
| RailCom (RCN-217, DCC's way back) | the whole system on four threads: a command station that makes the cutout, a locomotive decoder that answers in it, a detector that reads the answers | 77 + 134 + 85 + 41 | a reader written from RCN-210, RCN-211 and RCN-217; sigrok's DCC decoder from pull request #129, which reads RailCom too, and littleyoda's for the track |
| Kaseikyo infrared (Panasonic's 48-bit format) | transmitter, 37 kHz carrier included: leader, parity nibble, check byte and every bit made on the chip | 99 | a receiver written from the published format; sigrok's IRMP decoder |
| Denon and Sharp infrared | transmitter, 38 kHz carrier included: both frames of a key press, the second inverted, made on the chip from one word | 32 | a receiver written from the published format; sigrok's IRMP decoder |
| LEGO Power Functions IR | the speed remote: the LRC, the 38 kHz carrier and the five messages of a key at the channel's times, all made on the chip | 85 | a reader written from LEGO's protocol document (v1.20); sigrok's IRMP decoder |
| RC-MM infrared (Philips) | transmitter, 12, 24 and 32-bit frames, the 36 kHz carrier lit a quarter of each period, frames 27.8 ms apart | 78 | a reader written from published descriptions of RC-MM; sigrok's IRMP decoder |
| FDX-B (ISO 11784/11785, animal identification tags) | a tag sending its telegram and a reader of it at once, on three threads | 60 + 34 + 46 | a reader written from published descriptions of ISO 11784/11785 (the standards' text was not available); swdee's FDX-B decoder |
| MFM floppy disk (IBM System 34 format, as a PC's controller writes it) | the write data line, sector ID and data fields: the MFM clock bits, the A1 marks with their clock left out and both CRC-16s made on the chip, on two chained threads | 58 + 3 | a reader written from the IBM format; David Wiens's MFM decoder |
| BiSS-C (position encoders) | the master and an encoder at once, one on each thread, the CRC-6 made by one and checked by the other | 57 + 38 | a reader written from the BiSS C protocol description; gb16001's BiSS-C decoder |
| TI HDQ (bq27000 battery fuel gauges) | the host and a gauge at once on one wire, the gauge's registers kept by its driver | 36 + 54 | a reader written from TI's bq27000 data sheet and HDQ application report; nicolas17's HDQ decoder |
| SVI2 (serial VID interface 2.0, used by AMD processors) | the processor and its voltage regulator at once, commands one way and telemetry the other, four threads | 53 + 52 + 58 + 36 | a reader written from a published regulator datasheet; himko9's SVI2 decoder |
| WCH RVSWD (the two-wire debug interface of CH32V RISC-V microcontrollers) | the debug probe and the chip's debug module at once, reads and writes of its registers both ways on one data wire, four threads | 61 + 31 + 61 + 50 | a reader written from ch32fun's bit-banged probe (minichlink), as no specification is published; perigoso's RVSWD decoder |
| KeeLoq (code hopping, as the Microchip HCS300 and HCS301 encoders send it) | the encoder: the KeeLoq cipher computed on the chip, 528 rounds with the key in a thread of its own, and the 66-bit code word sent as pulse-width modulation, four threads | 93 + 38 + 35 + 41 | KeeLoq and a reader written from the HCS301 data sheet; two KeeLoq decoders: sigrok's from pull request #116, and RoganDawes's, which decrypts each hopping code |
| ADAT (Alesis eight-channel optical audio, the lightpipe bit stream) | the transmitter: the 256-bit frames, sync, user bits and the 1 before every nibble built on one thread, NRZI on the line on a second, 5 ticks a bit (31.25 kHz frames at 40 MHz, not the standard 48 kHz) | 63 + 5 | a reader written from published descriptions of the format; Hans Baier's ADAT decoder |
| Telink SWire (the debug and programming wire of Telink's TLSR chips) | the master (a programmer) and a slave at once on one wire, the slave's memory kept by its driver | 41 + 71 | a reader written from Telink's SWire description and TlsrComProg's frames; hacst's SWire decoder |
| TM1637 (LED display driver, two-wire bus) | a microcontroller and the display driver at once: digits, brightness and key reads, three threads | 62 + 64 + 20 | a reader written from the TM1637 data sheet; mrkalePythonApp's TM1637 decoder, on his tmc bus decoder |
| Onkyo RI (Remote Interactive, the 3.5 mm link between Onkyo audio components) | a component sending codes and one receiving them at once, two threads; the receiver checks each message's times, header and footer | 26 + 32 | a reader written from the times of a published Arduino library (no specification is published); Janusz Kostorz's Onkyo RI decoder from sigrok pull request #65 |

The "checked against" models are other people's wherever one exists. For
SWD, PS/2 and CAN the device model is written here from the standard, so
the pins are also recorded and handed to sigrok's protocol decoders, which
this project did not write ([`test/sigrok.py`](../test/sigrok.py)). Every
protocol from I2S down is judged the same way, by sigrok's decoder for it.
The USB, 1-Wire and WS2812 recordings go to sigrok as well, beside the
device models. In all but three of those tests (DS1307, PWM and the
on-chip capture) one bit is then wrong on the wire, forced on the recording
or made by the output injector, and the decoder's verdict must change. Fifty-five of those protocols are judged
by decoders the packaged sigrok-cli 0.7.2 does not ship: twenty-six from
sigrok's own newer source, eleven from sigrok pull requests not merged
(MIL-STD-1553, SpaceWire, TPM over SPI, SMPTE timecode, DCC, RailCom,
OpenTherm, IEBus, KeeLoq, ADAT and Onkyo RI; Onkyo RI's was closed),
DSView's for FrSky PXX1, and the rest published by others (SENT,
DShot, I3C, ISO 7816, ARINC 429, KNX, MVB, ADB, Joybus, FDX-B, MFM,
BiSS-C, HDQ, SVI2, WCH RVSWD, Telink SWire, TM1637), with a second decoder
for the smart card, ARINC 429, KNX, the TPM, DCC, RailCom's track, the
GameCube controller and KeeLoq; a test must pass both. These are
less reviewed than sigrok's own, and where one misreads a correct
waveform the test's docstring says how.
[`test/extra_decoders.sh`](../test/extra_decoders.sh) fetches each at a fixed
commit for the tests; none is copied into this repository.
RC-5 and SIRC are judged a second time by sigrok's IRMP decoder, and
the Kaseikyo, Denon and Sharp, LEGO Power Functions and RC-MM
transmitters by it alone of the outside decoders. It hands the
receiver's output to IRMP, a C library that recognises about 50 infrared
protocols and must name the right one; the script builds that library
from sigrok's source at the same commit.
Ethernet has only the receiver and sender written here from the standard,
with the CRC-32 from `zlib`.
