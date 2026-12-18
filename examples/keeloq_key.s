; keeloq_key: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; The key ring: see [keeloq_cipher]. The OSR holds the key word being
; sent, X, Y and the ISR the next three.
        set pins, 0             ; not ready
        pull                    ; key bits 31-16
        mov x, osr
        pull                    ; 47-32
        mov y, osr
        pull                    ; 63-48
        mov isr, osr
        pull                    ; 15-0
ready:  mov crc, null
        set pins, 1             ; ready
        wait 1 pin 4
round:  wait 1 pin 4 timeout    ; RUN low: the 528 rounds are done
        out pins, 1             ; k(n)
        jmp !osre hold
        mov osr, x              ; 16 bits sent: the next word...
        mov x, y
        mov y, isr
        mov isr, crc
        mov isr, crc            ; ...and the word sent, collected, to the back
        mov crc, null
        jmp pad
hold:   nop [6]
pad:    nop [15]
        nop [8]
        jmp round
done:   set pins, 0             ; the timeout vector: not ready
        mov crc, null
back:   out null, 1             ; 528 is 16 more than 8 times 64: turn the
        jmp !osre back          ; words one back
        mov osr, isr
        mov isr, y
        mov y, x
        mov x, crc
        mov x, crc
        jmp ready
