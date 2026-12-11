; DCF77 receiver firmware (line layer) for protocol emulator
; Core clock: 100 kHz (1 cycle = 0.01 ms, 1 ms = 100 cycles)
; Run config: -config clkdiv=100,timeout=1350,timeout_vector=5
;   clkdiv=100        -> 1 tick = 1 ms
;   timeout=1350      -> 1350 ms wait timeout (normal low <= 970 ms, gap low >= 1730 ms)
;   timeout_vector=5  -> address of on_gap

init:
    wait 0 pin 0            ; 0: wait for low (past reset sync 1s and any cut-short pulse)
    wait 1 pin 0            ; 1: wait for first rising edge (before first marker, unreported)

unsync:
    wait 0 pin 0            ; 2: wait for pulse to end
    wait 1 pin 0 timeout    ; 3: wait for next rising edge; gap (>1350 ms) jumps to on_gap
    jmp unsync              ; 4: normal pre-marker pulse, ignore

on_gap:                     ; 5 (timeout_vector=5): gap detected, next pulse is minute bit 0
    set y, 1                ; 5: bit 1 of output word = 1 (minute marker)
    wait 1 pin 0            ; 6: wait for rising edge after gap (no timeout)

got_pulse:
    set x, 9 [7]            ; 7: 8 ticks
delay:
    jmp x-- delay [13]      ; 8: 10 * 14 = 140 ticks (total 148 ticks -> sample at ~150 ms)
    in pins, 1              ; 9: bit 0 of output word = P0 (0=short 70..130ms, 1=long 170..230ms)
    in y, 1                 ; 10: bit 1 of output word = minute-start flag
    push                    ; 11: push 16-bit word to RX FIFO
    set y, 0                ; 12: clear minute-start flag for normal pulses
    wait 0 pin 0            ; 13: wait for current pulse to end (if long pulse, still high)
    wait 1 pin 0 timeout    ; 14: wait for next rising edge; gap (>1350 ms) jumps to on_gap
    jmp got_pulse           ; 15: normal pulse, measure and report
