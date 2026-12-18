; SAE J1850 VPW receiver firmware for thread 0
; Run args: -config in_msb_first=1,out_msb_first=1,threshold=9,crc_poly=0xB8,crc_init=0xFF,timeout=929,timeout_vector=2

        set page, 1           ; 0: startup -> jump to find_idle in page 1
        jmp find_idle         ; 1:

        .page 0
timeout_handler:              ; 2: timeout_vector=2 (always entered with PAGE=0)
        jmp !x passive_long   ; 2: X==0 -> wait_p_short timed out
        jmp x-- th_check      ; 3: X==1 (now 0) or X==2 (now 1)
th_check:
        jmp !x active_long    ; 4: X was 1 -> wait_a_short timed out
        set page, 1           ; 5: X was 2 -> wait_p_long timed out (EOD)
        jmp frame_end         ; 6:

        .page 0
wait_sof:
        mov crc, null         ; 7: reset CRC register to crc_init (0xFF)
        set y, 0              ; 8: no previous byte buffered yet
        mov isr, null         ; 9: clear ISR
        set x, 1              ; 10:
        in x, 1               ; 11: seed ISR with sentinel bit 1 (count=1)
        set x, 0              ; 12: X=0 for wait_p_short
        wait 1 pin 0          ; 13: wait for SOF rising edge
        wait 0 pin 0          ; 14: wait for SOF falling edge (t_e)
        nop [15]              ; 15: t_e+1 .. t_e+16
        nop [15]              ; 16: t_e+17 .. t_e+32
        nop                   ; 17: t_e+33 (falls into wait_p_short at t_e+34)

wait_p_short:
        wait 1 pin 0 timeout  ; 18: t_e+34 (X=0)
        in null, 1 [15]       ; 19: passive short -> bit 0 (t_e+1 .. t_e+16)
        nop [15]              ; 20: t_e+17 .. t_e+32
        set x, 1              ; 21: t_e+33 (X=1 for wait_a_short)

wait_a_short:
        wait 0 pin 0 timeout  ; 22: t_e+34 (X=1)
        in x, 1               ; 23: active short -> bit 1 (t_e+1)
        jmp after_active      ; 24: t_e+2

passive_long:
        set x, 2              ; 25: X=2 for wait_p_long (t_e+965)
        wait 1 pin 0 timeout  ; 26: t_e+966 (catches long passive, or times out at EOD)
        set x, 1 [15]         ; 27: passive long -> bit 1 (t_e+1 .. t_e+16)
        in x, 1 [15]          ; 28: t_e+17 .. t_e+32
        jmp wait_a_short      ; 29: t_e+33 (X is already 1; wait_a_short at t_e+34)

active_long:
        wait 0 pin 0          ; 30: t_e+967 (catches long active)
        in null, 1 [1]        ; 31: active long -> bit 0 (t_e+1 .. t_e+2)

after_active:
        jmp !isrf mid_byte_p  ; 32: t_e+3 (if < 8 bits received, continue byte)

byte_done:
        mov x, isr            ; 33: t_e+4: save 0x01BB in X
        in null, 8            ; 34: t_e+5: ISR = 0xBB00
        mov osr, isr          ; 35: t_e+6: OSR = 0xBB00
        jmp !y byte_no_push   ; 36: t_e+7: skip push after byte 0
        mov isr, null         ; 37: t_e+8:
        in y, 8               ; 38: t_e+9: ISR = 0x00PP
        push                  ; 39: t_e+10: push previous byte
byte_crc_prep:
        mov y, x              ; 40: t_e+11: Y = 0x01BB (buffer current byte)
        set x, 7              ; 41: t_e+12: 8 bits to feed into CRC
crc_loop:
        out null, 1           ; 42: t_e+13,15,...,27
        jmp x-- crc_loop      ; 43: t_e+14,16,...,28
        mov isr, null         ; 44: t_e+29: clear ISR for next byte
        set x, 1              ; 45: t_e+30:
        in x, 1               ; 46: t_e+31: seed ISR with sentinel bit 1
        set x, 0              ; 47: t_e+32: X=0 for wait_p_short
        jmp wait_p_short      ; 48: t_e+33 (wait_p_short at t_e+34)

byte_no_push:
        nop [1]               ; 49: t_e+8 .. t_e+9
        jmp byte_crc_prep     ; 50: t_e+10 (byte_crc_prep at t_e+11)

mid_byte_p:
        nop [15]              ; 51: t_e+4 .. t_e+19
        set x, 0 [12]         ; 52: t_e+20 .. t_e+32
        jmp wait_p_short      ; 53: t_e+33 (wait_p_short at t_e+34)

        .align                ; pad page 0 (54..63) to page 1 (address 64)

; --- Page 1: startup idle detection and end-of-frame handling ---
find_idle:
        wait 0 pin 0          ; 64: wait for passive line
        set y, 31             ; 65: 32 outer iterations * 66 cycles = 2112 cycles
idle_loop:
        mov isr, null         ; 66: (1)
        in pins, 1            ; 67: (1) read P0
        mov x, isr            ; 68: (1)
        jmp !x idle_ok        ; 69: (1) still passive?
        jmp find_idle         ; 70: saw active -> restart
idle_ok:
        set x, 14 [15]        ; 71: (16)
idle_dly:
        jmp x-- idle_dly [2]  ; 72: (15 * 3 = 45)
        jmp y-- idle_loop     ; 73: (1)
        set page, 0           ; 74: line idle for >= 2112 cycles -> ready for SOF
        jmp wait_sof          ; 75:

        .page 1
frame_end:
        mov x, crc            ; 76: X = CRC residue (0x0023 if valid)
        mov isr, null         ; 77:
        set y, 2              ; 78:
        in y, 4               ; 79: ISR = 0x0002
        set y, 3              ; 80:
        in y, 4               ; 81: ISR = 0x0023
        mov y, isr            ; 82: Y = 0x0023
        mov isr, null         ; 83:
        jmp x!=y crc_bad      ; 84:
        set x, 0              ; 85: valid CRC -> 0x0100
        jmp end_build         ; 86:
crc_bad:
        set x, 1              ; 87: invalid CRC -> 0x0101
end_build:
        set y, 1              ; 88:
        in y, 1               ; 89: ISR = 0x0001 (count=1)
        in null, 7            ; 90: ISR = 0x0080 (count=8)
        in x, 1               ; 91: ISR = 0x0100 or 0x0101 (count=9)
        push                  ; 92: push end word
        set page, 0           ; 93: return to page 0 (line already idle > 163 us)
        jmp wait_sof          ; 94:
