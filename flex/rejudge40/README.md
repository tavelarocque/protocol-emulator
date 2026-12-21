# 40 MHz census replay

The harness and evidence for [`REJUDGE40-RESULTS.md`](../REJUDGE40-RESULTS.md), under the rules in [`REJUDGE40.md`](../REJUDGE40.md). `$WORK` below and in the outputs stands for the work area the run used, which held copies of the frozen `flex/` folders, the two simulators and the decoders.

Run from the directory containing `harness`, `repo`, `bin`, `packaged`, `extra_decoders`, `decoders` and `decsrc`.

```sh
PYTHONDONTWRITEBYTECODE=1 python3 harness/rejudge40.py --root repo --out replay --jobs 10
```

Use a fresh output directory. The root can instead be a repository containing the same frozen flex tree. The harness reads the root and copies each test and kit into an isolated directory under the scratch area's tmp directory. It needs the sibling simulator and decoder directories even if the input root changes. No Git operation, network access, installation, assembly edit or change to the source tree is needed to replay. The script runs controls sequentially, stops on the first nonzero exit or missing ACCEPT PASS, generates all plans from [plans.json](plans.json), then runs independent cases concurrently. Each case runs Tier 1 and any eligible Tier 2 in separate temporary copies. The default worker count is six.

The staged run used `--control-only`, then `--plan-only`, then `--reuse-controls --jobs 10` in the same output directory. Use those switches only with the same frozen inputs. The default full command repeats both controls and tiers. The harness refuses to overwrite a differing decision record. Clock units in original_clock are Hz. Each run entry has its own seed, stdout last line, process status and log filename. For several seeds the overall last line and status represent the first failing run or the last pass. Paths in an individual verdict are relative to that hand-in's output directory. Each diff is against the frozen original and includes all path changes. A zero-byte diff means the files were identical.

## Replaying the ported self-tests

Use the repository root for this command. Set `WORK` to the original work area, including its unmodified `out/` directory with the original absolute paths in the diffs. Use a new output name on each run.

```sh
PYTHONDONTWRITEBYTECODE=1 "$REPO/.venv/bin/python3" flex/rejudge40/rejudge40.py \
  --work "$WORK" --root "$WORK/repo" --out "$WORK/replay-selftest" --compare --jobs 10
```

Here `REPO` is the checkout containing the Python 3.12.16 environment. Use `--selftest-only` in place of `--compare` to skip the hand-in runs. Both modes check the simulator hashes, plan hash and original judge and kit diffs. Neither reruns the old-clock controls. The default replay above retains its original behavior.

The comparison checks every seed's result, final line and exit status before starting the self-test batch. A difference stops the replay. The self-test batch uses fresh copies and applies the [fixture patches](selftest-ports/README.md) with `patch -p1` and zero fuzz. Any failed self-test produces a nonzero exit after the batch records [its results](out-selftest/comparison.json).

## Inputs and provenance

- CPython 3.12.16, sigrok-cli 0.7.2, libsigrokdecode 0.5.3, macOS arm64 ([versions.json](out/versions.json)). Round 1 and 2 controls use the default seed 1. Round 3 runs seeds 1 through 5. Self-tests use their own defaults.
- Rounds 1 and 2 use the supplied Mac rebuild from 771319c. Its hash begins 76253ff8 instead of the pre-registered Linux 82b00ea2. Round 3 uses the original 2897858c binary. Full hashes are in [simulators.json](out/simulators.json).
- [input-hashes.json](out/input-hashes.json) records the copied flex source inputs checked against the permitted worktree. [decoder-hashes.json](out/decoder-hashes.json) identifies Python sources and the downloaded archives.
- Round 2A used the fetch script's mapping on a copy of Homebrew's packaged decoders. The source archives in decsrc came from GitHub codeload at DreamSourceLab/DSView 2e9e2c8e726df4ef5687d39b83d4f797cc44b574 and sigrokproject/libsigrokdecode 71f451443029322d57376214c330b518efd84f88. The published [ports.diff](ports.diff), absent from the scratch input, was copied from the permitted worktree. All six file patches applied with patch -p1. No Git was used.
- The supplied worktree's extra decoder directory was copied locally. Python source for the used decoders was compared byte for byte against the pinned archives. SpaceWire uses sigrokproject/libsigrokdecode 04d7ea2c1f8a16b35461376c7b1eaa2d2719b202. DShot uses hyp0dermik-code/sigrok-decoder-dshot 7145f2aa1db97c84d49417507a69e40c491ca574. XY2-100, caliper, LFAST, SIPI and cJTAG use 71f45144 above. JTAG_DECODERS points to the packaged copy and CJTAG_DECODERS to the extra copy. Other packaged judges use sigrok's default search.
- ST7789's self-test is validate.py. The work-area prohibition on Git required replacing only its final Git diff command with a recursive directory diff against the pinned unported ST7789 source. The two files match. The change appears in each tier diff. The original replay left all other self-test scripts, generators and decoder implementations unchanged.

## Interpretation

The test programs often hard-code cycle quantities even for rates in Hz and specification limits in seconds. Changing only CLOCK_HZ can leave a stimulus at the wrong frequency or silently move a physical limit. The plans treat the clock as a unit conversion, including the cycle encodings, VCD timing and clock-grid origins described in each plan. This goes beyond a literal single-line clock edit in Tier 2. For maximum allowable deviations below one new cycle, only an exactly placed edge qualifies. Cycle-only bounds stay fixed. A timing window without a requested bitrate is checked in both tiers with no configuration change. These cases do not establish the old throughput. The scaled rates and required rates in the table are test targets, not claims about output following a failure.

The original replay exercised the unmodified waveform fixtures at 40 MHz. Their old cycle expectations contradicted physical limits, changed clock schedules or decoder rates, and only 3 of 38 self-test runs passed. The [fixture ports](selftest-ports/README.md), made under [a rule committed first](../REJUDGE40-SELFTEST.md), restate each fixture in time: [21 of 24 Tier 1 and 13 of 14 Tier 2 self-tests pass](out-selftest/README.md), and every hand-in verdict matches the original replay. Three Tier 1 failures are decoders that read only their protocol's own rates on a slowed wire; the fourth is a Tier 2 DShot judge stricter than its limit by floating-point rounding, which no hand-in verdict comes near. The self-test status is reported separately from the hidden judge's verdict. No judge or fixture was adjusted in response to a verdict.

If Tier 1 fails and Tier 2 passes, the pre-registration's definitions overlap. The `class` field in `results.json` gives precedence to the explicit Tier 1 failure rule. [`REJUDGE40-RESULTS.md`](../REJUDGE40-RESULTS.md) counts those two hand-ins (caliper and DMX512) as passes at the required rate and gives this reading beside it. Both outcomes are preserved so either count can be read directly.
