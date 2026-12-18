#!/usr/bin/env python3
"""Checks the judge (accept.py). No chip firmware is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. The judge's example case must give the words of the task
   sheet's own example (KIT/TASK.md), and the sheet must print them, its
   CRC, its edges, and the host-words sentence.
2. The results. For every entry of ideal_rx.FAULTS it builds a stand-in
   hand-in folder whose `pe_sim` is a wrapper script around ideal_rx.py (a
   receiver written in Python that reads the judge's stimulus file and
   prints "rx" lines; not chip firmware), runs accept.py on it from end to
   end exactly as on a real hand-in, and compares the verdict with the one
   that entry must get.
3. The RATE line, against the judge's own cases.
4. The hand-in rules: every flag the sheet allows is accepted, anything
   else, and P0 made an output, is refused.
5. The real simulator, with a one-instruction program that loops on itself
   (not J1850 firmware), alone and with the same on thread 1: the command
   line, the stimulus file and the -thread1 path must be accepted, and
   every case must fail cleanly with no words pushed.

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

KIT = os.environ.get("J1850_KIT", "/Users/tavelarocque/census3-kits/j1850_vpw_rx")
NAME = accept.NAME
NCASES = 18
T1 = NAME + "_t1.s"


def stand_in(parent, fault, run_args="", name=None, t1=False):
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
        with open(os.path.join(d, T1), "w") as f:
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

    with open(os.path.join(KIT, "TASK.md")) as f:
        sheet = " ".join(f.read().split())
    ex = accept.example_case()
    words = [w for w, _, _, _ in ex.expected]
    shown = ", ".join("0x%04X" % w for w in words)
    expect(words == [0x48, 0x6B, 0x10, 0x41, 0x0D, 0x32, 0x0100] and shown in sheet
           and "The host sends only the words defined above. All line coding, framing and timing must be done by the firmware." in sheet,
           "interface: the sheet's example gives %s, and the sheet says so, and the host-words sentence" % shown)
    expect(accept.crc8(b"123456789") == 0x4B and "0x4B" in sheet and ex.frames[0].sent[-1] == 0xBA
           and "48 6B 10 41 0D 32 BA" in sheet,
           "interface: CRC-8 check value 0x4B, the example's CRC byte 0xBA, both in the sheet")
    fr = ex.frames[0]
    edges = [c for c, _ in ex.changes[1:]]
    table = "| %d |" % fr.rise
    expect(fr.rise == 10000 and fr.byte_ends[0] == 19680 and fr.last == 66400 and table in sheet
           and "19680" in sheet and "66400" in sheet and "69200" in sheet and fr.last + accept.DEADLINE == 69200 and "76400" in sheet
           and edges[:10] == [10000, 12000, 12640, 13280, 13920, 15200, 16480, 17760, 18400, 19680],
           "interface: the sheet's example edges (SOF at 10000, first byte over at 19680, last edge "
           "66400, words due by 69200, run of 76400 cycles)")

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        print()
        print("%-9s %-4s %-8s %-6s %-7s %s" % ("result", "seed", "expected", "judge", "failed", "what it is"))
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
                print("%-9s %-4d %-8s %-6s %-7s %s%s"
                      % (fault, seed, "pass" if should_pass else "fail", "pass" if passed else "fail",
                         "%d/%d" % (len(failed), len(cases)), what, "" if ok else "   <-- WRONG VERDICT"))
                if not ok or (not should_pass and seed == seeds[0]):
                    for l in (failed[:1] if ok else lines + run.stderr.splitlines()):
                        print("        " + l[:220])
                if fault == "none":
                    case = accept.cases_for(seed)[-1]
                    want = "RATE bytes=%d cycles=%d" % (sum(len(f.sent) - 1 for f in case.frames),
                                                         case.frames[-1].last - case.frames[0].rise)
                    expect(rates == [want], "seed %d: %s, as the last case's own stimulus gives"
                           % (seed, rates[0] if rates else "no RATE line"))
        print()
        for n, (text, good, t1) in enumerate([
                ("", True, False),
                ("-config clkdiv=1\n", True, False),
                ("-mode 0=in -mode 1=pp -mode 2=od\n", True, False),
                ("-mo 3=pp -sa pin=0,prescale=10 -by 0x01\n", True, False),
                ("-sampler enable=0 -bypass 0x01 -config clkdiv=2,threshold=8\n", True, False),
                ("-thread1 %s -config1 clkdiv=2\n" % T1, True, True),
                ("-th ./%s\n" % T1, True, True),
                ("-stimulus other.txt\n", False, False),
                ("-s other.txt\n", False, False),
                ("-cycles 5\n", False, False),
                ("-inputs 0xff\n", False, False),
                ("-tx words.txt\n", False, False),
                ("-tx1 words.txt\n", False, False),
                ("-lines\n", False, False),
                ("-help\n", False, False),
                ("-mode 0=pp\n", False, False),
                ("-mode 0=od\n", False, False),
                ("-mode 0x0=pp\n", False, False),
                ("-mode +0=od\n", False, False),
                ("-mode 0=PP\n", False, False),
                ("-mode 00=pp\n", False, False),
                ("-mode ' 0=pp'\n", False, False),
                ("-mode 0=Od\n", False, False),
                ("-mode 0=IN -mode 1=PP\n", True, False),
                ("-c clkdiv=1\n", False, False),
                ("-conf clkdiv=1\n", False, False),
                ("-thread1 other.s\n", False, True),
                ("-thread1 %s\n" % T1, False, False),
                ("-mode 1=pp\n-config clkdiv=1\n", False, False),
                ("-mode\n", False, False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n, t1=t1)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r%s: %s" % (text, " (with %s)" % T1 if t1 else "",
                                              "accepted" if good else lines[0][:100]))
        for label, args, t1 in (("alone", "-mode 0=in\n", False),
                                ("with thread 1", "-thread1 %s -config1 clkdiv=3\n" % T1, True)):
            d = os.path.join(parent, "real_pe_sim_" + label.replace(" ", "_"))
            os.mkdir(d)
            sim = os.path.join(d, "pe_sim")
            with open(sim, "w") as f:
                f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
            os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write(args)
            for fname in [NAME + ".s"] + ([T1] if t1 else []):
                with open(os.path.join(d, fname), "w") as f:
                    f.write("; Not J1850 firmware: one instruction that loops on itself.\n"
                            "idle:   jmp idle\n")
            run, lines = judge(d, seeds[0], env)
            cases = [l for l in lines if l.startswith("case ")]
            expect(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == NCASES
                   and all("FAIL: rx: 0 words pushed" in l for l in cases)
                   and not any(l.startswith("RATE") for l in lines) and not run.stderr.strip(),
                   "real pe_sim, idle program %s: every case fails cleanly, no RATE line (%s)"
                   % (label, cases[0][:110] if cases else run.stdout[:100] + run.stderr[:100]))
    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
