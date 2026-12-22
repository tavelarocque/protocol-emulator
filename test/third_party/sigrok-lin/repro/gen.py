"""Write LIN 2 frames as VCD files, built from the LIN 2.x specification:
break (13 dominant bits), break delimiter, sync 0x55, protected identifier,
data, enhanced checksum (inverted 8-bit sum with carry over the protected
identifier and the data). 19,200 baud, 100 samples a bit. Each character
is a start bit, 8 data bits LSB first, and two stop bits, as the
scorecard's firmware sends it."""
import sys

BIT = 100           # samples per bit
RATE = 19200 * BIT  # sample rate, Hz


def pid(ident):
    b = [(ident >> i) & 1 for i in range(6)]
    p0 = b[0] ^ b[1] ^ b[2] ^ b[4]
    p1 = 1 ^ (b[1] ^ b[3] ^ b[4] ^ b[5])
    return ident | p0 << 6 | p1 << 7


def checksum(values):
    s = 0
    for v in values:
        s += v
        if s > 255:
            s -= 255
    return 255 - s


def char(v):
    return [0] + [(v >> i) & 1 for i in range(8)] + [1, 1]


def frame(ident, data, extra=()):
    p = pid(ident)
    bits = [1] * 20 + [0] * 13 + [1] * 2
    for v in [0x55, p] + list(data) + [checksum([p] + list(data))] + list(extra):
        bits += char(v)
    return bits + [1] * 60


def vcd(path, bits):
    with open(path, "w") as f:
        f.write(f"$timescale {10**12 // RATE} ps $end\n")
        f.write("$scope module t $end\n$var wire 1 ! lin $end\n$upscope $end\n$enddefinitions $end\n")
        last = None
        for i, b in enumerate(bits):
            if b != last:
                f.write(f"#{i * BIT}\n{b}!\n")
                last = b
        f.write(f"#{len(bits) * BIT}\n")


if __name__ == "__main__":
    out = sys.argv[1]
    assert pid(0x23) == 0xA3 and checksum([0xA3, 0x11, 0x22, 0x33, 0x44]) == 0xB1
    cases = {
        "clean": frame(0x23, [0x11, 0x22, 0x33, 0x44]),
        # The scorecard's flip 76: one more character, FF, after the checksum
        # (the inverted second stop bit becomes its start bit).
        "extra_ff": frame(0x23, [0x11, 0x22, 0x33, 0x44], extra=[0xFF]),
        "extra_fe": frame(0x23, [0x11, 0x22, 0x33, 0x44], extra=[0xFE]),
        "extra_00": frame(0x23, [0x11, 0x22, 0x33, 0x44], extra=[0x00]),
    }
    # An FF inserted among the data bytes, with the original checksum B1.
    bits = [1] * 20 + [0] * 13 + [1] * 2
    for v in [0x55, 0xA3, 0x11, 0xFF, 0x22, 0x33, 0x44, 0xB1]:
        bits += char(v)
    cases["inserted_ff"] = bits + [1] * 60
    for name, bits in cases.items():
        vcd(f"{out}/{name}.vcd", bits)
