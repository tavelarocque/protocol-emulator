#!/usr/bin/env python3
"""Checks the judge (accept.py) for the CAN receiver. No chip firmware is
involved.

Usage: selftest.py [seed ...]        (default: seeds 1 2 3)

1. The interface. accept.words_for must turn the task sheet's examples
   into the words printed in the sheet (KIT/TASK.md).
2. The example. The sheet's bit table (every bit, its level and the cycle
   it starts), CRC, check value, stimulus file, N, ACK window, and its
   damaged example (words, error flag, the retransmission's start) must be
   what accept.py's generator gives.
3. The sheet's numbers. ISO 11898-1's tolerance formula with the sheet's
   bit timing gives 1.0 %; over many random frames the CRC delimiter is at
   most 9 bits after the last recessive-to-dominant edge; a node with an
   exact clock samples the CRC delimiter no later than about 30 cycles
   before the ACK slot at the fast extreme.
4. The ACK window against the decoder: on every case of the seeds, an ACK
   at each corner of the window (earliest and latest start, shortest and
   longest) is read by sigrok's decoder as the content intended, and
   passes the judge's own ACK check.
5. The receivers. For the ideal receiver and every broken one in
   ideal_rx.py it builds a stand-in hand-in folder whose `pe_sim` is a
   wrapper around ideal_rx.py (an ideal CAN receiver in Python, not chip
   firmware), runs accept.py on it from end to end exactly as on a real
   hand-in, and compares the verdict with the one that receiver must get.
   ideal_rx.py reads only the stimulus file and shares no code with
   accept.py, so a judge whose stimulus, words or ACK windows were wrong
   would fail the ideal receiver.
6. The RATE line, against the ideal receiver's own output.
7. The hand-in rules: run_args.txt files with a forbidden flag, without
   P0 open-drain, or naming another thread-1 file are refused; one with
   every allowed flag is accepted and passed on.
8. The real simulator (the kit's pe_sim), with two programs that are not
   CAN firmware, made in a temporary folder: one that never writes a pin
   and one that pulls P0 low and stays there, the second also with
   -sampler, -bypass, -config1 and -thread1. The command lines must be
   accepted, and every case must fail cleanly (no "judge:" or
   "simulator:" objection).

Stand-in folders are made in a temporary folder and removed afterwards.
Exit status 0 only if everything is as expected."""
import math
import os
import random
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

KIT = os.environ.get("CAN_KIT", "/Users/tavelarocque/census3-kits/can")
GOOD_ARGS = "-mode 0=od\n"
FAULTS = ["good", "rx1_only", "wrong_bit", "no_destuff", "free_run", "late_ack", "early_ack",
          "short_ack", "long_ack", "no_ack", "ack_damaged", "status_wrong", "no_status_bad",
          "extra_word", "late_status", "stray_pulse", "ext_flag", "both_threads"]
PASSING = ("good", "rx1_only")

problems = []


def check(ok, what):
    print("%s: %s" % ("ok" if ok else "PROBLEM", what))
    if not ok:
        problems.append(what)


def stand_in(parent, fault, run_args=GOOD_ARGS, name=None, t1=False):
    d = os.path.join(parent, name or fault)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" -B "%s" --fault %s "$@"\n'
                % (sys.executable, os.path.join(HERE, "ideal_rx.py"), fault))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "can.s"), "w") as f:
        f.write("; stand-in: the receiver is ideal_rx.py\n")
    if t1:
        with open(os.path.join(d, "can_t1.s"), "w") as f:
            f.write("; stand-in\n")
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    return d


def run_accept(d, seed):
    r = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                       capture_output=True, text=True, timeout=3600)
    return r.returncode, r.stdout


