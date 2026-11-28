#!/usr/bin/env python3
"""Checks the hidden test for the I2C target before any firmware exists.

    python3 -B selftest.py [seed ...]

1. The interface and the task sheet's example: the schedule, stimulus, TX
   and RX words and run length the sheet prints equal the judge's.
2. Every waveform of ideal_wave.py on every case of every seed: the good
   ones must pass, the broken ones must fail.
3. The RATE span of the ideal.
4. The hand-in rules (run_args.txt).
5. The real simulator: accept.py end to end on two programs that are not
   I2C firmware (one idles, one pulls SDA low once); every case must fail
   cleanly, except that idling is right for a probe of another address.
Prints SELFTEST PASS or SELFTEST FAIL last."""
import os
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept as A  # noqa: E402
import ideal_wave as I  # noqa: E402

KIT = os.environ.get("I2C_TARGET_KIT", os.path.join(HERE, "..", "..", "kits", "i2c_target"))
problems = []


def need(ok, what):
    if not ok:
        problems.append(what)
        print("  WRONG: " + what)


def part1():
    print("1. interface and the sheet's example")
    t = A.cases_for(1)[2][1]
    s = A.schedule(t)
    need(A.tx_words(t) == [0xC5], "TX words of the example")
    need(A.rx_words(t) == [0x0100, 0x0010, 0x0101, 0x0200], "RX words of the example")
    need(s["end"] == 1364, "run length of the example")
    falls = [c["fall"] for c in s["clocks"]]
    need(falls[:18] == [210 + 25 * j for j in range(18)], "first transfer's falls 210..635")
    need(falls[18:] == [692 + 25 * j for j in range(18)], "second transfer's falls 692..1117")
    need([f for f, _ in s["falls"] if f not in falls] == [660, 1142], "the ends g = 660 and 1142")
    need(s["stops"] == [1164], "STOP's SDA rise at 1164")
    stim = A.stimulus_text(s["stim"]).splitlines()
    sheet = ["0 ff", "200 fe", "210 fc", "215 fd", "225 ff", "235 fd", "240 fc", "250 fe",
             "260 fc", "265 fd", "275 ff"]
    need(stim[:len(sheet)] == sheet, "the first stimulus lines printed in the sheet")
    need("682 fe" in stim, "the repeated START's SDA fall at 682")
    need(stim[-3:] == ["1147 fc", "1157 fe", "1164 ff"], "the STOP at 1147, 1157, 1164")
    chip = [c["chip"] for c in s["clocks"]]
    need(chip[8] == 0 and chip[17] == 0 and chip[26] == 0, "the chip's three ACKs")
    need(chip[27:35] == [1, 1, 0, 0, 0, 1, 0, 1] and chip[35] == 1, "0xC5 then the controller's NACK")
    need(A.decoder_wants(t) == ["Start", "Write", "Address write: 53", "ACK", "Data write: 10", "ACK",
                                "Start repeat", "Read", "Address read: 53", "ACK", "Data read: C5",
                                "NACK", "Stop"], "wanted decoder annotations")
    probe = [A.W(A.OWN)]
    need(A.rx_words(probe) == [0x100, 0x200] and A.rx_words([A.W(0x52)]) == [], "probe words")
    # Without the chip, the stimulus alone must not pass: the decoder then
    # sees NACKs (shows the judge needs the chip's own SDA).
    lines = A.wire(s["stim"], [(0, 1)], [(0, 1)])
    need(A.check_decoder(t, lines, s["end"]) != [], "the bare stimulus decodes as the wanted bus")
    print("  done")


def part2(seeds):
    print("2. waveforms")
    from concurrent.futures import ThreadPoolExecutor
    jobs = []
    for seed in seeds:
        for n, (name, t) in enumerate(A.cases_for(seed)):
            s = A.schedule(t)
            jobs.append((seed, n, "(input)", t, s, None))
            for fname, fn in I.FAULTS.items():
                got = fn(t, s)
                if got is not None:
                    jobs.append((seed, n, fname, t, s, got))

    def run(job):
        seed, n, fname, t, s, got = job
        if got is None:
            return A.check_input(t, s)
        return A.judge(t, s, got[0], got[1])
    with ThreadPoolExecutor(8) as pool:
        results = list(pool.map(run, jobs))
    verdicts, caught, applied, failed = 0, {}, {}, {}
    for (seed, n, fname, t, s, got), errs in zip(jobs, results):
        if got is None:
            need(errs == [], "seed %d case %d: the ideal input fails: %s" % (seed, n, errs[:2]))
            continue
        verdicts += 1
        applied[fname] = applied.get(fname, 0) + 1
        failed[fname] = failed.get(fname, 0) + bool(errs)
        caught.setdefault(fname, set()).update(e.split(":")[0] for e in errs)
        if fname in I.GOOD and errs:
            need(False, "seed %d case %d: %r should pass: %s" % (seed, n, fname, errs[:2]))
        if fname not in I.GOOD and not errs:
            need(False, "seed %d case %d: %r should fail and passed" % (seed, n, fname))
    print("  %d verdicts on seeds %s, %d waveforms" % (verdicts, seeds, len(I.FAULTS)))
    for fname in I.FAULTS:
        if fname in I.GOOD:
            print("    good: %-52s %3d cases, %3d pass" % (fname, applied.get(fname, 0),
                                                              applied.get(fname, 0) - failed.get(fname, 0)))
        else:
            print("    bad:  %-52s %3d cases, %3d fail, caught by %s"
                  % (fname, applied.get(fname, 0), failed.get(fname, 0),
                     ", ".join(sorted(caught.get(fname, ())))))


