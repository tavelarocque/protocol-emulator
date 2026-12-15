; keeloq_cipher: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; KeeLoq code hopping, as the Microchip HCS300 and HCS301 encoders send
; it (data sheet DS21143): the chip computes the KeeLoq cipher itself and
; sends each code word on one pin, as pulse-width modulation for an RF or
; IR transmitter. Four threads: [keeloq_cipher] (thread 0) holds the high
; half of the cipher's state and computes each round, [keeloq_tx] (thread
; 1, chained to thread 0) sends code words, [keeloq_key] (thread 2) holds
; the 64-bit key and gives one bit of it a round, and [keeloq_low]
; (thread 3) holds the low half of the state, counts the rounds and starts
; and stops the other two.
;
; The cipher. KeeLoq is a 32-bit nonlinear feedback shift register: with
; the state's bits t(n) .. t(n+31) at round n, the bit shifted in at the
; top is t(n+32) = NLF(t(n+31), t(n+26), t(n+20), t(n+9), t(n+1)) xor
; t(n+16) xor t(n) xor k(n mod 64), where NLF(a, b, c, d, e) is bit
; 16a+8b+4c+2d+e of 0x3A5C742E and k the key, bit 0 first. The plaintext
; is t(0) .. t(31) and after 528 rounds the state t(528) .. t(559) is
; the ciphertext.
;
; A code word is 66 bits, sent bit 0 first: the 32-bit hopping code (the
; ciphertext), the 28-bit serial number, the four button bits S3, S0, S1,
; S2, VLOW (battery low) and RPT (a repeated transmission). The hopping
; code's plaintext is, from bit 31 down, S2 S1 S0 S3, two overflow bits,
; 10 discrimination bits and the 16-bit synchronisation counter. On the
; wire, with TE the basic pulse element: a preamble of 12 high pulses of
; 1 TE with 1 TE low between (23 TE), a header of 10 TE low, the 66 bits,
; each 3 TE starting with a rising edge (1 TE high and 2 TE low for a 1, 2
; TE high and 1 TE low for a 0), and a guard time of 39 TE low: 270 TE in
; all. TE is 400 us with BSL set to 00 (833 bits a second), the time used
; here; 200 and 100 us are the other settings.
;
; Each round the threads show each other the state on pins, all in step at
; the same CLKDIV, 36 cycles a round. [keeloq_low] puts t(n) on P1, t(n+1)
; on P2 and t(n+9) on P3; [keeloq_key] puts k(n) on P0; [keeloq_cipher]
; puts t(n+16) on P5, reads the four pins, finds t(n+20), t(n+26) and
; t(n+31) in its own half with a tree of branches that leaves the 4 bits
; of the NLF table for them, shifts those by t(n+1) and t(n+9), and adds
; up the bit, t(n+16), k(n) and t(n) in its CRC register, set up as a
; parity bit (polynomial 1). The new bit goes in at the top of its half;
; [keeloq_low] takes t(n+16) from P5 in at the top of its own. The key
; thread keeps the key in its OSR, X, Y and ISR, sends 16 bits out of the
; OSR, collects them in its CRC register (polynomial 0x80000000, which
; only shifts) and turns the four words round, so the key is the same
; after every code word. [keeloq_low] raises RUN (P4) to start the 528
; rounds, when the other two show they are ready (P5 and P0 high), and
; lowers it after; the other two leave the round at once by the TIMEOUT 0
; [wait] on it. Then [keeloq_low] sends the low half of the ciphertext a
; bit at a time on P1, and [keeloq_cipher] gives the 66 bits to
; [keeloq_tx] through the chain: the hopping code (two words), the two
; words of serial number and buttons from the host, and VLOW and RPT
; moved to bits 14 and 15. 528 rounds take 19 008 cycles, 0.48 ms at 40
; MHz, while a code word takes 108 ms: the next one is ready long before,
; and code words follow each other with exactly the guard time between.
; P0 shows the key while the cipher runs: the chip emulates an encoder's
; signal, and is not a secure place for a key.
;
; [keeloq_tx] has a tick of TE / 16: 25 us (CLKDIV 1000 at 40 MHz) for TE
; 400 us. Between code words RF (P6) is low.
;
; Pins: P0 the key's bit, P1 to P3 t(n), t(n+1), t(n+9), P4 RUN, P5 t(n+16)
; (all push-pull, between the threads only), P6 RF out (push-pull).
; Config: [keeloq_cipher_config], [keeloq_tx_config], [keeloq_key_config],
; [keeloq_low_config]; threads 0, 2 and 3 at the same CLKDIV and started
; together, CHAIN on.
;
; Host protocol: thread 2: TX the key, once, as four words
; ([keeloq_key_words]). For each code word ([keeloq_words]): thread 0, TX
; the plaintext's bits 31-16, then the serial number's bits 15-0, then
; its bits 27-16 with S3, S0, S1, S2 in bits 12-15, then VLOW (bit 0) and
; RPT (bit 1); then thread 3, TX the plaintext's bits 15-0. The four words
; to thread 0 must all be given before the one to thread 3.
round:  wait 1 pin 4 timeout    ; 0: RUN low: the 528 rounds are done
        mov pins, isr           ; 1: t(n+16) to P5
        mov osr, isr            ; 2
        out null, 4             ; 3
        out y, 1                ; 4: c = t(n+20)
        jmp !y c0               ; 5
        out null, 5             ; 6
        out y, 1                ; 7: b = t(n+26)
        jmp !y c1b0             ; 8
        out null, 4             ; 9
        out y, 1                ; 10: a = t(n+31)
        jmp !y c1b1a0           ; 11
        set y, 3                ; 12: the NLF table's bits for a b c = 1 1 1
        jmp nlf                 ; 13
