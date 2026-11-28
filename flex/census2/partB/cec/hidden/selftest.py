#!/usr/bin/env python3
"""Checks the judge (accept.py) for the CEC initiator. No chip firmware is
involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.tx_words and accept.rx_words must turn the task
   sheet's own examples into the words printed in the sheet
   (../../kits/cec/TASK.md).
2. The example. The sheet's table (falls, rises), its stimulus file and its
   N must be what accept.py's schedule and stimulus give, and the ideal
   line must decode as the example's message.
3. The waveforms. For every waveform in ideal_wave.FAULTS it builds a
   stand-in hand-in folder whose `pe_sim` is a wrapper script around
   ideal_wave.py (an ideal CEC initiator as a waveform generator, not chip
   firmware), runs accept.py on it from end to end exactly as on a real
   hand-in, and compares the verdict with the one that waveform must get.
   The stand-in reads the judge's TX words in its own code and reads every
   acknowledgement from the judge's stimulus file, so a judge that built
   either wrongly would fail the ideal waveform. The first seed runs every
   waveform; later seeds run the waveforms that must pass, and a few that
   must not.
4. The RATE line, against the ideal generator's own output.
5. The hand-in rules: a run_args.txt with a flag other than -config and
   -mode, or without P0 open-drain, is refused.
6. The real simulator, with two programs that are not CEC firmware: one
   that never writes a pin, and one that pulls P0 low and then does
   nothing. The command line, the word file and the stimulus file must be
   accepted, and every case must fail cleanly.

The stand-in folders are made in a temporary folder and removed afterwards.
Exit status 0 only if everything is as expected."""
import os
import re
import stat
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept  # noqa: E402
import ideal_wave  # noqa: E402

KIT = os.path.join(HERE, "..", "..", "kits", "cec")
EXAMPLE = [([0x40, 0x36], None)]
N_CASES = 14
GOOD_ARGS = "-mode 0=od\n"
LATER_FAULTS = ("flipbit", "late201", "nostop", "directbc", "nodiscard")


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
    with open(os.path.join(d, "cec.s"), "w") as f:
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
    with open(os.path.join(d, "cec.s"), "w") as f:
        f.write(program)
    return d


def run_accept(folder, seed):
    r = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), folder, str(seed)],
                       capture_output=True, text=True, timeout=3600)
    return r.returncode, r.stdout


def check_interface():
    bad = []
    if accept.tx_words(EXAMPLE) != [0x0002, 0x0040, 0x0036]:
        bad.append("example tx words %r" % accept.tx_words(EXAMPLE))
    if accept.rx_words(EXAMPLE) != [1, 1]:
        bad.append("example rx words %r" % accept.rx_words(EXAMPLE))
    poll = [([0x3B], 0)]
    if accept.tx_words(poll) != [0x0001, 0x003B] or accept.rx_words(poll) != [0]:
        bad.append("polling example %r %r" % (accept.tx_words(poll), accept.rx_words(poll)))
    third = [([0x50, 0x7A, 0x55, 0xAA, 0x01], 2)]
    if accept.tx_words(third) != [5, 0x50, 0x7A, 0x55, 0xAA, 0x01] or accept.rx_words(third) != [1, 1, 0]:
        bad.append("third-block example %r %r" % (accept.tx_words(third), accept.rx_words(third)))
    edges, _, _ = accept.schedule(third)
    if len(edges) != 2 + 2 * 30:
        bad.append("third-block example sends %d edges, wanted 62" % len(edges))
    if [v for p, v, w in edges if "block 2 EOM rise" in w] != [1] or \
            [p - q for (p, v, w), (q, _, _) in zip(edges[1:], edges) if "block 2 EOM rise" in w] != [15_000]:
        bad.append("third-block example: block 2's EOM is not a 0")
    return bad


