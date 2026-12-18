#!/usr/bin/env python3
"""An ideal CAN receiver, in Python, standing in for `pe_sim run` so that
the judge can be checked before any firmware exists. It is NOT chip
firmware: it never runs on the chip's instruction set, and it shares no
code with accept.py.

Usage, as pe_sim's stand-in:
    ideal_rx.py [--fault NAME] run PROGRAM.s -stimulus FILE -cycles N [other pe_sim flags, ignored]

It reads only the stimulus file (the transmitter's level on P0 over
time). Cycle by cycle it plays the chip: P0 is open-drain, the line is the
AND of the stimulus and its own output, and it sees the line through the
two-cycle input synchroniser. Like an ISO 11898-1 receiver whose clock is
exactly nominal (160 cycles a bit) it hard-synchronises on the SOF's
falling edge, resynchronises on every falling edge after it, samples each
bit at 70 %, drops stuff bits, takes the fields apart, checks the CRC-15
and pulls the line low for one bit in the ACK slot of a frame whose CRC is
right. After the ACK slot it waits for 7 recessive bit times before it
looks for the next SOF. It prints what pe_sim would: `pins CYCLE XX` for
each change of its output register and `rx CYCLE WORD` for each word, in
the task sheet's format.

Faults (each a deliberately broken receiver):
  good          as above
  wrong_bit     the first data word of the first frame with data has bit 0 flipped
  no_destuff    stuff bits are not removed
  free_run      no resynchronisation after the SOF
  late_ack      the ACK starts 45 cycles late
  early_ack     the ACK starts 30 cycles early
  short_ack     the ACK lasts 140 cycles
  long_ack      the ACK lasts 180 cycles
  no_ack        never acknowledges
  ack_damaged   acknowledges frames whose CRC is wrong too (still reports 0)
  status_wrong  reports 1 for a frame whose CRC is wrong (does not ACK it)
  no_status_bad pushes no status word for a frame whose CRC is wrong
  extra_word    pushes one word too many after every frame
  late_status   pushes the status word 13 bit times after the CRC delimiter
  stray_pulse   pulls P0 low for a bit near the end of the run
  ext_flag      leaves out the extended-format flag (0x0004) of the second word
  rx1_only      pushes every word from thread 1 (prints rx1): must still pass
  both_threads  pushes the status words from thread 1 and the rest from thread 0
"""
import sys

NOMINAL = 160
SAMPLE = 112          # 70 % of a bit
POLY = 0xC599         # x^15 + x^14 + x^10 + x^8 + x^7 + x^4 + x^3 + 1, with the x^15 term


def crc_ok(bits):
    """Long division of the received bits (SOF to the last CRC bit) by the
    CAN generator: the remainder is 0 when the CRC is right."""
    reg = 0
    for b in bits:
        reg = (reg << 1) | b
        if reg & 0x8000:
            reg ^= POLY
    return reg == 0


def number(bits):
    v = 0
    for b in bits:
        v = v * 2 + b
    return v


