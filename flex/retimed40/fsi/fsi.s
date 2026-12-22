; FSI master. P1 clock via side-set, P0 inverted open drain data.
; OSR shifts the field. Y holds operation and size until the CRC.
.side_set 1
CAB:    nop             side 0 [4]
        jmp LAB         side 1 [4]
IC:     nop             side 1 [5]
        jmp I           side 1
I23:    set x, 23       side 0 [3]
        jmp I1          side 0

; Select 15 or 16 address bits from the access size.
EA:     mov osr, y      side 0
        out null, 14    side 0
        out x, 1        side 0
        jmp !x A2       side 0
        pull            side 1
        out x, 15       side 1
        mov osr, x      side 1
        out null, 1     side 1
        jmp LAB         side 1
A2:     pull            side 1 [3]
        jmp LAB         side 1
BJ:     jmp TBE         side 1 [2]
BW1:    pull            side 0 [2]
        out null, 7     side 1 [2]
        jmp TBE         side 1

; First falling edge at cycle 100. Four idle clocks precede START.
start:  set x, 3        side 1
        set y, 11       side 1 [1]
burn:   jmp y-- burn    side 1 [7]
I:      nop             side 0 [5]
I1:     nop             side 0 [1]
        jmp x-- IC      side 1
TXS:    pull            side 1
        out null, 11    side 1
        out x, 2        side 1
        in x, 2         side 1
        set x, 4        side 1
        in x, 3         side 1
        out y, 3        side 1
        set pins, 0     side 0          ; START
        mov osr, y      side 0
        out null, 13    side 0
        out x, 1        side 0
        in x, 1         side 0
        pull            side 0
        mov x, osr      side 0
        in x, 5         side 0
        mov osr, isr    side 1
        out null, 5     side 1
        mov isr, null   side 1
        mov crc, null   side 1
        nop             side 1

; Send header and address. Feed each bit to CRC before inverting.
LAB:    out x, 1        side 1
        in x, 1         side 1
        jmp !x ZAB      side 1
        set pins, 0     side 0
        jmp KAB         side 0
ZAB:    set pins, 1     side 0 [1]
KAB:    jmp !osre CAB   side 0
        jmp !isrf EA    side 0
EB:     jmp !y BW1      side 0
        mov osr, y      side 0
        out null, 14    side 0
        out x, 1        side 0
        jmp !x BJ       side 1
        set x, 3        side 1
        mov osr, x      side 1
        out null, 14    side 1
TBE:    set page, 1     side 1

; Size and data. Page 0 falls through here.
LCD:    out x, 1        side 1
        in x, 1         side 1
        jmp !x ZCD      side 1
        set pins, 0     side 0
        jmp KCD         side 0
ZCD:    set pins, 1     side 0 [1]
KCD:    jmp !osre CCD   side 0
        mov osr, y      side 0
        out null, 13    side 0
        out x, 1        side 0
        jmp !x CW       side 0
        jmp CWZ         side 0
CW:     jmp !y CWZ      side 0
        jmp y-- CWD     side 1
CWD:    pull            side 1 [2]
        jmp LCD         side 1
CWZ:    jmp CS          side 1
CCD:    nop             side 0 [4]
        jmp LCD         side 1 [4]

; CRC low bit first. Trailing zeros leave the line released.
CS:     mov isr, y      side 1
        mov y, crc      side 1 [1]
CL:     mov osr, y      side 1
        out null, 15    side 1
        out x, 1        side 1
        jmp !x CZ       side 1
        set pins, 0     side 0
        jmp CJ          side 0
CZ:     set pins, 1     side 0 [1]
CJ:     mov osr, y      side 0
        out y, 15       side 0 [4]
        jmp !y CX       side 1
        jmp CL          side 1 [2]
CX:     set pins, 1     side 1
        mov osr, isr    side 1
        out null, 13    side 1 [4]
; Learn the released level. Sample the slave four ticks into each cell.
RXE:    nop             side 0 [3]
        mov y, pins     side 0 [3]
        nop             side 1 [7]
W:      nop             side 0 [3]
        mov x, pins     side 0
        jmp x!=y FOUND  side 0
        nop             side 0 [1]
        jmp W           side 1 [7]
FOUND:  mov isr, null   side 0
        in null, 14     side 0
        set page, 2     side 1
        jmp id          side 1 [6]

.align
; The response ID is echoed, only the two code bits go to the host.
id:     nop             side 0 [7]
        nop             side 1 [7]
        nop             side 0 [7]
        nop             side 1 [7]
RQ:     nop             side 0 [3]
        mov x, pins     side 0
        jmp x!=y RQ1    side 0
        in null, 1      side 0
        jmp RQJ         side 0
RQ1:    in y, 1         side 0 [1]
RQJ:    jmp !isrf RQC   side 1
        mov x, isr      side 1
        push            side 1
        jmp !x ACK      side 1
        jmp TOI         side 1 [2]
ACK:    out x, 1        side 1
        jmp !x TOI      side 1 [1]
        mov x, osr      side 1
        jmp !x PRE      side 0
        jmp RD1         side 0 [2]
PRE:    in null, 8      side 0 [1]
        jmp RD1         side 0
RQC:    jmp RQ          side 1 [6]

; Push a byte or halfword, then optionally a second halfword.
RD:     nop             side 0 [3]
RD1:    mov x, pins     side 0
        jmp x!=y RD2    side 0
        in null, 1      side 0
        jmp RDJ         side 0
RD2:    in y, 1         side 0 [1]
RDJ:    jmp !isrf RDC   side 1
        push            side 1
        out x, 1        side 1
        jmp !x DXL      side 1
        mov osr, null   side 1 [2]
        jmp RD          side 1
DXL:    jmp TOI         side 1 [2]
RDC:    jmp RD          side 1 [6]
TOI:    set page, 0     side 1
        jmp I23         side 0
