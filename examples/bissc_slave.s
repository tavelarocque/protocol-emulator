; bissc_slave: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; BiSS-C, the slave's side: an encoder, on thread 1 beside [bissc_master]
; (see there for the frame), with pins of its own. It changes SLO one
; clock tick after it sees each rising edge of MA: the ACK at the second,
; the start bit at the third (its processing time is the least BiSS
; allows, two periods), CDS (0) at the fourth, then the data channel the
; host gave, and the CRC, made on the CRC register from the bits OUT sends
; and read inverted, its first bit in bit 0. Then the stop bit, a 0, at
; every rising edge after that. Every wait for an edge after the first is
; a [wait ... timeout]: when MA has not changed for the timeout, at the end
; of a frame or in the middle of one the master gave up, the wait goes to
; [frame], where the slave takes the host's next answer and then sets SLO
; high, ready. So SLO stays low after a frame until the host has given the
; next answer: a master waits for it. CDM is not read.
;
; Pins: P2 = MA, an input; P3 = SLO, push-pull. Config:
; [bissc_slave_config]: out_base 3, set_base 3, set_count 1; threshold 16;
; out most significant bit first; crc_poly 0x30, crc_init 0, crc_invert;
; timeout_vector [bissc_slave_frame], timeout: the BiSS timeout, 12.5 to
; 40 us, in ticks. A tick should be a clock cycle (CLKDIV 1): the slave
; must answer within the master's three quarters of a period.
;
; Host protocol: TX: first, once, the number of bits in the data channel
; less one (N - 1, the flags included, up to 53). Then for each frame
; ([bissc_slave_words]) the data channel's N bits, most significant first,
; 16 to a word from bit 15, the last word padded with 0s: the position,
; then the error bit and the warning bit, 1 for none. The first word is
; taken before SLO goes high, the others during the frame, so the host
; gives a frame's words together.
        set pins, 0             ; not ready
        pull                    ; N-1
        mov x, osr
frame:  set pins, 0             ; the timeout vector: SLO low until there is an answer
        pull                    ; the next answer's first word
        set pins, 1             ; ready
        wait 0 pin 2            ; the master's first falling edge, whenever it comes
        wait 1 pin 2 timeout    ; LAT: the answer given is the one latched
        wait 0 pin 2 timeout
        wait 1 pin 2 timeout
        set pins, 0             ; the ACK
        mov y, x
        mov crc, null
        wait 0 pin 2 timeout
        wait 1 pin 2 timeout
        set pins, 1             ; the start bit
        wait 0 pin 2 timeout
        wait 1 pin 2 timeout
        set pins, 0             ; CDS, 0
bit:    wait 0 pin 2 timeout
        wait 1 pin 2 timeout
        out pins, 1             ; a data bit, into the CRC
        jmp !y csum
        jmp y-- more
more:   jmp !osre bit
        pull                    ; the next 16 bits
        jmp bit
csum:   mov isr, crc            ; the CRC, inverted, its first bit in bit 0
        set y, 5
cbit:   wait 0 pin 2 timeout
        wait 1 pin 2 timeout
        mov pins, isr           ; a CRC bit
        in null, 1              ; the next to bit 0
        jmp y-- cbit
stop:   wait 0 pin 2 timeout
        wait 1 pin 2 timeout
        set pins, 0             ; the stop bit, held until the timeout
        jmp stop
