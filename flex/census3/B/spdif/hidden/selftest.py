#!/usr/bin/env python3
"""Checks the judge (accept.py). No chip firmware is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.words must give the words of the task sheet's own
   example (KIT/TASK.md), and the sheet must print them and the host-words
   sentence.
2. The results. For every entry of ideal_rx.FAULTS it builds a stand-in
   hand-in folder whose `pe_sim` is a wrapper script around ideal_rx.py (a
   receiver written in Python that reads the judge's stimulus file and
   prints "rx" lines; not chip firmware), runs accept.py on it from end to
   end exactly as on a real hand-in, and compares the verdict with the one
   that entry must get.
3. The RATE line, against the judge's own cases.
4. The hand-in rules: run_args.txt with every allowed flag is accepted, with
   any other flag, a mode that drives P0, or a wrong -thread1 is refused.
5. The real simulator, with a one-instruction program that loops on itself
   (not S/PDIF firmware), on thread 0 alone and with the same program as
   spdif_t1.s on thread 1: the command line and the stimulus file must be
   accepted, and every case must fail cleanly with no words pushed.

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

KIT = os.environ.get("SPDIF_KIT", "/Users/tavelarocque/census3-kits/spdif")
NCASES = 17
IDLE = "; Not S/PDIF firmware: one instruction that loops on itself.\nidle:   jmp idle\n"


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
    with open(os.path.join(d, "spdif.s"), "w") as f:
        f.write("; placeholder: the stand-in simulator never reads this file\n")
    if t1:
        with open(os.path.join(d, "spdif_t1.s"), "w") as f:
            f.write("; placeholder\n")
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

    with open(os.path.join(KIT, "TASK.md")) as f:
        sheet = " ".join(f.read().split())
    example = accept.words(0x123456, 0, 1, 0, False, "B") + accept.words(0xFEDCBA, 1, 0, 1, True, "W")
    expect(example == [0x3456, 0x2212, 0xDCBA, 0x1DFE]
           and "gives the four words 0x3456, 0x2212, 0xDCBA, 0x1DFE" in sheet
           and "The host sends only the words defined above. All line coding, framing and timing must be done by the firmware." in sheet,
           "interface: the sheet's example gives 0x3456, 0x2212, 0xDCBA, 0x1DFE, and the sheet says so")

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        print()
        print("%-10s %-4s %-8s %-6s %-7s %s" % ("result", "seed", "expected", "judge", "failed", "what it is"))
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
                              and not any("stimulus:" in l or "judge:" in l for l in failed))
                ok = consistent and passed == should_pass
                wrong += not ok
                print("%-10s %-4d %-8s %-6s %-7s %s%s"
                      % (fault, seed, "pass" if should_pass else "fail", "pass" if passed else "fail",
                         "%d/%d" % (len(failed), len(cases)), what, "" if ok else "   <-- WRONG VERDICT"))
                if not ok or (not should_pass and seed == seeds[0]):
                    for l in (failed[:1] if ok else lines + run.stderr.splitlines()):
                        print("        " + l[:200])
                if fault == "none":
                    case = accept.cases_for(seed)[-1]
                    want = "RATE bytes=%d cycles=%d" % (3 * len(case.reported),
                                                       case.changes[-1][0] - case.reported[0].first)
                    expect(rates == [want], "seed %d: %s, as the last case's own stimulus gives"
                           % (seed, rates[0] if rates else "no RATE line"))
        print()
        for n, (text, good, t1) in enumerate([
                ("-mode 0=in -config clkdiv=1\n", True, False),
                ("\n", True, False),
                ("-mo 0=in -mode 1=pp\n", True, False),
                ("-sampler pin=0,blank=5,sample=2,wrap=14 -bypass 0x01\n", True, False),
                ("-thread1 spdif_t1.s -config1 clkdiv=1\n", True, True),
                ("-thread1 spdif_t1.s\n", False, False),
                ("-thread1 other.s\n", False, True),
                ("-mode 0=pp\n", False, False),
                ("-mode 0=od\n", False, False),
                ("-mode 0x0=pp\n", False, False),
                ("-mode +0=od\n", False, False),
                ("-mode 00=pp\n", False, False),
                ("-mode 0=PP\n", False, False),
                ("-mode 8=pp\n", False, False),
                ("-mode 1=xx\n", False, False),
                ("-mode 0=IN -mode 2=Od\n", True, False),
                ("-mode 0=in -stimulus other.txt\n", False, False),
                ("-s pin=0\n", False, False),
                ("-mode 0=in -cycles 5\n", False, False),
                ("-mode 0=in -inputs ff\n", False, False),
                ("-mode 0=in -tx words.txt\n", False, False),
                ("-mode 0=in -tx1 words.txt\n", False, False),
                ("-lines 1\n", False, False),
                ("-c clkdiv=1\n", False, False),
                ("-mode 0=in\n-config clkdiv=1\n", False, False),
                ("-mode\n", False, False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n, t1=t1)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r%s: %s" % (text, " (spdif_t1.s present)" if t1 else "",
                                             "accepted" if good else lines[0][:100]))
        for name, args, t1 in (("real_pe_sim_idle", "-mode 0=in\n", False),
                               ("real_pe_sim_idle_t1", "-thread1 spdif_t1.s -bypass 0x01\n", True)):
            d = os.path.join(parent, name)
            os.mkdir(d)
            sim = os.path.join(d, "pe_sim")
            with open(sim, "w") as f:
                f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
            os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write(args)
            for prog in ("spdif.s",) + (("spdif_t1.s",) if t1 else ()):
                with open(os.path.join(d, prog), "w") as f:
                    f.write(IDLE)
            run, lines = judge(d, seeds[0], env)
            cases = [l for l in lines if l.startswith("case ")]
            expect(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == NCASES
                   and all("FAIL: rx: 0 words pushed" in l for l in cases)
                   and not any(l.startswith("RATE") for l in lines) and not run.stderr.strip(),
                   "real pe_sim, idle program, run_args %r: every case fails cleanly, no RATE line (%s)"
                   % (args.strip(), cases[0][:90] if cases else run.stdout[:100] + run.stderr[:100]))
    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
