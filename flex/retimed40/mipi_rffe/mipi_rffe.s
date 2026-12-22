; P0 SCLK, P1 open drain SDATA. The last park enters END at +12.
; Build the command in ISR during idle. Y is the byte count.
; X selects data, long high W/R, short R/W, long low R/W or turnaround.
.side_set 1
END:    set x, 8        side 0 [3]
endw:   jmp x-- endw    side 0 [7]
SEQ:    pull            side 0
        mov isr, osr    side 0
        out null, 3     side 0
        out y, 5        side 0
        out x, 4        side 0
        jmp !x K0       side 0
        jmp x-- q1      side 0
q1:     jmp !x K1       side 0
        jmp x-- q2      side 0
q2:     jmp !x K2       side 0
        jmp x-- q3      side 0
q3:     jmp !x K3       side 0
        jmp x-- q4      side 0
q4:     jmp !x K4       side 0
        jmp x-- q5      side 0
q5:     jmp !x K5       side 0
K6:     set x, 7        side 0
        in x, 5         side 0
        mov x, y        side 0
        jmp x-- k6a     side 0
k6a:    in x, 3         side 0
        set x, 2        side 0
        jmp CM0         side 0 [1]
K0:     set y, 1        side 0
        in y, 1         side 0
        pull            side 0
        mov y, osr      side 0
        in y, 7         side 0
        set y, 0        side 0 [4]
        jmp CM0         side 0 [7]
K1:     set y, 2        side 0
        jmp K12         side 0 [2]
K2:     set x, 7        side 0
        set y, 3        side 0
K12:    in y, 3         side 0
        pull            side 0
        mov y, osr      side 0
        in y, 5         side 0
        set y, 1        side 0
        jmp CM0         side 0 [6]
K3:     in null, 4      side 0
        mov x, y        side 0
        jmp x-- k3a     side 0
k3a:    in x, 4         side 0
        set x, 4        side 0
        jmp CM0         side 0 [6]
K4:     set x, 2        side 0
        in x, 4         side 0
        mov x, y        side 0
        jmp x-- k4a     side 0
k4a:    in x, 4         side 0
        set x, 3        side 0
        jmp CM0         side 0 [3]
K5:     set x, 6        side 0
        in x, 5         side 0
        mov x, y        side 0
        jmp x-- k5a     side 0
k5a:    in x, 3         side 0
        set x, 1        side 0 [2]
; SSC lasts two 16-clock cells. Reset parity after packing.
CM0:    set pins, 1     side 0 [7]
        mov osr, isr    side 0
        out null, 4     side 0
        mov isr, null   side 0
        in null, 4      side 0
        mov crc, null   side 0
        set page, 2     side 0 [2]
        set pins, 0     side 0 [7]
        jmp FL          side 0 [7]
.page 1
INIT:   set pins, 0     side 0 [7]
        set x, 31       side 0 [4]
initw:  jmp x-- initw   side 0 [7]
        nop             side 0 [7]
        nop             side 0 [7]
        nop             side 0 [7]
        nop             side 0 [3]
        set page, 0     side 0
        jmp END         side 0

.align
DP:     pull            side 0          ; last two clocks before a new byte
        out null, 8     side 0
FL:     out pins, 1     side 1 [6]
        in null, 1      side 1
        nop             side 0 [6]
        jmp !isrf FL    side 0

; One decrement per state. Falling through wraps X, so reload it.
PC:     mov pins, crc   side 1
        mov crc, null   side 1
        mov isr, null   side 1
        in null, 8      side 1
        jmp !x ST0      side 1
        jmp x-- p1      side 1
p1:     jmp x-- p2      side 1
        pull            side 1          ; long address, write
        set x, 6        side 0 [6]
        jmp FL          side 0
p2:     jmp x-- p3      side 1
        pull            side 0          ; long address, read
        set x, 5        side 0 [5]
        jmp FL          side 0
p3:     jmp x-- p4      side 0
        set x, 7        side 0 [3]      ; short address, read
        jmp DP          side 0
p4:     jmp x-- p5      side 0
        set x, 0        side 0 [2]      ; short address, write
        jmp DP          side 0
p5:     jmp x-- p6      side 0
        set x, 7        side 0 [3]      ; low half, read
        jmp FL          side 0
p6:     jmp x-- p7      side 0
        set x, 0        side 0 [2]      ; low half, write
        jmp FL          side 0
p7:     nop             side 0 [3]

TA:     set pins, 0     side 1 [6]      ; turnaround
        jmp y-- ta1     side 1
ta1:    nop             side 0 [5]
        set pins, 1     side 0 [1]      ; release at +14
RL:     nop             side 1 [7]
        nop             side 0 [3]
        in pins, 1      side 0 [2]
        jmp !isrf RL    side 0
RP:     nop             side 1 [7]      ; push during slave parity
        push            side 0
        in null, 8      side 0
        jmp y-- rn      side 0 [4]
        jmp SPARK       side 0
rn:     jmp RL          side 0
SPARK:  nop             side 1 [7]
        set pins, 0     side 0          ; take over at +8
        jmp done        side 0
PARK:   set pins, 0     side 1 [7]
        nop             side 0
        jmp done        side 0
done:   set page, 0     side 0
        jmp END         side 0
.page 2
ST0:    jmp y-- w1      side 1 [2]
        jmp PARK        side 0 [7]
w1:     jmp DP          side 0 [5]
