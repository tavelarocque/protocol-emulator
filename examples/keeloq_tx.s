; keeloq_tx: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; The code word sender: see [keeloq_cipher]. A tick is TE / 16. X holds
; the bit being sent, Y counts the words still to come.
        set pins, 0             ; RF off
next:   pull                    ; the hopping code's bits 15-0: waits between code words
        set y, 4                ; four words to follow
        set x, 11
pre:    set pins, 1 [15]        ; the preamble: 12 pulses of 1 TE high...
        set pins, 0 [14]
        jmp x-- pre             ; ...and 1 TE low
        set x, 7                ; the header: 10 TE low in all
hdr:    nop [15]
        jmp x-- hdr
        out x, 1                ; bit 0
        nop [5]
bit:    set pins, 1 [14]        ; 0: a bit starts by rising
        jmp !x zero             ; 15
        set pins, 0 [15]        ; 16: a 1: 1 TE high, 2 TE low
        jmp low                 ; 32
zero:   nop [15]                ; 16
        set pins, 0             ; 32: a 0: 2 TE high, 1 TE low
low:    jmp !osre have          ; 33
        jmp y-- more            ; 34
        set x, 18               ; 35: the 66 bits sent: the guard time
guard:  nop [15]
        nop [15]
        jmp x-- guard
        nop [4]
        jmp next                ; 39 TE low before the next preamble
more:   pull                    ; 35: the next word
        jmp !y last             ; 36
        out x, 1                ; 37
        nop [8]
        jmp bit                 ; 47
last:   out null, 14            ; 37: VLOW and RPT are in bits 14 and 15
        out x, 1                ; 38
        nop [7]
        jmp bit                 ; 47
have:   out x, 1                ; 34
        nop [11]
        jmp bit                 ; 47
