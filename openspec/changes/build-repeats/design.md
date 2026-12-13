# Design

## Context

The sprint file `docs/sprints/sprint.20261213T160208Z.md` has five tasks, in the user's order: the tdd proof memoized (`tdd-proof-memo`), make diagnose's live legs folded into the compiles that already run (`diagnose-folded`), the tests run 4 at a time (`tests-four-at-once`), generators-check as a second CI job (`ci-generators-job`), and a guard against an analysis regression on a bump (`analysis-regression-guard`). One theme per task, in that order; a start applies one theme. Tasks 1 is in `tools/workflow_test.sh` (its groups run by default and are reached from `make tools-test`); tasks 2 to 5 are in `tools/build_repeats_test.sh`, one group per task line, which `tools/tools_test.sh` runs.

## Decisions

- The toolchain (the user's decision, not asked again): the change is developed and measured on the toolchain the worktree has, Spinel d6d4a5f0; every figure names its pin, and a wall-clock figure names the load of the machine beside it.
- Parallel with rbs-tests (`test/`, `bench/`, `bin/`) and, once it merges, rbs-strict (which also edits the Makefile and CI), by the user's decision of 2026-12-13 ("Plan and run it now"): this change keeps to `tools/`, the Makefile, `.github/workflows/ci.yml`, and the process docs, merges origin/main before the archive and again before the push whenever main moved, and resolves a conflict test first.
- The user approved the workflow and stage changes of this sprint ("Approve all"): `tools/workflow.sh`, the stage lists, the workflow's verify, and CI's jobs.
- The bounds of task 5 are only ever tightened; no budget is raised, no test is skipped or quarantined, no assertion is lost, and nothing runs on CRuby or an older pin.
- Work set aside goes in a temporary WIP commit, never a bare `git stash`, and scratch files stay outside the worktree.

## The memoized proof (task 1)

`tdd` runs three kinds of run through `runs_at`: the parent of a red commit (a command another task shares must pass there), the red commit (it must fail, and not only on a missing file), and the fix commit (it must pass). A kind whose outcome is the wanted one is a verdict worth keeping; any other outcome is a refusal of the task, which is never stored, so a flaky or fixed environment is always tried again.

- Where: `build/workflow/memo/`, one file a verdict, named by the sha256 of its key, which holds the key's four parts and the kind, one per line, so a person can read why a file exists.
- The key: the kind, the commit, the normalized command (`normal`, "./" dropped and spaces squeezed, so the command the task line names and the one a run sees agree), the sha256 of `tmp/.toolchain/bin/spinel` (`none` when it is absent), and the pin (`SPINEL_REF` of the environment, else the Makefile's). A new commit, another compiler, or another pin is another key, so a verdict never outlives what it measured.
- A hit skips the run and, for a red, the hollow check, which ran before the verdict was stored. The confirmed and refused lines are the same as before for the same tasks.
- At most 2 proofs at once: each task's proof is a background subshell, the oldest awaited when 2 run, so the lines are printed in the order of the tasks, and the confirmed ids are appended by the main process in that order. The red output of a task goes to `red-output.ID` under the state directory, since two proofs would clobber one file. A task refused at once (an open task, a task with no proof) drains the running proofs first, so no line comes out of order. The throwaway worktrees of the runs are named by their own temporary directory, so two runs never ask git for the same worktree name.
- All the subshells stay in the process group of the tdd run, which the workflow records and ends by its group, so a new start still ends every proof of the old run.

## Fold diagnose into the compiles (task 2)

`make diagnose` runs `spinel-doctor` on every root (`bin/carat.rb`, `bin/carat-gen-config.rb`, the test runner), which analyzes each root again for legs the compiles that already run cover. `dev_compile` (`make dev-build`, `make test-build`), `make test-one`, `make build`, and `make gen-config` now set `SPINEL_WARN_UNRESOLVED=1`; Spinel prints `spinel: FILE:LINE: warning: ...` for an unresolved call or constant and nothing else changes (stderr only, no code generated differently), and the guard of `tools/spinel_warnings.sh`, whose pattern fails any warning line, fails the compile on it. Each leg of diagnose, and where it is covered once diagnose is no stage:

- unsupported constructs: the compile of every root fails on one, in dev-build, test-build, build, and gen-config, which cover `bin/carat.rb`, the runner, every `bin/*.rb`, and `bin/carat-gen-config.rb`; nothing is lost.
- unresolved calls: the warning lines of `SPINEL_WARN_UNRESOLVED=1` in those same compiles, failed by the guard; a stub-spinel row (`unresolved-dev`, `unresolved-others`) shows each of the five targets failing on one and passing without.
- the build leg: the stages build the roots at `-O 0` (dev-build, test-build) and the release build (build); `make check` and the push skipped it already (`CHECK_SKIP`), so nothing changes.
- the inference leg: it reports at info severity and never fails; `make diagnose` run by hand and `make types` still print it.
- the advice leg: the boxing advice, also info severity and never failing; `make diagnose` by hand prints it.
- the behavior leg: always skipped, since it compares against a CRuby, which this project never runs.

The widened-slot counts diagnose printed ("544 widened slot(s) ... outside the scope: counted, not failed") are not checks of the stage either: the stages' compiles run with `--warn-widen` and the same scopes, through the same guard, so a slot inside the scope still fails the compile that finds it.

The stage lists lose `diagnose` (`FAST_STAGES`, `CHECK_STAGES`), `tools/workflow.sh stages` stops naming it for a code change, and `CHECK_SKIP` and the `DIAGNOSE_SKIP` assignments of `make check` and `make check-stage`, which only skipped legs of that stage, go; `make diagnose` and `make diagnose-one` stay with `DIAGNOSE_SKIP ?= behavior`, so run by hand they run every leg but the behavior one.

Seconds, at Spinel d6d4a5f0, the pin the worktree has:

- verify before: the diagnose stage of verify (the legs `CHECK_SKIP` left: unsupported constructs and unresolved calls, over the three roots) took 264 s (`make diagnose DIAGNOSE_SKIP=behavior,build,inference,advice`, 4m23.7s of wall time, three roots one after another, the council's figure was about 270 s), at d6d4a5f0.
- verify after: 0 s for that stage, which is gone; the compiles that carry its legs run as before, `SPINEL_WARN_UNRESOLVED=1` printing a line only for a call it cannot resolve, none on today's tree: `make dev-build` (46 s wall, analysis 27.9 s) and `make test-build` (236 s wall, analysis 96.4 s, a second compile after the `--strict-rbs` refusal included) passed with the variable set and printed no unresolved line, so the stage costs 0 s more at d6d4a5f0.
- load: 4 cores, load average 2.3 at the start of the diagnose run and 3.1 at its end, 3.0 to 4.0 during the two builds (other deliveries and a profiling study ran at low priority on the same machine), so these wall-clock figures are noisy by about 15 s.

## The tests 4 at a time (task 3)

`tools/run_tests.sh` ran each test in a process of its own, one after the other. It now runs `RUN_TESTS_JOBS` of them at once (default 4, the cores of the machine; `RUN_TESTS_JOBS=1` is the old sequence, and a count that is not a positive number is refused): `xargs -n 1 -P` starts a worker per test, which runs the runner on the test's name with its standard output and error merged into `build/test/NAME.out` and writes the exit status to `build/test/NAME.status`. Nothing is printed until every test has run; then one loop prints, for each test in the order of the arguments, the same `ok` line, or the same `FAIL` line with its `diff -u` against the snapshot, and the summary and the exit status are counted by that loop, so they are those of one job. A test is still compared with its snapshot byte for byte, and one without a snapshot still fails.

- order: the lines, the diffs, the summary line, and the exit status of a run of 4 jobs equal those of a run of 1 job whatever order the tests end in; the row `tests-order` runs a stub whose first test ends last (it waits for the test after it) and compares the two runs byte for byte, but for the file times a `diff -u` header prints, which no two runs print alike.
- the process: every test runs in a process of its own, as before, so a test's exit status, its output, and its snapshot are its own; the row `tests-four` shows 8 distinct processes for 8 tests and never more than 4 at once (2 with `RUN_TESTS_JOBS=2`).
- the shared directory: many tests make `build/test-files` by checking that it is absent and then making it, which two of 4 tests at once can both do on a fresh checkout (after `make clean`, in CI), the second making fail on an existing directory; `tools/run_tests.sh` makes it with `mkdir -p` once before the first test starts (the row `review-test-files-dir`, a finding of review round 1.1).
- make test-run before: 130 s (2m10s of wall time, `make test-run RUN_TESTS_JOBS=1`, 416 tests of 416 passed), at d6d4a5f0.
- make test-run after: 64 s (`make test-run`, 4 at once, the same 416 of 416 passed and the same lines), at d6d4a5f0, 66 s less; the tests are CPU-bound on 4 cores and the machine was not idle, so the gain is bounded by what the other work left.
- load: 4 cores, load average 2.3 at the start of the run of one job and 2.7 at its end, 2.7 at the start of the run of four and 2.6 at its end (other deliveries and a profiling study ran at low priority on the same machine), so these wall-clock figures are noisy by about 15 s; the gain is far outside that band.

## The second CI job (task 4)

`ci.yml` had one job, `spin`, the check branch protection requires, which ran the stages in sequence and `generators-check` last. It now has three jobs:

- jobs: `checks` (the steps `spin` had, but `generators-check`), `generators` (the same setup, the editor's build, and `make generators-check`), which run side by side, and `spin`, which joins them; the job names `checks` and `generators` are new, `spin` keeps the name the protection and `tools/ci_scope.sh` (its lookup of a head whose `spin` check passed) read.
- reports: `spin` has `needs` of both jobs (`needs: [checks, generators]`) and the condition `always()`, so it runs after both whatever they say: a job whose needs failed is skipped, and a skipped required check passes, so a plain `needs` alone would let a failing `generators` through. Its one step fails unless `needs.checks.result` and `needs.generators.result` are both `success`, so a failing or cancelled `generators` fails `spin` and the required check still includes the generators; when the scope skips the checks both jobs succeed with their steps skipped, and so does `spin`.
- the setup: `generators` has the checkout, the scope step (the base's `tools/ci_scope.sh`, the same decision as `checks`), the toolchain cache and its cold build without Ruby, and `make doctor`, which fails unless the `ruby` every target reaches is the refusing stub, as `checks` has them; the row `ci-job-setup` compares each step's text with `checks`'s.
- the editor: the copy `generators-check` makes runs the smoke test on `build/dev/carat`, and a job has none of another job's files, so `generators` runs `make dev-build` before it, which costs one analysis of the editor beside `checks`'s but takes nothing from the critical path, since the two run at once.
- the cache: `generators` restores the compile cache (`actions/cache/restore`, the same path, key, and fallback as `checks`) and never saves it, since the entry `checks` saves under that key holds the units of all three builds, and the editor's alone, saved first, would take the key from it.
- seconds: not measured here, since the second job exists only on a pull request and CI does not run in this worktree; the sequence it leaves was `make generators-check` after `make test-run` in one job, so a pull request's wall time falls by the shorter of the two jobs, about the generators' own compiles, and the figure belongs to the first CI run after the merge.

## The analysis regression guard (task 5)

At 5d4a2888 every pass that infers types cost about ten times more than at d6d4a5f0 with identical call counts, while `an_cls_facts` stayed flat, so the ratio of the analysis milliseconds to the `an_cls_facts` milliseconds, which a slower machine moves little (both are single-threaded work of the same compile), jumped fivefold. The guard is three parts:

- `tools/analysis_budget.sh`: with `MAX_RATIO` (and `MAX_RATIO_FOR`, `ROOT=BOUND` words for roots with a bound of their own) it fails a root whose ratio is over its bound, or whose report lacks the analysis or the `an_cls_facts` figure, and prints each root's ratio beside its rounds. The Makefile passes `ANALYSIS_RATIO` (4.4) and `ANALYSIS_RATIO_RUNNER` (6.2) in `make dev-build`, `make test-build`, and `make analysis-budget`.
- `tools/metrics.sh`: `total_rounds.R` (the rounds of the fixpoint and of the re-narrowing together), `settle_changed.R` (the slots `an_settle_seed_boxes` changed), and `write_calls.R` (the calls of `infer_write_types`), for R `carat` and `runner`, recorded by `make metrics` and compared with main's by `make metrics-compare` like the allocations: one that grew, or that was not measured, fails. A base measurement from before these names exists prints them as new and passes.
- `tools/build_baseline.sh`: a column `analysis` (the phase itself) beside `an_*`, which is the sum of the `an_` phases only and so leaves out `analysis_fixpoint` and `analysis_renarrow`, the passes that make most of the analysis (48,014 ms against 96,410 ms in the runner's report below), and a column `peak MB`, the high-water mark of the Spinel process (`VmHWM`, sampled every 0.2 s while it runs, `?` where there is no `/proc`).

The figures, from the real phase reports of `SP_TIMING=1` (the lines are in the row of `tools/build_repeats_test.sh`, `report`):

- d6d4a5f0, the runner: analysis 96,410 ms over `an_cls_facts` 16,303 ms, ratio 5.91 (`make test-build` of this worktree, 2026-12-13).
- d6d4a5f0, the editor: analysis 27,942 ms over `an_cls_facts` 6,889 ms, ratio 4.06 (`make dev-build` of this worktree, 2026-12-13).
- earlier d6d4a5f0 runs: the runner 5.50 (the bump delivery's `make test-build`, 2026-12-10), 5.84 (its `make analysis-budget`), and 4.80 (the rbs-tests delivery, 2026-12-13); the editor 3.94 (the bump delivery) and 4.19 (rbs-tests), so the ratio moves with the tree and the load by about a fifth.
- 5d4a2888, the runner: analysis 541,594 ms over `an_cls_facts` 19,182 ms, ratio 28.24 (the bump delivery's `make test-build`, 2026-12-11, on the tree of that day).
- 5d4a2888, the editor: analysis 78,483 ms over `an_cls_facts` 7,411 ms, ratio 10.59 (the same delivery's `make dev-build`).
- bounds: the runner's 6.2 stands over its figures at d6d4a5f0, 5.91 in `make test-build` and 6.07 in the cold compile of `make build-baseline` of this change (107,805 ms over 17,754 ms, on a machine busy with other work, the highest seen); the other roots' 4.4 is the highest figure of the editor, 4.19, and a twentieth more; both pass every d6d4a5f0 report above, and the 5d4a2888 reports fail them by 4.5 (runner) and 2.4 (editor) times.
- the sprint named 3.8: for the other roots, but the editor's own reports, 4.06 and 3.94 and 4.19, are over it, so a bound of 3.8 would fail `make dev-build` today at d6d4a5f0; it is set at 4.4, which passes them and still fails 5d4a2888's 10.59, and is to be tightened to the editor's figure once typing and the root-cause sprint move it.
- tightening: the bounds are only ever tightened, never raised: a bump that needs more fails and is fixed in carat's code or held back, and a Makefile change that raises `ANALYSIS_RATIO` or `ANALYSIS_RATIO_RUNNER` is a weaker gate and the user's decision.
- counts: the `metrics` fields on the real reports (carat, then runner): `write_calls` 14 and 26 at d6d4a5f0, 20 and 26 at 5d4a2888; `settle_changed` 0 and 1 at d6d4a5f0, 1 and 1 at 5d4a2888; `total_rounds` 8 and 6 at d6d4a5f0, 5 and 6 at 5d4a2888; so the comparison of 5d4a2888's editor with d6d4a5f0's fails on `write_calls.carat` (14 to 20) and `settle_changed.carat` (0 to 1), and the 5d4a2888 reports are of the bump delivery's own tree, older than this one, so these counts mark the pins' difference only together with the ratio.
- peak memory: `make build-baseline` at d6d4a5f0 (this worktree, 2026-12-13, with `--warn-widen`): the Spinel process of one test peaks at 685, 685, and 687 MB (cold, warm, and after the edit), and the runner's at 1,497, 1,498, and 1,491 MB, so a bump that doubles the memory shows in these rows beside the seconds; the same run's other columns: the runner's analysis 107,805, 93,711, and 99,903 ms (cold, warm, edit) over `an_cls_facts` 17,754, 15,932, and 17,920 ms (ratios 6.07, 5.88, 5.57), one test's 28,039, 29,191, and 32,948 ms over 7,003, 7,278, and 9,273 ms (4.00, 4.01, 3.55), all at d6d4a5f0.
- load: 4 cores, load average 3.4 when the baseline run of the peak memory started (other deliveries and a profiling study ran at low priority on the same machine); a ratio takes both of its figures from one compile, so the load moves both and the ratios above vary by about a fifth between runs rather than by the load of one.
