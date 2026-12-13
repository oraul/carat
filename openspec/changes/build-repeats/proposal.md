# Proposal: build-repeats

## Why

The user asked on 2026-12-13 for a full analysis of the bottlenecks of the build ("Invoke a council to do a full analysis of bottlenecks and make a plan for improving the building issues that we have"), and a read-only council answered it at Spinel d6d4a5f0 on main 5acf28a4. Its finding: Spinel's whole-program analysis is 81 to 84 percent of a warm compile, single-threaded and cached nowhere between compiles, so a one-line edit of `test/runner/run_all.rb` pays about 92 s and every root has a floor of about 28 s; and carat runs that analysis far more often than needed. The proof of `tools/workflow.sh tdd` runs again a pair it already proved, one at a time; `make diagnose` analyzes every root again (about 270 s in verify) though its live legs are only unsupported constructs and unresolved calls; the 413 tests run in sequence on 4 cores; and `make generators-check` runs after the tests in the one job of CI. The user took the council's four recommended decisions ("Plan and run it now", "Approve all", "After root-cause, gated", "Yes, if measured"): this sprint (`docs/sprints/sprint.20261213T160208Z.md`) delivers five tasks in the user's order. It adds no editor behavior.

## What Changes

- The tdd proof is memoized under `build/workflow/memo/`, keyed by the commit, the normalized command, the sha256 of the installed `spinel`, and the pin, never stores a refusal, and runs at most 2 proofs at once (task 1).
- `make diagnose`'s live legs run inside the compiles that already run: `SPINEL_WARN_UNRESOLVED=1` in the development compile, `test-one`, `build`, and `gen-config`, and `diagnose` leaves `FAST_STAGES`, `CHECK_STAGES`, and the stages the workflow's verify runs, staying a target to run by hand (task 2).
- `tools/run_tests.sh` runs up to 4 tests at a time and prints the results in the original order (task 3).
- CI runs `make generators-check` as a second job beside `spin` (task 4).
- A guard against an analysis regression on a Spinel bump: a ratio bound in `tools/analysis_budget.sh`, more fields compared with main in `tools/metrics.sh`, a true analysis column and the peak memory in the baseline rows, and the Makefile comment's "about 14 s" corrected to the measured 28 s (task 5).

## Capabilities

None: no editor behavior changes (`skip_specs`).

## Out of scope

- Any Spinel change, the Spinel bump, and the root-cause study of the analysis (compile-root-cause, and the gated bump): the sprints after this one. This sprint only records figures at d6d4a5f0.
- A raised budget, a skipped or quarantined test, a lost assertion, CRuby, or an older pin: never.
- The typing sprints (rbs-tests, rbs-strict), which run beside this one and keep to their own paths.

## Documents

- docs/workflow.md: changes with task 1 (the memo, where it lives, the 2 proofs at once) and with task 2 (the stages verify runs).
- docs/conventions.md: changes with tasks 2, 3, and 4 (the new compile rule, the 4 tests at once, the two CI jobs).
- CLAUDE.md: unchanged, no target is added or removed and its command list stays as it is.
