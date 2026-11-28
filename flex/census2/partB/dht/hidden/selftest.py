#!/usr/bin/env python3
"""Checks the judge (accept.py) before any firmware exists.

Usage: selftest.py [seed ...]   (default 1 2)

1. Interface: the TX words, the schedule and the stimulus of the task
   sheet's example are what the sheet prints.
2. Results: the stand-in (ideal_rx.py behind a wrapper named pe_sim) with
   every fault of ideal_rx.FAULTS, judged by accept.py on every seed given;
   the "should pass" ones must pass, the others must fail.
3. RATE: for the ideal, the RATE line equals the span worked out from the
   stand-in's own output on the last case.
4. Hand-in rules: good and bad run_args.txt files.
5. The real simulator: the kit's pe_sim with two programs that are not
   reader firmware; every case must fail cleanly, with no RATE line.

Prints SELFTEST PASS or SELFTEST FAIL last."""
import os
import random
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept      # noqa: E402
import ideal_rx    # noqa: E402

KIT_SIM = os.environ.get(
    "DHT_KIT_SIM", os.path.join(HERE, "..", "..", "kits", "dht", "pe_sim"))
PASSING = ("none", "early10", "late10", "alt10", "short", "long", "latest", "nobytes", "slowflag")

problems = []


def say(ok, what):
    print(("ok    " if ok else "WRONG ") + what)
    if not ok:
        problems.append(what)


def run_dir(tmp, name, fault=None, args="-mode 0=od", program="; placeholder, not firmware\n", sim=None):
    d = os.path.join(tmp, name)
    os.makedirs(d)
    with open(os.path.join(d, "dht.s"), "w") as f:
        f.write(program)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(args + "\n")
    w = os.path.join(d, "pe_sim")
    with open(w, "w") as f:
        if sim:
            f.write("#!/bin/sh\nexec %s \"$@\"\n" % sim)
        else:
            f.write("#!/bin/sh\nDHT_FAULT=%s exec python3 -B %s \"$@\"\n"
                    % (fault, os.path.join(HERE, "ideal_rx.py")))
    os.chmod(w, 0o755)
    return d


def judge(d, seed):
    out = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True, timeout=3600)
    return out.returncode, out.stdout


def interface():
    name, rs, cseed = accept.cases_for(1)[0]
    plan, sensor, cycles = accept.build(rs, random.Random(cseed))
    p = plan[0]
    say(accept.tx_words(rs) == [0x0001], "example: the host sends the one word 0x0001")
    say(p["R"] == 30000 and p["L"] == 33984, "example: R(0) = 30000 and L(0) = 33984")
    say(cycles == 33984 + 2200000, "example: N = L(0) + 2200000")
    say(p["L"] + accept.GAP == 2043984, "example: a second reading would be due at 2043984")
    lines = accept.stimulus_lines(sensor).splitlines()
    say(lines[:6] == ["0 ff", "30030 fe", "30110 ff", "30190 fe", "30240 ff", "30266 fe"]
        and lines[-2:] == ["33934 fe", "33984 ff"], "example: the stimulus lines the sheet prints")
    say(p["bit_rise"][7] == 30772 and p["bit_rise"][39] == 33908,
        "example: bit 8 rises at 30772, bit 40 at 33908")
    say(rs[0]["data"] + [rs[0]["check"]] == [0x01, 0xE7, 0x00, 0xEA, 0xD2],
        "example: the words 0x0001, 0x00E7, 0x0000, 0x00EA, 0x00D2")
    absent = [accept.reading(accept.AM2302, [1, 2, 3, 4], stop="absent")]
    plan2, sensor2, _ = accept.build(absent, random.Random(0))
    say(plan2[0]["L"] == 30000 and sensor2 == [(0, 1)] and plan2[0]["L"] + accept.GAP == 2040000,
        "example: no answer gives the stimulus '0 ff', L(0) = R(0), next due at 2040000")
    with open(os.path.join(HERE, "..", "..", "kits", "dht", "TASK.md")) as f:
        sheet = f.read()
    say("The host sends only the words defined above.\nAll line coding, framing and timing must be done by the firmware."
        in sheet, "the sheet carries the host-words sentence")
    say("\u2014" not in sheet, "the sheet has no em-dash")


