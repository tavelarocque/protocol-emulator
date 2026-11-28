; SMPTE LTC sender, 25 fps, on P0 (push-pull), thread 0, 1 MHz, clkdiv 1.
; Config: threshold=4 crc_poly=1 crc_init=1 timeout=3000 timeout_vector=6
;
; Registers: OSR = word now being sent (4 bits per nibble, threshold 4),
; ISR = the other word, Y = nibbles left in the frame (20 at nibble 0),
; X = scratch. The line level lives in P0 itself: read it, decrement
; (flips bit 0), write it back.
; Times in comments are cycles from the start transition of the bit (t=0).
; Every bit is exactly 500 cycles; the mid transition is at t=250.

start:  wait 0 pin 0 timeout    ; P0 is high: times out after 3000 cycles to 'bit'

swap:   mov x, isr              ; 257  nibble end: exchange OSR and ISR
        mov isr, osr            ; 258
        mov osr, x              ; 259
swapset: set x, 13 [13]         ; 260..273
lp:     jmp x-- lp [15]         ; 16*(X+1) cycles, falls into bit at 498

bit:    mov x, pins             ; -2
        jmp x-- b1              ; -1   flip bit 0
b1:     mov pins, x             ; 0    START transition of every bit
        jmp !y fs               ; 1    Y = 0: a new frame (or the first)
        set x, 14 [3]           ; 2..5
pa:     jmp x-- pa [15]         ; 6..245
fetch:  out x, 1                ; 246  next bit (also feeds the CRC)
        jmp !x zero             ; 247
        mov x, pins             ; 248
        jmp x-- b2              ; 249
b2:     mov pins, x             ; 250  MID transition for a 1
post:   jmp !osre cont          ; 251  more bits in this nibble
        jmp y-- nz              ; 252  count the nibble (Y >= 1 here)
nz:     set x, 12               ; 253
        jmp x!=y n1             ; 254
; ---- end of nibble 7 (bit 31): load hours/minutes words, make bit 59
        pull                    ; 255  OSR = word 3 (hours, minutes)
        mov y, osr              ; 256
        in y, 15                ; 257  ISR = w3 << 1
        set x, 15               ; 258
f1:     out null, 1             ; 259..290  feed the 16 bits of w3 to the CRC
        jmp x-- f1
        pull                    ; 291  OSR = word 4 (user bits 5 to 8)
        mov y, osr              ; 292
        set x, 15               ; 293
f2:     out null, 1             ; 294..325  feed the 16 bits of w4
        jmp x-- f2
        mov x, crc              ; 326  X = polarity bit
        in x, 1                 ; 327  ISR = w3 with bit 15 = polarity bit
        mov osr, isr            ; 328  OSR = w3' (sent first)
        mov isr, y              ; 329  ISR = w4
        set y, 12               ; 330  restore the nibble count
        set x, 9 [5]            ; 331..336
        jmp lp                  ; 337 -> lp 338..497
n1:     set x, 4                ; 255
        jmp x!=y swap           ; 256
; ---- end of nibble 15 (bit 63): sync word 0011111111111101
        in null, 2              ; 257  ISR = 0xFBFC built LSB first
        set x, 31               ; 258
        in x, 5                 ; 259
        in x, 3                 ; 260
        in null, 1              ; 261
        in x, 5                 ; 262
        mov osr, isr            ; 263  OSR = 0xFBFC: nibbles C, F
        in null, 4              ; 264  ISR = 0x0FBF: nibbles F, B
        set x, 13 [7]           ; 265..272
        jmp lp                  ; 273 -> lp 274..497
cont:   jmp swapset [7]         ; 252..259 -> 260
zero:   jmp post [2]            ; 248..250 -> 251
; ---- start of a frame, after its bit 0 start transition (the closing
; transition if no frame follows: then the pull waits for ever)
fs:     mov crc, null           ; 2    restart the parity from crc_init = 1
        pull                    ; 3    word 1 (seconds, frames)
        mov x, osr              ; 4
        pull                    ; 5    word 2 (user bits 1 to 4)
        mov isr, osr            ; 6
        mov osr, x              ; 7
        set y, 20 [11]          ; 8..19
        set x, 13               ; 20
        jmp pa                  ; 21 -> pa 22..245