def main(argv):
    fault = "good"
    if argv and argv[0] == "--fault":
        fault, argv = argv[1], argv[2:]
    args = argv[2:] if argv and argv[0] == "run" else argv
    stim_file, cycles = None, 100000
    i = 0
    while i < len(args):
        if args[i] == "-stimulus":
            stim_file = args[i + 1]
        elif args[i] == "-cycles":
            cycles = int(args[i + 1])
        i += 2 if args[i] not in ("-lines",) else 1
    changes = []
    with open(stim_file) as f:
        for line in f:
            if line.strip():
                c, v = line.split()
                changes.append((int(c), int(v, 16) & 1))
    stim = [1] * cycles
    j, cur = 0, 1
    for c in range(cycles):
        while j < len(changes) and changes[j][0] <= c:
            cur = changes[j][1]
            j += 1
        stim[c] = cur

    out = [1] * (cycles + 1)        # our output register, per cycle
    events = []                     # (cycle, text)
    words = []                      # (cycle, word, is_status)

    def drive_low(start, length):
        for c in range(max(0, start), min(cycles, start + length)):
            out[c] = 0

    def push(c, w, status=False):
        words.append((c, w, status))

    state = "idle"
    quiet = 0                       # cycles the line has been seen recessive
    prev_seen = 1
    bits = raw = None
    next_sample = None
    run_level, run_len = None, 0
    fields = None
    after_until = 0
    ack_frames = 0
    data_word_done = False

    for c in range(cycles):
        line = stim[c] & out[c]
        seen = 1 if c < 2 else (stim[c - 2] & out[c - 2])
        if out[c] == 0:
            seen = 0                # our own 0 is read back at once
        fell = prev_seen == 1 and seen == 0
        prev_seen = seen

        if state == "idle":
            if c < after_until:
                continue
            quiet = quiet + 1 if seen == 1 else 0
            if quiet >= 7 * NOMINAL:
                state = "wait_sof"
            continue
        if state == "wait_sof":
            if fell:
                state = "frame"
                bits, raw = [], []
                run_level, run_len = None, 0
                next_sample = c + SAMPLE
                fields = {"stage": "id"}
            continue
        # state == "frame"
        if fell and fault != "free_run" and c != next_sample:
            next_sample = c + SAMPLE
        if c != next_sample:
            continue
        next_sample = c + NOMINAL
        b = seen
        raw.append(b)
        if fault != "no_destuff" and run_len == 5:
            # a stuff bit: it carries nothing, and starts a run of its own
            run_level, run_len = b, 1
            continue
        if b == run_level:
            run_len += 1
        else:
            run_level, run_len = b, 1
        if fields["stage"] == "delim":
            # the CRC delimiter: the ACK slot starts one bit after this bit started
            ack_start = c - SAMPLE + NOMINAL
            good = fields["crc_good"]
            if fault == "late_ack":
                ack_start += 45
            if fault == "early_ack":
                ack_start -= 30
            length = {"short_ack": 140, "long_ack": 180}.get(fault, NOMINAL)
            if (good and fault != "no_ack") or (not good and fault == "ack_damaged"):
                drive_low(ack_start, length)
                ack_frames += 1
            status = 1 if good or fault == "status_wrong" else 0
            when = c + (13 * NOMINAL if fault == "late_status" else 0)
            if good or fault != "no_status_bad":
                push(when, status, True)
            if fault == "extra_word":
                push(when, 0)
            state, quiet = "idle", 0
            after_until = ack_start + length + 1 if good else c
            continue
        bits.append(b)
        n = len(bits)
        st = fields["stage"]
        if st == "id" and n == 12:
            push(c, number(bits[1:12]))
            fields["stage"] = "ide"
        elif st == "ide" and n == 14:
            ext = bits[13] == 1
            fields["ext"] = ext
            if not ext:
                push(c, 0x0000)
                fields["stage"], fields["dlc_at"] = "dlc", 15
            else:
                fields["stage"] = "eid"
        elif st == "eid" and n == 32:
            eid = number(bits[14:32])
            flag = 0 if fault == "ext_flag" else 0x0004
            push(c, flag | (eid >> 16))
            push(c, eid & 0xFFFF)
            fields["stage"], fields["dlc_at"] = "dlc", 35
        elif st == "dlc" and n == fields["dlc_at"] + 4:
            dlc = number(bits[fields["dlc_at"]:n])
            push(c, dlc)
            fields["dlc"] = min(dlc, 8)
            fields["data_end"] = n + 8 * fields["dlc"]
            fields["stage"] = "data" if fields["dlc"] else "crc"
        elif st == "data" and (n - fields["dlc_at"] - 4) % 8 == 0:
            w = number(bits[n - 8:n])
            if fault == "wrong_bit" and not data_word_done:
                w ^= 1
                data_word_done = True
            push(c, w)
            if n == fields["data_end"]:
                fields["stage"] = "crc"
        elif st == "crc" and n == fields["data_end"] + 15:
            fields["crc_good"] = crc_ok(bits)
            fields["stage"] = "delim"

    if fault == "stray_pulse":
        drive_low(cycles - 1000, NOMINAL)

    prev = 1
    for c in range(cycles):
        if out[c] != prev:
            events.append((c, 0, len(events), "pins %d %02x" % (c, 0xFE if out[c] == 0 else 0xFF)))
            prev = out[c]
    for c, w, status in words:
        if c >= cycles:
            continue
        tag = "rx"
        if fault == "rx1_only" or (fault == "both_threads" and status):
            tag = "rx1"
        events.append((c, 1, len(events), "%s %d %d" % (tag, c, w)))
    print("pins 0 ff")
    for _, _, _, text in sorted(events):
        print(text)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
