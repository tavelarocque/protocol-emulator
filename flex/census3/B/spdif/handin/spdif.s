; S/PDIF (IEC 60958) 48 kHz receiver firmware for 50 MHz protocol emulator
; Input: P0 (stays input, other pins 0)
; Config: start=128,threshold=16,autopush=1,timeout=17,timeout_vector=135,crc_in=1,crc_poly=1

; =============================================================================
; Page 0 (0..63): 28-bit biphase-mark data receiver (slots 4..31)
;
; Invariants on entry to h_cont / l_cont:
;   - Current time is e0 + 4, where e0 is the start-of-slot edge.
;   - Polarity H: slot started with 0->1 edge (P0==1 at e0).
;       At e0+12: P0==0 means bit 1 (next slot H), P0==1 means bit 0 (next slot L).
;   - Polarity L: slot started with 1->0 edge (P0==0 at e0).
;       At e0+12: P0==0 means bit 0 (next slot H), P0==1 means bit 1 (next slot L).
;   - Y holds remaining count: starts at 26 for slot 4, decrements on shifting
;     slots 4..30 (27 bits); falls through to slot 31 when Y==0 before decrement.
;   - OSR holds preamble flags: 0=M, 1=W, 2=B.
;   - ISR shifts LSB-first, autopush at 16 (pushes Word 1 on slot 19).
;   - CRC (crc_in=1, crc_poly=1, crc_init=0) accumulates parity of slots 4..31.
; =============================================================================

; --- Polarity H data loop ---
h_cont:
        nop [7]                 ; e0+4 .. e0+11
        mov x, pins             ; e0+12: sample mid-bit
        jmp !x h_got1           ; e0+13: P0==0 => bit 1, next slot H
l_got0:
        wait 0 pin 0            ; e0+14: catch start of next slot (L)
        in null, 1 [1]          ; e0+1 .. e0+2: shift 0
        jmp y-- l_cont          ; e0+3
        jmp last_l              ; e0+4: now in slot 31 (L)

h_got1:
        wait 1 pin 0            ; e0+14: catch start of next slot (H)
        set x, 1                ; e0+1
        in x, 1                 ; e0+2: shift 1
        jmp y-- h_cont          ; e0+3
        jmp last_h              ; e0+4: now in slot 31 (H)

; --- Polarity L data loop ---
l_cont:
        nop [7]                 ; e0+4 .. e0+11
        mov x, pins             ; e0+12: sample mid-bit
        jmp !x h_got0           ; e0+13: P0==0 => bit 0, next slot H
l_got1:
        wait 0 pin 0            ; e0+14: catch start of next slot (L)
        set x, 1                ; e0+1
        in x, 1                 ; e0+2: shift 1
        jmp y-- l_cont          ; e0+3
        jmp last_l              ; e0+4: now in slot 31 (L)

h_got0:
        wait 1 pin 0            ; e0+14: catch start of next slot (H)
        in null, 1 [1]          ; e0+1 .. e0+2: shift 0
        jmp y-- h_cont          ; e0+3
        jmp last_h              ; e0+4: now in slot 31 (H)

; --- Slot 31 (Parity bit P) ---
; Save ISR (11 bits: C, U, V, sample[23:16] in bits 15..5) into Y before shifting P.
last_h:
        mov y, isr [6]          ; e0+5 .. e0+11
        mov x, pins             ; e0+12: sample slot 31
        jmp !x end_h_p1         ; e0+13: P0==0 => P=1, end edge 0->1 (H)
end_l_p0:
        wait 0 pin 0            ; e0+14: catch end of slot 31 (e_end, 1->0)
        in null, 1 [1]          ; e_end+1 .. e_end+2: feed P=0 to CRC
        set page, 1             ; e_end+3
        jmp finish              ; e_end+4 -> finish at e_end+5
        .page 0
end_h_p1:
        wait 1 pin 0            ; e0+14: catch end of slot 31 (e_end, 0->1)
        set x, 1                ; e_end+1
        in x, 1                 ; e_end+2: feed P=1 to CRC
        set page, 1             ; e_end+3
        jmp finish              ; e_end+4 -> finish at e_end+5
        .page 0

last_l:
        mov y, isr [6]          ; e0+5 .. e0+11
        mov x, pins             ; e0+12: sample slot 31
        jmp !x end_h_p0         ; e0+13: P0==0 => P=0, end edge 0->1 (H)
end_l_p1:
        wait 0 pin 0            ; e0+14: catch end of slot 31 (e_end, 1->0)
        set x, 1                ; e_end+1
        in x, 1                 ; e_end+2: feed P=1 to CRC
        set page, 1             ; e_end+3
        jmp finish              ; e_end+4 -> finish at e_end+5
        .page 0
end_h_p0:
        wait 1 pin 0            ; e0+14: catch end of slot 31 (e_end, 0->1)
        in null, 1 [1]          ; e_end+1 .. e_end+2: feed P=0 to CRC
        set page, 1             ; e_end+3
        jmp finish              ; e_end+4 -> finish at e_end+5

