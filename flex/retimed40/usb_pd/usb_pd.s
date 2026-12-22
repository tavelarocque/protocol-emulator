; BMC on P0. Each accepted boundary clears the P2 strobe.
; Sample after 1 + 1 + 3 + 23*4 + 1 clocks. A change means one.
; The new level determines the next WAIT polarity.
start:
    set pins, 0
    wait 0 pin 0
expect_rise:
    wait 1 pin 0
    set pins, 0
    set x, 22 [2]
delay_r:
    jmp x-- delay_r [3]
    mov isr, null
    in pins, 1
    mov x, isr
    jmp !x rise_got_1
    set pins, 2
    jmp expect_fall
rise_got_1:
    set pins, 3
    jmp expect_rise
expect_fall:
    wait 0 pin 0
    set pins, 0
    set x, 22 [2]
delay_f:
    jmp x-- delay_f [3]
    mov isr, null
    in pins, 1
    mov x, isr
    jmp !x fall_got_0
    set pins, 3
    jmp expect_fall
fall_got_0:
    set pins, 2
    jmp expect_rise
