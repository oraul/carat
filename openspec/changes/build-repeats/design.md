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

To be filled by the theme: the leg-by-leg coverage and the seconds of verify before and after, at d6d4a5f0.

## The tests 4 at a time (task 3)

To be filled by the theme: the seconds of `make test-run` before and after, at d6d4a5f0.

## The second CI job (task 4)

To be filled by the theme: how the second job reports to the required checks.

## The analysis regression guard (task 5)

To be filled by the theme: the figures each bound was set from.
