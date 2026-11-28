#!/usr/bin/env python3
"""Checks the judge (accept.py) for the Wiegand transmitter and receiver. No
chip firmware is involved.

Usage: selftest.py [seed ...]        (default: seeds 1 2 3)

1. The interface. accept.tx_words must turn the task sheet's own example
   into the words printed in the sheet (../../kits/wiegand/TASK.md), and
   the stand-in's parser must read them back into the same commands.
2. The examples. The sheet's two frames, bit for bit, its example edges
   and its second frame's start must be what the judge builds; the sheet's
   receive example must give the sheet's words; and on 2000 random frames
   of each format the stand-in's coding (an integer and bin()) and the
   judge's (lists) must agree, both ways.
3. The results. For every name in ideal_wave.FAULTS it builds a stand-in
   hand-in folder whose `pe_sim` is a wrapper around ideal_wave.py (an
   ideal Wiegand reader and panel as simulator output, not chip firmware),
   runs accept.py on it from end to end exactly as on a real hand-in, and
   compares the verdict with the one that result must get. The ideal one
   runs on two more seeds (7 and 11).
4. The RATE line, against the stand-in's own output for the last case.
5. The hand-in rules: run_args.txt files with a flag other than -config and
   -mode, or with the wrong pin modes, are refused.
6. The real simulator, with two programs that are not Wiegand firmware: one
   that loops and never writes a pin, and one that drives P0 low once and
   loops. The command line, the word file and the stimulus file must be
   accepted, and every case must fail cleanly, with no RATE line.

The stand-in folders are made inside this folder and removed afterwards.
Exit status 0 only if everything is as expected."""
import concurrent.futures
import os
import random
import stat
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept  # noqa: E402
import ideal_wave  # noqa: E402

KIT = os.path.join(HERE, "..", "..", "kits", "wiegand")
N_CASES = 15
GOOD_ARGS = "-mode 0=od -mode 1=od\n"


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
    with open(os.path.join(d, "wiegand.s"), "w") as f:
        f.write("; placeholder: the stand-in simulator never reads this file\n")
    return d


def real_sim_folder(parent, name, program, run_args):
    d = os.path.join(parent, name)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "wiegand.s"), "w") as f:
        f.write(program)
    return d


def judge(d, seed, env):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True, env=env)
    return run, run.stdout.splitlines()


def stand_in_output(case, fault="none"):
    """What the stand-in prints for one case, run directly."""
    with tempfile.TemporaryDirectory(dir=HERE) as d:
        tx, st = os.path.join(d, "tx"), os.path.join(d, "st")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in case.tx_words()))
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, v) for c, v in case.stimulus()))
        out = subprocess.run([sys.executable, "-B", os.path.join(HERE, "ideal_wave.py"), "--fault", fault,
                              "run", "x.s", "-tx", tx, "-stimulus", st, "-cycles", str(case.cycles)],
                             capture_output=True, text=True)
    return out.stdout


