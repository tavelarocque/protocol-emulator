; HDMI-CEC initiator, thread 0.
; Config: clkdiv=1000, so one tick = 1000 cycles = 0.1 ms. Every CEC
; time in TASK.md is a whole number of ticks, so all timing is done by
; counting ticks (instruction + delay). Comments give the tick at which
; each instruction executes, counted from the fall of the current bit
; (or from the start of the program / message prologue).
; Registers:
;   X   blocks still to come after the current one
;   Y   flag: 1 = directed message, 0 = broadcast (scratch inside ACK)
;   OSR the byte being sent (MSB first, threshold 16, top 8 bits skipped)
;   ISR the ACK bit read from P0, then the word pushed to the host
; P0 is open drain: set pins 0 pulls the line low, set pins 1 releases.

; ---- reset: first start bit must fall at tick 150, prologue takes 15
init:   set y, 25 [4]       ; t0..4   then dl: 26 loops x 5 ticks,
                            ; t5..134 (X = 0, so dl pulls nothing)

; ---- drop X words, waiting (Y + 1) x 5 ticks, then the next message
dl:     jmp !x dz
        pull                ;   drop one word
        jmp x-- dn
dz:     nop [1]
dn:     jmp y-- dl [1]

; ---- message prologue (15 ticks), ends with the start bit's fall
msg:    pull                ; p0  n
        mov isr, osr        ; p1  keep n in the ISR
        pull                ; p2  header block
        mov y, osr          ; p3  copy of the header
        out null, 12        ; p4  (MSB first) skip bits 15..4
        out x, 4            ; p5  X = destination address
        mov osr, y          ; p6  header back in the OSR, count 0
        set y, 15           ; p7
        jmp x!=y m_dir      ; p8
        set y, 0            ; p9  broadcast
        jmp m_com           ; p10
m_dir:  set y, 1 [1]        ; p9..10 directed
m_com:  mov x, isr          ; p11 X = n
        mov isr, null       ; p12 ISR empty before the first ACK read
        out null, 8         ; p13 skip the 8 zero bits of the word
        jmp x-- start       ; p14 X = n - 1 (n >= 1)

; ---- start bit: low 37 ticks, period 45
start:  set pins, 0 [15]    ; t0..15
        nop [15]            ; t16..31
        nop [4]             ; t32..36
        set pins, 1 [7]     ; t37..44

; ---- 8 information bits, MSB first, period 24
bit:    set pins, 0 [5]     ; t0..5   fall
        out pins, 1 [8]     ; t6..14  a 1 releases here
        set pins, 1 [7]     ; t15..22 a 0 releases here
        jmp !osre bit       ; t23

; ---- EOM bit: 1 if this is the last block (X = 0)
eom:    set pins, 0 [4]     ; t0..4
        jmp !x e_last       ; t5
        nop [8]             ; t6..14  EOM 0
        set pins, 1 [7]     ; t15..22
        jmp ack             ; t23
e_last: set pins, 1 [15]    ; t6..21  EOM 1
        jmp ack [1]         ; t22..23

; ---- ACK bit: sent as a 1, read at 1.0 ms after the fall
ack:    set pins, 0 [5]     ; t0..5
        set pins, 1 [3]     ; t6..9
        in pins, 1          ; t10     ISR bit 15 = line level
        jmp !y a_bc         ; t11
        mov y, isr          ; t12     directed
        jmp !y a_dacc       ; t13     line low: accepted
        in null, 16         ; t14     failed: word 0
        push                ; t15
        jmp fail [2]        ; t16..18
a_dacc: set y, 1            ; t14     flag back, and the word 1
        in y, 16            ; t15
        push                ; t16
        jmp ok              ; t17
a_bc:   mov y, isr          ; t12     broadcast
        push                ; t13     word = line level
        jmp !y a_bfail      ; t14     line low: failed
        set y, 0 [1]        ; t15..16 flag back
        jmp ok              ; t17
a_bfail: jmp fail [3]       ; t15..18

; ---- accepted: next block, or end of message
ok:     jmp !x fail         ; t18     last block: done
        jmp x-- okn         ; t19
okn:    pull                ; t20     next block's byte
        out null, 8         ; t21
        jmp bit [1]         ; t22..23

; ---- end of message (done or failed): drop X words and wait.
; Next start bit falls 24 + 168 = 192 ticks after this ACK's fall,
; so the prologue must begin at t177.
fail:   set y, 30 [1]       ; t19..20
        jmp dl              ; t21; dl: 31 loops x 5 ticks, t22..176