c1b1a0: set y, 7                ; 12: 0 1 1
        jmp nlf                 ; 13
c1b0:   out null, 4             ; 9
        out y, 1                ; 10
        jmp !y c1b0a0           ; 11
        set y, 5                ; 12: 1 0 1
        jmp nlf                 ; 13
c1b0a0: set y, 2                ; 12: 0 0 1
        jmp nlf                 ; 13
c0:     out null, 5             ; 6
        out y, 1                ; 7
        jmp !y c0b0             ; 8
        out null, 4             ; 9
        out y, 1                ; 10
        jmp !y c0b1a0           ; 11
        set y, 10               ; 12: 1 1 0
        jmp nlf                 ; 13
c0b1a0: set y, 4                ; 12: 0 1 0
        jmp nlf                 ; 13
c0b0:   out null, 4             ; 9
        out y, 1                ; 10
        jmp !y c0b0a0           ; 11
        set y, 12               ; 12: 1 0 0
        jmp nlf                 ; 13
c0b0a0: set y, 14 [1]           ; 12, 13: 0 0 0
nlf:    mov osr, y              ; 14
        mov x, pins             ; 15: k(n), t(n), t(n+1), t(n+9) on P0-P3
        set y, 4                ; 16
        and y, x                ; 17
        jmp !y e0               ; 18: e = t(n+1)
        out null, 1             ; 19
        jmp e1                  ; 20
e0:     nop [1]                 ; 19, 20
e1:     set y, 8                ; 21
        and y, x                ; 22
        jmp !y d0               ; 23: d = t(n+9)
        out null, 2             ; 24
        jmp d1                  ; 25
d0:     nop [1]                 ; 24, 25
d1:     mov crc, null           ; 26: the parity of what follows
        out null, 1             ; 27: the NLF bit
        mov osr, isr
        out null, 1             ; 29: t(n+16)
        mov osr, x
        out null, 1             ; 31: k(n)
        out null, 1             ; 32: t(n)
        mov y, crc              ; 33
        in y, 1                 ; 34: t(n+32), in at the top
        jmp round               ; 35
        .align
start:  set pins, 0             ; not ready
        jmp next
done:   set page, 1             ; the timeout vector: PAGE is 0
        set pins, 0             ; not ready
        mov y, isr              ; the hopping code's bits 31-16
        mov isr, null
low:    in pins, 1 [1]          ; its bits 15-0, from [keeloq_low] on P1
        jmp !isrf low
        push
        in y, 16
        push
        pull                    ; the serial number's bits 15-0
        mov x, osr
        in x, 16
        push
        pull                    ; its bits 27-16 and the buttons
        mov x, osr
        in x, 16
        push
        pull                    ; VLOW and RPT
        out x, 2
        in null, 14
        in x, 2
        push                    ; in bits 14 and 15
next:   pull                    ; the next plaintext's bits 31-16
        mov isr, osr
        set pins, 1             ; ready
        set page, 0
        wait 1 pin 4
        jmp round
