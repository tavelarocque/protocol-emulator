"""sigrok's CAN decoder on a remote frame, with no chip, firmware or injector.

Builds standard CAN 2.0A frames from the specification and prints what the
decoder says. In libsigrokdecode 0.5.3 a remote frame whose DLC is not zero
decodes with data bytes it does not have. Exits non-zero if the decoder
does anything else. Needs sigrok-cli.
"""
import subprocess
import sys
import tempfile

BIT = 100  # samples per bit


def crc15(bits):
    c = 0
    for x in bits:
        c = ((c << 1) & 0x7FFF) ^ (0x4599 if x ^ (c >> 14) else 0)
    return c


def field(value, n):
    return [value >> i & 1 for i in reversed(range(n))]


def frame(ident, remote, dlc, data):
    """SOF, identifier, RTR, IDE, r0, DLC, data, CRC, all stuffed; then the
    CRC delimiter, an acknowledge, its delimiter, EOF and intermission."""
    body = [0] + field(ident, 11) + [int(remote), 0, 0] + field(dlc, 4)
    for byte in data:
        body += field(byte, 8)
    crc = crc15(body)
    out, run = [], 0
    for x in body + field(crc, 15):
        run = run + 1 if out and out[-1] == x else 1
        out.append(x)
        if run == 5:
            out.append(1 - x)
            run = 1
    return out + [1, 0, 1] + [1] * 7 + [1] * 3, crc


def decode(bits):
    line = [1] * 20 + bits + [1] * 20
    with tempfile.NamedTemporaryFile() as f:
        f.write(bytes(x for x in line for _ in range(BIT)))
        f.flush()
        out = subprocess.run(
            ["sigrok-cli", "-i", f.name, "-I", "binary:numchannels=1:samplerate=1000000",
             "-P", "can:can_rx=0:nominal_bitrate=10000",
             "-A", "can=data:crc-sequence:warnings"],
            check=True, capture_output=True, text=True).stdout
    return [x.split(": ", 1)[1] for x in out.splitlines()]


ok = True
for name, remote, dlc, data, right in (
        ("data frame, DLC 2", False, 2, [0x5A, 0xA5], True),
        ("remote frame, DLC 0", True, 0, [], True),
        ("remote frame, DLC 2", True, 2, [], False)):
    bits, crc = frame(0x123, remote, dlc, data)
    want = ["Data byte %d: 0x%02x" % x for x in enumerate(data)]
    want.append("CRC-15 sequence: 0x%04x" % crc)
    got = decode(bits)
    print("%s\n  sent:    %s\n  decoded: %s" % (name, want, got))
    invented = [x for x in got if x.startswith("Data byte")]
    ok &= got == want if right else (len(invented) == 2 and want[0] not in got)
print("As expected." if ok else "UNEXPECTED result.")
sys.exit(0 if ok else 1)
