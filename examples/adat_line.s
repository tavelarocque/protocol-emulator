; adat_line: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; ADAT's line: see [adat_frame].
        mov pins, null          ; the line low until the first bit
bit:    out x, 1                ; @period 5
        xor y, x                ; a 1 turns the line over
        mov pins, y [1]         ; Y's bit 0: the level
        jmp bit
