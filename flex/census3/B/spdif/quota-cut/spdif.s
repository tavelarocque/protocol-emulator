; S/PDIF 48 kHz receiver firmware for protocol emulator (50 MHz core clock)
; Config: threshold=16,autopush=1,crc_poly=1,crc_init=0,crc_in=1,timeout=17,timeout_vector=4
;
; Page 0: Initial synchronization (hunt for first B preamble: 3, 1, 1, 3 UI)
; Page 1: Subframe data bit decoder (slots 4..30) and parity (slot 31)
; Page 2: Word 2 push and subsequent preamble decoder (B, W, M)

; =============================================================================
; PAGE 0: Initial hunt for B preamble (3, 1, 1, 3 UI)
; =============================================================================
hunt:
    wait 0 pin 0 timeout        ; 0: wait for P0=0 (times out if held 1 >= 22 cyc)
    nop                         ; 1: 2-cycle gap before next wait
    wait 1 pin 0 timeout        ; 2: wait for P0=1 (times out if held 0 >= 22 cyc)
    jmp hunt                    ; 3: 2-cycle gap before next wait

; timeout_vector = 4
; Entered at t+20 when P0 has been held at L for 20 cycles (3 UI ends at t+22..27).
on_timeout:
    mov x, pins                 ; 4 (t+20): read L (0 or 1)
    jmp !x hunt_L0              ; 5 (t+21): branch on polarity

; 1st L pulse is HIGH (P0 == 1)
hunt_L1:
    wait 0 pin 0 [11]           ; t+22: catch p1 (P0 -> 0), wait to p1+12
    mov x, pins                 ; p1+12: 2nd pulse is S iff P0 == 1
    jmp !x hunt                 ; p1+13: if P0 == 0, not B
    wait 0 pin 0 [11]           ; p1+14: catch p3 (end of 3rd pulse S, P0 -> 0), wait to p3+12
    mov x, pins                 ; p3+12: 4th pulse is L only if P0 == 0
    jmp !x hunt_L1_chk20        ; p3+13: if P0 == 0, continue checking
    jmp hunt                    ; p3+14: else was M + slot4=1
hunt_L1_chk20:
    set x, 2                    ; p3+14: flags for B (B=1, W=0)
    mov osr, x                  ; p3+15
    set y, 26                   ; p3+16: 27 data slots (4..30)
    mov crc, null               ; p3+17: reset parity CRC
    mov isr, null               ; p3+18: clear ISR
    nop                         ; p3+19: pad to p3+20
    mov x, pins                 ; p3+20: 4th pulse is L iff P0 == 0
    jmp !x hunt_L1_lock         ; p3+21: confirmed B!
    jmp hunt                    ; p3+22: else was M + slot4=0
hunt_L1_lock:
    wait 1 pin 0                ; p3+22: catch p4 (start of slot 4, P0 -> 1)
    set page, 1                 ; p4+1
    jmp slot_H_sample [9]       ; p4+2..p4+11 -> slot_H_sample at p4+12

    .page 0
; 1st L pulse is LOW (P0 == 0)
hunt_L0:
    wait 1 pin 0 [11]           ; t+22: catch p1 (P0 -> 1), wait to p1+12
    mov x, pins                 ; p1+12: 2nd pulse is S iff P0 == 0
    jmp !x hunt_L0_s2           ; p1+13: if P0 == 0, 2nd pulse is S
    jmp hunt                    ; p1+14: else not B
hunt_L0_s2:
    wait 1 pin 0 [11]           ; p1+14: catch p3 (end of 3rd pulse S, P0 -> 1), wait to p3+12
    mov x, pins                 ; p3+12: 4th pulse is L only if P0 == 1
    jmp !x hunt                 ; p3+13: if P0 == 0, was M + slot4=1
    set x, 2                    ; p3+14: flags for B (B=1, W=0)
    mov osr, x                  ; p3+15
    set y, 26                   ; p3+16: 27 data slots (4..30)
    mov crc, null               ; p3+17: reset parity CRC
    mov isr, null               ; p3+18: clear ISR
    nop                         ; p3+19: pad to p3+20
    mov x, pins                 ; p3+20: 4th pulse is L iff P0 == 1
    jmp !x hunt                 ; p3+21: if P0 == 0, was M + slot4=0
    wait 0 pin 0                ; p3+22: catch p4 (start of slot 4, P0 -> 0)
    set page, 1                 ; p4+1
    jmp slot_L_sample [9]       ; p4+2..p4+11 -> slot_L_sample at p4+12

