; 8N1 UART receiver for protocol emulator (thread 0)
; Receives on P0 (input, default synchronised).
; Host pushes one TX word: nominal bit time D in cycles (32..10000).
; Pushes one RX word per frame/break: bits 7..0 = data byte, bit 8 = framing error.
; Requires run_args.txt: -config timeout_vector=22

; Startup: compute Y = D - 4 (full-bit loop count) and OSR = (D >> 1) - 1 (half-bit loop count)
start:
    pull                    ; 0: OSR = D
    mov y, osr              ; 1: Y = D
    jmp y-- d1              ; 2: Y = D - 1
d1: jmp y-- d2              ; 3: Y = D - 2
d2: jmp y-- d3              ; 4: Y = D - 3
d3: jmp y-- d4              ; 5: Y = D - 4
d4: out null, 1             ; 6: OSR = D >> 1
    mov x, osr              ; 7: X = D >> 1
    jmp x-- h1              ; 8: X = (D >> 1) - 1
h1: mov osr, x              ; 9: OSR = (D >> 1) - 1

; Main receive loop
frame:
    wait 0 pin 0            ; 10: wait for start bit falling edge (t0_s)
    mov x, osr              ; 11: X = (D >> 1) - 1
half_loop:
    jmp x-- half_loop       ; 12: delay D/2 cycles

bit_loop:
    mov x, y                ; 13: X = D - 4
full_loop:
    jmp x-- full_loop       ; 14: delay D - 3 cycles
    in pins, 1              ; 15: sample data bit at (k + 0.5) * D, LSB first
    jmp !isrf bit_loop      ; 16: loop until 8 data bits shifted into ISR

    mov x, y                ; 17: X = D - 4
stop_loop:
    jmp x-- stop_loop       ; 18: delay D - 3 cycles -> next instr at 9.5 * D
    wait 1 pin 0 timeout    ; 19: sample stop bit; timeout=0 jumps immediately to 22 if P0=0
    push                    ; 20: stop bit high -> push 0x0000 | data, clear ISR
    jmp frame               ; 21: listen for next start bit

; Low stop bit (framing error or break): timeout_vector = 22
err_handler:
    set x, 1                ; 22: framing error flag bit
    in x, 1                 ; 23: shift 1 into ISR (now 9 bits: {1, d7..d0})
    wait 1 pin 0            ; 24: wait for stop bit or break to end (line goes high)
    push                    ; 25: push 0x0100 | data, clear ISR
    jmp frame               ; 26: listen for next start bit
