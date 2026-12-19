# Protocol emulator v2.6 | Bench record

**Untested on hardware: no chip exists yet. Checked in simulation only.**
The setup code for demo board v3 (step 3) has never been run anywhere.

Date __________ Operator __________________ Board / revision __________________

Chip / shuttle / project ________________________ SDK __________ Kit commit __________

Supply __________ Voltage __________ Measured at __________ Idle current __________

Clock source __________ Scope __________ Analyser / driver ______________________

Use the [checklist](README.md) in order. Write P or F. Leave unrun steps
blank. Mark the optional part N/A if absent. LOOK needs a PC verdict.
Use hex for bytes. Count bytes and bits from zero.

| Step | Expected | Measured | P/F | Notes or trace |
|---|---|---|---|---|
| 1. Unpowered | v3, seated, DIP off, uio free | __________ | ___ | __________ |
| 2. USB power | USB and 3v3 LEDs, REPL | __________ | ___ | __________ |
| 2. Current | Stable per board limits | __________ | ___ | __________ |
| 3. Selection | Correct project, ASIC_RP_CONTROL | __________ | ___ | __________ |
| 3. Clock / reset | 10 MHz, reset released | __________ | ___ | __________ |
| 3. MCU on uio | OE 00, all pulled high | __________ | ___ | __________ |
| 4. SPI link | CLKDIV A55A, 5AA5, restored | __________ | ___ | __________ |
| 5. Bare self-test | 16/16 including 8 pads | __________ | ___ | __________ |
| 6. UART queued | LOOK, 5 bytes | __________ | ___ | __________ |
| 7. Probes attached | Ground shared, link still passes | __________ | ___ | __________ |
| 7. UART capture | 68 65 6C 6C 6F | __________ | ___ | __________ |
| 8. SBUS off | Byte 6 = 37, clean | __________ | ___ | __________ |
| 8. SBUS armed | 3F, one parity error at bit 81 | __________ | ___ | __________ |
| 8. SBUS left alone | 37, clean. INJ 0 4 4 | __________ | ___ | __________ |
| 8. CAN off | 01 02 03, CRC 1CB9, no ACK | __________ | ___ | __________ |
| 8. CAN armed | 01 06 03, 1CB9 vs 428A, no ACK | __________ | ___ | __________ |
| 8. CAN left alone | Clean CRC, no ACK. INJ 0 4 4 | __________ | ___ | __________ |
| 9. WS2812 | FF8000, 0040FF | __________ | ___ | __________ |
| 9. MIDI | Note 60 on 100, off 0 | __________ | ___ | __________ |
| 9. SPI bare | 9F 00 00 00, reply FF FF FF | __________ | ___ | __________ |
| 9. Four together | UART 55 41, MIDI 60, A5, 1234 ABCD | __________ | ___ | __________ |
| 9. Optional flash | Part __________ ID __________ | __________ | ___ | __________ |

Disconnect probes and part. Confirm uio is free. Record actual clock and
supply. Stop at the first failure.

| Step | Expected | Measured CLK | Voltage | Current | Count | P/F | Notes |
|---|---|---|---|---|---|---|---|
| 10. Link | A55A 5AA5 | ______ | ______ | ______ | ______ | ___ | ______ |
| 10. 10 MHz | 16/16 | ______ | ______ | ______ | ______ | ___ | ______ |
| 10. 20 MHz | 16/16 | ______ | ______ | ______ | ______ | ___ | ______ |
| 10. 40 MHz | 16/16 | ______ | ______ | ______ | ______ | ___ | ______ |
| 10. Return | 10 MHz | ______ | ______ | ______ | ______ | ___ | ______ |

First failure / conditions ____________________________________________________

Repeat result __________________________ Overall __________ Initials __________
