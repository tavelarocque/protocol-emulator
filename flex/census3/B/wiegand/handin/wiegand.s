; Wiegand 26-bit and 34-bit receiver firmware (thread 0)
; P0 = DATA0 (input, idle high), P1 = DATA1 (input, idle high), P2..P7 = 0
; Config: threshold=16,in_msb_first=1,crc_in=1,crc_poly=1,crc_init=0
;
; Frame partition:
;   Seg A: bits 1..13  (13 bits) -> CRC = pA = XOR(bits 1..13)
;   Seg B: bits 14..17 (4 bits)  -> CRC = pB = XOR(bits 14..17); bit 1 shifts out of 16-bit ISR
;                                   push Word 1 = bits 2..17
;   Seg C: bits 18..25 (8 bits)  -> CRC = pC = XOR(bits 18..25); ISR holds bits 18..25 (count=8)
;   Bit 26: saved as b26 in OSR bit 0 (ISR and CRC untouched)
;   Bit 27 wait with ~24.3 ms timeout (Y = 4864..4871, 5 cycles/iter):
;     - timeout -> 26-bit frame: push Word 2 (bits 18..25), push Word 3 (status)
;     - pulse   -> 34-bit frame: shift b26, b27, bits 28..33 -> push Word 2 (bits 18..33)
;                                receive bit 34 into CRC -> push Word 3 (status)

        nop [2]                 ; wait for 2-cycle input synchroniser to settle after reset

frame_start:
        mov crc, null           ; reset CRC parity accumulator to 0

        ; Segment A: receive bits 1..13 (13 bits) into ISR and CRC
        set y, 12
segA:
        mov x, pins             ; 3 = idle, 2 = D0 low (bit 0), 1 = D1 low (bit 1)
        jmp x-- segA_d1
segA_d1:
        jmp x-- segA_d2
        wait 1 pin 1            ; bit 1: wait for D1 high (X = 0xFFFF, bit 0 = 1)
        in x, 1
        jmp segA_next
segA_d2:
        jmp x-- segA            ; idle: keep polling
        wait 1 pin 0            ; bit 0: wait for D0 high
        in null, 1
segA_next:
        jmp y-- segA

        mov osr, crc            ; save pA = XOR(bits 1..13) in OSR bit 0
        mov crc, null           ; reset CRC for Segment B

        ; Segment B: receive bits 14..17 (4 bits) into ISR and CRC
        ; Total 17 bits shifted into 16-bit ISR -> bit 1 falls off top, leaving bits 2..17
        set y, 3
segB:
        mov x, pins
        jmp x-- segB_d1
segB_d1:
        jmp x-- segB_d2
        wait 1 pin 1
        in x, 1
        jmp segB_next
segB_d2:
        jmp x-- segB
        wait 1 pin 0
        in null, 1
segB_next:
        jmp y-- segB

        push                    ; Word 1: bits 2..17 (clears ISR, count = 0)

        ; Pack OSR = (19 << 8) | (pA << 2) | (pB << 1) | 0
        ; 19 << 8 = 4864 -> timeout loop 4865..4872 * 5 = 24.325..24.360 ms
        mov x, crc              ; X = pB (and freezes CRC)
        set y, 19
        in y, 5                 ; ISR = 19
        in null, 5              ; ISR = 19 << 5
        mov y, osr              ; Y = pA
        in y, 1                 ; ISR = (19 << 6) | pA
        in x, 1                 ; ISR = (19 << 7) | (pA << 1) | pB
        in null, 1              ; ISR = (19 << 8) | (pA << 2) | (pB << 1) | 0
        mov osr, isr            ; save packed value in OSR
        mov isr, null           ; clear ISR (count = 0)
        mov crc, null           ; unfreeze and reset CRC for Segment C

        ; Segment C: receive bits 18..25 (8 bits) into ISR and CRC
        set y, 7
segC:
        mov x, pins
        jmp x-- segC_d1
segC_d1:
        jmp x-- segC_d2
        wait 1 pin 1
        in x, 1
        jmp segC_next
segC_d2:
        jmp x-- segC
        wait 1 pin 0
        in null, 1
segC_next:
        jmp y-- segC

        ; Bit 26: receive without modifying ISR or CRC; pack b26 into OSR bit 0
