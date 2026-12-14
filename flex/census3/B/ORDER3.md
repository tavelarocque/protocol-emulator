# Round 3, Part B: the order

drand default mainnet chain, round 6725846 (published at Unix time 1797206400, the first at or after 2026-12-14 00:00 UTC).

Randomness: `80b0dfe6ef5c06d1aabdf6a19fa8a02f199af417d55e857a2819b2040084a750`

Signature: `98d3baa04ef905357b95035ebc076a863b303049070527b167377760c4f52a6ce1feb42f49eac7654ed58c6733bebb5c00b2382c749e14e962a226a018d1009276264167939730beb9593d1c07d00388fd64e1deba92430a9a653e49f4b3eb93`

SHA-256 of the signature equals the randomness: checked.

Each line of PREREG3's Part B list, exactly as written after its number, was hashed as `<randomness>:<line>`; the lines are sorted by that hash. The first 10 are attempted, in this order.

| Order | List no. | Line | SHA-256 prefix | Attempted |
|---|---|---|---|---|
| 1 | 11 | USB Power Delivery: receiver of BMC packets, checking the CRC (`usb_power_delivery`) | `107e873f27a3bc11` | yes |
| 2 | 10 | CAN: a receiver that removes stuff bits, checks the CRC and acknowledges (`can`) | `201b2bf9fc255169` | yes |
| 3 | 18 | SAE J1850 VPW: receiver (`sae_j1850_vpw`) | `2902430ef0c0b6b7` | yes |
| 4 | 1 | UART: receiver, 8N1, rate set by the host, the sender's clock up to 3% off (`uart`) | `314c8dc1d6dc5aaf` | yes |
| 5 | 8 | Sony SIRC infrared: receiver of the demodulated signal, 12, 15 and 20 bits (`ir_sirc`) | `42694b434e0302a1` | yes |
| 6 | 16 | Wiegand: receiver, 26 and 34 bits (`wiegand`) | `4e71b3311ac3a97e` | yes |
| 7 | 7 | RC-6 infrared: receiver of the demodulated signal, mode 0 (`ir_rc6`) | `52aadc4d8aeb5bd2` | yes |
| 8 | 12 | S/PDIF: receiver of biphase-mark audio frames (`spdif`) | `53af3c96f32e6f71` | yes |
| 9 | 4 | TDM audio: receiver, the host choosing the slot count (`tdm_audio`) | `58e4d43e814ac1a5` | yes |
| 10 | 15 | PS/2: host receiving a keyboard's scan codes (`ps2`) | `5f27896761cbe938` | yes |
| 11 | 20 | 1-Wire: a slave answering a ROM search and a read (`onewire_link`) | `7b069d20a6cec3ce` | no |
| 12 | 13 | Miller code: receiver (`miller`) | `8be1a7f868d63af1` | no |
| 13 | 3 | I2S: receiver, 16-bit stereo, clocked by the sender (`i2s`) | `a8bcfe812880b20b` | no |
| 14 | 9 | DALI: receiver of forward frames (`dali`) | `ac6176056e780f2d` | no |
| 15 | 14 | EM4100: reader of a tag's Manchester stream, checking the parities (`em4100`) | `aed80f88c9e211f5` | no |
| 16 | 6 | RC-5 infrared: receiver of the demodulated signal (`ir_rc5`) | `bd45d12f3f248289` | no |
| 17 | 5 | NEC infrared: receiver of the demodulated signal, the remote up to 15% fast or slow (`ir_nec`) | `c5a66a4abed6a114` | no |
| 18 | 17 | DMX512: receiver, the break, the start code and the slots (`dmx512`) | `e5a80a6e9a942d83` | no |
| 19 | 19 | Digital caliper data port: reader (`caliper`) | `ea56015761943f96` | no |
| 20 | 2 | SPI: device, mode 0, receiving each byte and replying with the host's next word (`spi`) | `fe6ff8e0400f03bd` | no |
