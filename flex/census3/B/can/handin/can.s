; Classic CAN receiver firmware (62.5 kbit/s at 10 MHz)
; P0: CAN bus line (open-drain, set_base=0, set_count=1)
; P1: hardware bit sampler recovered bit (in_base=1, shift=1)
; P2: hardware bit sampler bit pulse (5 cycles wide, prescale=5)

wait_sof:
        mov crc, null           ; reset CRC-15 register to 0
        mov isr, null           ; clear ISR
        wait 0 pin 2            ; wait for pulse low
        wait 1 pin 2            ; wait for next bit pulse
        in pins, 1              ; shift bit into ISR and CRC
        mov x, isr              ; 0 for SOF, 1 for idle
        jmp !x got_sof
        jmp wait_sof

got_sof:
        mov isr, null           ; clear SOF from ISR (already fed into CRC)
        set x, 10               ; 11 bits: base ID[10:0] or ext ID[28:18]
id_hi:
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1
        jmp x-- id_hi
        push                    ; word 1: first 11 ID bits

        ; RTR (base) or SRR (extended): feed CRC, discard from ISR
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1
        mov isr, null

        ; IDE: 0 = base, 1 = extended; keep in ISR
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1              ; ISR = IDE (0 or 1), count = 1
        mov x, isr
        jmp !x base_frame

        ; Extended frame: ISR holds IDE=1 (count=1), shift ID[17:16]
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1
        push                    ; word 2: 0x0004 | ID[17:16]

        ; Extended ID[15:0]: 16 bits
        set x, 15
id_lo:
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1
        jmp x-- id_lo
        push                    ; word 3: ID[15:0]

        ; Extended RTR and r1 (2 bits), then jump to read_r0
        set x, 1
ext_ctrl:
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1
        jmp x-- ext_ctrl
        jmp read_r0

base_frame:
        push                    ; word 2: 0x0000 (ISR = 0, count = 1)

read_r0:
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1              ; r0 -> CRC
        mov isr, null           ; clear control bits from ISR

        ; DLC: 4 bits
        set x, 3
dlc_loop:
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1
        jmp x-- dlc_loop
        mov y, isr              ; Y = DLC (0..8)
        push                    ; DLC word
        set page, 1
        jmp !y read_crc
        jmp y-- data_byte

        .align

data_byte:
        set x, 7                ; 8 bits per data byte
data_bit:
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1
        jmp x-- data_bit
        push                    ; data byte word
        jmp y-- data_byte

read_crc:
        set x, 14               ; 15 CRC bits
crc_loop:
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1
        jmp x-- crc_loop

        mov x, crc              ; read low 16 bits and freeze CRC; 0 iff OK
        mov isr, null           ; clear CRC bits from ISR

        ; Wait for CRC delimiter pulse (sampler strips any trailing stuff bit)
        wait 0 pin 2
        wait 1 pin 2
        jmp !x do_ack

        ; CRC error: do not ACK, push 0x0000, wait past T's 6-bit error flag
        push                    ; status = 0x0000
        set x, 2
err_outer:
        set y, 31
err_inner:
        jmp y-- err_inner [15]  ; 32 * 16 = 512 cycles
        jmp x-- err_outer       ; ~1543 cycles total
        set page, 0
        jmp wait_sof

        .page 1
do_ack:
        ; Delay from CRC delimiter pulse to ACK falling edge:
        ; 5 + 5*15 = 80 cycles (centers ACK fall at A + 8, middle of [A-24, A+40])
        set y, 4 [4]
ack_wait:
        jmp y-- ack_wait [14]   ; 5 * 15 = 75 cycles
        set pins, 0             ; pull P0 low (ACK)
        set y, 1
        in y, 1
        push                    ; status = 0x0001
        set y, 9 [5]            ; 6 cycles
ack_hold:
        jmp y-- ack_hold [14]   ; 10 * 15 = 150 cycles -> 160 cycles low total
        set pins, 1             ; release P0
        set y, 19
eof_wait:
        jmp y-- eof_wait [15]   ; 320 cycles into ACK delim + EOF
        set page, 0
        jmp wait_sof
