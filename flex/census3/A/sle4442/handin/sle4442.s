; SLE 4442 memory card reader firmware (thread 0)
; Config: clkdiv=5,set_base=0,set_count=2,out_base=2,out_count=1,in_base=2
; Modes:  -mode 0=pp -mode 1=pp -mode 2=od
; Pins:   P0 = RST (push-pull), P1 = CLK (push-pull), P2 = I/O (open-drain)
; Timing: 1 tick = 5 cycles (0.5 us), 1 slot = 50 ticks (250 cycles = 25 us)

; Startup: drive RST=0 and CLK=0 at cycle 0, wait until tick 396 (400 - 4)
start:
    set pins, 0 [4]         ; t=0..4:     RST=0, CLK=0, I/O stays 1
    set x, 25               ; t=5:        26 iterations
init_wait:
    jmp x-- init_wait [14]  ; t=6..395:   26 * 15 = 390 ticks

; Command dispatch (entered at slot_start - 4)
cmd_loop:
    pull                    ; slot_start - 4 (stalls here after last op)
    out y, 8                ; slot_start - 3 (y=0 for reset, 0x3x for read)
    jmp !y do_reset         ; slot_start - 2
    mov osr, y              ; slot_start - 1 (OSR = control byte, y != 0)

; Start condition (slot s)
    set pins, 2 [11]        ; t=0..11:    CLK=1, I/O=1
    mov pins, null [12]     ; t=12..24:   I/O=0 (at R+60 cycles)
    set pins, 0 [10]        ; t=25..35:   CLK=0, I/O=0
    set x, 7 [1]            ; t=36..37:   8 control bits

; Shared bit transmit loop (control byte, then address + data bytes)
tx_bit:
    out pins, 1 [11]        ; t=38..49:   output bit (F+65 / R-60 cycles)
tx_clk:
    set pins, 2 [15]        ; t=0..15:    CLK=1
    nop [8]                 ; t=16..24:   25 ticks high (125 cycles)
    set pins, 0 [6]         ; t=25..31:   CLK=0
    jmp x-- tx_wait         ; t=32:       wraps x to 0xFFFF on fall-through
    jmp !y stop_cond        ; t=33:       y=0 after word 2 -> stop condition

; Pull word 2 (data<<8 | addr), output addr bit 0, compute (n-1) into ISR
    set x, 15               ; t=34
    and y, x                ; t=35:       y=0 if 0x30 (Read Main), else nonzero
    pull                    ; t=36:       OSR = word 2
    mov x, osr              ; t=37:       x = word 2
    out pins, 1             ; t=38:       output addr bit 0 (F+65 / R-60 cycles)
    jmp !y is_main          ; t=39
    set x, 3                ; t=40:       4 bytes -> n-1 = 3
    jmp got_cnt             ; t=41
is_main:
    not x [1]               ; t=40..41:   x[7:0] = (~N) & 0xFF = 255 - N = n-1
got_cnt:
    in x, 8                 ; t=42:       ISR[15:8] = n-1
    in null, 8              ; t=43:       ISR[7:0] = n-1, high byte 0
    set y, 0 [3]            ; t=44..47:   y=0 marks word 2 pass
    set x, 15               ; t=48:       15 remaining bits
    jmp tx_clk              ; t=49:       enter tx_clk at t=0 of slot s+9

; Stop condition (slot s+25, entered at t=34 of slot s+24 with x=0xFFFF)
stop_cond:
    mov pins, null [15]     ; t=34..49:   I/O=0 (F+45 / R-80 cycles)
    set pins, 2 [11]        ; t=0..11:    CLK=1, I/O=0
    mov pins, x [12]        ; t=12..24:   I/O=1 (bit 0 of 0xFFFF) at R+60 cycles
    set pins, 0 [15]        ; t=25..40:   CLK=0, I/O=1
    mov y, isr [4]          ; t=41..45:   y = n-1
    mov isr, null           ; t=46:       clear ISR and bit count
    jmp read_byte           ; t=47:       enter read_byte at t=48

; Reset pulse (slots s and s+1, entered at t=-1)
do_reset:
    set y, 3                ; t=-1:       4 ATR bytes -> y = 3
    set pins, 1 [11]        ; t=0..11:    RST=1, CLK=0
    set pins, 3 [15]        ; t=12..27:   RST=1, CLK=1 (at t+60 cycles)
    nop [8]                 ; t=28..36:   25 ticks high (125 cycles)
    set pins, 1 [12]        ; t=37..49:   RST=1, CLK=0 (at t+185 cycles)
    set pins, 0 [15]        ; t=50..65:   RST=0, CLK=0 (at t+250 cycles)
    nop [15]                ; t=66..81
    nop [15]                ; t=82..97:   falls into read_byte at t=98

; Read (y+1) bytes from card, LSB first
read_byte:
    set x, 7 [1]            ; t=48..49 (or 98..99): 8 bits per byte
bit_rise:
    set pins, 2 [12]        ; t=0..12:    CLK=1, I/O=1
    in pins, 1 [11]         ; t=13..24:   sample I/O at R+65 cycles
    set pins, 0 [15]        ; t=25..40:   CLK=0
    jmp x-- bit_wait [4]    ; t=41..45
    push                    ; t=46:       push 8-bit word to RX FIFO
    jmp y-- read_byte       ; t=47
    mov x, osr              ; t=48:       0 if Read, 1 if Reset
    jmp !x rel_pulse        ; t=49:       Read -> extra release pulse at t=50

; Idle slot (50 ticks, exits at t=46 to cmd_loop)
idle_slot:
    nop [15]                ; t=0..15
    nop [15]                ; t=16..31
    jmp cmd_loop [13]       ; t=32..45:   cmd_loop at t=46 (50 - 4)

; Loop tails and extra release pulse for read commands
tx_wait:
    jmp tx_bit [4]          ; t=33..37:   tx_bit at t=38
bit_wait:
    jmp bit_rise [3]        ; t=46..49:   bit_rise at t=50
rel_pulse:
    set pins, 2 [15]        ; t=0..15:    CLK=1
    nop [8]                 ; t=16..24:   25 ticks high
    set pins, 0 [15]        ; t=25..40:   CLK=0
    jmp idle_slot [8]       ; t=41..49:   idle_slot at t=50
