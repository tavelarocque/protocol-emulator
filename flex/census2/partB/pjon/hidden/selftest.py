#!/usr/bin/env python3
"""Checks the judge (accept.py) for the PJON over PJDL sender. No chip
firmware is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface and the example. accept.tx_words must turn the task
   sheet's example packet into the words printed in the sheet
   (../../kits/pjon/TASK.md); accept.packet_bytes into the 8 bytes it
   prints; the first 13 transitions in the sheet's table, its count of 50
   and its frame length of 26100 must be the judge's ideal; the sheet's CRC
   check value must be what both the judge's CRC8 and the generator's
   (written as the chip's CRC register would run) give.
2. The waveforms. For every waveform in ideal_wave.FAULTS it builds a
   stand-in hand-in folder whose `pe_sim` is a wrapper script around
   ideal_wave.py (an ideal waveform generator, not chip firmware), runs
   accept.py on it from end to end exactly as on a real hand-in, and
   compares the verdict with the one that waveform must get. The stand-in
   reads the judge's TX words back into packets by the task sheet's rules,
   in its own code, and makes the header, length and CRCs itself, so a
   judge that built the words or the wanted bytes wrongly would fail the
   ideal waveform.
3. The RATE line, against the ideal generator's own edges.
4. The hand-in rules: run_args.txt with a flag other than -config and
   -mode, or without -mode 0=pp, is refused.
5. The real simulator, with a program that is not PJON firmware (one
   instruction that loops on itself, leaving P0 high from reset): the
   command line and the word file must be accepted, and every case must
   fail cleanly.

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

KIT = os.path.join(HERE, "..", "..", "kits", "pjon")
EXAMPLE = (35, 7, [0xA5, 0x3C])
N_CASES = 15


def stand_in(parent, fault, run_args="-mode 0=pp\n", name=None):
    d = os.path.join(parent, name or fault)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" -B "%s" --fault %s "$@"\n'
                % (sys.executable, os.path.join(HERE, "ideal_wave.py"), fault))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "pjon.s"), "w") as f:
        f.write("; placeholder: the stand-in simulator never reads this file\n")
    return d


def real_sim_folder(parent, name, program, run_args="-mode 0=pp\n"):
    d = os.path.join(parent, name)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "pjon.s"), "w") as f:
        f.write(program)
    return d


def judge(d, seed, env):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True, env=env)
    return run, run.stdout.splitlines()


def sheet_table_offsets(sheet):
    """The transitions the sheet's example table lists, in order, up to the
    row that ends with '...'."""
    out, inside = [], False
    for line in sheet.splitlines():
        if line.startswith("| Part | Transitions at"):
            inside = True
            continue
        if not inside:
            continue
        if not line.startswith("|"):
            break
        if "---" in line:
            continue
        out += [int(n) for n in re.findall(r"\b(\d+) \(", line.split("|")[2])]
    return out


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
    words = accept.tx_words([EXAMPLE])
    text = ", ".join("0x%04X" % w for w in words)
    expect(words == [0x0223, 0x0007, 0x00A5, 0x003C] and ("the four words " + text) in sheet,
           "interface: the sheet's example gives the words printed in the sheet (%s)" % text)
    expect(ideal_wave.parse(accept.tx_words([(0, 1, [9]), (254, 254, list(range(9)))]))
           == [(0, 1, [9]), (254, 254, list(range(9)))],
           "interface: the generator reads the judge's words back into the same packets")
    pb = accept.packet_bytes(EXAMPLE)
    btext = " ".join("0x%02X" % b for b in pb)
    expect(btext in sheet and pb == ideal_wave.packet(*EXAMPLE, "ideal"),
           "example: the packet's bytes are those printed in the sheet (%s), and the generator's" % btext)
    expect(accept.crc8(b"123456789") == 0xC2 == ideal_wave.crc8_register(b"123456789")
           and "`123456789` is 0xC2" in sheet,
           "CRC8: the sheet's check value 0xC2 is the judge's and the generator's")
    table = sheet_table_offsets(raw)
    ideal = accept.ideal_offsets(EXAMPLE)
    expect(len(table) == 13 and table == ideal[:13] and len(ideal) == 50
           and "has 50 transitions" in sheet and accept.frame_length(EXAMPLE) == 26100
           and "26100 cycles" in sheet and ideal[-1] == 25840 and "since 25840" in sheet
           and "pad at 23160" in sheet and 23160 in ideal,
           "example: the sheet's table and counts are the judge's ideal (%s)" % table)
    gen = ideal_wave.frame_edges(0, pb, "ideal")[0]
    expect([c for c, _ in gen] == ideal, "example: the generator's edges are the judge's ideal")

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        print()
        print("%-16s %-4s %-8s %-6s %-7s %-8s %-7s"
              % ("waveform", "seed", "expected", "judge", "cases", "waveform", "decoder"))
        print("%-16s %-4s %-8s %-6s %-7s %-8s %-7s" % ("", "", "", "", "failed", "check", "check"))
        for fault, should_pass in ideal_wave.FAULTS.items():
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
                              and not any("judge:" in l for l in failed))
                ok = consistent and passed == should_pass
                wrong += not ok
                print("%-16s %-4d %-8s %-6s %-7s %-8s %-7s%s"
                      % (fault, seed, "pass" if should_pass else "fail",
                         "pass" if passed else "fail",
                         "%d/%d" % (len(failed), len(cases)),
                         "objects" if any("waveform:" in l for l in failed) else "-",
                         "objects" if any("decoder:" in l for l in failed) else "-",
                         "" if ok else "   <-- WRONG VERDICT"))
                if not ok:
                    sys.stdout.write(run.stdout + run.stderr)
                if fault == "ideal":
                    last_case = accept.cases_for(seed)[-1][1]
                    e = [c for c, _ in ideal_wave.waveform(accept.tx_words(last_case), "ideal")]
                    want = "RATE bytes=%d cycles=%d" % (sum(len(p[2]) for p in last_case), e[-1] - e[0])
                    expect(rates == [want], "seed %d: %s, as the generator's edges give"
                           % (seed, rates[0] if rates else "no RATE line"))
        print()
        for n, (text, good) in enumerate([("-mode 0=pp -config clkdiv=20\n", True),
                                          ("-mo 0=pp\n", True),
                                          ("-config clkdiv=20\n", False),
                                          ("-mode 0=od\n", False),
                                          ("-mode 0=pp -tx other.txt\n", False),
                                          ("-mode 0=pp -t other.txt\n", False),
                                          ("-mode 0=pp -cycles 5\n", False),
                                          ("-mode 0=pp -inputs ff\n", False),
                                          ("-mode 0=pp -stimulus s.txt\n", False),
                                          ("-mode 0=pp -c clkdiv=1\n", False),
                                          ("-mode 0=pp\n-config clkdiv=1\n", False),
                                          ("-mode\n", False)]):
            d = stand_in(parent, "ideal", run_args=text, name="args%d" % n)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r: %s" % (text, "accepted" if good else lines[0][:90]))
        # The real simulator, with a program that is not PJON firmware.
        d = real_sim_folder(parent, "real_idle_high",
                            "; Not PJON firmware: one instruction that loops on itself.\n"
                            "idle:   jmp idle\n")
        run, lines = judge(d, seeds[0], env)
        cases = [l for l in lines if l.startswith("case ")]
        said = "FAIL: waveform: P0 is not driven low by cycle 100"
        expect(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == N_CASES
               and all(said in l for l in cases)
               and not any(l.startswith("RATE") for l in lines) and not run.stderr.strip(),
               "real pe_sim, a program that never drives P0: every case fails cleanly, no RATE line (%s)"
               % (cases[0][:110] if cases else run.stdout[:100] + run.stderr[:100]))
    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
