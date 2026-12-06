; em4100_tx: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; An EM4100 tag's answer with the whole frame made on the chip: the host
; gives the ten nibbles of the version and the number, and the chip adds
; the header, every row's parity, the four column parities and the stop
; bit. 64 bits, Manchester coded, each 64 periods of the reader's 125 kHz
; field: nine 1s; ten rows of four bits, most significant first, each
; followed by its even parity; the four columns' even parities; a 0. A 1
; is high then low. Frames follow each other with no gap while the host
; says another is coming; after the last the line rests low.
;
; Pins: P0 = the signal that switches the tag's load, push-pull. Config:
; [em4100_tx_config]: set_base 0; threshold 4; out most significant bit
; first; the CRC register as a 4-bit exclusive-or of the rows (polynomial
; 0x8, from 0); start at [start]; CLKDIV is the clock over the field: a
; half bit is 32 ticks, a bit 64.
;
; Host protocol: ten TX words a frame ([em4100_tx_words]), a nibble each
; in bits 15:12, the version's two first. In the tenth, bit 11 says that
; another frame follows straight on.
;
; How: the CRC register takes one bit from every OUT, and with polynomial
; 0x8 it is a 4-bit register that shifts each bit in at the top: after
; four bits it holds the exclusive-or of what it held and those four. So
; it is the column parities, kept as the rows go by, with nothing else to
; do. A row's own parity is Y, flipped by every 1. The column parities come
; out of the register first column in bit 0, and are reversed through the
; ISR to go out in order. A bit's level changes at t0 and t32 of its 64
; ticks, and the jump to the next bit lands exactly on its t0 (a block
; entered by the conditional jump starts a tick early, with a nop).
hdr:    set pins, 1 [15]        ; header cells 1 to 8, a 1 each: t0
        nop [15]                ; t16
        set pins, 0 [15]        ; t32
        nop [14]                ; t48..t62
        jmp y-- hdr             ; t63
        set pins, 1 [15]        ; header cell 9: t0
        nop [15]                ; t16
        set pins, 0             ; t32
        set y, 0                ; t33: the row's parity so far
        out x, 1                ; t34: its first bit
        nop [15]                ; t35..t50
        nop [10]                ; t51..t61
        jmp !x B0               ; t62
        jmp B1                  ; t63
B0:     nop                     ; t63: a 0, low then high
        set pins, 0 [15]        ; t0
        nop [15]                ; t16
        set pins, 1             ; t32
        jmp tail                ; t33
B1:     set pins, 1             ; a 1, high then low: t0
        jmp !y b1z              ; t1: the parity flips
        set y, 0                ; t2
        jmp b1w                 ; t3
b1z:    set y, 1                ; t2
        nop                     ; t3
b1w:    nop [15]                ; t4..t19
        nop [11]                ; t20..t31
        set pins, 0             ; t32
        nop                     ; t33
tail:   jmp !osre more          ; t34: is the row's nibble over?
        nop [15]                ; t35..t50
        nop [10]                ; t51..t61
        jmp !y P0               ; t62: its even parity bit next
        jmp P1                  ; t63
more:   out x, 1                ; t35: the next bit
        nop [15]                ; t36..t51
        nop [9]                 ; t52..t61
        jmp !x B0               ; t62
        jmp B1                  ; t63
P0:     nop                     ; t63: parity 0
        set pins, 0 [15]        ; t0
        nop [15]                ; t16
        set pins, 1             ; t32
        jmp ptail               ; t33
P1:     set pins, 1 [15]        ; parity 1: t0
        nop [15]                ; t16
        set pins, 0             ; t32
        nop                     ; t33
ptail:  mov x, isr              ; t34: rows left
        jmp x-- prow            ; t35
        set page, 1             ; t36: none: the column parities
        jmp cols                ; t37
.page 0
prow:   mov isr, x              ; t36
        set y, 0                ; t37
        pull                    ; t38: the next row
        out x, 1                ; t39: its first bit
        nop [15]                ; t40..t55
        nop [5]                 ; t56..t61
        jmp !x B0               ; t62
        jmp B1                  ; t63

.align
start:  set pins, 0             ; the line rests low
        pull                    ; the first row of a tag (stalls, line low)
        mov crc, null           ; the column parities start from 0
        set x, 9
        mov isr, x              ; the rows after the first
        set y, 7                ; header cells 1 to 8
        set page, 0
        jmp hdr
.page 1
cols:   mov x, crc              ; t38: column parities, the first in bit 0
        out y, 1                ; t39: another tag follows? (bit 11, last row)
        mov osr, x              ; t40
        out null, 12            ; t41
        out x, 1                ; t42: reversed through the ISR, so that
        in x, 1                 ; t43: the first goes out first
        out x, 1                ; t44
        in x, 1                 ; t45
        out x, 1                ; t46
        in x, 1                 ; t47
        out x, 1                ; t48
        in x, 1                 ; t49
        mov osr, isr            ; t50
        out x, 1                ; t51: the first
        nop [9]                 ; t52..t61
        jmp !x C0               ; t62
        jmp C1                  ; t63
C0:     nop                     ; t63
        set pins, 0 [15]        ; t0
        nop [15]                ; t16
        set pins, 1             ; t32
        jmp ctail               ; t33
C1:     set pins, 1 [15]        ; t0
        nop [15]                ; t16
        set pins, 0             ; t32
        nop                     ; t33
ctail:  jmp !osre cmore         ; t34
        nop [15]                ; t35..t50
        nop [11]                ; t51..t62
        jmp S0                  ; t63: the stop bit
cmore:  out x, 1                ; t35
        nop [15]                ; t36..t51
        nop [9]                 ; t52..t61
        jmp !x C0               ; t62
        jmp C1                  ; t63
S0:     set pins, 0 [15]        ; stop bit 0: t0
        nop [15]                ; t16
        set pins, 1             ; t32
        jmp !y last             ; t33
        pull                    ; t34: another tag, straight on
        mov crc, null           ; t35
        set x, 9                ; t36
        mov isr, x              ; t37
        set y, 7                ; t38
        set page, 0             ; t39
        nop [15]                ; t40..t55
        nop [6]                 ; t56..t62
        jmp hdr                 ; t63
.page 1
last:   nop [15]                ; t34..t49
        nop [12]                ; t50..t62
        jmp start               ; t63: low from the next t0
