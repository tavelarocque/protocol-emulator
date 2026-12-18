; Sony SIRC infrared receiver firmware (12, 15, and 20 bits) for thread 0
; Core clock: 1 MHz (1 cycle = 1 us). Input on P0 (active-low bursts).
; Required config: -config timeout=868,timeout_vector=34

frame_start:
        wait 0 pin 0            ; 0: wait for start burst falling edge
        wait 1 pin 0            ; 1: wait for start burst rising edge
        mov isr, null           ; 2: clear ISR for command bits
        set y, 20               ; 3: countdown of remaining bits (max 20)

next_bit:
        set x, 1                ; 4: X=1 means timeout on space -> end of frame
        wait 0 pin 0 timeout    ; 5: wait for next bit falling edge (<=760 us)
        set x, 0                ; 6: X=0 means timeout on burst -> bit is 1
        wait 1 pin 0 timeout    ; 7: wait for rising edge (<=760 us for 0, >=980 us for 1)
        in null, 1              ; 8: burst ended early -> bit is 0, shift 0 into ISR

got_bit:
        jmp y-- check_y         ; 9: decrement bit countdown Y
check_y:
        set x, 13               ; 10: 20 - 7 = 13 -> finished 7 command bits?
        jmp x!=y not_cmd        ; 11: if not bit 6, check if done
        in null, 9              ; 12: right-justify 7 command bits into ISR[6:0]
        mov osr, isr            ; 13: save 0x0000 | cmd[6:0] in OSR
        mov isr, null           ; 14: clear ISR for address / extended bits
        jmp next_bit            ; 15: continue receiving data bits

not_cmd:
        jmp !y done_20          ; 16: Y==0 -> all 20 bits received
        jmp next_bit            ; 17: otherwise wait for next bit

done_20:
        ; ISR holds {ext[7:0], addr[4:0], 3'b0}
        mov y, isr              ; 18: save raw 13 bits in Y
        mov isr, null           ; 19: clear ISR to assemble Word 1
        mov x, osr              ; 20: X = 0x0000 | cmd[6:0]
        in x, 8                 ; 21: ISR = {0, cmd[6:0], 8'b0}
        set x, 20               ; 22: frame length = 20
        in x, 8                 ; 23: ISR = {20, 0, cmd[6:0]}
        push                    ; 24: push Word 1 (and clear ISR)
        ; Repack Y ({ext[7:0], addr[4:0], 3'b0}) into {ext[7:0], 3'b0, addr[4:0]}
        mov osr, y              ; 25: load raw 13 bits into OSR
        out null, 3             ; 26: discard low 3 zero bits
        out x, 5                ; 27: X = addr[4:0]
        in x, 5                 ; 28: ISR = {addr[4:0], 11'b0}
        in null, 3              ; 29: ISR = {3'b0, addr[4:0], 8'b0}
        out x, 8                ; 30: X = ext[7:0]
        in x, 8                 ; 31: ISR = {ext[7:0], 3'b0, addr[4:0]}
        push                    ; 32: push Word 2
        jmp frame_start         ; 33: wait for next frame

timeout_handler:
        jmp !x bit_is_one       ; 34: X==0 -> burst timed out -> bit is 1
        ; X==1 -> space timed out -> end of 12-bit (Y==8) or 15-bit (Y==5) frame
        set x, 8                ; 35: check if 12 bits received (20 - 12 = 8)
        jmp x!=y eof_15         ; 36: if Y!=8, must be 15-bit frame (Y==5)
        ; 12-bit frame: ISR holds {addr[4:0], 11'b0}
        in null, 11             ; 37: right-justify addr[4:0] into ISR[4:0]
        mov y, isr              ; 38: Y = Word 2 (0x0000 | addr[4:0])
        mov isr, null           ; 39: clear ISR to assemble Word 1
        mov x, osr              ; 40: X = 0x0000 | cmd[6:0]
        in x, 8                 ; 41: ISR = {0, cmd[6:0], 8'b0}
        set x, 12               ; 42: frame length = 12
        jmp finish_push         ; 43: finish Word 1 and push both words

eof_15:
        ; 15-bit frame: ISR holds {addr[7:0], 8'b0}
        in null, 8              ; 44: right-justify addr[7:0] into ISR[7:0]
        mov y, isr              ; 45: Y = Word 2 (0x0000 | addr[7:0])
        mov isr, null           ; 46: clear ISR to assemble Word 1
        mov x, osr              ; 47: X = 0x0000 | cmd[6:0]
        in x, 8                 ; 48: ISR = {0, cmd[6:0], 8'b0}
        set x, 15               ; 49: frame length = 15

finish_push:
        in x, 8                 ; 50: ISR = {len[7:0], 0, cmd[6:0]}
        push                    ; 51: push Word 1 (and clear ISR)
        in y, 16                ; 52: load Word 2 into ISR (count = 16)
        push                    ; 53: push Word 2
        jmp frame_start         ; 54: wait for next frame

bit_is_one:
        set x, 1                ; 55: bit value = 1
        in x, 1                 ; 56: shift 1 into ISR
        wait 1 pin 0            ; 57: wait for end of 1-bit burst
        jmp got_bit             ; 58: rejoin main bit loop
