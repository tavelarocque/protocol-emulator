; TCKC on P0, TMSC on P1. Build OAC/EC/CP in OSR during startup.
.side_set 1
        set x, 12       side 1
        in x, 4         side 1
        set x, 8        side 1
        in x, 4         side 1
        in null, 8      side 1
        mov osr, isr    side 1
        mov isr, null   side 1
        set y, 3        side 1
w_out:
        set x, 29       side 1 [4]
w_in:
        jmp x-- w_in    side 1 [7]
        jmp y-- w_out   side 1 [1]
        set x, 3        side 1 [2]
        set y, 2        side 0 [1]
r0_dl:
        jmp y-- r0_dl   side 0 [5]
        set y, 2        side 1 [1]
r0_dh:
        jmp y-- r0_dh   side 1 [5]

; Reset escape, then five ones and idle.
esc8:
        set pins, 0     side 1 [7]
        set y, 4        side 1 [1]
e8_d1:
        jmp y-- e8_d1   side 1 [5]
        set pins, 1     side 1 [7]
        set y, 4        side 1
e8_d2:
        jmp y-- e8_d2   side 1 [5]
        jmp x-- esc8    side 1
        set x, 4        side 0 [1]
        jmp p9_low      side 0
p9_loop:
        nop             side 0 [2]
p9_low:
        set y, 2        side 0 [1]
p9_dl:
        jmp y-- p9_dl   side 0 [4]
        set y, 2        side 1
p9_dh:
        jmp y-- p9_dh   side 1 [4]
        jmp x-- p9_loop side 1 [3]
        set y, 2        side 0
        set pins, 0     side 0 [3]
p14_dl:
        jmp y-- p14_dl  side 0 [4]
        set y, 2        side 1 [1]
p14_dh:
        jmp y-- p14_dh  side 1 [5]
        set x, 2        side 0 [2]
        set y, 2        side 0 [1]
p15_dl:
        jmp y-- p15_dl  side 0 [4]
        set y, 2        side 1 [1]
p15_dh:
        jmp y-- p15_dh  side 1 [5]

; Selection escape followed by OAC, EC and CP.
esc6:
        set pins, 1     side 1 [7]
        set y, 4        side 1 [1]
e6_d1:
        jmp y-- e6_d1   side 1 [5]
        set pins, 0     side 1 [7]
        set y, 4        side 1
e6_d2:
        jmp y-- e6_d2   side 1 [5]
        jmp x-- esc6    side 1
        set x, 11       side 0
        jmp oac_bit     side 0
oac_loop:
        nop             side 0 [1]
oac_bit:
        out pins, 1     side 0
        set y, 2        side 0 [1]
oac_dl:
        jmp y-- oac_dl  side 0 [4]
        set y, 2        side 1
oac_dh:
        jmp y-- oac_dh  side 1 [4]
        jmp x-- oac_loop side 1 [3]
        set page, 1     side 0
        set pins, 1     side 0
        set x, 15       side 0
        jmp p34_low     side 0
.align
p34_loop:
        nop             side 0 [3]
p34_low:
        set y, 2        side 0
p34_dl:
        jmp y-- p34_dl  side 0 [4]
        set y, 2        side 1
p34_dh:
        jmp y-- p34_dh  side 1 [4]
        jmp x-- p34_loop side 1 [3]
        set y, 2        side 0
        set pins, 0     side 0 [3]
p50_dl:
        jmp y-- p50_dl  side 0 [4]
        set y, 2        side 1 [1]
p50_dh:
        jmp y-- p50_dh  side 1 [5]
        set y, 2        side 0
        set pins, 1     side 0 [3]
p51_dl:
        jmp y-- p51_dl  side 0 [4]
        nop             side 1 [1]

