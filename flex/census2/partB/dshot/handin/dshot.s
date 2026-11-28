; DShot600 transmitter, thread 0, P0 push-pull.
; Config: clkdiv=2 (one tick = 2 cycles at 48 MHz), threshold=16,
; out LSB first (default), in_msb_first=1 (ISR shifts left),
; crc_poly=0x8 (x^4+1, low power first), crc_init=0.
; Bit = 40 ticks: high 15 ticks (0) or 30 ticks (1), period 40 ticks.
frame:  set pins, 0             ; line low (start of run, and idle)
        set x, 15
gap:    jmp x-- gap [15]        ; 16 x 16 = 256 ticks of idle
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
        set y, 11               ; 12 data bits
dbit:   set pins, 1 [14]        ; rise at 0
        out pins, 1 [14]        ; at 15 ticks (30 cycles): line = bit
        set pins, 0 [8]         ; at 30 ticks (60 cycles): low
        jmp y-- dbit            ; next rise at 40 ticks
        set pins, 1             ; rise of checksum bit 0
        mov osr, crc            ; CRC of the 12 bits, first bit in bit 0
        set y, 3 [11]
        jmp cout
crise:  set pins, 1 [14]
cout:   out pins, 1 [14]
        set pins, 0 [8]
        jmp y-- crise
        jmp frame
