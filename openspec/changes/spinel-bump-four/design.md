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

## The gate

The gate of the amendment of 2026-12-13 (task 1.5), measured at the commit 26bc71e318914867f966ed1af0d9c94d7526c007 (the pin of task 1.1), with the toolchain of this worktree (`make toolchain` at that commit, in `tmp/.toolchain` of the worktree alone), on four cores, in a scratch clone of the branch outside the worktree (the head after tasks 1.2 to 1.4, with SPINEL_REF moved to the pin in the clone's Makefile only, the toolchain and the Spinel checkout of the worktree linked read only), each step started cold, with an empty compile cache of its own. The base of the comparison is main (01d1f522) at 22c7b31bb98d5a77fa637f91d336e591135688, measured the same way in a second clone with the shared toolchain read only (dev-build 59 s, test-build 92 s, bench-budget 39 s, metrics 48 s there). No bound was raised: the ratios, ANALYSIS_ROUNDS, ANALYSIS_MS, the budgets, and the escape ratchet are as main has them.

- analysis-budget at 26bc71e318914867f966ed1af0d9c94d7526c007: passed, every root within 1 re-narrowing rounds: bin/carat.rb 23765.8 ms of analysis at 7 fixpoint rounds, ratio 4.16 over an_cls_facts 5719.5 ms (bound 4.4, the old pin's 3.99); the runner 77379.0 ms at 9 fixpoint rounds, ratio 5.47 over an_cls_facts 14154.0 ms (bound 6.2, the old pin's 4.95); the widened slots counted apart, not failed: 1 made by Spinel and 114 declared untyped for bin/carat.rb, 15 made by Spinel and 681 declared untyped for the runner
- metrics-compare at 26bc71e318914867f966ed1af0d9c94d7526c007: passed against main's measurement at 22c7b3d3, no allocation or analysis-round regression: rounds 1 and 1, total_rounds 8 and 10, settle_changed 0 and 0, write_calls 14 and 16, every allocs.* equal to main's (lh 21.0, ddp 55.7, finder 369.0, palette 209.5, grep 527.5), one warning that does not fail it, analysis_ms of the runner 65993.2 against 49271.4 (34 percent slower, above the 20 percent of TIME_TOLERANCE; carat 27947.1 against 23892.1)
- verify docs-lint at 26bc71e318914867f966ed1af0d9c94d7526c007: 3 s
- verify build at 26bc71e318914867f966ed1af0d9c94d7526c007: 101 s
- verify dev-build at 26bc71e318914867f966ed1af0d9c94d7526c007: 43 s
- verify test-build at 26bc71e318914867f966ed1af0d9c94d7526c007: 130 s
- verify test-run at 26bc71e318914867f966ed1af0d9c94d7526c007: 60 s
- verify bench-budget at 26bc71e318914867f966ed1af0d9c94d7526c007: 45 s
- verify metrics at 26bc71e318914867f966ed1af0d9c94d7526c007: 49 s
- verify tools-test at 26bc71e318914867f966ed1af0d9c94d7526c007: 474 s
- verify gates at 26bc71e318914867f966ed1af0d9c94d7526c007: 1 s
- verify generators-check at 26bc71e318914867f966ed1af0d9c94d7526c007: 163 s
- Verdict: the gate holds at 26bc71e318914867f966ed1af0d9c94d7526c007

What the steps showed besides their seconds: every step but tools-test passed (test-run 442 of 442; `make build` with the widen guard, no failed slot). tools-test ran 1553 rows with 7 failing, all of them rows of the tasks of this change that follow and none a regression of the gate: the five upstream probes whose Site lines the pin moved (task 4.5: upstream-sga, upstream-handed, upstream-miscompile, upstream-seeds, upstream-reachable), and the two by-name groups that read this design for the sections of tasks 4.4 and later (the concurrency facts at the pin) and the queue files, which stay red until those tasks write them. The runner's analysis time is the one figure that grew (65993.2 ms against 49271.4 in the metrics, 77379.0 ms in the budget run, whose figure at 22c7b3d3 was 77896.7 ms in the last bump), within the ratio bound over an_cls_facts, so the gate holds; the compile times are recorded by task 3.1 and 3.2.

The newest commit of Spinel's default branch may have moved while the gate ran, as it does every hour; a gate is measured at the commit it pins, so the pin of this change is the commit measured (task 1.1), and a later commit is a later bump.

## The header at the pin

At 26bc71e318914867f966ed1af0d9c94d7526c007, `git diff 22c7b3d3 26bc71e3` of Spinel's checkout shows no change in tools/gen_respond_to_tables.rb and tools/builtin_row_gen.rb, the two files of Spinel's own generator, while lib/sp_poly_cold.c, lib/spinel_rt.h, and src/builtin_ops.c changed. `make spinel-header` with the toolchain of this worktree compiled the ported generator and wrote tools/spinel/spinel_rt_responds_generated.h with no diff, and the header group of tools/spinel_pin_test.sh finds every array lib/sp_poly_cold.c reads in it, so no port was due: the comment of the ported generator says so, and the group now reads the claim from the checkout too when it holds the old pin.

## The slot of a ProgramJob and an AsyncTask

What the user saw building carat with a Spinel newer than 22c7b3d3: a slot widened to untyped, "where the slot was Carat::UseCases::ProgramJob (two kinds meet: untyped)" against `::AsyncTask`. ProgramJob (carat/use_cases/plugins/program_job.rb:22) is a subclass of Domain::AsyncTask (carat/domain/async_task.rb:17), and the places where the two kinds could meet in one slot are the private `submit` of CommandContainers (carat/adapters/command_containers.rb:54, `#: (Domain::AsyncTask) -> Integer`, handed a ProgramJob by `logs` and `act`), the two calls of GitRequests (carat/use_cases/plugins/git_requests.rb:83 and :103, a ProgramJob handed to `@tasks.submit`), and `AsyncPort#submit` (carat/ports/async_port.rb:24) with its two overrides (carat/drivers/fiber_runner.rb:81, carat/doubles/manual_async.rb:58).

- Pin: 26bc71e318914867f966ed1af0d9c94d7526c007
- Not widened: at 26bc71e3, the pin, make widen-origins prints no "two kinds meet" line, for a ProgramJob and an AsyncTask or for any other pair, on bin/carat.rb (1 widened slot made by Spinel and 114 declared untyped: counted apart, not failed), on the test runner (15 made by Spinel and 681 declared untyped), on test/drivers_program_job.rb (2 and 16), and on test/plugins_tasks_crash.rb (2 and 114); make build passes with no failed slot (exit 0, the widen guard of tools/spinel_warnings.sh as it stands); no log of build/widen holds the word `meet`, and none holds a slot of the class ProgramJob, so there is no slot to type, and no row can fail first on it at this pin.
- Printed: the only slots that name the base task at the pin are the declared-untyped returns of the abstract base, untraced, which the escape ratchet counts and the widen guard does not fail: carat/domain/async_task.rb:26:7 the return of `apply`, carat/domain/async_task.rb:34:7 the return of `abandon`, then carat/ports/async_port.rb:33:7 `cancel`, :42:7 `running`, :48:7 `pass`, :92:7 `sleep`, each "widened to untyped (boxed poly slow path)" with the note "untraced: no record of what widened it"; none of them is a parameter or an instance variable that holds a ProgramJob.
- What the fix would be: none at this pin. The slot the user saw came from a Spinel between 22c7b3d3 and a later head than the pin, which the user's screen does not name; the head of Spinel's default branch moved to 266b1aec at 18:49 UTC (git ls-remote), after the pin was measured, and a later commit is a later bump (the gate above is measured at the pin). A change that would widen it again is caught by the widen guard of make build, which stays as it is; the slot is not declared untyped, the guard is neither loosened, scoped nor skipped, and no older Spinel is pinned.

## The build-time baseline

The baseline of the build-time sprint (task 3.2), taken with `make build-baseline` (tools/build_baseline.sh) once per pin, from the head after task 3.1 in a scratch clone outside the worktree (the same tree for both pins, whose copy is made under build/baseline of the clone), on four cores with nothing else running (the pins one after the other, the two test-build and diagnose measurements of task 3.1 before them), the test `test/editor_motions.rb` and the runner `test/runner/run_all.rb`, each cold (an empty cache directory of its own), warm (the same directory again), and after a one-line edit of carat/domain/buffer.rb, with `-O 0 --incremental --warn-widen --strict-rbs` as make test-one and make test-build compile. The old pin's toolchain was the shared one of the main checkout (read only, through PREFIX) and the new pin's is this worktree's. The columns are wall seconds, then the milliseconds of Spinel's phases (frontend, the sum of the an_ phases, the analysis phase itself, an_cls_facts, an_fixpoint, codegen_program, cc_compile), the bytes of the C, the slots `--warn-widen` printed (made by Spinel and declared untyped together), and the peak memory of the compile in megabytes. The compile column reads `test` where the tool prints `one test`. At 26bc71e318914867f966ed1af0d9c94d7526c007 the C of the test is 0.3 MB larger (16.9 against 16.6 MB) and the runner's 0.9 MB larger (67.7 against 66.8 MB), the slots widened stay at 117 for the test and 696 for the runner (15 made by Spinel and 681 declared untyped), the test's wall seconds stay at 38 cold and 33 against 30 warm, and the runner's analysis phase is 20 percent longer (88.9 against 74.1 s cold, 83.1 against 75.0 s warm) and its wall 128 against 112 s cold and 102 against 92 s warm, the analysis phases growing in an_cls_facts (16.7 against 14.3 s) and an_fixpoint (39.4 against 33.3 s); the peak memory grows by 1 to 2 percent. The runner's cold wall of the baseline (one compile of the whole runner) is not the 102 s of make test-build (four shards side by side, whose analysis of a shard grew 8 percent, task 3.1), and the gate's 34 percent of analysis_ms in the metrics is the same growth of the whole-runner analysis measured once more (65.9 against 49.3 s there); the ratios of the budget over an_cls_facts stay inside their bounds (task 1.5).

| pin | compile | cache | wall s | frontend | an_* | analysis | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened | peak MB |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 22c7b3d3 | test | cold | 38 | 339 | 16260 | 27598 | 7214 | 11523 | 29442 | 5904 | 16562018 | 117 | 660 |
| 22c7b3d3 | test | warm | 30 | 356 | 17049 | 26300 | 7099 | 9506 | 28452 | 0 | 16562018 | 117 | 660 |
| 22c7b3d3 | test | edit | 31 | 331 | 16614 | 26020 | 6902 | 9541 | 28013 | 589 | 16562019 | 117 | 653 |
| 22c7b3d3 | runner | cold | 112 | 718 | 41614 | 74058 | 14252 | 33306 | 84137 | 20098 | 66821098 | 696 | 1529 |
| 22c7b3d3 | runner | warm | 92 | 734 | 42006 | 74980 | 14525 | 33803 | 84258 | 0 | 66821098 | 696 | 1529 |
| 22c7b3d3 | runner | edit | 102 | 876 | 47504 | 83965 | 15268 | 37192 | 93922 | 441 | 66821099 | 696 | 1530 |
| 26bc71e3 | test | cold | 38 | 322 | 16827 | 27546 | 6584 | 10855 | 29720 | 6475 | 16868561 | 117 | 662 |
| 26bc71e3 | test | warm | 33 | 342 | 18288 | 29143 | 7912 | 11100 | 31286 | 0 | 16868561 | 117 | 662 |
| 26bc71e3 | test | edit | 33 | 353 | 17992 | 28288 | 7125 | 10534 | 30168 | 591 | 16868562 | 117 | 664 |
| 26bc71e3 | runner | cold | 128 | 799 | 50297 | 88946 | 16690 | 39382 | 99241 | 20675 | 67681673 | 696 | 1548 |
| 26bc71e3 | runner | warm | 102 | 727 | 46998 | 83124 | 16443 | 36705 | 93729 | 0 | 67681673 | 696 | 1549 |
| 26bc71e3 | runner | edit | 102 | 798 | 45931 | 83277 | 16350 | 38158 | 93432 | 426 | 67681674 | 696 | 1563 |

## The dated facts at the pin

Each dated fact of docs/spinel-notes.md, rerun at 26bc71e318914867f966ed1af0d9c94d7526c007 (the pin) with a reduced probe compiled by the toolchain of this worktree (`spinel PROBE.rb -o PROBE`, then run), from a scratch directory outside the worktree; the probes of the notes that name a probe were the notes' own shapes, written again, and what each printed is below. Every fact holds as it did at 22c7b3d3, so no note changed in its sense: each says it was rechecked at 26bc71e3 beside the pins before it.

- open3: holds; a probe that requires `open3` and calls `Open3.capture2("echo", "hi")` compiled and printed `hi` and 0, and `spinel-doctor` on it printed `tmpdir.rb:84: warning: unresolved call 'delete' on int receiver`, the warning of 22c7b3d3 and d6d4a5f0, so `lint` keeps refusing the three requires.
- Symbol#to_s: holds; a probe printed `false` for `:abc.to_s.equal?(:abc.to_s)` and `true` for the same of `name`.
- String#inspect: holds; a probe printed `"a\xFFb"` for the `inspect` and for the `dump` of `"a\xffb"`.
- Process.wait: holds; a probe that spawns `sh -c "exit 3"` inside a `Fiber` and calls `Process.wait` printed 3.
- private_constant: holds; a probe printed -1, the value of its rescue, for the read of `Owner::NAME` from another class (a `NameError` raised) and 7 for `Owner.own`, the same as the toolchain of 22c7b3d3 printed for the same probe.
- File.file?: holds as the note says since 22c7b3d3; a probe printed `true` for `File.file?` of a FIFO, `false` for `File.stat(path).file?`, and `link` for `File.ftype` of a link, a plain `File.open` of the FIFO beside a thread that wrote after a second waited 1.0 s, a `File.open` with `File::NONBLOCK` and `IO.sysopen` with it answered at once (0.0 s), `File#stat` of a file opened by path printed a size of 4 after its path was replaced by a file of 2 bytes (the opened file's), and the `size` of a file opened by path printed 2 after the path was replaced by a file of 3 bytes.
- encodings: holds; a probe printed `ArgumentError` for `downcase`, `upcase`, `capitalize`, `split`, `scan`, and `=~` on `"caf\xE9.md"`, 7 for its `length`, 4 for `index(".")` and `rindex(".")`, 1 for `"\xE3\x81ab".index("a")`, `IndexError` for `"é abc".byteindex("a", 1)` and `byterindex`, and 3 from offset 0.
- sockets: holds; `make test-one T=test/drivers_socket_probe.rb` printed `ok   drivers_socket_probe.rb` and `1/1 passed`, from the test compiled at the pin with 1 widened slot made by Spinel and 8 declared untyped, counted apart, and no warning.
- threads: holds; a probe of `Ractor.new { 1 }` compiled and printed `NameError` when it ran, `src/builtin_names.c` of the checkout holds the name only in its table of builtin names (and `src/analyze.c`, `src/analyze_cls.c`, and `src/codegen_call.c` in lists of class names), and `docs/limitations.md` still describes the M:N runtime with work stealing, a monitor thread's preemption, a global heap lock for every allocation, and `Fiber.scheduler` always nil.
- dropped-methods: holds; a probe of a module with a called and a never-called signed class method and a `public_class_method` line, compiled with `-c --warn-widen --strict-rbs`, printed no warning (`Wrote dropped.c` alone).

## The open notes at the pin

Each open note of docs/spinel-notes.md, judged at 26bc71e318914867f966ed1af0d9c94d7526c007 (the pin) with a reduced probe compiled by the toolchain of this worktree, from a scratch directory outside the worktree; the three that need carat's own code were judged in a scratch worktree outside this one, compiled through `make` with this worktree's toolchain. The verdict leads each line, and the notes carry the same figures. One pitfall is gone (the `when CONST` folded to false, whose workaround task 5.1 judges and removes), the closed investigations stay closed, and the others are still open as far as a probe can tell. The toolchain of 22c7b3d3 (the shared one, read only) ran the same probes where a figure of that pin is cited.

- nullable-local: gone as it was at 22c7b3d3; a probe of a nullable `Data` local, nil-checked, its members read into a new `Data`, printed no warning with `--warn-widen --strict-rbs` and the right answers (9 and 0); `Position.sure` is already removed, so no workaround is left for task 5.
- line-slice: still open; a probe of a loop of one-character slices printed 11 ms over 10,000 `é` and 176 ms over 40,000, against 0 ms for ASCII lines (the toolchain of 22c7b3d3 printed 11 ms and 155 ms for the same probe, the note's earlier figures 10 ms and 160 ms).
- destructured: still open as far as a probe can tell; a probe of five values of five classes destructured twenty times in one method, one assigned through an attribute chain, printed 1340, the right sum, as at 22c7b3d3 (its helper's return widened to untyped in both, a warning of the probe's mixed array, not a wrong answer).
- string-returns: still open as far as a probe can tell; a probe of the four reduced shapes printed `beta`, `z`, `he`, `true`, and `false`, each right.
- empty-array: still open as far as a probe can tell; a probe of a fill of an empty literal passed as a local, an instance variable, a record member, and a method-level local printed 2 for each, so the appends were kept.
- slab: still open; `lib/sp_slab.c` of the checkout releases with `MADV_DONTNEED` at line 492 and marks arenas `MADV_HUGEPAGE` at lines 512 to 520, the variable `SPINEL_SLAB_HUGE` read at line 519.
- versioned-entries: still open as far as a probe can tell; a probe of a raising base `Host#stat` and a subclass defining `stat` twice, called from a method taking the base, printed 4 and `raise`, right.
- when-const: gone; a probe of `Carat::Domain::Mode` (`VISUAL` and `VISUAL_LINE` Symbols) beside `Carat::Domain::Highlight` (`VISUAL` an Integer), a `case` on a Symbol, printed `charwise`, `linewise`, and `charwise` for the qualified form at the pin, where the toolchain of 22c7b3d3 printed `none`, `linewise`, and `none`; a scratch copy with `Mode.visual_kind` as a `case` passes `test/domain_selection.rb` in the four shards of `make test-build` and in `make test-run`; the workaround is the `==` chain of `Mode.visual_kind` (task 5.1).
- plugin-link: closed; `test/use_cases_plugins.rb` compiled alone in 29 s of wall time (18.9 s of analysis) with `--warn-widen --strict-rbs`, printed no warning about `Host#read_buffer`, and the gate's `make test-build` compiled the runner that holds it in 130 s.
- comparable: still open as an unreproduced refusal; line 134 of `builtins/comparable.rb` of the checkout is `v.class.name`, and a probe of a Comparable class compiled with and without `-c`, `--warn-widen`, `--strict-rbs`, and `SPINEL_WARN_UNRESOLVED=1` printed no refusal and ran.
- desugar: closed; `an_desugar_register` of the program that requires the version, the plugin API, and the domain layer printed 369.7 ms (0.4 s), and 970.5 ms for `bin/carat.rb`, against 0.3 s and 1.3 s at 22c7b3d3.
- runner-links: closed; the gate of this change measured `make test-build` linking the four shards (130 s) and `make test-run` passing 442 of 442 at the pin.
- unreferenced-class: still open; a scratch copy with `PluginTasks#hold_job` named `hold` again compiled `test/editor_buffers.rb`, `test/editor_key_hints.rb`, and `test/editor_motions.rb` alone with `--strict-rbs: inline RBS annotation contradicted: parameter task of submit is declared AsyncTask ... but this call passes PluginTask` at carat/use_cases/plugins/plugin_tasks.rb:47 in each, so `hold_job` stays (task 5.1).
- boxed-array: still open; a reduced class with an `Array[Base]` ivar and two subclasses printed the boxed-array warning for `@all[k] = @all[i]` and none for `@all[k] = at(i)`, both printing 2, as with the toolchain of 22c7b3d3, so `FakeContainers#keep` keeps its form (task 5.1).
- listing: gone as a widening, as at 22c7b3d3; a scratch copy with `ListTree#listing` reverted to a local assigned the answer inside a `begin` measured, in `make analysis-budget`, 1 re-narrowing round at `bin/carat.rb` (ratio 3.77, bound 4.4) and at the runner (5.45, bound 6.2), the rounds of the rescue form (4.16 and 5.47 in the gate), which stays as the shorter form (task 5.1).
- submit-cast: gone as it was at 22c7b3d3; the compiles of `test/editor_key_hints.rb`, `test/editor_motions.rb`, `test/editor_buffers.rb`, `test/adapters_idle_tasks.rb`, and `test/use_cases_plugins.rb` alone printed no refusal and passed, the callers of `PluginTasks` and `GitRequests` passing their own task to the port; the four private submits of the base that remain are task 5.1's to judge.

## The concurrency facts at the pin

The concurrency facts of docs/architecture.md (the Non-goals line of the Principles, the Spinel rules, the Concurrency section, and the Decisions row), confirmed against the sources of the checkout at 26bc71e318914867f966ed1af0d9c94d7526c007 (the pin) before the four lines that named 22c7b3d3 moved to 26bc71e3; every fact holds, so no task stops. Each line names the source it was read in.

- ractor: holds; no file of `lib/` of the checkout runs a Ractor (the name is in the generated table of method names `lib/spinel_rt_responds_generated.h` and the stub `rb_ext_ractor_safe` of `lib/sp_cext_bridge.c`), `src/builtin_names.c` holds the name in its table of builtin names, `src/analyze.c`, `src/analyze_cls.c`, and `src/codegen_call.c` hold it in lists of class names, and `docs/limitations.md` names no Ractor runtime; a probe of `Ractor.new { 1 }` compiled and printed `NameError` when it ran, so the lines that say Ractor has no runtime in Spinel stay.
- fiber-scheduler: holds; the row "A fiber scheduler (`Fiber.set_scheduler`, `Fiber.schedule`, the `Fiber::Scheduler` hooks)" of `docs/limitations.md` says it is not supported and that `Fiber.scheduler` and `Fiber.current_scheduler` are always nil, with blocking IO, `sleep`, and the thread primitives parking the green thread on Spinel's own scheduler, so the fiber runner of the async port stays carat's own.
- threads: holds; the row "`Thread` real parallelism" of `docs/limitations.md` says a true M:N runtime with no GVL, N OS workers over a stop-the-world GC, per-worker run queues with work stealing, and a monitor thread that preempts a CPU-bound thread (about a 10 ms quantum, `SIGURG`), and `docs/thread.md` says individual operations are not made atomic by a global lock, so shared state goes through a `Mutex` or a `Queue`; the same row says every allocation still crosses one global heap lock, which is not an interpreter lock.
- scheduler-aware-io: holds; the row "`Thread` real parallelism" of `docs/limitations.md` says `Kernel#sleep` and blocking I/O are scheduler-aware, a sleeping or I/O-blocked thread freeing its OS worker, which the Concurrency section's "sleep and blocking IO" states.

## Workaround judgments

Each workaround the notes of `docs/spinel-notes.md` name, judged at 26bc71e318914867f966ed1af0d9c94d7526c007 (the pin) by a reduced probe compiled with `spinel --warn-widen --strict-rbs PROBE.rb -o PROBE` from the toolchain of this worktree and run, from a scratch directory outside the worktree, or by the revert or the removal itself compiled through `make` (the widen guard, `--strict-rbs`, and `make diagnose` on); removed or kept, with what the probe printed. Six workarounds are removed (tasks 5.2, 5.3, 5.4, 5.5, 5.6, and 5.9; `Position.sure`, `CompletionPort`, and the callers' submit of `PluginTasks` and `GitRequests` were removed at 22c7b3d3 and stay gone), the others stay, and the notes carry the same verdicts. The removals keep every answer, so no row can fail first on the behavior: each red commit is a row that asks for the form the removal leaves, as `private_method_defined?` rows did at 22c7b3d3, or the group `when-const` for the `case` form; no removal widens a slot the widen guard fails on (`make build` printed 1 widened slot made by Spinel and 114 declared untyped, as at the pin), declares a slot untyped, or raises a budget.

- `Mode.visual_kind` (the `==` chain in place of `case mode when VISUAL`): removed at 26bc71e3, task 5.2, for the note on `when CONST`. The probe: a `Mode` module with `VISUAL` and `VISUAL_LINE` Symbols and a `case` on a Symbol, beside a `Highlight` module with `VISUAL` an Integer, printed `charwise`, `linewise`, and `charwise` at the pin, where the toolchain of 22c7b3d3 printed `none`, `linewise`, and `none`; `Mode.visual_kind` as a `case` passes `make test-one T=test/domain_selection.rb`. The red commit is the group `when-const`, which reads the `case` form, the note as a fact, and the backlog entry of the versioned entries alone.
- `KeyNotation` (the `when Key::` branches of `special_name`): kept at 26bc71e3 as the case form, no guard was ever needed. The probe: the reduced `when Key::CR` and `when Key::INSERT` beside a Symbol `Mode::INSERT` printed `<CR>`, `<Insert>`, `?`, and `insert`, as at 22c7b3d3.
- `Config#merge_runs` (fills the caller's array in place): kept at 26bc71e3 as it was, the empty-array note holding. The probe of task 4.2 (a fill of an empty literal passed as a local, an instance variable, a record member, and a method-level local) printed 2 for each, and `make test-one T=test/domain_rc_parser.rb` passes at the pin.
- `HandleKey` (the empty queue the timeout hands to `dispatch`): kept at 26bc71e3 as it was, on the same probe, and `make test-one T=test/editor_key_queue.rb` passes at the pin.
- `Utf8.boundary` (the guard before an offset `byteindex` or `byterindex`): kept at 26bc71e3. The probe of task 4.1: `"é abc".byteindex("a", 1)` raised `IndexError` and `byterindex` too, and from offset 0 printed 3.
- `public_class_method` (the lines of `Utf8` and `TerminalBackground`): removed at 22c7b3d3 and refused by lint, still so at 26bc71e3. The probe of task 4.1: a module of a called and a never-called signed class method and a `public_class_method` line, compiled with `-c --warn-widen --strict-rbs`, printed no warning.
- `Position.sure` (the never-nil helper for a nullable local): removed at 22c7b3d3, the pitfall still gone at 26bc71e3. The probe of task 4.2: a nullable `Data` local, nil-checked, its members read into a new `Data`, printed no warning and the right answers (9 and 0), and lint refuses a call of it.
- `super()` (the records `Buffer`, `PluginEntry`, `Registers`, and `Keymap` call it empty and store each member through its writer): kept at 26bc71e3. The probe: a reduced struct pinning a `Hash[String, Integer]` and an `Array[String]` in the ivar declarations, whose `super(a: a, b: {}, c: [])` failed the C compile (`sp_StrIntHash *` from `sp_StrPolyHash *`, `sp_StrArray *` from `sp_IntArray *`), while `super(a: a)` with `self.b = {}` and `self.c = []` ran and printed 4, 1, 1, as at 22c7b3d3.
- `SPINEL_SLAB_HUGE` (the slab note): kept at 26bc71e3. The probe of task 4.2: `lib/sp_slab.c` of the checkout still releases chunks with `MADV_DONTNEED` (line 492) and marks arenas `MADV_HUGEPAGE` (lines 512 to 520, the variable read at line 519) unless `SPINEL_SLAB_HUGE` is 0.
- `Utf8.lower` (the recase over ASCII letters for text with an illegal byte): kept at 26bc71e3. The probe of task 4.1: `downcase`, `upcase`, `capitalize`, `split`, `scan`, and `=~` on `"caf\xE9.md"` raised `ArgumentError`.
- `Explorer::Tree#lower` (the tree's own lower of a name): kept at 26bc71e3, for the same fact and the same probe as `Utf8.lower`, the tree's names being any bytes of a directory.
- `CompletionPort` (the base answered a fresh request nobody fills): removed at 22c7b3d3, still so at 26bc71e3, the base raising as its siblings. The probe of task 4.2: the gate's `make dev-build`, `make diagnose`, and `make test-build` ran clean at the pin with the raising base.
- `AsyncPort#submit` (the private `submit_job` of `PluginTasks` and `GitRequests` that cast the task to the base): removed at 22c7b3d3, still gone at 26bc71e3. The probe of task 4.2: the compiles of `test/editor_key_hints.rb`, `test/editor_motions.rb`, `test/editor_buffers.rb`, `test/adapters_idle_tasks.rb`, and `test/use_cases_plugins.rb` alone printed no refusal and passed.
- `CommandContainers#submit` (a private submit signed with the base `Domain::AsyncTask` that handed a listing or a program job to the port): removed at 26bc71e3, task 5.3. The probe: `make test-one T=test/adapters_command_containers.rb` compiled with the call of the port itself in `list`, `logs`, and `act` printed 0 widened slots made by Spinel and no refusal, and the row `private_method_defined?(:submit)` failed before the removal and passes after.
- `FakeContainers#submit` (the same cast for the double's call): removed at 26bc71e3, task 5.4. The probe: `make test-one T=test/doubles_fake_containers.rb` printed no refusal and passed with its own `FakeContainerCall` handed to the port.
- `InputController#submit` (the same cast for the idle task): removed at 26bc71e3, task 5.5. The probe: `make test-one T=test/adapters_input_controller_background.rb` printed no refusal and passed, 1 widened slot made by Spinel, the one of `bin/carat.rb`.
- `ReadingRebuild#submit` (the same cast for the reading task): removed at 26bc71e3, task 5.6. The probe: `make test-one T=test/drivers_reading_rebuild.rb` printed 2 widened slots made by Spinel, as with the cast (a checkout of the cast printed the same 2), and no refusal.
- `ListTree#listing` (the port's answer as the method's value, the empty list built in the rescue): kept at 26bc71e3 as the shorter form. The probe of task 4.2: the revert to a local assigned the answer inside a `begin` measured 1 re-narrowing round at `bin/carat.rb` (ratio 3.77, bound 4.4) and at the runner (5.45, bound 6.2), the rounds of the rescue form (4.16 and 5.47 in the gate), so the widening is gone and the rescue form stays only as the shorter one.
- `ListTree#walk` and `ListTree#visit` (fill the caller's array in place): removed at 22c7b3d3, still so at 26bc71e3, on the empty-array probe that printed 2 above.
- `SmokeEditorTest.plain_run` (a one-shot command through `Process.spawn` and `IO.pipe`, never `open3`): kept at 26bc71e3. The probe of task 4.1: `Open3.capture2("echo", "hi")` compiled and printed `hi` and 0, and `spinel-doctor` printed `tmpdir.rb:84: warning: unresolved call 'delete' on int receiver`, so the lint refusal of `open3`, `tmpdir`, and `tempfile` stays.
- `LineSplice` (and `Buffer`'s line array, `Keymap`'s roots: stores one element at a time, never an empty literal through `super`): kept at 26bc71e3. The probe: the reduced struct above, whose `[]` stays an `Array[Integer]` in the `super` call.
- `FakeContainers#keep` (packs the open requests in place, reading each listener through `open_at`): kept at 26bc71e3. The probe of task 4.2: a reduced class with an `Array[Base]` ivar and two subclasses printed the boxed-array warning for `@all[k] = @all[i]` and none for `@all[k] = at(i)`, both printing 2.
- `DiskFiles#read_open` (opens with `IO.sysopen` and `IO.for_fd`, and judges the kind on the descriptor's `stat`): kept at 26bc71e3. The probe of task 4.1: a plain `File.open` of a FIFO waited 1.0 s for a writer, `File.open` and `IO.sysopen` with `File::NONBLOCK` answered at once, and `File#stat` of a file opened by path answers the descriptor's; both forms answer the same files and no row can fail first, while `test/drivers_disk_files.rb` holds the FIFO row the plain form fails.
- `PluginTasks#hold_job` (a name only its callers use, so it is compiled where a task is built): kept at 26bc71e3. The probe of task 4.2: a scratch copy with it named `hold` again compiled `test/editor_buffers.rb`, `test/editor_key_hints.rb`, and `test/editor_motions.rb` alone with `--strict-rbs: ... parameter task of submit is declared AsyncTask ... but this call passes PluginTask`.
- `PluginEntry#attach` (the one-value setter that stored the host as its API type): removed at 26bc71e3, task 5.9, for the note on versioned entries. The probe: the revert, `PluginHost#register` writing `registered.link = PluginLink.new(...)`, compiled through `make build` with the widen guard (1 widened slot made by Spinel and 114 declared untyped), `make diagnose` (clean on the editor and the runner), and `make test-one T=test/use_cases_plugins.rb` (ok), so the Struct writer takes the `PluginLink` at the pin. The red commit is the row `method_defined?(:attach)` false.
- `Host#stat`, `Host#icon`, and `FilePort#stat` (the bases that answer a missing or failed value instead of raising): kept at 26bc71e3. The probe of task 4.2: a raising base `Host#stat` and a subclass defining `stat` twice, called from a method taking the base, printed 4 and `raise`, right, so it does not reproduce the defect; a revert would change the answer of a published base (the API's `Host`) for a plugin that calls the base, which no row asks for and `docs/architecture.md` records, so the three stay as the note says.
- `line slices` (the code-point walk of a line slice): kept at 26bc71e3. The probe of task 4.2: a loop of one-character slices printed 11 ms over 10,000 `é` and 176 ms over 40,000, against 0 ms for ASCII lines, so only reverting each place would decide it and no row fails first.
- `destructured` (the object with typed readers for a helper's values): kept at 26bc71e3. The probe of task 4.2: five values of five classes destructured twenty times in one method, one assigned through an attribute chain, printed 1340, the right sum, so only reverting a helper would decide it.
- `string returns` (the guard returns of a method that answered its argument): kept at 26bc71e3. The probe of task 4.2: the four reduced shapes printed `beta`, `z`, `he`, `true`, and `false`, each right, so only reverting each place would decide it.
- `lint rules` (`test/lint.rb` rules that enforce these notes, the refusals of `open3`, `tmpdir`, `tempfile`, `IO.popen`, `public_class_method`, and `Position.sure`, the guard of `Utf8.boundary`): kept at 26bc71e3 with their rows. The probe: `make test-one T=test/lint.rb` and `make test-one T=test/lint_class_methods.rb` pass at the pin with the rules and their rows as they stand, and no rule enforced the `==` chain of `Mode.visual_kind` or a private submit, so none is dropped.

What the four private submits had to do with the slot of task 2.1: before the removals, `GitRequests` and `PluginTasks` handed their own task to the port while `InputController`, `CommandContainers`, `ReadingRebuild`, and `FakeContainers` handed theirs as the base `Domain::AsyncTask`, so the entry of `AsyncPort#submit` met a `ProgramJob` (from `GitRequests` and, through `CommandContainers`, as the base) and the base type itself, the pair the user's screen names. After tasks 5.3 to 5.6 every caller of `submit` passes the task of its own class and no value typed as the base reaches the port; a search of `carat/` for `submit(` finds only those calls and the overrides. This is the form that already compiled for `PluginTasks` and `GitRequests` at 22c7b3d3 and at the pin; the pin does not widen the slot, so the change cannot be shown to close it, and a Spinel newer than the pin that widens it again is a later bump.

What the removals cost: `make analysis-budget` after tasks 5.2 to 5.9 passed twice at the pin, every root within 1 re-narrowing rounds: `bin/carat.rb` at ratio 4.12 and 4.05 (bound 4.4, the gate's 4.16) and the runner at 5.89 and 5.11 (bound 6.2, the gate's 5.47), so the spread is the machine's, and no bound was touched; `make bench-budget` passed with every scenario under its budget (cmdline-tab 77.0 objects a key under 128, grep-paste 320.5 under 321), `make test-run` passed 442 of 442, and `make dev-build` and `make build` built the editor.

Candidates left: none other than those above.

## Support probes at the pin

What Spinel's default branch brought between 22c7b3d3 and 26bc71e318914867f966ed1af0d9c94d7526c007 (the pin) that could touch carat's code, read from the 738 commits between the two (a deepened fetch of the checkout of this worktree, `git log 22c7b3d3..HEAD`) and from the diff of `docs/limitations.md`, `docs/rbs-extract.md`, and `docs/require.md`: almost all of them are miscompile fixes for programs carat does not write, and the library support that landed is a short list. Each support below, the eleven of the last bump and the seven that landed since, is confirmed at the pin by a reduced probe compiled with `spinel --warn-widen --strict-rbs PROBE.rb -o PROBE` from the toolchain of this worktree, from a scratch directory outside the worktree, then run; the same probes compiled with the shared toolchain of the main checkout at 22c7b3d3 (read only, as a comparison), and `spinel-doctor` on each probe reports `clean` except the one noted. Each compile printed no warning. One support is wrong, the others are confirmed, and task 6.2 judges where each makes carat's code simpler.

- `Array#|`: confirmed. The probe `[1, 2, 3] | [3, 4]` and `union` printed `[1, 2, 3, 4]`, and over strings `["x", "y"] | ["y", "z"]` printed `["x", "y", "z"]`, as at 22c7b3d3.
- `Array#&`: confirmed. The probe `[1, 2, 3] & [3, 4]` and `intersection` printed `[3]`, `intersect?` printed `true`, and over strings printed `["y"]`, as at 22c7b3d3.
- `Array#-`: confirmed. The probe `[1, 2, 3] - [3, 4]` and `difference` printed `[1, 2]`, and over strings printed `["x"]`, as at 22c7b3d3.
- `Array#join`: confirmed. The probe printed `a,b,a` for `["a", "b", "a"].join(",")`, `xy` for `join` with no separator, and `1-2-3` for an array of integers, as at 22c7b3d3.
- `Array#flatten!`: confirmed. The probe on `[[1, [2]], [3]]` printed `[1, 2, 3]`, as at 22c7b3d3.
- `Array#compact`: confirmed. The probe on `[1, nil, 2, nil]` printed `[1, 2]`, as at 22c7b3d3.
- `Array#transpose`: confirmed. The probe printed `[[1, 3], [2, 4]]` for integers and `[["a", "c"], ["b", "d"]]` for strings, as at 22c7b3d3.
- `String#gsub with a hash`: confirmed. The probe `"a<b>&".gsub(/[<>&]/, "<" => "&lt;", ">" => "&gt;", "&" => "&amp;")` printed `a&lt;b&gt;&amp;`, and a string pattern with a hash printed `a+b`, as at 22c7b3d3.
- `Kernel#sprintf`: confirmed. The probe printed `0A` for `%02X` of 10, `%FF` for `%%%02X` of 255, and `3:x` for `format("%d:%s", 3, "x")`, as at 22c7b3d3.
- `Integer.sqrt`: confirmed. The probe printed `4` for 17 and `1000` for 1000000, as at 22c7b3d3.
- `const_defined?`: confirmed. The probe, a module `Reader` that asks `self.class.const_defined?(:MAX)` and reads `const_get(:MAX)` for a class including a module `Limits` and for one that does not, printed `7`, `0`, `true`, `false`, as at 22c7b3d3.
- `Array#chunk`: wrong, brought by the merge ba0b2eb370 (PR 15610), whose diff of `docs/limitations.md` lists it with the Enumerators of `slice_when` and `chunk_while`. The probe `[1, 2, 4, 5, 7].chunk { |x| x.odd? }.to_a.inspect` printed `[[1, [1]], [0, [2, 4]], [1, [5, 7]]]`, where CRuby prints `[[true, [1]], [false, [2, 4]], [true, [5, 7]]]`, a Symbol key printed `0` and `1` too, while `.map { |k, v| k }` printed `[false, true]` and the groups are right; `spinel-doctor` on the probe reports `compiled output differs from CRuby`, and the shared toolchain at 22c7b3d3 printed the same lines, so the pin changes nothing here. It is named and not adopted (no code of carat calls it), and the finding is recorded here and in docs/spinel-notes.md, nothing sent to Spinel's maintainers.
- `Array#slice_before`: confirmed, brought by 5490acf7df (a boxed receiver's `slice_before` and `slice_after` with a pattern). The probe `["a", "b", "#", "c"].slice_before("#").to_a` printed `[["a", "b"], ["#", "c"]]`, and the block form `[1, 2, 4, 5, 7].slice_before { |x| x.even? }` printed `[[1], [2], [4, 5, 7]]`, the same at 22c7b3d3 for a typed receiver.
- `Array#slice_after`: confirmed, brought by 5490acf7df. The probe `["a", "b", "#", "c"].slice_after("#").to_a` printed `[["a", "b", "#"], ["c"]]`, and the block form on the integers printed `[[1, 2], [4], [5, 7]]`, the same at 22c7b3d3 for a typed receiver.
- `Process.waitall`: confirmed, brought by 90078c103c (Add Process.waitall; 24c713cd94 leaves `$?` nil when it finds no child). The probe spawned `true` and printed `1` for the length of the answer, `true` for the pid, `true` for `success?`, and `[]` for a second call; at 22c7b3d3 the compile refused it (`undefined method 'waitall' for a Class`).
- `Module#const_get with a path`: confirmed, brought by the merge ba0b2eb370, whose diff of `docs/limitations.md` takes the paths of nested classes, modules and value constants from the top (`"Outer::LIMIT"`). The probe `Object.const_get("Outer::LIMIT")` printed `9`, `Object.const_get("Outer::Inner::DEEP")` printed `3`, and `Object.const_defined?("Outer::Inner")` printed `true`, the same at 22c7b3d3.
- `Struct with Comparable`: confirmed, brought by 11777e92ed (a Struct that includes Comparable is compared by its `<=>`). The probe, a `Struct` with `include Comparable` and its own `<=>`, printed `true` for `<`, `2` for the minor of `min`, and `true` for `between?`, the same at 22c7b3d3.
- `--embed-file`: confirmed, brought by df1465daa6 and ad6d6b172a (a library carries a selected data file in the binary; the option more than once). The probe, a library reading `File.expand_path("../VERSION", __dir__)`, printed `ver1` with the file moved away after the build, and a build without the option printed the warning that names the read and the option that would embed it; the compile of 22c7b3d3 refused the option as unknown.
