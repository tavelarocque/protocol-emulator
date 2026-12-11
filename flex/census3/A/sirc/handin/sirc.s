; Sony SIRC infrared transmitter firmware (12-bit, 15-bit, 20-bit)
; Core clock: 10 MHz (100 ns/cycle). clkdiv=50 -> 1 tick = 50 cycles (5 us).
; Carrier: 40 kHz = 250 cycles = 5 ticks (2 ticks high = 100 cycles, 3 ticks low = 150 cycles).
; SIRC unit: 600 us = 6,000 cycles = 120 ticks (24 carrier periods).
; Frame period: 45 ms = 450,000 cycles = 9,000 ticks (75 units).
; P0 driven via side-set (sideset_base=0, sideset_count=1, mode 0=pp).
; Entry point: init (word 72, page 1).

.side_set 1

frame_loop:
    pull side 0                     ; w0  T=0:  len (12, 15, or 20); stalls low when TX empty
    mov y, osr side 0               ; w1  T=1:  Y = len
    pull side 0                     ; w2  T=2:  cmd (bits 6..0)
    mov x, osr side 0               ; w3  T=3:  X = cmd
    in x, 7 side 0                  ; w4  T=4:  ISR[15:9] = cmd[6:0]
    pull side 0                     ; w5  T=5:  addr
    set x, 15 side 0                ; w6  T=6:  compare len against 15
    jmp x!=y fmt_12_20 side 0       ; w7  T=7:  branch if 12-bit or 20-bit

fmt_15:
    mov x, osr side 0               ; w8  T=8:  X = addr (8 bits)
    in x, 8 side 0                  ; w9  T=9:  ISR[15:8]=addr, ISR[7:1]=cmd
    mov osr, isr side 0             ; w10 T=10: OSR = packed 15 bits, count=0
    out null, 1 side 0              ; w11 T=11: align to bit 0, count=1 (15 bits left)
    set x, 16 side 0 [2]            ; w12 T=12..14: lo5 of 80 (41*2 - 2)
    set y, 2 side 0                 ; w13 T=15: hi2 of 80
    jmp setup_rem side 0            ; w14 T=16: -> setup_rem at T=17

fmt_12_20:
    mov x, osr side 0               ; w15 T=8:  X = addr (5 bits)
    in x, 5 side 0                  ; w16 T=9:  ISR[15:11]=addr, ISR[10:4]=cmd
    mov osr, isr side 0             ; w17 T=10: OSR = packed 12 bits, count=0
    out null, 4 side 0              ; w18 T=11: align to bit 0, count=4 (12 bits left)
    set x, 12 side 0                ; w19 T=12: compare len against 12
    jmp x!=y fmt_20 side 0          ; w20 T=13: branch if 20-bit

fmt_12:
    set x, 28 side 0                ; w21 T=14: lo5 of 92 (47*2 - 2)
    set y, 2 side 0                 ; w22 T=15: hi2 of 92
    jmp setup_rem side 0            ; w23 T=16: -> setup_rem at T=17

fmt_20:
    set x, 29 side 0 [1]            ; w24 T=14..15: lo5 of 61 (31*2 - 2 + 1)
    set y, 1 side 0                 ; w25 T=16: hi2 of 61 (bit 0 = has_ext flag)

setup_rem:
    in x, 5 side 0                  ; w26 T=17: ISR[15:11] = lo5
    in y, 2 side 0                  ; w27 T=18: ISR[15:14] = hi2, ISR[13:9] = lo5
    in null, 9 side 0               ; w28 T=19: ISR[6:0] = rem_code
    set x, 3 side 0                 ; w29 T=20: 4 units (X+1) for start burst

; Burst of (X+1) units = 24*(X+1) carrier periods = 120*(X+1) ticks
burst_outer:
    set y, 22 side 1 [1]            ; w30 period 0: 2 ticks high (100 cycles)
    nop side 0 [1]                  ; w31 period 0: 2 ticks low
burst_inner:
    nop side 0                      ; w32 1 tick low (completes 3 ticks low = 150 cycles)
    nop side 1 [1]                  ; w33 periods 1..23: 2 ticks high (100 cycles)
    jmp y-- burst_inner side 0 [1]  ; w34 2 ticks low; loops 22 times
    jmp x-- burst_outer side 0      ; w35 1 tick low (period 23); loops X times

