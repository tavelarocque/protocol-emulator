; The synchronized rising edge coincides with the raw falling edge.
; Write in the next tick to present the bit two clocks after that fall.
        set pins, 0
        wait 0 pin 0
        pull
        wait 1 pin 0
        out null, 7
        jmp frame

frame:  wait 1 pin 0            ; SYNC before tag bit 15
        set pins, 1
        out x, 1
        wait 1 pin 0
        set pins, 3
        out y, 1
        wait 1 pin 0            ; bit 14, command present
        mov pins, x
        jmp x!=y write
        wait 1 pin 0            ; bit 13, no write
        set pins, 1
        jmp both
write:  wait 1 pin 0
        set pins, 3
both:   wait 1 pin 0
        set pins, 3
        wait 1 pin 0
        set x, 8
        wait 1 pin 0
        set pins, 1
tag:    wait 1 pin 0
        jmp x-- tag
        wait 1 pin 0
        set pins, 0
        set x, 7
        wait 1 pin 0
        mov pins, y
addr:   wait 1 pin 0            ; seven address bits and a zero
        out pins, 1
        jmp x-- addr
        wait 1 pin 0
        pull
        set x, 8
        wait 1 pin 0
        set y, 2
pad:    wait 1 pin 0
        jmp x-- pad
        set x, 17

word:   wait 1 pin 0            ; DATA, LEFT, RIGHT. Shift two extra zeros.
        out pins, 1
        jmp x-- word
        wait 1 pin 0
        pull                    ; stall low after RIGHT of the final frame
        set x, 17
        wait 1 pin 0
        jmp y-- word
        set y, 4

        wait 1 pin 0
        out null, 7
        set x, 28              ; SYNC occupies the last empty slot bit
zero:   wait 1 pin 0
        jmp x-- zero
        wait 1 pin 0
        jmp y-- group
        jmp frame
group:  wait 1 pin 0
        set x, 29
        jmp zero