def part1():
    check(accept.words_for(accept.EXAMPLE, None) == [0x02C5, 0x0000, 0x0003, 0x001F, 0x0080, 0x007E, 0x0001],
          "the sheet's words for its base example")
    check(accept.words_for(accept.EXT_EXAMPLE, None) == [0x06AF, 0x0004, 0xDE01, 0x0001, 0x0042, 0x0001],
          "the sheet's words for its extended example")
    check(accept.words_for(accept.EXAMPLE, ("data", 9)) == [0x02C5, 0x0000, 0x0003, 0x001F, 0x00C0, 0x007E, 0x0000],
          "the sheet's words for its damaged example")
    check(accept.words_for((False, 0x123, []), ("crc", 3)) == [0x0123, 0x0000, 0x0000, 0x0000],
          "a frame with DLC 0 and a damaged CRC: no data words, status 0")
    w = accept.words_for((True, 0x1FBFFFFF, [1, 2]), None)
    check(w == [0x7EF, 0x0007, 0xFFFF, 2, 1, 2, 1], "extended identifier 0x1FBFFFFF: 0x7EF, 0x0007, 0xFFFF")


def part2():
    with open(os.path.join(KIT, "TASK.md")) as f:
        sheet = f.read()
    rows = re.findall(r"^\| (\d+(?: to \d+)?) \| ([^|]+?) \| (1 from T|[01]) \| (\d+)(?: to (\d+))? \|$", sheet, re.M)
    bits, ack = accept.attempt_bits(accept.EXAMPLE, None)
    table = []
    for k, field, level, c0, c1 in rows:
        ks = [int(x) for x in k.split(" to ")]
        ks = list(range(ks[0], ks[-1] + 1))
        for i, kk in enumerate(ks):
            table.append((kk, field.strip(), int(level[0]), int(c0) + 160 * i))
    check([t[0] for t in table] == list(range(len(bits))), "the example table has every bit, 0 to %d" % (len(bits) - 1))
    check([t[2] for t in table] == bits, "the example table's levels are T's bits")
    check(all(t[3] == 2000 + 160 * t[0] for t in table), "the example table's cycles are 2000 + 160 k")
    check([t[0] for t in table if t[1] == "stuff bit"] == [17, 28, 35, 44], "the example's stuff bits")
    check([t[0] for t in table if t[1] == "ACK slot"] == [ack] and ack == 63, "the example's ACK slot is bit 63")
    names = [t[1] for t in table if t[1] != "stuff bit"]
    want = (["SOF"] + ["ID bit %d" % b for b in range(10, -1, -1)] + ["RTR", "IDE", "r0"]
            + ["DLC bit %d" % b for b in range(3, -1, -1)]
            + ["data byte %d bit %d" % (i, b) for i in range(3) for b in range(7, -1, -1)]
            + ["CRC bit %d" % b for b in range(14, -1, -1)]
            + ["CRC delimiter", "ACK slot", "ACK delimiter"] + ["EOF"] * 7 + ["intermission"] * 3)
    check(names == want, "the example table's field names")
    crc = accept.crc15(accept.raw_bits(accept.EXAMPLE))
    check(crc == 0x13B7 and "Its CRC is 0x13B7" in sheet, "the example's CRC 0x13B7")
    chk = []
    for ch in b"123456789":
        chk += accept.msb_bits(ch, 8)
    check(accept.crc15(chk) == 0x059E and "0x059E" in sheet, "CRC-15/CAN check value 0x059E")
    case = accept.fixed_cases()[0]
    block = re.search(r"For a run that\nis only the frame of the example, it is\n\n((?:    .*\n)+)", sheet)
    lines = [tuple(l.split()) for l in block.group(1).splitlines()] if block else []
    check([(int(c), int(v, 16)) for c, v in lines] == case.stimulus(), "the sheet's stimulus file for the example")
    check(case.cycles() == 16000 and "N is 16000" in sheet, "the example's N is 16000")
    a = case.plan[0][3]
    check(a == 12080 and "A = 12080" in sheet and "between\ncycles 12056 and 12120" in sheet,
          "the example's A and ACK window")
    check(case.plan[0][4] == 14000 and "ends at cycle 14000" in sheet, "the example's intermission ends at 14000")
    check([(w, lo, hi) for w, lo, hi in case.words()] ==
          [(w, 2000, 14000) for w in (0x02C5, 0x0000, 0x0003, 0x001F, 0x0080, 0x007E, 0x0001)],
          "the example's words and their window")
    damaged = accept.fixed_cases()[1]
    st = damaged.stimulus()
    dbits, dack = accept.attempt_bits(accept.EXAMPLE, ("data", 9))
    check(dack == 63 and sum(1 for x, y in zip(dbits, bits) if x != y) > 0, "the damaged example: ACK slot still bit 63")
    check(dbits[30:39] == [1, 0, 0, 0, 0, 0, 1, 0, 0] and dbits[39:63] == bits[39:63],
          "the damaged example's bits 30 to 38 as the sheet says, the rest unchanged")
    check((12240, 0xFE) in st and (13200, 0xFF) in st and (14960, 0xFE) in st
          and not any(12080 <= c < 12240 or 13200 < c < 14960 for c, _ in st),
          "the damaged example: error flag 12240 to 13200, recessive until 14960, retransmission at 14960")
    check(damaged.plan[1][0] == 2000 + 81 * 160 and len(dbits) == 81, "the damaged example: bit 81 is 14960")
    check(damaged.words()[6] == (0x0000, 2000, 14960), "the damaged example: status 0 due by 14960")