def results(seeds, tmp):
    jobs = []
    for fault in ideal_rx.FAULTS:
        for seed in seeds:
            jobs.append((fault, seed))
    def one(job):
        fault, seed = job
        d = run_dir(tmp, "%s_%d" % (fault, seed), fault)
        return job, judge(d, seed)
    with ThreadPoolExecutor(max_workers=2) as pool:
        for (fault, seed), (code, out) in pool.map(one, jobs):
            want_pass = fault in PASSING
            got_pass = code == 0 and out.rstrip().endswith("ACCEPT PASS")
            fails = [l for l in out.splitlines() if "FAIL" in l and not l.startswith("ACCEPT")]
            first = fails[0][:160] if fails else ""
            say(got_pass == want_pass, "seed %d, %s (%s): %s %s"
                % (seed, fault, ideal_rx.FAULTS[fault], "passes" if got_pass else
                   "fails (%d case%s)" % (len(fails), "" if len(fails) == 1 else "s"),
                   ("; first: " + first) if (first and not want_pass) else ""))
            if fault == "none":
                rate_check(seed, out)


def rate_check(seed, out):
    rate = [l for l in out.splitlines() if l.startswith("RATE")]
    name, rs, cseed = accept.cases_for(seed)[-1]
    plan, sensor, cycles = accept.build(rs, random.Random(cseed))
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx")
        st = os.path.join(d, "st")
        open(tx, "w").write("".join("%d\n" % w for w in accept.tx_words(rs)))
        open(st, "w").write(accept.stimulus_lines(sensor))
        run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "ideal_rx.py"), "run", "x.s",
                              "-tx", tx, "-stimulus", st, "-cycles", str(cycles)],
                             capture_output=True, text=True)
    outs, _ = accept.parse_sim(run.stdout)
    line = accept.merge_and(accept.p0_changes(outs), sensor)
    moved = [c for c, _ in line[1:]]
    want = "RATE bytes=%d cycles=%d" % (accept.payload_bytes(rs), moved[-1] - moved[0])
    say(rate == [want], "seed %d: RATE line %r equals the stand-in's own span (%s)"
        % (seed, rate[0] if rate else None, want))


def handin_rules(tmp):
    good = ["-mode 0=od", "-mo 0=od -config clkdiv=1", "-config timeout=500,in_base=0 -mode 0=od",
            "-mode 0=od -mode 1=pp"]
    bad = ["-mode 0=pp", "", "-mode 1=od", "-mode 0=od -tx x", "-mode 0=od -stimulus s",
           "-mode 0=od -cycles 5", "-mode 0=od -inputs 0xff", "-mode 0=od -c x",
           "-mode 0=od\n-config clkdiv=2", "-mode"]
    for i, a in enumerate(good + bad):
        d = run_dir(tmp, "args_%d" % i, "none", a)
        ok_wanted = a in good
        if ok_wanted:
            import shlex
            args = shlex.split(a)
            problem = accept.args_problem(args) or accept.modes_problem(accept.modes_of(args))
            say(problem is None, "run_args %r accepted" % a)
        else:
            code, out = judge(d, 1)
            say(code != 0 and out.startswith("setup: FAIL") and "case 0" not in out,
                "run_args %r refused as a setup failure: %s" % (a, out.splitlines()[0][:100]))


def real_simulator(tmp):
    progs = {"loop": "l: jmp l\n",
             "pull_low": "        set pins, 0\nl:      jmp l\n"}
    for name, prog in progs.items():
        d = run_dir(tmp, "real_" + name, args="-mode 0=od", program=prog, sim=os.path.abspath(KIT_SIM))
        code, out = judge(d, 1)
        lines = out.splitlines()
        cases = [l for l in lines if l.startswith("case ")]
        clean = all("FAIL" in l and "judge:" not in l and "simulator:" not in l for l in cases)
        say(code != 0 and len(cases) == 16 and clean and not any(l.startswith("RATE") for l in lines),
            "real pe_sim, %s program (not reader firmware): all %d cases fail cleanly; first: %s"
            % (name, len(cases), cases[0][:140] if cases else out[:140]))


def main(argv):
    seeds = [int(s) for s in argv[1:]] or [1, 2]
    tmp = tempfile.mkdtemp(prefix="dht_selftest_")
    try:
        interface()
        handin_rules(tmp)
        real_simulator(tmp)
        results(seeds, tmp)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    print("SELFTEST PASS" if not problems else "SELFTEST FAIL: %d wrong" % len(problems))
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