; Unpack n and the IR selector during TDO high. Stall here on empty.
next_scan:
        pull            side 1
        out x, 6        side 1
        out null, 7     side 1
        out y, 1        side 1
        jmp !y dr_build side 1
        set y, 7        side 1
        in y, 3         side 1
        set y, 15       side 1
        in y, 4         side 1
        set y, 22       side 1
        in y, 5         side 1
        in null, 4      side 1
        mov osr, isr    side 1
        mov isr, null   side 1
        set y, 11       side 1
        jmp hdr_loop    side 1 [2]

; Reuse the DR prefix as the trailer when X is zero.
dr_build:
        set y, 15       side 1
        in y, 4         side 1
        set y, 22       side 1
        in y, 5         side 1
        in null, 7      side 1
        mov osr, isr    side 1
        mov isr, null   side 1
        set y, 8        side 1
        nop             side 1 [2]
        nop             side 1 [1]
hdr_loop:
        nop             side 0
        out pins, 1     side 0 [7]
        nop             side 0 [7]
        nop             side 0 [2]
        jmp y-- hdr_hi  side 1
        jmp !x next_scan side 1
        set page, 2     side 1
        jmp shift_setup side 1
.page 1
hdr_hi:
        nop             side 1 [7]
        nop             side 1 [7]
        nop             side 1 [1]
        jmp hdr_loop    side 1
.align

; Split scans above 16 bits. Invert TDI once per word.
shift_setup:
        jmp x-- dec_m   side 1
dec_m:
        set y, 16       side 1
        and y, x        side 1
        jmp !y one_chunk side 1
        pull            side 1
        mov y, osr      side 1
        not y           side 1
        mov osr, y      side 1
        set y, 15       side 1
        jmp shift_pad   side 1 [2]
one_chunk:
        pull            side 1
        mov y, osr      side 1
        not y           side 1
        mov osr, y      side 1
        mov y, x        side 1
        set x, 0        side 1
        jmp !y last_bit_pad side 1
        jmp y-- shift_pad side 1
shift_pad:
        nop             side 1 [2]
        nop             side 1

; Three slots per packet. Release TMSC in slot three and read TDO.
shift_tms0_loop:
        nop             side 0
        out pins, 1     side 0 [7]
        nop             side 0 [7]
        nop             side 0 [2]
        nop             side 1 [7]
        nop             side 1 [7]
        nop             side 1 [2]
        nop             side 1
        nop             side 0
        set pins, 0     side 0 [7]
        nop             side 0 [7]
        nop             side 0 [2]
        nop             side 1 [7]
        nop             side 1 [7]
        nop             side 1 [2]
        nop             side 1
        nop             side 0
        set pins, 1     side 0 [7]
        nop             side 0 [7]
        nop             side 0 [2]
        in pins, 1      side 1
        jmp y-- shift_more side 1
        jmp !x last_bit_from_loop side 1
        push            side 1
        set y, 16       side 1
        xor x, y        side 1
        jmp one_chunk   side 1 [1]
shift_more:
        nop             side 1 [7]
        nop             side 1 [7]
        nop             side 1
        jmp shift_tms0_loop side 1
last_bit_from_loop:
        nop             side 1 [7]
        nop             side 1 [3]
last_bit_pad:
        nop             side 1 [2]
        set page, 3     side 1
        jmp last_bit    side 1
.align

; Exit with TMS high and return the final partial word.
last_bit:
        nop             side 0
        out pins, 1     side 0 [7]
        nop             side 0 [7]
        nop             side 0 [2]
        nop             side 1 [7]
        nop             side 1 [7]
        nop             side 1 [2]
        nop             side 1
        nop             side 0
        set pins, 1     side 0 [7]
        nop             side 0 [7]
        nop             side 0 [2]
        nop             side 1 [7]
        nop             side 1 [7]
        nop             side 1 [2]
        nop             side 1
        nop             side 0
        set pins, 1     side 0 [7]
        nop             side 0 [7]
        nop             side 0 [2]
        in pins, 1      side 1
        push            side 1
        nop             side 1 [2]
        set page, 1     side 1
        jmp dr_build    side 1
