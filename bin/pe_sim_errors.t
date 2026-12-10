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
