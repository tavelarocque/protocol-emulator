; TDM audio receiver for thread 0
; Pins: P0 = BCLK, P1 = FS, P2 = DATA (all inputs)
; Config: in_base=2,in_msb_first=1,threshold=16

        pull                    ; OSR = N (1..8)
        mov x, osr              ; X = N
        jmp x-- init_done       ; X = N - 1 (always taken since N >= 1)
init_done:
        mov osr, x              ; OSR = N - 1 (0..7), kept for entire run
        set y, 2                ; Y = 2 (bit mask for P1 = FS)

wfh_loop:
        wait 0 pin 0            ; wait for BCLK low
        wait 1 pin 0            ; wait for BCLK rising edge
        mov x, pins             ; sample pins
        and x, y                ; X = FS ? 2 : 0
        jmp !x wfh_loop         ; loop while FS == 0

frame_start:
        mov y, osr              ; Y = N - 1
slot_loop:
        jmp !y last_slot        ; if Y == 0, handle final wanted slot (slot N)
bit_loop:
        wait 0 pin 0            ; wait for BCLK low
        wait 1 pin 0            ; wait for BCLK rising edge
        in pins, 1              ; shift DATA (P2) into ISR (MSB first)
        jmp !isrf bit_loop      ; repeat until 16 bits collected
        push                    ; push 16-bit sample to RX FIFO
        jmp y-- slot_loop       ; decrement remaining slots and continue

last_slot:
        set x, 13               ; loop counter for first 14 bits (bits 0..13)
ls_14:
        wait 0 pin 0            ; wait for BCLK low
        wait 1 pin 0            ; wait for BCLK rising edge
        in pins, 1              ; shift DATA into ISR
        jmp x-- ls_14           ; 14 iterations

        set y, 2                ; Y = 2 (mask for P1 = FS)
        wait 0 pin 0            ; bit 14 (15th bit): BCLK low
        wait 1 pin 0            ; BCLK rising edge
        in pins, 1              ; shift 15th bit of DATA
        mov x, pins             ; sample pins for FS_15
        and x, y                ; X = FS_15 ? 2 : 0
        jmp !x bit15_fs0        ; branch if FS_15 == 0

        ; FS_15 == 1: FS is still high from current frame
        wait 0 pin 0            ; bit 15 (16th bit): BCLK low
        wait 1 pin 0            ; BCLK rising edge
        in pins, 1              ; shift 16th bit of DATA
        mov x, pins             ; sample pins for FS_16
        push                    ; push slot N sample
        and x, y                ; X = FS_16 ? 2 : 0
        jmp !x wfh_loop         ; if FS_16 == 0, wait for next FS == 1
        jmp wfl_loop            ; if FS_16 == 1, wait for FS == 0 then FS == 1

bit15_fs0:
        ; FS_15 == 0: if FS_16 == 1, next frame starts on the very next bit (N == M)
        wait 0 pin 0            ; bit 15 (16th bit): BCLK low
        wait 1 pin 0            ; BCLK rising edge
        in pins, 1              ; shift 16th bit of DATA
        mov x, pins             ; sample pins for FS_16
        push                    ; push slot N sample
        and x, y                ; X = FS_16 ? 2 : 0
        jmp !x wfh_loop         ; if FS_16 == 0, wait for next FS == 1
        jmp frame_start         ; if FS_16 == 1, start next frame immediately

wfl_loop:
        wait 0 pin 0            ; wait for BCLK low
        wait 1 pin 0            ; wait for BCLK rising edge
        mov x, pins             ; sample pins
        and x, y                ; X = FS ? 2 : 0
        jmp !x wfh_loop         ; once FS == 0, wait for FS == 1
        jmp wfl_loop            ; FS still 1, keep waiting
