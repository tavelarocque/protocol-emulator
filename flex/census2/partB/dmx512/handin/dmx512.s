; DMX512-A transmitter on P0, thread 0, 50 MHz core clock.
; Run with clkdiv=200: one tick = 200 cycles = one DMX bit (4 us).
; Every instruction below is therefore one bit time, plus its delay ticks.
; Words: bits 7..0 the byte, bit 8 set on the last byte of a packet.
;
; Packet timing in ticks (1 tick = 200 cycles):
;   BREAK = 16 + 1 + 16*(8+1)      = 161 ticks = 32,200 cycles
;   MAB   = 16 + 1 + 16*(6+1) + 1  = 130 ticks = 26,000 cycles
;   slot  = 11 ticks, next start bit 13 ticks after (MTBF 400 cycles)
;   after the last slot the next BREAK falls 14 ticks after its start bit
;   (MBB 600 cycles); BREAK to BREAK is at least 161+130+14 = 305 ticks
;   = 61,000 cycles for a start-code-only packet.

pkt:    pull                    ; wait for a packet's first word; line stays high
        set pins, 0     [15]    ; BREAK: line low
        set x, 8
brk:    jmp x-- brk     [15]    ; 9 x 16 ticks
        set pins, 1     [15]    ; MAB: line high
        set x, 6
mab:    jmp x-- mab     [15]    ; 7 x 16 ticks
        jmp slot                ; last tick of MAB; OSR holds the start code
next:   pull                    ; next byte of this packet (MTBF tick)
slot:   set pins, 0             ; start bit (bit 0 of the slot)
        out pins, 1             ; data bit 0 (LSB first)
        out pins, 1
        out pins, 1
        out pins, 1
        out pins, 1
        out pins, 1
        out pins, 1
        out pins, 1             ; data bit 7
        set pins, 1             ; first stop bit
        out x, 1                ; second stop bit: X = last-byte flag
        jmp !x next             ; mark tick; not the last byte: next slot
        jmp pkt                 ; last byte: MBB, then wait for the next packet
