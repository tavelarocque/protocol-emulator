; Wiegand reader (send) and panel (receive) for thread 0.
; Config: clkdiv=20 (1 tick = 20 cycles), set pins = P0 (D0), P1 (D1),
; in_base=2, threshold 16, MSB first both ways, CRC poly 1 init 0 on IN.
; Send times in ticks: pulse low 40, bits 1000 apart, frame gap 15000.

; ---------------- page 0: wait, command, frame preparation ----------------
pre:    set x, 31 [5]       ; pre-frame: 1000 ticks from here to the first fall
pd1:    jmp x-- pd1 [15]
        set x, 25
pd2:    jmp x-- pd2 [15]
        pull                ; command
        mov x, osr
        jmp x-- c1
c1:     jmp !x s26          ; 1: send 26
        jmp x-- c2
c2:     jmp !x s34          ; 2: send 34
        jmp x-- c3
c3:     jmp !x go26         ; 3: listen 26
        set page, 3         ; 4: listen 34
        jmp rx34
go26:   set page, 2
        jmp rx26

.page 0
s26:    mov isr, null
        pull                ; facility code, bits 7..0
        mov crc, null
        out null, 8
f8:     out x, 1            ; feed the 8 FC bits (they collect in the ISR)
        in x, 1
        jmp !osre f8
        pull                ; card number
        mov y, osr          ; Y = CN for the second half
        out x, 1            ; feed CN bits 15..12
        in x, 1
        out x, 1
        in x, 1
        out x, 1
        in x, 1
        out x, 1
        in x, 1
        mov x, crc          ; X = p1, even parity of the first half
        mov crc, null
        mov osr, isr        ; OSR = 0000 FC CN[15:12]
        out null, 4         ; 12 bits left
        mov isr, null [14]  ; ISR count 0: below 16 at the end of the first half
        set page, 1
        jmp sin

.page 0
s34:    mov isr, null
        pull                ; facility code, 16 bits
        mov crc, null
f16:    out x, 1
        in x, 1
        jmp !osre f16       ; ISR = FC, count 16
        mov x, crc          ; X = p1
        mov crc, null
        mov osr, isr        ; OSR = FC
        set y, 2            ; state: 34-bit first half
        set page, 1
        jmp sin

; ---------------- page 1: one bit slot and the dispatcher ----------------
.align
bitp:   nop [6]
bit:    out x, 1
sin:    in x, 1             ; every bit sent goes into the CRC
        jmp !x zero
        set pins, 1 [15]    ; fall: D1 low (bit 1)
        jmp high [15]
zero:   set pins, 2 [15]    ; fall: D0 low (bit 0)
        nop [15]
high:   nop [7]
        set pins, 3 [15]    ; rise, 40 ticks after the fall
        set x, 31 [3]
dl1:    jmp x-- dl1 [15]
        set x, 25
dl2:    jmp x-- dl2 [15]
next:   jmp !osre bitp      ; 989 ticks after the fall; 11 more to the next
        jmp !isrf t26
        jmp !y gap
        jmp y-- d1
d1:     jmp !y p2
t34:    pull [1]            ; card number, 16 bits
        jmp bit
t26:    mov osr, y
        out null, 4         ; CN[11:0]
        set y, 1 [2]
        jmp bit
p2:     mov x, crc          ; parity of the second half
        jmp !x p2one
        set x, 0
        jmp sin
p2one:  set x, 1
        jmp sin
gap:    set y, 24 [5]       ; 13008 ticks to the next pre
gl:     set x, 31 [6]
gi:     jmp x-- gi [15]
        jmp y-- gl
        set page, 0
        jmp pre

; ---------------- page 2: receive 26-bit frames ----------------
.align
rx26:   mov y, pins         ; idle level of all pins
r26f:   mov crc, null
r26a:   mov x, pins         ; leading parity bit
        jmp x!=y r26ag
        jmp r26a
r26ag:  in pins, 1
        wait 1 pin 2
        wait 1 pin 3
        mov isr, null
        in null, 8          ; FC fills the low 8 bits
r26b:   mov x, pins
        jmp x!=y r26bg
        jmp r26b
r26bg:  in pins, 1
        wait 1 pin 2
        wait 1 pin 3
        jmp !isrf r26b
        push                ; facility code
        mov osr, null
        out null, 12        ; count 4 bits with the OSR
r26c:   mov x, pins
        jmp x!=y r26cg
        jmp r26c
r26cg:  in pins, 1
        wait 1 pin 2
        wait 1 pin 3
        out null, 1
        jmp !osre r26c
        mov osr, crc        ; err1
        mov crc, null
r26d:   mov x, pins
        jmp x!=y r26dg
        jmp r26d
r26dg:  in pins, 1
        wait 1 pin 2
        wait 1 pin 3
        jmp !isrf r26d
        push                ; card number
r26e:   mov x, pins         ; trailing parity bit
        jmp x!=y r26eg
        jmp r26e
r26eg:  in pins, 1
        wait 1 pin 2
        wait 1 pin 3
        mov isr, null
        mov x, crc          ; 1 if the second half is good
        jmp !x r26s1
        in null, 1
        jmp r26s2
r26s1:  in y, 1             ; Y bit 0 is P0, high: a 1
r26s2:  mov x, osr
        in x, 1
        push                ; status
        jmp r26f

; ---------------- page 3: receive 34-bit frames ----------------
.align
rx34:   mov y, pins
r34f:   mov crc, null
r34a:   mov x, pins
        jmp x!=y r34ag
        jmp r34a
r34ag:  in pins, 1
        wait 1 pin 2
        wait 1 pin 3
        mov isr, null
r34b:   mov x, pins
        jmp x!=y r34bg
        jmp r34b
r34bg:  in pins, 1
        wait 1 pin 2
        wait 1 pin 3
        jmp !isrf r34b
        push                ; facility code
        mov osr, crc        ; err1
        mov crc, null
r34d:   mov x, pins
        jmp x!=y r34dg
        jmp r34d
r34dg:  in pins, 1
        wait 1 pin 2
        wait 1 pin 3
        jmp !isrf r34d
        push                ; card number
r34e:   mov x, pins
        jmp x!=y r34eg
        jmp r34e
r34eg:  in pins, 1
        wait 1 pin 2
        wait 1 pin 3
        mov isr, null
        mov x, crc
        jmp !x r34s1
        in null, 1
        jmp r34s2
r34s1:  in y, 1
r34s2:  mov x, osr
        in x, 1
        push
        jmp r34f
