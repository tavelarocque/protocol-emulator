; PS/2 host receiver firmware for thread 0
; P0 = PS/2 CLOCK (input), P1 = PS/2 DATA (input)
; Thread 0 config: in_base=1,crc_in=1,crc_poly=1,crc_init=1

frame:
        wait 0 pin 0        ; 1st falling edge of CLOCK (start bit, always 0)
        mov crc, null       ; reset CRC register to crc_init (1) and unfreeze
        set x, 7            ; loop counter for 8 data bits (x = 7 down to 0)
        wait 1 pin 0        ; 1st rising edge of CLOCK

bit_loop:
        wait 0 pin 0        ; falling edge of CLOCK (data bits 0..7, LSB first)
        in pins, 1          ; shift P1 into ISR (LSB first) and feed CRC
        wait 1 pin 0        ; rising edge of CLOCK
        jmp x-- bit_loop    ; repeat for all 8 data bits

        wait 0 pin 0        ; 10th falling edge of CLOCK (parity bit)
        mov osr, pins       ; read raw pins: bit 0 is P0, bit 1 is P1
        out null, 1         ; discard bit 0 (P0)
        out x, 1            ; X = P1 (received parity bit, 0 or 1)
        mov y, crc          ; Y = 1 ^ d0 ^ ... ^ d7 (0 or 1); freezes CRC
        xor x, y            ; X = 0 if odd parity holds, 1 if parity error
        in x, 1             ; shift parity error flag into ISR as bit 8
        wait 1 pin 0        ; 10th rising edge of CLOCK

        wait 0 pin 0        ; 11th falling edge of CLOCK (stop bit, always 1)
        push                ; push {7'b0, parity_err, data[7:0]} and clear ISR
        wait 1 pin 0        ; 11th rising edge of CLOCK
        jmp frame           ; ready for next frame
