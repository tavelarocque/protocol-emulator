#!/usr/bin/env python3
"""Hidden acceptance test for the blind AM2302 / DHT22 and DHT11 reader firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (dht.s, run_args.txt) and pe_sim, which may be a
wrapper script: it is always invoked as RUN_DIR/pe_sim.

The chip reads an AM2302 (DHT22) or DHT11 sensor on P0, an open-drain line
with a pull-up. For every reading the chip pulls the line low for its start
pulse and releases it; the sensor, scripted in advance with -stimulus,
answers with its response, 40 bits and its end. The task sheet fixes when
every start pulse is released, so the script lines up.

For each case (a list of readings) the test
  1. builds the TX words (one 0x0001 per reading) and the sensor's
     stimulus from the task sheet's schedule, and first requires sigrok's
     am230x decoder (the packaged one, with the device option for that
     sensor) to read an ideal capture of the line (an ideal start pulse
     plus that stimulus) as exactly the wanted readings: the start, the
     response, every bit, every byte, the humidity and temperature, the
     checksum verdict and the end; for a sensor that stops part way,
     exactly the part it sent. So the input is a real instance of the
     protocol;
  2. runs RUN_DIR/pe_sim on RUN_DIR/dht.s with those words and the stimulus;
  3. checks the chip's P0 output directly: exactly one low pulse per
     reading, 18000 to 20000 cycles long, released within +-10 cycles of
     its place, and released everywhere else;
  4. turns the line (the chip's output AND the sensor's) into a logic
     capture, one sample per cycle, and has the decoder read it, one
     reading at a time (README.md), with the same requirement as in 1;
  5. requires the "rx" words to be, reading by reading, the five bytes
     the sensor sent (the checksum byte as sent, right or wrong), or for a
     reading the sensor did not complete, at most five byte words followed
     by the flag 0x0100; each within its time limits; nothing extra.

Prints one line per case, then for the last passing case
    RATE bytes=<payload bytes> cycles=<cycles from first to last change of the line>
and a last line ACCEPT PASS or ACCEPT FAIL. Exit status 0 only on a full
pass. Python standard library and sigrok-cli only. Written apart from the
firmware and kept from its author."""
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

# The decoder is sigrok-cli 0.7.2's packaged am230x, as the repository's own
# chip-level test uses it (no extra decoders). DHT_DECODERS, if set, names a
# folder to use instead (SIGROKDECODE_DIR); otherwise SIGROKDECODE_DIR is
# removed from the environment so the packaged decoders are used.
DECODERS = os.environ.get("DHT_DECODERS", "")

CLOCK_HZ = 1_000_000        # core clock: one cycle = 1 us
PIN = 0                     # P0, the sensor's DATA line
REQUIRED_MODES = {0: "od"}
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")

READ_WORD = 0x0001          # TX: one per reading
FLAG = 0x0100               # RX: the sensor did not complete the reading

R0 = 30_000                 # ideal release of reading 0's start pulse
GAP = 2_010_000             # ideal release of reading k+1 = L_k + GAP
TOL = 10                    # a release may be this far from its place
START_MIN, START_MAX = 18_000, 20_000   # start pulse length, cycles
TGO = 30                    # the sensor falls this long after the ideal release
TAIL = 2_200_000            # the run goes on this long after the last reading's L
DEADLINE = 2_000            # every word of a reading is due by L_k + this

# The sensor's timing (AM2302 datasheet), cycles = us, both ends included.
# (least, most, nominal).
RESP_LOW = (75, 85, 80)
RESP_HIGH = (75, 85, 80)
BIT_LOW = (48, 55, 50)
BIT0_HIGH = (22, 30, 26)
BIT1_HIGH = (68, 75, 70)
END_LOW = (45, 55, 50)

AM2302, DHT11 = "am2302", "dht11"


# --------------------------------------------------------------- readings
#
# A reading is a dict:
#   sensor: AM2302 or DHT11 (decides only how the decoder prints values)
#   data:   the four data bytes
#   check:  the checksum byte the sensor sends (right or wrong)
#   stop:   None (the sensor completes the reading), "absent" (it never
#           answers), 0 (it releases the line for good at the end of its
#           response low), or j in 1..39 (at the end of bit j's low phase)
#   timing: "random", "min", "max", "alt" (min and max by turns) or
#           "nominal" (the datasheet's typical values, as in the sheet's example)

def checksum(data):
    return sum(data) & 0xFF


