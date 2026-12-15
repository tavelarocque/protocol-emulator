; railcom_detector: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
hunt:   wait 1 pin 0
        wait 0 pin 0            ; P falls: the middle of a bit, or the cutout
        mov x, pins
        set y, 2
        and x, y
        jmp !x cut              ; N low too: the cutout
        jmp hunt
cut:    set x, 8                ; channel 1: 9 tries of 10 us
        set y, 1                ; two bytes
        set page, 1
        jmp poll
.align
poll:   wait 0 pin 2 timeout    ; a start bit
        mov osr, null [15]      ; d+1..16: eight bits to count
        nop [6]                 ; d+17..23
bit:    in pins, 1 [13]         ; d+24: the middle of each bit
        out null, 2
        jmp !osre bit
        wait 1 pin 2            ; the stop bit
        jmp y-- poll
        jmp next
vec:    jmp x-- poll            ; the timeout vector: the channel's time goes on
over:   in null, 8              ; its time is over: the bytes not sent are 0
        jmp y-- over
next:   set x, 31               ; channel 2: 32 tries
        set y, 5                ; six bytes
        set page, 2
        jmp poll2
.align
poll2:  wait 0 pin 2 timeout
        mov osr, null [15]
        nop [6]
bit2:   in pins, 1 [13]
        out null, 2
        jmp !osre bit2
        wait 1 pin 2
        jmp y-- poll2
        jmp next2
vec2:   jmp x-- poll2
over2:  in null, 8
        jmp y-- over2
next2:  set page, 0
        jmp hunt
