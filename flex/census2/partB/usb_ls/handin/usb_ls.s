; usb_ls.s - INCOMPLETE placeholder (see notes.md).
; It only drains the host's words and keeps OE# high, so it never
; drives the bus. The real packet engine was designed but not finished.
start:  set pins, 1        ; OE# high (set_base=2, set_count=1)
loop:   pull               ; take a host word and discard it
        jmp loop
