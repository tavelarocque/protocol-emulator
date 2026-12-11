; Compact JTAG (IEEE 1149.7) OScan1 probe firmware
; Pins: P0 = TCKC (push-pull, side-set), P1 = TMSC (open-drain, set/out/in)
; Clock: 50 MHz (clkdiv = 1), 50 cycles per TCKC period (25 low, 25 high)

.side_set 1

; ======================================================================
; Page 0: Startup wait, Reset escape, JScan0 reset, Selection escape,
;         OAC (1100b), EC (1000b), CP (0000b)
; ======================================================================

; Preload OAC/EC/CP bits (0x008C, LSB first) into OSR during initial wait
        set x, 12       side 1      ; 1 cyc: OAC = 1100b
        in x, 4         side 1      ; 1 cyc: ISR = 0xC000
        set x, 8        side 1      ; 1 cyc: EC = 1000b
        in x, 4         side 1      ; 1 cyc: ISR = 0x8C00
        in null, 8      side 1      ; 1 cyc: ISR = 0x008C (CP = 0000b)
        mov osr, isr    side 1      ; 1 cyc: OSR = 0x008C
        mov isr, null   side 1      ; 1 cyc: clear ISR (7 cycles so far)

; Wait remaining 992 cycles so first TCKC fall executes at cycle 999 (shows at 1000)
        set y, 3        side 1      ; 1 cyc (total 8)
w_out:
        set x, 29       side 1 [4]  ; 5 cyc
w_in:
        jmp x-- w_in    side 1 [7]  ; 30 * 8 = 240 cyc
        jmp y-- w_out   side 1 [1]  ; 2 cyc -> 247/iter * 4 = 988 (total 996)
        set x, 3        side 1 [2]  ; 3 cyc (total 999), X = 3 for 8-edge escape

; Periods 0..8: Reset escape (TCKC falls 1000, rises 1025, 8 TMSC edges 1050..1400)
        set y, 2        side 0      ; 1 cyc: TCKC falls at 1000 (TMSC is 1)
r0_dl:
        jmp y-- r0_dl   side 0 [7]  ; 24 cyc -> low = 25
        set y, 2        side 1      ; 1 cyc: TCKC rises at 1025
r0_dh:
        jmp y-- r0_dh   side 1 [7]  ; 24 cyc -> high = 25
esc8:
        set pins, 0     side 1 [7]  ; 8 cyc: TMSC -> 0 at 1050, 1150, 1250, 1350
        set y, 4        side 1 [1]  ; 2 cyc
e8_d1:
        jmp y-- e8_d1   side 1 [7]  ; 40 cyc -> 50 cyc
        set pins, 1     side 1 [7]  ; 8 cyc: TMSC -> 1 at 1100, 1200, 1300, 1400
        set y, 4        side 1      ; 1 cyc
e8_d2:
        jmp y-- e8_d2   side 1 [7]  ; 40 cyc
        jmp x-- esc8    side 1      ; 1 cyc -> 50 cyc

; Periods 9..13: five bits of 1 (JTAG reset in JScan0, 1450..1650)
        set x, 4        side 0 [1]  ; 2 cyc: TCKC falls at 1450
        jmp p9_low      side 0      ; 1 cyc
p9_loop:
        nop             side 0 [2]  ; 3 cyc: TCKC falls at 1500..1650
p9_low:
        set y, 2        side 0 [3]  ; 4 cyc
p9_dl:
        jmp y-- p9_dl   side 0 [5]  ; 18 cyc -> low = 25
        set y, 2        side 1      ; 1 cyc: TCKC rises
p9_dh:
        jmp y-- p9_dh   side 1 [6]  ; 21 cyc
        jmp x-- p9_loop side 1 [2]  ; 3 cyc -> high = 25

; Period 14: one bit of 0 (to Run-Test/Idle, falls 1700)
        set y, 2        side 0      ; 1 cyc: TCKC falls at 1700
        set pins, 0     side 0 [2]  ; 3 cyc: TMSC -> 0 at 1701
p14_dl:
        jmp y-- p14_dl  side 0 [6]  ; 21 cyc -> low = 25
        set y, 2        side 1      ; 1 cyc: TCKC rises at 1725
p14_dh:
        jmp y-- p14_dh  side 1 [7]  ; 24 cyc -> high = 25

; Periods 15..21: Selection escape (falls 1750, rises 1775, 6 TMSC edges 1800..2050)
        set x, 2        side 0 [2]  ; 3 cyc: TCKC falls at 1750, X = 2 (3 pairs)
        set y, 2        side 0      ; 1 cyc
