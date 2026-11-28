; CAN (classic, transmit only) node firmware for thread 0 of the protocol emulator.
; 62.5 kbit/s on a 10 MHz clock: 160 cycles a bit. P0 = bus (open drain).
;
; Register use while a frame is on the line:
;   OSR  the bits of the current segment, most significant first
;   ISR  its shift count is the segment counter (segment of n bits starts at 17-n)
;   Y    stuffing run counter: 3 after a change, decremented on each equal bit
;   X    scratch (the bit just taken, delay counters)
;   PC   the level of the last bit sent (two copies of the bit loop: L0, L1)
;   P1..P4 (output register, push-pull) R = data bytes still to send (DLC at first)
;   P5..P6  phase: 0 = data or CRC next, 1 = frame over, 2 = CTL next, 3 = IDlo next
; Timing: P is the cycle a bit's `set pins` runs (the line changes at P+1).
; Every bit's `set pins` runs exactly 160 cycles after the previous one.

; ======================= page 0: bit loop =======================
TAIL:   in pins, 1              ; P+155 count +1, ISR top bit = P0 (last bit sent)
        mov x, isr              ; P+156
        jmp !x L0               ; P+157 -> L0 at P+158, else fall into L1
L1:     out x, 1                ; P-2   last bit was 1: take the next bit (CRC sees it)
        jmp !x D10              ; P-1
S11:    set pins, 1 [4]         ; P     same level (1)
        wait 1 pin 0 timeout    ; P+5   arbitration: line must be 1
        jmp y-- CHK1 [1]        ; P+6   run not yet 5 -> CHK1 at P+8
ST1:    set x, 8 [6]            ; P+8   run is 5: stuff a 0 next slot
s1l:    jmp x-- s1l [15]        ; P+15..P+158
        jmp D10                 ; P+159 -> D10 at P+160
C0:     in null, 1 [3]          ; P+9   count the bit
        set x, 8                ; P+13
c0l:    jmp x-- c0l [15]        ; P+14..P+157
L0:     out x, 1                ; P-2   last bit was 0
        jmp !x S00              ; P-1
D01:    set pins, 1 [4]         ; P     change to 1 (also the stuff 1 slot)
        wait 1 pin 0 timeout    ; P+5   arbitration
        set y, 3 [1]            ; P+6   run = 1
CHK1:   jmp !isrf C1 [1]        ; P+8   segment goes on -> C1 at P+10
H:      mov isr, null           ; P+10  segment over: read the phase from P5..P6
        in pins, 7              ; P+11
        in null, 14             ; P+12
        mov x, isr              ; P+13  X = phase
        jmp !x HC               ; P+14
        set page, 1             ; P+15
        jmp x-- h1              ; P+16  -> page 1, h1 at P+17
.page 0
HC:     mov isr, null           ; P+15  phase 0: data or CRC; X = R
        in pins, 5
        in null, 12
        mov x, isr              ; P+18
        jmp !x HCRCs            ; P+19
        pull                    ; P+20  next data word
        jmp x-- hc1             ; P+21
hc1:    jmp !x HODD             ; P+22  R was 1: last byte alone
        jmp x-- hc2             ; P+23
hc2:    mov pins, x             ; P+24  R -= 2, phase stays 0
        mov isr, null           ; P+25  16 bits: count starts at 0 (+1 in TAIL)
        set x, 6 [15]           ; P+26
hcl:    jmp x-- hcl [15]        ; P+42..P+153
        jmp TAIL                ; P+154
HODD:   mov pins, null          ; P+23  R = 0, phase 0
        mov isr, null           ; P+24
        in null, 8              ; P+25  8 bits: count 8 (+1 in TAIL)
        set x, 6 [14]           ; P+26
        jmp hcl                 ; P+41 -> hcl at P+42
HCRCs:  set page, 1             ; P+20
        jmp HCRC                ; P+21 -> page 1 at P+22
.page 0
S00:    set pins, 0             ; P     same level (0)
        jmp y-- CHK0 [6]        ; P+1   run not yet 5 -> CHK0 at P+8
ST0:    set x, 8 [6]            ; P+8   run is 5: stuff a 1 next slot
s0l:    jmp x-- s0l [15]
        jmp D01                 ; P+159 -> D01 at P+160
D10:    set pins, 0             ; P     change to 0 (also SOF and the stuff 0 slot)
        set y, 3 [6]            ; P+1   run = 1
CHK0:   jmp !isrf C0            ; P+8
        jmp H                   ; P+9 -> H at P+10
C1:     in null, 1 [1]          ; P+10  count the bit
        set x, 8                ; P+12
c1l:    jmp x-- c1l [15]        ; P+13..P+156
        jmp L1                  ; P+157 -> L1 at P+158

; ======================= page 1: segment handlers =======================
.align
h1:     jmp !x HD1              ; P+17  phase 1: frame over
        jmp x-- h2              ; P+18
h2:     jmp !x HB               ; P+19  phase 2: CTL
HA:     pull                    ; P+20  phase 3 (extended): IDlo, 16 bits
        mov isr, null
        in pins, 5
        set x, 2
        in x, 2
        in null, 10
        mov x, isr              ; X = R + 32 (phase 2)
        mov pins, x             ; P+27
        mov isr, null           ; P+28
        set x, 6 [10]           ; P+29
        jmp r1                  ; P+40 -> r1 at P+41
