; joybus_controller: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
idle:   jmp !osre ready         ; the next state's first word is here,
        pull                    ; or wait for the host to give one
ready:  set x, 2
        mov isr, x
        in null, 5
        mov x, isr              ; X: 0x40, to tell the commands apart
        mov isr, null
        set y, 7                ; the command's first eight bits
        wait 0 pin 1            ; 0: a command begins
        nop                     ; 1
cbit:   nop [4]                 ; 2..6
        in pins, 1              ; 7: low for a 0, high for a 1
        wait 1 pin 1 timeout
        wait 0 pin 1 timeout    ; 0: the next bit begins, or the stop bit
        jmp y-- cbit            ; 1
        mov y, isr              ; 2: the command's first byte
        jmp !y idn              ; 3: 0x00, identify
        xor y, x                ; 4
        jmp !y poll             ; 5: 0x40, poll
        jmp y-- k1              ; 6: Y is not 0: one less
k1:     jmp !y orig             ; 7: 0x41, origin
        mov y, isr              ; 8
        not y                   ; 9
        mov isr, y              ; 10
        in null, 8              ; 11: the byte inverted, shifted up: 0 for 0xFF
        mov y, isr              ; 12
        jmp !y rst              ; 13: 0xFF, reset
skip:   wait 1 pin 1 timeout    ; anything else: to [idle] once the line is quiet
        wait 0 pin 1 timeout
        jmp skip
idn:    set page, 1 [9]         ; 4..13
rst:    set page, 1             ; 14
        jmp ident               ; 15
        .page 0
orig:   mov isr, null           ; 8: the ISR not full: 16 zero bits follow the state
        jmp state               ; 9
poll:   set y, 15               ; 6: the rest of its 16 bits, then the stop bit
pch:    wait 1 pin 1 timeout
        wait 0 pin 1 timeout    ; 0: a bit begins, the last the stop bit
        jmp y-- pch             ; 1
        in null, 16 [7]         ; 2..9: the ISR full: nothing follows the state
state:  set x, 3                ; 10: three more words from the host
        set y, 15               ; 11
        nop [9]                 ; 12..21
sbit:   set pins, 0 [3]         ; 22, then 0..3: a bit begins: low for 1 us
        out pins, 1             ; 4: a 1 lets the line go, a 0 holds it
        jmp y-- smid            ; 5
        jmp x-- sword           ; 6: the word is sent: another from the host?
        jmp !isrf szero         ; 7: or the zeros of an origin answer?
        nop [3]                 ; 8..11
        set pins, 1 [3]         ; 12..15
stop:   set pins, 0 [7]         ; 0..7: the stop bit, 2 us low
        set pins, 1 [3]         ; let go, and wait to see the line high
        jmp idle
sword:  pull [2]                ; 7..9: the next word
        set y, 15               ; 10
        jmp shigh               ; 11
szero:  mov osr, null           ; 8: 16 zero bits,
        in null, 16             ; 9: then nothing more
        set y, 15               ; 10
        set x, 0                ; 11
shigh:  set pins, 1 [2]         ; 12..14
        jmp sbit                ; 15
smid:   nop [4]                 ; 6..10
        jmp shigh               ; 11
        .align
ident:  mov x, osr              ; 16: the host's word, put aside
        set y, 9
        mov osr, y
        out null, 8             ; 0x0900: the identity's first two bytes
        mov isr, null           ; the ISR not full: the third byte to follow
        set y, 15               ; 21
ibit:   set pins, 0 [3]         ; 22, then 0..3: a bit begins: low for 1 us
        out pins, 1             ; 4: a 1 lets the line go, a 0 holds it
        jmp y-- imid            ; 5
        jmp !isrf iword         ; 6: the third byte still to send?
        mov osr, x [4]          ; 7..11: the host's word back
        set pins, 1 [1]         ; 12..13
        set page, 0             ; 14
        jmp stop                ; 15
        .page 1
imid:   nop [4]                 ; 6..10
        jmp ihigh               ; 11
iword:  set y, 3                ; 7
        mov osr, y
        out null, 8             ; 9: 0x0300: the third byte
        in null, 16             ; 10: the ISR full: nothing after it
        set y, 7                ; 11
ihigh:  set pins, 1 [2]         ; 12..14
        jmp ibit                ; 15