bit26:
        mov x, pins
        jmp x-- b26_d1
b26_d1:
        jmp x-- b26_d2
        wait 1 pin 1
        set x, 1
        jmp b26_save
b26_d2:
        jmp x-- bit26
        wait 1 pin 0
        set x, 0
b26_save:
        mov y, osr              ; Y = 0x1300 | (pA << 2) | (pB << 1)
        or y, x                 ; Y = 0x1300 | (pA << 2) | (pB << 1) | b26
        mov osr, y              ; OSR = Y; Y is also our ~24.3 ms countdown counter!
        set page, 1
        jmp b27_poll

        .align

        ; Page 1: wait for bit 27 with ~24.3 ms timeout (5 cycles per idle iteration)
b27_poll:
        mov x, pins             ; 1 cycle
        jmp x-- b27_d1          ; 1 cycle
b27_d1:
        jmp x-- b27_d2          ; 1 cycle
        wait 1 pin 1            ; bit 27 is 1 (X = 0xFFFF, bit 0 = 1)
        jmp is_34bit
b27_d2:
        jmp x-- b27_idle        ; 1 cycle
        wait 1 pin 0            ; bit 27 is 0
        set x, 0
        jmp is_34bit
b27_idle:
        jmp y-- b27_poll        ; 1 cycle (5 cycles total per idle iteration)

        ; Timeout expired -> 26-bit frame
is_26bit:
        push                    ; Word 2: bits 18..25 in bits 7..0, bits 15..8 = 0
        mov x, crc              ; X = pC = XOR(bits 18..25)
        out y, 1                ; Y = b26 (OSR LSB first)
        xor x, y                ; X = pC ^ b26
        out y, 1                ; Y = pB
        xor x, y                ; X = pB ^ pC ^ b26 = XOR(bits 14..26)
        set y, 1
        xor x, y                ; X = 1 ^ XOR(bits 14..26) = trail_err
        out y, 1                ; Y = pA = XOR(bits 1..13) = lead_err
        in x, 1                 ; ISR = trail_err
        in y, 1                 ; ISR = (trail_err << 1) | lead_err
        in null, 1              ; ISR = (trail_err << 2) | (lead_err << 1) | 0
        jmp finish_frame

        ; Bit 27 arrived -> 34-bit frame (X bit 0 = b27)
is_34bit:
        out y, 1                ; Y = b26 (OSR now has pB in bit 0, pA in bit 1)
        in y, 1                 ; shift b26 into ISR (count=9) and CRC
        in x, 1                 ; shift b27 into ISR (count=10) and CRC

        ; Segment E: receive bits 28..33 (6 bits) into ISR and CRC
        set y, 5
segE:
        mov x, pins
        jmp x-- segE_d1
segE_d1:
        jmp x-- segE_d2
        wait 1 pin 1
        in x, 1
        jmp segE_next
segE_d2:
        jmp x-- segE
        wait 1 pin 0
        in null, 1
segE_next:
        jmp y-- segE

        push                    ; Word 2: bits 18..33 in bits 15..0 (clears ISR)

        ; Bit 34: trailing parity bit (feed into CRC, discard from ISR)
bit34:
        mov x, pins
        jmp x-- b34_d1
b34_d1:
        jmp x-- b34_d2
        wait 1 pin 1
        in x, 1
        jmp b34_done
b34_d2:
        jmp x-- bit34
        wait 1 pin 0
        in null, 1
b34_done:
        mov isr, null           ; clear ISR (count = 0), CRC untouched
        mov x, crc              ; X = XOR(bits 18..34)
        set y, 1
        xor x, y                ; X = 1 ^ XOR(bits 18..34) = trail_err
        in x, 1                 ; ISR = trail_err
        out x, 1                ; X = pB
        out y, 1                ; Y = pA
        xor x, y                ; X = pA ^ pB = XOR(bits 1..17) = lead_err
        in x, 1                 ; ISR = (trail_err << 1) | lead_err
        set y, 1
        in y, 1                 ; ISR = (trail_err << 2) | (lead_err << 1) | 1

finish_frame:
        push                    ; Word 3: status word (3 bits right-justified)
        set page, 0
        jmp frame_start
