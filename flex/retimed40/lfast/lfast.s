; LFAST with SIPI. Build the header in ISR during idle.
; X counts payload words. Y selects the LFAST size and then counts bits.
main:   pull
        out null, 6
        out y, 2
        out x, 8
        in null, 1
        in y, 2
        in null, 5
        in x, 8
        mov osr, x
        out null, 11
        out y, 1
        jmp !y lo
        out null, 1
        out y, 1
        jmp !y none
        set x, 16
        set y, 29
        jmp go
lo:     out y, 1
        jmp !y lo2
none:   set x, 0
        set y, 5
        jmp go
lo2:    out y, 1
        jmp !y read
        set x, 4
        set y, 13
        jmp go
read:   set x, 2
        set y, 9
go:     set pins, 1 [7]         ; sync 0xA84B
        set pins, 0 [7]
        set pins, 1 [7]
        set pins, 0 [7]
        set pins, 1 [7]
        set pins, 0 [15]
        mov osr, y [7]
        out null, 11 [7]
        set pins, 1 [7]
        set pins, 0 [7]
        nop [7]
        set pins, 1 [7]
        set pins, 0 [7]
        set pins, 1 [7]
        set y, 6 [7]

lb:     out pins, 1 [6]         ; size, channel type and CTS
        jmp y-- lb
        out pins, 1 [3]
        mov crc, null
        mov osr, isr
        jmp wy

word:   pull
wy:     set y, 14
bit:    out pins, 1 [6]         ; SIPI header, then payload
        jmp y-- bit
        out pins, 1 [4]
        jmp x-- word
        mov isr, crc
        set y, 16
cb:     mov pins, isr [5]       ; reflected CRC, then sleep bit
        in null, 1
        jmp y-- cb
        wait 1 pin 0 timeout
