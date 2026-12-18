#!/usr/bin/env python3
"""Checks the judge (accept.py) for the UART receiver. No chip firmware is
involved.

Usage: selftest.py [seed ...]        (default: seeds 1 2 3)

1. The interface. accept.word must give the words of the task sheet's
   example, and the sheet must print them and the host-words sentence.
2. Every result. For every behaviour in ideal_rx (an ideal receiver in
   Python with named faults, not chip firmware) it builds a stand-in
   hand-in folder whose `pe_sim` is a wrapper around ideal_rx.py, runs
   accept.py on it from end to end exactly as on a real hand-in, and
   compares the verdict with the one that behaviour must get. ideal_rx
   decodes the judge's stimulus file from the edges alone and reads D from
   the judge's TX file, so a correct result passes only if the judge's
   line, the judge's expected words, the stand-in's reading of the sheet
   and sigrok's decoder all agree.
3. The RATE line, against the last case's own stimulus.
4. The hand-in rules: run_args.txt lines that the sheet allows are
   accepted, others refused; one of each end to end.
5. The real simulator, the kit's pe_sim, with a one-instruction program
   that loops on itself (not UART firmware), on thread 0 and on thread 1,
   with every hand-in flag: the command line, the TX file and the stimulus
   must be accepted and every case must fail cleanly ("0 words pushed").
6. The stimulus check alone (sigrok reads the line as the case means it)
   on the fixed cases and the random cases of seeds 1 to 40.

Stand-in folders are made in a temporary directory and removed. Exit status
0 only if everything is as expected."""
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

KIT = os.environ.get("UART_KIT", "/Users/tavelarocque/census3-kits/uart")
N_CASES = 17
# behaviour: must the judge pass it?
RESULTS = [("ideal", True), ("sample_40", True), ("push_late_ok", True),
           ("flip", False), ("late_sample", False), ("rearm_late", False),
           ("no_fe", False), ("level_rearm", False), ("too_late", False),
           ("drop_last", False), ("extra_word", False), ("thread1", False)]


def folder(parent, name, sim_line, run_args, program="; placeholder\n", t1=None):
    d = os.path.join(parent, name)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write("#!/bin/sh\n" + sim_line + "\n")
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "uart.s"), "w") as f:
        f.write(program)
    if t1 is not None:
        with open(os.path.join(d, "uart_t1.s"), "w") as f:
            f.write(t1)
    return d


def stand_in(parent, fault, run_args="\n", name=None, t1=None):
    line = 'exec "%s" -B "%s" --fault %s "$@"' % (sys.executable, os.path.join(HERE, "ideal_rx.py"), fault)
    return folder(parent, name or fault, line, run_args, t1=t1)


def judge(d, seed):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True)
    return run, run.stdout.splitlines()


