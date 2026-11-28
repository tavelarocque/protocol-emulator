#!/usr/bin/env python3
"""Checks the judge (accept.py) for the CAN transmitting node. No chip
firmware is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.tx_words and accept.rx_words must turn the task
   sheet's own examples into the words printed in the sheet
   (../../kits/can/TASK.md).
2. The example. The sheet's table (every bit, its level and the cycle its
   slot starts), its stimulus file, its N and its arbitration example must
   be what accept.py's schedule, frame and stimulus give; and the CRC-15
   must give the sheet's check value.
3. The sheet's claim about free points: over many random frames, the line
   is never recessive for more than 5 bits in a row before the ACK slot.
4. The waveforms. For every waveform in ideal_wave.py's list of faults it
   builds a stand-in hand-in folder whose `pe_sim` is a wrapper script
   around ideal_wave.py (an ideal CAN transmitting node as a waveform
   generator, not chip firmware), runs accept.py on it from end to end
   exactly as on a real hand-in, and compares the verdict with the one that
   waveform must get. The stand-in reads the judge's TX words back into
   frames by the task sheet's rules and decides arbitration from the
   judge's stimulus file, in its own code, so a judge whose words,
   stimulus or schedule were wrong would fail the ideal waveform.
5. The RATE line, against the ideal generator's own output.
6. The hand-in rules: a run_args.txt with a flag other than -config and
   -mode, or without P0 open-drain, is refused.
7. The real simulator, with two programs that are not CAN firmware: one
   that never writes a pin, and one that pulls P0 low and then does
   nothing. The command line, the word file and the stimulus file must be
   accepted, and every case must fail cleanly.

The stand-in folders are made inside this folder and removed afterwards.
Exit status 0 only if everything is as expected."""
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

KIT = os.path.join(HERE, "..", "..", "kits", "can")
GOOD_ARGS = "-mode 0=od\n"
EXAMPLE = (False, 0x0A5, [0x81, 0x00])
EXT_EXAMPLE = (True, 0x12345678, [0x11, 0x22, 0x33])
B_EXAMPLE = (False, 0x0A4, [0x11])
FAULTS = ["good", "wrong_bit", "bad_crc", "no_stuff", "late_edge", "early_edge", "drift",
          "no_backoff", "late_backoff", "early_free", "retransmit", "ack_drive",
          "rx_wrong", "rx_late", "rx_extra", "stray_pulse"]

problems = []


def check(ok, what):
    print("%s: %s" % ("ok" if ok else "PROBLEM", what))
    if not ok:
        problems.append(what)


def stand_in(parent, fault, run_args=GOOD_ARGS, name=None):
    d = os.path.join(parent, name or fault)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" -B "%s" --fault %s "$@"\n'
                % (sys.executable, os.path.join(HERE, "ideal_wave.py"), fault))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "can.s"), "w") as f:
        f.write("; stand-in: the waveform comes from ideal_wave.py\n")
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    return d


def run_accept(d, seed):
    r = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                       capture_output=True, text=True, timeout=3600)
    return r.returncode, r.stdout


def part1():
    words = accept.tx_words([EXAMPLE, EXT_EXAMPLE])
    check(words == [0x0002, 0x00A5, 0x8100, 0x0083, 0x1234, 0x5678, 0x1122, 0x3300],
          "the sheet's TX words for its two example frames")
    check(accept.tx_words([(False, 0x7EF, [])]) == [0x0000, 0x07EF], "a frame with DLC 0 has no data words")
    check(accept.rx_words([EXAMPLE, EXT_EXAMPLE], [B_EXAMPLE]) == [0, 1],
          "the sheet's report words for its arbitration example")
    check(accept.rx_windows([EXAMPLE, EXT_EXAMPLE], [B_EXAMPLE])[0] == (2000, 11120),
          "the window of the first report word in the arbitration example")


def part2():
    with open(os.path.join(KIT, "TASK.md")) as f:
        sheet = f.read()
    rows = re.findall(r"^\| (\d+(?: to \d+)?) \| ([^|]+?) \| ([01]) \| (\d+)(?: to (\d+))? \|$", sheet, re.M)
    sent, ack, _, crc = accept.frame_info(EXAMPLE)
    table = []
    for k, field, level, c0, c1 in rows:
        ks = [int(x) for x in k.split(" to ")]
        ks = list(range(ks[0], ks[-1] + 1))
        for i, kk in enumerate(ks):
            table.append((kk, field.strip(), int(level), int(c0) + 160 * i))
    check([t[0] for t in table] == list(range(len(sent))), "the example table has every bit, 0 to %d" % (len(sent) - 1))
    check([t[2] for t in table] == sent, "the example table's levels are the frame's bits")
    check(all(t[3] == accept.start(t[0]) for t in table), "the example table's cycles are the slots'")
    check([t[0] for t in table if t[1] == "stuff bit"] == [17, 26, 34, 40], "the example's stuff bits")
    check([t[0] for t in table if t[1] == "ACK slot"] == [ack], "the example's ACK slot")
    check(crc == 0x1659 and "CRC is 0x1659" in sheet, "the example's CRC")
    bits = []
    for ch in b"123456789":
        bits += accept.msb_bits(ch, 8)
    check(accept.crc15(bits) == 0x059E and "0x059E" in sheet, "CRC-15/CAN check value 0x059E")
    stim = accept.stimulus([EXAMPLE], [])
    check(stim == [(0, 0xFF), (10800, 0xFE), (10960, 0xFF)], "the example's stimulus file")
    check(accept.run_cycles([EXAMPLE], []) == 14720 and "N is 14720" in sheet, "the example's N")
    sched, last = accept.schedule([EXAMPLE], [])
    check(last == 67 and accept.start(last) == 12720, "the example's next free point, slot 67, cycle 12720")
    sched, last = accept.schedule([EXAMPLE, EXT_EXAMPLE], [B_EXAMPLE])
    a0 = sched[0]
    bsent, back, _, _ = accept.frame_info(B_EXAMPLE)
    check(a0[1] == "B" and a0[5] == 11, "arbitration example: the chip loses at bit 11")
    check(len(bsent) == 54 and back == 45 and accept.start(back) == 9200,
          "arbitration example: node B's frame is 54 bits, ACK slot 45 at cycle 9200")
    check(sched[1][0] == 57 and accept.start(57) == 11120 and sched[1][1] == "chip",
          "arbitration example: next free point slot 57, cycle 11120, the chip's next frame")
    lv = accept.ideal_chip_levels([EXAMPLE, EXT_EXAMPLE], [B_EXAMPLE], accept.run_cycles([EXAMPLE, EXT_EXAMPLE], [B_EXAMPLE]))
    check(lv[3759] == 0 and all(lv[c] == 1 for c in range(3760, 11120)),
          "arbitration example: the chip is released from cycle 3760 to the next free point")


