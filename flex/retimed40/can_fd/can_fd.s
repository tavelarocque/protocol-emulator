; CAN FD (ISO) transmitter, thread 0.
;
; Pins: P0 the bus (open drain). P1 rate flag (1 nominal, 0 data rate).
;       P7..P2 dynamic stuff counter, 63 at SOF, minus 1 per stuff bit.
; Bit loop registers:
;   OSR  bits of the current segment, msb first, threshold 16
;   ISR  run state: count = 11 + run length (full = 5 equal bits),
;        value 0 exactly when the run is of zeros. Each IN feeds the CRC.
;   Y    header phase: control word [0 1 0 BRS][DLC][000000][1 IDE]
;        (bits 15..12: the RRS/IDE, FDF, res, BRS segment; bits 1..0: k)
;        data phase: number of data bytes still to load (0..16)
;   X    scratch
; Dynamic slots drive at +5. W at +19 adds 60 clocks at nominal rate.
; The late byte path consumes all 20 clocks including the wait.
DDP:    jmp y-- DD2
        jmp PHC
DD2:    jmp !y HALF
        jmp y-- FULL
FULL:   pull
        jmp W [1]
HALF:   pull
        out x, 8
        mov osr, x
        out null, 8
W:      wait 0 pin 1 timeout
LOOP:   jmp !isrf NORMAL
STUFF:  mov x, isr
        mov isr, null
        jmp !x SZ [1]
SO:     set pins, 0
        in null, 12
        jmp DEC [1]
SZ:     set pins, 1
        in pins, 12 [2]
DEC:    mov x, pins
        jmp x-- d1
d1:     jmp x-- d2
d2:     jmp x-- d3
d3:     jmp x-- d4
d4:     mov pins, x
        jmp W [3]
NORMAL: mov x, isr
        jmp !x PZ
PO:     out x, 1
        jmp !x CH0
SAME:   in x, 1
        jmp TL [2]
CH0:    set pins, 0
        mov isr, null
        in null, 12
        jmp TL
PZ:     out x, 1
        jmp !x SAME
CH1:    set pins, 1
        mov isr, null
        in pins, 12 [1]
TL:     jmp !osre NE
        mov osr, y
        out x, 2
        jmp !x DDP
        set page, 1
        jmp HD
.page 0
NE:     jmp W [8]

; Recover the rate, then snapshot the counter for the Gray code.
PHC:    mov osr, pins
        out null, 14
        out y, 1
        mov osr, pins
        jmp !y PCF [1]
        set y, 12
        set x, 13 [2]
PNL:    jmp x-- PNL [3]
        set page, 2
        jmp FS0
.page 0
PCF:    set page, 2
        jmp FS0
.align
.page 1
HD:     out null, 12
        out x, 2
        jmp x-- h1
h1:     jmp !x BRSD
        jmp x-- h2
h2:     jmp !x LOADF
        pull
        jmp y-- HRET [7]
LOADF:  mov osr, y
        out x, 4
        mov osr, x
        out null, 12
        jmp y-- HRET [4]
HRET:   set x, 10 [3]
HRL:    jmp x-- HRL [3]
        set page, 0
        jmp LOOP
.page 1
BRSD:   mov osr, y
        out null, 3
        out x, 1
        jmp !x B0
        mov x, pins
        jmp x-- b1
b1:     jmp x-- b2
b2:     mov pins, x
        set x, 5 [2]
B1L:    jmp x-- B1L [3]
COMMON: mov osr, y
        out null, 4
        out x, 4
        mov osr, x
        out null, 11
        mov y, x
        set x, 10
        jmp x!=y N10
        set y, 16 [1]
J:      jmp END [1]
N10:    set x, 9
        jmp x!=y J
        set y, 12 [1]
END:    set page, 0
        jmp LOOP
.page 1
B0:     set x, 9 [1]
        jmp B1L

; ACK sampled at +40. Active error flag lasts 480 clocks.
NACK:   set x, 7
NKL:    jmp x-- NKL [3]
        set pins, 0
        set y, 18 [3]
NK1:    set x, 22
NK2:    jmp x-- NK2
        jmp y-- NK1
        set pins, 1
TAIL:   set y, 8
T1:     set x, 10
T2:     jmp x-- T2 [7]
        jmp y-- T1 [1]
        set page, 3
        jmp SETUP [6]
.page 1
ACK:    set x, 6 [3]
AKL:    jmp x-- AKL [3]
        jmp TAIL
.align
.page 2

; Fixed stuff and CRC slots drive at +2. Y = 0 or 12.
PAD:    nop
        nop
FS0:    mov x, pins
        jmp x-- f0
f0:     mov pins, x
        out null, 11
        out x, 1
        jmp !x T0
        out x, 1
        jmp !x T10
        out x, 1
        jmp !x L110
        set x, 0
        jmp GC
L110:   set x, 3
        jmp GC
T10:    out x, 1
        jmp !x L100
        set x, 6
        jmp GC
L100:   set x, 5
        jmp GC
T0:     out x, 1
        jmp !x T00
        out x, 1
        jmp !x L010
        set x, 12
        jmp GC
L010:   set x, 15
        jmp GC
T00:    out x, 1
        jmp !x L000
        set x, 10
        jmp GC
L000:   set x, 9 [1]
GC:     mov osr, x
        out null, 12
        mov x, y
FL0:    jmp x-- FL0 [4]
GL:     out x, 1 [1]
        mov pins, x
        in x, 1
        mov x, y [9]
GLD:    jmp x-- GLD [4]
        jmp !osre GL
CF1:    mov x, pins
        jmp x-- c1
c1:     mov pins, x
        mov isr, crc
        jmp FMID
D:      mov x, y [1]
        mov pins, isr
        in null, 1
        out null, 1 [9]
DL:     jmp x-- DL [4]
        jmp !osre D
F:      mov x, pins
        jmp x-- fa
fa:     mov pins, x [2]
FMID:   mov osr, null
        out null, 12
        mov x, y [6]
FLL:    jmp x-- FLL [4]
        jmp !isrf D
.page 3
C0S:    set page, 3
        mov isr, crc
        mov pins, isr [1]
        mov x, y [10]
C0L:    jmp x-- C0L [4]
DELIM:  mov x, y [1]
        set pins, 1
DLL:    jmp x-- DLL [3]
        set x, 12 [2]
AL:     jmp x-- AL [4]
        mov x, pins
        jmp x-- ak
ak:     in x, 1
        push
        set page, 1
        jmp !x NACK
        jmp ACK
.page 3

; First SOF at cycle 2000. SETUP takes 52 clocks through the pin write.
START:  set y, 20 [9]
        set page, 1 [9]
        jmp T1 [8]
.page 3
SETUP:  pull
        out x, 1
        in x, 1
        set x, 1
        in x, 1
        in null, 6
        out y, 1
        out null, 10
        out x, 4
        in x, 4
        in y, 1
        set x, 2
        in x, 3
        mov y, isr
        mov osr, y
        out null, 15
        out x, 1
        pull
        jmp !x SBASE
        mov x, osr
        in x, 2
        set x, 3
        in x, 2
        out null, 3
        out x, 11
        in x, 11
        in null, 1
        mov osr, isr
        jmp SFIN
SBASE:  mov x, osr
        in null, 1
        in x, 11
        in null, 4
        mov osr, isr
        out null, 3 [4]
SFIN:   set x, 0
        jmp x-- s1
s1:     mov pins, x
        mov isr, x
        mov crc, null [10]
        set page, 0
        jmp LOOP
