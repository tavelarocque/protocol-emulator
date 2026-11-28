#!/usr/bin/env python3
"""Checks the hidden test before any firmware exists.

Usage: selftest.py [seed ...]

1. The interface: tx_words gives the words printed in the task sheet.
2. The sheet's example table: its bits and its Data and Strobe levels are
   what accept.encode and the generator's own toggle rule give.
3. Waveforms: for each seed, every good waveform of ideal_wave.py must pass
   accept.judge and every broken one must fail, on three runs per seed.
   Which check (waveform, decoder) caught each fault is printed.
4. The whole judge end to end: a stand-in pe_sim that prints the ideal
   waveform for the words it is given must get ACCEPT PASS and a RATE line
   equal to the generator's own span; one that prints a broken waveform
   must get ACCEPT FAIL.
5. Hand-in rules: run_args.txt files that must be accepted or refused.
6. The real simulator: the kit's pe_sim with two programs that are not
   SpaceWire firmware must fail every case cleanly, with no RATE line.

Prints SELFTEST PASS or SELFTEST FAIL last."""
import os
import random
import re
import stat
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept        # noqa: E402
import ideal_wave    # noqa: E402

KIT = os.environ.get("SPACEWIRE_KIT", os.path.join(HERE, "..", "..", "kits", "spacewire"))
TASK = os.path.join(KIT, "TASK.md")
bad_count = 0


def report(ok, text):
    global bad_count
    if not ok:
        bad_count += 1
    print(("ok    " if ok else "WRONG ") + text)


def check_interface():
    words = accept.tx_words([([0x12, 0x34], "EOP"), ([0x56], "EEP")])
    report(words == [0x0012, 0x0134, 0x0256], "interface: the sheet's words are %s"
           % ", ".join("0x%04X" % w for w in words))
    text = open(TASK).read()
    report("0x0012, 0x0134, 0x0256" in text, "interface: the sheet prints those words")
    report(accept.tx_words([([0xA5], "EOP")]) == [0x01A5], "interface: one byte with EOP is 0x01A5")
    report(accept.tx_words([([0xA5], "EEP")]) == [0x02A5], "interface: one byte with EEP is 0x02A5")


def check_example():
    text = open(TASK).read()
    rows = re.findall(r"^\| (ESC|FCT|EOP|data 0xA5) \| ([01 ]+) \| [^|]+\| ([01 ]+) \| ([01 ]+) \|$",
                      text, re.M)
    bits = [int(b) for r in rows for b in r[1].split()]
    dl = [int(b) for r in rows for b in r[2].split()]
    sl = [int(b) for r in rows for b in r[3].split()]
    want = accept.encode(accept.stream_chars([([0xA5], "EOP")], 1, 1))
    report(len(rows) == 6 and bits == want, "example: the table's %d bits equal accept.encode" % len(bits))
    out = ideal_wave.wave([([0xA5], "EOP")], 1500 + 5 * 40, nulls_before=1, start=1500)
    ch = accept.ds_changes(out)[2:]
    report([d for _, d, _ in ch][:30] == dl and [s for _, _, s in ch][:30] == sl,
           "example: the table's Data and Strobe columns equal the generator's lines")
    report(dl == bits, "example: Data equals the bits")


def run_waves(seed):
    rng = random.Random(seed)
    cases = [("the task sheet's words", [([0x12, 0x34], "EOP"), ([0x56], "EEP")]),
             accept.cases_for(seed)[6],
             ("random", [([rng.randrange(256) for _ in range(rng.randint(1, 20))],
                          rng.choice(("EOP", "EEP"))) for _ in range(rng.randint(2, 6))])]
    caught = {}
    for name, packets in cases:
        cycles = accept.run_cycles(packets)
        for label, opt in ideal_wave.GOOD.items():
            errs = accept.judge(packets, ideal_wave.wave(packets, cycles, seed=seed, **opt), cycles)
            report(not errs, "seed %d, %s, good %s%s" % (seed, name, label,
                                                         "" if not errs else ": " + errs[0]))
        for label, opt in ideal_wave.BAD.items():
            errs = accept.judge(packets, ideal_wave.wave(packets, cycles, seed=seed, **opt), cycles)
            kinds = sorted({e.split(":")[0] for e in errs})
            caught.setdefault(label, set()).update(kinds)
            report(bool(errs), "seed %d, %s, broken %s: %s" % (seed, name, label,
                                                              errs[0] if errs else "PASSED"))
    return caught


FAKE = r'''#!/bin/sh
exec python3 -B -I "%s" "$@"
'''

FAKE_PY = r'''import sys
sys.path.insert(0, %r)
import ideal_wave
args = sys.argv[1:]
tx = args[args.index("-tx") + 1]
cycles = int(args[args.index("-cycles") + 1])
words = [int(l, 0) for l in open(tx) if l.strip()]
packets, cur = [], []
for w in words:
    cur.append(w & 0xFF)
    if w & 0x300:
        packets.append((cur, "EOP" if w & 0x100 else "EEP"))
        cur = []
opt = %r
sys.stdout.write(ideal_wave.wave(packets, cycles, **opt))
'''


