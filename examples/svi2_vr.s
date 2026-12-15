; svi2_vr: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; The regulator's command receiver: see [svi2_cpu]. Y counts bits and
; holds masks for [mov x, pins]: 8 is SVC (P3), 16 SVD (P4). The ISR
; takes the bits, 16 of bytes 2 and 3 filling it; the OSR keeps byte 1.
hunt:   wait 1 pin 4            ; SVD let go
        wait 0 pin 4            ; SVD falls...
        mov x, pins
        set y, 8                ; ...while SVC (P3) is high: START
        and x, y
        jmp !x hunt
        mov isr, null
        set y, 4                ; the fixed bits: 5
pre:    wait 0 pin 3
        wait 1 pin 3            ; SVC rises: a bit
        in pins, 1
        jmp y-- pre
        mov x, isr
        set y, 24               ; 0b11000
        jmp x!=y hunt           ; not a command: no ACK
        set y, 2                ; VDD1, VDD2 and the 0
dom:    wait 0 pin 3
        wait 1 pin 3
        in pins, 1
        jmp y-- dom
        mov x, isr
        set y, 1
        and x, y
        jmp !x good
        jmp hunt                ; the last bit of byte 1 is not 0: no ACK
good:   mov osr, isr            ; byte 1, kept
        mov isr, null
        jmp ack
byte:   set y, 7                ; bytes 2 and 3
bits:   wait 0 pin 3
        wait 1 pin 3
        in pins, 1
        jmp y-- bits
ack:    wait 0 pin 3            ; SVC falls: the ACK bit comes
        set pins, 0             ; SVD held low: ACK
        wait 1 pin 3            ; read as SVC rises
        wait 0 pin 3
        set pins, 1             ; let go as SVC falls
        jmp !isrf byte          ; 16 bits in: bytes 2 and 3 have come
        wait 1 pin 3            ; one more clock...
        mov x, pins
        set y, 16               ; ...with SVD (P4) low
        and x, y
        jmp !x low
        jmp hunt
low:    wait 1 pin 4            ; SVD rises...
        mov x, pins
        set y, 8
        and x, y
        jmp !x hunt             ; ...while SVC is high: STOP
        mov x, isr              ; bytes 2 and 3
        mov isr, null
        mov y, osr
        in y, 8
        push                    ; byte 1
        in x, 16
        push                    ; bytes 2 and 3
        jmp hunt