def reading(sensor, data, check=None, stop=None, timing="random"):
    return {"sensor": sensor, "data": list(data),
            "check": checksum(data) if check is None else check,
            "stop": stop, "timing": timing}


def frame_bits(r):
    out = []
    for b in r["data"] + [r["check"]]:
        out += [(b >> (7 - i)) & 1 for i in range(8)]
    return out


def complete(r):
    return r["stop"] is None


def pick(rng, rangeval, timing, n):
    lo, hi, nom = rangeval
    if timing == "nominal":
        return nom
    if timing == "min":
        return lo
    if timing == "max":
        return hi
    if timing == "alt":
        return lo if n % 2 == 0 else hi
    return rng.randint(lo, hi)


def build(readings, rng):
    """The schedule and the sensor's side of the line.

    Returns (plan, sensor_changes, cycles). plan[k] has R (ideal release),
    L (the last rising edge of the line in that reading: the sensor's end
    release, the rise after which it stopped, or R itself if it never
    answered), bit_rise (the rise that starts each sent bit's high phase),
    and the reading. sensor_changes is [(cycle, level)], level 1 where the
    sensor leaves the line to the pull-up."""
    plan, changes = [], [(0, 1)]
    R = R0
    for r in readings:
        n = 0
        t = R + TGO
        info = {"R": R, "reading": r, "bit_rise": []}
        if r["stop"] == "absent":
            info["L"] = R
        else:
            changes.append((t, 0))
            t += pick(rng, RESP_LOW, r["timing"], n); n += 1
            changes.append((t, 1))
            if r["stop"] == 0:
                info["L"] = t
            else:
                t += pick(rng, RESP_HIGH, r["timing"], n); n += 1
                changes.append((t, 0))
                for j, b in enumerate(frame_bits(r), start=1):
                    t += pick(rng, BIT_LOW, r["timing"], n); n += 1
                    changes.append((t, 1))
                    info["bit_rise"].append(t)
                    if r["stop"] == j:
                        info["L"] = t
                        break
                    t += pick(rng, BIT1_HIGH if b else BIT0_HIGH, r["timing"], n); n += 1
                    changes.append((t, 0))
                else:
                    t += pick(rng, END_LOW, r["timing"], n); n += 1
                    changes.append((t, 1))
                    info["L"] = t
        plan.append(info)
        R = info["L"] + GAP
    cycles = plan[-1]["L"] + TAIL
    return plan, changes, cycles


def tx_words(readings):
    return [READ_WORD] * len(readings)


def run_cycles(plan):
    return plan[-1]["L"] + TAIL


def payload_bytes(readings):
    return 5 * sum(1 for r in readings if complete(r))


# ------------------------------------------------- what the decoder must say

def fmt1(v):
    return "%.1f" % v