def main(argv):
    seeds = [int(s) for s in argv[1:]] or [1, 2, 3]
    bad = []

    def expect(cond, what):
        print(("ok    " if cond else "WRONG ") + what)
        if not cond:
            bad.append(what)

    # 1. The interface.
    print("== 1. interface")
    expect(accept.word(0x41) == 0x0041 and accept.word(0x80, False) == 0x0180
           and accept.BREAK_WORD == 0x0100, "words: 0x41 -> 0x0041, 0x80 with a low stop bit -> 0x0180, a break -> 0x0100")
    with open(os.path.join(KIT, "TASK.md")) as f:
        sheet = f.read()
    expect("0x0048, 0x0069, 0x0100, 0x0180, 0x0021" in sheet, "the sheet prints the example's words")
    expect("The host sends only the words defined above.\nAll line coding, framing and timing must be done by the firmware."
           in sheet, "the sheet states the host-words sentence")

    with tempfile.TemporaryDirectory() as tmp:
        # 2. Every result, on every seed.
        print("== 2. results")
        last_rate = {}
        for seed in seeds:
            for fault, must_pass in RESULTS:
                d = stand_in(tmp, fault, name="%s-%d" % (fault, seed))
                run, lines = judge(d, seed)
                cases = [l for l in lines if l.startswith("case ")]
                fails = [l for l in cases if ": FAIL" in l]
                verdict = lines[-1] if lines else ""
                stim = [l for l in lines if "stimulus:" in l or "judge:" in l]
                ok = (len(cases) == N_CASES and not stim
                      and (verdict == "ACCEPT PASS") == must_pass
                      and (run.returncode == 0) == must_pass)
                expect(ok, "seed %d, %-12s: %s, %d of %d cases fail%s"
                       % (seed, fault, verdict, len(fails), len(cases),
                          "" if not fails else " (first: %s)" % fails[0][:150]))
                if fault == "ideal":
                    last_rate[seed] = [l for l in lines if l.startswith("RATE ")]

        # 3. RATE.
        print("== 3. RATE")
        for seed in seeds:
            case = accept.cases_for(seed)[-1]
            moved = [c for c, _ in case.changes[1:]]
            want = "RATE bytes=%d cycles=%d" % (len(case.expected), moved[-1] - moved[0])
            expect(last_rate.get(seed) == [want], "seed %d: %s (judge printed %s)"
                   % (seed, want, last_rate.get(seed)))

        # 4. Hand-in rules.
        print("== 4. hand-in rules")
        t1dir = os.path.join(tmp, "rules")
        os.mkdir(t1dir)
        open(os.path.join(t1dir, "uart_t1.s"), "w").close()
        good = ["", "-config clkdiv=2,timeout=100", "-mode 0=in", "-mode 1=pp -mode 2=od",
                "-mo 3=pp", "-sampler pin=0,blank=0,sample=4,wrap=7,misses=7,prescale=10",
                "-sam pin=0", "-bypass 0x01", "-config1 clkdiv=1",
                "-thread1 uart_t1.s -config1 start=0", "-th uart_t1.s"]
        badl = ["-tx f", "-tx1 f", "-cycles 10", "-cy 10", "-inputs 0xff", "-stimulus f", "-st f",
                "-s pin=0", "-c clkdiv=1", "-conf clkdiv=1", "-t f", "-lines", "-help", "-?",
                "-mode 0=pp", "-mode 0=od", "-mode 0=PP", "-mode 00=pp", "-mode 0=pp,1=pp",
                "-mode 1=pp -mode 0=od", "-thread1 other.s", "-config", "clkdiv=1",
                "-config=clkdiv=1"]
        for a in good:
            problem, _, _ = accept.parse_args(a.split(), t1dir)
            expect(problem is None, "accepted: %r" % a)
        for a in badl:
            problem, _, _ = accept.parse_args(a.split(), t1dir)
            expect(problem is not None, "refused:  %r (%s)" % (a, problem))
        nodir = os.path.join(tmp, "rules-no-t1")
        os.mkdir(nodir)
        problem, _, _ = accept.parse_args(["-thread1", "uart_t1.s"], nodir)
        expect(problem is not None, "refused:  -thread1 uart_t1.s without the file (%s)" % problem)
        d = stand_in(tmp, "ideal", "-thread1 uart_t1.s -config1 clkdiv=1 -sampler pin=0 -bypass 0x01 -mode 1=pp\n",
                     name="ideal-allflags", t1="; placeholder\n")
        run, lines = judge(d, seeds[0])
        expect(lines[-1:] == ["ACCEPT PASS"], "end to end, every hand-in flag: %s" % lines[-1:])
        for args in ("-mode 0=pp\n", "-cycles 5\n", "-mode 1=pp\n-mode 2=pp\n"):
            d = stand_in(tmp, "ideal", args, name="ideal-bad-%d" % len(os.listdir(tmp)))
            run, lines = judge(d, seeds[0])
            expect(len(lines) == 2 and lines[0].startswith("setup: FAIL") and lines[1] == "ACCEPT FAIL"
                   and run.returncode == 1, "end to end, refused %r: %s" % (args.strip(), lines[:1]))

        # 5. The real simulator.
        print("== 5. the kit's pe_sim")
        real = os.path.abspath(os.path.join(KIT, "pe_sim"))
        loop = "idle: jmp idle      ; loops on itself: not UART firmware\n"
        for name, args, t1 in (("real-t0", "\n", None),
                               ("real-t1", "-thread1 uart_t1.s -config1 clkdiv=1 -config clkdiv=1 "
                                "-sampler pin=0,blank=0,sample=3,wrap=7,misses=7 -bypass 0x01 -mode 1=pp\n", loop)):
            d = folder(tmp, name, 'exec "%s" "$@"' % real, args, program=loop, t1=t1)
            run, lines = judge(d, seeds[0])
            cases = [l for l in lines if l.startswith("case ")]
            clean = all(re.search(r"rx: 0 words pushed, wanted \d+$", l) for l in cases)
            expect(len(cases) == N_CASES and clean and lines[-1] == "ACCEPT FAIL"
                   and not any(l.startswith("RATE") for l in lines),
                   "%s: %d cases, all fail cleanly with 0 words: %s" % (name, len(cases), clean))
            if not clean and cases:
                print("      first: " + cases[0][:200])

    # 6. The stimulus check alone, on many more seeds.
    print("== 6. sigrok on the line, seeds 1 to 40")
    n, disagree = 0, []
    for seed in range(1, 41):
        cases = accept.cases_for(seed)
        for case in (cases if seed == 1 else cases[9:]):
            n += 1
            errs = accept.check_stimulus(case)
            if errs:
                disagree.append("seed %d, %s: %s" % (seed, case.name, errs[0]))
    expect(not disagree, "%d cases (the 9 fixed, 8 random per seed), sigrok disagrees on %d%s"
           % (n, len(disagree), "" if not disagree else ": " + disagree[0]))

    print("SELFTEST " + ("PASS" if not bad else "FAIL (%d wrong)" % len(bad)))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
