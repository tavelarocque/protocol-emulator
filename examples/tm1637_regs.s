; tm1637_regs: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; The TM1637's command decoder: see [tm1637_bus]. Y is its state: the
; address in bits 2-0, 1 in bit 3 for fixed addresses, 1 in bit 4 while the
; bytes are display data. The ISR keeps the byte while the OSR takes it
; apart; X is scratch.
next:   pull                    ; from thread 0: a byte, bit 8 set for a command
        mov isr, osr            ; kept
        out null, 8
        out x, 1
        jmp !x data
        set x, 15               ; a command: no more display data...
        and y, x                ; ...unless it is an address command
        mov osr, isr
        out null, 6
        out x, 2                ; X = B7 B6
        jmp !x next             ; 00: no such command
        jmp x-- one
one:    jmp !x mode             ; 01: data command
        jmp x-- two
two:    jmp !x show             ; 10: display control
        set x, 8                ; 11: address command; the mode stays
        and y, x
        mov osr, isr
        out x, 3                ; B2-B0: the address
        or y, x
        set x, 16               ; the bytes that follow are display data
        or y, x
        jmp next
mode:   set x, 7                ; the address stays; the mode is B2
        and y, x
        mov osr, isr
        out null, 2
        out x, 1
        jmp !x next             ; 0: the address goes up after each byte
        set x, 8                ; 1: it stays
        or y, x
        jmp next
show:   mov x, isr              ; display control: 0x800 | the command
        mov isr, null
        in x, 8
        set x, 8
        in x, 4
        push
        jmp next
data:   set x, 16
        and x, y
        jmp !x next             ; not after an address command: ignored
        set x, 4
        and x, y
        jmp !x ok
        set x, 2
        and x, y
        jmp !x ok
        jmp next                ; C6H or C7H: ignored
ok:     mov x, isr              ; the byte
        mov isr, null
        in x, 8
        set x, 7
        and x, y                ; its address
        in x, 3
        push                    ; (address << 8) | byte, to the host
        set x, 8
        and x, y
        jmp !x up
        jmp next                ; fixed: the address stays
up:     not y                   ; Y + 1: the next address
        jmp y-- inc
inc:    not y
        jmp next
