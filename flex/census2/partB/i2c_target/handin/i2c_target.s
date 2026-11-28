; I2C target (slave) at 7-bit address 0x53, thread 0.
; P0 = SDA (open-drain), P1 = SCL (input). Host words as in TASK.md.
; Config: in_base=0, set_base=0, out_base=0, out_count=1, set_count=1,
;         threshold=8, in_msb_first=1, out_msb_first=1, start=<idle>.
; Inputs are seen 2 cycles late (synchroniser), a write in cycle c shows
; at c+1: an instruction right after "wait 0 pin 1" changes SDA at f+4.

; ---- read transfer: send bytes, MSB first --------------------------
read:   pull                    ; one TX word per byte sent
        out null, 8             ; byte is in bits 7..0; skip bits 15..8
        set x, 7
rd_bit: wait 1 pin 1            ; SCL high (previous clock)
        wait 0 pin 1            ; SCL fell: f seen at f+2
        out pins, 1             ; SDA changes at f+4
        jmp x-- rd_bit
        wait 1 pin 1            ; rise of bit 0's clock
rdack:  wait 0 pin 1            ; controller's ACK clock begins
        set pins, 1             ; release SDA
        wait 1 pin 1
        in pins, 1              ; ACK (0) or NACK (1); ISR value is this bit
        mov x, isr
        jmp !x read             ; ACK: next byte
; ---- end of transfer: STOP or repeated START follows ----------------
; y != 0: push 0x0200 on STOP; y = 0: do not.
endchk: wait 0 pin 1            ; g
        wait 1 pin 1 [7]        ; SCL up at g+15, seen g+17; wait to g+25
ss:     mov isr, null
        in pins, 1              ; SDA after g+22: 1 = STOP, 0 = Sr
        mov x, isr
        jmp !x start            ; repeated START
        jmp !y idle             ; STOP, nothing to report
        in null, 9              ; ISR holds 1: makes 0x0200
        push
; ---- idle, START, address -------------------------------------------
idle:   wait 0 pin 0            ; SDA falls with SCL high: START
start:  mov isr, null
addr:   wait 0 pin 1
        wait 1 pin 1
        in pins, 1              ; sample at rising edge (+3 cycles)
        jmp !isrf addr          ; 8 bits: 7 address bits and R/W
        mov osr, isr            ; split the byte through the OSR
        out null, 8
        out x, 5                ; top 5 address bits
        set y, 20               ; 10100
        jmp x!=y nack
        out x, 2                ; low 2 address bits
        set y, 3                ; 11
        jmp x!=y nack
        wait 0 pin 1            ; ACK clock (clock 8) falls
        set pins, 0             ; ACK the address
        mov isr, null
        out x, 1                ; R/W bit
        in y, 1                 ; y = 3: a 1
        in null, 7
        in x, 1
        push                    ; 0x0100 or 0x0101
        jmp x-- read [6]        ; read; the delay puts a write past the rise
; ---- write transfer: receive bytes, ACK each ------------------------
w_ack:  wait 0 pin 1            ; end of our ACK clock: g
        set pins, 1             ; release at g+4
        wait 1 pin 1            ; g+17
        mov x, pins             ; first sample, g+18
        in pins, 1 [5]          ; bit 7 into ISR
        mov y, pins             ; second sample, g+25 (sees g+23)
        jmp x!=y ss             ; SDA moved with SCL high: STOP or Sr (y != 0)
rb:     wait 0 pin 1
        wait 1 pin 1
        in pins, 1
        jmp !isrf rb
        push                    ; the byte written
        wait 0 pin 1
        set pins, 0             ; ACK it
        jmp w_ack [14]          ; wait past the ACK clock's rise
; ---- address not ours ----------------------------------------------
nack:   set y, 0
        jmp rdack               ; skip clock 8 (released), then endchk
