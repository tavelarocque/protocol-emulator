#!/usr/bin/env python3
"""Checks the SDQ judge before any firmware exists.

Usage: selftest.py [seed ...]   (default seeds 1 2 3)

1. The interface: the CRC, and the task sheet's example (words, CRCs,
   stimulus, run length, places) as the judge builds it.
2. Every case's stimulus decodes, through sigrok's sdq decoder, as the
   case intends (accept.check_stimulus).
3. The ideal host (ideal_wave.py, given only the TX words and the
   stimulus) passes every case; each named fault fails at least one.
4. accept.py end to end, on RUN_DIRs whose pe_sim is a wrapper around
   ideal_wave.py: the ideal host passes; faults fail; the hand-in rules
   (run_args.txt) accept every allowed flag and refuse the others.
5. The real simulator: a do-nothing program (one jump to itself, written
   to a temporary folder here and not kept) must fail.
"""
import os
import shutil
import stat
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept        # noqa: E402
import ideal_wave    # noqa: E402

KIT_PE_SIM = os.environ.get("SDQ_KIT_PE_SIM", "/Users/tavelarocque/census3-kits/sdq/pe_sim")
failures = []


def check(cond, what):
    print(("ok    " if cond else "WRONG ") + what)
    if not cond:
        failures.append(what)


def section(title):
    print("\n== " + title)


def interface():
    section("interface and the task sheet's example")
    check(accept.crc8(b"123456789") == 0xA1, "CRC-8 (X^8+X^5+X^4+1, reflected, from 0) of 123456789 is 0xA1")
    rom = accept.EXAMPLE_ROM
    check(rom.hex() == "093ba417600000ee",
          "the example ROM is 09 3B A4 17 60 00 00 EE (got %s)" % rom.hex())
    check(accept.crc8(rom) == 0, "the ROM followed by its CRC gives 0")
    check(accept.crc8([0xF0, 0x7C, 0x00]) == 0x76, "CRC of F0 7C 00 is 0x76")
    check(list(accept.EXAMPLE_MEM[0x7C:]) == [0x0E, 0x05, 0x30, 0x2F], "memory 0x7C..0x7F is 0E 05 30 2F")
    check(accept.crc8(accept.EXAMPLE_MEM[0x7C:]) == 0x6F, "CRC of 0E 05 30 2F is 0x6F")
    case = accept.cases_for(1)[0][1]
    check(accept.tx_words(case) == [0x0100, 0x027C], "example TX words 0x0100 0x027C")
    check(accept.rx_words(case) == [0x09, 0x3B, 0xA4, 0x17, 0x60, 0, 0, 0x8000, 0x0E, 0x05, 0x30, 0x2F, 0x8000],
          "example RX words as the sheet lists them")
    check(accept.run_cycles(case) == 143520, "example run is 143520 cycles")
    sched, end = accept.schedule(case)
    check(end == 141520, "a third transaction would start at 141520")
    check([t for _, t, _ in sched] == [2000, 68720], "resets fall at 2000 and 68720")
    s0, s1 = sched[0][2], sched[1][2]
    check(len(s0) == 72 and len(s1) == 80, "72 and 80 slots")
    check((s0[0][0], s0[7][0], s0[8][0], s0[71][0]) == (12000, 17320, 18080, 65960),
          "transaction 0 places 12000, 17320, 18080, 65960")
    check((s1[0][0], s1[31][0], s1[72][0], s1[79][0]) == (78720, 102280, 133440, 138760),
          "transaction 1 places 78720, 102280, 133440, 138760")
    st = accept.stimulus_lines(case)[:5]
    check(st == [(0, 0xFF), (7300, 0xFE), (8800, 0xFF), (18845, 0xFE), (19340, 0xFF)],
          "the stimulus begins as the sheet shows: %s" % st)
    check(accept.status_of(accept.tr_mem(accept.EXAMPLE_MEM, 0x10, bad1=1, bad2=1)) == 0x8003,
          "both CRCs wrong gives 0x8003")
    check(accept.status_of(accept.tr_rom(rom, present=False)) == 0x8004, "no device gives 0x8004")
    lo = accept.PD_RANGE[1]
    hi = accept.PD_RANGE[0] + accept.PP_RANGE[0]
    check((5000 + lo, 5000 + hi) == (5600, 6150), "presence certainly low from T+5600 to T+6150")
    worst = accept.SLOT - accept.TOL - (accept.TOL + accept.LOW["w0"][1])
    check(worst >= 50, "after the longest write 0 the wire is high >= 5 us before the next slot (%d cycles)" % worst)
    check(accept.HOLD_RANGE[0] - accept.TOL > 380, "the shortest device 0 is longer than half the decoder's bit")
    check(accept.PP_RANGE[0] > 912 and accept.LOW["rd"][1] < 380 and accept.LOW["w1"][1] < 380
          and accept.LOW["w0"][0] > 380 and accept.LOW["w0"][1] + accept.TOL * 2 < 912,
          "every limit sits on the right side of the decoder's thresholds (380, 912)")


def stimuli(seeds):
    section("every stimulus decodes as intended (ideal host + device, sigrok sdq)")
    for seed in seeds:
        for name, case in accept.cases_for(seed):
            bad = accept.check_stimulus(case)
            check(not bad, "seed %d, %s: %s" % (seed, name, bad[0] if bad else "decodes"))


