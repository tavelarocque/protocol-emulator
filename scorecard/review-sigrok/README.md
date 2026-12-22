# Reviewer's checks for the sigrok replay

Written for [the review](../../docs/review-scorecard-sigrok.md). None of this
imports `sigrok_replay.py`. Run from `scorecard/`.

- `recount.py`: recounts every table of `docs/scorecard-sigrok.md` from the
  saved sigrok-cli output, with its own class, region and group rules.
  `python3 review-sigrok/recount.py results-sigrok`. Output in
  `out/recount.txt`.
- `replay.py`: converts captures from `results/` and `results2/` with its own
  code, runs sigrok-cli with command lines typed from the pre-registration,
  and compares input SHA-256, exit codes, stderr and stdout with the records.
  `ALL=1 python3 review-sigrok/replay.py . TMPDIR` replays every capture.
  Output in `out/replay-all.txt`.
- `i2cslave_flip8_tb.v`: a standalone Icarus Verilog test of the i2cSlave
  core for flip 8. From `scorecard/review-sigrok/`:
  `iverilog -g2005 -I ../../test/third_party/i2cslave -o flip8.vvp i2cslave_flip8_tb.v ../../test/third_party/i2cslave/{i2cSlave,serialInterface,registerInterface}.v && vvp -n flip8.vvp`.
  Add `-DDEFINED_READ` for the control. Output in `out/`.
