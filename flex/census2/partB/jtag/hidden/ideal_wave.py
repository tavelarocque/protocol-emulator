#!/usr/bin/env python3
"""An ideal JTAG controller, as a waveform and rx-word generator: NOT chip
firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_wave.py [--fault NAME] run ANY.s -tx FILE -stimulus FILE -cycles N [ignored ...]

and prints, in the simulator's format, the chip's pin changes ("pins CYCLE
XX", starting with "pins 0 ff" as after reset) and the words it pushes ("rx
CYCLE WORD"). It reads the TX words into commands with its own parser
(written apart from accept.py's tx_words) and exits with an error, which the
judge counts as a failure, if they are not what the task sheet says. It
reads TDO from the stimulus file at its own rising edges, as a controller
reads the pin, so the rx words come from the scripted TAP and not from the
judge's own list.

It is written apart from accept.py on purpose and works differently: it
finds each TMS path by searching its own copy of the TAP state diagram for
the shortest way to the state it wants (Shift-IR, Shift-DR, Run-Test/Idle),
where accept.py lists the paths; a reset is five 1s and a 0, as the sheet
says. If the two disagree, the self-test fails.

--fault breaks the controller in one named way (FAULTS below), to show that
the judge fails what it should. A few names are not faults but waveforms at
the very edge of what the task sheet allows, which must still pass."""
import random
import sys

SLOT, R0, HIGH = 50, 2000, 25      # 1 us slots at 50 MHz, slot 0 rises at 2000, high 25 cycles
TCK, TMS, TDI, TDO = 0, 1, 2, 3

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":       (True,  "ideal: TCK low at cycle 1; TMS and TDI change 10 cycles after each falling edge"),
    "jitter2":    (True,  "rising edges alternately 2 early and 2 late, falling edges the other way (the limit)"),
    "late2":      (True,  "every edge 2 cycles late (the limit)"),
    "setup2":     (True,  "TMS and TDI change 2 cycles before each rising edge (the limit)"),
    "atfall":     (True,  "TMS and TDI change in the very cycle TCK falls"),
    "low100":     (True,  "TCK driven low at cycle 100 (the limit)"),
    "rxatend":    (True,  "every rx word pushed only at the end of the run"),
    "tdifree":    (True,  "TDI changes at random wherever the TAP does not shift it in, even with TCK high"),
    "flip_tdi":   (False, "one TDI bit of the last scan inverted"),
    "msb_first":  (False, "each scan's TDI bits sent last bit first"),
    "flip_rx":    (False, "one bit of one rx word wrong"),
    "rx_missing": (False, "the last rx word not pushed"),
    "rx_extra":   (False, "one rx word pushed twice"),
    "rx_high":    (False, "the bits above the scan's length set in a scan's last rx word"),
    "tdo_late":   (False, "TDO read one rising edge late (the first bit lost, the released 1 read last)"),
    "tdo_fall":   (False, "TDO read 5 cycles after each falling edge, when the TAP already shows the next bit"),
    "late3":      (False, "one rising edge 3 cycles late"),
    "fall_early3":(False, "one falling edge 3 cycles early"),
    "slot51":     (False, "slots of 51 cycles: the error adds up"),
    "setup1":     (False, "TMS and TDI change only 1 cycle before each rising edge"),
    "tdi_high":   (False, "one TDI bit the TAP shifts in changes 5 cycles after its rising edge"),
    "tms_glitch": (False, "TMS pulses for one cycle while TCK is high, in one pulse"),
    "noidle":     (False, "no idle slot between commands"),
    "idlepulse":  (False, "a TCK pulse (TMS 0) in one idle slot"),
    "reset4":     (False, "every reset is four TMS 1s and a 0"),
    "reset6":     (False, "every reset is six TMS 1s and a 0"),
    "pause":      (False, "each DR scan ends through Pause-DR and Exit2-DR"),
    "noexit":     (False, "the last bit of each scan sent with TMS 0, then TMS 1 on one extra pulse"),
    "dr_as_ir":   (False, "every DR scan goes to Shift-IR instead"),
    "dropcmd":    (False, "the last command not done"),
    "dupcmd":     (False, "the last command done twice"),
    "tck_high":   (False, "TCK left high after the last pulse"),
    "low101":     (False, "TCK driven low at cycle 101"),
    "glitch":     (False, "a 1-cycle TCK pulse in the first idle slot"),
}

# The state diagram as each state's two exits, written as (TMS 0, TMS 1).
DIAGRAM = {
    "TLR": ("RTI", "TLR"), "RTI": ("RTI", "SDR"),
    "SDR": ("CDR", "SIR"), "CDR": ("SHDR", "E1DR"), "SHDR": ("SHDR", "E1DR"),
    "E1DR": ("PDR", "UDR"), "PDR": ("PDR", "E2DR"), "E2DR": ("SHDR", "UDR"), "UDR": ("RTI", "SDR"),
    "SIR": ("CIR", "TLR"), "CIR": ("SHIR", "E1IR"), "SHIR": ("SHIR", "E1IR"),
    "E1IR": ("PIR", "UIR"), "PIR": ("PIR", "E2IR"), "E2IR": ("SHIR", "UIR"), "UIR": ("RTI", "SDR"),
}


