; JTAG (IEEE 1149.1) controller, thread 0. clkdiv=5: one tick = 5 cycles,
; one slot = 10 ticks, TCK high for 5 ticks. P0 TCK (side-set), P1 TMS
; (set pins), P2 TDI (out pins), P3 TDO (in pins).
; Registers: X = scan flag / bits left after the current bit, Y = loop count
; of the TMS=1 loop (A) and TMS=0 loop (B), OSR = TX word, ISR = TDO bits.
; Tick comments: R = tick of the current pulse's rise.
.side_set 1
start:  set y, 31     side 0 [7]   ; TCK low at once; wait until slot 0
w1:     jmp y-- w1    side 0 [7]
        set y, 14     side 0
w2:     jmp y-- w2    side 0 [7]
        jmp D         side 0
; A: pulses with TMS 1, Y+1 of them; then TMS 0 and on to B
A:      jmp y-- A1    side 1 [4]   ; R: rise
        set pins, 0   side 0       ; R+5: fall, TMS 0
        jmp !x Ab1    side 0 [1]   ; R+6: no scan pending -> one B pulse
        set y, 1      side 0 [1]   ; R+8: scan pending -> two B pulses
; B: pulses with TMS 0, Y+1 of them; then the scan, or the next command
B:      jmp y-- B1    side 1 [4]   ; R: rise
        jmp x-- S4    side 0       ; R+5: fall; X = n -> scan with X = n-1
; D: fetch and decode the next command, at R+6; its first rise is at R+20
D:      pull          side 0       ; R+6 (stalls with TCK low at the end)
        set pins, 1   side 0       ; R+7: TMS 1 for reset, IR, DR
        out x, 12     side 0       ; R+8: X = n or m (0 for reset)
        out y, 1      side 0       ; R+9: bit 12
        jmp !y Q0     side 0       ; R+10
        out y, 1      side 0       ; R+11: bit 13 (reset 0, DR 1)
        jmp y-- DRp   side 0       ; R+12: DR -> Y = 0
        set y, 4      side 0 [5]   ; R+13: reset, five TMS 1 pulses
        jmp A         side 0       ; R+19
Q0:     out y, 1      side 0       ; R+11: bit 13 (IR 1, idle 0)
        jmp !y IDL    side 0       ; R+12
DRp:    pull          side 0 [5]   ; R+13: data word (IR: Y = 1, DR: Y = 0)
        jmp A         side 0       ; R+19
IDL:    set pins, 0   side 0       ; R+13: TMS 0
        mov y, x      side 0       ; R+14
        set x, 0      side 0 [3]   ; R+15
        jmp y-- B     side 0       ; R+19: Y = m-1
Ab1:    set y, 0      side 0       ; R+8
        jmp B         side 0       ; R+9
B1:     jmp B         side 0 [4]   ; R+5
; S: shift pulses. TMS and TDI for the bit are already set.
T1:     set pins, 1   side 0       ; R+9: next bit is the last, TMS 1
S:      in pins, 1    side 1       ; R: rise, sample TDO
        jmp x-- S2    side 1       ; R+1: more bits after this one?
        push          side 1       ; R+2: last bit: hand the bits over
        set x, 0      side 1       ; R+3
        set y, 0      side 1       ; R+4: then TMS 1 (Update), TMS 0 (Idle)
A1:     jmp A         side 0 [4]   ; R+5
S2:     jmp !isrf nf  side 1 [1]   ; R+2
        push          side 1       ; R+4: 16 bits in: push
        pull          side 0       ; R+5: and take the second data word
S4:     out pins, 1   side 0       ; R+6: TDI for the next bit
        jmp !x T1     side 0 [1]   ; R+7
        jmp S         side 0       ; R+9
nf:     nop           side 1       ; R+4
        jmp S4        side 0       ; R+5