p15_dl:
        jmp y-- p15_dl  side 0 [6]  ; 21 cyc -> low = 25
        set y, 2        side 1      ; 1 cyc: TCKC rises at 1775
p15_dh:
        jmp y-- p15_dh  side 1 [7]  ; 24 cyc -> high = 25
esc6:
        set pins, 1     side 1 [7]  ; 8 cyc: TMSC -> 1 at 1800, 1900, 2000
        set y, 4        side 1 [1]  ; 2 cyc
e6_d1:
        jmp y-- e6_d1   side 1 [7]  ; 40 cyc -> 50 cyc
        set pins, 0     side 1 [7]  ; 8 cyc: TMSC -> 0 at 1850, 1950, 2050
        set y, 4        side 1      ; 1 cyc
e6_d2:
        jmp y-- e6_d2   side 1 [7]  ; 40 cyc
        jmp x-- esc6    side 1      ; 1 cyc -> 50 cyc

; Periods 22..33: OAC (0,0,1,1), EC (0,0,0,1), CP (0,0,0,0) from OSR (0x008C)
        set x, 11       side 0      ; 1 cyc: TCKC falls at 2100 (12 periods)
        jmp oac_bit     side 0      ; 1 cyc
oac_loop:
        nop             side 0 [1]  ; 2 cyc: TCKC falls at 2150..2650
oac_bit:
        out pins, 1     side 0      ; 1 cyc: TMSC updates at F+2
        set y, 2        side 0      ; 1 cyc
oac_dl:
        jmp y-- oac_dl  side 0 [6]  ; 21 cyc -> low = 25
        set y, 2        side 1      ; 1 cyc: TCKC rises
oac_dh:
        jmp y-- oac_dh  side 1 [6]  ; 21 cyc
        jmp x-- oac_loop side 1 [2] ; 3 cyc -> high = 25

; Period 34 start (OScan1 Packet 0 nTDI, falls 2700) and switch to Page 1
        set page, 1     side 0      ; 1 cyc: TCKC falls at 2700
        set pins, 1     side 0      ; 1 cyc: TMSC -> 1 at 2701
        set x, 15       side 0      ; 1 cyc: 16 periods of 1 (p34..p49)
        jmp p34_low     side 0      ; 1 cyc

; ======================================================================
; Page 1: OScan1 Packets 0..5, Scan Dispatcher, Header & Trailer Emitter
; ======================================================================
.align

; Periods 34..49: Packets 0..4 (TMS=1) + Packet 5 nTDI (all TMSC = 1)
p34_loop:
        nop             side 0 [3]  ; 4 cyc: TCKC falls at 2750..3450
p34_low:
        set y, 2        side 0 [2]  ; 3 cyc
p34_dl:
        jmp y-- p34_dl  side 0 [5]  ; 18 cyc -> low = 25
        set y, 2        side 1      ; 1 cyc: TCKC rises
p34_dh:
        jmp y-- p34_dh  side 1 [6]  ; 21 cyc
        jmp x-- p34_loop side 1 [2] ; 3 cyc -> high = 25

; Period 50: Packet 5 TMS = 0 (falls 3500)
        set y, 2        side 0      ; 1 cyc: TCKC falls at 3500
        set pins, 0     side 0 [2]  ; 3 cyc: TMSC -> 0 at 3501
p50_dl:
        jmp y-- p50_dl  side 0 [6]  ; 21 cyc -> low = 25
        set y, 2        side 1      ; 1 cyc: TCKC rises at 3525
p50_dh:
        jmp y-- p50_dh  side 1 [7]  ; 24 cyc -> high = 25

; Period 51: Packet 5 TDO = released (falls 3550, rises 3575)
        set y, 2        side 0      ; 1 cyc: TCKC falls at 3550
        set pins, 1     side 0 [2]  ; 3 cyc: TMSC -> 1 at 3551
p51_dl:
        jmp y-- p51_dl  side 0 [6]  ; 21 cyc -> low = 25
        nop             side 1 [1]  ; t=0..1: TCKC rises at 3575

; Scan dispatcher: entered at t=2 of previous TDO high half
; If no more scans, pull stalls forever with TCKC=1, TMSC=1
next_scan:
        pull            side 1      ; t=2: load scan header word
        out x, 6        side 1      ; t=3: X = n (1..32)
        out null, 7     side 1      ; t=4: skip bits 6..12
        out y, 1        side 1      ; t=5: Y = bit 13 (0=DR, 1=IR)
        jmp !y dr_build side 1      ; t=6: DR -> dr_build at t=7