def path(frm, to):
    """The shortest list of TMS values that takes the TAP from frm to to
    (at least one step)."""
    frontier, seen = [(frm, [])], {frm}
    while frontier:
        nxt = []
        for state, tms in frontier:
            for t in (0, 1):
                s = DIAGRAM[state][t]
                if s == to:
                    return tms + [t]
                if s not in seen:
                    seen.add(s)
                    nxt.append((s, tms + [t]))
        frontier = nxt
    raise ValueError("no path")


def commands(words):
    """The commands a word stream asks for, by the task sheet's rules."""
    out, i = [], 0
    while i < len(words):
        w = words[i]
        top, low = w >> 12, w & 0xFFF
        i += 1
        if top == 1 and low == 0:
            out.append(("reset",))
        elif top == 4 and 1 <= low <= 255:
            out.append(("idle", low))
        elif top in (2, 3) and (2 if top == 2 else 1) <= low <= 32:
            count = (low + 15) // 16
            data = words[i:i + count]
            if len(data) < count:
                raise ValueError("a scan's data words are missing")
            value = 0
            for k, d in enumerate(data):
                if d >> 16:
                    raise ValueError("data word 0x%x wider than 16 bits" % d)
                value |= d << (16 * k)
            if value >> low:
                raise ValueError("bits set above a scan's length")
            i += count
            out.append(("ir" if top == 2 else "dr", low, value))
        else:
            raise ValueError("word 0x%04x is not a command" % w)
    if not out or out[0] != ("reset",):
        raise ValueError("a run must start with a reset")
    return out


def plan(cmds, fault):
    """[(tms, tdi or None, read)] per pulse, with None for an idle slot;
    read is (scan number, bit) where the TAP's TDO is read at this rising
    edge."""
    if fault == "dropcmd":
        cmds = cmds[:-1]
    if fault == "dupcmd":
        cmds = cmds + [cmds[-1]]
    out, nscan = [], 0
    for cmd in cmds:
        if cmd[0] == "reset":
            ones = {"reset4": 4, "reset6": 6}.get(fault, 5)
            out += [(1, None, None)] * ones + [(0, None, None)]
        elif cmd[0] == "idle":
            out += [(0, None, None)] * cmd[1]
        else:
            kind, n, value = cmd
            target = "SHIR" if kind == "ir" or fault == "dr_as_ir" else "SHDR"
            out += [(t, None, None) for t in path("RTI", target)]
            order = range(n - 1, -1, -1) if fault == "msb_first" else range(n)
            for j, k in enumerate(order):
                last = j == n - 1 and fault != "noexit"
                out.append((1 if last else 0, (value >> k) & 1, (nscan, j)))
            if fault == "noexit":
                out.append((1, 1, None))
            exit1 = "E1IR" if target == "SHIR" else "E1DR"
            if fault == "pause" and target == "SHDR":
                out += [(0, None, None), (1, None, None), (1, None, None)]  # Pause, Exit2, Update
                out += [(t, None, None) for t in path("UDR", "RTI")]
            else:
                upd = "UIR" if exit1 == "E1IR" else "UDR"
                out += [(t, None, None) for t in path(exit1, upd) + path(upd, "RTI")]
            nscan += 1
        out.append(None)                   # the idle slot
        if fault == "noidle":
            out.pop()
    return out, nscan


