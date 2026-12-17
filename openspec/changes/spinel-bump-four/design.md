# Design

## Context

The plan (`plan.md`, sprint 20261217T162657Z) has five tasks: the pin and its fixes (task 1, gated), the notes and concurrency recheck (task 2), the workarounds the new pin no longer needs (task 3), the new Spinel support that makes carat's code simpler (task 4), and the slot where a ProgramJob and an AsyncTask meet (task 5, delivered right after the pin moves and before the make check of task 1). The recipe is the last bump's (`openspec/changes/archive/2026-12-16-spinel-bump-three`, merged as #427, which moved SPINEL_REF from d6d4a5f0 to 22c7b3d3). The change adds no editor behavior, so `.openspec.yaml` holds `skip_specs: true`.

## Decisions

- The themes run in the order of tasks.md: the gate and the pin (1), the slot of the ProgramJob and the AsyncTask (2), what else the pin breaks and its figures (3), the notes (4), the workarounds (5), the new support (6). A start applies one theme.
- SPINEL_REF stays at 22c7b3d3 until the gate (task 1.4) holds. The gate is measured with the pin's own toolchain (`make toolchain SPINEL_REF=...` in this worktree, whose `tmp/.toolchain` and `tmp/.spinel` are real directories of its own, so the shared toolchain of the main checkout is never written), the figures are recorded here with their pin. When it fails, SPINEL_REF stays, the regression goes to docs/deferred.md with its figures at both pins, the tasks are reported deferred, and the run stops to ask the user.
- The pin is the newest commit of Spinel's default branch when the delivery runs, confirmed with the remote listing and recorded in full (task 1.1); never 22c7b3d3, an older commit, or a fork.
- Tests of the toolchain and document tasks are groups of `tools/spinel_pin_test.sh`, each task its own group, so each fails before its change and passes after. `tools/tools_test.sh` rows that cite the pins move with them. Tasks on carat code use `make test-one` or the `make` target that compiles what fails, so no command repeats.
- Every failure, warning, or budget overrun the new Spinel brings is fixed in carat's code with a row that fails at the new pin first, never by pinning an older Spinel and never by raising a budget (ALLOC_BUDGET, SCENARIO_BUDGETS, ANALYSIS_ROUNDS, ANALYSIS_MS, ANALYSIS_RATIO, ANALYSIS_RATIO_RUNNER, the 600 s guard, the escape ratchet, the widen guard), skipping, disabling, or quarantining a test, declaring a slot untyped, or losing an assertion. The escape ratchet is only lowered.
- An upstream defect is recorded in docs/deferred.md or the Spinel notes only; nothing is sent to Spinel or its maintainers.
- Work set aside during this delivery uses a temporary WIP commit, never a bare `git stash`. Scratch trees and files live outside the worktree.

## Risks

- The gate judges the new pin: a verify step over 600 s, or an analysis ratio past its bound, fails it and stops the run.
- The new pin may widen slots the last one did not, as it does for the two Spill doubles below; each failure the first runs show is a task with its own red row, and a failure a later run shows is added by the update step.

## The pin

- Pinned: 26bc71e318914867f966ed1af0d9c94d7526c007 (Take chain on a local an empty literal and nil reach, 2026-12-17 14:08 UTC), found with git ls-remote on Spinel's default branch (master) at 16:37 UTC and again at 17:06 UTC, where it was the head both times; `make toolchain SPINEL_REF=...` of this worktree built it (12 minutes on four cores), and the gate below is measured at it. It is neither 22c7b3d3, the pin before it, nor an older commit, and it is no fork.
- The old pin is 22c7b31bb98d5a77fa637f91d336e591135688 (Merge PR #15663, 2026-12-16 09:30 UTC), whose toolchain is the shared one of the main checkout, read only.

## What the pin breaks in the compile of the tests

At 26bc71e318914867f966ed1af0d9c94d7526c007 (the pin), with the toolchain of this worktree, `make build` passes (1 widened slot made by Spinel and 114 declared untyped, against 115 at 22c7b3d3) and `make widen-origins` of bin/carat.rb prints no failing slot, but the compiles of the tests print three things the old pin did not:

- The reader `killed` of the two Spill doubles (test/plugins_program_task.rb:108, test/plugins_program_task_limit.rb:23), `attr_reader :killed #: Array[bool]` over an empty literal, "widened to untyped (boxed poly slow path)", the note chain `from [] is Array[untyped] -- born here: no untyped input`: the compile of shard 1 (the first) and of the whole runner (both) fail the widen guard, the compile of either test alone and of shard 4 pass. A reduced program of a base port, a double and a Spill that both keep an `Array[bool]` and a method that returns the Spill's list prints the same warning at 22c7b3d3 and at the pin ("the return of `ended` widened to untyped", chain untraced), and with an `Array[Integer]` it prints none, so the list of bools returned through a method of a class that a port slot holds is what widens. The first double's list is read through a reader named `reaped` (the compile of shard 1 and of the runner pass with it), and the second double keeps a count and the last flag as scalars (`ends`, `killed`) and `ended` answers a word, `killed`, `whole`, or `none`, which keeps both assertions and adds the case of a read that never ended; written out with a signature, the reader was a slot of its own that the ratchet counted (207 against 206 held), and the scalars lower the runner's untraced-whole by one (205). A rename of the second reader, a rename of its class, a seed `[false]` cleared, `Array.new(0, false)`, `push`, and `map` over a list of integers did not change the warning.
- The time setter `now=` of `Doubles::ManualAsync` (carat/doubles/manual_async.rb:36, an `attr_accessor`) is a never-bound parameter in the compiles of shards 1, 2, and 4, which never set it (the only caller is test/drivers_fiber_runner_names.rb, in shard 3): the method is compiled because another class holds the name `now=` (`BufferFeed`), and the escape ratchet's class never-bound, held at 0, fails it (task 1.3).
- The rows of tools/escape_budget.txt of the shards move with the pin (shard 4 holds 100 slots against 101), which the ratchet asks to lower (task 1.4).

## The escape rows at the pin

The counts of the slots of carat's own code that `--warn-widen` prints at 26bc71e318914867f966ed1af0d9c94d7526c007, the pin, per class the ratchet counts (tools/spinel_warnings.sh), for each root a check stage compiles through the guard, from `make dev-build`, `make test-build`, and `make analysis-budget` at the head after tasks 1.2 and 1.3, with the toolchain of this worktree. Three rows come down to the figure the pin measures and none goes up: bin/carat.rb untraced-whole 50 to 49, the test runner untraced-whole 206 to 205 (the second Spill double's `ended` is a word, not a list of bools), and shard 4 untraced-whole 101 to 99; every other row stands at its figure at 22c7b3d3. The rows of tools/escape_budget.txt equal these lines.

- bin/carat.rb untraced-whole 49
- bin/carat.rb untraced-pins 4
- bin/carat.rb untraced-skip 1
- bin/carat.rb untraced-other 0
- bin/carat.rb never-bound 0
- bin/carat.rb synth-return 0
- bin/carat.rb skip-return 0
- bin/carat.rb abstract-return 1
- bin/carat.rb representation 0
- test/runner/run_all.rb untraced-whole 205
- test/runner/run_all.rb untraced-pins 6
- test/runner/run_all.rb untraced-skip 1
- test/runner/run_all.rb untraced-other 0
- test/runner/run_all.rb never-bound 0
- test/runner/run_all.rb synth-return 0
- test/runner/run_all.rb skip-return 0
- test/runner/run_all.rb abstract-return 1
- test/runner/run_all.rb representation 0
- test/runner/shard_1.rb untraced-whole 94
- test/runner/shard_1.rb untraced-pins 4
- test/runner/shard_1.rb untraced-skip 1
- test/runner/shard_1.rb untraced-other 0
- test/runner/shard_1.rb never-bound 0
- test/runner/shard_1.rb synth-return 0
- test/runner/shard_1.rb skip-return 0
- test/runner/shard_1.rb abstract-return 1
- test/runner/shard_1.rb representation 0
- test/runner/shard_2.rb untraced-whole 99
- test/runner/shard_2.rb untraced-pins 4
- test/runner/shard_2.rb untraced-skip 1
- test/runner/shard_2.rb untraced-other 0
- test/runner/shard_2.rb never-bound 0
- test/runner/shard_2.rb synth-return 0
- test/runner/shard_2.rb skip-return 0
- test/runner/shard_2.rb abstract-return 1
- test/runner/shard_2.rb representation 0
- test/runner/shard_3.rb untraced-whole 108
- test/runner/shard_3.rb untraced-pins 5
- test/runner/shard_3.rb untraced-skip 1
- test/runner/shard_3.rb untraced-other 0
- test/runner/shard_3.rb never-bound 0
- test/runner/shard_3.rb synth-return 0
- test/runner/shard_3.rb skip-return 0
- test/runner/shard_3.rb abstract-return 1
- test/runner/shard_3.rb representation 0
- test/runner/shard_4.rb untraced-whole 99
- test/runner/shard_4.rb untraced-pins 5
- test/runner/shard_4.rb untraced-skip 1
- test/runner/shard_4.rb untraced-other 0
- test/runner/shard_4.rb never-bound 0
- test/runner/shard_4.rb synth-return 0
- test/runner/shard_4.rb skip-return 0
- test/runner/shard_4.rb abstract-return 1
- test/runner/shard_4.rb representation 0
