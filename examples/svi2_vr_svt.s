; svi2_vr_svt: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; The regulator's telemetry sender: see [svi2_cpu]. Y counts bits; X
; keeps bits 3-0 of a report while bits 19-4 go out of the OSR; the ISR's
; count says whether those 4 are still to come (full) or not.
next:   pull                    ; bits 19-4 of a report, or 0x8000
        mov isr, osr
        out x, 2
        set y, 2
        mov osr, isr
        jmp x!=y long
        set y, 1                ; 10: VOTF complete, 2 bits
        jmp go
long:   pull                    ; bits 3-0
        mov x, osr
        mov osr, isr            ; bits 19-4 to send first
        in null, 16             ; the ISR full: 4 bits to follow
        set y, 15
go:     wait 0 pin 3
        wait 1 pin 3            ; SVC (P3) rises...
        set pins, 0             ; ...START: SVT falls while it is high
bit:    wait 0 pin 3            ; SVC falls
        nop [1]
        out pins, 1             ; the bit, while SVC is low
        jmp y-- rise
        jmp !isrf last
        mov isr, null           ; bits 3-0 next
        mov osr, x
        out null, 12
        set y, 3
rise:   wait 1 pin 3            ; read as SVC rises
        jmp bit
last:   wait 1 pin 3
        wait 0 pin 3
        nop [1]
        set pins, 0             ; SVT low...
        wait 1 pin 3            ; ...through one more clock
        set pins, 1             ; STOP: SVT rises while SVC is high
        wait 0 pin 3
        wait 1 pin 3            ; and a clock with SVT idle
        jmp next