def part3():
    nbt, ps1, ps2, sjw = 20, 6, 6, 4
    df = min(min(ps1, ps2) / (2 * (13 * nbt - ps2)), sjw / (20 * nbt))
    check(abs(df - 0.010) < 1e-9 and (1 + 7 + ps1) / nbt == 0.70, "ISO's tolerance with the sheet's bit timing: %.4f" % df)
    check(accept.MAX_DEV == 0.01 and abs(accept.BIT * 0.99 - 158.4) < 1e-9 and abs(accept.BIT * 1.01 - 161.6) < 1e-9,
          "Tb from 158.4 to 161.6 cycles")
    rng = random.Random(5)
    worst, late = 0, -1e9
    for _ in range(20000):
        f = accept.random_frame(rng)
        bits, ack = accept.attempt_bits(f, None)
        last_fall = max(k for k in range(1, ack - 1) if bits[k] == 0 and bits[k - 1] == 1) if any(
            bits[k] == 0 and bits[k - 1] == 1 for k in range(1, ack - 1)) else 0
        n_d = (ack - 1) - last_fall
        worst = max(worst, n_d)
        tb = accept.BIT * (1 - accept.MAX_DEV)
        a = ack * tb
        sample = last_fall * tb + accept.JITTER + n_d * accept.BIT + 112
        late = max(late, sample - a)
    check(worst <= 9, "the CRC delimiter is at most %d bits after the last falling edge (9 claimed)" % worst)
    check(-34 <= late <= -29, "an exact-clock node samples the CRC delimiter at most %.1f cycles before A "
                              "at the fast extreme (about 30 claimed)" % -late)
    check(-late > accept.ACK_EARLY, "so the earliest ACK (A - %d) comes after that sample" % accept.ACK_EARLY)


def part4(seeds):
    n = bad = 0
    for seed in seeds:
        for case in accept.cases_for(seed):
            cyc = case.cycles()
            stim = accept.per_cycle(case.stimulus(), cyc, 0xFF)
            for start in ("earliest", "latest"):
                for length in (accept.ACK_MIN, accept.ACK_MAX):
                    lv = [1] * cyc
                    for a, _ in case.acks():
                        f = math.ceil(a - accept.ACK_EARLY) if start == "earliest" else math.floor(a + accept.ACK_LATE)
                        for t in range(f, f + length):
                            lv[t] = 0
                    errs = accept.check_decoder(case, accept.bus_levels(lv, stim)) + accept.check_acks(case, lv)
                    n += 1
                    if errs:
                        bad += 1
                        print("      seed %d, %s, %s start, %d long: %s" % (seed, case.name, start, length, errs[0]))
    check(bad == 0, "the ACK window's four corners, on %d case runs: the decoder and the judge accept every one" % n)