def end_to_end(seed):
    for label, opt, want_pass in (("ideal", {}, True),
                                  ("one parity bit wrong", {"fault": "parity"}, False),
                                  ("bits of 6 cycles", {"period": 6}, False)):
        with tempfile.TemporaryDirectory() as d:
            py = os.path.join(d, "fake_sim.py")
            with open(py, "w") as f:
                f.write(FAKE_PY % (HERE, opt))
            sim = os.path.join(d, "pe_sim")
            with open(sim, "w") as f:
                f.write(FAKE % py)
            os.chmod(sim, os.stat(sim).st_mode | stat.S_IEXEC)
            open(os.path.join(d, "spacewire.s"), "w").close()
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write("-mode 0=pp -mode 1=pp\n")
            out = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                                 capture_output=True, text=True)
        lines = out.stdout.splitlines()
        passed = out.returncode == 0 and lines[-1] == "ACCEPT PASS"
        if want_pass:
            packets = accept.cases_for(seed)[-1][1]
            cycles = accept.run_cycles(packets)
            moved = [c for c, _, _ in accept.ds_changes(ideal_wave.wave(packets, cycles))[1:]]
            rate = "RATE bytes=%d cycles=%d" % (accept.payload_bytes(packets), moved[-1] - moved[0])
            report(passed and rate in lines, "end to end, seed %d, %s: %s; %s"
                   % (seed, label, lines[-1], next((l for l in lines if l.startswith("RATE")), "no RATE")))
        else:
            fails = sum(1 for l in lines if l.startswith("case") and "FAIL" in l)
            report(not passed and fails == len(accept.cases_for(seed)),
                   "end to end, seed %d, %s: %s, %d of %d cases failed"
                   % (seed, label, lines[-1], fails, len(accept.cases_for(seed))))


def check_args():
    good = ["-mode 0=pp -mode 1=pp",
            "-config clkdiv=1,autopull=1,threshold=10 -mode 0=pp -mode 1=pp -mode 2=pp"]
    bad = ["-mode 0=pp -mode 1=pp -tx x", "-mode 0=pp -mode 1=pp -t x",
           "-mode 0=pp -mode 1=pp -cycles 9", "-mode 0=pp -mode 1=pp -inputs 0x00",
           "-mode 0=pp -mode 1=pp -stimulus f", "-mode 0=pp -mode 1=pp -c 1",
           "-mode 0=pp", "-mode 0=pp -mode 1=od", "-mode 0=pp -mode 1",
           "-mode 0=pp -mode 1=pp -config"]
    for a in good + bad:
        args = a.split()
        problem = accept.args_problem(args)
        if not problem:
            try:
                problem = accept.modes_problem(accept.modes_of(args))
            except (ValueError, KeyError) as e:
                problem = "bad -mode (%s)" % e
        report((problem is None) == (a in good), "run_args %r: %s" % (a, problem or "accepted"))


def real_simulator(seed):
    progs = {"never writes": "l: jmp l\n",
             "drives both low once": "set pins, 0\nl: jmp l\n"}
    for label, src in progs.items():
        with tempfile.TemporaryDirectory() as d:
            os.symlink(os.path.abspath(os.path.join(KIT, "pe_sim")), os.path.join(d, "pe_sim"))
            with open(os.path.join(d, "spacewire.s"), "w") as f:
                f.write(src)
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write("-config set_base=0,set_count=2 -mode 0=pp -mode 1=pp\n")
            out = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                                 capture_output=True, text=True)
        lines = out.stdout.splitlines()
        fails = [l for l in lines if l.startswith("case") and "FAIL" in l]
        clean = all("simulator:" not in l and "judge:" not in l for l in fails)
        report(out.returncode == 1 and lines[-1] == "ACCEPT FAIL" and clean
               and len(fails) == len(accept.cases_for(seed)) and not any(l.startswith("RATE") for l in lines),
               "real pe_sim, %s: %d cases failed cleanly, %s; e.g. %s"
               % (label, len(fails), lines[-1], fails[0].split(": ", 1)[1][:90] if fails else ""))


def main(argv):
    seeds = [int(a) for a in argv[1:]] or [1, 2, 3, 7, 11]
    check_interface()
    check_example()
    caught = {}
    for seed in seeds:
        for k, v in run_waves(seed).items():
            caught.setdefault(k, set()).update(v)
    for label in ideal_wave.BAD:
        print("caught by: %-45s %s" % (label, ", ".join(sorted(caught.get(label, ())))))
    end_to_end(seeds[0])
    check_args()
    real_simulator(seeds[0])
    print("SELFTEST PASS" if not bad_count else "SELFTEST FAIL (%d wrong)" % bad_count)
    return 1 if bad_count else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
