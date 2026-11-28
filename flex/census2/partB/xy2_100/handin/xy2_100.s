; XY2-100 controller, 16-bit position frames, thread 0, 50 MHz core.
; P0 CLK (side-set), P1 SYNC (set pins), P2 X data, P3 Y data (mov pins).
; One bit = 25 cycles. Slot 0 of a bit = the instruction that raises CLK.
; CLK high slots 0..11, falls at slot 12, low 12..24.
; Data and SYNC change at slot 0 (with the rise) or slot 1.
; Parity: the CRC register, fed by every OUT, with poly 2, keeps two
; interleaved parities (Y bits and X bits alternate), read inverted.
        .side_set 1

; ---- start: CLK low, load the first pair -------------------------------
start:  pull               side 0 [7]   ; X word (waits for the host)
        mov isr, osr       side 0 [7]   ; ISR = X word, ISR count 0
        pull               side 0 [7]   ; Y word
        mov y, osr         side 0 [7]
        set x, 3           side 0 [7]   ; X = 3 for control bit 2

; ---- bit 0: SYNC 1, X/Y 0 ----------------------------------------------
b0:     mov pins, null     side 1       ; 0  rise, X=Y=0
        set pins, 1        side 1 [7]   ; 1  SYNC high
        nop                side 1 [2]   ; 9
        nop                side 0 [7]   ; 12 fall
        nop                side 0 [4]   ; 20
; ---- bit 1: SYNC 1, X/Y 0 (nothing changes) ------------------------------
        nop                side 1 [7]   ; 0  rise
        nop                side 1 [3]   ; 8
        nop                side 0 [7]   ; 12 fall
        nop                side 0 [4]   ; 20
; ---- bit 2: X/Y 1 -------------------------------------------------------
        mov pins, x        side 1 [3]   ; 0  rise, X=Y=1
        mov x, isr         side 1 [3]   ; 4  X = X word
; ---- bits 3..10: first 8 position bits ------------------------------------
la:     mov osr, y         side 1 [3]   ; 8
        out y, 1           side 0 [1]   ; 12 fall; Y = next Y bit (CRC feed)
        in y, 1            side 0 [1]   ; 14
        mov y, osr         side 0 [1]   ; 16 Y = rest of Y word
        mov osr, x         side 0 [1]   ; 18
        out x, 1           side 0 [1]   ; 20 X = next X bit (CRC feed)
        in x, 1            side 0 [1]   ; 22 ISR low bits = Y bit, X bit
        mov x, osr         side 0       ; 24 X = rest of X word
        mov pins, isr      side 1 [3]   ; 0  rise, P2 = X bit, P3 = Y bit
        jmp !isrf la       side 1 [3]   ; 4  ISR count 16 after 8 bits
        mov isr, null      side 1       ; 8  ISR count back to 0
; ---- bits 11..18: last 8 position bits ------------------------------------
lb:     mov osr, y         side 1 [2]   ; 9
        out y, 1           side 0 [1]   ; 12 fall
        in y, 1            side 0 [1]   ; 14
        mov y, osr         side 0 [1]   ; 16
        mov osr, x         side 0 [1]   ; 18
        out x, 1           side 0 [1]   ; 20
        in x, 1            side 0 [1]   ; 22
        mov x, osr         side 0       ; 24
        mov pins, isr      side 1 [3]   ; 0  rise
        jmp !isrf lb       side 1 [4]   ; 4
; ---- rest of bit 18: end-of-data feed and next-word check ------------------
        out null, 15       side 1 [2]   ; 9  CRC gets a 0 (Y class); OSR empty,
                                        ;    autopull refills it if a word waits
        nop                side 0 [7]   ; 12 fall
        nop                side 0 [4]   ; 20
; ---- bit 19: parity, SYNC 0 ---------------------------------------------
        mov pins, crc      side 1       ; 0  rise, P2/P3 = parity
        set pins, 0        side 1       ; 1  SYNC low
        mov crc, null      side 1       ; 2  restart the CRC
        jmp !osre more     side 1       ; 3  another pair waiting?
        nop                side 1 [7]   ; 4  no: finish the bit
        nop                side 0 [7]   ; 12 fall
        nop                side 0 [4]   ; 20
halt:   jmp halt           side 1       ; 0  closing rise, then hold
more:   mov isr, osr       side 1       ; 4  ISR = X word, count 0
        pull               side 1       ; 5  Y word
        mov y, osr         side 1       ; 6
        set x, 3           side 1 [4]   ; 7
        nop                side 0 [7]   ; 12 fall
        jmp b0             side 0 [4]   ; 20
