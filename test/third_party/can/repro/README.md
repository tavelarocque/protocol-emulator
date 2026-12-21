# OpenCores CAN byte_cnt reproduction

A standalone testbench for the defect described in
[docs/can-finding.md](../../../../docs/can-finding.md). It uses no chip,
no firmware and no injector, only the vendored controller in `..` and
frames bit-banged from the CAN 2.0A specification.

- `tb_repro.v` is the testbench. `+abort=K` aborts the damaged frame in
  data byte K, and `+crc` makes the transmitter fall silent in the CRC
  sequence instead.
- `can_bsp_patched.v` is a copy of `../can_bsp.v` with line 1023 changed
  to also clear `byte_cnt` on `go_error_frame`. The vendored file is not
  modified.
- `run.sh` runs both versions, then the two patches proposed on the
  OpenCores tracker (issues #18 and #29) on temporary copies, and writes
  the logs and VCDs to `out/`, with the tool versions in
  `out/versions.json`. It then checks the logs and exits non-zero if any
  run printed `FAIL` or `TIMEOUT` or any result differs from the expected
  one.
- `decode.py` decodes `out/original.vcd` with sigrok's CAN decoder.
