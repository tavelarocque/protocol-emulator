; PJON (local mode, header 0x02, CRC8) over PJDL mode 4, sender only.
; Thread 0, P0 push-pull. Config: clkdiv=20, crc_poly=0x97, crc_init=0,
; threshold 8 (default), out/set base 0, count 1 (defaults).
; One tick = 20 cycles: data bit = 13 ticks, padding bit = 30 ticks,
; sync pad = 43 ticks, byte = 147 ticks. Times below are ticks after the
; rise R of the pad being sent.
; Registers in a frame: X = length L = n + 6, then the count of FIFO bytes
; left (stops at 6 = Y). Bytes go out LSB first through OUT, so the CRC
; register (poly 0x97 reflected, from 0) follows every data bit.

start:  set pins, 0             ; P0 low at once (shows at cycle 1)
packet: set x, 31
gap:    jmp x-- gap [15]        ; 32 x 16 = 512 ticks low (10240 cycles)
        pull                    ; OSR = word 1 (n << 8 | rx); stalls low when done
        mov isr, osr            ; keep word 1 for the rx byte
        out null, 8             ; skip rx (CRC restarted below)
        out x, 4                ; X = n
        set y, 9
l1:     jmp !x l1d              ; Y = 9 - n
        jmp y-- l1b
l1b:    jmp x-- l1
l1d:    set x, 15
l2:     jmp !y l2d              ; X = 15 - (9 - n) = n + 6
        jmp x-- l2b
l2b:    jmp y-- l2
l2d:    mov osr, isr            ; OSR = word 1, rx in bits 7..0
        mov crc, null           ; CRC from 0
        set y, 3
; frame initializer (3 pads) and the rx byte's own pad
ipad:   set pins, 1 [15]        ; R      rise
        nop [13]                ; R+16
        set pins, 0 [11]        ; R+30   fall
        jmp y-- ipad            ; R+42
rxb:    out pins, 1 [11]        ; R+43 + 13k
        jmp !osre rxb
; header 0x02
        set pins, 1 [15]        ; R
        set y, 2                ; R+16
        mov osr, y [12]         ; R+17
        set pins, 0 [12]        ; R+30
hdb:    out pins, 1 [11]        ; R+43
        jmp !osre hdb
; length L = n + 6
        set pins, 1 [15]        ; R
        mov osr, x [13]         ; R+16
        set pins, 0 [11]        ; R+30
        set y, 6                ; R+42
lnb:    out pins, 1 [11]        ; R+43
        jmp !osre lnb
; meta CRC of rx, header, length
        set pins, 1 [15]        ; R
        mov osr, crc [13]       ; R+16  read stops the CRC
        set pins, 0 [12]        ; R+30
mcb:    out pins, 1 [11]        ; R+43
        jmp !osre mcb
; sender ID. CRC of the first four bytes is 0, so restarting from 0 here
; gives the CRC of every byte from the receiver ID on.
        set pins, 1 [15]        ; R
        mov crc, null           ; R+16
        pull [12]               ; R+17  OSR = sender
        set pins, 0 [11]        ; R+30
        jmp bits                ; R+42
; payload byte
more:   jmp x-- m2              ; R+16  X >= 7, always taken
m2:     pull [12]               ; R+17  OSR = payload byte
        set pins, 0 [12]        ; R+30
bits:   out pins, 1 [11]        ; R+43
        jmp !osre bits
; pad after a sender or payload byte: another payload byte, or the end CRC
pad:    set pins, 1 [14]        ; R
        jmp x!=y more           ; R+15
        mov osr, crc [13]       ; R+16  end CRC
        set pins, 0 [12]        ; R+30
ecb:    out pins, 1 [11]        ; R+43
        jmp !osre ecb
        set pins, 0             ; R+147 end of frame, line low
        jmp packet
