#!/usr/bin/env python3
"""Checks the judge (accept.py). No chip firmware is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.words_for must give the words of the task sheet's
   own examples, and the sheet must print them, its example stimulus and the
   host-words sentence.
2. The stimulus check. A case played in as built must satisfy it; the same
   case with one pulse moved to the other line, or with two frames closer
   than the decoder's frame timeout, must not (so sigrok's verdict depends
   on what it is shown).
3. The results. For every entry of ideal_rx.FAULTS it builds a stand-in
   hand-in folder whose `pe_sim` is a wrapper script around ideal_rx.py (a
   receiver written in Python that reads the judge's stimulus file and
   prints "rx" lines; not chip firmware), runs accept.py on it from end to
   end exactly as on a real hand-in, and compares the verdict with the one
   that entry must get.
4. The RATE line, against the judge's own cases.
5. The hand-in rules: every flag the sheet allows is accepted, every other
   one refused, and P0 or P1 made an output is refused.
6. The real simulator, once, with a one-instruction program that loops on
   itself (not Wiegand firmware): the command line and the stimulus file
   must be accepted, and every case must fail cleanly with no words pushed.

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

KIT = os.environ.get("WIEGAND_KIT", "/Users/tavelarocque/census3-kits/wiegand")
NCASES = 17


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
    for fn in ["wiegand.s", "notes.md"] + (["wiegand_t1.s"] if t1 else []):
        with open(os.path.join(d, fn), "w") as f:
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
    ex = [accept.words_for(26, 0x413039, False, False), accept.words_for(34, 0x12345678, False, False),
          accept.words_for(26, 0x413039, False, True)]
    expect(ex == [[0x4130, 0x0039, 0], [0x1234, 0x5678, 1], [0x4130, 0x0039, 4]]
           and "arrive as 0x4130, 0x0039, 0x0000 (the 26-bit frame) and 0x1234, 0x5678, 0x0001" in sheet
           and "would be 0x4130, 0x0039, 0x0004" in sheet
           and "The host sends only the words defined above. All line coding, framing and timing must be done by the firmware." in sheet,
           "interface: the sheet's examples give %s, and the sheet says so"
           % ", ".join("/".join("0x%04x" % w for w in e) for e in ex))
    fr = [accept.Frame(26, 0x413039), accept.Frame(34, 0x12345678)]
    expect("".join(map(str, fr[0].bits)) == "00100000100110000001110011"
           and "0 010000010011000000111001 1" in sheet
           and "".join(map(str, fr[1].bits)) == "1000100100011010001010110011110001"
           and "1 00010010001101000101011001111000 1" in sheet,
           "interface: the sheet's example frames are the judge's, parity bits included")
    c = accept.Case("x", [fr[0]], [accept.timing("steady", 26, None, 50, 2000)], [], 10000)
    lines = ["%d %02x" % ch for ch in c.changes]
    expect(all(l in raw for l in lines[:7]) and "ending with `%s` and `%s`" % tuple(lines[-2:]) in sheet
           and "N is %d" % c.cycles in sheet and not accept.check_stimulus(c),
           "interface: the sheet's example stimulus is the judge's (%s ... %s, N %d), and sigrok reads it"
           % (lines[1], lines[-1], c.cycles))
    expect(chr(0x2014) not in raw, "the sheet has no em-dash")

    # 2. The stimulus check depends on the stimulus.
    case = accept.cases_for(seeds[0])[0]
    expect(not accept.check_stimulus(case), "stimulus check: case 0 as built passes")
    k = 3
    s, e, bit, _ = case.pulses[k]
    moved = [(cy, (accept.IDLE & ~(1 << (1 - bit))) if cy == s else v) for cy, v in case.changes]
    case.changes = moved
    errs = accept.check_stimulus(case)
    expect(bool(errs), "stimulus check: one pulse moved to the other line is caught (%s)" % (errs[:1] or ["NOT CAUGHT"])[0][:90])
    case = accept.cases_for(seeds[0])[0]
    second = case.frame_span[1][0]
    shift = second - (case.frame_span[0][1] + 25 * accept.MS)
    case.changes = [(cy - shift if cy >= second else cy, v) for cy, v in case.changes]
    errs = accept.check_stimulus(case)
    expect(bool(errs), "stimulus check: two frames 25 ms apart (inside the decoder's 32 ms) are caught (%s)"
           % (errs[:1] or ["NOT CAUGHT"])[0][:90])

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        # 3. and 4. The results and the RATE line.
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
                              and not any("stimulus:" in l or "judge:" in l or "simulator:" in l
                                          for l in failed))
                ok = consistent and passed == should_pass
                wrong += not ok
                print("%-10s %-4d %-8s %-6s %-7s %s%s"
                      % (fault, seed, "pass" if should_pass else "fail", "pass" if passed else "fail",
                         "%d/%d" % (len(failed), len(cases)), what, "" if ok else "   <-- WRONG VERDICT"))
                if not ok or (not should_pass and seed == seeds[0]):
                    for l in (failed[:1] if ok else lines + run.stderr.splitlines()):
                        print("        " + l[:220])
                if fault == "none":
                    case = accept.cases_for(seed)[-1]
                    moved = [cy for cy, _ in case.changes[1:]]
                    data_bits = sum(f.nbits - 2 for f in case.frames)
                    want = "RATE bytes=%d cycles=%d" % (data_bits // 8, moved[-1] - moved[0])
                    expect(rates == [want], "seed %d: %s, as the last case's own stimulus gives"
                           % (seed, rates[0] if rates else "no RATE line"))
        # 5. The hand-in rules.
        print()
        for n, (text, good, t1) in enumerate([
                ("-mode 0=in -mode 1=IN -config clkdiv=4\n", True, False),
                ("\n", True, False),
                ("-mo 2=pp -sampler pin=0,blank=0,sample=10,wrap=40 -bypass 0x03\n", True, False),
                ("-config in_base=0 -config1 clkdiv=2 -thread1 wiegand_t1.s -mode 2=pp\n", True, True),
                ("-th wiegand_t1.s -sa pin=1 -b 0x3\n", True, True),
                ("-mode 0=pp\n", False, False),
                ("-mode 1=od\n", False, False),
                ("-mode 0x0=pp\n", False, False),
                ("-mode +0=od\n", False, False),
                ("-mode 00=pp\n", False, False),
                ("-mode 1=PP\n", False, False),
                ("-mode ' 0=pp'\n", False, False),
                ("-mode 0x2=pp\n", False, False),
                ("-mode 8=pp\n", False, False),
                ("-stimulus other.txt\n", False, False),
                ("-s other.txt\n", False, False),
                ("-cycles 5\n", False, False),
                ("-inputs ff\n", False, False),
                ("-tx words.txt\n", False, False),
                ("-tx1 words.txt\n", False, False),
                ("-lines\n", False, False),
                ("-help\n", False, False),
                ("-c clkdiv=1\n", False, False),
                ("-con clkdiv=1\n", False, False),
                ("-thread1 other.s\n", False, True),
                ("-thread1 wiegand_t1.s\n", False, False),
                ("-mode 0=in\n-config clkdiv=1\n", False, False),
                ("-mode\n", False, False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n, t1=t1)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r%s: %s" % (text, " (with wiegand_t1.s)" if t1 else "",
                                              "accepted" if good else lines[0][:100]))
        d = stand_in(parent, "none", name="no_notes")
        os.remove(os.path.join(d, "notes.md"))
        run, lines = judge(d, seeds[0], env)
        expect(run.returncode == 1 and lines[0].startswith("setup: FAIL") and "notes.md" in lines[0],
               "a hand-in without notes.md is refused (%s)" % lines[0][:80])
        # 6. The real simulator.
        d = os.path.join(parent, "real_pe_sim_idle")
        os.mkdir(d)
        sim = os.path.join(d, "pe_sim")
        with open(sim, "w") as f:
            f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
        os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
        with open(os.path.join(d, "run_args.txt"), "w") as f:
            f.write("-mode 0=in -mode 1=in -sampler enable=0 -bypass 0x00 -config clkdiv=1 -config1 clkdiv=1\n")
        with open(os.path.join(d, "notes.md"), "w") as f:
            f.write("placeholder\n")
        with open(os.path.join(d, "wiegand.s"), "w") as f:
            f.write("; Not Wiegand firmware: one instruction that loops on itself.\n"
                    "idle:   jmp idle\n")
        run, lines = judge(d, seeds[0], env)
        cases = [l for l in lines if l.startswith("case ")]
        expect(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == NCASES
               and all("FAIL: rx: 0 words pushed" in l for l in cases)
               and not any(l.startswith("RATE") for l in lines) and not run.stderr.strip(),
               "real pe_sim, idle program: every case fails cleanly, no RATE line (%s)"
               % (cases[0][-60:] if cases else run.stdout[:100] + run.stderr[:100]))
    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
