; bissc_master: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; BiSS-C (the open BiSS C protocol of iC-Haus and the BiSS Association,
; for position encoders), point to point: the master's side, on thread 0,
; beside [bissc_slave] on thread 1, so that the chip can be both ends of
; one link. The master clocks MA; the slave answers on SLO. Both rest
; high. A frame starts with a falling edge of MA; the slave latches its
; position at the first rising edge (LAT), and changes SLO just after
; every rising edge after that, once a bit: the ACK (0) at the second,
; then 0s while it is busy, the start bit (1), the CDS bit (control data
; from the slave, 0 here), the data channel (the position, multi-turn
; bits first if there are any, then the error bit and the warning bit,
; both active low), and its CRC (6 bits, polynomial x^6 + x + 1, 0x43,
; from 0, over the position and the two flags, sent inverted), all most
; significant bit first. At the next rising edge (STP) the slave sends a
; 0 and holds it: MA then stays at rest, high for a CDM bit of 0 (CDM is
; sent inverted), and when MA has not changed for the slave's timeout
; (12.5 to 40 us) SLO goes high, the sign that the slave is ready for the
; next frame.
;
; The master here samples SL a quarter period before each rising edge of
; MA, so it reads there the bit the slave sent after the edge before. It
; goes on clocking until it reads the ACK and then the start bit, up to a
; limit the host gives: a slave further away (a long cable, a line
; driver) answers whole clocks later and is still read, as the BiSS
; description's master does by inserting clocks into the header; the
; sample point within the period is not moved. It reads CDS, the data
; channel and the CRC, and checks the CRC on the CRC register, which
; follows the bits IN takes: after the data channel and the CRC as sent,
; inverted, it holds the remainder of (x^5 + ... + 1) x^6, which is x,
; 0x10 in the register's order, if the frame is good. It does not start
; a frame until SL is high, and if SL stays low for the host's time, it
; reports the slave not ready without clocking. No register
; communication: CDM is always 0 and CDS is passed on as read.
;
; A period of MA is 8 ticks, 4 low and 4 high: CLKDIV 5 at 40 MHz is
; 1 MHz, CLKDIV 2 2.5 MHz (BiSS allows 80 kHz to 10 MHz). SL is sampled
; 6 ticks after the rising edge before; with [bissc_slave] on the same
; chip its answer takes 6 to 8 clock cycles to come back through the two
; input synchronisers, so there CLKDIV is 2 or more.
;
; Pins: P0 = MA, push-pull; P1 = SL, an input. On a board they go to the
; encoder through RS-422 transceivers. Config: [bissc_master_config]:
; set_base 0, set_count 1, in_base 1; threshold 16; in most significant bit
; first, autopush; crc_poly 0x30 (0x43 written low power first), crc_init
; 0, crc_in; timeout_vector [bissc_master_notready], timeout: how long
; to wait for SL high, in ticks.
;
; Host protocol: TX, one word per frame ([bissc_master_words]): the number
; of bits in the data channel less one (N - 1, the two flags included,
; N up to 54) in bits 15-10, and the most clocks the header may take before
; the start bit in bits 9-0. RX: the frame's N + 9 bits, 16 to a word, the
; last word the bits left over (none: a word of 0): CDS, the data channel,
; the 6 CRC bits as sent, then two status bits: 00 read and the CRC right,
; 01 read and the CRC wrong, 10 no ACK or no start bit within the limit,
; 11 the slave not ready; after 10 and 11 the bits before are 0.
next:   pull                    ; a frame: N-1 in bits 15-10, the limit in bits 9-0
        out y, 10               ; the most clocks before the start bit
        wait 1 pin 1 timeout    ; SL high: the slave is ready; if not in time, to [notready]
ackl:   set pins, 0             ; 0: MA falls
        mov isr, null [1]       ; 1..2
        in pins, 1              ; 3: SL, a quarter period before the rising edge
        set pins, 1             ; 4: MA rises (the first time: LAT)
        mov x, isr              ; 5
        jmp !x strl             ; 6: the ACK, a 0: now the start bit
        jmp y-- ackl            ; 7
        jmp noans               ; no ACK in time
strl:   jmp y-- strt            ; 7
        jmp noans               ; no start bit in time
strt:   set pins, 0             ; 0
        mov isr, null [1]       ; 1..2
        in pins, 1              ; 3
        set pins, 1             ; 4
        mov x, isr              ; 5
        jmp !x strl             ; 6: still 0: the slave is busy
        out y, 6                ; 7: the start bit: N-1 data channel bits to come
        set pins, 0             ; 0: the CDS bit
        mov isr, null           ; 1: the start bit dropped
        set x, 5                ; 2: six CRC bits after the data
        in pins, 1              ; 3: CDS, the first bit to the host
        set pins, 1             ; 4
        mov crc, null [2]       ; 5..7: the CRC from the first data bit
data:   set pins, 0 [2]         ; 0..2
        in pins, 1              ; 3: a data bit; each 16 go to the host
        set pins, 1 [2]         ; 4..6
        jmp y-- data            ; 7
cbit:   set pins, 0 [2]         ; 0..2
        in pins, 1              ; 3: a CRC bit, as sent
        set pins, 1 [2]         ; 4..6: after the sixth (STP), MA stays high: CDM 0
        jmp x-- cbit            ; 7
        mov x, crc              ; 0x10 if the CRC is right
        set y, 16
        in null, 1              ; the frame was read
        jmp x!=y wrong
        in null, 1              ; and its CRC is right
        jmp done
wrong:  set y, 1
        in y, 1                 ; or wrong
done:   push                    ; the bits left over
        jmp next
noans:  set x, 0                ; no ACK or no start bit
        jmp fill
notready: set x, 1              ; the timeout vector: SL stayed low
fill:   mov isr, null
        out y, 6                ; N-1
        in null, 7              ; no CDS, no CRC
zero:   in null, 1              ; and no data
        jmp y-- zero
        set y, 1
        in y, 1                 ; the frame was not read
        in x, 1                 ; and why
        push
        jmp next
