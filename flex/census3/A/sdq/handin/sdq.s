; TI SDQ controller firmware for BQ2022A (thread 0)
; Clock: 10 MHz (100 ns/cycle), clkdiv=10 (1 tick = 10 cycles = 1 us)
; Pin 0: SDQ open-drain (set_base=0, set_count=1, in_base=0)
; Pins 1..7: push-pull scratch register (out_base=1, out_count=7)
; Hardware CRC: crc_poly=0x8c, crc_init=0, crc_invert=0, crc_in=1

; === PAGE 0: main loop, reset pulse, presence detect, dispatch ===
main:
    pull                    ; tick 0: fetch host command word (stalls when idle)
    out pins, 7             ; tick 1: P1..P7 = address A (0 for READ ROM)
    out null, 1             ; tick 2: discard bit 7
    out y, 8                ; tick 3: Y = 1 (READ ROM) or 2 (READ MEMORY)
    set x, 11        [3]    ; ticks 4..7 (4 ticks)
pre_d:
    jmp x-- pre_d    [15]   ; ticks 8..199 (12 * 16 = 192 ticks)

    ; Reset low pulse: falls at tick 200, rises at tick 700 (500 ticks = 500 us)
    set pins, 0      [2]    ; ticks 200..202 (3 ticks): P0 falls
    set x, 30               ; tick 203 (1 tick)
rst_d:
    jmp x-- rst_d    [15]   ; ticks 204..699 (31 * 16 = 496 ticks)

    ; Release P0 at tick 700, wait 80 ticks (80 us), sample presence at tick 781
    set pins, 1      [15]   ; ticks 700..715 (16 ticks): P0 rises
    set x, 2         [15]   ; ticks 716..731 (16 ticks)
pres_w:
    jmp x-- pres_w   [15]   ; ticks 732..779 (3 * 16 = 48 ticks)

    mov isr, null           ; tick 780
    in pins, 1              ; tick 781: sample P0 (0 = present, 1 = no device)
    mov x, isr              ; tick 782: X = 0 if present, 0x8000 if no device
    jmp !x dev_present      ; tick 783

    ; No device answered: push status 0x8004, finish 500-tick post-reset gap
    mov isr, null           ; tick 784
    set x, 4                ; tick 785
    in x, 15                ; tick 786
    set x, 1                ; tick 787
    in x, 1                 ; tick 788
    push                    ; tick 789: push 0x8004
    set x, 24        [8]    ; ticks 790..798 (9 ticks)
nod_d:
    jmp x-- nod_d    [15]   ; ticks 799..1198 (25 * 16 = 400 ticks)
    jmp main                ; tick 1199 -> main at tick 1200

dev_present:
    jmp y-- dp_dec          ; tick 784: Y becomes 0 (ROM) or 1 (MEM)
dp_dec:
    jmp !y go_rom           ; tick 785

    ; READ MEMORY: load 0xCC into OSR, Y = 3 (4 bytes to write: CC, F0, A, 00)
    set x, 12               ; tick 786
    in x, 4                 ; tick 787
    in x, 4                 ; tick 788
    mov osr, isr            ; tick 789
    out null, 8             ; tick 790
    mov osr, osr            ; tick 791: reset osr_count = 0
    set y, 3                ; tick 792
    set x, 24        [4]    ; ticks 793..797 (5 ticks)
mem_w:
    jmp x-- mem_w    [15]   ; ticks 798..1197 (25 * 16 = 400 ticks)
    set page, 2             ; tick 1198
    jmp mem_wr_start        ; tick 1199 -> mem_wr_start at tick 1200

.page 0
go_rom:
    ; READ ROM: load 0x33 into OSR
    set x, 3                ; tick 786
    in x, 4                 ; tick 787
    in x, 4                 ; tick 788
    mov osr, isr            ; tick 789
    out null, 8             ; tick 790
    mov osr, osr            ; tick 791: reset osr_count = 0
    set x, 24        [5]    ; ticks 792..797 (6 ticks)
rom_w:
    jmp x-- rom_w    [15]   ; ticks 798..1197 (25 * 16 = 400 ticks)
    set page, 1             ; tick 1198
    jmp rom_start           ; tick 1199 -> rom_start at tick 1200

; === PAGE 1: READ ROM (write 0x33, read 7 data bytes + 1 CRC byte) ===
.align
rom_start:
rom_wr_bit:
    set pins, 0             ; tick 0: P0 falls
    out x, 1                ; tick 1
    in x, 1                 ; tick 2
    jmp !x rom_wr_zero      ; tick 3
    set pins, 1      [15]   ; ticks 4..19: P0 rises (40-cycle write-1 pulse)
    set x, 1         [8]    ; ticks 20..28 (9 ticks)
