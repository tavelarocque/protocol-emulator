; P0 DShot600. High 25 clocks, then data 25 clocks, then low.
; Each 200-clock group has 17, 16 and 17 trailing low clocks.
frame:  set pins, 0             ; line low (start of run, and idle)
        set x, 31
gap:    jmp x-- gap [15]        ; 32 x 16 = 512 ticks of idle
        pull                    ; OSR = word (T in bit 15, value in 10..0)
        mov y, osr              ; keep a copy
        out null, 15
        out x, 1                ; X = T
        mov osr, y              ; word again
        in x, 1                 ; ISR <- T (first in ends highest)
        set y, 10
rev:    out x, 1                ; value bits v0..v10
        in x, 1
        jmp y-- rev
        mov osr, isr            ; bit 0 = v10 ... bit 10 = v0, bit 11 = T
        mov crc, null           ; CRC restarts from 0
        set y, 3                ; four triplets of payload
triplet:
        set pins, 1 [15]
        nop [8]
        out pins, 1 [15]
        nop [8]
        set pins, 0 [15]
        nop
        set pins, 1 [15]
        nop [8]
        out pins, 1 [15]
        nop [8]
        set pins, 0 [15]
        set pins, 1 [15]
        nop [8]
        out pins, 1 [15]
        nop [8]
        set pins, 0 [15]
        jmp y-- triplet

        set pins, 1 [15]        ; first checksum bit
        mov osr, crc [8]
        out pins, 1 [15]
        nop [8]
        set pins, 0 [15]
        nop
        set pins, 1 [15]
        nop [8]
        out pins, 1 [15]
        nop [8]
        set pins, 0 [15]
        set pins, 1 [15]
        nop [8]
        out pins, 1 [15]
        nop [8]
        set pins, 0 [15]
        nop
        set pins, 1 [15]
        nop [8]
        out pins, 1 [15]
        nop [8]
        set pins, 0 [15]
        jmp frame
