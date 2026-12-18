; Thread 1: USB PD preamble/SOP* detection, 4b5b decoding, framing, CRC-32, EOP
; Pins:
;   P1 (in): decoded bit from Thread 0
;   P2 (in): strobe from Thread 0 (0 between bits, 1 when bit valid)
;   P3..P7 (pp): 5-bit packet state register S (owned solely by Thread 1)
; Config1:
;   in_base=1, out_base=3, out_count=5, set_base=3, set_count=5,
;   threshold=16, crc_poly=0xEDB88320, crc_init=0xFFFFFFFF, crc_invert=1
;
; State S in P3..P7:
;   31    : Header
;   1..14 : Data Object half-words remaining (decrements to 0 -> CRC_low)
;   0     : CRC low 16 bits
;   16    : CRC high 16 bits (CRC low matched)
;   17    : CRC high 16 bits (CRC low failed)

; --- Page 0: Preamble & SOP* detection ---

wait_preamble:
        wait 0 pin 2            ; wait for strobe low (also syncs at startup)
        wait 1 pin 2            ; wait for next bit
        mov x, pins
        set y, 2
        and x, y                ; X = 2 if P1==1 else 0
        jmp !x wait_preamble    ; skip idle/post-EOP 0s and first 0 of preamble

saw_one:
        wait 0 pin 2
        wait 1 pin 2
        mov x, pins
        set y, 2
        and x, y
        jmp !x saw_one_zero     ; saw 1 then 0
        jmp saw_one             ; stay in saw_one

saw_one_zero:
        wait 0 pin 2
        wait 1 pin 2
        mov x, pins
        set y, 2
        and x, y
        jmp !x got_sync1_00     ; saw 1, 0, 0 -> first 2 bits of Sync-1 (00011)
        jmp saw_one             ; saw 1, 0, 1 -> still in preamble

got_sync1_00:
        set y, 2                ; skip remaining 3 bits of Sync-1 (0, 1, 1)
skip_s1:
        wait 0 pin 2
        wait 1 pin 2
        jmp y-- skip_s1

        mov isr, null
        set y, 14               ; read 15 bits: K2 (5), K3 (5), K4 (5)
sop_bits:
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1              ; shift P1 into ISR (LSB first)
        jmp y-- sop_bits
        in null, 1              ; bits 14..0 = {K4[4:0], K3[4:0], K2[4:0]}

        mov x, isr              ; bit 0 = K2[0], bit 1 = K2[1]
        in null, 6              ; bit 0 = K3[1]
        mov osr, isr            ; save K3[1] in bit 0 of OSR

        set y, 1
        and y, x                ; Y = K2[0]
        jmp !y sop_k2_0
        mov x, osr
        set y, 1
        and x, y                ; X = K3[1]
        jmp !x sop_3
        set x, 4                ; Kind 4: SOP''_Debug
        jmp push_sop
sop_3:
        set x, 3                ; Kind 3: SOP'_Debug
        jmp push_sop
sop_k2_0:
        set y, 2
        and y, x                ; Y = K2[1]
        jmp !y sop_0_or_1
        set x, 2                ; Kind 2: SOP''
        jmp push_sop
sop_0_or_1:
        mov x, osr
        set y, 1
        and x, y                ; Kind 0: SOP (0), Kind 1: SOP' (1)
push_sop:
        mov isr, null
        in x, 16
        push                    ; push SOP* kind (0..4)
        mov crc, null           ; reset CRC-32 to 0xFFFFFFFF
        set pins, 31            ; S = 31 (Header)
        set page, 1
        jmp read_word

; --- Page 1: Read 16-bit word (4 x 4b5b symbols) into OSR ---

        .align
read_word:
        set x, 8
        mov isr, null
        in x, 4                 ; ISR = 0x8000 (sentinel in nibble 3)
        mov osr, isr            ; OSR = 0x8000

nibble_loop:
        mov isr, null
        set y, 4                ; read 5 line bits (b0..b4)
sym_bits:
        wait 0 pin 2
        wait 1 pin 2
        in pins, 1
        jmp y-- sym_bits
        in null, 11             ; ISR = S_lsb = (b4,b3,b2,b1,b0) in bits 4..0
        mov x, isr

        ; 4b5b decode S_lsb -> 4-bit nibble in X (without touching OSR or CRC):
        ; 0x0 is 11110 (30). For all others, approx = (b4,b3,b2,b0) is exact
        ; except when b1==0 and not (b4 and b3) (0x1, 0x2, 0x3), where b4,b3 clear.
        set y, 30
        jmp x!=y dec_not0
        set x, 0
        jmp dec_done