rom_wr1_d:
    jmp x-- rom_wr1_d [15]  ; ticks 29..60 (32 ticks)
    jmp rom_wr_end          ; tick 61
rom_wr_zero:
    set x, 2         [8]    ; ticks 4..12 (9 ticks)
rom_wr0_d:
    jmp x-- rom_wr0_d [15]  ; ticks 13..60 (48 ticks)
    set pins, 1             ; tick 61: P0 rises (610-cycle write-0 pulse)
rom_wr_end:
    jmp !osre rom_wr_next   ; tick 62
    mov crc, null           ; tick 63: reset CRC to 0 for ROM bytes
    mov isr, null           ; tick 64: clear ISR
    set y, 6         [10]   ; ticks 65..75 (11 ticks): 7 data bytes

rom_rd_data:
    set pins, 0      [3]    ; ticks 0..3: P0 falls (40-cycle read strobe)
    set pins, 1      [15]   ; ticks 4..19: P0 rises
    in pins, 1              ; tick 20: sample P0 and update CRC
    jmp !isrf rom_rd_next   ; tick 21
    push                    ; tick 22: push data byte, clear ISR
    jmp y-- rom_rd_next_b   ; tick 23
    set x, 2         [3]    ; ticks 24..27 (4 ticks)
rom_mid_d:
    jmp x-- rom_mid_d [15]  ; ticks 28..75 (48 ticks)

rom_rd_crc:
    set pins, 0      [3]    ; ticks 0..3
    set pins, 1      [15]   ; ticks 4..19
    in pins, 1              ; tick 20
    jmp !isrf rom_crc_next  ; tick 21
    mov x, crc              ; tick 22: 0 if CRC valid
    jmp !x rom_crc_ok       ; tick 23
    set x, 1                ; tick 24
    jmp rom_push_st         ; tick 25
rom_crc_ok:
    nop              [1]    ; ticks 24..25
rom_push_st:
    mov isr, null           ; tick 26
    in x, 15                ; tick 27
    set x, 1                ; tick 28
    in x, 1                 ; tick 29
    push                    ; tick 30: push 0x8000 or 0x8001
    set x, 1         [10]   ; ticks 31..41 (11 ticks)
rom_end_d:
    jmp x-- rom_end_d [15]  ; ticks 42..73 (32 ticks)
    set page, 0             ; tick 74
    jmp main                ; tick 75 -> main at tick 76

.page 1
rom_wr_next:
    jmp rom_wr_bit   [12]   ; ticks 63..75 -> tick 76
rom_rd_next:
    nop              [1]    ; ticks 22..23
rom_rd_next_b:
    set x, 2         [2]    ; ticks 24..26
rom_rd_d:
    jmp x-- rom_rd_d [15]   ; ticks 27..74
    jmp rom_rd_data         ; tick 75 -> tick 76
rom_crc_next:
    set x, 2         [4]    ; ticks 22..26
rom_crc_d:
    jmp x-- rom_crc_d [15]  ; ticks 27..74
    jmp rom_rd_crc          ; tick 75 -> tick 76

; === PAGE 2: READ MEMORY write phase (CC, F0, A, 00) ===
.align
mem_wr_start:
mem_wr_bit:
    set pins, 0             ; tick 0
    out x, 1                ; tick 1
    in x, 1                 ; tick 2: feed bit to CRC
    jmp !x mem_wr_zero      ; tick 3
    set pins, 1      [15]   ; ticks 4..19
    set x, 1         [8]    ; ticks 20..28
mem_wr1_d:
    jmp x-- mem_wr1_d [15]  ; ticks 29..60
    jmp mem_wr_end          ; tick 61
mem_wr_zero:
    set x, 2         [8]    ; ticks 4..12
mem_wr0_d:
    jmp x-- mem_wr0_d [15]  ; ticks 13..60
    set pins, 1             ; tick 61
mem_wr_end:
    jmp !osre mem_wr_next   ; tick 62
    jmp !y mem_wr_done      ; tick 63: Y=0 means 00h finished
    set x, 3                ; tick 64
    jmp x!=y mem_not_y3     ; tick 65
    ; Y == 3: CC done -> load 0xF0, reset CRC, Y becomes 2
    in null, 4              ; tick 66
    set x, 15               ; tick 67
    in x, 4                 ; tick 68
    mov osr, isr            ; tick 69
    out null, 8             ; tick 70
    mov osr, osr            ; tick 71
    mov crc, null           ; tick 72: start cmd CRC before F0h
    jmp y-- mem_wr_bit [2]  ; ticks 73..75 -> tick 76
