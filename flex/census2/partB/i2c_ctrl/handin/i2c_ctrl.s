; I2C controller (master) for thread 0.
; Config: clkdiv=4, so one tick is 4 cycles. A clock is 26 ticks:
; SCL falls at tick f, is let go at f+14, is seen high at T (f+15 with no
; stretch), and falls again at T+11. P0 = SDA, P1 = SCL (side-set).
; Registers:
;  address phase : ISR = header H (count 0, so !isrf holds),
;                  Y = n for a write, 0 for a read.
;  write data    : OSR = byte, Y = data bytes not yet acknowledged
;                  (current one included), ISR = rs with count 16 (full).
;  read data     : X = bytes left (current included), Y = 0,
;                  ISR = byte being read, OSR = H.
;  end           : Y = rs.
.side_set 1

; ------------------------------------------------------------ page 0
        set x, 29           side 1 [5]  ; ticks 0..5
init:   jmp x-- init        side 1 [7]  ; ticks 6..245
begin:  pull                side 1      ; S-4
        mov x, osr          side 1      ; S-3  X = H
        in x, 7             side 1      ; S-2  ISR low 7 = address
        out null, 8         side 1      ; S-1
        set pins, 0         side 1      ; S    START
        out y, 1            side 1      ; S+1  Y = dir
        in y, 1             side 1      ; S+2  ISR low 8 = address byte
        mov osr, x          side 1      ; S+3  OSR = H
        out null, 4         side 1      ; S+4
        jmp !y bw           side 1      ; S+5
        set y, 0            side 1      ; S+6  read: nothing to discard
        jmp bj              side 1      ; S+7
bw:     out y, 4            side 1 [1]  ; S+6  write: Y = n
bj:     mov osr, isr        side 1      ; S+8  OSR = address byte (low 8)
        mov isr, x          side 1      ; S+9  ISR = H, count 0
        out null, 8         side 1 [1]  ; S+10
        nop                 side 0      ; S+12 first SCL fall
; one bit sent from the OSR per clock, until the OSR is empty
wbit:   out pins, 1         side 0 [7]  ; f+1
        nop                 side 0 [4]  ; f+9
        wait 1 pin 1 timeout side 1     ; f+14 let SCL go, wait -> T
        nop                 side 1 [7]  ; T+1
        nop                 side 1 [1]  ; T+9
        jmp !osre wbit      side 0      ; T+11 fall
; acknowledge clock of a byte the chip sent
ack:    set pins, 1         side 0 [7]  ; f+1  release SDA
        nop                 side 0 [1]  ; f+9
        mov osr, pins       side 0      ; f+11 sample SDA (valid from f+3)
        out null, 15        side 0      ; f+12
        out x, 1            side 0      ; f+13 X = ack bit
        wait 1 pin 1 timeout side 1     ; f+14 -> T
        jmp !x acked        side 1      ; T+1
        jmp !isrf anack     side 1      ; T+2
        jmp y-- dn1         side 1      ; T+3  data NACK: Y = words left
dn1:    set x, 3            side 1      ; T+4
nkx:    set page, 2         side 1      ; T+5
        jmp nk              side 1      ; T+6  -> nk at T+7
.page 0
anack:  set x, 2            side 1      ; T+3  address NACK
        jmp nkx             side 1      ; T+4
acked:  jmp !isrf aok       side 1      ; T+2
        jmp y-- da1         side 1      ; T+3  Y = words not yet pulled
da1:    jmp !y wend         side 1 [2]  ; T+4
        jmp wnext           side 1      ; T+7
aok:    jmp !y rdack        side 1      ; T+3
        mov osr, isr        side 1      ; T+4  write: keep rs in ISR, full
        out null, 3         side 1      ; T+5
        out x, 1            side 1      ; T+6
        in x, 16            side 1      ; T+7
wnext:  pull                side 1      ; T+8
        out null, 8         side 1 [1]  ; T+9
        jmp wbit            side 0      ; T+11 fall
rdack:  mov osr, isr        side 1      ; T+4  read: X = n, OSR = H
        out null, 4         side 1      ; T+5
        out x, 4            side 1      ; T+6
        mov osr, isr        side 1      ; T+7
        set page, 1         side 1 [2]  ; T+8
        jmp rbyte           side 0      ; T+11 fall
.page 0
wend:   mov y, isr          side 1      ; T+7  Y = rs
        set page, 1         side 1 [1]  ; T+8
        jmp endc            side 1      ; T+10 -> endc at T+11
.align
; ------------------------------------------------------------ page 1
rbyte:  set pins, 1         side 0      ; f+1  release SDA
        mov isr, null       side 0      ; f+2
        in null, 8          side 0 [4]  ; f+3  8 bits to go to full
        jmp rb2             side 0      ; f+8
