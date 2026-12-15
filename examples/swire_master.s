; swire_master: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; Telink SWire, the single-wire debug and programming interface of
; Telink's TLSR BLE SoCs (TLSR825x, TLSR826x and others): a master (SWM,
; a programmer) reads and writes the memory and registers of a slave
; (SWS, the SoC) over one open-drain wire pulled up, idle high. The
; framing and timing follow Telink's description of SWM and SWS (chapter
; 7 of its TLSR datasheets, copied with its figure 7-1 in pvvx's TLSRPGM
; repository, TelinkSWire) and pvvx's TlsrComProg825x, which makes the
; master's frames from a UART (sws_code_blk). The chip can be both ends
; at once: the master ([swire_master], thread 0, P0) and a slave
; ([swire_slave], thread 1, P1), both open-drain. On a board P0 and P1
; are the same wire, or each goes to a wire of its own.
;
; Time is counted in units; a bit is 5 units, and always begins with the
; line pulled low: a 0 is 1 unit low and 4 high, a 1 is 4 units low and 1
; high. The master sends frames of ten such cells back to back: a cmd
; bit (1 only in START and END), a byte, most significant bit first, and
; the end, 1 unit low (TlsrComProg sends it as a 0 cell). A transaction
; is START (cmd 1, 0x5A), the address, most significant byte first (2
; bytes on TLSR826x, 3 on TLSR825x), RW_ID (bit 7 set for a read, bits
; 6-0 the slave's ID), then for a write the data bytes, written at the
; address and on, and END (cmd 1, 0xFF). For a read, after RW_ID the
; master pulls the line low for 1 unit and lets go; once the line has
; been high longer than it was low, the slave sends a byte, 8 cells, and
; 1 unit low, and lets go. The master asks for each byte so, and ends
; with END. Frames may have gaps between them; cells inside one may not.
;
; A unit is 4 ticks, a bit 20: CLKDIV 2 at 40 MHz is 1 Mbit/s (a unit of
; 200 ns), CLKDIV 1 is Telink's fastest, 2 Mbit/s. Both ends read a bit
; 2 units after its fall, when any 0 has ended and no 1 has.
;
; [swire_master] sends each frame its host gives exactly as above, and
; for a read sends the trigger and reads the slave's byte, waiting up to
; 10 units ([timeout] 40 ticks) for each of its falls; if the slave does
; not answer, or stops part way, the host is given 0xFFFF for that byte.
; It leaves the line high a unit or more between a byte and the next
; trigger. Frames whose words are in its FIFO follow each other 2 ticks
; apart; while the host is late the line stays high, which SWire allows
; between frames. The host makes the transactions
; ([swire_master_words]), so the address width, the ID, and a lone END
; or any other command are the host's to choose.
;
; [swire_slave] is a slave with no memory of its own: its host keeps it.
; It hands its host every frame the master sends, as the frame is (the
; cmd bit in bit 8), START and END included, so the host sees where each
; transaction begins and ends, its address, RW_ID and the bytes written;
; and it answers reads with the bytes its host has given it, in order, or
; not at all if there is none (a master then times out). It counts the
; address bytes after START to know which frame is RW_ID; the host gives
; that count (2 or 3) as its first word. A START anywhere begins a new
; transaction; a frame that stops part way (no edge within 30 ticks,
; [timeout]) is dropped: the slave gives its host 0x200 in its place and
; waits for the line to go high ([swire_slave_lost]). It does not compare
; RW_ID's ID with one of its own: it is the only slave on the wire. Its
; host must take its words promptly: four frames fill its RX FIFO, and
; while it is full the thread waits and misses cells. It keeps up with
; frames sent back to back, as TlsrComProg sends them, at CLKDIV 1 and
; up, and answers a trigger about 4 units after it ends.
;
; Pins: P0 = the master's SWire, P1 = the slave's, both open-drain.
; Config: [swire_master_config] and [swire_slave_config], the same
; CLKDIV.
;
; Host protocol:
;   master TX: one word a frame: bits 8-0 the cmd bit and the byte
;              ([swire_start] 0x15A, [swire_end] 0x1FF, a byte); or bit 9
;              set and bits 7-0 the number of bytes to read, less 1
;              ([swire_master_read]).
;   master RX: each byte read, or 0xFFFF where the slave did not answer.
;   slave TX : first the number of address bytes, 2 or 3; then each byte
;              to answer a read with, in bits 15-8 ([swire_slave_words]).
;   slave RX : every frame from the master, bits 8-0 as sent; 0x200 for
;              a frame dropped part way.
next:   pull                    ; a frame, or a read
        out null, 6
        out x, 1                ; bit 9: a read
        jmp !x frame
        out null, 1
        out x, 8                ; how many bytes, less 1
rbyte:  set pins, 0 [3]         ; 0..3: the read trigger, 1 unit low
        set pins, 1             ; 4: let go
        mov isr, null           ; 5
        set y, 7                ; 6
        wait 1 pin 0 timeout    ; 7: seen high again, through the synchroniser
rbit:   wait 0 pin 0 timeout    ; s: the slave's bit; none within 10 units: [none]
        nop [6]                 ; s+1..s+7
        in pins, 1              ; s+8: 2 units in, high for a 0
        wait 1 pin 0 timeout
        jmp y-- rbit
        wait 0 pin 0 timeout    ; its end, 1 unit low
        wait 1 pin 0 timeout
        mov y, isr              ; the byte, complemented
        not y
        mov isr, null
        in y, 8
        push                    ; the byte
gap:    jmp x-- rbyte [3]       ; a unit or more high before the next trigger
        jmp next
frame:  mov y, osr              ; the cmd bit and the byte, on top
        not y
        mov osr, y              ; complemented: a 0 lets the line go; 1s after them
        set y, 9                ; ten cells: cmd, the byte, the end (a 0 cell)
cell:   set pins, 0 [3]         ; 0..3: every cell begins 1 unit low
        out pins, 1 [11]        ; 4..15: a 1 holds it, 4 units in all
        set pins, 1 [2]         ; 16..18
        jmp y-- cell            ; 19
        jmp next
none:   mov y, null             ; the timeout vector: no byte, or part of one
        not y
        mov isr, null
        in y, 16
        push                    ; 0xFFFF
        wait 1 pin 0            ; the line let go
        jmp gap
