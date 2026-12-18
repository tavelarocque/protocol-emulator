; swire_slave: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; The slave: see [swire_master]. The OSR keeps the number of address
; bytes, except while RW_ID or a byte to send is in it, when Y (and the
; ISR) keep it. X says what the next frame is: 31 outside a transaction
; or writing, all ones reading (a frame whose cmd bit is 0 is then a read
; trigger), N to 1 address bytes still to come, 0 RW_ID next; 29 for a
; command while its cells come in. Its timeout vector is in its second
; page, which it reaches with PAGE still 0, so its jumps are to page 0.
        pull                    ; the number of address bytes, kept in the OSR
norm:   set x, 31               ; no transaction
frame:  wait 0 pin 1            ; s: a frame's first cell, its cmd bit
        mov isr, null [6]       ; s+1..s+7
        in pins, 1              ; s+8: 2 units in, low for a 1: a command
        mov y, isr              ; s+9
        jmp !y cmd              ; s+10
        not y, x                ; s+11: 0 while reading
        jmp y-- cells           ; s+12: not reading: a frame
        mov y, osr              ; s+13: a read trigger. The count aside
        out null, 16            ; s+14: autopull: the next byte, if the host has given one
        jmp !osre send          ; s+15
        jmp back                ; none: no answer
send:   mov x, osr              ; s+16: the byte in bits 15-8
        not x                   ; s+17
        mov osr, x              ; s+18: complemented: a 0 lets the line go
        set x, 7                ; s+19
sbit:   set pins, 0 [3]         ; s+20: 0..3: every cell begins 1 unit low
        out pins, 1 [11]        ; 4..15: a 1 holds it, 4 units in all
        set pins, 1 [2]         ; 16..18
        jmp x-- sbit            ; 19: X all ones after the last: reading still
        set pins, 0 [3]         ; the end, 1 unit low
        set pins, 1
back:   mov osr, y              ; the count back
        jmp frame
cmd:    set x, 29               ; a command
cells:  wait 1 pin 1 timeout    ; the first cell's low over
        set y, 7                ; the byte, most significant bit first
bit:    wait 0 pin 1 timeout    ; s
        nop [6]                 ; s+1..s+7
        in pins, 1              ; s+8: high for a 0
        wait 1 pin 1 timeout
        jmp y-- bit
        wait 0 pin 1 timeout    ; the end
        mov y, isr              ; the frame, complemented
        not y
        mov isr, null
        in y, 9                 ; the frame as sent
        set y, 29
        jmp x!=y data
        mov y, isr              ; a command: to the host, whatever it is
        push
        set x, 21               ; 0b10101...
        in x, 5
        set x, 10               ; ...1010: 0x15A, START
        in x, 4
        mov x, isr
        jmp x!=y norm           ; END, or another: the transaction is over
        mov x, osr              ; START: the address bytes next
        jmp frame
data:   set y, 31
        jmp x!=y head
put:    push                    ; a byte written, or an address byte
        jmp frame
head:   jmp x-- put             ; an address byte
        mov y, osr              ; X was 0, all ones now: RW_ID. The count aside
        mov osr, isr
        push
        mov isr, y
        out null, 8
        out y, 1                ; bit 7: 1 for a read
        mov osr, isr            ; the count back
        jmp !y norm             ; a write: bytes to write next
        jmp frame               ; a read: triggers next
        .align
        .page 0
lost:   mov isr, null           ; the timeout vector: a frame stopped part way
        set y, 1
        in y, 1
        in null, 9
        push                    ; 0x200, for the host
        wait 1 pin 1            ; the line high
        jmp norm
