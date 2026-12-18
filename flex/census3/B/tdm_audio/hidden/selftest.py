#!/usr/bin/env python3
"""Checks the judge (accept.py). No chip firmware is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. The judge's own build of the task sheet's example must
   give the sheet's stimulus lines, words, cycles and deadlines, sigrok
   must read it as the sheet says, and the sheet must print the host-words
   sentence.
2. The stream. For seeds 1 to 40 (and those given), every case's stimulus
   must be read by sigrok as the slots the judge put in, and no run may be
   longer than the sheet says (about 100,000 cycles).
3. The results. For every entry of ideal_rx.FAULTS it builds a stand-in
   hand-in folder whose `pe_sim` is a wrapper script around ideal_rx.py (a
   receiver written in Python that reads the judge's stimulus and TX
   files and prints "rx" lines; not chip firmware), runs accept.py on it
   from end to end exactly as on a real hand-in, and compares the verdict
   with the one that entry must get.
4. The RATE line, against the judge's own cases.
5. The hand-in rules: run_args.txt with every flag the sheet allows is
   accepted; with any other flag, a pin P0 to P2 made an output, or a
   -thread1 that names another file or a missing one, it is refused.
6. The real simulator, with a one-instruction program that loops on
   itself (not TDM firmware), on thread 0 alone and with the same on
   thread 1: the command line and the files must be accepted, and every
   case must fail cleanly with no words pushed.

The stand-in folders are made inside this folder and removed afterwards.
Exit status 0 only if everything is as expected."""
import os
import stat
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept  # noqa: E402
import ideal_rx  # noqa: E402

KIT = os.environ.get("TDM_KIT", "/Users/tavelarocque/census3-kits/tdm_audio")
NCASES = 16
NAME = accept.NAME


def stand_in(parent, fault, run_args="-mode 0=in\n", name=None, t1=False):
    d = os.path.join(parent, name or fault)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" -B "%s" --fault %s "$@"\n'
                % (sys.executable, os.path.join(HERE, "ideal_rx.py"), fault))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, NAME + ".s"), "w") as f:
        f.write("; placeholder: the stand-in simulator never reads this file\n")
    if t1:
        with open(os.path.join(d, NAME + "_t1.s"), "w") as f:
            f.write("; placeholder: the stand-in simulator never reads this file\n")
    return d


def judge(d, seed, env):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True, env=env)
    return run, run.stdout.splitlines()


