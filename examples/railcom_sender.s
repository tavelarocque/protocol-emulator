; railcom_sender: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
start:  set pins, 1             ; the line idle
        pull                    ; channel 1's datagrams, coded
        mov y, osr
        pull
        mov isr, osr
        mov osr, null
idle:   wait 0 pin 3
        wait 1 pin 3            ; a packet to a locomotive has ended
        set x, 18 [2]
dly:    jmp x-- dly [3]
        mov osr, y              ; channel 1: this time's datagram
        set pins, 0 [2]         ; a start bit
        set x, 6
a1:     out pins, 1 [2]
        jmp x-- a1
        out pins, 1 [3]
        set pins, 1 [3]         ; the stop bit
        set pins, 0 [2]
        set x, 6
a2:     out pins, 1 [2]
        jmp x-- a2
        mov pins, osr [3]       ; the 16th bit, not emptying the OSR
        set pins, 1             ; the stop bit
        mov x, isr              ; the other datagram next time
        mov isr, y
        mov y, x
        wait 1 pin 4 timeout    ; addressed to this decoder? if not, idle
        set x, 5 [3]
dly2:   jmp x-- dly2 [3]
        mov osr, null
        out null, 16            ; the OSR empty: autopull takes an answer if there is one
        jmp !osre ans
        set x, 15               ; none: an ACK
        mov osr, x
        set pins, 0 [2]
        set x, 6
k1:     out pins, 1 [2]
        jmp x-- k1
        out pins, 1 [3]
        set pins, 1
        jmp idle
ans:    set page, 1
        jmp w1
.align
w1:     set pins, 0 [2]
        set x, 6
b1:     out pins, 1 [2]
        jmp x-- b1
        out pins, 1 [3]
        set pins, 1 [3]
        set pins, 0 [2]
        set x, 6
b2:     out pins, 1 [2]
        jmp x-- b2
        out pins, 1 [3]         ; the 16th bit: the OSR refills
        set pins, 1 [2]
        jmp !osre w2
        jmp done
w2:     set pins, 0 [2]
        set x, 6
b3:     out pins, 1 [2]
        jmp x-- b3
        out pins, 1 [3]
        set pins, 1 [3]
        set pins, 0 [2]
        set x, 6
b4:     out pins, 1 [2]
        jmp x-- b4
        out pins, 1 [3]
        set pins, 1 [2]
        jmp !osre w3
        jmp done
w3:     set pins, 0 [2]
        set x, 6
b5:     out pins, 1 [2]
        jmp x-- b5
        out pins, 1 [3]
        set pins, 1 [3]
        set pins, 0 [2]
        set x, 6
b6:     out pins, 1 [2]
        jmp x-- b6
        mov pins, osr [3]       ; the last bit, not emptying the OSR
        set pins, 1
done:   set page, 0
        jmp idle
