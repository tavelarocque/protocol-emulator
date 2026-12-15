Errors in a program, a flag or a file name print as one line naming the
file and the line, and pe_sim exits 1.

  $ cat > good.s <<'S'
  > loop:   set pins, 1
  >         jmp loop
  > S
  $ cat > bad.s <<'S'
  > loop:   set pins, 1
  >         bogus r9
  > S

A program that assembles still prints its words.

  $ ./pe_sim.exe asm good.s > /dev/null

  $ ./pe_sim.exe asm bad.s
  bad.s: line 2: cannot parse "bogus r9"
  [1]

  $ ./pe_sim.exe timing bad.s
  bad.s: line 2: cannot parse "bogus r9"
  [1]

  $ ./pe_sim.exe asm missing.s
  missing.s: No such file or directory
  [1]

  $ ./pe_sim.exe run bad.s -cycles 10
  pe_sim: bad.s: line 2: cannot parse "bogus r9"
  [1]

With two programs, the error names the one that failed.

  $ ./pe_sim.exe run good.s -thread1 bad.s -cycles 10
  pe_sim: bad.s: line 2: cannot parse "bogus r9"
  [1]

  $ ./pe_sim.exe run good.s -mode 9=pp -cycles 10
  pe_sim: -mode: pin 9 is not 0 to 7
  [1]

The other program can be the one that failed, too.

  $ ./pe_sim.exe run bad.s -thread1 good.s -cycles 10
  pe_sim: bad.s: line 2: cannot parse "bogus r9"
  [1]

Up to four programs, one to a thread; a thread cannot be skipped.

  $ ./pe_sim.exe run good.s -thread1 good.s -thread2 good.s -thread3 bad.s -cycles 10
  pe_sim: bad.s: line 2: cannot parse "bogus r9"
  [1]

  $ ./pe_sim.exe run good.s -thread1 good.s -thread3 good.s -cycles 10
  pe_sim: -thread3 needs -thread2
  [1]

  $ ./pe_sim.exe run good.s -config bogus=1 -cycles 10
  pe_sim: -config: unknown key bogus (keys: start, out_base, out_count, set_base, set_count, in_base, threshold, timeout_vector, timeout, sideset_base, sideset_count, clkdiv, out_msb_first, in_msb_first, autopull, autopush, crc_poly, crc_init, crc_invert, crc_in)
  [1]

  $ ./pe_sim.exe run good.s -inputs zz -cycles 10
  pe_sim: Int.of_string: "zz"
  [1]

A loop's declared period that cannot be read, or is not on a label's line.

  $ cat > period.s <<'S'
  > loop:   set pins, 1  ; @period bogus
  >         jmp loop
  > S
  $ ./pe_sim.exe asm period.s
  period.s: line 1: cannot read @period "bogus"
  [1]

  $ cat > period2.s <<'S'
  > loop:   set pins, 1
  >         jmp loop     ; @period 2
  > S
  $ ./pe_sim.exe timing period2.s
  period2.s: line 2: @period must be on a label's line
  [1]

A program longer than the program memory.

  $ for i in $(seq 257); do echo "        nop"; done > big.s
  $ ./pe_sim.exe asm big.s
  big.s: program does not fit: 257 instructions from address 0, program memory holds 256
  [1]
