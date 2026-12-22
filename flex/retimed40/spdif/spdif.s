; P0 biphase mark input. Page 0 shifts the previous bit after each
; boundary. At +4 enter the polarity path, sample at +9, wait at +11.
; OSR holds B=2, W=1 or M=0. CRC polynomial 1 checks even parity.
h_cont:
        nop [4]
        mov x, pins
        jmp !x h_got1
l_got0:
        wait 0 pin 0
        in null, 1 [1]
        jmp y-- l_cont
        jmp last_l
h_got1:
        wait 1 pin 0
        set x, 1
        in x, 1
        jmp y-- h_cont
        jmp last_h
l_cont:
        nop [4]
        mov x, pins
        jmp !x h_got0
l_got1:
        wait 0 pin 0
        set x, 1
        in x, 1
        jmp y-- l_cont
        jmp last_l
h_got0:
        wait 1 pin 0
        in null, 1 [1]
        jmp y-- h_cont
        jmp last_h

; Preserve the partial second word before accepting parity.
last_h:
        mov y, isr [3]
        mov x, pins
        jmp !x end_h_p1
end_l_p0:
        wait 0 pin 0
        in null, 1 [1]
        set page, 1
        jmp finish
        .page 0
end_h_p1:
        wait 1 pin 0
        set x, 1
        in x, 1
        set page, 1
        jmp finish
        .page 0
last_l:
        mov y, isr [3]
        mov x, pins
        jmp !x end_h_p0
end_l_p1:
        wait 0 pin 0
        set x, 1
        in x, 1
        set page, 1
        jmp finish
        .page 0
end_h_p0:
        wait 1 pin 0
        in null, 1 [1]
        set page, 1
        jmp finish
        .align
finish:
        mov x, crc              ; freeze parity after P
        mov isr, y              ; restore C,U,V and eight high sample bits
        in x, 1
        out x, 4
        in x, 4                 ; shift in preamble flags above parity
        mov x, isr
        mov isr, null
        in x, 16                ; autopush word 2
        mov crc, null
        mov x, pins             ; +14, still in the three-UI pulse
        jmp !x pre_l

; After the first three UI, test at +9 for B and +16 for W versus M.
pre_h:
        wait 0 pin 0
        nop [7]
        mov x, pins
        jmp !x pre_h_wm
        wait 0 pin 0
        set x, 2
        jmp pre_h_set
pre_h_wm:
        nop [4]
        mov x, pins
        jmp !x pre_h_m
        wait 0 pin 0
        set x, 1
pre_h_set:
        mov osr, x
        set y, 26
        wait 1 pin 0 [1]
        set page, 0
        jmp h_cont
        .page 1
pre_h_m:
        wait 1 pin 0
        mov osr, null
        set y, 26
        wait 0 pin 0
        wait 1 pin 0 [1]
        set page, 0
        jmp h_cont
        .page 1
pre_l:
        wait 1 pin 0
        nop [7]
        mov x, pins
        jmp !x pre_l_b
        nop [4]
        mov x, pins
        jmp !x pre_l_w
pre_l_m:
        wait 0 pin 0
        mov osr, null
        set y, 26
        wait 1 pin 0
        wait 0 pin 0 [1]
        set page, 0
        jmp l_cont
        .page 1
pre_l_b:
        wait 1 pin 0
        set x, 2
        jmp pre_l_set
pre_l_w:
        wait 1 pin 0
        set x, 1
pre_l_set:
        mov osr, x
        set y, 26
        wait 0 pin 0 [1]
        set page, 0
        jmp l_cont
        .align
init:
        wait 0 pin 0
        wait 1 pin 0
        mov x, pins
        jmp hunt_mid
hunt:
        wait 1 pin 0 timeout
        mov x, pins [1]
hunt_mid:
        wait 0 pin 0 timeout
        mov x, pins
        jmp hunt

; Timed WAIT from +3 through +16. X saves the starting polarity.
found_3:
        jmp !x found_3_l
found_3_h:
        wait 0 pin 0
        nop [7]
        mov x, pins
        jmp !x init
        wait 0 pin 0
        set x, 2
        mov osr, x
        set y, 26
        mov isr, null
        mov crc, null [3]
        mov x, pins
        jmp !x chk_h_16
        jmp init
chk_h_16:
        nop [4]
        mov x, pins
        jmp !x got_b_h
        jmp init
got_b_h:
        wait 1 pin 0 [1]
        set page, 0
        jmp h_cont
        .page 2
found_3_l:
        wait 1 pin 0
        nop [7]
        mov x, pins
        jmp !x chk_l_p3
        jmp init
chk_l_p3:
        wait 1 pin 0
        set x, 2
        mov osr, x
        set y, 26
        mov isr, null
        mov crc, null [3]
        mov x, pins
        jmp !x init
        nop [4]
        mov x, pins
        jmp !x init
        wait 0 pin 0 [1]
        set page, 0
        jmp l_cont
