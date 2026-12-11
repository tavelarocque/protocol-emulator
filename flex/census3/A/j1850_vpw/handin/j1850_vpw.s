; SAE J1850 VPW 10.4 kbit/s transmitter
; Core clock: 10 MHz, clkdiv = 10 -> 1 tick = 1 us (10 cycles)
; Pin P0: push-pull bus (1 = active, 0 = passive), idles passive (0)

end_frame:
start:
        set pins, 0              ; drive passive (cycle 1 at reset; end of frame)
        set x, 31                ; startup / IFS wait: 483 ticks = 483 us (4830 cycles)
ifs_lp:
        jmp x-- ifs_lp [14]      ; 32 * 15 = 480 ticks
        pull                     ; fetch first byte of frame (stalls with P0=0 when idle)

sof:
        set pins, 1              ; start SOF (active, 200 ticks = 200 us = 2000 cycles)
        mov crc, null            ; reset CRC register to crc_init (0xFF)
        out null, 7              ; discard bits 15..9
        out y, 1 [3]             ; Y = end-of-frame flag (bit 8); OSR count = 8
        set x, 11                ; 12 * 16 = 192 ticks; total SOF = 200 ticks
sof_lp:
        jmp x-- sof_lp [15]

pair_loop:
        ; Passive bit (k even: 0 -> short 64 us, 1 -> long 128 us)
        set pins, 0              ; t = 0
        out x, 1                 ; t = 1: X = bit
        in x, 1                  ; t = 2: feed bit to CRC
        jmp !x pass_short        ; t = 3: if bit == 0, jump to pass_short (t = 4)
        set x, 3 [3]             ; bit == 1: add 64 ticks (4 + 4*15 = 64)
p_long:
        jmp x-- p_long [14]      ; arrives at pass_short at t = 68
pass_short:
        set x, 3 [3]             ; 4 + 4*14 = 60 ticks (total 64 or 128)
p_sh:
        jmp x-- p_sh [13]

        ; Active bit (k odd: 1 -> short 64 us, 0 -> long 128 us)
active_bit:
        set pins, 1              ; t = 0
        out x, 1                 ; t = 1: X = bit
        in x, 1                  ; t = 2: feed bit to CRC
        jmp !x act_long          ; t = 3: if bit == 0, long
        jmp act_dispatch         ; t = 4 -> 5 (short)
act_long:
        set x, 3                 ; add 65 ticks (1 + 4*16 = 65 -> t = 69)
a_long:
        jmp x-- a_long [15]

act_dispatch:
        ; Arrives at t = 5 (short) or t = 69 (long); 59 ticks to next set pins, 0
        jmp !osre same_byte      ; t = 1: more bits in current byte
        jmp !y fetch_next_byte   ; t = 2: Y == 0 -> more host bytes in frame
        jmp y-- not_zero         ; t = 3: Y != 0 -> decrement Y (1->0, 0xFFFF->0xFFFE)
not_zero:
        jmp !y build_crc         ; t = 4: was Y == 1 -> prepare CRC byte
        ; Was Y == 0xFFFF: CRC byte finished, delay 55 ticks to end_frame
        set x, 2 [8]             ; 9 ticks (t = 4..13)
p4_lp:
        jmp x-- p4_lp [14]       ; 45 ticks (t = 13..58)
        jmp end_frame            ; 1 tick (t = 58..59)

same_byte:
        ; Arrives at t = 1; 58 ticks to pair_loop
        set x, 2 [11]            ; 12 ticks (t = 1..13)
p1_lp:
        jmp x-- p1_lp [14]       ; 45 ticks (t = 13..58)
        jmp pair_loop            ; 1 tick (t = 58..59)

fetch_next_byte:
        ; Arrives at t = 2; 57 ticks to pair_loop
        pull                     ; 1 tick (t = 2..3)
        out null, 7              ; 1 tick (t = 3..4)
        out y, 1 [7]             ; 8 ticks (t = 4..12)
        set x, 2                 ; 1 tick (t = 12..13)
p2_lp:
        jmp x-- p2_lp [14]       ; 45 ticks (t = 13..58)
        jmp pair_loop            ; 1 tick (t = 58..59)

build_crc:
        ; Arrives at t = 4; 55 ticks to pair_loop
        mov osr, crc             ; 1 tick (t = 4..5): OSR = 0xFF<rev_crc>, freezes CRC
        out null, 8              ; 1 tick (t = 5..6): OSR = <rev_crc>00
        set y, 7                 ; 1 tick (t = 6..7): 8 bits to reverse
rev_lp:
        out x, 1                 ; 8 * 3 = 24 ticks (t = 7..31); leaves Y = 0xFFFF
        in x, 1
        jmp y-- rev_lp
        in null, 8               ; 1 tick (t = 31..32): ISR = 0x00<crc>
        mov osr, isr             ; 1 tick (t = 32..33): OSR = 0x00<crc>, count = 0
        out null, 8 [9]          ; 10 ticks (t = 33..43): OSR = <crc>00, count = 8
        jmp pair_loop [15]       ; 16 ticks (t = 43..59)
