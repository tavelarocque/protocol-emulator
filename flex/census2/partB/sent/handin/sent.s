; SAE J2716 SENT transmitter, thread 0, P0 push-pull.
; Config (run_args.txt): clkdiv=30 so one thread tick = one SENT tick = 30 cycles.
; Side-set 1 bit on P0 drives the line; every instruction states the level.
; out_msb_first=1, threshold=12, crc_poly=0xB (x^4+x^3+x^2+1 reflected),
; crc_init=0xC (seed 0101 moved past the 0000 augmentation, reflected).
; Every path below is balanced, so each pulse is a fixed count of ticks.

.side_set 1

; ---- frame set-up, in the high part of the previous pause (or idle) ----
frame:  pull            side 1      ; word A = S D1 D2 D3 (blocks when none: line stays high)
        out x, 4        side 1      ; X = S
        mov isr, osr    side 1      ; ISR = D1 D2 D3 0
        pull            side 1      ; word B = 0 D4 D5 D6
        out null, 4     side 1      ; OSR = D4 D5 D6 0
        mov y, osr      side 1
        mov osr, isr    side 1      ; OSR = D1 D2 D3 0, count 0
        mov isr, y      side 1      ; ISR = D4 D5 D6 0, kept for D4
        mov crc, null   side 1      ; CRC restarts from crc_init (9 ticks so far)

; ---- calibration pulse, 56 ticks ----
        set y, 15       side 0 [4]  ; fall, 5 ticks low
cal:    jmp y-- cal     side 1 [2]  ; 16 x 3 = 48 ticks
        nop             side 1 [2]  ; 3 ticks: 5 + 48 + 3 = 56

; ---- status pulse, 12 + S ticks ----
        set y, 5        side 0 [4]  ; fall, 5 low; Y = 6 data nibbles - 1
        nop             side 1 [5]  ; 6 ticks
st:     jmp x-- st      side 1      ; S + 1 ticks: 5 + 6 + S + 1 = 12 + S

; ---- six data pulses, 12 + D ticks each ----
nib:    jmp !osre keep  side 0      ; fall. OSR empty only before D4
        mov osr, isr    side 0      ; load D4 D5 D6 0
        jmp go          side 0
keep:   nop             side 0 [1]  ; both paths: 3 ticks
go:     out x, 1        side 0      ; bit 3 (CRC follows each 1-bit OUT)
        jmp !x n2       side 0
        nop             side 1 [7]  ; +8 ; tick 5 is side 1 on either path
n2:     out x, 1        side 1      ; bit 2
        jmp !x n1       side 1
        nop             side 1 [3]  ; +4
n1:     out x, 1        side 1      ; bit 1
        jmp !x n0       side 1
        nop             side 1 [1]  ; +2
n0:     out x, 1        side 1      ; bit 0
        jmp !x ne       side 1
        nop             side 1      ; +1
ne:     jmp y-- nib     side 1      ; fixed 12 ticks + D

; ---- CRC pulse, 12 + C ticks ----
        mov osr, crc    side 0      ; fall. low 4 bits = C bit-reversed
        out null, 12    side 0 [1]  ; next bits out: C0, C1, C2, C3
        out x, 1        side 0      ; C bit 0
        jmp !x c1       side 0
        nop             side 1      ; +1
c1:     out x, 1        side 1 [1]  ; C bit 1 (delay: the 12th fixed tick)
        jmp !x c2       side 1
        nop             side 1 [1]  ; +2
c2:     out x, 1        side 1      ; C bit 2
        jmp !x c3       side 1
        nop             side 1 [3]  ; +4
c3:     out x, 1        side 1      ; C bit 3
        jmp !x c4       side 1
        nop             side 1 [7]  ; +8

; ---- pause pulse, 120 ticks (incl. the 9 set-up ticks of the next frame) ----
c4:     set y, 12       side 0 [4]  ; fall, 5 low
pl:     jmp y-- pl      side 1 [7]  ; 13 x 8 = 104
        jmp frame       side 1 [1]  ; 2: 5 + 104 + 2 + 9 = 120
