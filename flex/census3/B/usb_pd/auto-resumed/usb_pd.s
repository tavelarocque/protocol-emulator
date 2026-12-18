; Thread 0: USB PD BMC bit receiver
; Pin 0: CC input (in)
; Pin 1: decoded bit output to Thread 1 (pp)
; Pin 2: strobe output to Thread 1 (pp)
; Config: set_base=1, set_count=2
;
; BMC sampling:
;   fBitRate = 270..330 kbit/s, +/-0.25% drift, +/-150 ns (7.5 cycles) jitter
;   Max half-UI interval (1 bit): 92.83 + 15 = 107.83 cycles
;   Min full-UI interval (0 bit): 151.14 - 15 = 136.14 cycles
;   Sample P0 at t_edge + 120 cycles (>12 cycles margin after max half-UI,
;   >16 cycles before min full-UI). Next wait begins at t_edge + 125 cycles
;   (>11 cycles before earliest next bit start).

        set pins, 0             ; P1=0, P2=0
        set y, 1                ; bitmask for P0
        wait 0 pin 0            ; let P0 input synchroniser settle low

wait_rise:
        wait 1 pin 0            ; bit start: rising edge at t_seen
        set pins, 0             ; t+1: drop strobe P2=0
        set x, 28 [1]           ; t+2..t+3: 2 cycles
d_rise:
        jmp x-- d_rise [3]      ; t+4..t+119: 29 * 4 = 116 cycles
        mov x, pins             ; t+120: sample P0
        and x, y                ; t+121: isolate P0
        jmp !x rise_one         ; t+122: P0==0 => mid-bit fall => bit 1
        set pins, 2             ; t+123: P0==1 => bit 0 (P1=0, P2=1)
        jmp wait_fall           ; t+124: next bit starts on fall (wait at t+125)
rise_one:
        set pins, 3             ; t+123: bit 1 (P1=1, P2=1)
        jmp wait_rise           ; t+124: next bit starts on rise (wait at t+125)

wait_fall:
        wait 0 pin 0            ; bit start: falling edge at t_seen
        set pins, 0             ; t+1: drop strobe P2=0
        set x, 28 [1]           ; t+2..t+3: 2 cycles
d_fall:
        jmp x-- d_fall [3]      ; t+4..t+119: 29 * 4 = 116 cycles
        mov x, pins             ; t+120: sample P0
        and x, y                ; t+121: isolate P0
        jmp !x fall_zero        ; t+122: P0==0 => still low => bit 0
        set pins, 3             ; t+123: P0==1 => mid-bit rise => bit 1 (P1=1, P2=1)
        jmp wait_fall           ; t+124: next bit starts on fall (wait at t+125)
fall_zero:
        set pins, 2             ; t+123: bit 0 (P1=0, P2=1)
        jmp wait_rise           ; t+124: next bit starts on rise (wait at t+125)
