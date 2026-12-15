; rvswd_probe_rx: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; The probe's reader: see [rvswd_probe]. Y counts bits; the ISR takes
; them; a wait with a timeout of 0 is a test of a pin that goes back to
; [hunt] if it fails.
hunt:   wait 1 pin 1            ; SWDIO high
        wait 0 pin 1            ; SWDIO falls...
        wait 1 pin 0 timeout    ; ...while SWCLK (P0) is high: START
        set y, 6
adr:    wait 0 pin 0            ; the address: 7 clocks
        wait 1 pin 0
        jmp y-- adr
        wait 0 pin 0
        wait 1 pin 0            ; bit 7, the op:
        wait 0 pin 1 timeout    ; 1 is a write: not for this thread
        set y, 5
skip:   wait 0 pin 0            ; bits 8-13
        wait 1 pin 0
        jmp y-- skip
        mov crc, null
        mov isr, null
        set y, 31
data:   wait 0 pin 0            ; bits 14-45, the target's data
        wait 1 pin 0
        in pins, 1              ; as SWCLK rises
        jmp !isrf more
        push                    ; 16 bits, to the host
more:   jmp y-- data
        wait 0 pin 0
        wait 1 pin 0
        in pins, 1              ; bit 46, the parity bit
        mov y, crc              ; 0 if the 33 bits have an even number of ones
        mov isr, null
        in y, 1
        push                    ; 0: right; 1: wrong, or no answer
        jmp hunt