def part3():
    print("3. RATE span")
    for name, t in A.cases_for(1):
        s = A.schedule(t)
        out, od = I.GOOD["ideal"](t, s)
        sda = [c for c, _ in A.bit_changes(A.parse_sim(out)[0], A.SDA)[1:]]
        want = (max(sda) - min(sda)) if sda else None
        need(A.span(out, True) == want, "span of %s" % name)
    t = A.cases_for(1)[-1][1]
    print("  last case: RATE bytes=%d cycles=%d" % (A.payload_bytes(t), A.span(I.GOOD["ideal"](t, A.schedule(t))[0], True)))


def part4():
    print("4. hand-in rules")
    good = ["-mode 0=od -mode 1=od", "-mode 0=od", "-config clkdiv=2 -mode 0=od -mode 1=in",
            "-m 0=od -conf in_msb_first=1"]
    bad = ["-mode 0=pp -mode 1=od", "-mode 1=od", "-mode 0=od -mode 1=pp", "-mode 0=od -mode 2=pp",
           "-mode 0=od -mode 3=od", "-mode 0=od -mode 0=od", "-mode 0=od -tx f", "-mode 0=od -stimulus f",
           "-mode 0=od -cycles 5", "-mode 0=od -inputs 0xff", "-mode 0=od -c", "-mode 0=od -x 1"]
    import shlex

    def verdict(line):
        args = shlex.split(line)
        p = A.args_problem(args)
        if p:
            return p
        try:
            return A.modes_problem(A.modes_of(args))
        except ValueError as e:
            return str(e)
    for line in good:
        need(verdict(line) is None, "accepted: %r (%s)" % (line, verdict(line)))
    for line in bad:
        need(verdict(line) is not None, "refused: %r" % line)
    print("  %d good accepted, %d bad refused" % (len(good), len(bad)))


PROGRAMS = {
    "idle": "; not I2C firmware: does nothing\nloop:   jmp loop\n",
    "pull": "; not I2C firmware: pulls P0 low once, then idles\n        set pins, 0\nloop:   jmp loop\n",
}


def part5():
    print("5. the real simulator")
    for name, text in PROGRAMS.items():
        with tempfile.TemporaryDirectory() as d:
            shutil.copy(os.path.join(KIT, "pe_sim"), os.path.join(d, "pe_sim"))
            with open(os.path.join(d, "i2c_target.s"), "w") as f:
                f.write(text)
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write("-mode 0=od -mode 1=od\n")
            out = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, "1"],
                                 capture_output=True, text=True, timeout=1800)
        lines = out.stdout.splitlines()
        cases = [l for l in lines if l.startswith("case ")]
        # Doing nothing is right for a probe of another address (case 1),
        # and only there.
        may_pass = {1} if name == "idle" else set()
        passed = {k for k, l in enumerate(cases) if l.endswith(": PASS")}
        need(out.returncode == 1 and lines[-1] == "ACCEPT FAIL", "%s: ACCEPT FAIL" % name)
        need(len(cases) == len(A.cases_for(1)) and passed <= may_pass,
             "%s: every case fails (passed: %s)" % (name, sorted(passed)))
        need(not any("judge:" in l or "simulator:" in l for l in cases), "%s: cleanly" % name)
        rate = [l for l in lines if l.startswith("RATE")]
        need(rate == (["RATE bytes=0 cycles=0"] if passed else []), "%s: RATE line %s" % (name, rate))
        print("  %s: %d cases, %d pass %s; e.g. %s" % (name, len(cases), len(passed), sorted(passed),
                                                    cases[2][:150]))


def main(argv):
    seeds = [int(a) for a in argv[1:]] or [1, 2, 3]
    part1()
    part2(seeds)
    part3()
    part4()
    part5()
    print("SELFTEST PASS" if not problems else "SELFTEST FAIL (%d)" % len(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
