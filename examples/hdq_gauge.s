; hdq_gauge: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; A fuel gauge on HDQ ([hdq_host] describes the wire), [hdq_gauge],
; thread 1, P1, open-drain. Its registers (128 bytes, addresses 0x00 to
; 0x7F) are kept by its driver, not on the chip: a thread holds four
; 16-bit registers, and HDQ gives a gauge 320 us to answer, which a
; driver can meet with a word ready in its FIFO. So the gauge asks early:
; once a command's seven address bits are in, and while its R/W bit is
; still to come, it gives the driver the address, and the driver gives
; back that register, the address in bits 7-0 as a tag and the value in
; bits 15-8. If the R/W bit says read, the gauge answers 300 us after
; that bit's fall with the value, if the reply has come by 250 us and
; its tag is this command's; otherwise it does not answer at all, which
; a host takes as a timeout. For a write it reads the data byte and gives
; the driver the command byte and the data, and the driver stores it.
;
; A thread cannot wait on its TX FIFO with a timeout, but with autopull
; an OUT that empties the OSR takes a word only if one is there: so
; [mov osr, null] then [out null, 16] then [jmp !osre] looks for the
; reply without stopping. Every reply that does not reach a read (the
; reply to a write's address, or one that came too late) is thrown away
; after the next break or write, two at most, the same way.
;
; It reads each bit 65 us after its fall, as the host does, and a line
; held low 170 us after a fall is a break, whatever came before:
; [wait 1 pin 1 timeout] goes to [hdq_gauge_brk]. It answers only TI's
; HDQ8 commands (an address byte, one byte of data), and it does not
; look at the line while it answers. Times in the comments, s+n, are n
; ticks after the tick it saw the fall in, which is a tick after the
; host made it.
;
; Pins: P1 = HDQ, open-drain, read on P1. Config: [hdq_gauge_config]:
; out_base 1, set_base 1, in_base 1; threshold 16; least significant bit
; first both ways; autopull; timeout 15 ticks to [hdq_gauge_brk]; CLKDIV
; as the host's.
;
; Gauge protocol ([hdq_gauge_reply]):
;   RX : the address of every command, bits 6-0, as soon as it is in;
;        and for each write, the command byte in bits 7-0 (bit 7 set)
;        and the data in bits 15-8.
;   TX : for each address, the reply: the address in bits 7-0, the
;        register in bits 15-8, within about 300 us.
brk:    set y, 1                ; the timeout vector, a break: two replies
dr:     mov osr, null           ; that came too late, if any, thrown away
        out null, 16            ; (the OSR emptied takes a word if one waits)
        jmp y-- dr
        wait 1 pin 1            ; the end of the break
cmd:    mov isr, null
        set y, 6                ; seven address bits
ab:     wait 0 pin 1            ; s: each bit's fall
        nop [10]                ; s+1..s+11
        in pins, 1              ; s+12: 65 us after it: high for a 1
        nop [3]                 ; s+13..s+16
        wait 1 pin 1 timeout    ; s+17: still low at s+32 (170 us): a break
        jmp y-- ab
        in null, 9              ; the address, in bits 6-0
        mov y, isr              ; Y: the address, the reply's tag
        push                    ; to the driver, which replies with the register
        in y, 7                 ; the command byte again, from the address
        wait 0 pin 1            ; s: the R/W bit
        nop [10]                ; s+1..s+11
        in pins, 1              ; s+12
        mov x, pins             ; s+13
        mov osr, y              ; s+14: the tag kept aside
        set y, 2                ; s+15
        and x, y                ; s+16: P1
        mov y, osr              ; s+17
        jmp !x read             ; s+18: low: a read
        set x, 7                ; a write: eight bits of data
db:     wait 0 pin 1            ; s
        nop [10]
        in pins, 1              ; s+12
        nop [3]
        wait 1 pin 1 timeout    ; s+17
        jmp x-- db
        push                    ; the data in bits 15-8, the command in 7-0
        jmp brk                 ; and the reply to its address thrown away
read:   nop [9]                 ; s+19..s+28
        wait 1 pin 1 timeout    ; s+29: the R/W bit is over; still low: a break
        set x, 3                ; s+30: four looks
poll:   mov osr, null           ; s+31+5i
        out null, 16            ; s+32+5i: autopull takes the reply if it is there
        jmp !osre got           ; s+33+5i
        jmp x-- poll [1]
        jmp cmd                 ; no reply by 250 us: no answer
got:    mov isr, x              ; s+34+5i: the count kept
        out x, 8                ; the reply's tag
        jmp x!=y cmd            ; another command's: no answer
        mov x, isr
wt:     jmp x-- wt [4]          ; s+38+5i..s+57: the looks not taken
        set y, 7                ; s+58
sb:     set pins, 0 [7]         ; s+59: 300 us after the R/W bit's fall
        out pins, 1 [14]        ; 8..22: a 1 lets go at 40 us
        set pins, 1 [15]        ; 23..38: a 0 at 115 us
        jmp y-- sb [2]          ; 39..41: cells of 210 us
        jmp cmd
