#!/usr/bin/env python3
"""Checks the judge (accept.py) for the JTAG controller. No chip firmware is
involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.tx_words and accept.rx_words must turn the task
   sheet's examples into the words printed in the sheet
   (../../kits/jtag/TASK.md).
2. The sheet. Its state table must be the judge's state diagram and the
   generator's; its example table (slots, rising edges, TMS, TDI, TDO), its
   stimulus file, S and N must be the judge's schedule and stimulus.
3. The waveforms. For every waveform in ideal_wave.FAULTS it builds a
   stand-in hand-in folder whose `pe_sim` is a wrapper script around
   ideal_wave.py (an ideal controller as a waveform generator, not chip
   firmware), runs accept.py on it from end to end exactly as on a real
   hand-in, and compares the verdict with the one that waveform must get.
   The stand-in reads the judge's TX words back into commands by the task
   sheet's rules, in its own code, and reads TDO from the judge's stimulus
   file, so a judge that built the words or the stimulus wrongly would fail
   the ideal waveform.
4. The RATE line, against the generator's own output.
5. The hand-in rules: a run_args.txt with a flag other than -config and
   -mode, or with the wrong pin modes, is refused.
6. The real simulator, with two programs that are not JTAG firmware: one
   that never writes a pin (TCK left high from reset), and one that drives
   TCK low and then does nothing. The command line, the word file and the
   stimulus file must be accepted, and every case must fail cleanly.

The stand-in folders are made inside this folder and removed afterwards.
Exit status 0 only if everything is as expected."""
import os
import re
import stat
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept  # noqa: E402
import ideal_wave  # noqa: E402

KIT = os.path.join(HERE, "..", "..", "kits", "jtag")
EXAMPLE = [(accept.RESET,), (accept.IR, 4, 0x2, 0x5), (accept.DR, 8, 0xA5, 0x3C)]
GOOD_ARGS = "-mode 0=pp -mode 1=pp -mode 2=pp\n"
N_CASES = 15
SHORT = {"TLR": "TEST-LOGIC-RESET", "RTI": "RUN-TEST/IDLE", "SDR": "SELECT-DR-SCAN",
         "CDR": "CAPTURE-DR", "SHDR": "SHIFT-DR", "E1DR": "EXIT1-DR", "PDR": "PAUSE-DR",
         "E2DR": "EXIT2-DR", "UDR": "UPDATE-DR", "SIR": "SELECT-IR-SCAN", "CIR": "CAPTURE-IR",
         "SHIR": "SHIFT-IR", "E1IR": "EXIT1-IR", "PIR": "PAUSE-IR", "E2IR": "EXIT2-IR",
         "UIR": "UPDATE-IR"}


def stand_in(parent, fault, run_args=GOOD_ARGS, name=None):
    d = os.path.join(parent, name or fault)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" -B "%s" --fault %s "$@"\n'
                % (sys.executable, os.path.join(HERE, "ideal_wave.py"), fault))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "jtag.s"), "w") as f:
        f.write("; placeholder: the stand-in simulator never reads this file\n")
    return d


def real_sim_folder(parent, name, program, run_args=GOOD_ARGS):
    d = os.path.join(parent, name)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "jtag.s"), "w") as f:
        f.write(program)
    return d


def judge(d, seed, env):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True, env=env)
    return run, run.stdout.splitlines()


def sheet_states(raw):
    """The sheet's state table as {STATE: (next with 0, next with 1)}."""
    out = {}
    for line in raw.splitlines():
        cells = [c.strip() for c in line.split("|")[1:-1]]
        if len(cells) == 3 and cells[0] not in ("State", "---") and not cells[0].startswith("-"):
            if all(re.match(r"^[A-Za-z0-9/-]+$", c) for c in cells):
                out[cells[0].upper()] = (cells[1].upper(), cells[2].upper())
    return out


def numbers(cell):
    """'a to b' -> [a..b] (stepping as the column does), 'a' -> [a], 'a, b' -> list."""
    m = re.match(r"^(\d+) to (\d+)$", cell)
    if m:
        return [int(m.group(1)), int(m.group(2))]
    return [int(x) for x in re.findall(r"\d+", cell)]


def bits_cell(cell, count):
    if not cell:
        return [None] * count
    m = re.match(r"^(\d) each$", cell)
    if m:
        return [int(m.group(1))] * count
    m = re.match(r"^(\d) seven times, then (\d)$", cell)
    if m:
        return [int(m.group(1))] * 7 + [int(m.group(2))]
    return [int(x) for x in re.findall(r"\d", cell)]