def main(argv):
    seeds = [int(s) for s in argv] or [1]
    wrong = 0

    def expect(ok, what):
        nonlocal wrong
        wrong += not ok
        print("%-5s %s" % ("ok" if ok else "WRONG", what))

    # 1. The interface.
    with open(os.path.join(KIT, "TASK.md")) as f:
        sheet = " ".join(f.read().split())
    ex1, ex2 = accept.example()(1), accept.example()(2)
    lines = ["%d %02x" % c for c in ex1.changes]
    expect(lines[:4] == ["0 00", "10 01", "25 00", "35 01"]
           and all(l in lines for l in ("200 02", "210 03", "225 04", "235 05"))
           and lines[-3:] == ["1800 04", "1810 05", "1825 00"]
           and all(x in sheet for x in ("0 00 10 01 25 00 35 01", "`200 02`, `210 03`, `225 04`",
                                        "`235 05`", "`1800 04`, `1810 05`, `1825 00`")),
           "interface: the example's stimulus lines are the sheet's")
    expect(accept.tx_word(1) == 0x0001 and accept.tx_word(2) == 0x0002
           and ex1.expected == [(0xA501, 610), (0x8000, 1410)]
           and ex2.expected == [(0xA501, 610), (0x3C69, 1010), (0x8000, 1410), (0x0FFF, 1810)]
           and ex1.deadline == 400 and ex1.cycles == 1825 + 400 + 400
           and "pushes the words 0xA501 and 0x8000: the first between cycles 610 and 1010, the second between cycles 1410 and 1810" in sheet
           and "it pushes 0xA501, 0x3C69, 0x8000 and 0x0FFF, the last between cycles 1810 and 2210" in sheet
           and "The host sends only the words defined above. All line coding, framing and timing must be done by the firmware." in sheet,
           "interface: the example's TX words, RX words, deadlines and cycles are the sheet's, and the sheet has the host-words sentence")
    anns = accept.sigrok_annotations(ex2)
    expect([(e, t) for _, e, t in anns] == [(610, "Channel 1: a501"), (1010, "Channel 2: 3c69"),
                                            (1410, "Channel 1: 8000"), (1810, "Channel 2: 0fff")]
           and not accept.check_stimulus(ex1),
           "interface: sigrok reads the example as the sheet says (%s)" % [t for _, _, t in anns])
    fast = accept.Case("x", accept.F_MAX, 0.4, 0, 1, 1, 1, 12, [[0]], None, accept.random.Random(0))
    slow = accept.Case("x", accept.F_MIN, 0.4, 0, 1, 1, 1, 3, [[0]], None, accept.random.Random(0))
    expect(fast.deadline == 260 and slow.deadline == 1562 and "from 260 cycles at 3.072 MHz to 1562 at 512 kHz" in sheet,
           "interface: the deadline range the sheet gives (260 to 1562 cycles)")

    # 2. The stream, on many seeds.
    longest, bad = 0, []
    for seed in sorted(set(range(1, 41)) | set(seeds)):
        for n, case in enumerate(accept.cases_for(seed)):
            longest = max(longest, case.cycles)
            errs = accept.check_stimulus(case)
            if errs:
                bad.append("seed %d case %d: %s" % (seed, n, errs[0]))
    expect(not bad, "stream: sigrok reads every case of seeds 1 to 40 as the slots put in%s"
           % ("" if not bad else ": " + bad[0]))
    expect(longest <= 100_000, "stream: the longest run is %d cycles (the sheet: up to about 100,000)" % longest)

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        # 3. The results, and 4. the RATE line.
        print()
        print("%-12s %-4s %-8s %-6s %-7s %s" % ("result", "seed", "expected", "judge", "failed", "what it is"))
        for fault, (should_pass, what) in ideal_rx.FAULTS.items():
            d = stand_in(parent, fault)
            for seed in seeds:
                run, lines = judge(d, seed, env)
                last = lines[-1] if lines else ""
                cases = [l for l in lines if l.startswith("case ")]
                failed = [l for l in cases if ": FAIL" in l]
                rates = [l for l in lines if l.startswith("RATE ")]
                passed = run.returncode == 0
                consistent = (last == ("ACCEPT PASS" if passed else "ACCEPT FAIL")
                              and passed == (not failed) and len(cases) == NCASES
                              and len(rates) == (1 if len(failed) < len(cases) else 0)
                              and (not rates or lines[-2] == rates[0])
                              and not any("stimulus:" in l or "judge:" in l or "simulator:" in l
                                          for l in failed))
                ok = consistent and passed == should_pass
                wrong += not ok
                print("%-12s %-4d %-8s %-6s %-7s %s%s"
                      % (fault, seed, "pass" if should_pass else "fail", "pass" if passed else "fail",
                         "%d/%d" % (len(failed), len(cases)), what, "" if ok else "   <-- WRONG VERDICT"))
                if not ok or (not should_pass and seed == seeds[0]):
                    for l in (failed[:1] if ok else lines + run.stderr.splitlines()):
                        print("        " + l[:220])
                if fault == "none":
                    case = accept.cases_for(seed)[-1]
                    moved = [c for c, _ in case.changes[1:]]
                    want = "RATE bytes=%d cycles=%d" % (2 * len(case.expected), moved[-1] - moved[0])
                    expect(rates == [want], "seed %d: %s, as the last case's own stimulus gives"
                           % (seed, rates[0] if rates else "no RATE line"))
        # 5. The hand-in rules.
        print()
        for n, (text, good, t1) in enumerate([
                ("-mode 0=in -config clkdiv=1\n", True, False),
                ("\n", True, False),
                ("-mo 1=in -mode 3=pp\n", True, False),
                ("-sampler pin=2,prescale=4 -bypass 0x07 -config in_base=2,autopush=1\n", True, False),
                ("-config clkdiv=1 -config1 clkdiv=1 -thread1 tdm_audio_t1.s\n", True, True),
                ("-th ./tdm_audio_t1.s -sa pin=0 -b 0x01\n", True, True),
                ("-mode 0=in -stimulus other.txt\n", False, False),
                ("-mode 0=in -s other.txt\n", False, False),
                ("-mode 0=in -cycles 5\n", False, False),
                ("-mode 0=in -inputs 0xff\n", False, False),
                ("-mode 0=in -tx words.txt\n", False, False),
                ("-mode 0=in -tx1 words.txt\n", False, False),
                ("-mode 0=in -c clkdiv=1\n", False, False),
                ("-lines\n", False, False),
                ("-help\n", False, False),
                ("-mode 0=in\n-config clkdiv=1\n", False, False),
                ("-mode\n", False, False),
                ("-mode 0=pp\n", False, False),
                ("-mode 2=od\n", False, False),
                ("-mode 0x0=pp\n", False, False),
                ("-mode +0=od\n", False, False),
                ("-mode 00=pp\n", False, False),
                ("-mode ' 1=pp'\n", False, False),
                ("-mode 2=PP\n", False, False),
                ("-mode 0x2=od\n", False, False),
                ("-mode +1=pp\n", False, False),
                ("-mode 3=xx\n", False, False),
                ("-mode 0=IN -mode 7=Od\n", True, False),
                ("-thread1 other.s\n", False, True),
                ("-thread1 tdm_audio_t1.s\n", False, False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n, t1=t1)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r: %s" % (text, "accepted" if good else lines[0][:100]))
        # 6. The real simulator, idle.
        for label, run_args, t1 in (("thread 0 only", "-mode 0=in -bypass 0x00\n", False),
                                    ("both threads", "-thread1 tdm_audio_t1.s -config1 clkdiv=1\n", True)):
            d = os.path.join(parent, "real_" + label.replace(" ", "_"))
            os.mkdir(d)
            sim = os.path.join(d, "pe_sim")
            with open(sim, "w") as f:
                f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
            os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write(run_args)
            idle = "; Not TDM firmware: one instruction that loops on itself.\nidle:   jmp idle\n"
            for fname in [NAME + ".s"] + ([NAME + "_t1.s"] if t1 else []):
                with open(os.path.join(d, fname), "w") as f:
                    f.write(idle)
            run, lines = judge(d, seeds[0], env)
            cases = [l for l in lines if l.startswith("case ")]
            expect(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == NCASES
                   and all("FAIL: rx: 0 words pushed" in l for l in cases)
                   and not any(l.startswith("RATE") for l in lines) and not run.stderr.strip(),
                   "real pe_sim, idle program, %s: every case fails cleanly, no RATE line (%s)"
                   % (label, cases[0][:110] if cases else run.stdout[:100] + run.stderr[:100]))
    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