def want_annotations(r):
    """The am230x decoder's texts for one reading, in its order."""
    stop = r["stop"]
    if stop == "absent":
        return []
    out = ["Start"]
    if stop == 0:
        return out
    out.append("Response")
    bits = frame_bits(r)
    sent = 40 if stop is None else stop - 1      # bits whose high phase ended
    data = r["data"] + [r["check"]]
    for j in range(sent):
        out.append("Bit: %d" % bits[j])
        n = j + 1
        if n % 8 == 0:
            out.append("Byte: %#04x" % data[n // 8 - 1])
            if n == 16:
                if r["sensor"] == DHT11:
                    h = data[0]
                else:
                    h = ((data[0] << 8) | data[1]) / 10
                out.append("Humidity: %s %%" % fmt1(h))
            elif n == 32:
                if r["sensor"] == DHT11:
                    t = data[2]
                else:
                    t = (((data[2] & 0x7F) << 8) | data[3]) / 10
                    if data[2] & 0x80:
                        t = -t
                out.append("Temperature: %s °C" % fmt1(t))
            elif n == 40:
                ok = r["check"] == checksum(r["data"])
                out.append("Checksum: OK" if ok else "Checksum: not OK")
    if stop is None:
        out.append("End")
    return out


# ------------------------------------------------------- the line and sigrok

def merge_and(a, b):
    """The AND of two [(cycle, level)] change lists, both starting at 0, as
    a change list with only real changes."""
    events = sorted(set(c for c, _ in a) | set(c for c, _ in b))
    ia = ib = 0
    la = lb = 1
    out, cur = [], None
    for c in events:
        while ia < len(a) and a[ia][0] <= c:
            la = a[ia][1]
            ia += 1
        while ib < len(b) and b[ib][0] <= c:
            lb = b[ib][1]
            ib += 1
        v = la & lb
        if v != cur:
            out.append((c, v))
            cur = v
    return out


def level_at(changes, cycle):
    v = 1
    for c, l in changes:
        if c > cycle:
            break
        v = l
    return v


def window(changes, start, end):
    """The changes in [start, end), renumbered from start, with the level
    at start first."""
    out = [(0, level_at(changes, start))]
    for c, l in changes:
        if start < c < end:
            out.append((c - start, l))
    return out


def vcd_text(changes, length):
    out = ["$timescale %d us $end" % (1_000_000 // CLOCK_HZ),
           "$scope module dht $end", "$var wire 1 ! SDA $end", "$upscope $end",
           "$enddefinitions $end"]
    cur = None
    for c, l in changes:
        if l != cur:
            out.append("#%d" % c)
            out.append("%d!" % l)
            cur = l
    out.append("#%d" % length)
    return "\n".join(out) + "\n"


def sigrok_texts(changes, length, sensor):
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "dht.vcd")
        with open(path, "w") as f:
            f.write(vcd_text(changes, length))
        env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
        env.pop("SIGROKDECODE_DIR", None)
        if DECODERS:
            env["SIGROKDECODE_DIR"] = DECODERS
        dev = "dht11" if sensor == DHT11 else "am230x"
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd",
               "-P", "am230x:sda=SDA:device=%s" % dev, "-A", "am230x"]
        run = subprocess.run(cmd, capture_output=True, text=True, timeout=300, env=env)
    if run.returncode != 0 or "srd:" in run.stderr or "Traceback" in run.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(run.stderr.split())[:200])
    out = []
    for line in run.stdout.splitlines():
        m = re.match(r"am230x-1: (.*)$", line)
        if m:
            out.append(m.group(1).strip())
    return out


def segments(plan, cycles):
    """[(start, end)] of the capture handed to the decoder for each reading:
    from 21000 cycles before its ideal release (more than the longest start
    pulse and its tolerance) to the same point of the next reading, or the
    end of the run."""
    starts = [p["R"] - START_MAX - TOL - 990 for p in plan]
    return [(s, starts[k + 1] if k + 1 < len(plan) else cycles) for k, s in enumerate(starts)]


def compare(got, want, what):
    if got == want:
        return []
    for i, (g, w) in enumerate(zip(got, want)):
        if g != w:
            return ["%s %d is %r, wanted %r" % (what, i, g, w)]
    return ["%d %ss, wanted %d (first extra or missing: %r)"
            % (len(got), what, len(want), (got[len(want):] or want[len(got):])[0])]


def check_decoder(plan, line, cycles):
    errs = []
    for k, ((s, e), p) in enumerate(zip(segments(plan, cycles), plan)):
        got = sigrok_texts(window(line, s, e), e - s, p["reading"]["sensor"])
        bad = compare(got, want_annotations(p["reading"]), "annotation")
        if bad:
            errs.append("reading %d: %s" % (k, bad[0]))
            break
    return errs


# ------------------------------------------------------ run_args.txt

def flag_name(arg):
    if not arg.startswith("-"):
        return None
    name = arg.lstrip("-")
    hits = [name] if name in SIM_FLAGS else [f for f in SIM_FLAGS if name and f.startswith(name)]
    return hits[0] if len(hits) == 1 else None


def args_problem(args):
    """run_args.txt may hold -config and -mode flags, each with a value, and
    nothing else (pe_sim takes any unambiguous prefix of a flag's name)."""
    i = 0
    while i < len(args):
        name = flag_name(args[i])
        if name in ("tx", "cycles", "stimulus", "inputs"):
            return "run_args.txt must not give -%s: the test does" % name
        if name not in ("config", "mode"):
            return "run_args.txt may hold only -config and -mode flags, not %r" % args[i]
        if i + 1 >= len(args):
            return "run_args.txt: %s has no value" % args[i]
        i += 2
    return None


def modes_of(args):
    modes = {p: "in" for p in range(8)}
    for i in range(0, len(args) - 1, 2):
        if flag_name(args[i]) == "mode":
            p, _, m = args[i + 1].partition("=")
            if m not in ("pp", "od", "in") or not 0 <= int(p) < 8:
                raise ValueError(args[i + 1])
            modes[int(p)] = m
    return modes


