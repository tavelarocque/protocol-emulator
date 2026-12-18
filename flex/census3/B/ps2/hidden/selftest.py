#!/usr/bin/env python3
"""Checks the judge (accept.py). No chip firmware for PS/2 is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.word must give the words of the task sheet's own
   example (KIT/TASK.md), the sheet must print them and the host-words
   sentence, and its example frame of 0x5A must be the judge's.
2. The stimulus. Every case of every seed given is checked against the
   sheet's timing rules by a separate reading of the stimulus file (every
   clock phase 30 to 50 us, every DATA change inside its window, the
   start-bit setup, the idle time, the first frame's place, 11 falls a
   frame, 1 to 24 frames, the run's length), and the cases at the
   extremes are checked to reach them.
3. The results. For every entry of ideal_rx.FAULTS it builds a stand-in
   hand-in folder whose `pe_sim` is a wrapper script around ideal_rx.py (a
   receiver written in Python that reads the judge's stimulus file and
   prints "rx" lines; not chip firmware), runs accept.py on it from end to
   end exactly as on a real hand-in, and compares the verdict with the one
   that entry must get.
4. The RATE line, against the judge's own cases.
5. The hand-in rules: run_args.txt with each allowed flag is accepted,
   with any other flag, a pin mode that drives P0 or P1, or a wrong
   -thread1 file it is refused.
6. The real simulator, with programs that are not PS/2 firmware (one
   instruction that loops on itself, on both threads) and every allowed
   flag: the command line must be accepted, and every case must fail
   cleanly with no words pushed.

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

KIT = os.environ.get("PS2_KIT", "/Users/tavelarocque/census3-kits/ps2")
NCASES = 16
US = 10


def stand_in(parent, fault, run_args="-mode 0=in -mode 1=in\n", name=None, t1=False):
    d = os.path.join(parent, name or fault)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" -B "%s" --fault %s "$@"\n'
                % (sys.executable, os.path.join(HERE, "ideal_rx.py"), fault))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "ps2.s"), "w") as f:
        f.write("; placeholder: the stand-in simulator never reads this file\n")
    if t1:
        with open(os.path.join(d, "ps2_t1.s"), "w") as f:
            f.write("; placeholder\n")
    return d


def judge(d, seed, env):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True, env=env)
    return run, run.stdout.splitlines()


def timing_problems(stim_text, cycles):
    """The sheet's rules, read off the stimulus file alone."""
    rows = [(int(a), int(b, 16)) for a, b in (l.split() for l in stim_text.splitlines())]
    errs = []
    if rows[0] != (0, 3):
        errs.append("does not start with both lines high at cycle 0")
    if any(v & ~3 for _, v in rows):
        errs.append("a pin other than P0 and P1 is high")
    ev = []
    for (c0, v0), (c1, v1) in zip(rows, rows[1:]):
        if c1 <= c0:
            errs.append("cycles not increasing at %d" % c1)
        if (v0 ^ v1) & 1:
            ev.append((c1, "fall" if not v1 & 1 else "rise"))
        if (v0 ^ v1) & 2:
            ev.append((c1, "dfall" if not v1 & 2 else "drise"))
        if (v0 ^ v1) == 3:
            errs.append("both lines change at once at %d" % c1)
    frames, i, last_rise, n = 0, 0, None, len(ev)
    while i < n:
        c, k = ev[i]
        if k != "dfall":
            errs.append("a frame does not begin with DATA falling (%s at %d)" % (k, c))
            break
        if last_rise is None:
            if not 1000 <= c <= 20000:
                errs.append("first frame at %d" % c)
        elif c - last_rise < 50 * US or c - last_rise > 20000 * US:
            errs.append("idle %d cycles before %d" % (c - last_rise, c))
        dfall = c
        i += 1
        falls, rises, data = [], [], 0
        prev = dfall
        while len(rises) < 11 and i < n:
            c, k = ev[i]
            i += 1
            if k == "fall":
                if not falls:
                    if not 5 * US <= c - dfall <= 25 * US:
                        errs.append("setup %d at %d" % (c - dfall, c))
                elif not 30 * US <= c - rises[-1] <= 50 * US:
                    errs.append("high phase %d at %d" % (c - rises[-1], c))
                falls.append((c, data))
            elif k == "rise":
                if not 30 * US <= c - falls[-1][0] <= 50 * US:
                    errs.append("low phase %d at %d" % (c - falls[-1][0], c))
                rises.append(c)
            else:
                data = 1 if k == "drise" else 0
                if len(rises) != len(falls) or not rises:
                    errs.append("DATA changes while CLOCK is low at %d" % c)
                else:
                    nf = [e for e in ev[i:] if e[1] == "fall"]
                    if not (c - rises[-1] >= 5 * US and nf and 5 * US <= nf[0][0] - c <= 25 * US):
                        errs.append("DATA change at %d outside its window" % c)
            prev = c
        if len(falls) != 11 or [d for _, d in falls][0] != 0 or falls[-1][1] != 1:
            errs.append("a frame without 11 falls, start 0 and stop 1, near %d" % prev)
            break
        if data != 1:
            errs.append("DATA low after a frame at %d" % prev)
        last_rise = rises[-1]
        frames += 1
    if not 1 <= frames <= 24:
        errs.append("%d frames" % frames)
    if last_rise is not None and cycles != last_rise + 20000:
        errs.append("N is %d, the last rise is at %d" % (cycles, last_rise))
    return errs, frames