; =============================================================================
; Page 1 (64..127): Assemble/push Word 2 + locked preamble decoder (B, M, W)
; =============================================================================
        .align

; Entered at e_end+5 (first pulse of next preamble is 3 UI = 22..27 cycles).
finish:
        mov x, crc              ; e_end+5: bit 0 = parity error; freezes CRC
        mov isr, null           ; e_end+6: clear ISR
        in x, 1                 ; e_end+7: parity error -> ISR[15]
        out x, 4                ; e_end+8: preamble flags (0=M, 1=W, 2=B)
        in x, 4                 ; e_end+9: flags -> ISR[15:12], parity_err -> ISR[11]
        mov x, isr              ; e_end+10: X = {0,0,B,W,parity_err, 0..0}
        mov osr, y              ; e_end+11: OSR = {C,U,V,s23..s16, 00000}
        out null, 5             ; e_end+12: shift right 5
        out y, 11               ; e_end+13: Y = {00000, C,U,V,s23..s16}
        or x, y                 ; e_end+14: X = complete Word 2
        mov isr, null           ; e_end+15: reset ISR count to 0
        in x, 16                ; e_end+16: autopush Word 2, clear ISR
        mov crc, null           ; e_end+17: reset CRC for next subframe
        mov x, pins             ; e_end+18: read polarity of next preamble (1=H, 0=L)
        jmp !x pre_l            ; e_end+19: branch on polarity

; --- Locked preamble decoder, Polarity H (started 0->1 at e_end) ---
pre_h:
        wait 0 pin 0            ; e_end+20: catch e_p1 (1->0, at e_end+22..27)
        nop [10]                ; e_p1+1 .. e_p1+11
        mov x, pins             ; e_p1+12: B has P0==1; W/M have P0==0
        jmp !x pre_h_wm         ; e_p1+13
        ; Preamble B (3,1,1,3): P0 is 1 (pulse 3), wait for e_p3 (1->0)
        wait 0 pin 0            ; e_p1+14: catch e_p3 (1->0)
        set x, 2                ; e_p3+1: B flag
        jmp pre_h_set           ; e_p3+2
pre_h_wm:
        nop [5]                 ; e_p1+14 .. e_p1+19
        mov x, pins             ; e_p1+20: W has P0==1; M has P0==0
        jmp !x pre_h_m          ; e_p1+21
        ; Preamble W (3,2,1,2): P0 is 1 (pulse 3), wait for e_p3 (1->0)
        wait 0 pin 0            ; e_p1+22: catch e_p3 (1->0)
        set x, 1                ; e_p3+1: W flag
pre_h_set:
        mov osr, x              ; e_p3+2 (W) or e_p3+3 (B)
        set y, 26               ; e_p3+3 (W) or e_p3+4 (B)
        wait 1 pin 0 [1]        ; catch e_s4 (0->1), delay e_s4+1
        set page, 0             ; e_s4+2
        jmp h_cont              ; e_s4+3 -> h_cont at e_s4+4
        .page 1
pre_h_m:
        ; Preamble M (3,3,1,1): P0 is 0 (pulse 2), wait for e_p2 (0->1)
        wait 1 pin 0            ; e_p1+22: catch e_p2 (0->1)
        mov osr, null           ; e_p2+1: M flag (0)
        set y, 26               ; e_p2+2
        wait 0 pin 0            ; e_p2+3: catch e_p3 (1->0, at e_p2+6..11)
        wait 1 pin 0 [1]        ; e_p3+1: catch e_s4 (0->1, at e_p3+6..11), delay e_s4+1
        set page, 0             ; e_s4+2
        jmp h_cont              ; e_s4+3 -> h_cont at e_s4+4
        .page 1

; --- Locked preamble decoder, Polarity L (started 1->0 at e_end) ---
pre_l:
        wait 1 pin 0            ; e_end+20: catch e_p1 (0->1, at e_end+22..27)
        nop [10]                ; e_p1+1 .. e_p1+11
        mov x, pins             ; e_p1+12: B has P0==0; W/M have P0==1
        jmp !x pre_l_b          ; e_p1+13
        nop [5]                 ; e_p1+14 .. e_p1+19
        mov x, pins             ; e_p1+20: W has P0==0; M has P0==1
        jmp !x pre_l_w          ; e_p1+21
pre_l_m:
        ; Preamble M (3,3,1,1): P0 is 1 (pulse 2), wait for e_p2 (1->0)
        wait 0 pin 0            ; e_p1+22: catch e_p2 (1->0)
        mov osr, null           ; e_p2+1: M flag (0)
        set y, 26               ; e_p2+2
        wait 1 pin 0            ; e_p2+3: catch e_p3 (0->1, at e_p2+6..11)
        wait 0 pin 0 [1]        ; e_p3+1: catch e_s4 (1->0, at e_p3+6..11), delay e_s4+1
        set page, 0             ; e_s4+2
        jmp l_cont              ; e_s4+3 -> l_cont at e_s4+4
        .page 1
