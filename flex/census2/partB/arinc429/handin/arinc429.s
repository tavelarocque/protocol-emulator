; ARINC 429 transmitter, high speed (100 kbit/s at a 10 MHz core clock), thread 0.
; P0 = HI input of the line driver, P1 = LO input. Both push-pull.
; Config (run_args.txt): set_base=0, set_count=2, threshold=16, in_msb_first=1,
;                        crc_poly=1, crc_init=1
;
; The CRC register with poly 1 and init 1 keeps r = 1 xor (all bits fed), which is
; exactly the odd-parity bit. Its bit is fed by every OUT, so it is restarted after
; the label reversal and then fed each of the 32 host bits once.
;
; Per word: build V (line bits 1..16, first bit in bit 0) and W (line bits 17..32,
; parity in bit 15), then send V and W least significant bit first.
; Every bit is exactly 100 cycles: out at c0, rise shows at c3, fall shows at c53.

        set pins, 0             ; both pins low (NULL) at once
word:   set x, 31               ; gap: 1 + 32*16 = 513 cycles
gap:    jmp x-- gap [15]
        pull                    ; OSR = first host word
        out y, 8                ; Y = label
        out x, 8                ; X = SDI and data 5..0
        in x, 8                 ; ISR = X in bits 7..0 (ISR shifts left)
        mov osr, y              ; OSR = label
        set y, 7
rev:    out x, 1                ; label bit 0 first ...
        in x, 1                 ; ... ends highest: ISR low byte = label reversed
        jmp y-- rev
                                ; ISR = V
        pull                    ; OSR = second host word
        mov y, osr              ; Y = second host word
        mov crc, null           ; restart parity at crc_init = 1
        set x, 15
f2:     out null, 1             ; feed the second word's 16 bits (bit 15 is 0)
        jmp x-- f2
        mov osr, isr            ; OSR = V
        set x, 15
f1:     out null, 1             ; feed V's 16 bits (all of the first word)
        jmp x-- f1
        mov osr, isr            ; OSR = V, to send
        mov x, crc              ; X = parity bit (0 or 1)
        in x, 1                 ; ISR = V << 1 | parity
        in y, 15                ; ISR = parity << 15 | second word bits 14..0 = W
        set y, 1                ; one refill (W) left
emit:   out x, 1                ; c0: next bit
        jmp !x zero             ; c1
        set pins, 1             ; c2: HI (P0), shows at c3
        jmp high                ; c3
zero:   set pins, 2 [1]         ; c2: LO (P1), shows at c3
high:   set x, 22 [1]           ; c4, c5
w1:     jmp x-- w1 [1]          ; c6 .. c51
        set pins, 0             ; c52: NULL, shows at c53
        jmp !osre skip          ; c53
        jmp y-- refill          ; c54
        jmp word                ; c55: word done
refill: mov osr, isr            ; c55: OSR = W
        set x, 19 [1]           ; c56, c57
        jmp w2                  ; c58
skip:   set x, 21               ; c54
w2:     jmp x-- w2 [1]          ; to c98
        jmp emit                ; c99