def faults(seeds):
    section("the ideal host passes; every fault fails somewhere")
    for seed in seeds:
        for name, case in accept.cases_for(seed):
            c = accept.run_cycles(case)
            out = ideal_wave.simulate(accept.tx_words(case), accept.stimulus_lines(case), c)
            errs = accept.judge(case, out, c)
            check(not errs, "seed %d, %s: ideal %s" % (seed, name, errs[0] if errs else "passes"))
    for fault in ideal_wave.FAULTS[1:]:
        caught = []
        for name, case in accept.cases_for(seeds[0]):
            c = accept.run_cycles(case)
            out = ideal_wave.simulate(accept.tx_words(case), accept.stimulus_lines(case), c, fault)
            errs = accept.judge(case, out, c)
            if errs:
                caught.append((name, errs[0]))
        check(bool(caught), "fault %s fails %d case(s); first: %s"
              % (fault, len(caught), "%s: %s" % caught[0] if caught else "none"))


def make_run_dir(d, run_args, pe_sim=None, program="; not a program: the wrapper ignores it\n",
                 t1=False):
    os.makedirs(d, exist_ok=True)
    with open(os.path.join(d, "sdq.s"), "w") as f:
        f.write(program)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args + "\n")
    if t1:
        with open(os.path.join(d, "sdq_t1.s"), "w") as f:
            f.write(program)
    target = os.path.join(d, "pe_sim")
    if pe_sim is None:
        with open(target, "w") as f:
            f.write("#!/bin/sh\nexec %s %s \"$@\"\n" % (sys.executable, os.path.join(HERE, "ideal_wave.py")))
        os.chmod(target, os.stat(target).st_mode | stat.S_IEXEC)
    else:
        shutil.copy(pe_sim, target)


def run_accept(run_dir, seed, fault="none"):
    env = dict(os.environ, IDEAL_FAULT=fault, PYTHONDONTWRITEBYTECODE="1")
    r = subprocess.run([sys.executable, os.path.join(HERE, "accept.py"), run_dir, str(seed)],
                       capture_output=True, text=True, env=env, timeout=3600)
    return r.returncode, r.stdout


def end_to_end(seeds):
    section("accept.py end to end, the ideal host behind a pe_sim wrapper")
    with tempfile.TemporaryDirectory() as tmp:
        good = os.path.join(tmp, "good")
        make_run_dir(good, "-mode 0=od")
        for seed in seeds:
            code, out = run_accept(good, seed)
            print("   seed %d:\n      " % seed + "\n      ".join(out.splitlines()))
            check(code == 0 and out.splitlines()[-1] == "ACCEPT PASS", "seed %d: ideal host ACCEPT PASS" % seed)
            check(any(l.startswith("RATE bytes=") for l in out.splitlines()), "seed %d: RATE line printed" % seed)
        for fault in ("flip_write", "drift", "sample_late", "no_crc_check", "ignore_presence"):
            code, out = run_accept(good, seeds[0], fault)
            check(code != 0 and out.splitlines()[-1] == "ACCEPT FAIL",
                  "fault %s: ACCEPT FAIL (%d case lines fail)" % (fault, sum("FAIL" in l for l in out.splitlines()[:-1])))

        section("hand-in rules: run_args.txt")
        allowed = [
            "-mode 0=od -config threshold=8,autopush=1 -sampler pin=0,prescale=10 -bypass 0x01",
            "-mode 0=od -config1 threshold=8 -thread1 sdq_t1.s",
            "-mod 0=od -config1 clkdiv=2 -samp pin=0 -by 0x01 -th sdq_t1.s",
        ]
        for i, a in enumerate(allowed):
            d = os.path.join(tmp, "ok%d" % i)
            make_run_dir(d, a, t1=True)
            problem, found = accept.parse_args(a.split())
            check(problem is None and accept.modes_problem(found) is None, "accepted: %s" % a)
        code, out = run_accept(os.path.join(tmp, "ok1"), seeds[0])
        check(code == 0, "end to end with -thread1 and -config1: ACCEPT PASS")
        refused = [
            "-mode 0=od -tx words.txt", "-mode 0=od -tx1 w.txt", "-mode 0=od -cycles 5",
            "-mode 0=od -inputs 0xff", "-mode 0=od -stimulus s.txt", "-mode 0=od -lines",
            "-mode 0=pp", "", "-mode 0=od -c threshold=8", "-mode 0=od -thread1 other.s",
            "-mode 0=od --config threshold=8", "-mode 0=od -config",
        ]
        for i, a in enumerate(refused):
            d = os.path.join(tmp, "bad%d" % i)
            make_run_dir(d, a, t1=True)
            code, out = run_accept(d, seeds[0])
            check(code != 0 and out.startswith("setup: FAIL"), "refused: %r (%s)" % (a, out.splitlines()[0]))
        d = os.path.join(tmp, "not1")
        make_run_dir(d, "-mode 0=od -thread1 sdq_t1.s", t1=False)
        code, out = run_accept(d, seeds[0])
        check(code != 0 and out.startswith("setup: FAIL"), "refused: -thread1 without sdq_t1.s")

        section("the real simulator, a do-nothing program")
        if os.path.exists(KIT_PE_SIM):
            d = os.path.join(tmp, "idle")
            make_run_dir(d, "-mode 0=od", pe_sim=KIT_PE_SIM, program="top: jmp top\n")
            code, out = run_accept(d, seeds[0])
            print("      " + "\n      ".join(out.splitlines()[:3]))
            check(code != 0 and out.splitlines()[-1] == "ACCEPT FAIL"
                  and all("FAIL" in l for l in out.splitlines()[:-1]),
                  "the real pe_sim runs, and an idle program fails every case")
        else:
            check(False, "kit pe_sim not found at %s" % KIT_PE_SIM)


def main(argv):
    seeds = [int(a) for a in argv[1:]] or [1, 2, 3]
    interface()
    stimuli(seeds)
    faults(seeds)
    end_to_end(seeds)
    print("\nSELFTEST %s (%d wrong)" % ("PASS" if not failures else "FAIL", len(failures)))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
