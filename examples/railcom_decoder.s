; railcom_decoder: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
bit:    wait 1 pin 0            ; a bit begins: P rises
        set pins, 0             ; the signal to the sender ends (page 0)
half:   wait 0 pin 0 timeout    ; P falls within 79 us: a 1; later: a 0
        jmp one
vec:    jmp zero                ; the timeout vector: this page's 0
zero:   wait 0 pin 0            ; the 0's middle
        jmp !x go               ; a 0 after ten ones: the packet's first start bit
        set x, 10
        jmp bit
one:    jmp !x bit              ; the preamble: ten ones or more
        jmp x-- bit
go:     mov crc, null           ; the exclusive or of the bytes, from 0
        mov isr, null
        mov osr, null           ; the first byte to come
        set page, 3
        jmp bit3
.page 0
start:  pull                    ; the address
        mov y, osr
        set x, 10
        jmp bit
.align
bit1:   wait 1 pin 0
        set pins, 0
half1:  wait 0 pin 0 timeout
        jmp one1
vec1:   jmp zero1
zero1:  wait 0 pin 0
        jmp !isrf d01
        mov isr, isr            ; a start bit: another byte
        jmp !osre n1            ; counted in the OSR, a quarter each
        jmp bit1
n1:     out null, 4
        jmp bit1
d01:    in null, 1
        jmp bit1
one1:   jmp !isrf d11           ; a data bit
        jmp !osre drop1         ; the end bit: too few bytes?
        mov x, crc              ; was the packet whole?
        jmp !x good1
        jmp drop1
d11:    set x, 1
        in x, 1
        jmp bit1
good1:  wait 1 pin 0            ; the end bit's last edge: time 0
        set pins, 1             ; channel 1
        set x, 10
        set page, 0
        jmp half
drop1:  set x, 10
        set page, 0
        jmp bit
.align
bit2:   wait 1 pin 0
        set pins, 0
half2:  wait 0 pin 0 timeout
        jmp one2
vec2:   jmp zero2
zero2:  wait 0 pin 0
        jmp !isrf d02
        mov isr, isr
        jmp !osre n2
        jmp bit2
n2:     out null, 4
        jmp bit2
d02:    in null, 1
        jmp bit2
one2:   jmp !isrf d12
        jmp !osre drop2
        mov x, crc
        jmp !x good2
        jmp drop2
d12:    set x, 1
        in x, 1
        jmp bit2
good2:  wait 1 pin 0
        set pins, 3             ; channels 1 and 2
        set x, 10
        set page, 0
        jmp half
drop2:  set x, 10
        set page, 0
        jmp bit
.align
bit3:   wait 1 pin 0
        set pins, 0
half3:  wait 0 pin 0 timeout
        jmp one3
vec3:   jmp zero3
zero3:  wait 0 pin 0
        jmp !isrf d03
        mov isr, isr            ; keep the first byte, for a long address
        jmp bit3
d03:    in null, 1
        jmp !isrf bit3
        jmp byte3
one3:   jmp !isrf d13
        jmp drop3               ; the end bit after one or two bytes: too short
d13:    set x, 1
        in x, 1
        jmp !isrf bit3
byte3:  mov x, osr
        jmp !x first
        out null, 4             ; a long address: one more byte at least
        mov x, isr              ; its two bytes
        jmp x!=y other
        jmp mine
first:  mov osr, isr
        out null, 7
        out x, 1                ; bit 7
        jmp !x short
        mov osr, isr
        out null, 6
        out x, 1                ; bit 6
        jmp !x drop3            ; 10xxxxxx: an accessory decoder's
        mov osr, isr
        out null, 3
        out x, 3                ; bits 5-3
        mov osr, x
        out x, 2                ; bits 4-3
        jmp !x long             ; 0xC0-0xC7, 0xE0-0xE7
        out x, 1                ; bit 5
        jmp !x long             ; 0xC8-0xDF
        jmp drop3               ; 0xE8-0xFF: reserved, and the idle packet
long:   set x, 1
        mov osr, x              ; the second byte to come
        jmp bit3
short:  mov osr, null            ; a short address: two more bytes at least
        mov x, isr
        jmp !x drop3            ; the broadcast address
        jmp x!=y other
mine:   set page, 2
        jmp bit2
other:  set page, 1
        jmp bit1
drop3:  set x, 10
        set page, 0
        jmp bit