; t=0 immediately after burst_outer finishes
after_burst:
    jmp !osre next_bit_pad side 0   ; w36 t=0:  more bits in OSR -> next_bit_pad
    mov x, isr side 0               ; w37 t=1:  check has_ext (bit 0 of ISR)
    set y, 1 side 0                 ; w38 t=2
    and x, y side 0                 ; w39 t=3
    jmp !x go_done side 0           ; w40 t=4:  bit 0 == 0 -> frame finished

    ; 20-bit extended byte: clear has_ext, pull ext into OSR (8 bits left)
    mov x, isr side 0               ; w41 t=5
    xor x, y side 0                 ; w42 t=6:  clear bit 0 (Y is still 1)
    pull side 0                     ; w43 t=7:  OSR = ext[7:0]
    mov y, osr side 0               ; w44 t=8
    in y, 8 side 0                  ; w45 t=9:  ISR[15:8] = ext[7:0]
    mov osr, isr side 0             ; w46 t=10: count=0
    out null, 8 side 0              ; w47 t=11: OSR[7:0]=ext[7:0], count=8 (8 bits left)
    mov isr, x side 0               ; w48 t=12: restore ISR (has_ext=0)

next_bit:
    out x, 1 side 0                 ; w49 t=13: shift next bit into X
    jmp !x bit_zero side 0          ; w50 t=14: branch on 0-bit

bit_one:
    mov x, isr side 0               ; w51 t=15: subtract 2 half-units from ISR
dec1:
    jmp x-- dec2 side 0             ; w52 t=16
dec2:
    jmp x-- dec3 side 0             ; w53 t=17
dec3:
    mov isr, x side 0               ; w54 t=18
    set x, 1 side 0                 ; w55 t=19: 2-unit burst
    jmp gap_wait side 0             ; w56 t=20: -> gap_wait at t=21

bit_zero:
    set x, 0 side 0 [5]             ; w57 t=15..20: 1-unit burst -> gap_wait at t=21

; Wait remaining 99 ticks of the 1-unit (120-tick) off gap
gap_wait:
    set y, 15 side 0                ; w58 t=21
gap_loop:
    jmp y-- gap_loop side 0 [5]     ; w59 t=22..117 (16 * 6 = 96 ticks)
    jmp burst_outer side 0 [1]      ; w60 t=118..119 -> burst_outer at t=120

next_bit_pad:
    nop side 0 [5]                  ; w61 t=1..6
    jmp next_bit side 0 [5]         ; w62 t=7..12 -> next_bit at t=13

go_done:
    set page, 1 side 0              ; w63 t=5: switch to page 1, fall into frame_done

; Page 1 starts at word 64
frame_done:
    mov x, isr side 0               ; w64 t=6: X = 2*R - 2 -> (2*R - 1) loops of 60 ticks
fd_outer:
    set y, 28 side 0                ; w65 1 tick
fd_inner:
    jmp y-- fd_inner side 0 [1]     ; w66 29 * 2 = 58 ticks
    jmp x-- fd_outer side 0         ; w67 1 tick (60 ticks per iteration)
    ; After loop: elapsed = 7 + (2*R - 1)*60. Need 39 + (2*R - 1)*60 -> 32 more ticks.
    set y, 3 side 0                 ; w68 1 tick
fd_pad:
    jmp y-- fd_pad side 0 [5]       ; w69 4 * 6 = 24 ticks
    set page, 0 side 0              ; w70 1 tick
    jmp frame_loop side 0 [5]       ; w71 6 ticks (total 32) -> frame_loop at 120*R - 21

.page 1
init:
    set x, 24 side 0                ; w72 cycle 0: drive P0 low at cycle 1
init_wait:
    jmp x-- init_wait side 0 [3]    ; w73 25 * 4 = 100 ticks (5,000 cycles)
    set page, 0 side 0              ; w74
    jmp frame_loop side 0           ; w75 -> frame_loop at tick 103 (cycle 5,150)
