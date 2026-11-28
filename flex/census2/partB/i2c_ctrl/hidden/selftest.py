#!/usr/bin/env python3
"""Checks the judge (accept.py) for the I2C controller. No chip firmware is
involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.tx_words and accept.rx_words must turn the task
   sheet's examples into the words printed in the sheet
   (../../kits/i2c_ctrl/TASK.md), and the stand-in's own parser must read
   the judge's words back into the same transactions.
2. The example. The sheet's table (every SCL fall and rise, every bit, the
   START, repeated START and STOP), its stimulus file and its N must be what
   accept.py's plan gives, and the decoder must read the ideal bus as the
   example's conditions and bytes.
3. The waveforms. For every waveform in ideal_wave.FAULTS it builds a
   stand-in hand-in folder whose `pe_sim` is a wrapper around ideal_wave.py
   (an ideal I2C controller as a waveform generator, not chip firmware), runs
   accept.py on it from end to end exactly as on a real hand-in, and compares
   the verdict with the one that waveform must get.
4. The RATE line, against the ideal generator's own output.
5. The hand-in rules: a run_args.txt with a flag other than -config and
   -mode, or without both pins open-drain, is refused.
6. The real simulator, with two programs that are not I2C firmware: one
   that never writes a pin, and one that pulls SCL low and then does
   nothing. The command line, the word file and the stimulus file must be
   accepted, and every case must fail cleanly.

The stand-in folders are made in a temporary folder and removed afterwards.
Exit status 0 only if everything is as expected."""
import concurrent.futures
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

KIT = os.path.join(HERE, "..", "..", "kits", "i2c_ctrl")
T = accept.T
EXAMPLE = [T(0x6B, True, [0x9E], restart=True), T(0x6B, False, [0x17, 0xC4], stretch={1: 30})]
N_CASES = len(accept.cases_for(1))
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
    with open(os.path.join(d, "i2c_ctrl.s"), "w") as f:
        f.write("; placeholder: the stand-in simulator never reads this file\n")
    return d


def real_sim_folder(parent, name, program, run_args=GOOD_ARGS):
    d = os.path.join(parent, name)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "i2c_ctrl.s"), "w") as f:
        f.write(program)
    return d


def judge(d, seed):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True)
    return run, run.stdout.splitlines()


def sheet_rows(raw):
    """From the example table: [(SCL fall, SCL rise, bit)] for every clock and
    ending low phase, and [(kind, SDA edge cycle)] for START, Sr and STOP."""
    clocks, sda = [], []
    for line in raw.splitlines():
        cells = [c.strip() for c in line.split("|")[1:-1]]
        if len(cells) != 5 or not re.match(r"^\d, ", cells[0]):
            continue
        field, fall, rise, bits, who = cells
        m = re.match(r"SDA (falls|rises) at (\d+)", bits)
        if m:
            sda.append((field.split(", ")[1], int(m.group(2))))
            continue
        rng = lambda s: (list(range(int(s.split(" to ")[0]), int(s.split(" to ")[1]) + 1, 104))
                         if " to " in s else [int(s)])
        falls, rises = rng(fall), rng(rise)
        if bits.endswith("each"):
            bl = [int(bits.split()[0])] * len(falls)
        else:
            bl = [int(x.split()[0]) for x in bits.split(", ")]
        assert len(falls) == len(rises) == len(bl), line
        clocks += list(zip(falls, rises, bl))
    return clocks, sda


