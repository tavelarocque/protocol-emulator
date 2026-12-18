; Thread 1: USB PD framer, 4b5b decoder, CRC-32 checker, RX FIFO pusher
; Config: in_base=1, out_base=3, out_count=5, set_base=3, set_count=5,
;         threshold=16, crc_poly=0xEDB88320, crc_init=0xFFFFFFFF, crc_invert=1
; Pin modes: P1=pp, P2=pp (driven by T0), P3..P7=pp (5-bit state scratchpad of T1)
;
; STATE (stored on pins P3..P7):
;   15    = receiving Header
;   1..14 = receiving Data Object half-words (remaining count)
;   0     = receiving CRC low 16 bits
;   16    = receiving CRC high 16 bits (low 16 matched)
;   17    = receiving CRC high 16 bits (low 16 failed)

; =============================================================================
; PAGE 0: Startup, Preamble+Sync-1 sync, SOP* decode and kind push
; =============================================================================
start:
    set pins, 0         ; clear P3..P7
    wait 0 pin 2        ; wait for T0 to initialize P2=0

wait_sync_init:
    mov isr, null       ; build 0xC555 (11 preamble bits + Sync-1 00011)
    set x, 5
    in x, 4
    in x, 4
    in x, 4
    set x, 12
    in x, 4
    mov y, isr          ; Y = 0xC555
    mov isr, null       ; clear 16-bit sliding window

wait_sync:
    wait 1 pin 2        ; wait for bit strobe from T0
    in pins, 1          ; shift P1 into ISR[15] (LSB-first)
    mov x, isr          ; X = last 16 bits
    wait 0 pin 2        ; wait for strobe low
    jmp x!=y wait_sync  ; loop until 0xC555 matched (end of Sync-1)

    ; Read K2 (5 bits) -> save in OSR
    mov isr, null
    set y, 4
k2_loop:
    wait 1 pin 2
    in pins, 1
    wait 0 pin 2
    jmp y-- k2_loop
    in null, 11
    mov osr, isr        ; OSR = K2 (0..31)

    ; Read K3 (5 bits) -> X
    mov isr, null
    set y, 4
k3_loop:
    wait 1 pin 2
    in pins, 1
    wait 0 pin 2
    jmp y-- k3_loop
    in null, 11
    mov x, isr          ; X = K3 (0..31)

    ; Consume K4 (5 bits)
    set y, 4
k4_loop:
    wait 1 pin 2
    wait 0 pin 2
    jmp y-- k4_loop

    ; Decode SOP* kind (0..4) from K2 (OSR) and K3 (X)
    mov isr, x          ; ISR = K3
    mov x, osr          ; X = K2
    set y, 6            ; Sync-3
    jmp x!=y not_sop2
    set x, 2            ; SOP'' (Sync-1, Sync-3, Sync-1, Sync-3)
    jmp push_kind
not_sop2:
    set y, 24           ; Sync-1
    jmp x!=y is_debug
    mov x, isr          ; X = K3
    jmp x!=y is_sop1    ; Y is already 24
    set x, 0            ; SOP (Sync-1, Sync-1, Sync-1, Sync-2)
    jmp push_kind
is_sop1:
    set x, 1            ; SOP' (Sync-1, Sync-1, Sync-3, Sync-3)
    jmp push_kind
is_debug:
    mov x, isr          ; X = K3
    set y, 25           ; RST-2
    jmp x!=y is_dbg2
    set x, 3            ; SOP'_Debug (Sync-1, RST-2, RST-2, Sync-3)
    jmp push_kind
is_dbg2:
    set x, 4            ; SOP''_Debug (Sync-1, RST-2, Sync-3, Sync-2)

push_kind:
    mov isr, null
    in x, 16
    push                ; push SOP* kind word (0..4)
    mov crc, null       ; reset hardware CRC-32 to 0xFFFFFFFF
    set pins, 15        ; STATE = 15 (Header next)
    set page, 1
    jmp read_word

; =============================================================================
; PAGE 1: Read one 16-bit word (4x 4b5b symbols -> Y)
; =============================================================================
    .align
read_word:
    set x, 1
    mov isr, null
    in x, 4             ; ISR = 0x1000 (sentinel bit at bit 12)
    mov osr, isr        ; OSR = partial word + sentinel

nibble_loop:
    mov isr, null
    set y, 4
rw_b5:
    wait 1 pin 2
    in pins, 1
    wait 0 pin 2
    jmp y-- rw_b5
    in null, 11
    mov x, isr          ; X = 5-bit symbol S (0..31)

    ; 4b5b decode: 4 special cases (30->0, 9->1, 20->2, 21->3),
    ; other 12 nibbles: N = {S[4:2], S[0]}
    set y, 30
    jmp x!=y chk_9
    set x, 0
    jmp nib_done
chk_9:
    set y, 9
    jmp x!=y chk_20
    set x, 1
    jmp nib_done
