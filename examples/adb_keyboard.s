; adb_keyboard: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; A keyboard on the Apple Desktop Bus ([adb_host] describes the bus),
; [adb_keyboard ~address] (test/adb_keyboard.hex: address 2, a
; keyboard's own). Thread 1 watches the bus, P1, open-drain: a low
; of more than 500 us is an attention, and it then reads the command.
; To Talk register 0 at its address it answers with the two bytes its
; driver gave it, 200 us after the stop bit, or does not answer if it has
; none, as a keyboard with nothing new must not. Listen register 2 at
; its address (the lights: Num Lock in bit 0, Caps Lock in bit 1, Scroll
; Lock in bit 2, 0 for lit) it reads, two bytes, and gives to its driver.
; Anything else it leaves alone.
;
; A keyboard cannot wait for its driver: it must answer within 260 us or
; not at all. A thread cannot ask whether its TX FIFO holds a word
; without stopping until one comes, so a second thread does that for it:
; thread 2 (the five words at [mbox], the start of the same image) waits
; on its own TX FIFO, and holds P2 high while a reply is waiting. The
; driver gives a reply's two bytes to thread 1 first, then any word to
; thread 2. Thread 1 looks at P2, and if it is high takes the bytes and
; sets P2 low (its out pin), and thread 2 then waits for the next word.
;
; Config: [adb_keyboard_config]: start [adb_keyboard_start]; set_base 1;
; out_base 2, out_count 1; in_base 1; threshold 16; out and in most
; significant bit first; timeout 100 ticks (500 us) to [adb_keyboard_attn].
; [adb_mailbox_config]: start 0; set_base 2. Pins: P1 open-drain, P2
; push-pull (driven; leave it unconnected, or use it as a light).
;
; Keyboard protocol ([adb_keyboard_words]):
;   TX (thread 1): a reply, its first byte in bits 15-8 and its second
;        in bits 7-0. An ADB keyboard's register 0 is two key
;        transitions: bit 7 set when the key goes up, the key's code in
;        bits 6-0, 0xFF for no second key.
;   TX (thread 2): one word, any value, after each reply.
;   RX (thread 1): each Listen register 2, its two bytes, the first in
;        bits 15-8.
mbox:   set pins, 0             ; thread 2: P2 low, no reply waiting
mb:     pull                    ; a word from the driver: a reply is waiting
        set pins, 1             ; P2 high
        wait 0 pin 2            ; until thread 1 takes the reply
        jmp mb
start:  wait 0 pin 1            ; thread 1: a fall on the bus
        wait 1 pin 1 timeout    ; up again within 500 us: not an attention
        jmp start
attn:   wait 1 pin 1            ; the timeout vector: an attention; now the sync
        mov isr, null
        set y, 7
cb:     wait 0 pin 1            ; each bit of the command
        nop [8]
        in pins, 1              ; 45 to 50 us after its fall: high for a 1
        wait 1 pin 1
        jmp y-- cb
        wait 0 pin 1            ; the stop bit
        wait 1 pin 1            ; 0: its end
        mov x, isr              ; 1: the command
        mov isr, null           ; 2
        set y, 2               ; 3: this keyboard's address
        in y, 4                 ; 4
        set y, 12               ; 5: Talk, register 0
        in y, 4                 ; 6
        mov y, isr              ; 7
        jmp x!=y other          ; 8
        mov x, pins             ; 9: Talk 0: is a reply waiting (P2 high)?
        set y, 4                ; 10
        and x, y                ; 11
        jmp !x start            ; 12: no: no answer
        pull                    ; 13: the reply's two bytes
        mov pins, null          ; 14: P2 low: taken
        set y, 16               ; 15: 16 bits after the start bit
        set x, 1 [15]           ; 16..31: the start bit, a 1
        jmp bit [6]             ; 32..38: it falls 200 us after the stop bit
bit:    set pins, 0 [5]         ; 0..5: every cell begins low
        jmp !x zero             ; 6
        set pins, 1 [5]         ; 7..12: a 1, 35 us low
        jmp more                ; 13
zero:   nop [5]                 ; 7..12
        set pins, 1             ; 13: a 0, 65 us low
more:   jmp !y done             ; 14
        out x, 1 [2]            ; 15..17: the next bit
        jmp y-- bit [1]         ; 18..19
done:   nop [4]                 ; 15..19
        set pins, 0 [12]        ; 0..12: the stop bit, a 0
        set pins, 1             ; 13
        jmp start
other:  xor y, x                ; the command against Talk 0
        set x, 6                ; Listen 2 differs in 0xA against 0xC
        jmp x!=y start          ; anything else is not for this keyboard
        set y, 15               ; 16 bits after the start bit
        wait 0 pin 1            ; the start bit
        wait 1 pin 1
lb:     wait 0 pin 1            ; each bit, as the command's
        nop [8]
        in pins, 1
        wait 1 pin 1
        jmp y-- lb
        push                    ; the two bytes, the first in bits 15-8
        jmp start
