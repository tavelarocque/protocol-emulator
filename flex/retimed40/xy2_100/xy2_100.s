; P0 clock, P1 sync, P2 X, P3 Y. Send 001, 16 positions, parity.
; Split the positions in two loops of eight using the ISR full flag.
        .side_set 1
start:  pull               side 0 [7]
        mov isr, osr       side 0 [7]
        pull               side 0 [7]
        mov y, osr         side 0 [7]
        set x, 3           side 0 [7]
b0:     mov pins, null     side 1
        set pins, 1        side 1 [7]
        nop                side 1
        nop                side 0 [7]
        nop                side 0 [1]
        nop                side 1 [7]
        nop                side 1 [1]
        nop                side 0 [7]
        nop                side 0 [1]
        mov pins, x        side 1 [2]
        mov x, isr         side 1 [2]

la:     mov osr, y         side 1 [3]
        out y, 1           side 0 [1]
        in y, 1            side 0
        mov y, osr         side 0
        mov osr, x         side 0
        out x, 1           side 0 [1]
        in x, 1            side 0
        mov x, osr         side 0 [1]
        mov pins, isr      side 1 [2]
        jmp !isrf la       side 1 [2]
        mov isr, null      side 1
lb:     mov osr, y         side 1 [2]
        out y, 1           side 0 [1]
        in y, 1            side 0
        mov y, osr         side 0
        mov osr, x         side 0
        out x, 1           side 0 [1]
        in x, 1            side 0
        mov x, osr         side 0 [1]
        mov pins, isr      side 1 [2]
        jmp !isrf lb       side 1 [3]
        out null, 15       side 1 [2]   ; rotate parity and try next pair
        nop                side 0 [7]
        nop                side 0 [1]

        mov pins, crc      side 1
        set pins, 0        side 1
        mov crc, null      side 1
        jmp !osre more     side 1
        nop                side 1 [5]
        nop                side 0 [7]
        nop                side 0 [1]
halt:   jmp halt           side 1
more:   mov isr, osr       side 1
        pull               side 1
        mov y, osr         side 1
        set x, 3           side 1 [2]
        nop                side 0 [7]
        jmp b0             side 0 [1]
