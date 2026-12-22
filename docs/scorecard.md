# Injector robustness scorecard

The CAN controller flagged ten damaged frames and then returned wrong
bytes for their clean follow-ups. UART and I2C silently delivered wrong
or incomplete messages in 220 faulted runs. USB and SBUS (the serial bus a
radio-control receiver uses, judged by sigrok's decoders, an open-source
logic-analyser suite's) had no silent
acceptances or failed follow-ups.

The [pre-registration](scorecard-prereg.md) fixes the frames, settings,
outcome order and predictions. The on-chip injector changed one output
pin while the same firmware sent the same message. A flip inverted the pin
for one bit time. A hold delayed an edge by 60% of a bit time, rounded to
whole clocks. The [deviation log](#deviation-log) explains the USB pin,
the I2C fixture and the CAN follow-up investigation.

## Results

Every point started with a correct frame. The receiver then saw a frame
with the injector armed and a clean follow-up. A failed follow-up takes
precedence over any error on the faulted frame. Otherwise an error means
caught, wrong or incomplete output means silently accepted, no delivery
means missed and correct output means no effect. USB also counts absence
of a handshake as caught. The comparison uses the receiver's output and
the firmware's input.

Shares use the counted cells in each row. Unreachable settings and holds
with no qualifying edge are excluded. The null controls have their own
records and do not enter the percentages.

| Receiver | Fault | Counted | Caught | Missed | Silently accepted | Failed follow-up | No effect | Unreachable | No edge |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CAN | flip | 68 | 58 (85.3%) | 0 (0.0%) | 0 (0.0%) | 9 (13.2%) | 1 (1.5%) | 4 | 0 |
| CAN | hold | 28 | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 1 (3.6%) | 27 (96.4%) | 0 | 44 |
| UART | flip | 160 | 31 (19.4%) | 0 (0.0%) | 129 (80.6%) | 0 (0.0%) | 0 (0.0%) | 0 | 0 |
| UART | hold | 100 | 31 (31.0%) | 0 (0.0%) | 69 (69.0%) | 0 (0.0%) | 0 (0.0%) | 0 | 60 |
| USB | flip | 99 | 96 (97.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 3 (3.0%) | 0 | 0 |
| USB | hold | 78 | 77 (98.7%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 1 (1.3%) | 0 | 21 |
| I2C | flip | 29 | 0 (0.0%) | 9 (31.0%) | 16 (55.2%) | 0 (0.0%) | 4 (13.8%) | 0 | 0 |
| I2C | hold | 23 | 0 (0.0%) | 14 (60.9%) | 6 (26.1%) | 0 (0.0%) | 3 (13.0%) | 0 | 6 |
| SBUS | flip | 80 | 80 (100.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 16 | 0 |
| SBUS | hold | 40 | 40 (100.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 0 (0.0%) | 0 | 56 |

**The UART and I2C rows show receivers with no error check on the data,
behaving as designed.** UART 8N1 has no parity bit and I2C has no checksum,
so a changed data bit looks the same as a real one. The UART's one check is
the stop bit, and that is what its caught faults are. These rows measure
what each format leaves unprotected, not faults in the cores. The CAN
controller's failed follow-ups are a fault in the core.

### Controls and timing

All five receivers passed ten consecutive clean frames at their original
rates. All 436 reachable nulls had no effect. All 1,141 armed points
(436 nulls, 436 flips and 269 holds) fired with overlap clear and matched
the requested pad windows. The verifier checked both USB rails across
DATA0. No fallback or sweep rerun was needed.

The full run used 16 workers (the CPU count was not saved). By the times
saved in `results/*/timing.json`, its batches of points took 23,202
worker-seconds and its five baseline runs 178 s, which `verify.py` turns
into an ideal-scheduling estimate of 26.4 min. Its wall-clock time was not
saved, and `run.py` now writes it to `results/run.json`. Before it, a smoke
run of the revised CAN, USB and I2C benches checked 35 points, its time not
saved either. They included 15 nulls and the additional USB hold at 98. All
controls passed.

## Position maps

Positions start at zero. Stripes mark unreachable settings. A dash marks
a hold with no edge. The [records](../scorecard/results/) include both
the plan for every position and the evidence for each counted cell.

![CAN outcomes by wire position](img/scorecard/can.svg)

CAN includes stuff bits at 17, 25, 34 and 42. The CRC delimiter is at 62,
ACK at 63 and the ACK delimiter at 64. The offset from the last pin edge
exceeds 255 clocks for flips 68 through 71.

![UART outcomes by character and bit](img/scorecard/uart.svg)

Each UART character has one start, eight data bits and one stop. The last
character is a space.

![USB outcomes across DATA0](img/scorecard/usb.svg)

The low-speed USB DATA0 has no stuffed bits for this request. EOP spans
96 through 98, two SE0 bit times followed by J.

![I2C outcomes across the write](img/scorecard/i2c.svg)

Address bits occupy 1 through 7, R/W is at 8 and the ACKs are at 9, 18
and 27. The first and last positions are the SDA transitions for START
and STOP.

![SBUS outcomes for the first eight bytes](img/scorecard/sbus.svg)

Each SBUS byte has one start, eight data bits, even parity and two stops.
The sweep covers the header and seven channel bytes. Sigrok sees the
entire 25-byte message. Sixteen flip offsets exceed 255 clocks.

## Predictions

These assessments use the [original predictions](scorecard-prereg.md#predictions)
and count only reachable cells with a qualifying edge where required.

| Receiver | Flip | Hold |
|---|---|---|
| CAN | **Partly.** Through the CRC delimiter, 54/63 (85.7%) were caught, below 90%. All 63 set BEI but nine failed the follow-up. ACK had no effect as predicted. The final EOF bit was unreachable, so its prediction is untested. | **Met.** 27/28 (96.4%) had no effect. Only the SOF hold led to a failed follow-up. |
| UART | **Partly.** All 128 data bits were silently accepted and all 16 stops raised frame errors. Of 16 starts, 15 raised frame errors and one was silently accepted. None were missed. | **Met.** All 68 eligible data holds were silently accepted. Starts and stops gave the same split as flips. |
| USB | **Met for the rate.** 96/99 (97.0%) were caught, above 90%. The proposed D+ mechanism does not apply to VO. | **Met.** 77/78 (98.7%) were caught. Only the return to J had no effect. |
| I2C | **Partly.** No catches, all seven address flips missed and all 16 data flips were silently accepted. Flip 0 moved START and lost the write. No flip inserted an extra START or STOP or delivered a partial write. | **Not met by share.** 20/23 holds (87.0%) had an effect against 25/29 flips (86.2%). The smaller raw count reflects fewer eligible positions. |
| SBUS | **Partly.** All 55 data flips and five parity flips raised parity errors. All eight starts and 12 stops were caught. Ten stops raised frame errors and two raised only parity errors. | **Met.** All 40 were caught, including 25 data bits and two parity bits. The no-effect count was zero. |

## Surprises

### CAN rejected the damaged frame, then returned the wrong bytes for a clean one

The OpenCores controller acknowledged every disarmed follow-up. In all 164
CAN records, its TX output and the bus match the clean capture clock for
clock from SOF. Yet ten follow-ups returned a wrong payload under the right
identifier and length. These are **failed follow-ups** under the first rule
(pre-registered as "receiver hung"; the records keep that name). No
receiver hung: the controller kept acknowledging frames. The test ends at
that failure and says nothing about how long it lasts.

Each of those ten faults raised BEI. The receive message count (RMC) was
zero before sending the follow-up. The follow-up put exactly one message
in the receive FIFO, with frame information and identifier bytes `03 24 60`
(DLC 3, ID `0x123`). Releasing it with CMR.RRB took RMC back to zero.
Here are the register reads in hex for all ten cases.

| Capture | IR | BEI | ECC | Status | RXERR | TXERR | RMC before and after release |
|---|---|---:|---|---|---|---|---|
| Clean | 01 | 0 | 00 | 0D | 00 | 00 | 1 to 0 |
| Fault | 80 | 1 | AA or A8 | 0C | 01 | 00 | 0, nothing to release |
| Follow-up | 01 | 0 | 00 | 0D | 00 | 00 | 1 to 0 |

| Fault and position | Fault ECC | First temporary index on follow-up | Follow-up payload (hex) |
|---|---|---:|---|
| [Flip 0](../scorecard/results/can/flip-000.json), [hold 0](../scorecard/results/can/hold-000.json) | AA | 5 | 02 04 06 |
| [Flip 15](../scorecard/results/can/flip-015.json), [16](../scorecard/results/can/flip-016.json) | AA | 5 | 80 81 01 |
| [Flip 28](../scorecard/results/can/flip-028.json) | AA | 1 | 00 01 02 |
| [Flip 34](../scorecard/results/can/flip-034.json) | AA | 1 | 01 01 02 |
| [Flip 36](../scorecard/results/can/flip-036.json) | AA | 2 | 01 01 01 |
| [Flip 42](../scorecard/results/can/flip-042.json) | AA | 2 | 01 02 01 |
| [Flip 45](../scorecard/results/can/flip-045.json) | A8 | 3 | 01 02 01 |
| [Flip 46](../scorecard/results/can/flip-046.json) | A8 | 3 | 01 02 02 |

The [temporary byte index](../test/third_party/can/can_bsp.v#L1017-L1032)
advances on writes and clears at reset or entry to the CRC delimiter.
An earlier error can leave it partway through the buffer. For flip 34 the
fault wrote `01` to slot 0. The clean follow-up wrote `01 02 03` to slots
1 through 3. The [receive FIFO](../test/third_party/can/can_bsp.v#L1373-L1392)
took slots 0 through 2, giving `01 01 02`. For flip and hold 0 the new
bytes went to slots 5 through 7, leaving all three old bytes in place.

Flips 49, 50, 51 and 54 also left the index at 3. The old bytes already
matched `01 02 03`, so the identical follow-up concealed the offset. All
four count as caught. The [diagnostic](../scorecard/can_evidence.py)
checks the wire and temporary writes against each saved follow-up.
Only the public register reads decide the CAN outcome.

[A standalone reproduction](can-finding.md), with no chip, firmware or
injector, bit-bangs frames straight onto the controller's RX pin and
shows the same offset. It also shows that a one-line patch to a copy of
`can_bsp.v` removes it. The defect was reported on the OpenCores tracker
in 2009 and 2013 and never fixed, so this is a rediscovery, not a first
report.

### UART and I2C delivered wrong or incomplete data without an error

Every UART data flip and every eligible data hold changed a byte silently.
[Hold 73](../scorecard/results/uart/hold-073.json) changed `c` to `g`.
Most start faults raised a frame error, but both the
[flip](../scorecard/results/uart/flip-150.json) and
[hold](../scorecard/results/uart/hold-150.json) on the last start bit
changed the final space from `20` to `90` without a warning.

The I2C slave has no error output. All 16 data flips changed the write,
including [flip 14](../scorecard/results/i2c/flip-014.json), which gave
`52 A5` instead of `5A A5`. A hold lasts 11 clocks and SCL rises after
seven. Where SDA changes four clocks into SCL high it can signal a new
START or STOP. All seven eligible first-byte holds lost the write. All six
second-byte holds delivered just `5A`, which counts as silently accepted.
For example, [hold 21](../scorecard/results/i2c/hold-021.json) raised SDA
at clock 664 with SCL high. The slave marked `5A` as the last byte at 670.
[Flipping R/W](../scorecard/results/i2c/flip-008.json) addressed the slave
but delivered no write bytes. The follow-up delivered both bytes.

### USB reported damaged requests even after writing bytes to EP0

The device withheld the handshake on all 96 caught flips. The 16 flips
in SYNC and PID gave no CRC or stuffing error. The other 80 raised CRC
errors. For [flip 49](../scorecard/results/usb/flip-049.json), the EP0
FIFO writes show a changed fifth byte, `06` instead of `00`. Status bit
0 was set and the device sent no ACK. The pre-registration scores that
as caught, even though the byte reached the FIFO.

The [first](../scorecard/results/usb/flip-096.json) and
[second](../scorecard/results/usb/flip-097.json) EOP flips inverted VO
but left both rails low. The [third](../scorecard/results/usb/flip-098.json)
changed the rails, yet the device still acknowledged the correct request.
Of the 77 caught holds, all lacked a handshake and 66 also reported
a CRC error. No flip or hold raised a bit-stuffing error.

### SBUS caught two second-stop flips through parity

For [flip 11](../scorecard/results/sbus/flip-011.json) sigrok decoded the
next byte as `C0` instead of `E0`. For [flip 71](../scorecard/results/sbus/flip-071.json)
it decoded `6E` instead of `37`. Both messages had a parity warning and
no frame warning. The outcome covers the entire message, so both count
as caught.

## Reproduce

With Python 3, audit the saved records, check CAN attribution and rebuild
the SVGs and summary table offline. From the repository root, use

```sh
cd scorecard
python verify.py --full
python can_evidence.py
python plot.py
```

To repeat the simulation, use the checked-in firmware images, the project's
[test dependencies](../test/requirements.txt), Icarus Verilog 13,
sigrok-cli 0.7.2 with libsigrokdecode 0.5.3 and the decoders pinned by
[test/extra_decoders.sh](../test/extra_decoders.sh). The versions the
recorded run used are in
[results/versions.json](../scorecard/results/versions.json); the runner
now writes that file, and `results/run.json` with the elapsed time and CPU
count, on every run. With that environment
active, run the following from the repository root in a fresh checkout.
The runner replaces matching JSON files. Use fewer workers on a smaller
machine, leaving two CPUs free.

```sh
cd scorecard
python run.py --receivers usb can i2c --jobs 16
python verify.py --receivers usb can i2c
python run.py --full --jobs 16 --receivers can uart i2c usb sbus
python verify.py --full
python can_evidence.py
python plot.py
```

The [record guide](../scorecard/README.md) explains signal packing,
register reads, timing and single-point reclassification.

## What this does not show

- These are digital faults on one pin in whole clock cycles. The model
  omits voltages, edge rates and noise.
- This is RTL simulation. The chip is designed for tapeout. These results
  do not measure physical hardware.
- The results cover each receiver at the specified settings. Another
  sample point, parity setting or filter could change its row.
- The USB receiver is patched, not the core as published: usbhostslave's
  device example set to connect at low speed, and one fix (it never
  toggled DATA0/DATA1 on IN packets), listed in
  [`test/usbhostslave/README.md`](../test/usbhostslave/README.md). The
  CAN, UART and I2C cores are unmodified.
- These frames and faults describe specific behaviour. They cannot rank
  the receivers in general.

## Deviation log

1. **2026-12-20, USB pin.** The pre-registration said "D+ only" on the
   assumption that the chip drives D+ directly. It drives VO (P2) and FSE0
   (P3) into a transceiver. Inject on VO with the on-chip injector and use
   the same transceiver as the CI bench. K counts VO register edges.
   A flip inverts VO for eight clocks and a hold delays a VO edge by five.
   Both rails invert except when FSE0 forces SE0, which masks VO.
   Sweep all 99 DATA0 bit times. Discard the phase A model that applied
   the pad difference to D+ after conversion. Its three sampled flips gave
   two catches and one no effect, and all three sampled holds were caught.
2. **2026-12-20, USB EOP.** Withdraw the phase A exception for position 96.
   FSE0 changes there but VO does not. Holds at 96 and 97 are both
   "no edge". VO changes at 98, so include that hold. All three positions
   still get flips and nulls.
3. **2026-12-20, I2C period.** The prescribed H of 4 gives
   a modal SCL period of 19 clocks. ACKs, waiting for a FIFO word, START
   and STOP have different durations. Use 19 for every flip and 11 for
   every hold. Locate each data or ACK drive seven clocks before the
   observed SCL rise, as the firmware schedules it. START and STOP use
   their SDA transitions. This fixes the meaning of one period in the
   nonuniform trace.
4. **2026-12-20, I2C read data.** The pre-registration left the read
   source unspecified. Phase A added flip 8 (R/W) to the smoke sample.
   With no data available, the slave stretched SCL indefinitely, the
   firmware reported `0 2 2` then `2 2 2` and the follow-up failed.
   Tie `s_axis_data_tvalid` high with a constant `00` byte. The rerun
   changed that one smoke outcome from receiver hung to missed. The
   slave was addressed, delivered no write bytes, and took the next
   write correctly. Firmware reports were `0 1 1` then `0 0 0`.
5. **2026-12-20, CAN attribution check.** Phase A read RMC and issued
   CMR.RRB for every entry. Now also read RMC after each release, require
   a decrement to zero and record the temporary byte writes and index.
   Flip 0, hold 0 and flip 34 still fail on the clean follow-up. No
   classification rule changed. UART and I2C collect transfers in each
   capture, SBUS decodes each capture separately and USB collects device
   events anew for each control transfer.
