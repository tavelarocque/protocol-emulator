# Round 2, Part B: the order

drand default mainnet chain, round 6679766 (published at Unix time 1795824000).

Randomness: `29eb610b70ce8fcfd8849379a70c7261c398be9627fcc9b6f30a7bd81da51110`

Signature: `a95f6bdefccba091504564a1fc26b59e6a36c1383a51494788cd740f306ee6c4e96efa27821fbd389b1624e9fce28e6a1317a1577d952288cf035cfd2ff9597a2959d93b3d291f23f8a1e200cbb13b20f8378d934026aea91b2d1ce6f7445182`

SHA-256 of the signature equals the randomness: checked.

Each line of PREREG2's Part B list, exactly as written after its number, was hashed as `<randomness>:<line>`; the lines are sorted by that hash. The first 20 are attempted, in this order.

| Order | List no. | Line | SHA-256 prefix | Attempted |
|---|---|---|---|---|
| 1 | 6 | JTAG: controller | `066accde215f9fcc` | yes |
| 2 | 29 | DShot: transmitter, DShot600 | `0bb7de6ad0bb3265` | yes |
| 3 | 8 | USB, low speed: host | `0be1a29c76527510` | yes |
| 4 | 42 | SpaceWire: sender, data and strobe | `0da28def5b10dbda` | yes |
| 5 | 25 | AM2302 / DHT22, DHT11: reader | `1b525b107a191d46` | yes |
| 6 | 12 | CAN: a node that stuffs the bits, makes the CRC and arbitrates, and a receiver that checks the CRC and acknowledges | `1c1981132fc7c9f2` | yes |
| 7 | 4 | I2C: controller, with stretching, timeouts and repeated START | `28a49cf05861bc3f` | yes |
| 8 | 23 | HDMI-CEC: initiator, reading each block's acknowledgement | `2dd733d08591f424` | yes |
| 9 | 38 | PJON over PJDL: sender | `2ecee1c96353c8cc` | yes |
| 10 | 27 | TLC5620 DAC: clocked data, LOAD and LDAC | `3b633644141593c4` | yes |
| 11 | 41 | ARINC 429: sender, 100 kbit/s | `3da4b7dcac133c2e` | yes |
| 12 | 30 | XY2-100: controller, both axes at 2 MHz | `451b591134c6e308` | yes |
| 13 | 15 | Wiegand: transmitter and receiver | `4623a9da74b7ee2a` | yes |
| 14 | 46 | SMPTE linear timecode: sender, 25 frames a second | `497787ef69b148ac` | yes |
| 15 | 31 | Digital caliper data port: the caliper | `4ccae3a0b0f3b045` | yes |
| 16 | 28 | SBUS: transmitter, the line inverted | `53753905289aec59` | yes |
| 17 | 5 | I2C: target | `5d8009c642f84943` | yes |
| 18 | 33 | SAE J2716 SENT: transmitter, 3 us tick | `644d82e376401077` | yes |
| 19 | 39 | NXP LFAST with SIPI: sender | `6a014a7785f767c0` | yes |
| 20 | 14 | DMX512: transmitter | `6dc58e1c028a03ae` | yes |
| 21 | 7 | Arm SWD: host | `6ead9776e18dd74f` | no |
| 22 | 44 | KNX TP1: sender that reads the receiver's ACK | `72dd3a1cf83f5133` | no |
| 23 | 34 | SAE J1850 VPW: transmitter, 10.4 kbit/s | `75b9a898709a7265` | no |
| 24 | 36 | SLE 4442 memory card: reader | `765121b633c56636` | no |
| 25 | 40 | MIL-STD-1553B: bus controller, with a second thread reading every word back | `7920e3411edd265d` | no |
| 26 | 26 | TDM audio: transmitter, any number of 16-bit slots to a frame | `7c90ff366afa46f5` | no |
| 27 | 11 | PS/2: host, both directions | `8a6bbf6bd7ec05da` | no |
| 28 | 9 | 1-Wire: controller, with ROM search | `8fac0896b529b822` | no |
| 29 | 10 | WS2812: driver | `95c7a479b835fa60` | no |
| 30 | 32 | MIPI I3C, SDR: controller with ENTDAA | `96203c97debe4fe5` | no |
| 31 | 3 | SPI: device | `9a33e3b7a0076cef` | no |
| 32 | 35 | Sony SIRC infrared: transmitter, with carrier | `a20b5740696cf932` | no |
| 33 | 13 | I2S: transmitter, 16-bit stereo | `a49aad51a440dc9b` | no |
| 34 | 37 | Compact JTAG (IEEE 1149.7): probe, OScan1 | `b1cb754a5cf7061c` | no |
| 35 | 19 | RC-5 infrared: transmitter, 36 kHz carrier included; receiver | `b447236aaab01a25` | no |
| 36 | 22 | Microwire: controller, any number of bits; a 93C46 EEPROM on it | `bbb32e6f04e72566` | no |
| 37 | 43 | ISO 7816-3 smart card: reader, with the card's clock on the other thread | `bea0f745a8a7881a` | no |
| 38 | 16 | NEC infrared: transmitter, 38 kHz carrier included; receiver | `c238d70a6edcf3e9` | no |
| 39 | 1 | UART: TX and RX, full duplex | `ca53b0cf3a66f13c` | no |
| 40 | 18 | DALI: controller, forward frames on one thread, and a receiver that reads the gear's answers on the other | `ccc1fb2aabd23204` | no |
| 41 | 21 | NES gamepad: host | `d224380b16838cff` | no |
| 42 | 2 | SPI: controller, to 5 Mbit/s | `d393c77f7af3edc0` | no |
| 43 | 24 | Step and direction: moves and ramps, every step exact to the tick | `ea36551732e45519` | no |
| 44 | 17 | MDIO: controller, reads and writes | `f00d7aa96057b3a2` | no |
| 45 | 45 | MVB (IEC 61375 train bus): master and slave frames | `f0c37f77414d3d53` | no |
| 46 | 20 | PWM, RC servo: generator | `fa15be1faf7e08c4` | no |
