; RC-6 mode 0 infrared receiver firmware (1 MHz core clock)
; Pin P0: active-low demodulated IR input (mark = 0, space = 1)
; Config: in_msb_first=1,threshold=16,timeout=645,timeout_vector=27

frame_start:
        set y, 3                ; 0: 4 header marks (leader, start, mb2, mb1)
hdr:    wait 0 pin 0            ; 1: mark start
        wait 1 pin 0            ; 2: mark end
        jmp y-- hdr             ; 3
        set y, 0                ; 4: Y=0 marks trailer bit
        set x, 0                ; 5: mb0 is always 0
        wait 0 pin 0            ; 6: falling edge at 15T (middle of mb0)
        jmp state_0 [3]         ; 7: align to 4-cycle entry delay of state_0

next_bit:
        jmp !x state_0          ; 8
state_1:
        wait 0 pin 0 timeout    ; 9: cutoff 650 (or 1095 after trailer)
        wait 1 pin 0            ; 10: middle edge of next bit (1)
        jmp got_bit             ; 11

state_0:
        nop [15]                ; 12: +16 cycles
        nop [11]                ; 13: +12 cycles (total +28)
        wait 1 pin 0 timeout    ; 14: cutoff 678 (or 1123 after trailer)
        wait 0 pin 0 [1]        ; 15: middle edge of next bit (0), +1 cycle to match jmp

got_bit:
        in x, 1                 ; 16: shift bit into ISR (MSB first)
        jmp y-- next_bit        ; 17: Y>0 -> decode next data bit
        jmp !isrf is_trailer    ; 18: Y==0 and ISR count < 16 -> trailer bit
        push                    ; 19: Y==0 and ISR count == 16 -> push addr+cmd
        wait 1 pin 0            ; 20: wait for frame end if cmd0 was 0
        jmp frame_start         ; 21

is_trailer:
        push                    ; 22: push trailer bit (word 1)
        set y, 26               ; 23: delay 445 cycles for double-width trailer
tdly:   jmp y-- tdly [15]       ; 24: 27 * 16 = 432 cycles
        set y, 15 [8]           ; 25: 9 cycles; 16 data bits to follow (Y=15..0)
        jmp next_bit            ; 26

timeout_vec:
        jmp !x flip_to_1        ; 27: timed out waiting -> bit flipped
        set x, 0                ; 28: was 1 -> next bit is 0
        wait 0 pin 0            ; 29: middle edge of next bit (0)
        jmp got_bit             ; 30
flip_to_1:
        set x, 1                ; 31: was 0 -> next bit is 1
        wait 1 pin 0            ; 32: middle edge of next bit (1)
        jmp got_bit             ; 33
