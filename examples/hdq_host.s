; hdq_host: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; TI's HDQ, the single wire of battery fuel gauges such as the bq27000
; (the HDQ part of the bq27000/bq27200 pair), from TI's data sheet
; (SLUS556D, "Communicating With the bq27000" and the HDQ timing table)
; and application report SLUA408A ("HDQ Communication Basics"). The chip
; can be both ends at once: the host ([hdq_host], thread 0, P0) and a
; gauge ([hdq_gauge], thread 1, P1), both open-drain on a wire pulled up,
; idle high. On a board P0 and P1 are the same wire, or each goes to a
; bus of its own.
;
; Every exchange is the host's. It holds the line low for a break (190 us
; or more) and lets it go for the break recovery (40 us or more), which
; puts the gauge's HDQ engine back to the start of a command; TI advises
; a break before every command. Then the command byte, least significant
; bit first: a 7-bit register address and in bit 7 the R/W bit, 1 for a
; write. Each bit is a cell that begins with the line pulled low: a 1 is
; let go within 50 us, a 0 held 86 to 145 us, and the next cell begins
; 190 us or more after this one began. After a write command the host
; sends the data byte the same way. After a read command the gauge
; answers with the register's byte in the same code, its first fall 190
; to 320 us after the fall of the R/W bit (SLUA408A: measured from that
; fall, so it includes the R/W bit's own cell): the gauge's 1 is 32 to
; 50 us low, its 0 80 to 145 us, its cells 190 to 250 us.
;
; A tick is 5 us (CLKDIV 200 at 40 MHz, 50 at 10 MHz, 5 at 1 MHz). The
; host's times are whole ticks well inside those windows: the break 250
; us (50 ticks) and its recovery 60 (12), a 1 40 us low (8), a 0 115 (23),
; every cell 210 (42); the gauge sends with the same 1, 0 and cell. Both
; read a bit 13 ticks (65 us) after its fall, when any 1 (50 us at most)
; has ended and no 0 (80 us at least) has.
;
; The host, [hdq_host]. It sends the break, the command and a write's
; data; for a read it reads the gauge's byte, waiting up to 255 us
; ([timeout] 50 ticks) for each of its falls, and leaves the line quiet
; 200 us after the byte, so that the gauge's last cell (250 us at most)
; is over before the next break. A gauge that does not answer is timed
; out: the host is then given 0xFFFF and, as TI says a host should, its
; next command begins with a break.
;
; Pins: P0 = HDQ, open-drain. Config: [hdq_host_config]: out_base 0,
; set_base 0, in_base 0; threshold 16; least significant bit first both
; ways; timeout 50 ticks (255 us) to [hdq_host_none].
;
; Host protocol ([hdq_host_words]):
;   TX : one word a command: bits 7-0 the command byte (the address in
;        bits 6-0, bit 7 set for a write), bits 15-8 a write's data.
;   RX : for each read, the byte read, or 0xFFFF if the gauge did not
;        answer. A write gives nothing.
next:   pull                    ; a command
        set pins, 0             ; 0: the break, 250 us low
        mov x, null [1]         ; 1..2: X 0 until the R/W bit
        set y, 22               ; 3
bl:     jmp y-- bl [1]          ; 4..49
        set pins, 1 [9]         ; 50..59: the break recovery, 60 us
        set y, 6                ; 60: seven address bits
        jmp bit                 ; 61
rw:     set pins, 0 [6]         ; 0..6: the R/W bit
        out x, 1                ; 7: bit 7 of the command, 1 for a write
        mov pins, x [14]        ; 8..22: a 1 lets go at 40 us
        set pins, 1 [14]        ; 23..37: a 0 at 115 us
        set y, 7                ; 38: eight bits of data, either way
        jmp !x read [2]         ; 39..41: a read: the gauge answers
bit:    set pins, 0 [7]         ; 0..7: every bit begins with the line low
        out pins, 1 [14]        ; 8..22: a 1 lets go at 40 us; a 0 holds on
        set pins, 1 [15]        ; 23..38: and lets go at 115 us
        jmp !y last             ; 39
        jmp y-- bit [1]         ; 40..41: cells of 210 us
last:   jmp !x rw [1]           ; 40..41: the address has gone: the R/W bit
        jmp next                ; a write's data has gone
read:   mov isr, null
rb:     wait 0 pin 0 timeout    ; the gauge's bit; none within 255 us: [none]
        nop [10]
        in pins, 1              ; 65 us after its fall: high for a 1
        wait 1 pin 0 timeout    ; its end
        jmp y-- rb
        push                    ; the byte
idle:   set y, 19
il:     jmp y-- il [1]          ; 200 us quiet: the gauge's last cell (250 us at most) is over
        jmp next
none:   mov x, null             ; the timeout vector: no answer
        not x
        in x, 16
        push                    ; 0xFFFF
        jmp idle