dec_not0:
        set y, 2
        and y, x                ; test b1
        jmp !y dec_b1_0
        jmp dec_pack
dec_b1_0:
        not y, x                ; bits 4,3 both 0 iff b4=1 and b3=1 (0xE, 0xF)
        set x, 24
        and y, x
        mov x, isr              ; restore S_lsb
        jmp !y dec_pack
        set y, 5                ; 0x1, 0x2, 0x3: keep only b2 and b0
        and x, y
dec_pack:
        mov isr, null
        in x, 5                 ; ISR = (b4,b3,b2,b1,b0) << 11
        in null, 13             ; ISR = (b4,b3,b2) in bits 2..0
        mov y, isr
        mov isr, null
        in x, 1                 ; ISR = b0 << 15
        in y, 3                 ; ISR = (b4,b3,b2,b0) << 12
        in null, 12             ; ISR = (b4,b3,b2,b0) in bits 3..0
        mov x, isr
dec_done:
        ; Shift decoded nibble X into top of OSR; check if sentinel 8 was in low nibble
        mov y, osr              ; Y = old OSR
        mov isr, null
        in y, 16                ; ISR = old OSR
        in x, 4                 ; ISR = (old OSR >> 4) | (X << 12)
        mov osr, isr            ; OSR = updated partial/complete word
        set x, 15
        and y, x                ; low nibble of old OSR: 8 on 4th nibble, 0 earlier
        jmp !y nibble_loop

        set page, 2
        jmp dispatch_word

; --- Page 2: Packet state machine, CRC-32 feed/check, EOP ---

        .align
dispatch_word:
        ; Read state S from P3..P7 into X (OSR holds completed 16-bit word)
        mov y, pins
        mov isr, null
        in y, 8
        in null, 11
        mov x, isr              ; X = S (0..31)

        set y, 31
        jmp x!=y not_header

        ; S == 31: Header
        mov y, osr
        mov isr, null
        in y, 16
        push                    ; push Header (also clears ISR)

        ; Extract NDO = (Header >> 12) & 7
        in y, 16
        in null, 12
        mov x, isr
        set y, 7
        and x, y                ; X = NDO (0..7)

        ; Next state S = 2 * NDO (0 -> CRC_low; 2..14 -> Data half-words)
        mov isr, null
        in null, 1
        in x, 3
        in null, 12
        mov x, isr
        mov pins, x
        jmp feed_crc

not_header:
        jmp !x state_crc_low    ; S == 0: CRC low 16 bits

        set y, 16
        jmp x!=y not_crc_hi_ok
        ; S == 16: CRC high 16 bits (CRC low matched)
        mov x, osr
        mov y, crc              ; computed CRC high 16 bits
        jmp x!=y pkt_crc_fail
        set x, 0                ; CRC PASS
        jmp consume_eop

not_crc_hi_ok:
        set y, 17
        jmp x!=y state_data
        ; S == 17: CRC high 16 bits (CRC low failed) -> fall through to pkt_crc_fail

pkt_crc_fail:
        set x, 1                ; CRC FAIL
consume_eop:
        set y, 4                ; consume 5 bits of EOP
eop_loop:
        wait 0 pin 2
        wait 1 pin 2
        jmp y-- eop_loop
        wait 0 pin 2            ; wait for EOP ending edge (Thread 0 drops strobe)
        mov isr, null
        in x, 16
        push                    ; push CRC verdict (0x0000 or 0x0001)
        set page, 0
        jmp wait_preamble
        .page 2

state_data:
        ; S is 1..14: Data Object half-word
        jmp x-- dec_s           ; X = S - 1 (always taken)
dec_s:
        mov pins, x             ; save S - 1 (becomes 0 -> CRC_low)
        mov y, osr
        mov isr, null
        in y, 16
        push                    ; push Data Object half-word

feed_crc:
        set y, 15
crc_loop:
        out null, 1             ; feed 1 bit (LSB first) into CRC-32
        jmp y-- crc_loop
go_read_word:
        set page, 1
        jmp read_word
        .page 2

state_crc_low:
        mov x, osr
        mov y, crc              ; computed CRC low 16 bits (freezes CRC, shifts high down)
        jmp x!=y crc_low_bad
        set pins, 16            ; S = 16 (CRC high, low OK)
        jmp go_read_word
crc_low_bad:
        set pins, 17            ; S = 17 (CRC high, low FAILED)
        jmp go_read_word