def extremes(cases):
    """Which of the sheet's limits some case reaches."""
    seen = set()
    for case in cases:
        for n, fr in enumerate(case.frames):
            lows = [r - f for f, r in zip(fr.falls, fr.rises)]
            highs = [f - r for r, f in zip(fr.rises, fr.falls[1:])]
            for v in lows + highs:
                seen.add(("phase", v))
            seen.add(("setup", fr.falls[0] - fr.dfall))
            if n:
                seen.add(("idle", fr.dfall - case.frames[n - 1].rises[-1]))
            else:
                seen.add(("first", fr.dfall))
            seen.add(("parity", fr.parity_ok))
    dchanges = set()
    for case in cases:
        starts = {fr.dfall for fr in case.frames}
        ch = case.changes
        level, last_rise = 1, None
        for x, (c, k, d) in enumerate(ch):
            if x and k == 1 and ch[x - 1][1] == 0:
                last_rise = c
            if d != level and c not in starts:
                nxt = next(cc for cc, kk, _ in ch[x + 1:] if kk == 0)
                dchanges.add(("after rise", c - last_rise))
                dchanges.add(("before fall", nxt - c))
            level = d
    want = [("phase", 300), ("phase", 500), ("setup", 50), ("setup", 250), ("idle", 500),
            ("first", 1000), ("first", 20000), ("parity", False)]
    missing = [w for w in want if w not in seen]
    missing += [w for w in [("after rise", 50), ("before fall", 50), ("before fall", 250)]
                if w not in dchanges]
    big_idle = max(v for k, v in seen if k == "idle")
    return missing, big_idle


