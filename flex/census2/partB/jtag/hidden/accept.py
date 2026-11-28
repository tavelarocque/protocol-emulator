#!/usr/bin/env python3
"""Hidden acceptance test for the blind JTAG (IEEE 1149.1) controller firmware.

Usage: accept.py RUN_DIR [seed]

RUN_DIR holds the hand-in (jtag.s, run_args.txt) and pe_sim, which may be a
wrapper script: it is always invoked as RUN_DIR/pe_sim.

The chip is a JTAG controller. It drives TCK (P0), TMS (P1) and TDI (P2),
all push-pull, and reads TDO (P3, an input) from a scripted TAP that answers
at fixed times, given to the simulator as -stimulus. The task sheet fixes
when every TCK pulse belongs, so the script lines up.

For each case (a list of commands: reset, IR scan, DR scan, idle) the test
  1. builds the TX words the task sheet defines and the TAP's stimulus, and
     first requires an ideal controller's capture of the whole bus (an ideal
     controller plus that stimulus) to pass the waveform check and to decode
     with sigrok's jtag decoder to exactly the wanted states and scans, so the
     input is a real instance of the protocol;
  2. runs RUN_DIR/pe_sim on RUN_DIR/jtag.s with those words and the stimulus;
  3. checks the waveform directly: TCK driven low by cycle 100, exactly one
     TCK pulse in each scheduled slot and none elsewhere, every rising and
     falling edge within +-2 cycles of its place, TMS (every pulse) and TDI
     (every pulse whose TDI the TAP shifts in) steady from 2 cycles before
     the rising edge to the cycle before the falling edge, and their levels
     at each rising edge equal to what the sheet's state paths and the
     host's data ask;
  4. turns TCK, TMS, TDI (the chip's outputs) and TDO (the TAP's) into a
     logic capture (a VCD at 50 MHz, one sample per cycle) and has
     sigrok-cli's jtag decoder read it: its state, bit and bitstring
     annotations must be exactly the wanted ones, in order, nothing extra.
     Nothing in the capture is adjusted;
  5. requires the "rx" words to be the TDO bits the TAP sent, packed as the
     sheet says, in order, nothing extra.

Prints one line per case, then for the last passing case
    RATE bytes=<payload bytes> cycles=<cycles from first to last pin change>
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

# The repository's JTAG tests use sigrok-cli's packaged decoders (no
# extra=True), so the default is the packaged folder; JTAG_DECODERS overrides.
DECODERS = os.environ.get("JTAG_DECODERS", "/usr/share/libsigrokdecode/decoders")
DECODER = "jtag:tdi=TDI:tdo=TDO:tck=TCK:tms=TMS"

CLOCK_HZ = 50_000_000      # core clock: one cycle = 20 ns
SLOT = 50                  # cycles per TCK slot (1 us, TCK at 1 MHz)
R0 = 2000                  # ideal cycle of the rising edge of slot 0
HIGH = 25                  # the falling edge belongs this long after the rising one
TOL = 2                    # cycles an edge may be from its place
SETUP = 2                  # TMS/TDI steady from this many cycles before the rising edge
DEV_DELAY = 3              # the TAP changes TDO this long after a falling edge's place
LOW_BY = 100               # TCK (high from reset) must be driven low by this cycle
MAX_CMDS = 12              # commands in one run

TCK, TMS, TDI, TDO = 0, 1, 2, 3          # P0, P1, P2, P3
REQUIRED_MODES = {0: "pp", 1: "pp", 2: "pp", 3: "in"}
SIM_FLAGS = ("config", "cycles", "inputs", "mode", "stimulus", "tx", "help")

RESET, IR, DR, IDLE = "RESET", "IR", "DR", "IDLE"
CMD = {RESET: 0x1000, IR: 0x2000, DR: 0x3000, IDLE: 0x4000}
IR_MIN, DR_MIN, SCAN_MAX = 2, 1, 32
IDLE_MAX = 255

# A command is (RESET,), (IDLE, m), or (IR or DR, n, tdi, tdo): n bits, tdi
# the value the controller shifts in (bit k is the k-th bit shifted), tdo the
# value the TAP shifts out (bit k likewise).


# --------------------------------------------------------- the TAP's states
#
# IEEE 1149.1's state diagram, written here from the standard: for each
# state, the next state with TMS 0 and with TMS 1.

NEXT = {
    "TEST-LOGIC-RESET": ("RUN-TEST/IDLE", "TEST-LOGIC-RESET"),
    "RUN-TEST/IDLE":    ("RUN-TEST/IDLE", "SELECT-DR-SCAN"),
    "SELECT-DR-SCAN":   ("CAPTURE-DR", "SELECT-IR-SCAN"),
    "CAPTURE-DR":       ("SHIFT-DR", "EXIT1-DR"),
    "SHIFT-DR":         ("SHIFT-DR", "EXIT1-DR"),
    "EXIT1-DR":         ("PAUSE-DR", "UPDATE-DR"),
    "PAUSE-DR":         ("PAUSE-DR", "EXIT2-DR"),
    "EXIT2-DR":         ("SHIFT-DR", "UPDATE-DR"),
    "UPDATE-DR":        ("RUN-TEST/IDLE", "SELECT-DR-SCAN"),
    "SELECT-IR-SCAN":   ("CAPTURE-IR", "TEST-LOGIC-RESET"),
    "CAPTURE-IR":       ("SHIFT-IR", "EXIT1-IR"),
    "SHIFT-IR":         ("SHIFT-IR", "EXIT1-IR"),
    "EXIT1-IR":         ("PAUSE-IR", "UPDATE-IR"),
    "PAUSE-IR":         ("PAUSE-IR", "EXIT2-IR"),
    "EXIT2-IR":         ("SHIFT-IR", "UPDATE-IR"),
    "UPDATE-IR":        ("RUN-TEST/IDLE", "SELECT-DR-SCAN"),
}
STATES = set(NEXT)


def lsb_bits(value, n):
    return [(value >> k) & 1 for k in range(n)]


def pulses(cmd):
    """The TCK pulses of one command: [(tms, tdi bit or None, tdo bit or
    None)]. tdi is given where the TAP shifts TDI in at that rising edge
    (Shift-xR); tdo where the TAP's TDO bit is read at that rising edge.
    Every command starts and ends in Run-Test/Idle (a reset ends there too)."""
    kind = cmd[0]
    if kind == RESET:
        return [(1, None, None)] * 5 + [(0, None, None)]
    if kind == IDLE:
        return [(0, None, None)] * cmd[1]
    _, n, tdi, tdo = cmd
    head = [1, 1, 0, 0] if kind == IR else [1, 0, 0]     # to Shift-IR or Shift-DR
    out = [(t, None, None) for t in head]
    for k, (a, b) in enumerate(zip(lsb_bits(tdi, n), lsb_bits(tdo, n))):
        out.append((1 if k == n - 1 else 0, a, b))       # TMS 1 on the last bit: Exit1
    out += [(1, None, None), (0, None, None)]             # Update, Run-Test/Idle
    return out


def R(slot):
    """Ideal cycle of the rising edge of the TCK pulse in this slot."""
    return R0 + SLOT * slot


def F(slot):
    """Ideal cycle of its falling edge."""
    return R(slot) + HIGH


def schedule(cmds):
    """([(slot, command index, tms, tdi, tdo)] for every pulse of the run,
    the slot after the last command's idle slot). Command 0 starts in slot
    0, each command's pulses take consecutive slots, and one idle slot with
    no pulse follows each command."""
    out, slot = [], 0
    for i, cmd in enumerate(cmds):
        for tms, tdi, tdo in pulses(cmd):
            out.append((slot, i, tms, tdi, tdo))
            slot += 1
        slot += 1
    return out, slot


def run_cycles(cmds):
    return R(schedule(cmds)[1] + 2)


def scans(cmds):
    return [c for c in cmds if c[0] in (IR, DR)]


def payload_bytes(cmds):
    return sum((c[1] + 7) // 8 for c in scans(cmds))


# ------------------------------------------------------- the host interface

def words_of(value, n):
    """n bits, bit k in bit k % 16 of word k // 16, the rest 0."""
    return [(value >> (16 * w)) & 0xFFFF for w in range((n + 15) // 16)]


def tx_words(cmds):
    """The task sheet's TX words: 0x1000 for a reset; 0x2000 + n then the
    TDI words for an IR scan of n bits; 0x3000 + n then the TDI words for a
    DR scan; 0x4000 + m for m idle clocks. Payload only: no TMS, no states."""
    words = []
    for cmd in cmds:
        if cmd[0] == RESET:
            words.append(CMD[RESET])
        elif cmd[0] == IDLE:
            words.append(CMD[IDLE] | cmd[1])
        else:
            words.append(CMD[cmd[0]] | cmd[1])
            words += words_of(cmd[2], cmd[1])
    return words


def rx_words(cmds):
    """The TDO bits of every scan, packed as the TDI bits are."""
    out = []
    for c in scans(cmds):
        out += words_of(c[3], c[1])
    return out


# ---------------------------------------------------------------- the TAP

def stimulus(cmds):
    """[(cycle, levels)]: the TAP's side of the pins. The TAP puts the bit
    read at a rising edge out on TDO from DEV_DELAY cycles after the place
    of the falling edge before it, and holds it until DEV_DELAY cycles after
    the place of the falling edge of that pulse; outside Shift-xR it leaves
    TDO to the pull-up (1)."""
    sched, _ = schedule(cmds)
    level = {}
    for i, (slot, _, _, _, tdo) in enumerate(sched):
        if tdo is None:
            continue
        before = sched[i - 1][0]           # the pulse before: always in the same command
        for c in range(F(before) + DEV_DELAY, F(slot) + DEV_DELAY):
            level[c] = tdo
    lines, cur = [(0, 0xFF)], 1
    for c in sorted(level):
        if level[c] != cur:
            lines.append((c, 0xFF & ~((1 - level[c]) << TDO)))
            cur = level[c]
        if c + 1 not in level and cur != 1:
            lines.append((c + 1, 0xFF))
            cur = 1
    return lines


# -------------------------------------------------------- run_args.txt

def flag_name(arg):
    """The pe_sim flag an argument names, or None (prefixes allowed)."""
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
    """{pin: mode} from the -mode flags (pe_sim's default is input)."""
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
        return "pin modes must be P0, P1, P2 pp (TCK, TMS, TDI) and P3 in (TDO); got " + ", ".join(bad)
    return None


# ------------------------------------------------- from pe_sim to the wire

def parse_sim(stdout):
    """([(cycle, outputs)], [rx words])."""
    outs, rx = [], []
    for line in stdout.splitlines():
        part = line.split()
        if len(part) == 3 and part[0] == "pins":
            outs.append((int(part[1]), int(part[2], 16)))
        elif len(part) == 3 and part[0] == "rx":
            rx.append(int(part[2]))
    return outs, rx


def per_cycle(changes, cycles, initial):
    """Expand [(cycle, value)] into one value per cycle."""
    vals, cur, i = [], initial, 0
    changes = sorted(changes)
    for c in range(cycles):
        while i < len(changes) and changes[i][0] <= c:
            cur = changes[i][1]
            i += 1
        vals.append(cur)
    return vals


def bit(v, p):
    return (v >> p) & 1


# ------------------------------------------------------------- the checks

def check_waveform(cmds, out):
    """The limits of the task sheet, from the chip's outputs."""
    errs = []
    cycles = len(out)
    clk = [bit(o, TCK) for o in out]
    tms = [bit(o, TMS) for o in out]
    tdi = [bit(o, TDI) for o in out]
    sched, _ = schedule(cmds)

    if clk[0] == 1:
        if 0 not in clk[:LOW_BY + 1]:
            return ["TCK is not driven low by cycle %d" % LOW_BY]
        start = clk.index(0)
    else:
        start = 0
    rises = [c for c in range(start + 1, cycles) if clk[c] and not clk[c - 1]]
    falls = [c for c in range(start + 1, cycles) if clk[c - 1] and not clk[c]]
    if len(rises) != len(sched) or len(falls) != len(rises) - clk[-1]:
        errs.append("TCK has %d pulses after it is first driven low, wanted %d"
                    % (len(rises), len(sched)))
    if clk[-1] != 0:
        errs.append("TCK is high at the end of the run")
    n = min(len(rises), len(falls), len(sched))
    for k in range(n):
        slot, i, want_tms, want_tdi, _ = sched[k]
        e, f = rises[k], falls[k]
        where = "pulse %d (command %d, slot %d)" % (k, i, slot)
        if abs(e - R(slot)) > TOL:
            errs.append("%s rises at cycle %d, ideal %d (limit +-%d)" % (where, e, R(slot), TOL))
            break
        if abs(f - F(slot)) > TOL:
            errs.append("%s falls at cycle %d, ideal %d (limit +-%d)" % (where, f, F(slot), TOL))
            break
        steady = [("TMS", tms, want_tms)] + ([("TDI", tdi, want_tdi)] if want_tdi is not None else [])
        bad = False
        for name, line, want in steady:
            moved = [c for c in range(e - SETUP + 1, f) if line[c] != line[c - 1]]
            if moved:
                errs.append("%s: %s changes at cycle %d, inside %d cycles before the rising "
                            "edge (%d) to the falling edge (%d)" % (where, name, moved[0], SETUP, e, f))
                bad = True
                break
            if line[e] != want:
                errs.append("%s: %s is %d at the rising edge (cycle %d), wanted %d"
                            % (where, name, line[e], e, want))
                bad = True
                break
        if bad:
            break
    return errs


def vcd_text(out, stim):
    names = [("TCK", TCK, out), ("TMS", TMS, out), ("TDI", TDI, out), ("TDO", TDO, stim)]
    ids = ["!", "\"", "#", "$"]
    text = ["$timescale %d ns $end" % (1_000_000_000 // CLOCK_HZ), "$scope module jtag $end"]
    text += ["$var wire 1 %s %s $end" % (i, n) for i, (n, _, _) in zip(ids, names)]
    text += ["$upscope $end", "$enddefinitions $end"]
    last = [None] * 4
    for c in range(len(out)):
        now = [bit(src[c], p) for _, p, src in names]
        if now != last:
            text.append("#%d" % c)
            text += ["%d%s" % (v, i) for v, w, i in zip(now, last, ids) if v != w]
            last = now
    text.append("#%d" % len(out))
    return "\n".join(text) + "\n"


def sigrok_annotations(out, stim):
    """The decoder's annotation texts, in its order."""
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "jtag.vcd")
        with open(path, "w") as f:
            f.write(vcd_text(out, stim))
        env = dict(os.environ, SIGROKDECODE_DIR=DECODERS, PYTHONDONTWRITEBYTECODE="1")
        cmd = ["sigrok-cli", "-i", path, "-I", "vcd", "-P", DECODER, "-A", "jtag"]
        run = subprocess.run(cmd, capture_output=True, text=True, timeout=300, env=env)
    if run.returncode != 0 or "srd:" in run.stderr or "Traceback" in run.stderr:
        raise RuntimeError("sigrok-cli failed: " + " ".join(run.stderr.split())[:200])
    found = []
    for line in run.stdout.splitlines():
        m = re.match(r"jtag-1: (.*)$", line)
        if m:
            found.append(m.group(1).strip())
    return found


def split_annotations(found):
    """(states, bits, bitstrings, anything else)."""
    states = [a for a in found if a in STATES]
    bits = [a for a in found if a in ("0", "1")]
    strings = [a for a in found if re.match(r"(IR|DR) TD[IO]: ", a)]
    other = [a for a in found if a not in STATES and a not in ("0", "1") and a not in strings]
    return states, bits, strings, other


def bitstring_text(reg, line, value, n):
    b = "".join(str((value >> k) & 1) for k in range(n - 1, -1, -1))
    return "%s %s: %s (0x%x), %d bits" % (reg, line, b, value, n)


def want_annotations(cmds):
    """What sigrok's jtag decoder must print. It starts in Run-Test/Idle
    and names, at each rising edge after the first, the state the TAP was in
    before that edge; it prints each scan's bits, TDI then TDO, as they are
    shifted, and at Update-xR the two bitstrings, last bit on the left."""
    sched, _ = schedule(cmds)
    state, states = "RUN-TEST/IDLE", []
    for k, (_, _, tms, _, _) in enumerate(sched):
        if k:
            states.append(state)
        state = NEXT[state][tms]
    bits, strings = [], []
    for c in scans(cmds):
        _, n, tdi, tdo = c
        for a, b in zip(lsb_bits(tdi, n), lsb_bits(tdo, n)):
            bits += [str(a), str(b)]
        strings += [bitstring_text(c[0], "TDI", tdi, n), bitstring_text(c[0], "TDO", tdo, n)]
    return states, bits, strings


def compare(got, want, what):
    if got == want:
        return []
    for i, (g, w) in enumerate(zip(got, want)):
        if g != w:
            return ["%s %d is %r, wanted %r" % (what, i, g, w)]
    return ["%d %ss, wanted %d (first extra or missing: %r)"
            % (len(got), what, len(want), (got[len(want):] or want[len(got):])[0])]


def check_decoder(cmds, out, stim):
    states, bits, strings, other = split_annotations(sigrok_annotations(out, stim))
    want_states, want_bits, want_strings = want_annotations(cmds)
    errs = compare(strings, want_strings, "bitstring")
    errs = errs or compare(states, want_states, "state")
    errs = errs or compare(bits, want_bits, "bit")
    if other:
        errs.append("the decoder said %r" % other[0][:80])
    return errs


def ideal_outputs(cmds, cycles):
    """An ideal controller's outputs per cycle: TCK driven low at cycle 1,
    high from each pulse's place to its falling edge's place; TMS and TDI
    set 12 cycles before each rising edge (TDI 1 where nobody reads it).
    Used only to check the stimulus (step 1)."""
    sched, _ = schedule(cmds)
    clk, tms, tdi = [1] + [0] * (cycles - 1), [1] * cycles, [1] * cycles
    for k, (slot, _, t, d, _) in enumerate(sched):
        for c in range(R(slot), F(slot)):
            clk[c] = 1
        end = R(sched[k + 1][0]) - 12 if k + 1 < len(sched) else cycles
        for c in range(R(slot) - 12, end):
            tms[c] = t
            tdi[c] = 1 if d is None else d
    return [0xF8 | (a << TCK) | (b << TMS) | (d << TDI) for a, b, d in zip(clk, tms, tdi)]


def check_stimulus(cmds):
    """The ideal controller plus the stimulus must pass the waveform check
    and decode as wanted: the scripted TAP is a real JTAG TAP."""
    cycles = run_cycles(cmds)
    out = ideal_outputs(cmds, cycles)
    stim = per_cycle(stimulus(cmds), cycles, 0xFF)
    return check_waveform(cmds, out) + check_decoder(cmds, out, stim)


def check_rx(cmds, rx):
    return compare(["0x%04x" % w for w in rx], ["0x%04x" % w for w in rx_words(cmds)], "rx word")


def judge(cmds, sim_stdout, cycles):
    outs, rx = parse_sim(sim_stdout)
    if not outs or outs[0][0] != 0:
        return ["waveform: no pin levels at cycle 0 in the simulator's output"]
    out = per_cycle(outs, cycles, 0xFF)
    stim = per_cycle(stimulus(cmds), cycles, 0xFF)
    errs = ["waveform: " + e for e in check_waveform(cmds, out)]
    try:
        errs += ["decoder: " + e for e in check_decoder(cmds, out, stim)]
    except Exception as e:  # a decoder that falls over is a failure
        errs.append("decoder: %s: %s" % (type(e).__name__, e))
    errs += ["rx: " + e for e in check_rx(cmds, rx)]
    return errs


# ------------------------------------------------------------------ running

def run_case(run_dir, args, cmds):
    """(objections, cycles from the first pin change to the last or None)."""
    bad = check_stimulus(cmds)
    if bad:
        return ["judge: the ideal bus does not decode: " + bad[0]], None
    cycles = run_cycles(cmds)
    with tempfile.TemporaryDirectory() as d:
        tx = os.path.join(d, "tx.txt")
        with open(tx, "w") as f:
            f.write("".join("%d\n" % w for w in tx_words(cmds)))
        st = os.path.join(d, "stimulus.txt")
        with open(st, "w") as f:
            f.write("".join("%d %02x\n" % (c, v) for c, v in stimulus(cmds)))
        cmd = [os.path.join(run_dir, "pe_sim"), "run", os.path.join(run_dir, "jtag.s"),
               "-tx", tx, "-stimulus", st, "-cycles", str(cycles)] + args
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            return ["simulator: %s" % e], None
    if run.returncode != 0:
        said = " ".join(run.stderr.split())
        return ["simulator: pe_sim exited with status %d: %s" % (run.returncode, said[:200])], None
    outs, _ = parse_sim(run.stdout)
    moved = [c for c, _ in outs[1:]]
    return judge(cmds, run.stdout, cycles), (moved[-1] - moved[0] if moved else None)


def scan(kind, n, rng=None, tdi=None, tdo=None):
    """A scan of n bits; random values where not given. An IR scan's TDO
    is what 1149.1 requires an instruction register to capture: 1 then 0 in
    its first two bits."""
    rng = rng or random.Random(n)
    tdi = rng.getrandbits(n) if tdi is None else tdi
    tdo = rng.getrandbits(n) if tdo is None else tdo
    if kind == IR:
        tdo = (tdo & ~3) | 1
    return (kind, n, tdi, tdo)


def random_cmd(rng):
    r = rng.random()
    if r < 0.08:
        return (RESET,)
    if r < 0.2:
        return (IDLE, rng.choice((1, 2, 3, rng.randint(1, IDLE_MAX))))
    if r < 0.55:
        return scan(IR, rng.randint(IR_MIN, SCAN_MAX), rng)
    return scan(DR, rng.randint(DR_MIN, SCAN_MAX), rng)


def cases_for(seed):
    """(name, commands): fixed cases, then seeded random ones. Every run
    starts with a reset, as the sheet says."""
    ones = (1 << 32) - 1
    fixed = [
        ("the task sheet's example", [(RESET,), (IR, 4, 0x2, 0x5), (DR, 8, 0xA5, 0x3C)]),
        ("resets and idles only", [(RESET,), (IDLE, 3), (RESET,), (IDLE, 1)]),
        ("shortest scans", [(RESET,), (IR, 2, 0b10, 0b01), (DR, 1, 1, 0), (DR, 1, 0, 1),
                            (IR, 2, 0b01, 0b01)]),
        ("all zeros and all ones", [(RESET,), (IR, 8, 0x00, 0xFD), (DR, 32, 0, ones),
                                    (IR, 8, 0xFF, 0x01), (DR, 32, ones, 0)]),
        ("word boundaries", [(RESET,), (DR, 15, 0x5A5A, 0x2DB6), (DR, 16, 0xC33C, 0x8001),
                             (DR, 17, 0x1FFFE, 0x10001), (IR, 31, 0x7654321F, 0x23456789),
                             (DR, 32, 0x9E3779B9, 0x7F4A7C15)]),
        ("a long idle and a reset between scans", [(RESET,), (IR, 6, 0x3E, 0x15), (IDLE, IDLE_MAX),
                                                   (DR, 24, 0x00F00F, 0xA0B0C0), (RESET,),
                                                   (DR, 32, 0x6E15A4C3, 0x13572468)]),
        ("a session", [(RESET,), (DR, 32, 0, 0x5D3C9A61), (IR, 5, 0x1E, 0x11),
                       (DR, 12, 0xABC, 0x123), (IDLE, 10), (IR, 5, 0x1F, 0x01), (DR, 1, 1, 0),
                       (RESET,)]),
    ]
    rng = random.Random(seed)
    rand = []
    for n in range(8):
        count = rng.randint(1, 3) if n % 2 == 0 else rng.randint(4, MAX_CMDS - 1)
        rand.append(("random %d" % n, [(RESET,)] + [random_cmd(rng) for _ in range(count)]))
    return fixed + rand


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    run_dir = os.path.abspath(argv[1])
    seed = int(argv[2]) if len(argv) > 2 else 1
    setup = []
    if shutil.which("sigrok-cli") is None:
        setup.append("sigrok-cli is not installed")
    if not os.path.isfile(os.path.join(DECODERS, "jtag", "pd.py")):
        setup.append("the jtag decoder is not in %s" % DECODERS)
    for name in ("pe_sim", "jtag.s", "run_args.txt"):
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
    for n, (name, cmds) in enumerate(cases_for(seed)):
        try:
            errs, span = run_case(run_dir, args, cmds)
        except Exception as e:  # never report a pass because the judge fell over
            errs, span = ["judge: %s: %s" % (type(e).__name__, e)], None
        if not errs:
            rate = (payload_bytes(cmds), span)
        shown = []
        for kind in ("simulator:", "judge:", "waveform:", "decoder:", "rx:"):
            shown += [e for e in errs if e.startswith(kind)][:2]
        status = "PASS" if not errs else "FAIL: " + "; ".join(shown)
        bits = sum(c[1] for c in scans(cmds))
        print("case %d (%s: %d command%s, %d scan bits): %s"
              % (n, name, len(cmds), "" if len(cmds) == 1 else "s", bits, status))
        failed += bool(errs)
    if rate:
        print("RATE bytes=%d cycles=%d" % rate)
    print("ACCEPT PASS" if not failed else "ACCEPT FAIL")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