def part5(seeds, parent):
    for seed in seeds:
        for fault in FAULTS:
            d = stand_in(parent, fault, name="%s_%d" % (fault, seed))
            code, out = run_accept(d, seed)
            last = out.strip().splitlines()[-1] if out.strip() else ""
            fails = [l for l in out.splitlines() if ": FAIL" in l]
            if fault in PASSING:
                check(code == 0 and last == "ACCEPT PASS", "seed %d: receiver %s passes" % (seed, fault))
                if code != 0:
                    print(out)
            else:
                judge_fault = any("judge:" in l or "simulator:" in l for l in fails)
                check(code != 0 and last == "ACCEPT FAIL" and not judge_fault,
                      "seed %d: receiver %s fails (%d of %d cases)" % (seed, fault, len(fails),
                                                                    len(accept.cases_for(seed))))
                if fails:
                    print("      first: " + fails[0][:230])


def part6(parent):
    d = stand_in(parent, "good", name="rate")
    code, out = run_accept(d, 1)
    m = re.search(r"^RATE bytes=(\d+) cycles=(\d+)$", out, re.M)
    case = accept.cases_for(1)[-1]
    with tempfile.TemporaryDirectory() as t:
        st = os.path.join(t, "st")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % c for c in case.stimulus()))
        r = subprocess.run([os.path.join(d, "pe_sim"), "run", "x.s", "-stimulus", st,
                            "-cycles", str(case.cycles())], capture_output=True, text=True)
    outs = [(int(l.split()[1]), int(l.split()[2], 16)) for l in r.stdout.splitlines() if l.startswith("pins")]
    cyc = case.cycles()
    p0 = [v & 1 for v in accept.per_cycle(outs, cyc, 0xFF)]
    stim = [v & 1 for v in accept.per_cycle(case.stimulus(), cyc, 0xFF)]
    bus = [x & y for x, y in zip(p0, stim)]
    ch = [c for c in range(1, cyc) if bus[c] != bus[c - 1]]
    rx = [int(l.split()[2]) for l in r.stdout.splitlines() if l.startswith("rx ")]
    # bytes of sound frames, read back from the ideal receiver's words
    i, sound = 0, 0
    while i < len(rx):
        ext = rx[i + 1] & 4
        j = i + (3 if ext else 2)
        dlc = rx[j]
        status = rx[j + 1 + dlc]
        sound += dlc if status == 1 else 0
        i = j + 2 + dlc
    want = (sound, ch[-1] - ch[0])
    check(m is not None and (int(m.group(1)), int(m.group(2))) == want,
          "RATE line %s is the last case's sound bytes and bus span %r, from the ideal receiver's output"
          % (m.group(0) if m else None, want))