def main(argv):
    seeds = [int(s) for s in argv] or [1, 2, 3]
    wrong = 0

    def expect(ok, what):
        nonlocal wrong
        wrong += not ok
        print("%-5s %s" % ("ok" if ok else "WRONG", what))

    with open(os.path.join(KIT, "TASK.md")) as f:
        raw = f.read()
    sheet = " ".join(raw.split())

    # 1. The interface.
    sends, listen = [(26, 0x7A, 0x3039), (34, 0x1234, 0xABCD)], 26
    words = accept.tx_words(sends, listen)
    text = ", ".join("0x%04X" % w for w in words)
    expect(text == "0x0001, 0x007A, 0x3039, 0x0002, 0x1234, 0xABCD, 0x0003" and text in sheet,
           "interface: the sheet's example run gives the words printed in the sheet (%s)" % text)
    expect(ideal_wave.frames_of(words) == (sends, listen),
           "interface: the stand-in reads those words back into the same commands")
    expect("The host sends only the words defined above. All line coding, framing and timing must "
           "be done by the firmware." in sheet, "interface: the sheet has the host-words sentence")

    # 2. The examples.
    b26 = "".join(map(str, accept.frame_bits(26, 0x7A, 0x3039)))
    b34 = "".join(map(str, accept.frame_bits(34, 0x1234, 0xABCD)))
    expect(b26 == "10111101000110000001110011" and b26 in sheet
           and "1 01111010 0011000000111001 1" in sheet,
           "example: the sheet's 26-bit frame is the judge's (%s)" % b26)
    expect(b34 == "1000100100011010010101011110011011"
           and "1 0001001000110100 1010101111001101 1" in sheet,
           "example: the sheet's 34-bit frame is the judge's (%s)" % b34)
    c = accept.Case("x", [(26, 0x7A, 0x3039)])
    expect(c.tx_pulses[0] == (1, 20000) and c.tx_pulses[1] == (0, 40000)
           and c.tx_pulses[-1] == (1, 520000) and c.cycles == 820000 and len(c.tx_pulses) == 26
           and all(s in sheet for s in ("at cycle 20000 and rises at 20800", "falls on D0 at 40000",
                                        "= 520000", "would start at 820000")),
           "example: the sheet's edges for the example (20000, 40000, 520000, next frame 820000) "
           "are the judge's schedule")
    ok = accept.parse_frame(b34)[1:] == (0x1234, 0xABCD, 0) and \
        accept.parse_frame("0" + b34[1:])[1:] == (0x1234, 0xABCD, 1) and \
        "0x1234, 0xABCD, 0x0000" in sheet and "0x1234, 0xABCD, 0x0001" in sheet
    expect(ok, "example: the sheet's receive example gives the sheet's words, status 0 and 1")
    rng = random.Random(5)
    agree = True
    for _ in range(2000):
        for fmt in (26, 34):
            fc, cn = rng.randrange(1 << accept.fc_width(fmt)), rng.randrange(1 << 16)
            ew, ow = rng.randrange(2), rng.randrange(2)
            bits = accept.frame_bits(fmt, fc, cn, ew, ow)
            mine = ideal_wave.line_bits(fmt, fc, cn, "none")
            mine[0] ^= ew
            mine[-1] ^= ow
            got = ideal_wave.panel_words(bits, fmt)
            agree &= (bits == mine and got == (fc, cn, ew | (ow << 1))
                      and accept.parse_frame("".join(map(str, bits))) == (fmt, fc, cn, ew | (ow << 1)))
    expect(agree, "coding: judge and stand-in agree on 4000 random frames, parity bits and status words")

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        jobs = []
        for fault, (should_pass, what) in ideal_wave.FAULTS.items():
            d = stand_in(parent, fault)
            for seed in seeds + ([7, 11] if fault == "none" else []):
                jobs.append((fault, should_pass, what, d, seed))
        with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
            results = list(pool.map(lambda j: judge(j[3], j[4], env), jobs))
        print()
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %-6s %s"
              % ("result", "seed", "expected", "judge", "cases", "waveform", "decoder", "rx", ""))
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %-6s %s"
              % ("", "", "", "", "failed", "check", "check", "check", "what it is"))
        for (fault, should_pass, what, d, seed), (run, lines) in zip(jobs, results):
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
                  % (fault, seed, "pass" if should_pass else "fail", "pass" if passed else "fail",
                     "%d/%d" % (len(failed), len(cases)),
                     "objects" if any("waveform:" in l for l in failed) else "-",
                     "objects" if any("decoder:" in l for l in failed) else "-",
                     "objects" if any("rx:" in l for l in failed) else "-",
                     what, "" if ok else "   <-- WRONG VERDICT"))
            if not ok:
                sys.stdout.write(run.stdout + run.stderr)
            if fault == "none":
                case = accept.cases_for(seed)[-1]
                out = stand_in_output(case)
                moved = [c for c, _ in accept.out_changes(out)[1:]] + [c for c, _ in case.stimulus()[1:]]
                want = "RATE bytes=%d cycles=%d" % (case.payload_bytes(), max(moved) - min(moved))
                expect(rates == [want], "seed %d: %s, as the stand-in's own output and the stimulus give"
                       % (seed, rates[0] if rates else "no RATE line"))
        print()
        arg_cases = [("-mode 0=od -mode 1=od\n", True),
                     ("-mode 0=pp -mode 1=pp -config clkdiv=10\n", True),
                     ("-mo 0=pp -mo 1=od -mode 2=in -mode 3=in\n", True),
                     ("-mode 0=pp\n", False),
                     ("-mode 0=in -mode 1=pp\n", False),
                     ("-mode 0=pp -mode 1=pp -mode 2=pp\n", False),
                     ("-mode 0=pp -mode 1=pp -mode 3=od\n", False),
                     ("-mode 0=pp -mode 1=pp -mode 1=xx\n", False),
                     ("-mode 0=pp -mode 1=pp -tx other.txt\n", False),
                     ("-mode 0=pp -mode 1=pp -s other.txt\n", False),
                     ("-mode 0=pp -mode 1=pp -cycles 5\n", False),
                     ("-mode 0=pp -mode 1=pp -inputs 0xff\n", False),
                     ("-mode 0=pp -mode 1=pp -c clkdiv=1\n", False),
                     ("-mode 0=pp -mode 1=pp\n-config clkdiv=1\n", False),
                     ("-mode 0=pp -mode\n", False)]
        dirs = [stand_in(parent, "none", run_args=t, name="args%d" % n) for n, (t, _) in enumerate(arg_cases)]
        with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
            res = list(pool.map(lambda d: judge(d, seeds[0], env), dirs))
        for (text, good), (run, lines) in zip(arg_cases, res):
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r: %s" % (text, "accepted" if good else lines[0][:100]))
        print()
        real = [("real_idle",
                 "; Not Wiegand firmware: one instruction that loops on itself and drives no pin.\n"
                 "idle:   jmp idle\n", "-mode 0=pp -mode 1=pp\n"),
                ("real_d0_low",
                 "; Not Wiegand firmware: drives P0 low once, then loops on itself.\n"
                 "        set pins, 0\n"
                 "idle:   jmp idle\n", "-mode 0=pp -mode 1=pp\n")]
        dirs = [real_sim_folder(parent, n, p, a) for n, p, a in real]
        with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
            res = list(pool.map(lambda d: judge(d, seeds[0], env), dirs))
        for (name, _, _), (run, lines) in zip(real, res):
            cases = [l for l in lines if l.startswith("case ")]
            clean = all(": FAIL" in l and "simulator:" not in l and "judge:" not in l for l in cases)
            expect(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == N_CASES and clean
                   and not any(l.startswith("RATE") for l in lines) and not run.stderr.strip(),
                   "real pe_sim, %s: every case fails cleanly, no RATE line (%s | %s)"
                   % (name, cases[0][:120] if cases else run.stdout[:100] + run.stderr[:100],
                      cases[3][:120] if len(cases) > 3 else ""))
    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