def modes_problem(modes):
    bad = ["P%d=%s" % (p, modes[p]) for p, m in REQUIRED_MODES.items() if modes[p] != m]
    if bad:
        return "P0 (DATA) must be open-drain (-mode 0=od); got " + ", ".join(bad)
    return None


# --------------------------------------------------------------- the checks

def parse_sim(stdout):
    """([(cycle, P0 output)], [(cycle, rx word)])."""
    outs, rx = [], []
    for line in stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            outs.append((int(part[1]), (int(part[2], 16) >> PIN) & 1))
        elif len(part) == 3 and part[0] == "rx":
            rx.append((int(part[1]), int(part[2])))
    return outs, rx


def p0_changes(outs):
    out, cur = [], None
    for c, v in outs:
        if v != cur:
            out.append((c, v))
            cur = v
    return out


def low_pulses(changes, cycles):
    """[(F, E)] of every low stretch: low from cycle F, high again from E
    (E is None if it is still low at the end)."""
    out, fell = [], None
    for c, v in changes:
        if v == 0 and fell is None:
            fell = c
        elif v == 1 and fell is not None:
            out.append((fell, c))
            fell = None
    if fell is not None:
        out.append((fell, None))
    return out


def check_waveform(plan, p0, cycles):
    errs = []
    if not p0 or p0[0][0] != 0:
        return ["no pin levels at cycle 0 in the simulator's output"]
    pulses = low_pulses(p0, cycles)
    for k, (f, e) in enumerate(pulses):
        if e is None:
            errs.append("P0 is pulled low from cycle %d to the end of the run" % f)
            return errs
    if len(pulses) != len(plan):
        extra = ""
        if len(pulses) > len(plan):
            extra = " (the first one too many: low from %d to %d)" % pulses[len(plan)]
        errs.append("the chip pulls P0 low %d times, wanted %d start pulses%s"
                    % (len(pulses), len(plan), extra))
    for k, ((f, e), p) in enumerate(zip(pulses, plan)):
        if abs(e - p["R"]) > TOL:
            errs.append("reading %d: the start pulse is released at cycle %d, its place is %d (limit +-%d)"
                        % (k, e, p["R"], TOL))
            break
        if not START_MIN <= e - f <= START_MAX:
            errs.append("reading %d: the start pulse is %d cycles long (%d to %d allowed)"
                        % (k, e - f, START_MIN, START_MAX))
            break
    return errs


def check_rx(plan, rx, releases):
    """rx: [(cycle, word)]. releases: the chip's actual release of each
    reading's start pulse (or the ideal one where the chip has none)."""
    errs = []
    i = 0
    for k, p in enumerate(plan):
        r = p["reading"]
        lo, hi = releases[k], p["L"] + DEADLINE
        if complete(r):
            want = r["data"] + [r["check"]]
            for j, w in enumerate(want):
                if i >= len(rx):
                    return errs + ["reading %d: %d words pushed, wanted 5 (the bytes)" % (k, j)]
                c, got = rx[i]
                if got != w:
                    return errs + ["reading %d: word %d is 0x%04x, wanted 0x%04x"
                                   % (k, j, got, w)]
                earliest = p["bit_rise"][8 * j + 7]
                if c < earliest or c < lo:
                    return errs + ["reading %d: byte %d pushed at cycle %d, before its last bit "
                                   "began (cycle %d)" % (k, j, c, earliest)]
                if c > hi:
                    return errs + ["reading %d: byte %d pushed at cycle %d, %d cycles after the "
                                   "sensor's end (at most %d)" % (k, j, c, c - p["L"], DEADLINE)]
                i += 1
        else:
            n = 0
            while i < len(rx) and rx[i][1] != FLAG and n < 6:
                c, got = rx[i]
                if got & 0xFF00:
                    return errs + ["reading %d (not completed): word 0x%04x is neither a byte nor "
                                   "the flag 0x%04x" % (k, got, FLAG)]
                if not lo <= c <= hi:
                    return errs + ["reading %d (not completed): a byte word at cycle %d, outside "
                                   "%d to %d" % (k, c, lo, hi)]
                n += 1
                i += 1
            if n > 5:
                return errs + ["reading %d (not completed): more than 5 byte words before the flag" % k]
            if i >= len(rx):
                return errs + ["reading %d: the sensor did not complete it, and no flag 0x%04x "
                               "was pushed" % (k, FLAG)]
            c, got = rx[i]
            if not lo <= c <= hi:
                return errs + ["reading %d: the flag pushed at cycle %d, outside %d to %d "
                               "(the line's last rise %d, plus at most %d)"
                               % (k, c, lo, hi, p["L"], DEADLINE)]
            i += 1
    if i < len(rx):
        errs.append("%d words pushed after the last reading's (first: 0x%04x at cycle %d)"
                    % (len(rx) - i, rx[i][1], rx[i][0]))
    return errs