def main(argv):
    seeds = [int(s) for s in argv] or [1]
    wrong = 0

    def expect(ok, what):
        nonlocal wrong
        wrong += not ok
        print("%-5s %s" % ("ok" if ok else "WRONG", what))

    with open(os.path.join(KIT, "TASK.md")) as f:
        sheet = " ".join(f.read().split())
    ex1 = [accept.word(0x5A, True), accept.word(0xF0, True), accept.word(0x5A, True)]
    ex2 = [accept.word(0x5A, True), accept.word(0xF0, False), accept.word(0x5A, True)]
    expect(ex1 == [0x005A, 0x00F0, 0x005A] and ex2 == [0x005A, 0x01F0, 0x005A]
           and "the three words 0x005A, 0x00F0, 0x005A" in sheet
           and "the words would be 0x005A, 0x01F0, 0x005A" in sheet
           and "The host sends only the words defined above. All line coding, framing and timing must be done by the firmware." in sheet,
           "interface: the sheet's examples give 0x005A 0x00F0 0x005A and 0x005A 0x01F0 0x005A, and the sheet says so")
    fr = accept.Frame(0x5A, True)
    expect(fr.bits == [0, 0, 1, 0, 1, 1, 0, 1, 0, 1, 1]
           and "0 (start), 0 1 0 1 1 0 1 0 (0x5A, bit 0 first), 1 (parity: 0x5A has four ones, and the parity bit makes five), 1 (stop)" in sheet,
           "interface: the sheet's frame of 0x5A is the judge's")
    expect("\u2014" not in sheet, "the sheet has no em-dash")

    print()
    for seed in sorted(set(seeds + list(range(1, 21)))):
        cases = accept.cases_for(seed)
        bad = []
        for n, case in enumerate(cases):
            errs, frames = timing_problems(case.stimulus_lines(), case.cycles)
            if errs or frames != len(case.frames):
                bad.append("case %d: %s" % (n, (errs or ["%d frames read" % frames])[0]))
        missing, big = extremes(cases)
        expect(not bad and not missing and big == 20000 * US,
               "seed %d: all %d stimuli keep the sheet's timing; the extremes reached (longest idle %.1f ms)%s"
               % (seed, len(cases), big / (1000 * US), "" if not bad and not missing else ": %s %s" % (bad[:1], missing)))
        if seed in seeds or seed <= 20:
            errs = []
            for n, case in enumerate(cases):
                e = accept.check_stimulus(case)
                if e:
                    errs.append("case %d: %s" % (n, e[0]))
            expect(not errs, "seed %d: sigrok's ps2 decoder reads every case as intended%s"
                   % (seed, "" if not errs else ": " + errs[0]))

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        print()
        print("%-11s %-4s %-8s %-6s %-7s %s" % ("result", "seed", "expected", "judge", "failed", "what it is"))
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
                print("%-11s %-4d %-8s %-6s %-7s %s%s"
                      % (fault, seed, "pass" if should_pass else "fail", "pass" if passed else "fail",
                         "%d/%d" % (len(failed), len(cases)), what, "" if ok else "   <-- WRONG VERDICT"))
                if not ok or (not should_pass and seed == seeds[0]):
                    for l in (failed[:1] if ok else lines + run.stderr.splitlines()):
                        print("        " + l[:220])
                if fault == "none":
                    case = accept.cases_for(seed)[-1]
                    moved = [c for c, _, _ in case.changes[1:]]
                    want = "RATE bytes=%d cycles=%d" % (len(case.frames), moved[-1] - moved[0])
                    expect(rates == [want], "seed %d: %s, as the last case's own stimulus gives"
                           % (seed, rates[0] if rates else "no RATE line"))
        print()
        for n, (text, t1, good) in enumerate([
                ("-mode 0=in -mode 1=in -config clkdiv=4\n", False, True),
                ("\n", False, True),
                ("-mo 2=pp -mode 0=IN\n", False, True),
                ("-sampler pin=1,prescale=10 -bypass 0x3\n", False, True),
                ("-config1 clkdiv=2 -thread1 ps2_t1.s\n", True, True),
                ("-th ./ps2_t1.s -samp enable=0 -by 0x01\n", True, True),
                ("-mode 0=in -stimulus other.txt\n", False, False),
                ("-mode 0=in -s pin=1\n", False, False),
                ("-mode 0=in -cycles 5\n", False, False),
                ("-mode 0=in -inputs ff\n", False, False),
                ("-mode 0=in -tx words.txt\n", False, False),
                ("-tx1 words.txt\n", False, False),
                ("-lines\n", False, False),
                ("-help\n", False, False),
                ("-c clkdiv=1\n", False, False),
                ("-mode 0=od\n", False, False),
                ("-mode 1=pp\n", False, False),
                ("-mode 0x0=pp\n", False, False),
                ("-mode +0=od\n", False, False),
                ("-mode 01=Od\n", False, False),
                ("-thread1 other.s\n", True, False),
                ("-thread1 ps2_t1.s\n", False, False),
                ("-mode 0=in\n-config clkdiv=1\n", False, False),
                ("-mode\n", False, False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n, t1=t1)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r%s: %s" % (text, " (with ps2_t1.s)" if t1 else "",
                                             "accepted" if good else lines[0][:100]))
        for name, text in [("real_pe_sim_idle", "-mode 0=in -mode 1=in\n"),
                           ("real_pe_sim_every_flag",
                            "-config clkdiv=1 -mode 0=in -mode 1=in -sampler pin=1,prescale=10 "
                            "-bypass 0x3 -config1 clkdiv=1 -thread1 ps2_t1.s\n")]:
            d = os.path.join(parent, name)
            os.mkdir(d)
            sim = os.path.join(d, "pe_sim")
            with open(sim, "w") as f:
                f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
            os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write(text)
            for prog in ("ps2.s", "ps2_t1.s"):
                with open(os.path.join(d, prog), "w") as f:
                    f.write("; Not PS/2 firmware: one instruction that loops on itself.\n"
                            "idle:   jmp idle\n")
            run, lines = judge(d, seeds[0], env)
            cases = [l for l in lines if l.startswith("case ")]
            expect(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == NCASES
                   and all("FAIL: rx: 0 words pushed" in l for l in cases)
                   and not any(l.startswith("RATE") for l in lines) and not run.stderr.strip(),
                   "real pe_sim, idle program, run_args %r: every case fails cleanly, no RATE line (%s)"
                   % (text.strip(), cases[0][:100] if cases else run.stdout[:100] + run.stderr[:100]))
    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
