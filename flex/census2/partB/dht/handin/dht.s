; AM2302 / DHT22 and DHT11 reader, thread 0, 1 MHz, P0 open-drain.
; Config: in_msb_first=1, threshold=8 (default), timeout=100,
;         timeout_vector=vec, set_base=0, set_count=1, in_base=0.
;
; Registers: ISR = received bits (and loop constants between readings),
; Y = byte counter, X = delay counter, OSR count = "reading complete" marker
; (full after pull, emptied by "out null, 8" once 40 bits are in).
;
; Every timed wait starts stalling exactly 51 cycles after the line's last
; rising edge L (for a reading with no answer, after the release E = R), so
; the timeout vector always runs at the same offset from L, and one fixed
; delay from there gives the next release at L + 2010000.

; ---- reset only: about 10520 cycles before the first pull
        set y, 21 [3]
p0:     set x, 28 [12]
p1:     jmp x-- p1 [15]
        jmp y-- p0

; ---- one reading
again:  pull                    ; one TX word per reading; stalls if none
        set pins, 0             ; start signal: line low
        mov isr, null
        set x, 19
        in x, 5
        in null, 6              ; ISR = 19 << 6 = 1216
        mov x, isr
lb:     jmp x-- lb [15]         ; 16 * 1217 cycles
        set pins, 1             ; release at E
        set y, 4 [15]           ; 5 bytes; pad to E + 51
        nop [15]
        nop [15]
        nop [2]
        wait 0 pin 0 timeout    ; response low (timeout: no answer)
resp:   wait 1 pin 0 [15]       ; response high (also End's release)
        nop [15]
        nop [15]
        mov isr, null
        wait 0 pin 0 timeout    ; bit 1 low (timeout: stopped / done)
bit:    wait 1 pin 0 [15]       ; bit's high phase begins at L
        nop [15]
        nop [15]
        in pins, 1              ; sample the line as it was at L + 48
        wait 0 pin 0 timeout    ; next low (timeout: stopped)
        jmp !isrf bit
        push                    ; a byte: bits 7..0, first bit in bit 7
        jmp y-- bit
        out null, 8             ; mark complete: OSR now empty
        jmp resp                ; End: wait for the release, then time out

; ---- timeout vector: L + const, both paths reach "common" 5 cycles later
vec:    jmp !osre flag          ; OSR still full: not complete
        jmp common [3]
flag:   mov isr, null
        in pins, 1              ; the line is high here: a 1
        in null, 8
        push                    ; 0x0100
common: mov isr, null
        set x, 30
        in x, 5
        set x, 11
        in x, 5
        set x, 26
        in x, 5                 ; ISR = K = 31098
        set y, 3
outer:  mov x, isr
inner:  jmp x-- inner [15]
        jmp y-- outer           ; 4 passes of 16 K + 18
        jmp again [10]
