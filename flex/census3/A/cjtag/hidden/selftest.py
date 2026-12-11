#!/usr/bin/env python3
"""Checks the judge (accept.py) for the cJTAG OScan1 probe. No chip firmware
is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.tx_words and accept.rx_words must turn the task
   sheet's example into the words printed in the sheet
   (/Users/tavelarocque/census3-kits/cjtag/TASK.md, or CJTAG_KIT), and the
   stand-in must read the judge's words back into the same scans.
2. The example. The sheet's start table, its packet table, its stimulus
   file, U and N must be what accept.py's schedule and stimulus give, and
   the ideal bus must decode as the example's scans.
3. The waveforms. For every waveform in ideal_wave.FAULTS it builds a
   stand-in hand-in folder whose `pe_sim` is a wrapper script around
   ideal_wave.py (an ideal probe as a waveform generator, not chip
   firmware), runs accept.py on it from end to end exactly as on a real
   hand-in, and compares the verdict with the one that waveform must get.
   The stand-in reads the judge's TX words back into scans by the task
   sheet's rules, in its own code, and reads the target's TDO bits from the
   judge's stimulus file, so a judge that built either wrongly would fail
   the ideal waveform.
4. The RATE line, against the ideal generator's own output.
5. The hand-in rules: run_args.txt with every allowed flag is accepted,
   with a flag the test gives, or without the required pin modes, is
   refused; -thread1 must name cjtag_t1.s, and with it the rx words may
   come from thread 1.
6. The real simulator, with programs that are not cJTAG firmware (one that
   never writes a pin, on one thread and on two), to show the command
   line, the word files and the stimulus file are accepted, and that every
   case fails cleanly.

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

KIT = os.environ.get("CJTAG_KIT", "/Users/tavelarocque/census3-kits/cjtag")
N_CASES = len(accept.cases_for(1))
GOOD_ARGS = "-mode 0=pp -mode 1=od\n"


def stand_in(parent, fault, run_args=GOOD_ARGS, name=None, t1=False):
    d = os.path.join(parent, name or fault)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" -B "%s" --fault %s "$@"\n'
                % (sys.executable, os.path.join(HERE, "ideal_wave.py"), fault))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "cjtag.s"), "w") as f:
        f.write("; placeholder: the stand-in simulator never reads this file\n")
    if t1:
        with open(os.path.join(d, "cjtag_t1.s"), "w") as f:
            f.write("; placeholder: the stand-in simulator never reads this file\n")
    return d


def real_sim_folder(parent, name, program, run_args=GOOD_ARGS, t1=None):
    d = os.path.join(parent, name)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "cjtag.s"), "w") as f:
        f.write(program)
    if t1:
        with open(os.path.join(d, "cjtag_t1.s"), "w") as f:
            f.write(t1)
    return d


def judge(d, seed, env):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True, env=env)
    return run, run.stdout.splitlines()


def verdict(run, lines):
    """(passed, consistent, cases, failed, rates)."""
    last_line = lines[-1] if lines else ""
    cases = [l for l in lines if l.startswith("case ")]
    failed = [l for l in cases if ": FAIL" in l]
    rates = [l for l in lines if l.startswith("RATE ")]
    passed = run.returncode == 0
    consistent = (last_line == ("ACCEPT PASS" if passed else "ACCEPT FAIL")
                  and passed == (not failed) and len(cases) == N_CASES
                  and len(rates) == (1 if len(failed) < len(cases) else 0)
                  and (not rates or lines[-2] == rates[0])
                  and not any("judge:" in l for l in cases))
    return passed, consistent, cases, failed, rates


def main(argv):
    seeds = [int(s) for s in argv] or [1]
    wrong = 0

    def expect(ok, what):
        nonlocal wrong
        wrong += not ok
        print("%-5s %s" % ("ok" if ok else "WRONG", what))

    with open(os.path.join(KIT, "TASK.md")) as f:
        raw = f.read()
    sheet = " ".join(raw.split())
    ex = accept.EXAMPLE

    # 1. The interface.
    expect(accept.tx_words(ex) == [0x2004, 0x000E, 0x1020, 0x0000, 0x0000]
           and "0x2004, 0x000E, 0x1020, 0x0000, 0x0000" in sheet,
           "interface: the example is the words 0x2004, 0x000E, 0x1020, 0x0000, 0x0000")
    expect(accept.rx_words(ex) == [0x0001, 0x0477, 0x4BA0]
           and "the firmware pushes the three words 0x0001, 0x0477, 0x4BA0" in sheet,
           "interface: the firmware pushes 0x0001, 0x0477, 0x4BA0")
    expect(accept.tx_words([("DR", 17, 0x1ABCD, 0), ("IR", 16, 0xFFFF, 0)])
           == [0x1011, 0xABCD, 0x0001, 0x2010, 0xFFFF]
           and accept.rx_words([("DR", 17, 0, 0x10001), ("IR", 1, 0, 1)]) == [0x0001, 0x0001, 0x0001],
           "interface: 17 bits take two words, bit 16 in bit 0 of the second; 16 bits take one")
    scans = [s for _, c in accept.cases_for(seeds[0]) for s in c]
    expect(ideal_wave.scans_of(accept.tx_words(scans)) == [(k, n, d) for k, n, d, _ in scans],
           "interface: the stand-in reads the judge's words back into the same scans (%d scans)"
           % len(scans))

    # 2. The example, against the sheet.
    sl, U = accept.slots(ex)
    start = sl[:20]
    expect([(u, k, v) for u, k, v, _ in start]
           == [(0, "esc", (1, 8))] + [(u, "chip", 1) for u in range(9, 14)] + [(14, "chip", 0),
                                                                              (15, "esc", (0, 6))]
           + [(22 + i, "chip", b) for i, b in enumerate([0, 0, 1, 1, 0, 0, 0, 1, 0, 0, 0, 0])],
           "example: the start is the sheet's table (reset escape at 0, JScan0 9 to 14, "
           "selection escape at 15, OAC/EC/CP 22 to 33)")
    expect(sl[8][0] == 22 and sl[20][0] == 34 and accept.place(22) == 2100 and accept.place(34) == 2700
           and "From period 34 (cycle 2700) the target is in OScan1" in sheet
           and "| 22 to 25 | 2100 to 2250 |" in raw and "| 30 to 33 | 2500 to 2650 |" in raw,
           "example: periods 22 and 34 fall at 2100 and 2700")
    pk = [(u, k, v, w) for u, k, v, w in sl if u >= 34]
    packets = [pk[i:i + 3] for i in range(0, len(pk), 3)]
    rows = []
    for p in range(6, 17):
        n, t, d = packets[p]
        rows.append((p, accept.place(n[0]), t[2], n[2], d[2], accept.place(d[0])))
    want_rows = [(6, 3600, 1, 1, None, 3700), (7, 3750, 1, 1, None, 3850), (8, 3900, 0, 1, None, 4000),
                 (9, 4050, 0, 1, None, 4150), (10, 4200, 0, 1, 1, 4300), (11, 4350, 0, 0, 0, 4450),
                 (12, 4500, 0, 0, 0, 4600), (13, 4650, 1, 0, 0, 4750), (14, 4800, 1, 1, None, 4900),
                 (15, 4950, 0, 1, None, 5050), (16, 5100, 0, 1, None, 5200)]
    expect(rows == want_rows and "| 10 | 4200 | 0 | 1 (TDI bit 0 is 0) | 1 (period falls at 4300) |" in raw
           and "| 13 | 4650 | 1 | 0 | 0 (4750) |" in raw
           and "| 6, 7, 8, 9 | 3600, 3750, 3900, 4050 | 1, 1, 0, 0 | 1 each | not driven |" in raw
           and "| 14, 15, 16 | 4800, 4950, 5100 | 1, 0, 0 | 1 each | not driven |" in raw,
           "example: the sheet's packet table for the IR scan is the judge's schedule")
    expect(accept.place(packets[20][0][0]) == 5700 and accept.place(packets[54][2][0]) == 10900
           and len(packets) == 55 and U == 199 and accept.place(U) == 10950
           and accept.run_cycles(ex) == 11950 and "U is 199 and N is 11950" in sheet,
           "example: DR shift from 5700, last TDO period at 10900, U = 199, N = 11950")
    stim_lines = re.findall(r"^    (\d+ [0-9a-f]{2})$", raw, re.M)
    expect(stim_lines == ["%d %02x" % (c, v) for c, v in accept.stimulus(ex)],
           "example: the sheet's stimulus file is the judge's (%d lines)" % len(stim_lines))
    expect(accept.check_stimulus(ex) == [] and accept.payload_bytes(ex) == 5,
           "example: the ideal bus with the sheet's stimulus passes and decodes as the sheet's scans")
    for seed in seeds:
        bad = [(name, accept.check_stimulus(sc)) for name, sc in accept.cases_for(seed)]
        expect(all(not b for _, b in bad), "seed %d: the ideal bus of every case passes (%s)"
               % (seed, [b for b in bad if b[1]][:1]))
    expect(chr(0x2014) not in raw, "the sheet has no em-dash")

    with tempfile.TemporaryDirectory(prefix="cjtag_selftest_") as parent:
        env = dict(os.environ, TMPDIR=parent)
        print()
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %-6s %s"
              % ("waveform", "seed", "expected", "judge", "cases", "waveform", "decoder", "rx", ""))
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %-6s %s"
              % ("", "", "", "", "failed", "check", "check", "check", "what it is"))
        jobs = []
        for fault in ideal_wave.FAULTS:
            d = stand_in(parent, fault)
            for seed in seeds:
                jobs.append((fault, seed, d))
        with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
            results = list(pool.map(lambda j: judge(j[2], j[1], env), jobs))
        for (fault, seed, d), (run, lines) in zip(jobs, results):
            should_pass, what = ideal_wave.FAULTS[fault]
            passed, consistent, cases, failed, rates = verdict(run, lines)
            ok = consistent and passed == should_pass
            wrong += not ok
            print("%-11s %-4d %-8s %-6s %-7s %-8s %-7s %-6s %s%s"
                  % (fault, seed, "pass" if should_pass else "fail",
                     "pass" if passed else "fail",
                     "%d/%d" % (len(failed), len(cases)),
                     "objects" if any("waveform:" in l for l in failed) else "-",
                     "objects" if any("decoder:" in l for l in failed) else "-",
                     "objects" if any("rx:" in l for l in failed) else "-",
                     what, "" if ok else "   <-- WRONG VERDICT"))
            if not ok:
                sys.stdout.write(run.stdout + run.stderr)
        print()

        # 4. RATE, from the generator's own output on the last case.
        for (fault, seed, d), (run, lines) in zip(jobs, results):
            if fault != "none":
                continue
            rates = [l for l in lines if l.startswith("RATE ")]
            sc = accept.cases_for(seed)[-1][1]
            cyc = accept.run_cycles(sc)
            with tempfile.TemporaryDirectory(dir=parent) as t:
                st = os.path.join(t, "st.txt")
                with open(st, "w") as f:
                    f.write("".join("%d %02x\n" % cv for cv in accept.stimulus(sc)))
                stim = ideal_wave.read_stimulus(st, cyc)
            clk, dat, _ = ideal_wave.waveform(ideal_wave.scans_of(accept.tx_words(sc)), stim, cyc, "none")
            moved = [c for c in range(1, cyc) if (clk[c], dat[c]) != (clk[c - 1], dat[c - 1])]
            want_rate = "RATE bytes=%d cycles=%d" % (accept.payload_bytes(sc), moved[-1] - moved[0])
            expect(rates == [want_rate], "seed %d: %s, as the generator's output gives"
                   % (seed, rates[0] if rates else "no RATE line"))
        print()

        # 5. The hand-in rules.
        rules = [
            (GOOD_ARGS, "none", False, True),
            ("-mode 1=od -mode 0=pp -config clkdiv=5,set_base=1,sideset_base=0,sideset_count=1\n",
             "none", False, True),
            ("-mo 0=pp -mo 1=od -mode 2=pp\n", "none", False, True),
            ("-mode 0=pp -mode 1=od -sampler pin=1,prescale=5 -bypass 0x02\n", "none", False, True),
            ("-mode 0=pp -mode 1=od -thread1 cjtag_t1.s -config1 clkdiv=5\n", "none", True, True),
            ("-mode 0=pp -mode 1=od -thread1 ./cjtag_t1.s\n", "rx1", True, True),
            ("-mode 0=pp -mode 1=pp\n", "none", False, False),
            ("-mode 0=od -mode 1=od\n", "none", False, False),
            ("-mode 0=pp\n", "none", False, False),
            ("-mode 0=pp -mode 1=od -tx other.txt\n", "none", False, False),
            ("-mode 0=pp -mode 1=od -tx1 other.txt\n", "none", False, False),
            ("-mode 0=pp -mode 1=od -stimulus s.txt\n", "none", False, False),
            ("-mode 0=pp -mode 1=od -cycles 5\n", "none", False, False),
            ("-mode 0=pp -mode 1=od -inputs 0xff\n", "none", False, False),
            ("-mode 0=pp -mode 1=od -lines\n", "none", False, False),
            ("-mode 0=pp -mode 1=od -c clkdiv=1\n", "none", False, False),
            ("-mode 0=pp -mode 1=od -conf clkdiv=1\n", "none", False, False),
            ("-mode 0=pp -mode 1=od -thread1 other.s\n", "none", True, False),
            ("-mode 0=pp -mode 1=od -thread1 cjtag_t1.s\n", "none", False, False),
            ("-mode 0=pp\n-mode 1=od\n", "none", False, False),
            ("-mode 0=pp -mode 1=od -mode\n", "none", False, False),
        ]
        for n, (text, fault, t1, good) in enumerate(rules):
            d = stand_in(parent, fault, run_args=text, name="args%d" % n, t1=t1)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r%s%s: %s" % (text, " (cjtag_t1.s present)" if t1 else "",
                                                " (rx words from thread 1)" if fault == "rx1" else "",
                                                "accepted" if good else lines[0][:110]))

        # 6. The real simulator, with programs that are not cJTAG firmware.
        idle = "; Not cJTAG firmware: one instruction that loops on itself and drives no pin.\nidle:   jmp idle\n"
        for name, program, args, t1 in [
                ("real_idle", idle, GOOD_ARGS, None),
                ("real_two_threads", idle, "-mode 0=pp -mode 1=od -thread1 cjtag_t1.s -config1 clkdiv=2\n", idle)]:
            d = real_sim_folder(parent, name, program, run_args=args, t1=t1)
            run, lines = judge(d, seeds[0], env)
            cases = [l for l in lines if l.startswith("case ")]
            said = "FAIL: waveform: TCKC has 0 edges"
            expect(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == N_CASES
                   and all(said in l for l in cases)
                   and not any(l.startswith("RATE") for l in lines) and not run.stderr.strip(),
                   "real pe_sim, %s: every case fails cleanly, no RATE line (%s)"
                   % (name, cases[0][:150] if cases else run.stdout[:100] + run.stderr[:100]))
    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