HB:     mov isr, null           ; P+20  CTL: RTR/IDE/r0 (or RTR/r1/r0) = 000, then DLC
        in pins, 5
        in null, 3
        mov osr, isr            ; P+23  OSR = 0 0 0 D3 D2 D1 D0 ...
        mov isr, null
        in pins, 5
        in null, 12
        mov x, isr              ; X = R (phase 0)
        mov pins, x             ; P+28
        mov isr, null
        in null, 9              ; P+30  7 bits: count 9 (+1 in TAIL)
        set x, 6 [9]            ; P+31
r1:     jmp x-- r1 [15]         ; P+41..P+152
        set page, 0             ; P+153
        jmp TAIL                ; P+154 -> TAIL at P+155
.page 1
HCRC:   mov osr, crc            ; P+22  CRC register, first bit to send in bit 0
        mov isr, null
rev:    out x, 1                ; reverse it through the ISR (16 times)
        in x, 1
        jmp !isrf rev           ; P+24..P+71
        mov osr, isr            ; P+72
        set x, 16
        mov pins, x             ; P+74  phase 1
        mov isr, null
        in null, 1              ; P+76  15 bits: count 1 (+1 in TAIL)
        set x, 3 [10]           ; P+77
        jmp r1                  ; P+88 -> r1 at P+89
HD1:    set x, 7 [13]           ; P+18  frame over
hdl:    jmp x-- hdl [15]
        set pins, 1             ; P+160 CRC delimiter, then ACK, ACK delimiter, EOF
        mov isr, null
        set x, 1
        in x, 1
        push                    ; P+164 report 0x0001
        set x, 29
        set y, 3 [14]
        set page, 2             ; P+181
        jmp DLY                 ; P+182 -> next SOF 13 slots after the CRC delimiter

; ======================= page 2: start, delay, next frame =======================
.align
INIT:   mov pins, null          ; cycle 0
        set x, 25
        set y, 3 [2]
        jmp DLY                 ; cycle 5 -> NEXT at 1966, SOF at 1999
DLY:    jmp x-- DLY [15]        ; 16 X + 514 Y + 18 cycles to NEXT
        set x, 31
        jmp y-- DLY
NEXT:   pull                    ; n+0   control word (stalls for ever after the last frame)
        out null, 8
        out y, 1                ; Y = extended
        out null, 3
        out x, 4                ; X = DLC
        mov isr, null
        in x, 4
        in y, 1
        set x, 1
        in x, 1
        in null, 10
        mov x, isr              ; X = DLC + 32 + 16 ext
        mov pins, x             ; n+12  phase 2 (base) or 3 (extended)
        jmp !y NB               ; n+13
NE:     pull                    ; n+14  ID 28..16
        out null, 3
        out x, 11               ; ID 28..18
        out y, 2                ; ID 17..16
        mov isr, null
        in y, 2
        set y, 3
        in y, 2                 ; SRR, IDE
        in x, 11
        in null, 1              ; SOF
        mov osr, isr            ; n+24  SOF ID28..18 1 1 ID17 ID16
        mov isr, null
        in null, 1              ; 16 bits: count 1
        jmp NC                  ; n+27
NB:     pull                    ; n+14  ID 10..0
        out null, 4             ; bit 11 (0) is the SOF
        mov isr, null
        in null, 5 [10]         ; 12 bits: count 5
NC:     mov crc, null           ; n+28  CRC from 0
        set page, 0
        jmp L1                  ; n+30 -> L1 at n+31, SOF set at n+33

; ======================= page 3: lost arbitration =======================
.align
LOST:   set page, 3             ; P+6   (timeout vector; the line is already released)
        mov isr, null
        push                    ; P+8   report 0x0000
        mov isr, null           ; drop the lost frame's words still in the TX FIFO
        in pins, 7
        in null, 14
        mov x, isr              ; P+12  phase: 2 (CTL next) or 3 (IDlo next)
        jmp x-- la
la:     jmp x-- lb
lb:     jmp !x lc               ; P+15
        pull                    ; phase 3: IDlo
        jmp ld
lc:     nop [1]
ld:     mov isr, null           ; P+18
        in pins, 5
        in null, 12
        mov x, isr              ; P+21  X = data bytes not yet pulled
        set y, 4                ; P+22  five passes of 6 cycles
dit:    jmp !x dsk              ; pull while X > 0, two bytes a word
        pull
        jmp x-- da1
da1:    jmp !x dnx2
        jmp x-- dnx
dsk:    nop [2]
dnx2:   nop
dnx:    jmp y-- dit
        mov pins, null          ; P+53  P1..P7 = 0 so that mov x, pins reads the line
        set y, 5
        set x, 2 [10]           ; P+55
ll:     jmp x-- ll [15]         ; P+66..P+113
        jmp DOK                 ; P+114 -> first sample at P+272
DLP:    mov x, pins             ; Q     sample the line once a slot
        jmp !x DRST             ; Q+1
        jmp y-- DOK             ; Q+2
FOUND:  set x, 17               ; Q+3   6 recessive in a row: past the winner's ACK
        set y, 1 [4]
        set page, 2             ; Q+9
        jmp DLY                 ; Q+10 -> NEXT at Q+815, SOF at Q+848
.page 3
DRST:   set y, 5                ; Q+2
DOK:    set x, 8 [11]           ; Q+3
dkl:    jmp x-- dkl [15]
        jmp DLP                 ; Q+159