def main(argv):
    fault = "none"
    if argv[:1] == ["--fault"]:
        fault, argv = argv[1], argv[2:]
    if (fault not in FAULTS or argv[:1] != ["run"] or "-tx" not in argv or "-cycles" not in argv
            or "-stimulus" not in argv):
        sys.stderr.write(__doc__)
        return 2
    with open(argv[argv.index("-tx") + 1]) as f:
        words = [int(line, 0) for line in f if line.strip()]
    stim = []
    with open(argv[argv.index("-stimulus") + 1]) as f:
        for line in f:
            if line.strip():
                c, v = line.split()
                stim.append((int(c), int(v, 16)))
    cycles = int(argv[argv.index("-cycles") + 1])
    try:
        cmds = commands(words)
    except ValueError as e:
        sys.stderr.write("ideal_wave: the TX words are not the task sheet's: %s\n" % e)
        return 3

    def tdo_at(c):
        level = 1
        for at, v in stim:
            if at <= c:
                level = (v >> TDO) & 1
        return level

    slot = {"slot51": 51}.get(fault, SLOT)
    rng = random.Random(7)
    low_at = {"low100": 100, "low101": 101}.get(fault, 1)
    clk = [1] * cycles
    for c in range(low_at, cycles):
        clk[c] = 0
    tms = [1] * cycles
    tdi = [1] * cycles
    pulses, nscan = plan(cmds, fault)
    reads = {}
    sampled = []          # (rise, fall) of pulses whose TDI the TAP shifts in
    edges = []
    s, k = 0, 0
    first_idle = None
    for p in pulses:
        if p is None:
            if first_idle is None:
                first_idle = R0 + slot * s
            s += 1
            continue
        t, d, read = p
        e, f = R0 + slot * s, R0 + slot * s + HIGH
        if fault == "jitter2":
            e, f = (e - 2, f + 2) if k % 2 else (e + 2, f - 2)
        if fault == "late2":
            e, f = e + 2, f + 2
        if fault == "late3" and k == 20:
            e += 3
        if fault == "fall_early3" and k == 20:
            f -= 3
        for c in range(e, min(f, cycles)):
            clk[c] = 1
        edges.append((e, f, t, d))
        if read is not None:
            sampled.append((e, f))
            if fault == "tdo_late":
                reads.setdefault(read[0], []).append(tdo_at(e + slot))
            elif fault == "tdo_fall":
                reads.setdefault(read[0], []).append(tdo_at(f + 5))
            else:
                reads.setdefault(read[0], []).append(tdo_at(e))
        s += 1
        k += 1
    if fault == "tck_high" and edges:
        for c in range(edges[-1][1], cycles):
            clk[c] = 1
    if fault == "idlepulse":
        g = first_idle
        for c in range(g, g + HIGH):
            clk[c] = 1
    if fault == "glitch":
        clk[first_idle + 10] = 1
    # TMS and TDI for each pulse, from the change point up to the next one.
    for k, (e, f, t, d) in enumerate(edges):
        prev_f = edges[k - 1][1] if k else e - 30
        at = {"setup2": e - 2, "setup1": e - 1, "atfall": prev_f}.get(fault, prev_f + 10)
        end = cycles
        if k + 1 < len(edges):
            ne, nf = edges[k + 1][:2]
            end = {"setup2": ne - 2, "setup1": ne - 1, "atfall": f}.get(fault, f + 10)
        for c in range(at, end):
            tms[c] = t
            tdi[c] = 1 if d is None else d
    if fault == "tdifree":
        inside = set()
        for e, f in sampled:
            inside.update(range(e - 2, f))
        level = 1
        for c in range(low_at, cycles):
            if c not in inside:
                if rng.random() < 0.05:
                    level ^= 1
                tdi[c] = level
    if fault == "tdi_high":
        e, f = sampled[len(sampled) // 2]
        tdi[e + 5] ^= 1
        for c in range(e + 5, f):
            tdi[c] = tdi[e + 5]
    if fault == "tms_glitch":
        e, f, _, _ = edges[len(edges) // 2]
        tms[e + 7] ^= 1

    # The rx words: TDO bits as read, 16 to a word, first bit lowest.
    rx, marked = [], False
    for n in range(nscan):
        bits = reads.get(n, [])
        words = []
        for w in range(0, len(bits), 16):
            words.append(sum(b << j for j, b in enumerate(bits[w:w + 16])))
        if fault == "rx_high" and len(bits) % 16 and not marked:
            marked = True
            words[-1] |= 0xFFFF & ~((1 << (len(bits) % 16)) - 1)
        rx += words
    if fault == "flip_rx" and rx:
        rx[len(rx) // 2] ^= 0x0004 if rx[len(rx) // 2] >> 2 else 0x0001
    if fault == "rx_missing" and rx:
        rx = rx[:-1]
    if fault == "rx_extra" and rx:
        rx = rx + [rx[-1]]
    if fault == "flip_tdi":
        e, f = sampled[-1]
        for c in range(e - 5, f):
            tdi[c] ^= 1

    lines = ["pins 0 ff"]
    prev = 0xFF
    for c in range(1, cycles):
        v = 0xF8 | (clk[c] << TCK) | (tms[c] << TMS) | (tdi[c] << TDI)
        if v != prev:
            lines.append("pins %d %02x" % (c, v))
            prev = v
    # rx words: each pushed 40 cycles after the falling edge of its scan's last
    # read, or all at the end.
    when = []
    count = 0
    for n in range(nscan):
        m = len(reads.get(n, []))
        count += m
        e, f = sampled[count - 1] if count else (0, 0)
        when += [f + 40] * ((m + 15) // 16)
    events = [(int(l.split()[1]), l) for l in lines]
    for i, w in enumerate(rx):
        c = cycles - 1 if fault == "rxatend" or i >= len(when) else min(when[i], cycles - 1)
        events.append((c, "rx %d %d" % (c, w)))
    events.sort(key=lambda x: x[0])
    sys.stdout.write("".join(l + "\n" for _, l in events))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
