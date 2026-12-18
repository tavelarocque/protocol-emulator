# One wrong bit, on purpose

A protocol emulator stands in for a device. Testing what is at the other end
also means sending it something wrong: a bad CRC, a parity error, a late
edge. Here the chip does that without a second firmware. The programs are
the ones in this repository, unchanged, and the output injector
([`isa.md`](../../docs/isa.md#the-output-injector)) damages one bit on its
way to the pad. The program does not see it, so the check it sends is right
for the data it meant and wrong for the data on the wire, and the
receiver's own error check has to find it.

| | CAN, 62.5 kbit/s ([`can_tx.s`](../can_tx.s)) | SBUS, 100 kbaud ([`sbus_tx.s`](../sbus_tx.s)) |
|---|---|---|
| Who makes the check | the program: CRC-15 and the stuff bits | the program: each byte's even parity |
| Armed for | falling edge 8 of TXD, held back 160 cycles | edge 31 of pin 0, held back 100 cycles |
| What changes on the wire | 1 bit of 62, data byte 1: `0x02` goes out as `0x06` | 1 bit of 300, byte 6: `0x37` goes out as `0x3F` |
| Who finds it | the CAN node on the bus, which does not acknowledge the frame, and [`flex/can_check`](../../flex/can_check) | sigrok's UART decoder |
| What they report | a CRC error: `0x1CB9` received, `0x428A` computed | one parity error, on byte 6's parity bit (wire bit 81) |

The host's whole part is one call before sending:

```python
settings, at = glitch.can_plan(0x123, [1, 2, 3], byte=1, bit=2, bit_cycles=160)
chip.inject_arm(**settings)   # pin 1, falling edge 8, offset 0, 160 cycles
can.send(0x123, [1, 2, 3])    # returns False: nobody acknowledged it
```

`can_plan` counts the edges up to the chosen bit. It refuses a bit that no
falling edge starts, and one whose change would move the stuff bits, since
the receiver would then report a stuffing error and not the CRC.

## Running it

```
dune build && python3 examples/glitch/glitch.py
```

This runs both on the reference model, with and without the injector,
checks that the planned bit is the only one that differs, and asks the
decoders. sigrok's part is skipped if `sigrok-cli` is not installed. There
is nothing else on the model's CAN bus, so there neither frame is
acknowledged.

`test_glitch_can` and `test_glitch_sbus` in [`test/test.py`](../../test/test.py)
do it on the chip, through its SPI port. Each sends three times: injector
off, armed, and left alone. The first and third must be clean, so the
injector fires once and stays quiet, and the middle one must show the one
error, at the predicted place and nowhere else.

## What it does not show

- It is simulation, not silicon.
- sigrok's CAN decoder reads the damaged frame's fields but says nothing
  about its CRC: it prints the number and does not check it. So the CRC
  verdict comes from the bus node in the test and from `flex/can_check`, a
  checker written for this project from the CAN rules alone, without
  sight of the firmware, the driver or the node. SBUS's verdict is sigrok's.
- Both run at a 10 MHz clock. One window is at most 255 clock cycles, so a
  bit slower than that cannot be inverted whole; CAN's 160 cycles and
  SBUS's 100 fit.
