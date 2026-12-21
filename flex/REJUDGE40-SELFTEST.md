# Self-tests for the 40 MHz re-judge

This addendum to [the pre-registration](REJUDGE40.md) precedes the new runs.
Only temporary copies of the self-tests may change. The judge ports, rate
choices, configurations and census inputs are frozen.

For each fixture, recover physical time from the original 48 or 50 MHz
cycles, then express it in 25 ns ticks. Apply the tier's registered rate
to bit periods and bit-relative offsets first. Keep absolute times fixed.
This covers edge schedules, widths, limits, origins and VCD timestamps.
Keep cycle-only quantities fixed as in the judge plans.

Preserve each author's expected verdict and reason. For an inexact time,
use the nearest tick that keeps that intent, rounding into the allowed
interval for a valid boundary and strictly outside it for a violation.
Use cumulative edge times for fractional periods to avoid drift. List
inexact fixtures and rounding choices. Report any unrepresentable case
separately. Do not change an expectation to match a result.

Run the self-tests separately from the hand-in verdicts. Compare both tiers
with the original replay. Stop and report any judge that misclassifies a
ported fixture or changes a hand-in verdict. Do not revise a judge or a
count in response.