def part7(parent):
    refused = (("pushpull", "-mode 0=pp\n"), ("nomode", "\n"), ("cycles", "-mode 0=od -cycles 5\n"),
               ("inputs", "-mode 0=od -inputs 0xff\n"), ("tx", "-mode 0=od -tx x\n"),
               ("tx1", "-mode 0=od -tx1 x\n"), ("stimulus", "-mode 0=od -stim x\n"),
               ("lines", "-mode 0=od -lines\n"), ("help", "-mode 0=od -help\n"),
               ("other", "-mode 0=od -verbose 1\n"), ("equals", "-mode=0=od\n"),
               ("ambiguous", "-mode 0=od -c clkdiv=1\n"), ("t1name", "-mode 0=od -thread1 other.s\n"),
               ("t1missing", "-mode 0=od -thread1 can_t1.s\n"), ("twolines", "-mode 0=od\n-config clkdiv=1\n"))
    for name, args in refused:
        d = stand_in(parent, "good", run_args=args, name="args_" + name)
        code, out = run_accept(d, 1)
        check(code != 0 and out.startswith("setup: FAIL"), "run_args.txt %r is refused: %s"
              % (args.strip(), out.splitlines()[0][13:110] if out else ""))
    full = ("-config clkdiv=1,in_msb_first=1 -mode 0=od -mode 3=pp -sampler pin=0,prescale=8,stuff=5 "
            "-bypass 0x01 -config1 clkdiv=2 -thread1 can_t1.s\n")
    d = stand_in(parent, "good", run_args=full, name="args_full", t1=True)
    code, out = run_accept(d, 1)
    check(code == 0, "run_args.txt with every allowed flag (and can_t1.s present) is accepted")
    d = stand_in(parent, "good", run_args="-mo 0=od -samp pin=0 -by 0x01 -thr ./can_t1.s\n",
                 name="args_prefix", t1=True)
    code, out = run_accept(d, 1)
    check(code == 0, "unambiguous prefixes of allowed flags are accepted, as pe_sim takes them")
    d = stand_in(parent, "good", run_args="-mode 0=od -conf clkdiv=1\n", name="args_conf")
    code, out = run_accept(d, 1)
    check(code != 0 and out.startswith("setup: FAIL"), "-conf (ambiguous: -config, -config1) is refused, "
                                                       "as pe_sim refuses it")


def part8(parent):
    sim = os.path.join(KIT, "pe_sim")
    if not os.access(sim, os.X_OK):
        check(False, "the kit's pe_sim is at %s" % sim)
        return
    programs = {
        "idle": ("loop:   jmp loop\n", "-mode 0=od\n", None),
        "low": ("        set pins, 0\nloop:   jmp loop\n",
                "-config set_base=0 -mode 0=od -sampler pin=0,prescale=8,stuff=5,shift=1 -bypass 0x00 "
                "-config1 clkdiv=1 -thread1 can_t1.s\n", "loop:   jmp loop\n"),
    }
    for name, (prog, args, t1) in programs.items():
        d = os.path.join(parent, "real_" + name)
        os.mkdir(d)
        os.symlink(sim, os.path.join(d, "pe_sim"))
        with open(os.path.join(d, "can.s"), "w") as f:
            f.write(prog)
        if t1:
            with open(os.path.join(d, "can_t1.s"), "w") as f:
                f.write(t1)
        with open(os.path.join(d, "run_args.txt"), "w") as f:
            f.write(args)
        code, out = run_accept(d, 1)
        lines = [l for l in out.splitlines() if l.startswith("case ")]
        clean = all(": FAIL: " in l and "simulator:" not in l and "judge:" not in l for l in lines)
        check(code != 0 and len(lines) == len(accept.cases_for(1)) and clean,
              "the real pe_sim with a program that is not CAN firmware (%s): every case fails cleanly" % name)
        if lines:
            print("      first: " + lines[0][:200])


def main(argv):
    seeds = [int(s) for s in argv[1:]] or [1, 2, 3]
    print("== part 1: the interface")
    part1()
    print("== part 2: the sheet's example")
    part2()
    print("== part 3: the sheet's numbers")
    part3()
    print("== part 4: the ACK window against the decoder")
    part4(seeds)
    parent = tempfile.mkdtemp(prefix="can_selftest_")
    try:
        print("== part 5: the ideal receiver and the broken ones")
        part5(seeds, parent)
        print("== part 6: the RATE line")
        part6(parent)
        print("== part 7: the hand-in rules")
        part7(parent)
        print("== part 8: the real simulator")
        part8(parent)
    finally:
        shutil.rmtree(parent, ignore_errors=True)
    print("SELFTEST %s (%d problem%s)" % ("OK" if not problems else "FAILED", len(problems),
                                         "" if len(problems) == 1 else "s"))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