; IR header: 4 packets (TMS=1,1,0,0; nTDI=1) = 12 periods (0x0B7F LSB first)
        set y, 7        side 1      ; t=7
        in y, 3         side 1      ; t=8
        set y, 15       side 1      ; t=9
        in y, 4         side 1      ; t=10
        set y, 22       side 1      ; t=11
        in y, 5         side 1      ; t=12
        in null, 4      side 1      ; t=13: ISR = 0x0B7F
        mov osr, isr    side 1      ; t=14
        mov isr, null   side 1      ; t=15
        set y, 11       side 1      ; t=16: 12 periods
        jmp hdr_loop    side 1 [7]  ; t=17..24 -> hdr_loop at t=25

; DR header (X=n) or scan trailer (X=0): 3 packets (TMS=1,0,0) = 9 periods (0x016F)
dr_build:
        set y, 15       side 1      ; t=7
        in y, 4         side 1      ; t=8
        set y, 22       side 1      ; t=9
        in y, 5         side 1      ; t=10
        in null, 7      side 1      ; t=11: ISR = 0x016F
        mov osr, isr    side 1      ; t=12
        mov isr, null   side 1      ; t=13
        set y, 8        side 1      ; t=14: 9 periods
        nop             side 1 [7]  ; t=15..22
        nop             side 1 [1]  ; t=23..24 -> hdr_loop at t=25

; Emit Y+1 TCKC periods shifting bits from OSR to TMSC
hdr_loop:
        nop             side 0      ; 1 cyc: TCKC falls at F
        out pins, 1     side 0 [7]  ; 8 cyc: TMSC updates at F+1
        nop             side 0 [7]  ; 8 cyc
        nop             side 0 [7]  ; 8 cyc -> low = 25
        jmp y-- hdr_hi  side 1      ; t=0: TCKC rises at R
        jmp !x next_scan side 1     ; t=1: if X==0, trailer done -> next_scan at t=2
        set page, 2     side 1      ; t=2: header done -> enter Shift engine on Page 2
        jmp shift_setup side 1      ; t=3 -> shift_setup at t=4

.page 1
hdr_hi:
        nop             side 1 [7]  ; t=1..8
        nop             side 1 [7]  ; t=9..16
        nop             side 1 [6]  ; t=17..23
        jmp hdr_loop    side 1      ; t=24 -> hdr_loop at t=25

; ======================================================================
; Page 2: Shift-DR / Shift-IR Engine (all TMS=0 shift packets)
; ======================================================================
.align

; Entered at t=4 with X = n (1..32), ISR empty
shift_setup:
        jmp x-- dec_m   side 1      ; t=4: X = m = n - 1 (0..31), always taken
dec_m:
        set y, 16       side 1      ; t=5
        and y, x        side 1      ; t=6: test bit 4 (n >= 17)
        jmp !y one_chunk side 1     ; t=7: if n <= 16, go to one_chunk at t=8

; Two chunks (n >= 17): pull and invert word 1, run 16 bits with TMS=0
        pull            side 1      ; t=8
        mov y, osr      side 1      ; t=9
        not y           side 1      ; t=10
        mov osr, y      side 1      ; t=11: OSR = ~TDI_word_1
        set y, 15       side 1      ; t=12: 16 bits
        jmp shift_pad   side 1 [2]  ; t=13..15 -> shift_pad at t=16

; Final chunk (n <= 16, or chunk 2 of n >= 17): entered at t=8 with X = count_tms0 (0..15)
one_chunk:
        pull            side 1      ; t=8
        mov y, osr      side 1      ; t=9
        not y           side 1      ; t=10
        mov osr, y      side 1      ; t=11: OSR = ~TDI_word
        mov y, x        side 1      ; t=12: Y = count_tms0 (0..15)
        set x, 0        side 1      ; t=13: X = 0 marks final chunk
        jmp !y last_bit_pad side 1  ; t=14: if 0 TMS=0 bits, go to last_bit_pad at t=15
        jmp y-- shift_pad side 1    ; t=15: Y = count_tms0 - 1 -> shift_pad at t=16

shift_pad:
        nop             side 1 [7]  ; t=16..23
        nop             side 1      ; t=24 -> shift_tms0_loop at t=25