pre_l_b:
        wait 1 pin 0            ; e_p1+14: catch e_p3 (0->1)
        set x, 2                ; e_p3+1: B flag
        jmp pre_l_set           ; e_p3+2
pre_l_w:
        wait 1 pin 0            ; e_p1+22: catch e_p3 (0->1)
        set x, 1                ; e_p3+1: W flag
pre_l_set:
        mov osr, x              ; e_p3+2 (W) or e_p3+3 (B)
        set y, 26               ; e_p3+3 (W) or e_p3+4 (B)
        wait 0 pin 0 [1]        ; catch e_s4 (1->0), delay e_s4+1
        set page, 0             ; e_s4+2
        jmp l_cont              ; e_s4+3 -> l_cont at e_s4+4

; =============================================================================
; Page 2 (128..191): Startup synchronization and hunt for first B preamble
;
; start = 128 (init), timeout = 17, timeout_vector = 135 (found_3).
; Every timed wait starts at e+2 from a genuine edge e:
;   - 1 UI (6..11) and 2 UI (14..19) match at or before e+19 -> no timeout.
;   - 3 UI (22..27) still wrong at e+19 -> times out on e+19, found_3 at e+20.
; =============================================================================
        .align

init:                           ; 128
        wait 0 pin 0            ; 128: wait for P0==0 (also clears sync reset)
        wait 1 pin 0            ; 129: sync to genuine 0->1 edge e0
        jmp hunt_mid            ; 130: e0+1 -> hunt_mid starts at e0+2
hunt:                           ; 131
        wait 1 pin 0 timeout    ; 131: starts at e1+2
        nop                     ; 132: e0+1
hunt_mid:                       ; 133
        wait 0 pin 0 timeout    ; 133: starts at e0+2
        jmp hunt                ; 134: e1+1 -> hunt starts at e1+2

found_3:                        ; 135 (timeout_vector): executes at e+20
        mov x, pins             ; e+20: 1 if 3-UI HIGH, 0 if 3-UI LOW
        jmp !x found_3_l        ; e+21

; --- Verify B (3,1,1,3) starting from 3-UI HIGH ---
found_3_h:
        wait 0 pin 0            ; e+22: catch e_p1 (1->0)
        nop [10]                ; e_p1+1 .. e_p1+11
        mov x, pins             ; e_p1+12: B has P0==1; W/M have P0==0
        jmp !x init             ; e_p1+13: not B -> re-sync
        wait 0 pin 0            ; e_p1+14: catch e_p3 (1->0)
        ; Verify pulse 4 is 3 UI (LOW at both e_p3+12 and e_p3+20)
        set x, 2                ; e_p3+1: B flag
        mov osr, x              ; e_p3+2
        set y, 26               ; e_p3+3
        mov isr, null           ; e_p3+4
        mov crc, null [6]       ; e_p3+5 .. e_p3+11
        mov x, pins             ; e_p3+12: must be 0
        jmp !x chk_h_20         ; e_p3+13
        jmp init                ; e_p3+14: was 1 UI -> not B
chk_h_20:
        nop [5]                 ; e_p3+14 .. e_p3+19
        mov x, pins             ; e_p3+20: must be 0
        jmp !x got_b_h          ; e_p3+21
        jmp init                ; e_p3+22: was 2 UI -> not B
got_b_h:
        wait 1 pin 0 [1]        ; e_p3+22: catch e_s4 (0->1), delay e_s4+1
        set page, 0             ; e_s4+2
        jmp h_cont              ; e_s4+3 -> h_cont at e_s4+4
        .page 2

; --- Verify B (3,1,1,3) starting from 3-UI LOW ---
found_3_l:
        wait 1 pin 0            ; e+22: catch e_p1 (0->1)
        nop [10]                ; e_p1+1 .. e_p1+11
        mov x, pins             ; e_p1+12: B has P0==0; W/M have P0==1
        jmp !x chk_l_p3         ; e_p1+13
        jmp init                ; e_p1+14: not B -> re-sync
chk_l_p3:
        wait 1 pin 0            ; e_p1+14: catch e_p3 (0->1)
        ; Verify pulse 4 is 3 UI (HIGH at both e_p3+12 and e_p3+20)
        set x, 2                ; e_p3+1: B flag
        mov osr, x              ; e_p3+2
        set y, 26               ; e_p3+3
        mov isr, null           ; e_p3+4
        mov crc, null [6]       ; e_p3+5 .. e_p3+11
        mov x, pins             ; e_p3+12: must be 1
        jmp !x init             ; e_p3+13: was 1 UI -> not B
        nop [5]                 ; e_p3+14 .. e_p3+19
        mov x, pins             ; e_p3+20: must be 1
        jmp !x init             ; e_p3+21: was 2 UI -> not B
        wait 0 pin 0 [1]        ; e_p3+22: catch e_s4 (1->0), delay e_s4+1
        set page, 0             ; e_s4+2
        jmp l_cont              ; e_s4+3 -> l_cont at e_s4+4
