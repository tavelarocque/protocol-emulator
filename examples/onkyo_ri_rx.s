; onkyo_ri_rx: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
hunt:   wait 0 pin 1            ; the line low
        wait 1 pin 1            ; 0: it rises: a header, perhaps
        set x, 16               ; 1
hw:     jmp x-- hw [1]          ; 2..35
        mov x, pins             ; 36: 1.8 ms on,
        set y, 2                ; P1
        and x, y
        jmp !x hunt             ; low again: not a header
        wait 0 pin 1 timeout    ; the header ends, within 2 ms more
        wait 1 pin 1 timeout    ; and after its low, the first bit's pulse
        set y, 11               ; twelve bits
        mov isr, null
bit:    wait 0 pin 1 timeout    ; 0: the pulse ends
        set x, 13               ; 1
bl:     jmp x-- bl [1]          ; 2..29
        in pins, 1              ; 30: 1.5 ms on, high again: a 0; still low: a 1
        wait 1 pin 1 timeout    ; the next pulse (there already after a 0)
        jmp y-- bit
        wait 0 pin 1 timeout    ; 0: the footer's pulse ends
        set y, 31               ; 1: a timeout now is the message's end
        set x, 13               ; 2
fl:     jmp x-- fl [1]          ; 3..30
        wait 1 pin 1 timeout    ; 31: no pulse for 2 ms more: the end
        jmp hunt                ; a pulse: a 13th bit, not a code
tmo:    set x, 31               ; every timeout: the end, or a message cut short?
        jmp x!=y hunt
        mov x, isr              ; the levels read, a 0 for each 1
        not x
        mov isr, null
        in x, 12
        push                    ; the code, to the host
        jmp hunt