; =============================================================================
; PAGE 1: Data slots 4..30 (27 bits) and slot 31 (parity)
; =============================================================================
    .align

h_pad:
    nop [7]                     ; t'+4..t'+11 -> slot_H_sample at t'+12
slot_H_sample:
    mov x, pins                 ; t+12: P0==1 -> bit 0, P0==0 -> bit 1
    jmp !x h_bit1               ; t+13
    wait 0 pin 0                ; t+14: bit 0, catch next slot start (P0 -> 0)
    in null, 1 [1]              ; t'+1..t'+2: shift 0 into ISR & CRC
    jmp y-- l_pad               ; t'+3: loop if more of slots 4..30 remain
    jmp slot31_L [7]            ; t'+4..t'+11 -> slot31_L at t'+12

h_bit1:
    wait 1 pin 0                ; t+14: bit 1, catch next slot start (P0 -> 1)
    set x, 1                    ; t'+1
    in x, 1                     ; t'+2: shift 1 into ISR & CRC
    jmp y-- h_pad               ; t'+3
    jmp slot31_H [7]            ; t'+4..t'+11 -> slot31_H at t'+12

l_pad:
    nop [7]                     ; t'+4..t'+11 -> slot_L_sample at t'+12
slot_L_sample:
    mov x, pins                 ; t+12: P0==0 -> bit 0, P0==1 -> bit 1
    jmp !x l_bit0               ; t+13
    wait 0 pin 0                ; t+14: bit 1, catch next slot start (P0 -> 0)
    set x, 1                    ; t'+1
    in x, 1                     ; t'+2: shift 1 into ISR & CRC
    jmp y-- l_pad               ; t'+3
    jmp slot31_L [7]            ; t'+4..t'+11 -> slot31_L at t'+12

l_bit0:
    wait 1 pin 0                ; t+14: bit 0, catch next slot start (P0 -> 1)
    in null, 1 [1]              ; t'+1..t'+2: shift 0 into ISR & CRC
    jmp y-- h_pad               ; t'+3
    jmp slot31_H [7]            ; t'+4..t'+11 -> slot31_H at t'+12

; Slot 31 (parity bit P)
slot31_H:
    mov x, pins                 ; t+12: P0==1 -> P=0, P0==0 -> P=1
    jmp !x s31_h_p1             ; t+13
    wait 0 pin 0                ; t+14: P=0, catch end of slot 31 (P0 -> 0)
    mov x, crc                  ; t28+1: parity error = crc
    set page, 2                 ; t28+2
    jmp push_w2_L0              ; t28+3

    .page 1
s31_h_p1:
    wait 1 pin 0                ; t+14: P=1, catch end of slot 31 (P0 -> 1)
    mov x, crc                  ; t28+1
    set y, 1                    ; t28+2
    xor x, y                    ; t28+3: parity error = crc ^ 1
    set page, 2                 ; t28+4
    jmp push_w2_L1              ; t28+5

    .page 1
slot31_L:
    mov x, pins                 ; t+12: P0==0 -> P=0, P0==1 -> P=1
    jmp !x s31_l_p0             ; t+13
    wait 0 pin 0                ; t+14: P=1, catch end of slot 31 (P0 -> 0)
    mov x, crc                  ; t28+1
    set y, 1                    ; t28+2
    xor x, y                    ; t28+3: parity error = crc ^ 1
    set page, 2                 ; t28+4
    jmp push_w2_L0              ; t28+5

    .page 1
s31_l_p0:
    wait 1 pin 0                ; t+14: P=0, catch end of slot 31 (P0 -> 1)
    mov x, crc                  ; t28+1: parity error = crc
    set page, 2                 ; t28+2
    jmp push_w2_L1              ; t28+3

; =============================================================================
; PAGE 2: Push Word 2 and decode next preamble (B, W, or M)
; =============================================================================
    .align