def ideal_p0(plan):
    """An ideal chip's P0 output: each start pulse 19000 cycles long,
    released exactly at its place. Used only to check the stimulus."""
    out = [(0, 1)]
    for p in plan:
        out += [(p["R"] - 19_000, 0), (p["R"], 1)]
    return out


def check_stimulus(plan, sensor, cycles):
    """The decoder must read the ideal line as exactly the wanted readings,
    and the script must keep the sheet's promises."""
    line = merge_and(ideal_p0(plan), sensor)
    errs = check_decoder(plan, line, cycles)
    # The sheet's promises about the sensor's side, checked on the script.
    for k, p in enumerate(plan):
        nxt = plan[k + 1]["R"] - START_MAX - TOL if k + 1 < len(plan) else cycles
        inside = [(c, l) for c, l in sensor if p["R"] - START_MAX - TOL <= c < nxt]
        if any(c > p["L"] for c, _ in inside):
            errs.append("reading %d: the sensor moves the line after L" % k)
        if inside and inside[0] != (p["R"] + TGO, 0):
            errs.append("reading %d: the sensor's first fall is not at R + %d" % (k, TGO))
        gaps = [b[0] - a[0] for a, b in zip(inside, inside[1:])]
        if any(g > 85 for g in gaps):
            errs.append("reading %d: a level lasts more than 85 cycles inside the frame" % k)
    return errs


def judge(plan, sensor, stdout, cycles):
    outs, rx = parse_sim(stdout)
    p0 = p0_changes(outs)
    errs = ["waveform: " + e for e in check_waveform(plan, p0, cycles)]
    if not errs:
        line = merge_and(p0, sensor)
        try:
            errs += ["decoder: " + e for e in check_decoder(plan, line, cycles)]
        except Exception as e:  # a decoder that falls over is a failure
            errs.append("decoder: %s: %s" % (type(e).__name__, e))
        releases = [e for _, e in low_pulses(p0, cycles)]
    else:
        releases = [p["R"] - TOL for p in plan]
    errs += ["rx: " + e for e in check_rx(plan, rx, releases)]
    return errs


# ------------------------------------------------------------------ running

def stimulus_lines(sensor):
    return "".join("%d %02x\n" % (c, 0xFE | (l << PIN)) for c, l in sensor)


def run_case(run_dir, args, readings, seed_for_case):
    """(objections, cycles from the first change of the line to the last)."""
    plan, sensor, cycles = build(readings, random.Random(seed_for_case))
    bad = check_stimulus(plan, sensor, cycles)
    if bad:
        return ["judge: the ideal line does not decode as wanted: " + bad[0]], None
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in tx_words(readings)))
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write(stimulus_lines(sensor))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "dht.s"),
               "-tx", tx, "-stimulus", st, "-cycles", str(cycles)] + args
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if run.returncode != 0:
        said = " ".join(run.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (run.returncode, said[:200])], None
    errs = judge(plan, sensor, run.stdout, cycles)
    outs, _ = parse_sim(run.stdout)
    line = merge_and(p0_changes(outs) or [(0, 1)], sensor)
    moved = [c for c, _ in line[1:]]
    return errs, (moved[-1] - moved[0] if moved else None)


def random_reading(rng):
    sensor = rng.choice((AM2302, DHT11))
    if sensor == AM2302 and rng.random() < 0.7:
        h = rng.randint(0, 1000)
        t = rng.randint(-400, 800)
        data = [h >> 8, h & 0xFF, ((abs(t) >> 8) & 0x7F) | (0x80 if t < 0 else 0), abs(t) & 0xFF]
    elif sensor == DHT11 and rng.random() < 0.7:
        data = [rng.randint(20, 90), rng.randint(0, 9), rng.randint(0, 50), rng.randint(0, 9)]
    else:
        data = [rng.randrange(256) for _ in range(4)]
    check = None
    if rng.random() < 0.1:
        check = (checksum(data) + rng.randint(1, 255)) & 0xFF
    stop = None
    u = rng.random()
    if u < 0.12:
        stop = "absent"
    elif u < 0.24:
        stop = rng.randint(0, 39)
    return reading(sensor, data, check, stop, "random")