; Shift Y+1 OScan1 packets with TMS=0, shifting nTDI from OSR and sampling TDO into ISR
shift_tms0_loop:
        ; nTDI period
        nop             side 0      ; 1 cyc: TCKC falls
        out pins, 1     side 0 [7]  ; 8 cyc: TMSC = ~TDI at F+1
        nop             side 0 [7]  ; 8 cyc
        nop             side 0 [7]  ; 8 cyc -> low = 25
        nop             side 1 [7]  ; 8 cyc: TCKC rises
        nop             side 1 [7]  ; 8 cyc
        nop             side 1 [7]  ; 8 cyc
        nop             side 1      ; 1 cyc -> high = 25
        ; TMS = 0 period
        nop             side 0      ; 1 cyc: TCKC falls
        set pins, 0     side 0 [7]  ; 8 cyc: TMSC = 0 at F+1
        nop             side 0 [7]  ; 8 cyc
        nop             side 0 [7]  ; 8 cyc -> low = 25
        nop             side 1 [7]  ; 8 cyc: TCKC rises
        nop             side 1 [7]  ; 8 cyc
        nop             side 1 [7]  ; 8 cyc
        nop             side 1      ; 1 cyc -> high = 25
        ; TDO period
        nop             side 0      ; 1 cyc: TCKC falls
        set pins, 1     side 0 [7]  ; 8 cyc: release TMSC at F+1
        nop             side 0 [7]  ; 8 cyc
        nop             side 0 [7]  ; 8 cyc -> low = 25
        in pins, 1      side 1      ; t=0: TCKC rises, sample TDO
        jmp y-- shift_more side 1   ; t=1: more bits in this chunk?
        jmp !x last_bit_from_loop side 1 ; t=2: if final chunk, go to last_bit
        ; Chunk 1 done (X holds 16..31): push word 1, clear bit 4, run chunk 2
        push            side 1      ; t=3: push word 1 (16 bits)
        set y, 16       side 1      ; t=4
        xor x, y        side 1      ; t=5: X = (n - 16) - 1
        jmp one_chunk   side 1 [1]  ; t=6..7 -> one_chunk at t=8

shift_more:
        nop             side 1 [7]  ; t=2..9
        nop             side 1 [7]  ; t=10..17
        nop             side 1 [5]  ; t=18..23
        jmp shift_tms0_loop side 1  ; t=24 -> shift_tms0_loop at t=25

last_bit_from_loop:
        nop             side 1 [7]  ; t=3..10
        nop             side 1 [3]  ; t=11..14 -> last_bit_pad at t=15

last_bit_pad:
        nop             side 1 [7]  ; t=15..22
        set page, 3     side 1      ; t=23
        jmp last_bit    side 1      ; t=24 -> last_bit at t=25

; ======================================================================
; Page 3: Final Shift Packet (TMS=1 to Exit1) and Push Final RX Word
; ======================================================================
.align

last_bit:
        ; nTDI period
        nop             side 0      ; 1 cyc: TCKC falls
        out pins, 1     side 0 [7]  ; 8 cyc: TMSC = ~TDI at F+1
        nop             side 0 [7]  ; 8 cyc
        nop             side 0 [7]  ; 8 cyc -> low = 25
        nop             side 1 [7]  ; 8 cyc: TCKC rises
        nop             side 1 [7]  ; 8 cyc
        nop             side 1 [7]  ; 8 cyc
        nop             side 1      ; 1 cyc -> high = 25
        ; TMS = 1 period (Exit1-DR / Exit1-IR)
        nop             side 0      ; 1 cyc: TCKC falls
        set pins, 1     side 0 [7]  ; 8 cyc: TMSC = 1 at F+1
        nop             side 0 [7]  ; 8 cyc
        nop             side 0 [7]  ; 8 cyc -> low = 25
        nop             side 1 [7]  ; 8 cyc: TCKC rises
        nop             side 1 [7]  ; 8 cyc
        nop             side 1 [7]  ; 8 cyc
        nop             side 1      ; 1 cyc -> high = 25
        ; TDO period
        nop             side 0      ; 1 cyc: TCKC falls
        set pins, 1     side 0 [7]  ; 8 cyc: release TMSC at F+1
        nop             side 0 [7]  ; 8 cyc
        nop             side 0 [7]  ; 8 cyc -> low = 25
        in pins, 1      side 1      ; t=0: TCKC rises, sample final TDO bit
        push            side 1      ; t=1: push final RX word (X is already 0)
        nop             side 1 [2]  ; t=2..4
        set page, 1     side 1      ; t=5
        jmp dr_build    side 1      ; t=6 -> dr_build at t=7 (emits trailer, then next_scan)