def check_example():
    bad = []
    edges, pulls, nxt = accept.schedule(EXAMPLE)
    e = {w: p for p, v, w in edges}
    want = {
        "message 0 start bit fall": 150_000, "message 0 start bit rise": 187_000,
        "message 0 block 0 bit 7 fall": 195_000, "message 0 block 0 bit 6 rise": 225_000,
        "message 0 block 0 EOM fall": 387_000, "message 0 block 0 EOM rise": 402_000,
        "message 0 block 0 ACK fall": 411_000, "message 0 block 0 ACK rise": 417_000,
        "message 0 block 1 bit 7 fall": 435_000,
        "message 0 block 1 EOM fall": 627_000, "message 0 block 1 EOM rise": 633_000,
        "message 0 block 1 ACK fall": 651_000, "message 0 block 1 ACK rise": 657_000,
    }
    for k, v in want.items():
        if e.get(k) != v:
            bad.append("example: %s at %r, the sheet says %d" % (k, e.get(k), v))
    bits = []
    for b in (0, 1):
        for i in range(7, -1, -1):
            f = e["message 0 block %d bit %d fall" % (b, i)]
            r = e["message 0 block %d bit %d rise" % (b, i)]
            bits.append(1 if r - f == 6_000 else 0)
            if f != 195_000 + 240_000 * b + 24_000 * (7 - i):
                bad.append("example: block %d bit %d falls at %d" % (b, i, f))
    if bits != [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1, 1, 0]:
        bad.append("example bits %r" % bits)
    if pulls != [(412_000, 426_000), (652_000, 666_000)]:
        bad.append("example follower pulls %r" % pulls)
    if accept.stimulus(EXAMPLE) != [(0, 0xFF), (412_000, 0xFE), (426_000, 0xFF),
                                    (652_000, 0xFE), (666_000, 0xFF)]:
        bad.append("example stimulus %r" % accept.stimulus(EXAMPLE))
    if nxt != 843_000 or accept.run_cycles(EXAMPLE) != 843_000:
        bad.append("example N %d" % nxt)
    # The sheet's own text must hold these numbers.
    with open(os.path.join(KIT, "TASK.md")) as f:
        sheet = f.read()
    for s in ("0 ff\n    412000 fe\n    426000 ff\n    652000 fe\n    666000 ff",
              "843,000", "0x0002, 0x0040, 0x0036", "0x0001, 0x0001", "0x0001, 0x003B",
              "0x0005, 0x0050, 0x007A, 0x0055, 0x00AA, 0x0001", "0x0001, 0x0001,\n0x0000"):
        if s not in sheet:
            bad.append("TASK.md does not contain %r" % s)
    got = accept.check_stimulus(EXAMPLE)
    if got:
        bad.append("example does not decode: %s" % got[0])
    _, pulls, _ = accept.schedule(EXAMPLE)
    ann = accept.sigrok_annotations(accept.line_edges(accept.ideal_edges(EXAMPLE), pulls, 843_000), 843_000)
    if "40:36" not in ann or not any(t.endswith("| R: ACK") and "STANDBY" in t for t in ann):
        bad.append("example annotations %r" % ann)
    return bad


def rate_of(out):
    m = re.search(r"^RATE bytes=(\d+) cycles=(\d+)$", out, re.M)
    return (int(m.group(1)), int(m.group(2))) if m else None


def check_rate(folder, seed, out):
    """The RATE line must be the last passing case's blocks and the span of
    the generator's own pin changes."""
    msgs = accept.cases_for(seed)[-1][1]
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx")
        st = os.path.join(d, "st")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in accept.tx_words(msgs)))
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % c for c in accept.stimulus(msgs)))
        r = subprocess.run([os.path.join(folder, "pe_sim"), "run", "x.s", "-tx", tx, "-stimulus", st,
                            "-cycles", str(accept.run_cycles(msgs))], capture_output=True, text=True)
    cyc = [int(l.split()[1]) for l in r.stdout.splitlines() if l.startswith("pins ")][1:]
    want = (accept.blocks_sent(msgs), cyc[-1] - cyc[0])
    got = rate_of(out)
    return [] if got == want else ["RATE %r, wanted %r" % (got, want)]


