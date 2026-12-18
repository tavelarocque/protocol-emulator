# Classical CAN frame checker

Run from this directory with a 3.8 or newer interpreter. No extra packages are needed.

```sh
./can_check.py --bitrate 500000 capture.txt
./can_check.py --bitrate 500000 --sample-point 0.7 --json < capture.txt
./selftest.py
```

Give one change per line, with integer nanoseconds followed by a space or
comma and the new level. Use 0 for dominant and 1 for recessive. Times must
increase or stay equal. The last level at a given time wins. Blank lines and
text after `#` are ignored. Here is a short, incomplete capture.

```text
0 1       # idle
24000,0   # start
26000 1
30000     # capture ends here
```

The optional final timestamp alone is an exclusive end. A sample at or past
it is truncated. Without it, the last level holds through the frame.

The checker assumes idle before the first dominant level. Later starts need
11 recessive bit times, rounded to the nearest bit. The clock starts at SOF
and realigns the nearest bit boundary to falling edges after recessive
samples. The sample point defaults to 0.7 of a bit.

`decode(changes, bitrate, sample_point=0.7, end_ns=None)` takes time and level
pairs and returns the same list of records as `--json`. Unread fields are
null. Each error gives the field, estimated bit start in ns, and zero-based
`bit_index` and `wire_index` from SOF. Only the wire index counts stuff bits.
A bad stuff bit belongs to the preceding field and takes the next logical
index. Decoding that frame stops there. A CRC mismatch spans 15 logical bits
starting at the first CRC bit.

Only 11-bit data frames are checked. DLC 9 through 15 means eight bytes.
The checker requires dominant r0 and seven recessive EOF bits. Remote and
extended frames are unsupported. It does not model CAN FD, error or overload
frames, arbitration, electrical limits, or controller timing limits.

Exit 0 requires at least one decoded frame and allows only missing ACKs.
Other frame errors, unsupported frames, or no frames give 1. Bad input gives 2.
