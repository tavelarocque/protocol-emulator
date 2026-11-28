; Digital caliper data port, thread 0.
; P0 = CLK (side-set), P1 = DATA (out pins). clkdiv = 25, so one tick is
; 25 cycles (500 ns): a bit is 26 ticks, CLK low 13 ticks then high 13.
; DATA changes 5 ticks (125 cycles) after each CLK fall.
; The 20 ms between packets is one timed wait on P0 (our own CLK, high, so
; "wait 0" never succeeds); its timeout jumps back to prep (timeout_vector 0).
        .side_set 1
prep:   pull            side 1        ; magnitude (stalls forever after the last reading)
        mov y, osr      side 1
        pull            side 1        ; flags: bit 0 sign, bit 1 unit
        in null, 4      side 1        ; packet bits 16..19 = 0
        out x, 1        side 1
        in x, 1         side 1        ; bit 20 = sign
        in null, 2      side 1        ; bits 21, 22 = 0
        out x, 1        side 1
        in x, 1         side 1        ; bit 23 = unit
        in null, 8      side 1        ; 16 bits in: first one now at ISR bit 0
        mov osr, y      side 1
        set x, 15       side 1
lo:     nop             side 0 [4]    ; t0: CLK falls
        out pins, 1     side 0 [7]    ; t5: DATA = magnitude bit
        jmp !x loexit   side 1 [7]    ; t13: CLK rises
        jmp x-- lo      side 1 [4]    ; t21..25
loexit: mov osr, isr    side 1 [3]    ; t21..24
        set x, 7        side 1        ; t25
hi:     nop             side 0 [4]    ; t0: CLK falls
        out pins, 1     side 0 [7]    ; t5: DATA = bit 16..23
        jmp !x gap      side 1 [7]    ; t13: CLK rises
        jmp x-- hi      side 1 [4]    ; t21..25
gap:    wait 0 pin 0 timeout side 1   ; long silence, then timeout_vector = prep
