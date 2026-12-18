#!/usr/bin/env python3
"""Checks the judge (accept.py). No chip firmware is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. Frame.words must give the words of the task sheet's own
   examples, the sheet must print them and the host-words sentence, its
   example table must be the judge's own edges for that frame, and its
   table of limits must be the judge's.
2. The stimulus. Over the fixed cases every limit of the sheet's table is
   reached at both ends, and the shortest silence between frames is at
   least the sheet's 5.8 ms. The stimulus check must object when the test's
   frame and the waveform disagree, and when a space is stretched past
   what the decoder accepts.
3. The results. For every entry of ideal_rx.FAULTS it builds a stand-in
   hand-in folder whose `pe_sim` is a wrapper script around ideal_rx.py (a
   receiver written in Python that reads the judge's stimulus file and
   prints "rx" lines; not chip firmware), runs accept.py on it from end to
   end exactly as on a real hand-in, and compares the verdict with the one
   that entry must get.
4. The RATE line, against the judge's own cases.
5. The hand-in rules: run_args.txt with every allowed flag is accepted,
   with any other flag, a pin that is not an input, or a wrong -thread1
   file is refused.
6. The real simulator, with a one-instruction program that loops on itself
   (not SIRC firmware), alone and with every allowed flag (thread 1 running
   the same loop, the bit sampler on): the command lines and the stimulus
   file must be accepted, and every case must fail cleanly with no words
   pushed.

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
import ideal_rx  # noqa: E402

KIT = os.environ.get("SIRC_KIT", "/Users/tavelarocque/census3-kits/sirc_rx")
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
        raw = f.read()
    sheet = " ".join(raw.split())
    F = accept.Frame
    ex = [F(12, 0x2C, 0x1A).words(), F(15, 0x0B, 0x97).words(), F(20, 0x39, 0x1A, 0xE5).words()]
    expect(ex == [[0x0C2C, 0x001A], [0x0F0B, 0x0097], [0x1439, 0xE51A]]
           and "gives the words 0x0C2C, 0x001A" in sheet and "gives 0x0F0B, 0x0097" in sheet
           and "gives 0x1439, 0xE51A" in sheet
           and "The host sends only the words defined above. All line coding, framing and timing must be done by the firmware." in sheet,
           "interface: the sheet's three examples give 0x0C2C 0x001A, 0x0F0B 0x0097, 0x1439 0xE51A, and the sheet says so")
    rows = re.findall(r"^\| (\d+) \| ([01]) \| (\d+) \| (\d+) \|$", raw, re.M)
    f = F(12, 0x2C, 0x1A)
    f.place(0, 600, lambda k, fall: 0)
    e = [c for c, _ in f.edges]
    table = [(int(n), int(b), int(lo), int(hi)) for n, b, lo, hi in rows]
    mine = [(k, b, e[2 + 2 * k], e[3 + 2 * k]) for k, b in enumerate(f.bits())]
    expect(table == mine and e[:2] == [0, 2400] and "last rise is at 20400" in sheet
           and "first fall is at 45000" in sheet and 75 * 600 == 45000,
           "interface: the sheet's example table (%d rows) is the judge's own frame 0x2C/0x1A" % len(table))
    lim = re.findall(r"^\s*\| (start burst|burst of a 0|burst of a 1|space inside a frame)[^|]*\| (\d+) \| (\d+) \| (\d+) \|$",
                     raw, re.M)
    names = {"start burst": "start", "burst of a 0": "zero", "burst of a 1": "one", "space inside a frame": "space"}
    got = {names[n]: (int(lo), int(hi)) for n, _, lo, hi in lim}
    expect(got == accept.LIMITS, "interface: the sheet's table of limits is the judge's: %s" % got)

    # 2. The stimulus.
    seen = {k: [10 ** 9, 0] for k in accept.LIMITS}
    silence = 10 ** 9
    fixed = accept.cases_for(seeds[0])[:8]
    for case in fixed:
        for i, fr in enumerate(case.frames):
            e = [c for c, _ in fr.edges]
            pieces = [("start", e[1] - e[0])]
            for k, b in enumerate(fr.bits()):
                pieces += [("space", e[2 + 2 * k] - e[1 + 2 * k]), ("one" if b else "zero", e[3 + 2 * k] - e[2 + 2 * k])]
            for kind, w in pieces:
                seen[kind][0] = min(seen[kind][0], w)
                seen[kind][1] = max(seen[kind][1], w)
            if i + 1 < len(case.frames):
                silence = min(silence, case.frames[i + 1].edges[0][0] - e[-1])
    expect(all(tuple(seen[k]) == accept.LIMITS[k] for k in seen),
           "stimulus: the fixed cases reach every limit at both ends: %s" % {k: tuple(v) for k, v in seen.items()})
    expect(accept.MIN_SILENCE <= silence < 6000,
           "stimulus: the shortest silence between frames in the fixed cases is %d cycles (sheet: at least %d)"
           % (silence, accept.MIN_SILENCE))
    firsts = sorted(c.frames[0].edges[0][0] for c in fixed)
    expect(firsts[0] == accept.FIRST_FALL[0] and firsts[-1] == accept.FIRST_FALL[1],
           "stimulus: the fixed cases' first falls run from %d to %d" % (firsts[0], firsts[-1]))
    case = accept.cases_for(seeds[0])[0]
    expect(accept.check_stimulus(case) == [], "stimulus: sigrok reads the sheet's example case as the test does")
    case.frames[1].command ^= 0x04
    errs = accept.check_stimulus(case)
    expect(errs != [], "stimulus: a frame whose command the test misstates is objected to: %s" % (errs[:1],))
    case = accept.cases_for(seeds[0])[0]
    fr = case.frames[0]
    fr.edges[4:] = [(c + 200, level) for c, level in fr.edges[4:]]   # the space before bit 1: 800
    case.changes = [(0, 1)] + [x for g in case.frames for x in g.edges]
    errs = accept.check_stimulus(case)
    expect(errs != [], "stimulus: a space of 800 cycles (the decoder's limit is 780) is objected to: %s" % (errs[:1],))

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        # 3. The results, and 4. the RATE line.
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
                              and not any("stimulus:" in l or "judge:" in l or "simulator:" in l for l in failed))
                ok = consistent and passed == should_pass
                wrong += not ok
                print("%-10s %-4d %-8s %-6s %-7s %s%s"
                      % (fault, seed, "pass" if should_pass else "fail", "pass" if passed else "fail",
                         "%d/%d" % (len(failed), len(cases)), what, "" if ok else "   <-- WRONG VERDICT"))
                if not ok or (not should_pass and seed == seeds[0]):
                    for l in (failed[:1] if ok else lines + run.stderr.splitlines()):
                        print("        " + l[:220])
                if fault == "none":
                    c = accept.cases_for(seed)[-1]
                    moved = [x for x, _ in c.changes[1:]]
                    want = "RATE bytes=%d cycles=%d" % ((c.payload_bits() + 7) // 8, moved[-1] - moved[0])
                    expect(rates == [want], "seed %d: %s, as the last case's own stimulus gives"
                           % (seed, rates[0] if rates else "no RATE line"))

        # 5. The hand-in rules.
        print()
        for n, (text, good, t1) in enumerate([
                ("-mode 0=in -config clkdiv=10\n", True, False),
                ("\n", True, False),
                ("-sampler enable=1,pin=0,prescale=10 -bypass 0x01 -mode 0=in\n", True, False),
                ("-thread1 sirc_rx_t1.s -config1 clkdiv=2 -config timeout=3000\n", True, True),
                ("-mo 0=in -sa prescale=10 -th sirc_rx_t1.s -config1 clkdiv=2\n", True, True),
                ("-mode 0=in -stimulus other.txt\n", False, False),
                ("-mode 0=in -st other.txt\n", False, False),
                ("-mode 0=in -s other.txt\n", False, False),
                ("-mode 0=in -cycles 5\n", False, False),
                ("-mode 0=in -inputs ff\n", False, False),
                ("-mode 0=in -tx words.txt\n", False, False),
                ("-mode 0=in -tx1 words.txt\n", False, False),
                ("-mode 0=in -t words.txt\n", False, False),
                ("-mode 0=in -conf clkdiv=1\n", False, False),
                ("-lines 1\n", False, False),
                ("-help 1\n", False, False),
                ("-mode 0=pp\n", False, False),
                ("-mode 3=od\n", False, False),
                ("-thread1 other.s\n", False, True),
                ("-thread1 sirc_rx_t1.s\n", False, False),
                ("-mode 0=in\n-config clkdiv=1\n", False, False),
                ("-mode\n", False, False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n, t1=t1)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r%s: %s" % (text, " (with sirc_rx_t1.s)" if t1 else "",
                                             "accepted" if good else lines[0][:110]))

        # 6. The real simulator.
        for label, args, t1 in [("alone", "-mode 0=in\n", False),
                                ("with every allowed flag",
                                 "-mode 0=in -config clkdiv=1 -sampler enable=1,pin=0,prescale=10,blank=1,sample=3,wrap=7,misses=7"
                                 " -bypass 0x01 -thread1 sirc_rx_t1.s -config1 clkdiv=2\n", True)]:
            d = os.path.join(parent, "real_pe_sim_" + label.split()[0])
            os.mkdir(d)
            sim = os.path.join(d, "pe_sim")
            with open(sim, "w") as f:
                f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
            os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write(args)
            for fn in [NAME + ".s"] + ([NAME + "_t1.s"] if t1 else []):
                with open(os.path.join(d, fn), "w") as f:
                    f.write("; Not SIRC firmware: one instruction that loops on itself.\n"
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
