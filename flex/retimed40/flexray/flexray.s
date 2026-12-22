; Channel A. Four clocks per cell. Only data OUTs feed CRC-24.
frame:  pull [15]
        mov crc, null [15]
        mov isr, null [15]
        set pins, 0 [15]        ; TSS
        set pins, 1 [7]         ; FSS and first BSS high
        set pins, 0 [3]
h0:     out pins, 1 [2]
        jmp !osre h0
        set pins, 1
        mov osr, osr [2]
        set pins, 0 [3]
h1:     out pins, 1
        jmp !osre h1_delay
        pull                    ; length, in the tail of byte 1
        mov y, osr
        set pins, 1
        pull                    ; header CRC
        mov x, osr
        in x, 11
        set pins, 0
        in y, 7
        mov osr, isr [1]
h2:     out pins, 1 [2]
        jmp !osre h2
        set pins, 1
        mov osr, osr
        in x, 2
        in null, 7
        set pins, 0
        in y, 7
        mov y, isr [1]          ; length at top, two CRC bits at bottom
h3:     out pins, 1 [2]
        jmp !osre h3
        set pins, 1
        pull                    ; cycle count
        mov x, osr
        in x, 6
        set pins, 0
        in y, 2
        mov osr, isr
        mov isr, y
h4:     out pins, 1
        jmp !osre h4_delay
        in null, 9
        mov y, isr              ; payload word count
        set pins, 1
        set page, 1
        jmp dispatch
.page 0
h1_delay: jmp h1 [1]
h4_delay: jmp h4 [1]

.align
payload:
        set pins, 0
        pull [2]
hi:     out pins, 1 [2]
        jmp !osre hi
        set pins, 1
        mov osr, osr [2]
        set pins, 0 [3]
lo:     out pins, 1 [2]
        jmp !osre lo
        set pins, 1 [2]
dispatch:
        jmp y-- payload
        set pins, 0
        mov isr, crc
        set y, 2 [1]
crcbit: mov pins, isr
        in null, 1
        jmp !isrf again
        jmp y-- another
        set pins, 0 [3]         ; FES
        set pins, 1 [15]
        set page, 0
        jmp frame
.page 1
again:  jmp crcbit
another:
        set pins, 1
        jmp !y top
        mov isr, isr
        jmp low
top:    mov isr, crc [1]
low:    set pins, 0 [2]
        jmp crcbit
