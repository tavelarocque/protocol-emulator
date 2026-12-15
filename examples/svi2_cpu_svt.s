; svi2_cpu_svt: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; The processor's telemetry reader: see [svi2_cpu]. X and Y are scratch;
; the ISR takes the bits; the OSR keeps bits 19-4 of a report while bits
; 3-0 come, and is empty otherwise, which tells the two kinds apart at the
; end.
hunt:   wait 1 pin 2            ; SVT idle (high)
        wait 0 pin 2            ; SVT falls...
        mov x, pins
        set y, 1                ; ...while SVC (P0) is high: START
        and x, y
        jmp !x hunt
        mov isr, null
        out null, 16            ; the OSR empty: nothing kept yet
        set y, 1                ; the first two bits
two:    wait 0 pin 0
        wait 1 pin 0            ; SVC rises: a bit
        in pins, 1
        jmp y-- two
        mov x, isr
        set y, 2
        jmp x!=y long
        in null, 14             ; 10: VOTF complete, 0x8000
        jmp end
long:   wait 0 pin 0            ; a report: bits 17-4
        wait 1 pin 0
        in pins, 1
        jmp !isrf long
        mov osr, isr            ; bits 19-4, kept
        mov isr, null
        set y, 3
low4:   wait 0 pin 0            ; bits 3-0
        wait 1 pin 0
        in pins, 1
        jmp y-- low4
end:    wait 0 pin 0            ; one more clock...
        wait 1 pin 0
        mov x, pins
        set y, 4                ; ...with SVT (P2) low
        and x, y
        jmp !x low
        jmp hunt
low:    wait 1 pin 2            ; SVT rises...
        mov x, pins
        set y, 1
        and x, y
        jmp !x hunt             ; ...while SVC is high: STOP
        jmp !osre both
        push                    ; VOTF complete
        jmp hunt
both:   mov x, isr              ; bits 3-0
        mov isr, null
        mov y, osr
        in y, 16
        push                    ; bits 19-4
        in x, 4
        push                    ; bits 3-0
        jmp hunt