; Next preamble starts HIGH (P0 == 1 at t28)
push_w2_L1:
    in x, 1                     ; bit 11: parity error
    mov x, osr                  ; bits 13..12: {B, W}
    in x, 2                     ; shift W, B
    in null, 2                  ; bits 15..14: 0 -> autopush Word 2
    mov crc, null               ; reset CRC for next subframe
    wait 0 pin 0 [11]           ; catch p1 (end of 1st L pulse, P0 -> 0), wait to p1+12
    mov x, pins                 ; p1+12: B iff P0 == 1
    jmp !x pre_L1_wm            ; p1+13: if P0 == 0 -> W or M
    wait 0 pin 0                ; p1+14: B, catch p3 (end of 3rd pulse S, P0 -> 0)
    set x, 2                    ; p3+1: B=1, W=0
    mov osr, x                  ; p3+2
    jmp pre_L1_done             ; p3+3

pre_L1_wm:
    nop [5]                     ; p1+14..p1+19 -> p1+20
    mov x, pins                 ; p1+20: W iff P0 == 1, M iff P0 == 0
    jmp !x pre_L1_m             ; p1+21
    wait 0 pin 0                ; p1+22: W, catch p3 (end of 3rd pulse S, P0 -> 0)
    set x, 1                    ; p3+1: B=0, W=1
    mov osr, x                  ; p3+2
    jmp pre_L1_done             ; p3+3

pre_L1_m:
    wait 1 pin 0                ; p1+22: M, catch p2 (end of 2nd pulse L, P0 -> 1)
    set x, 0                    ; p2+1: B=0, W=0
    mov osr, x                  ; p2+2
    wait 0 pin 0                ; p2+3: catch p3 (end of 3rd pulse S, P0 -> 0)
pre_L1_done:
    set y, 26                   ; p3+1 (M) or p3+4 (B/W): 27 slots (4..30)
    wait 1 pin 0                ; p3+2 (M) or p3+5 (B/W): catch p4 (start of slot 4, P0 -> 1)
    set page, 1                 ; p4+1
    jmp slot_H_sample [9]       ; p4+2..p4+11 -> slot_H_sample at p4+12

    .page 2
; Next preamble starts LOW (P0 == 0 at t28)
push_w2_L0:
    in x, 1                     ; bit 11: parity error
    mov x, osr                  ; bits 13..12: {B, W}
    in x, 2                     ; shift W, B
    in null, 2                  ; bits 15..14: 0 -> autopush Word 2
    mov crc, null               ; reset CRC for next subframe
    wait 1 pin 0 [11]           ; catch p1 (end of 1st L pulse, P0 -> 1), wait to p1+12
    mov x, pins                 ; p1+12: B iff P0 == 0
    jmp !x pre_L0_b             ; p1+13: if P0 == 0 -> B
    nop [5]                     ; p1+14..p1+19 -> p1+20
    mov x, pins                 ; p1+20: W iff P0 == 0, M iff P0 == 1
    jmp !x pre_L0_w             ; p1+21
    wait 0 pin 0                ; p1+22: M, catch p2 (end of 2nd pulse L, P0 -> 0)
    set x, 0                    ; p2+1: B=0, W=0
    mov osr, x                  ; p2+2
    wait 1 pin 0                ; p2+3: catch p3 (end of 3rd pulse S, P0 -> 1)
    jmp pre_L0_done             ; p3+1

pre_L0_b:
    wait 1 pin 0                ; p1+14: B, catch p3 (end of 3rd pulse S, P0 -> 1)
    set x, 2                    ; p3+1: B=1, W=0
    mov osr, x                  ; p3+2
    jmp pre_L0_done             ; p3+3

pre_L0_w:
    wait 1 pin 0                ; p1+22: W, catch p3 (end of 3rd pulse S, P0 -> 1)
    set x, 1                    ; p3+1: B=0, W=1
    mov osr, x                  ; p3+2
pre_L0_done:
    set y, 26                   ; p3+2 (M), p3+3 (W), p3+4 (B): 27 slots (4..30)
    wait 0 pin 0                ; p3+3 (M), p3+4 (W), p3+5 (B): catch p4 (start of slot 4, P0 -> 0)
    set page, 1                 ; p4+1
    jmp slot_L_sample [9]       ; p4+2..p4+11 -> slot_L_sample at p4+12