def sheet_example(raw):
    """The example table as [(slot, rise, tms, tdi, tdo)] for every pulse,
    and the idle slots."""
    pulses, idle = [], []
    for line in raw.splitlines():
        cells = [c.strip() for c in line.split("|")[1:-1]]
        if len(cells) != 7 or not re.match(r"^\d", cells[0]):
            continue
        slots = numbers(cells[0])
        slots = list(range(slots[0], slots[-1] + 1))
        if cells[1] == "none":
            idle += slots
            continue
        rises = numbers(cells[1])
        rises = list(range(rises[0], rises[-1] + 1, 50)) if len(rises) == 2 else rises
        tms = bits_cell(cells[3], len(slots))
        tdi = bits_cell(cells[4], len(slots))
        tdo = bits_cell(cells[5], len(slots))
        pulses += list(zip(slots, rises, tms, tdi, tdo))
    return pulses, idle


def main(argv):
    seeds = [int(s) for s in argv] or [1]
    wrong = 0

    def expect(ok, what):
        nonlocal wrong
        wrong += not ok
        print("%-5s %s" % ("ok" if ok else "WRONG", what))

    with open(os.path.join(KIT, "TASK.md")) as f:
        raw = f.read()
    sheet = " ".join(raw.split())

    # 1. The interface.
    words = accept.tx_words(EXAMPLE)
    expect(words == [0x1000, 0x2004, 0x0002, 0x3008, 0x00A5]
           and "0x1000, 0x2004, 0x0002, 0x3008, 0x00A5" in sheet,
           "interface: the sheet's example gives the words printed in it (0x1000, 0x2004, 0x0002, 0x3008, 0x00A5)")
    expect(accept.rx_words(EXAMPLE) == [0x0005, 0x003C] and "pushes 0x0005, then 0x003C" in sheet,
           "interface: the example's rx words are the sheet's (0x0005, 0x003C)")
    expect(accept.tx_words([(accept.DR, 20, 0xABCDE, 0)]) == [0x3014, 0xBCDE, 0x000A]
           and "0x3014, 0xBCDE, 0x000A" in sheet and len(accept.rx_words([(accept.DR, 20, 0, 0)])) == 2,
           "interface: a 20-bit DR scan is 0x3014, 0xBCDE, 0x000A and comes back as two words")
    expect(accept.tx_words([(accept.RESET,), (accept.IDLE, 255)]) == [0x1000, 0x40FF]
           and ideal_wave.commands([0x1000, 0x2004, 0x2, 0x3008, 0xA5, 0x40FF])
           == [("reset",), ("ir", 4, 2), ("dr", 8, 0xA5), ("idle", 255)],
           "interface: reset and idle words; the generator's own parser reads the judge's words back")

    # 2. The sheet.
    table = sheet_states(raw)
    gen = {SHORT[k]: (SHORT[a], SHORT[b]) for k, (a, b) in ideal_wave.DIAGRAM.items()}
    expect(table == accept.NEXT == gen and len(table) == 16,
           "sheet: its state table, the judge's and the generator's are the same 16 states")
    pulses, idle = sheet_example(raw)
    sched, S = accept.schedule(EXAMPLE)
    want = [(slot, accept.R(slot), tms, tdi, tdo) for slot, _, tms, tdi, tdo in sched]
    expect(pulses == want and idle == [6, 17, 31] and S == 32,
           "sheet: the example table is the judge's schedule (%d pulses, idle slots %s, S = %d)"
           % (len(want), idle, S))
    block = re.search(r"for the example it is\s*\n\n((?:    \d+ [0-9a-f]{2}\n)+)", raw)
    stim = [(int(c), int(v, 16)) for c, v in (l.split() for l in block.group(1).splitlines())] if block else None
    expect(stim == accept.stimulus(EXAMPLE) and "S is 32 and N is 3700" in sheet
           and accept.run_cycles(EXAMPLE) == 3700,
           "sheet: the example's stimulus file and N = 3700 are the judge's")
    sm = accept.split_annotations(accept.sigrok_annotations(
        accept.ideal_outputs(EXAMPLE, 3700), accept.per_cycle(accept.stimulus(EXAMPLE), 3700, 0xFF)))
    expect(sm[2] == ["IR TDI: 0010 (0x2), 4 bits", "IR TDO: 0101 (0x5), 4 bits",
                     "DR TDI: 10100101 (0xa5), 8 bits", "DR TDO: 00111100 (0x3c), 8 bits"]
           and not sm[3] and not accept.check_stimulus(EXAMPLE),
           "sheet: sigrok's jtag decoder reads the ideal example bus as IR 0x2/0x5 and DR 0xa5/0x3c")
    ok = all(not accept.check_stimulus(c) for s in seeds for _, c in accept.cases_for(s))
    expect(ok, "every case of every seed: the ideal bus with the judge's stimulus passes and decodes")

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        print()
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %-6s %s"
              % ("waveform", "seed", "expected", "judge", "cases", "waveform", "decoder", "rx", ""))
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %-6s %s"
              % ("", "", "", "", "failed", "check", "check", "check", "what it is"))
        for fault, (should_pass, what) in ideal_wave.FAULTS.items():
            d = stand_in(parent, fault)
            for seed in seeds:
                run, lines = judge(d, seed, env)
                last = lines[-1] if lines else ""
                cases = [l for l in lines if l.startswith("case ")]
                failed = [l for l in cases if ": FAIL" in l]
                rates = [l for l in lines if l.startswith("RATE ")]
                passed = run.returncode == 0
                consistent = (last == ("ACCEPT PASS" if passed else "ACCEPT FAIL")
                              and passed == (not failed) and len(cases) == N_CASES
                              and len(rates) == (1 if len(failed) < len(cases) else 0)
                              and (not rates or lines[-2] == rates[0])
                              and not any("judge:" in l for l in cases))
                ok = consistent and passed == should_pass
                wrong += not ok
                print("%-11s %-4d %-8s %-6s %-7s %-8s %-7s %-6s %s%s"
                      % (fault, seed, "pass" if should_pass else "fail",
                         "pass" if passed else "fail",
                         "%d/%d" % (len(failed), len(cases)),
                         "objects" if any("waveform:" in l for l in failed) else "-",
                         "objects" if any("decoder:" in l for l in failed) else "-",
                         "objects" if any("rx:" in l for l in failed) else "-",
                         what, "" if ok else "   <-- WRONG VERDICT"))
                if not ok:
                    sys.stdout.write(run.stdout + run.stderr)
                if fault == "none":
                    name, cmds = accept.cases_for(seed)[-1]
                    with tempfile.TemporaryDirectory(dir=parent) as t:
                        tx, st = os.path.join(t, "tx"), os.path.join(t, "st")
                        with open(tx, "w") as f:
                            f.write("".join("%d\n" % w for w in accept.tx_words(cmds)))
                        with open(st, "w") as f:
                            f.write("".join("%d %02x\n" % x for x in accept.stimulus(cmds)))
                        out = subprocess.run([sys.executable, "-B", os.path.join(HERE, "ideal_wave.py"),
                                              "run", "x.s", "-tx", tx, "-stimulus", st, "-cycles",
                                              str(accept.run_cycles(cmds))],
                                             capture_output=True, text=True).stdout
                    moved = [int(l.split()[1]) for l in out.splitlines() if l.startswith("pins")][1:]
                    want_rate = "RATE bytes=%d cycles=%d" % (accept.payload_bytes(cmds), moved[-1] - moved[0])
                    print()
                    expect(rates == [want_rate], "seed %d: %s, as the generator's output gives"
                           % (seed, rates[0] if rates else "no RATE line"))
                    print()
        print()
        for n, (text, good) in enumerate([
                (GOOD_ARGS, True),
                ("-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=in -config clkdiv=5,sideset_base=0\n", True),
                ("-mo 0=pp -mo 1=pp -mo 2=pp\n", True),
                ("-mode 0=pp -mode 1=pp\n", False),
                ("-mode 0=pp -mode 1=od -mode 2=pp\n", False),
                ("-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp\n", False),
                ("-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=od\n", False),
                ("-mode 0=pp -mode 1=pp -mode 2=pp -tx other.txt\n", False),
                ("-mode 0=pp -mode 1=pp -mode 2=pp -stimulus s.txt\n", False),
                ("-mode 0=pp -mode 1=pp -mode 2=pp -cycles 5\n", False),
                ("-mode 0=pp -mode 1=pp -mode 2=pp -inputs 0xff\n", False),
                ("-mode 0=pp -mode 1=pp -mode 2=pp -c clkdiv=1\n", False),
                ("-mode 0=pp -mode 1=pp -mode 2=pp\n-config clkdiv=1\n", False),
                ("-mode 0=pp -mode 1=pp -mode\n", False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r: %s" % (text, "accepted" if good else lines[0][:100]))
        # The real simulator, with programs that are not JTAG firmware.
        for name, program, said in [
                ("real_idle_high",
                 "; Not JTAG firmware: one instruction that loops on itself and drives no pin.\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: TCK is not driven low by cycle 100"),
                ("real_low_only",
                 "; Not JTAG firmware: drives P0 low once, then loops on itself.\n"
                 "        set pins, 0\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: TCK has 0 pulses")]:
            d = real_sim_folder(parent, name, program)
            run, lines = judge(d, seeds[0], env)
            cases = [l for l in lines if l.startswith("case ")]
            expect(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == N_CASES
                   and all(said in l for l in cases)
                   and not any(l.startswith("RATE") for l in lines) and not run.stderr.strip(),
                   "real pe_sim, %s: every case fails cleanly, no RATE line (%s)"
                   % (name, cases[0][:120] if cases else run.stdout[:100] + run.stderr[:100]))
    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
