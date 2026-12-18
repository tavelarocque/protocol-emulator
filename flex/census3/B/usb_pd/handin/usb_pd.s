; Thread 0: USB PD BMC bit receiver
; Config: set_base=1, set_count=2, in_base=0, in_msb_first=1
; Pin modes: P0=in (default), P1=pp (data bit to T1), P2=pp (strobe to T1)
;
; Samples P0 at exactly 122 cycles after each start-of-bit edge:
;   - Max half-bit (1) at 270 kbps + 0.25% drift + 2*7.5 cyc jitter = 107.8 cycles
;   - Min full-bit (0) at 330 kbps + 0.25% drift - 2*7.5 cyc jitter = 136.1 cycles
;   - Midpoint = 122.0 cycles (14 cycles margin on both sides)
;   - Re-arms wait for next start-of-bit edge at t0 + 127 (9 cycles before min next edge)

start:
    set pins, 0         ; P1=0, P2=0 (visible at cycle 1)
    wait 0 pin 0        ; wait for P0=0 (passes at cycle 2 after sync reset)

expect_rise:
    wait 1 pin 0        ; t0: rising edge (start of bit, line is now 1)
    set pins, 0         ; t0+1: clear P2 strobe (visible at t0+2)
    set x, 28 [2]       ; t0+2..4: delay setup (3 cycles)
delay_r:
    jmp x-- delay_r [3] ; t0+5..120: 29 * 4 = 116 cycles
    mov isr, null       ; t0+121: clear ISR
    in pins, 1          ; t0+122: sample P0 into ISR[0]
    mov x, isr          ; t0+123: X = P0 (0 or 1)
    jmp !x rise_got_1   ; t0+124: P0==0 means mid-bit fall happened -> bit 1
    set pins, 2         ; t0+125: P0==1 -> bit 0 (P1=0, P2=1)
    jmp expect_fall     ; t0+126: next start-of-bit edge is falling
rise_got_1:
    set pins, 3         ; t0+125: P0==0 -> bit 1 (P1=1, P2=1)
    jmp expect_rise     ; t0+126: next start-of-bit edge is rising

expect_fall:
    wait 0 pin 0        ; t0: falling edge (start of bit, line is now 0)
    set pins, 0         ; t0+1: clear P2 strobe (visible at t0+2)
    set x, 28 [2]       ; t0+2..4: delay setup (3 cycles)
delay_f:
    jmp x-- delay_f [3] ; t0+5..120: 29 * 4 = 116 cycles
    mov isr, null       ; t0+121: clear ISR
    in pins, 1          ; t0+122: sample P0 into ISR[0]
    mov x, isr          ; t0+123: X = P0 (0 or 1)
    jmp !x fall_got_0   ; t0+124: P0==0 means no mid-bit edge -> bit 0
    set pins, 3         ; t0+125: P0==1 -> bit 1 (P1=1, P2=1)
    jmp expect_fall     ; t0+126: next start-of-bit edge is falling
fall_got_0:
    set pins, 2         ; t0+125: P0==0 -> bit 0 (P1=0, P2=1)
    jmp expect_rise     ; t0+126: next start-of-bit edge is rising