chk_20:
    set y, 20
    jmp x!=y chk_21
    set x, 2
    jmp nib_done
chk_21:
    set y, 21
    jmp x!=y nib_general
    set x, 3
    jmp nib_done

nib_general:
    mov isr, x          ; ISR = S
    in null, 2          ; ISR[2:0] = S[4:2]
    mov y, isr          ; Y = S[4:2]
    mov isr, null
    in x, 1             ; ISR[15] = S[0]
    in y, 3             ; ISR[15:12] = {S[4:2], S[0]}
    in null, 12         ; ISR[3:0] = N
    mov x, isr          ; X = decoded nibble N (4..15)

nib_done:
    mov isr, osr        ; ISR = old partial word + sentinel
    in x, 4             ; shift right 4, insert N at ISR[15:12]
    mov x, osr          ; X = old partial word + sentinel
    mov osr, isr        ; OSR = new partial word
    set y, 1
    and x, y            ; bit 0 of old OSR is 1 iff this was nibble 3
    jmp !x nibble_loop

    mov y, osr          ; Y = completed 16-bit word
    set page, 2
    jmp dispatch

; =============================================================================
; PAGE 2: Word dispatch, Header and Data Object push + CRC-32 feed
; =============================================================================
    .align
dispatch:
    mov osr, y          ; save completed 16-bit word in OSR
    mov x, pins
    mov isr, x
    in null, 3
    mov x, isr          ; X = STATE (0..17)
    jmp !x go_crc_lo    ; STATE == 0 -> CRC low 16 bits
    set y, 16
    jmp x!=y chk_17
    set page, 3
    jmp do_crc_hi_ok    ; STATE == 16 -> CRC high (low matched)
    .page 2
chk_17:
    set y, 17
    jmp x!=y do_data_or_hdr
    set page, 3
    jmp do_crc_hi_fail  ; STATE == 17 -> CRC high (low failed)
    .page 2
go_crc_lo:
    set page, 3
    jmp do_crc_lo
    .page 2

do_data_or_hdr:
    ; Push 16-bit word (in OSR) to RX FIFO
    mov y, osr
    mov isr, null
    in y, 16
    push

    ; Feed 16 bits of OSR (LSB-first) into hardware CRC-32 (8x unrolled)
    set x, 1
crc_feed:
    out null, 1
    out null, 1
    out null, 1
    out null, 1
    out null, 1
    out null, 1
    out null, 1
    out null, 1
    jmp x-- crc_feed

    ; Re-read STATE from P3..P7 (Y still holds the 16-bit word)
    mov osr, y          ; save word in OSR (for Header NDO extraction)
    mov x, pins
    mov isr, x
    in null, 3
    mov x, isr          ; X = STATE (1..15)
    set y, 15
    jmp x!=y dec_data_cnt

    ; Header: NDO = (Header >> 12) & 7, next STATE = 2 * NDO
    mov isr, osr
    in null, 12         ; ISR[3:0] = Header[15:12]
    mov x, isr
    set y, 7
    and x, y            ; X = NDO (0..7)
    mov isr, null
    in x, 3             ; ISR[15:13] = NDO
    in null, 12         ; ISR = 2 * NDO (0..14)
    mov x, isr
    mov pins, x         ; STATE = 2 * NDO (0 -> CRC low, 2..14 -> Data)
    set page, 1
    jmp read_word
    .page 2

dec_data_cnt:
    jmp x-- dec_done    ; X = STATE - 1 (always taken since X >= 1)
dec_done:
    mov pins, x         ; STATE = STATE - 1 (0..13)
    set page, 1
    jmp read_word

; =============================================================================
; PAGE 3: CRC comparison, EOP consumption, verdict push
; =============================================================================
    .align
do_crc_lo:
    mov x, osr          ; X = received CRC low 16 bits
    mov y, crc          ; Y = computed CRC low 16 bits (shifts high down)
    jmp x!=y crc_lo_bad
    set pins, 16        ; low 16 matched -> STATE = 16
    set page, 1
    jmp read_word
    .page 3
crc_lo_bad:
    set pins, 17        ; low 16 failed -> STATE = 17
    set page, 1
    jmp read_word
    .page 3

do_crc_hi_ok:
    mov x, osr          ; X = received CRC high 16 bits
    mov y, crc          ; Y = computed CRC high 16 bits
    jmp x!=y do_crc_hi_fail
    set x, 0            ; CRC OK -> 0x0000
    jmp finish_pkt
do_crc_hi_fail:
    set x, 1            ; CRC FAIL -> 0x0001

finish_pkt:
    set y, 4            ; consume 5 bits of EOP
eop_loop:
    wait 1 pin 2
    wait 0 pin 2
    jmp y-- eop_loop
    mov isr, null
    in x, 16
    push                ; push CRC verdict word (0x0000 or 0x0001)
    set page, 0
    jmp wait_sync_init