mem_not_y3:
    set x, 2                ; tick 66
    jmp x!=y mem_load_00    ; tick 67
    ; Y == 2: F0 done -> load A from P1..P7 (no `in`), Y becomes 1
    mov osr, pins           ; tick 68
    out null, 1             ; tick 69
    mov osr, osr            ; tick 70
    jmp y-- mem_wr_bit [4]  ; ticks 71..75 -> tick 76
mem_load_00:
    ; Y == 1: A done -> load 0x00, Y becomes 0
    mov osr, null           ; tick 68
    jmp y-- mem_wr_bit [6]  ; ticks 69..75 -> tick 76
mem_wr_next:
    jmp mem_wr_bit   [12]   ; ticks 63..75 -> tick 76
mem_wr_done:
    mov isr, null           ; tick 64: clear ISR, keep CRC active
    set page, 3             ; tick 65
    jmp mem_rd_cmd_crc [9]  ; ticks 66..75 -> tick 76

; === PAGE 3: READ MEMORY read phase (cmd CRC, memory bytes, mem CRC) ===
.align
mem_rd_cmd_crc:
    set pins, 0      [3]    ; ticks 0..3
    set pins, 1      [15]   ; ticks 4..19
    in pins, 1              ; tick 20
    jmp !isrf mem_cc_next   ; tick 21
    mov x, crc              ; tick 22: 0 if cmd CRC valid
    mov osr, pins           ; tick 23: read A from P1..P7
    out null, 1             ; tick 24
    out y, 7                ; tick 25: Y = A
    not y                   ; tick 26: Y = ~A
    mov osr, y              ; tick 27
    out y, 7                ; tick 28: Y = 127 - A (for 128 - A bytes)
    jmp !x mem_cc_ok        ; tick 29
    set x, 1                ; tick 30
    jmp mem_cc_save         ; tick 31
mem_cc_ok:
    nop              [1]    ; ticks 30..31
mem_cc_save:
    mov pins, x             ; tick 32: save cmd CRC error (0 or 1) in P1..P7
    mov crc, null           ; tick 33: reset CRC for memory bytes
    mov isr, null           ; tick 34: clear ISR
    set x, 1         [8]    ; ticks 35..43 (9 ticks)
mem_cc_w:
    jmp x-- mem_cc_w [15]   ; ticks 44..75 (32 ticks)

mem_rd_data:
    set pins, 0      [3]    ; ticks 0..3
    set pins, 1      [15]   ; ticks 4..19
    in pins, 1              ; tick 20
    jmp !isrf mem_rd_next   ; tick 21
    push                    ; tick 22: push memory byte, clear ISR
    jmp y-- mem_rd_next_b   ; tick 23
    set x, 2         [3]    ; ticks 24..27 (4 ticks)
mem_mid_d:
    jmp x-- mem_mid_d [15]  ; ticks 28..75 (48 ticks)

mem_rd_mcrc:
    set pins, 0      [3]    ; ticks 0..3
    set pins, 1      [15]   ; ticks 4..19
    in pins, 1              ; tick 20
    jmp !isrf mem_mc_next   ; tick 21
    mov x, crc              ; tick 22: 0 if memory CRC valid
    mov osr, pins           ; tick 23: read cmd CRC error from P1..P7
    out null, 1             ; tick 24
    out y, 7                ; tick 25: Y = cmd_crc_err (0 or 1)
    jmp !x mem_mc_ok        ; tick 26
    set x, 2                ; tick 27
    or y, x                 ; tick 28: Y = cmd_crc_err | 2
    jmp mem_push_st         ; tick 29
mem_mc_ok:
    nop              [2]    ; ticks 27..29
mem_push_st:
    mov isr, null           ; tick 30
    in y, 15                ; tick 31
    set x, 1                ; tick 32
    in x, 1                 ; tick 33
    push                    ; tick 34: push 0x8000 | Y
    set x, 1         [6]    ; ticks 35..41 (7 ticks)
mem_end_d:
    jmp x-- mem_end_d [15]  ; ticks 42..73 (32 ticks)
    set page, 0             ; tick 74
    jmp main                ; tick 75 -> main at tick 76

.page 3
mem_cc_next:
    set x, 2         [4]    ; ticks 22..26
mem_cc_d:
    jmp x-- mem_cc_d [15]   ; ticks 27..74
    jmp mem_rd_cmd_crc      ; tick 75 -> tick 76
mem_rd_next:
    nop              [1]    ; ticks 22..23
mem_rd_next_b:
    set x, 2         [2]    ; ticks 24..26
mem_rd_d:
    jmp x-- mem_rd_d [15]   ; ticks 27..74
    jmp mem_rd_data         ; tick 75 -> tick 76
mem_mc_next:
    set x, 2         [4]    ; ticks 22..26
mem_mc_d:
    jmp x-- mem_mc_d [15]   ; ticks 27..74
    jmp mem_rd_mcrc         ; tick 75 -> tick 76