def main(argv):
    seeds = [int(s) for s in argv] or [1]
    wrong = 0

    def expect(ok, what):
        nonlocal wrong
        wrong += not ok
        print("%-5s %s" % ("ok" if ok else "WRONG", what), flush=True)

    with open(os.path.join(KIT, "TASK.md")) as f:
        raw = f.read()
    sheet = " ".join(raw.split())

    # 1. The interface.
    expect(accept.tx_words(EXAMPLE) == [0x11EB, 0x026B, 0x0017, 0x00C4] and "0x11EB, 0x026B, 0x0017, 0x00C4" in sheet,
           "interface: the example is the words 0x11EB, 0x026B, 0x0017, 0x00C4")
    expect(accept.rx_words(EXAMPLE) == [0x009E, 0x0100, 0x0100]
           and "the firmware pushes 0x009E, 0x0100, 0x0100" in sheet,
           "interface: the firmware pushes 0x009E, 0x0100, 0x0100")
    expect(accept.tx_words([T(0x20, False, [0x55])]) == [0x0120, 0x0055] and "0x0120, 0x0055" in sheet,
           "interface: a one-byte write of 0x55 to 0x20 is 0x0120, 0x0055")
    expect(accept.rx_words([T(0x21, False, [1, 2], nack=0), T(0x22, False, [1, 2, 3], nack=2),
                            T(0x23, True, [7, 8, 9], timeout=2), T(0x24, True, [5], nack=0)])
           == [0x0200, 0x0300, 7, 8, 0x0400, 0x0200],
           "interface: status words 0x0200, 0x0300, 0x0400, and read bytes before a timeout")
    tr = [T(0x11, False, [1, 2], restart=True), T(0x12, True, [0] * 15), T(0x77, False, [0xFF] * 3)]
    expect(ideal_wave.frames_of(accept.tx_words(tr))
           == [(0x11, False, 2, True, [1, 2]), (0x12, True, 15, False, []), (0x77, False, 3, False, [255] * 3)],
           "interface: the stand-in reads the judge's words back into the same transactions")

    # 2. The example.
    plan = accept.Plan(EXAMPLE)
    clocks, sda = sheet_rows(raw)
    want = [(p["F"], p["rise"], p["bit"] if p["owner"] else p["need"]) for p in plan.phases]
    expect(clocks == want, "example: the sheet's table has every SCL fall, rise and bit of the plan "
                           "(%d low phases)" % len(want))
    expect(sda == [("START", 1000), ("repeated START", 3032), ("STOP", 6022)]
           and [e[2] for e in plan.sda_edges] == [1000, 3032, 6022],
           "example: START at 1000, repeated START at 3032, STOP at 6022")
    m = re.search(r"For the example it is\n\n((?:    \d+ [0-9a-f]+\n)+)", raw)
    lines = [tuple(l.split()) for l in m.group(1).splitlines()] if m else []
    expect([(int(a), int(b, 16)) for a, b in lines] == plan.stimulus(),
           "example: the sheet's stimulus file is the judge's (%d lines)" % len(lines))
    expect(plan.cycles == 8022 and "(8022 for the example)" in sheet, "example: N = 8022")
    expect(accept.check_plan(EXAMPLE, plan) == [], "example: the ideal bus passes and decodes as wanted")
    expect("Start repeat" in accept.want_annotations(EXAMPLE), "example: the decoder sees a repeated START")

    # 3 and 4. The waveforms and RATE, all seeds, in parallel.
    with tempfile.TemporaryDirectory() as tmp:
        jobs = []
        for seed in seeds:
            for fault in ideal_wave.FAULTS:
                jobs.append((seed, fault, stand_in(tmp, fault, name="%s-%d" % (fault, seed))))
        with concurrent.futures.ThreadPoolExecutor(max_workers=16) as pool:
            results = list(pool.map(lambda j: (j, judge(j[2], j[0])), jobs))
        for (seed, fault, d), (run, out) in results:
            must_pass, what = ideal_wave.FAULTS[fault]
            passed = run.returncode == 0 and out and out[-1] == "ACCEPT PASS"
            fails = [l for l in out if l.startswith("case ") and "FAIL" in l]
            judge_faults = [l for l in out if "judge:" in l]
            ok = passed == must_pass and not judge_faults and len([l for l in out if l.startswith("case ")]) == N_CASES
            first = "" if passed else (fails[0].split(": FAIL: ", 1)[-1][:150] if fails else out[-2:])
            expect(ok, "seed %d, %s (%s): %s%s" % (seed, fault, what, "pass" if passed else
                                                    "fail, %d of %d cases" % (len(fails), N_CASES),
                                                    "" if passed else "; first: %s" % first))
            if fault == "none":
                rate = [l for l in out if l.startswith("RATE ")]
                # the last case's span, from the generator's own output
                name, trans = accept.cases_for(seed)[-1]
                p = accept.Plan(trans)
                with tempfile.TemporaryDirectory() as d2:
                    tx, st = os.path.join(d2, "tx"), os.path.join(d2, "st")
                    open(tx, "w").write("".join("%d\n" % w for w in accept.tx_words(trans)))
                    open(st, "w").write("".join("%d %02x\n" % cv for cv in p.stimulus()))
                    g = subprocess.run([os.path.join(d, "pe_sim"), "run", "x.s", "-tx", tx, "-stimulus", st,
                                        "-cycles", str(p.cycles)], capture_output=True, text=True)
                outs, _ = accept.parse_sim(g.stdout)
                span = outs[-1][0] - outs[1][0]
                want_rate = "RATE bytes=%d cycles=%d" % (accept.payload_bytes(trans), span)
                expect(rate == [want_rate], "seed %d: RATE line %s equals the generator's span (%s)"
                       % (seed, rate, want_rate))

        # 5. The hand-in rules.
        rules = [(GOOD_ARGS, True), ("-mode 1=od -mode 0=od -config clkdiv=4\n", True),
                 ("-con clkdiv=2,timeout=100 -m 0=od -m 1=od\n", True),
                 ("-mode=0=od\n", False), ("-mode 0=pp -mode 1=od\n", False), ("-mode 0=od -mode 1=pp\n", False),
                 ("-mode 0=od\n", False), ("-mode 0=od -mode 1=od -cycles 5\n", False),
                 ("-mode 0=od -mode 1=od -tx x\n", False), ("-mode 0=od -mode 1=od -stimulus x\n", False),
                 ("-mode 0=od -mode 1=od -inputs 0xff\n", False), ("-mode 0=od -mode 1=od -c\n", False),
                 ("-mode 0=od\n-mode 1=od\n", False)]
        for k, (args, good) in enumerate(rules):
            d = stand_in(tmp, "none", run_args=args, name="rules%d" % k)
            if good:
                # only the setup matters here: run one seed's judge is slow, so check the parse
                a = args.split()
                ok = accept.args_problem(a) is None and accept.modes_problem(accept.modes_of(a)) is None
            else:
                run, out = judge(d, 1)
                ok = run.returncode != 0 and out and out[0].startswith("setup: FAIL") and out[-1] == "ACCEPT FAIL"
            expect(ok, "hand-in rules: %r is %s" % (args, "accepted" if good else "refused"))

        # 6. The real simulator, with programs that are not I2C firmware.
        progs = [("idle", "l: jmp l\n", GOOD_ARGS),
                 ("sclow", "set pins, 0\nl: jmp l\n", "-config set_base=1 -mode 0=od -mode 1=od\n")]
        for name, prog, args in progs:
            d = real_sim_folder(tmp, name, prog, args)
            run, out = judge(d, 1)
            cases = [l for l in out if l.startswith("case ")]
            ok = (run.returncode == 1 and out[-1] == "ACCEPT FAIL" and len(cases) == N_CASES
                  and all("FAIL" in l and "simulator:" not in l and "judge:" not in l for l in cases)
                  and not any(l.startswith("RATE") for l in out))
            expect(ok, "real pe_sim, %s program: all %d cases fail cleanly (%s)"
                   % (name, len(cases), cases[0].split(": FAIL: ", 1)[-1][:100] if cases else out[-2:]))

    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