def part3():
    rng = random.Random(5)
    worst = 0
    for _ in range(20000):
        f = accept.random_frame(rng)
        sent, ack, _, _ = accept.frame_info(f)
        run = 0
        for b in sent[:ack]:
            run = run + 1 if b else 0
            worst = max(worst, run)
    check(worst <= 5, "before the ACK slot the line is recessive for at most %d bits in a row (5 claimed)" % worst)


def part4(seeds, parent):
    for seed in seeds:
        for fault in FAULTS:
            d = stand_in(parent, fault, name="%s_%d" % (fault, seed))
            code, out = run_accept(d, seed)
            last = out.strip().splitlines()[-1] if out.strip() else ""
            fails = [l for l in out.splitlines() if ": FAIL" in l]
            if fault == "good":
                check(code == 0 and last == "ACCEPT PASS", "seed %d: the ideal waveform passes" % seed)
                if code != 0:
                    print(out)
            else:
                check(code != 0 and last == "ACCEPT FAIL",
                      "seed %d: fault %s fails (%d of the cases)" % (seed, fault, len(fails)))
                if fails:
                    print("      first: " + fails[0][:220])


def part5(parent):
    d = stand_in(parent, "good", name="rate")
    code, out = run_accept(d, 1)
    m = re.search(r"^RATE bytes=(\d+) cycles=(\d+)$", out, re.M)
    name, chip, other = accept.cases_for(1)[-1]
    with tempfile.TemporaryDirectory() as t:
        tx = os.path.join(t, "tx")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in accept.tx_words(chip)))
        st = os.path.join(t, "st")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % c for c in accept.stimulus(chip, other)))
        r = subprocess.run([os.path.join(d, "pe_sim"), "run", "x.s", "-tx", tx, "-stimulus", st,
                            "-cycles", str(accept.run_cycles(chip, other))], capture_output=True, text=True)
    pins = [int(l.split()[1]) for l in r.stdout.splitlines() if l.startswith("pins")][1:]
    want = (accept.sent_bytes(chip, other), pins[-1] - pins[0])
    check(m is not None and (int(m.group(1)), int(m.group(2))) == want,
          "RATE line %s is the last case's sent bytes and span %r" % (m.group(0) if m else None, want))


def part6(parent):
    for name, args in (("pushpull", "-mode 0=pp\n"), ("noflag", "\n"), ("cycles", "-mode 0=od -cycles 5\n"),
                       ("inputs", "-mode 0=od -inputs 0xff\n"), ("other", "-mode 0=od -verbose 1\n")):
        d = stand_in(parent, "good", run_args=args, name="args_" + name)
        code, out = run_accept(d, 1)
        check(code != 0 and out.startswith("setup: FAIL"), "run_args.txt %r is refused" % args.strip())
    d = stand_in(parent, "good", run_args="-config clkdiv=1 -mode 0=od -mode 3=pp\n", name="args_ok")
    code, out = run_accept(d, 1)
    check(code == 0, "run_args.txt with -config and extra pin modes is accepted")


def part7(parent):
    progs = {"idle": "loop: jmp loop\n", "low": "set pins, 0\nloop: jmp loop\n"}
    for name, src in progs.items():
        d = os.path.join(parent, "real_" + name)
        os.mkdir(d)
        shutil.copy(os.path.join(KIT, "pe_sim"), os.path.join(d, "pe_sim"))
        with open(os.path.join(d, "can.s"), "w") as f:
            f.write(src)
        with open(os.path.join(d, "run_args.txt"), "w") as f:
            f.write("-config set_base=0,set_count=1 -mode 0=od\n")
        code, out = run_accept(d, 1)
        lines = out.strip().splitlines()
        cases = [l for l in lines if l.startswith("case ")]
        clean = all(": FAIL: " in l and "simulator:" not in l and "judge:" not in l for l in cases)
        check(code != 0 and lines[-1] == "ACCEPT FAIL" and len(cases) == len(accept.cases_for(1)) and clean,
              "the real simulator with a program that %s: every case fails cleanly"
              % ("never writes a pin" if name == "idle" else "pulls P0 low"))
        if cases:
            print("      first: " + cases[0][:220])


def main(argv):
    seeds = [int(a) for a in argv[1:]] or [1]
    part1()
    part2()
    part3()
    parent = tempfile.mkdtemp(prefix="standin_", dir=HERE)
    try:
        part4(seeds, parent)
        part5(parent)
        part6(parent)
        part7(parent)
    finally:
        shutil.rmtree(parent)
    print("SELFTEST %s (%d problem%s)" % ("PASS" if not problems else "FAIL", len(problems),
                                          "" if len(problems) == 1 else "s"))
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