rbit:   nop                 side 0 [7]  ; f+1
rb2:    nop                 side 0 [4]  ; f+9
        wait 1 pin 1 timeout side 1     ; f+14 -> T
        in pins, 1          side 1 [7]  ; T+1  sample SDA
        nop                 side 1 [1]  ; T+9
        jmp !isrf rbit      side 0      ; T+11 fall
rack:   push                side 0      ; f+1  the byte
        jmp x-- ra1         side 0      ; f+2
ra1:    jmp !x rlast        side 0      ; f+3
        set pins, 0         side 0 [7]  ; f+4  ACK
        nop                 side 0 [1]  ; f+12
        wait 1 pin 1 timeout side 1     ; f+14 -> T
        nop                 side 1 [7]  ; T+1
        nop                 side 1 [1]  ; T+9
        jmp rbyte           side 0      ; T+11 fall
rlast:  nop                 side 0 [7]  ; f+4  NACK (SDA stays released)
        nop                 side 0 [1]  ; f+12
        wait 1 pin 1 timeout side 1     ; f+14 -> T
        out null, 3         side 1      ; T+1  OSR = H
        out y, 1            side 1 [7]  ; T+2  Y = rs
        nop                 side 1      ; T+10
; end of a transaction that ran to its end; Y = rs
endc:   jmp !y stopl        side 0      ; T+11 fall
        nop                 side 0 [7]  ; f+1  repeated START: SDA stays 1
        jmp ejoin           side 0      ; f+9
stopl:  set pins, 0         side 0 [7]  ; f+1  STOP: SDA low
        nop                 side 0      ; f+9
ejoin:  nop                 side 0 [3]  ; f+10
        wait 1 pin 1 timeout side 1     ; f+14 -> T
        set x, 1            side 1      ; T+1  status 0x0100
        mov isr, null       side 1      ; T+2
        in x, 3             side 1      ; T+3
        in null, 8          side 1      ; T+4
        push                side 1      ; T+5
        jmp !y stopt        side 1      ; T+6
        set page, 0         side 1      ; T+7
        jmp begin           side 1      ; T+8  -> begin T+9, START T+13
.page 1
stopt:  nop                 side 1 [3]  ; T+7
stp:    set pins, 1         side 1 [7]  ; T+11 STOP
        nop                 side 1 [7]  ; T+19
        nop                 side 1 [3]  ; T+27
        set page, 0         side 1      ; T+31
        jmp begin           side 1      ; T+32 -> begin T+33, START T+37
.page 1
; timeout vector: SCL held low 65536 ticks (262,144 cycles) after release
tmo:    set page, 1         side 1
        set pins, 0         side 1      ; SDA low
        set x, 4            side 1      ; status 0x0400
        mov isr, null       side 1
        in x, 3             side 1
        in null, 8          side 1
        push                side 1
        jmp !y tw           side 1      ; discard Y-1 words (0 if Y = 0)
        jmp y-- tdl         side 1
tdl:    jmp !y tw           side 1
        pull                side 1
        jmp y-- tdl         side 1
tw:     wait 1 pin 1        side 1      ; until the target lets go -> T
        nop                 side 1 [7]  ; T+1
        jmp stp             side 1 [1]  ; T+9 -> STOP at T+11
.align
; ------------------------------------------------------------ page 2
; NACK: entered at T+7 of the acknowledge clock, X = status, Y = words
; to throw away (0 to 15). Constant time: 8 if bit 3 of Y, then the rest
; by a loop that takes the same time whatever the count.
nk:     mov isr, null       side 1      ; T+7
        in x, 3             side 1      ; T+8
        in null, 8          side 1      ; T+9
        push                side 1      ; T+10 status
        mov osr, y          side 0      ; T+11 fall (f)
        out null, 12        side 0      ; f+1
        out x, 1            side 0      ; f+2  X = bit 3 of the count
        set pins, 0         side 0      ; f+3  SDA low for the STOP
        out y, 3            side 0 [7]  ; f+4  Y = count & 7
        nop                 side 0 [1]  ; f+12
        jmp !x z8           side 1      ; f+14 let SCL go
        pull                side 1      ; f+15
        pull                side 1
        pull                side 1
        pull                side 1
        pull                side 1
        pull                side 1
        pull                side 1
        pull                side 1      ; f+22
e8:     nop                 side 1 [2]  ; f+23
        set pins, 1         side 1      ; f+26 STOP
        set x, 7            side 1      ; f+27
ab:     jmp x!=y ab2        side 1      ; f+28 (17 ticks, any Y 0..7)
        jmp x-- abp         side 1
        jmp abe             side 1
ab2:    jmp x-- ab          side 1
abp:    pull                side 1
        jmp x-- abp         side 1
        nop                 side 1
abe:    set page, 0         side 1 [1]  ; f+45
        jmp begin           side 1      ; f+47 -> begin f+48, START f+52
.page 2
z8:     nop                 side 1 [6]  ; f+15
        jmp e8              side 1      ; f+22
