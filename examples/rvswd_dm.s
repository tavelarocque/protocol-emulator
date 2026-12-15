; rvswd_dm: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; The debug module's listener: see [rvswd_probe]. X keeps the header, the
; OSR bits 31-16 of a write and the ISR bits 15-0; Y counts, and holds the
; parity the data should have.
hunt:   wait 1 pin 3            ; SWDIO high
        wait 0 pin 3            ; SWDIO falls...
        wait 1 pin 2 timeout    ; ...while SWCLK (P2) is high: START
        mov crc, null
        mov isr, null
        set y, 8
hdr:    wait 0 pin 2            ; the address, the op and the parity bit
        wait 1 pin 2
        in pins, 1              ; each as SWCLK rises
        jmp y-- hdr
        mov y, crc
        jmp !y good             ; an even number of ones
        jmp hunt                ; odd: the frame is left alone
good:   mov x, isr              ; X: the nine bits
        set y, 2
        and y, x
        jmp !y read             ; the op
        set y, 4
gap:    wait 0 pin 2            ; a write: bits 9-13
        wait 1 pin 2
        jmp y-- gap
        mov crc, null
        set y, 15
dh:     wait 0 pin 2            ; bits 31-16
        wait 1 pin 2
        in pins, 1
        jmp y-- dh
        mov osr, isr            ; kept
        set y, 15
dl:     wait 0 pin 2            ; bits 15-0
        wait 1 pin 2
        in pins, 1
        jmp y-- dl
        mov y, crc              ; their parity
        wait 0 pin 2
        wait 1 pin 2            ; bit 46, the parity bit:
        jmp !y even
        wait 1 pin 3 timeout    ; 1, or the write is dropped
        jmp end
even:   wait 0 pin 3 timeout    ; 0, or the write is dropped
end:    set y, 4
tail:   wait 0 pin 2            ; bits 47-51
        wait 1 pin 2
        jmp y-- tail
        wait 0 pin 2
        wait 1 pin 2            ; one more clock...
        wait 0 pin 3 timeout    ; ...with SWDIO low
        wait 1 pin 3            ; SWDIO rises...
        wait 1 pin 2 timeout    ; ...while SWCLK is high: STOP
        mov y, isr              ; bits 15-0
        mov isr, null
        in x, 9
        push                    ; the header
        mov x, osr
        in x, 16
        push                    ; bits 31-16
        in y, 16
        push                    ; bits 15-0
        jmp hunt
read:   push                    ; a read: its header, at once
        jmp hunt
