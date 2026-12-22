# sigrok LIN decoder, standalone

Written for the review of scorecard round 2
([docs/review-scorecard2.md](../../../../docs/review-scorecard2.md)), to
check the scorecard's LIN flip 76 without the chip, firmware or injector.
`gen.py` builds LIN 2 frames from the specification (13-bit break, sync
0x55, protected identifier 0xA3 for identifier 0x23, data `11 22 33 44`,
enhanced checksum 0xB1, two stop bits a character, 19,200 baud) and writes
them as VCD files. `run.sh` decodes each with sigrok-cli and the installed
`uart` and `lin` decoders, as the scorecard stacks them, writes the
decoder output to `out/` with the tool versions, and exits non-zero if any
result differs from the expected one.

| Case | What the decoder reports |
|---|---|
| `clean` | the frame, checksum B1, no error |
| `extra_ff`: one more character, FF, after the checksum (flip 76) | five data bytes (`B1` as data), checksum FF, no error |
| `extra_00`: one more character, 00 | five data bytes, checksum 00, no error |
| `extra_fe`: one more character, FE | five data bytes, checksum FE, "Checksum invalid" |
| `inserted_ff`: FF inserted among the data bytes, checksum still B1 | five data bytes, no error |

The decoder has no frame length, so it takes the last character before two
idle character times as the checksum. For the five bytes `11 22 33 44 B1`
the LIN 2 checksum is 00, so `extra_00` is a valid frame of five data
bytes. FF and 00 are the same value in the ones' complement sum, so a check
that adds the checksum to the sum and expects FF, as the decoder does,
accepts FF too. Any receiver that infers the length from the line would do
the same. A node that knows the frame has four data bytes would stop at
B1.
