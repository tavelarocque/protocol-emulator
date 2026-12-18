; keeloq_low: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; The low half of the state, and the rounds: see [keeloq_cipher]. Y
; counts groups of 16 rounds, the ISR's count the rounds in a group.
        set pins, 0             ; RUN low
next:   mov isr, null
        set y, 1
        in y, 1
        in null, 10
        mov y, isr              ; 32: 33 groups of 16 rounds
        pull                    ; the plaintext's bits 15-0
        mov isr, osr
        mov pins, isr           ; t(0), t(1)
        mov osr, isr
        out null, 9
        out x, 1                ; t(9)
        wait 1 pin 5            ; the cipher thread ready
        wait 1 pin 0            ; the key thread ready
        jmp !x go0
        set pins, 3             ; RUN, and t(9)
        jmp go
go0:    set pins, 2 [1]
go:     nop [15]
        nop [3]
round:  in pins, 1              ; t(n+16), from P5
        mov pins, isr           ; t(n+1), t(n+2)
        mov osr, isr
        out null, 9
        out x, 1
        jmp !x zero
        set pins, 3             ; t(n+10)
        jmp count
zero:   set pins, 2 [1]
count:  jmp !isrf pad
        mov isr, isr
        jmp y-- pad2
        set pins, 0 [8]         ; 528 rounds: RUN low
send:   mov pins, isr           ; the ciphertext's bits 15-0, to P1
        in null, 1
        jmp !isrf send
        jmp next
pad:    nop [1]
pad2:   nop [15]
        nop [7]
        jmp round
