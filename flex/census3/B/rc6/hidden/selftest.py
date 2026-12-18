#!/usr/bin/env python3
"""Checks the judge (accept.py). No chip firmware is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.word_toggle and accept.word_data must give the
   words of the task sheet's own example (KIT/TASK.md), the sheet must print
   them and the host-words sentence, and the example frame's marks in the
   sheet must be the ones accept.py builds.
2. The results. For every entry of ideal_rx.FAULTS it builds a stand-in
   hand-in folder whose `pe_sim` is a wrapper script around ideal_rx.py (a
   receiver written in Python that reads the judge's stimulus file and
   prints "rx" lines; not chip firmware), runs accept.py on it from end to
   end exactly as on a real hand-in, and compares the verdict with the one
   that entry must get. A verdict must never come from the stimulus check.
3. The RATE line, against the judge's own last case.
4. The hand-in rules: good run_args.txt files are accepted, bad ones are
   refused as a setup failure.
5. The real simulator, once, with a one-instruction program that loops on
   itself (not RC-6 firmware): the command line and the stimulus file must
   be accepted, and every case must fail cleanly with no words pushed.

The stand-in folders are made inside this folder and removed afterwards.
Exit status 0 only if everything is as expected."""
import os
import re
import shutil
import stat
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept  # noqa: E402
import ideal_rx  # noqa: E402

KIT = os.environ.get("RC6_KIT", "/Users/tavelarocque/census3-kits/rc6")
NCASES = 16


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
    with open(os.path.join(d, "rc6.s"), "w") as f:
        f.write("; placeholder: the stand-in simulator never reads this file\n")
    if t1:
        with open(os.path.join(d, "rc6_t1.s"), "w") as f:
            f.write("; placeholder\n")
    return d


def judge(d, seed):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True)
    return run, run.stdout.splitlines()


def main(argv):
    seeds = [int(a) for a in argv[1:]] or [1]
    wrong = []

    print("== 1. interface")
    w = (accept.word_toggle(0), accept.word_data(0x2A, 0x5C))
    print("example words:", ["0x%04x" % x for x in w])
    if w != (0x0000, 0x2A5C):
        wrong.append("example words")
    sheet = open(os.path.join(KIT, "TASK.md")).read()
    for text in ("pushes 0x0000", "0x2A5C", "The host sends only the words defined above.\n"
                 "All line coding, framing and timing must be done by the firmware."):
        if text not in sheet:
            wrong.append("sheet lacks %r" % text)
    rows = re.findall(r"^\| (\d+) \| (\d+) \| (\d+) \| (\d+) \|", sheet, re.M)
    built = [(a, b, round(a * accept.UNIT_NOM), round(b * accept.UNIT_NOM))
             for a, b in accept.marks(0, 0x2A, 0x5C)]
    if [tuple(map(int, r)) for r in rows] != built:
        wrong.append("the sheet's example marks differ from accept.marks")
    print("sheet example marks agree with the judge:", [tuple(map(int, r)) for r in rows] == built)
    ex = accept.cases_for(1)[0]
    if [(c, l) for c, l in ex.changes[:5]] != [(0, 1), (5000, 0), (7667, 1), (8556, 0), (9000, 1)] \
            or ex.cycles != 38111:
        wrong.append("the sheet's example stimulus or N")

    print("== 2. results")
    box = tempfile.mkdtemp(prefix="selftest-", dir=HERE)
    try:
        for seed in seeds:
            for fault, want in ideal_rx.FAULTS.items():
                d = stand_in(box, fault, name="%s-%d" % (fault, seed))
                run, lines = judge(d, seed)
                verdict = "pass" if run.returncode == 0 and lines[-1] == "ACCEPT PASS" else "fail"
                cases = [l for l in lines if l.startswith("case ")]
                failed = [l for l in cases if ": FAIL" in l]
                stim = [l for l in cases if "stimulus:" in l or "judge:" in l]
                ok = verdict == want and len(cases) == NCASES and not stim
                print("seed %d %-8s want %s got %s (%d of %d cases failed)%s"
                      % (seed, fault, want, verdict, len(failed), len(cases), "" if ok else "  <-- WRONG"))
                if failed and want == "fail":
                    print("    e.g. " + failed[0][:230])
                if not ok:
                    wrong.append("seed %d fault %s" % (seed, fault))
                    print("\n".join("    " + l[:300] for l in lines[-6:]))
                if fault == "none":
                    # 3. the RATE line
                    last = accept.cases_for(seed)[-1]
                    moved = [c for c, _ in last.changes[1:]]
                    want_rate = "RATE bytes=%d cycles=%d" % (last.payload_bytes(), moved[-1] - moved[0])
                    have = [l for l in lines if l.startswith("RATE")]
                    print("    %s (expected %s)" % (have[0] if have else "no RATE", want_rate))
                    if have != [want_rate]:
                        wrong.append("RATE on seed %d" % seed)

        print("== 4. hand-in rules")
        good = ["", "-config clkdiv=4\n", "-mo 0=in -mode 1=in\n",
                "-sampler pin=0,blank=3,sample=1,wrap=7 -bypass 0x01\n",
                "-thread1 rc6_t1.s -config1 clkdiv=2\n", "-config timeout=3000,timeout_vector=5\n"]
        bad = ["-tx words.txt\n", "-tx1 words.txt\n", "-stimulus x\n", "-cycles 5\n", "-inputs 0xff\n",
               "-s x\n", "-c x\n", "-lines\n", "-help\n", "-mode 0=pp\n", "-mode 3=od\n",
               "-thread1 other.s\n", "-config\n", "-config clkdiv=4\n-mode 0=in\n"]
        for k, args in enumerate(good + bad + ["-thread1 rc6_t1.s\n"]):
            missing_t1 = k == len(good) + len(bad)
            d = stand_in(box, "none", run_args=args, name="args-%d" % k,
                         t1=("thread1" in args and not missing_t1))
            run, lines = judge(d, seeds[0])
            setup_fail = lines[0].startswith("setup: FAIL")
            should_pass = k < len(good)
            ok = (run.returncode == 0) if should_pass else (setup_fail and run.returncode != 0)
            print("%-48r %s%s" % (args, "accepted" if run.returncode == 0 else lines[0][:90],
                                  "" if ok else "  <-- WRONG"))
            if not ok:
                wrong.append("run_args %r" % args)

        print("== 5. the real simulator")
        d = os.path.join(box, "real")
        os.mkdir(d)
        shutil.copy(os.path.join(KIT, "pe_sim"), os.path.join(d, "pe_sim"))
        with open(os.path.join(d, "rc6.s"), "w") as f:
            f.write("idle: jmp idle\n")          # loops on itself: not RC-6 firmware
        with open(os.path.join(d, "run_args.txt"), "w") as f:
            f.write("-mode 0=in\n")
        run, lines = judge(d, seeds[0])
        cases = [l for l in lines if l.startswith("case ")]
        clean = all("0 words pushed, wanted" in l and "simulator:" not in l and "stimulus:" not in l
                    for l in cases)
        print("\n".join(lines[:2] + ["..."] + lines[-2:]))
        ok = len(cases) == NCASES and clean and run.returncode != 0 \
            and not any(l.startswith("RATE") for l in lines)
        print("real simulator: %s" % ("as expected" if ok else "WRONG"))
        if not ok:
            wrong.append("real simulator")
    finally:
        shutil.rmtree(box)

    print("SELFTEST " + ("PASS" if not wrong else "FAIL: " + "; ".join(wrong)))
    return 0 if not wrong else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