def cases_for(seed):
    """(name, readings, seed for the timing draw): fixed, then seeded."""
    A, D = AM2302, DHT11
    fixed = [
        ("the task sheet's example", [reading(A, [0x01, 0xE7, 0x00, 0xEA], timing="nominal")]),
        ("an AM2302 below zero, then 100 %", [reading(A, [0x01, 0x9C, 0x80, 0x4B]),
                                              reading(A, [0x03, 0xE8, 0x00, 0x00])]),
        ("a DHT11", [reading(D, [55, 0, 24, 0]), reading(D, [38, 4, 31, 7])]),
        ("all zeros, all ones", [reading(A, [0, 0, 0, 0]), reading(A, [0xFF] * 4, check=0xFF),
                                 reading(D, [0xFF] * 4)]),
        ("every time at its minimum, then its maximum, then by turns",
         [reading(A, [0x5A, 0xA5, 0x3C, 0xC3], timing="min"),
          reading(D, [0x96, 0x69, 0x0F, 0xF0], timing="max"),
          reading(A, [0x12, 0x34, 0x56, 0x78], timing="alt")]),
        ("a sensor that does not answer, then one that does",
         [reading(A, [0x02, 0x10, 0x00, 0xFA], stop="absent"),
          reading(A, [0x02, 0x10, 0x00, 0xFA]),
          reading(D, [40, 0, 20, 0], stop="absent"),
          reading(D, [41, 0, 21, 0], stop="absent"),
          reading(D, [42, 0, 22, 0])]),
        ("a sensor that stops part way",
         [reading(A, [0x01, 0x23, 0x01, 0x05], stop=20),
          reading(A, [0x01, 0x23, 0x01, 0x05]),
          reading(D, [50, 0, 25, 0], stop=0),
          reading(A, [0x7F, 0xFF, 0xFF, 0xFF], stop=39),
          reading(D, [50, 0, 25, 0], stop=1)]),
        ("a wrong checksum, passed on as sent",
         [reading(A, [0x02, 0x8A, 0x01, 0x1D], check=0x00), reading(D, [60, 0, 22, 0], check=0x53)]),
    ]
    out = [(name, rs, 1000 + n) for n, (name, rs) in enumerate(fixed)]
    rng = random.Random(seed)
    for n in range(8):
        count = rng.randint(1, 5)
        rs = [random_reading(rng) for _ in range(count)]
        out.append(("random %d" % n, rs, rng.randrange(1 << 30)))
    return out


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    run_dir = os.path.abspath(argv[1])
    seed = int(argv[2]) if len(argv) > 2 else 1
    setup = []
    if shutil.which("sigrok-cli") is None:
        setup.append("sigrok-cli is not installed")
    for name in ("pe_sim", "dht.s", "run_args.txt"):
        if not os.path.exists(os.path.join(run_dir, name)):
            setup.append("%s is missing from %s" % (name, run_dir))
    args = []
    if not setup:
        try:
            with open(os.path.join(run_dir, "run_args.txt")) as f:
                lines = [l for l in f.read().splitlines() if l.strip()]
            if len(lines) > 1:
                setup.append("run_args.txt must be one line")
            args = shlex.split(" ".join(lines))
        except (OSError, ValueError) as e:
            setup.append("run_args.txt: %s" % e)
        problem = args_problem(args)
        if problem:
            setup.append(problem)
        else:
            try:
                problem = modes_problem(modes_of(args))
                if problem:
                    setup.append(problem)
            except (ValueError, KeyError) as e:
                setup.append("run_args.txt: bad -mode value (%s)" % e)
    if setup:
        print("setup: FAIL: " + "; ".join(setup))
        print("ACCEPT FAIL")
        return 1
    failed, rate = 0, None
    try:
        cases = cases_for(seed)
    except Exception as e:  # never report a pass because the judge fell over
        print("judge: FAIL: %s: %s" % (type(e).__name__, e))
        print("ACCEPT FAIL")
        return 1
    for n, (name, readings, cseed) in enumerate(cases):
        try:
            errs, span = run_case(run_dir, args, readings, cseed)
        except Exception as e:
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (payload_bytes(readings), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        done = sum(1 for r in readings if complete(r))
        print("case %d (%s: %d reading%s, %d completed): %s"
              % (n, name, len(readings), "" if len(readings) == 1 else "s", done, status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