def main(argv):
    seeds = [int(a) for a in argv[1:]] or [1]
    bad = []
    print("interface:", "ok" if not check_interface() else check_interface())
    bad += check_interface()
    ex = check_example()
    print("example:", "ok" if not ex else ex)
    bad += ex

    with tempfile.TemporaryDirectory() as tmp:
        jobs = []
        for si, seed in enumerate(seeds):
            for name, (must_pass, _) in ideal_wave.FAULTS.items():
                if si and not must_pass and name not in LATER_FAULTS:
                    continue
                folder = stand_in(tmp, name, name="%s_%d" % (name, seed))
                jobs.append((seed, name, must_pass, folder))
        with ThreadPoolExecutor(max_workers=os.cpu_count() or 4) as pool:
            results = list(pool.map(lambda j: run_accept(j[3], j[0]), jobs))
        verdicts = 0
        for (seed, name, must_pass, folder), (code, out) in zip(jobs, results):
            lines = [l for l in out.splitlines() if l.startswith("case ")]
            passed = code == 0 and out.rstrip().endswith("ACCEPT PASS")
            ok = passed == must_pass and len(lines) == N_CASES
            if must_pass and passed:
                ok = ok and not check_rate(folder, seed, out)
            first_fail = next((l for l in lines if "FAIL" in l), "")
            print("seed %d %-11s must %s: %s, %d/%d cases failed%s" % (
                seed, name, "pass" if must_pass else "fail", "PASS" if passed else "FAIL",
                sum("FAIL" in l for l in lines), len(lines),
                ("  [" + first_fail[:150] + "]") if first_fail and not must_pass else ""))
            if any("judge:" in l for l in lines):
                bad.append("seed %d %s: the judge faulted itself" % (seed, name))
            if not ok:
                bad.append("seed %d %s: verdict %s, wanted %s" % (seed, name, passed, must_pass))
            verdicts += 1
            if must_pass and passed:
                r = check_rate(folder, seed, out)
                if r:
                    bad += ["seed %d %s: %s" % (seed, name, x) for x in r]
                elif name == "none":
                    print("  " + [l for l in out.splitlines() if l.startswith("RATE")][0])
        print("waveforms: %d verdicts" % verdicts)

        # Hand-in rules.
        rules = [("-mode 0=od", True), ("-mode 0=od -config clkdiv=1000", True),
                 ("-config clkdiv=100,set_base=0 -mode 0=od -mode 1=in", True),
                 ("-mo 0=od -con clkdiv=1000", True),
                 ("-mode 0=pp", False), ("", False), ("-mode 0=in", False),
                 ("-mode 0=od -tx x", False), ("-mode 0=od -stimulus x", False),
                 ("-mode 0=od -cycles 5", False), ("-mode 0=od -inputs 0xff", False),
                 ("-mode 0=od -c", False), ("-mode 0=od\n-config clkdiv=2", False),
                 ("-mode 0=od -s x", False)]
        for k, (args, good) in enumerate(rules):
            folder = stand_in(tmp, "none", run_args=args + "\n", name="rules_%d" % k)
            code, out = run_accept(folder, seeds[0])
            setup_failed = out.startswith("setup: FAIL")
            if setup_failed == good:
                bad.append("run_args %r: setup %s" % (args, "failed" if setup_failed else "accepted"))
            print("run_args %-50r %s" % (args, "refused" if setup_failed else "accepted"))

        # The real simulator with programs that are not CEC firmware.
        for name, prog, args in (
                ("idle", "loop: jmp loop\n", GOOD_ARGS),
                ("low_once", "set pins, 0\nloop: jmp loop\n", "-mode 0=od -config set_base=0\n")):
            folder = real_sim_folder(tmp, name, prog, args)
            code, out = run_accept(folder, seeds[0])
            lines = [l for l in out.splitlines() if l.startswith("case ")]
            clean = (code != 0 and len(lines) == N_CASES and all("FAIL" in l for l in lines)
                     and not any("simulator:" in l or "judge:" in l for l in lines)
                     and rate_of(out) is None)
            print("real pe_sim, %s: %s" % (name, "every case fails cleanly" if clean else out[-600:]))
            if not clean:
                bad.append("real pe_sim %s" % name)

    print("SELFTEST PASS" if not bad else "SELFTEST FAIL: " + "; ".join(bad))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
