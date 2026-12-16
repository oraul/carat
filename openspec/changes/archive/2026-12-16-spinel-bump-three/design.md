# Design

## Context

The plan (`plan.md`, sprint 20261210T134632Z, amended on 2026-12-13) has five tasks: the pin and its fixes (task 1, gated by build-repeats' regression guard), the notes and concurrency recheck (task 2), the workarounds the new pin no longer needs (task 3), the new Spinel support that makes carat's code simpler (task 4), and the alias H = D::MessageHistory (task 5, delivered right after the pin moves). The recipe is the last bump's (`openspec/changes/archive/2026-12-10-spinel-bump-two`, merged as #393). This is the second delivery of the change on this branch: the first, at 5d4a2888, is recorded at the end (Earlier run at 5d4a2888, superseded) and none of its judgments is carried over; every note, workaround, and adoption is judged again at the pin of this delivery.

## Decisions

- The themes run in the order of tasks.md: the gate and the pin (7), the miscompiles the pin brings (8), what else it breaks and its figures (9), the notes (10), the workarounds (11), the new support (12). A start applies one theme.
- SPINEL_REF stays at d6d4a5f0 until the gate (task 7.1) holds. The gate is measured with the pin's own toolchain (`make toolchain SPINEL_REF=...` in this worktree, whose `tmp/.toolchain` and `tmp/.spinel` are real directories of its own, so the toolchain of the main checkout is never written) and the figures are recorded in the design with their pin. When it fails, SPINEL_REF stays, the regression goes to docs/deferred.md, the tasks are reported deferred, and the run stops to ask the user.
- The pin is the newest commit of Spinel's default branch when the delivery runs, confirmed with the remote listing and recorded in full (task 7.2); never 5d4a2888, d6d4a5f0, an older commit, or a fork.
- Tests of the toolchain and document tasks are groups of `tools/spinel_pin_test.sh`, each task its own group, so each fails before its change and passes after. `tools/tools_test.sh` rows that cite the pins move with them. Tasks on carat code use `make test-one` or the `make` target that compiles what fails, so no command repeats. A command that needs the toolchain puts it on its own PATH (the test run through `tools/workflow.sh tdd` has the worktree's PREFIX).
- Every failure, warning, or budget overrun the new Spinel brings is fixed in carat's code with a row that fails at the new pin first, never by pinning an older Spinel and never by raising a budget (ALLOC_BUDGET, SCENARIO_BUDGETS, ANALYSIS_ROUNDS, ANALYSIS_MS, ANALYSIS_RATIO, the runner's ratio, the 600 s guard, the escape ratchet), skipping, disabling, or quarantining a test, or losing an assertion. The escape ratchet is only lowered.
- An upstream defect is recorded in docs/deferred.md or the Spinel notes only; nothing is sent to Spinel or its maintainers.
- Work set aside during this delivery uses a temporary WIP commit, never a bare `git stash`, since other deliveries share the stash stack. Scratch trees and files live outside the worktree.

## Risks

- The earlier run measured `make test-build` over 600 s at 5d4a2888 (analysis four to five times slower for the runner). The gate judges the new pin again, with the seconds of every verify step; a step over 600 s fails it.
- The new pin changes how Spinel versions a method defined before the class it constructs, so a failure may show first in a single test compile, then in the shards, and then in a tools test that compiles a root of its own; each failure the first runs show is a task of theme 8 or 9 with its own red row, and a failure a later run shows is added by the update step.
- Thousands of Spinel commits may bring more failures than one start closes; the contributor adds a task for each and continues. The bump is not merged half done.

## Reopened on main's amended plan

Main's plan.md for this change (amended on 2026-12-13) replaces the earlier run's sprint file. The sections of the earlier run's record below (at 5d4a2888) hold nothing for the new pin until its task is done again, and the tasks of tasks.md are numbered from theme 7 so that none shares a scope with a commit of that run.

- The gate of the amendment comes first (task 7.1): make analysis-budget and make metrics-compare at the newest commit with their bounds as they stand, and the seconds of every verify step, each 600 s or less, are recorded here before SPINEL_REF moves; when either fails SPINEL_REF stays at d6d4a5f0, the regression goes to docs/deferred.md, and the run stops to ask the user. The earlier run measured test-build over 600 s at 5d4a2888 (see Risks), which the gate judges again.
- The pin is the newest commit of Spinel's default branch when the delivery runs (task 7.2), recorded in full here, not 5d4a2888.
- Task 5 of the plan is theme 8 (the alias H = D::MessageHistory, whose miscompile the council found at 3f2edb3f); it is delivered right after the pin moves, before the make check of theme 9, and its cc failure is recorded here (task 8.1); the cycle of Walker and Motions, which the new pin turns into a failing C compile of the editor and of every shard, is delivered in the same theme, first, since the shard compile cannot turn green with either failure left (task 8.3).
- The merge of main put every file of the earlier run back to main's: SPINEL_REF at d6d4a5f0, the pin test and its rows, the notes, the workaround removals, the typed slices, and the lint rule of assignment spacing. The earlier run's code is in the branch's history.
- The five review tasks of the earlier run are not renumbered: each answered a finding about that run's code (the lint rule of assignment spacing, the ListTree guard, the proposal and the map order), which main's tree no longer holds, and a new review round reports what still applies.

## The pin

- Pinned: 22c7b3d31bb98d5a77fa637f91d336e591135688 (Merge PR #15663: Fill a receiver yielded beside another value, 2026-12-16 09:30 UTC), found with git ls-remote on Spinel's default branch (master) at 09:50 UTC, where it was the head, past 78f593f1, the commit the exploration of this change started at; `make toolchain` of this worktree built it, and the gate below was measured at it.
- The head listed again at 10:44 UTC was f976066d2fce9440c8d15508871e66d027601a25 (2026-12-16 10:23 UTC); a commit that new was not measured, and a gate holds only for the commit it measured, so the pin stays the commit above. It is neither 5d4a2888, the earlier run's commit, nor d6d4a5f0, the old pin, and it is no fork.
- The generator the vendored header comes from (tools/gen_respond_to_tables.rb and tools/builtin_row_gen.rb of Spinel) is byte for byte the one of d6d4a5f0; task 7.4 records it.

## The cc failures at the pin

At 22c7b3d31bb98d5a77fa637f91d336e591135688 (the pin above), with the pin's toolchain in this worktree, from the branch head before theme 8, `make dev-build` (41 s) and `make test-build-shard-1` (64 s, the shard that holds test/domain_messages.rb) end in the C compiler, `spinel: C compilation failed`; the retry as one unit prints the same errors. Both failures are a versioned initializer entry that Spinel makes at the pin for a record with its own initialize; the lines are those of the generated C kept by Spinel.

- Walker: `sp_Walker_initialize_entry` (carat/domain/walker.rb:24, the `initialize(buffer:, row:, col:)` of a keyword_init Struct subclass) stores `self->iv_row = sp_unbox_oint(...)` and `self->iv_col = sp_unbox_oint(...)` into sp_int members, and the C compiler says `error: incompatible types when assigning to type 'sp_int' {aka 'long int'} from type 'sp_oint'`, twice; it fails the editor (make dev-build) and every shard, since walker.rb requires motions.rb, which requires walker.rb back, so Spinel reads Motions before the class Walker is complete and makes the versioned entry (task 8.3 breaks the cycle).
- MessageHistory: `sp_MessageHistory_initialize_entry1` (carat/domain/message_history.rb:19, the zero-argument `initialize` of a keyword_init Struct subclass whose member is an Array[String]) holds `_wb1->iv_texts = lv___cond0;` with `lv___cond0` an sp_int, and the C compiler says `error: assignment to 'sp_StrArray *' from 'sp_int' {aka 'long int'} makes pointer from integer without a cast [-Werror=int-conversion]`; it fails shard 1 only. The generated C reaches the entry from the two-argument slices of carat/domain/manifest_check.rb (the line directives 89 and 129 before its calls), which the new Spinel turns into the new of every record with an initialize (task 9.1 judges them); with the alias `H = D::MessageHistory` of test/domain_messages.rb gone (task 8.2, which the plan names as the cause), `make test-build-shard-1` compiles at the pin, so the alias is what lets the slice's call reach the entry.
- A compile of the test alone does not fail: `make test-one T=test/domain_messages.rb` compiles it by itself at the pin (0 widened slots, 9 C units) and passes, so the failure shows only in the shard compile (task 8.2).

## The gate

The gate of the amendment of 2026-12-13 (task 7.1), measured at the commit 22c7b3d31bb98d5a77fa637f91d336e591135688 (Merge PR #15663, 2026-12-16 09:30 UTC, the newest commit of Spinel's default branch when this delivery built its toolchain), with the toolchain of this worktree (`make toolchain` at that commit, in `tmp/.toolchain` of the worktree alone), on four cores, in a scratch copy of the branch outside the worktree (a clone with the fixes the pin needs to compile: the require order of Walker, task 8.3; the alias of the test of the message history, task 8.2; the typed name lists of the header generator, task 7.5; and SPINEL_REF and the pin test moved, task 7.3), each step started cold, with an empty compile cache. The base of the comparison is main (5f3af322) at d6d4a5f06dde0e9d452227096c5278f04d82596a, measured the same way in a copy of main with the shared toolchain read only (dev-build 44 s, test-build 152 s, bench-budget 49 s, metrics 59 s there). No bound was raised: the ratios, ANALYSIS_ROUNDS, ANALYSIS_MS, the budgets, and the escape ratchet are as main has them.

- analysis-budget at 22c7b3d31bb98d5a77fa637f91d336e591135688: passed, every root within 1 re-narrowing rounds: bin/carat.rb 26048.2 ms of analysis at 7 fixpoint rounds, ratio 3.99 over an_cls_facts (bound 4.4); the runner 77896.7 ms at 9 fixpoint rounds, ratio 4.95 over an_cls_facts (bound 6.2); the shard compiles of test-build stay within the same bound (shard_1 40835.4 ms, ratio 4.68; shard_2 44538.6 ms, ratio 4.82)
- metrics-compare at 22c7b3d31bb98d5a77fa637f91d336e591135688: passed against main's measurement at d6d4a5f0, no allocation or analysis-round regression: rounds 1 and 1, total_rounds 8 and 10, settle_changed 0 and 0, write_calls 14 and 16 equal to main's (carat and runner), every allocs.* equal or lower (ddp 55.7 against 56.0, finder 369.0 against 370.0, palette 273.5 against 274.5, grep 527.5 against 528.5), analysis_ms 27670.0 against 29852.5 (carat) and 51605.0 against 66509.4 (runner)
- verify docs-lint at 22c7b3d31bb98d5a77fa637f91d336e591135688: 8 s
- verify build at 22c7b3d31bb98d5a77fa637f91d336e591135688: 80 s
- verify dev-build at 22c7b3d31bb98d5a77fa637f91d336e591135688: 39 s
- verify test-build at 22c7b3d31bb98d5a77fa637f91d336e591135688: 103 s
- verify test-run at 22c7b3d31bb98d5a77fa637f91d336e591135688: 57 s
- verify bench-budget at 22c7b3d31bb98d5a77fa637f91d336e591135688: 43 s
- verify metrics at 22c7b3d31bb98d5a77fa637f91d336e591135688: 54 s
- verify tools-test at 22c7b3d31bb98d5a77fa637f91d336e591135688: 457 s
- verify gates at 22c7b3d31bb98d5a77fa637f91d336e591135688: 4 s
- verify generators-check at 22c7b3d31bb98d5a77fa637f91d336e591135688: 168 s
- Verdict: the gate holds at 22c7b3d31bb98d5a77fa637f91d336e591135688

What the steps showed besides their seconds: every step but tools-test and gates passed (test-run 420 of 420; a first scratch copy with no git history and no release binary failed two test files of its own, which the clone does not). tools-test ran 1449 rows with 22 failing, and gates failed on one case, all of which are tasks of this change and none a regression of the gate: the five upstream probes whose Site lines moved (task 10.5), the seed-reruns and balloon-fixes rows that compile a test of their own and meet the refusals of tasks 9.4 and 9.5, the rows that tie the notes and the baseline figures to the pin (tasks 9.2, 9.3, 9.6, 10.1 to 10.3), the commit-scopes row (the scopes t1-1 to t5-5 of the earlier run's commits name no task of this tasks.md, which numbers its tasks from 7 since those commits stay in the history), and the cases gate (a test commit of tools/spinel_pin_test.sh without a tools_test row, which the row commit of task 7.1 answers). The escape ratchet only says to lower rows (task 9.6).

The newest commit of Spinel's default branch moved while the gate ran (f976066d2fce9440c8d15508871e66d027601a25, 2026-12-16 10:23 UTC), as it does every hour; a gate must be measured at the commit it pins, so the pin of this change is the commit measured, which task 7.2 records, and a later commit is a later bump.

## The two-argument slices at the pin

At 22c7b3d31bb98d5a77fa637f91d336e591135688, with the toolchain of this worktree, from the head after tasks 8.3 and 8.2, `make test-build` compiles the four shards of the runner in 108 s with no C compiler failure and no refusal of `--strict-rbs`; the log holds no line about a slice or a versioned entry. The failure of task 8.1 on `sp_MessageHistory_initialize_entry1` came from a two-argument slice of carat/domain/manifest_check.rb reaching a record with its own initialize through the alias of the test; with the alias gone, no slice of an untyped receiver reaches the new of a record whose versioned entry stores an integer into a pinned array, in any of the four shards.

- Verdict: none is left, since the alias of the message history was the only way in; no receiver of a two-argument slice needed a type beyond what main already typed (ManifestCheck.check_actions).

## The build-time baseline

The baseline of the build-time sprint (task 9.3), taken with `make build-baseline` (tools/build_baseline.sh) from the head after task 9.4, once per pin, in a copy of this worktree's tree under build/baseline, on four cores with nothing else running (the pins one after the other), the test `test/editor_motions.rb` and the runner `test/runner/run_all.rb`, each cold (an empty cache directory of its own), warm (the same directory again), and after a one-line edit of carat/domain/buffer.rb, with `-O 0 --incremental --warn-widen --strict-rbs` as make test-one and make test-build compile. The old pin's toolchain was the shared one of the main checkout (read only, through PREFIX) and the new pin's is this worktree's. The columns are wall seconds, then the milliseconds of Spinel's phases (frontend, the sum of the an_ phases, the analysis phase itself, an_cls_facts, an_fixpoint, codegen_program, cc_compile), the bytes of the C, the slots `--warn-widen` printed, and the peak memory of the compile in megabytes. The compile column reads `test` where the tool prints `one test`. At the new pin the test's C is 3.8 MB smaller (16.3 against 20.1 MB) and the slots widened fall from 1224 to 117 for the test and from 2279 to 697 for the runner, while the wall and the analysis seconds stay within noise of d6d4a5f0's (the runner cold 111 s against 117 s).

| pin | compile | cache | wall s | frontend | an_* | analysis | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened | peak MB |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | test | cold | 38 | 285 | 17146 | 26227 | 7270 | 9231 | 29309 | 6514 | 20132241 | 1224 | 669 |
| d6d4a5f0 | test | warm | 35 | 298 | 18765 | 28192 | 7546 | 9680 | 32204 | 0 | 20132241 | 1224 | 669 |
| d6d4a5f0 | test | edit | 34 | 278 | 18302 | 28456 | 8022 | 10445 | 31957 | 662 | 20132242 | 1224 | 670 |
| d6d4a5f0 | runner | cold | 117 | 682 | 45509 | 77349 | 16728 | 32703 | 89508 | 20419 | 65611537 | 2279 | 1475 |
| d6d4a5f0 | runner | warm | 95 | 645 | 43771 | 74211 | 15576 | 31111 | 86499 | 0 | 65611537 | 2279 | 1476 |
| d6d4a5f0 | runner | edit | 99 | 646 | 46470 | 77158 | 16027 | 31514 | 90000 | 434 | 65611538 | 2279 | 1477 |
| 22c7b3d3 | test | cold | 38 | 313 | 16777 | 27561 | 6342 | 11073 | 29477 | 5720 | 16317163 | 117 | 658 |
| 22c7b3d3 | test | warm | 31 | 319 | 16242 | 27106 | 6413 | 11173 | 29052 | 0 | 16317163 | 117 | 658 |
| 22c7b3d3 | test | edit | 32 | 298 | 17649 | 27664 | 7381 | 10257 | 29605 | 537 | 16317164 | 117 | 660 |
| 22c7b3d3 | runner | cold | 111 | 699 | 43580 | 77046 | 15066 | 34621 | 85799 | 18469 | 65298478 | 697 | 1507 |
| 22c7b3d3 | runner | warm | 95 | 681 | 42775 | 77441 | 13861 | 35498 | 87131 | 0 | 65298478 | 697 | 1507 |
| 22c7b3d3 | runner | edit | 91 | 691 | 42371 | 74555 | 15493 | 33053 | 83038 | 446 | 65298479 | 697 | 1487 |

## The escape rows at the pin

The counts of the slots of carat's own code that `--warn-widen` prints at 22c7b3d31bb98d5a77fa637f91d336e591135688, the pin, per class the ratchet counts (tools/spinel_warnings.sh), for each root a check stage compiles through the guard, from `make dev-build`, `make test-build`, and `make analysis-budget` at the head after task 9.5, with the toolchain of this worktree. The compile of bin/carat.rb prints 116 slots at the pin against 1090 at d6d4a5f0 (the build-time baseline above: the test's 1224 and 117, the runner's 2279 and 697, counted with the declared ones), so every row of the ratchet that the pin does not leave at its figure comes down to it, and the rows of tools/escape_budget.txt equal these lines, each only lowered from the rows of d6d4a5f0 (54, 4, 1, 0, 122, 74, 0, 1, 8 for bin/carat.rb, and the like for the runner and its shards). Three classes fall to 0 at every root (never-bound, synth-return, representation), the untraced-whole class by 1 to 4, and the others stay.

- bin/carat.rb untraced-whole 50
- bin/carat.rb untraced-pins 4
- bin/carat.rb untraced-skip 1
- bin/carat.rb untraced-other 0
- bin/carat.rb never-bound 0
- bin/carat.rb synth-return 0
- bin/carat.rb skip-return 0
- bin/carat.rb abstract-return 1
- bin/carat.rb representation 0
- test/runner/run_all.rb untraced-whole 206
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
- test/runner/shard_4.rb untraced-whole 101
- test/runner/shard_4.rb untraced-pins 5
- test/runner/shard_4.rb untraced-skip 1
- test/runner/shard_4.rb untraced-other 0
- test/runner/shard_4.rb never-bound 0
- test/runner/shard_4.rb synth-return 0
- test/runner/shard_4.rb skip-return 0
- test/runner/shard_4.rb abstract-return 1
- test/runner/shard_4.rb representation 0

## The figures tests of the typing changes

The seven tests of the typing changes (tools/rbs_adapters_test.sh, rbs_domain_test.sh, rbs_helpers_test.sh, rbs_plugins_test.sh, rbs_strict_test.sh, rbs_tests_test.sh, and rbs_use_cases_test.sh) checked the figures their designs and the notes record against the pin the Makefile names. Their designs hold rows at d6d4a5f0 and at 5d4a2888, the two pins the typing changes were measured at; the second was the candidate of the earlier run, so moving SPINEL_REF to 22c7b3d3 made 14 of their groups fail (the design names no row at 22c7b3d3, and the rows of the tree before the typing, which the groups also ask for at the pin, cannot be measured again: the trees are the history of main). A bump moves the Makefile's pin, not the pin a change's figures were measured at, so the tests name d6d4a5f0, the pin those designs, the notes, and docs/deferred.md record, and the Makefile's pin is read only where a test asks that the Makefile names one (the rbs_helpers_test row). No assertion is dropped or loosened: each group checks the same rows, notes, and entries as before. The group recorded-pins of tools/spinel_pin_test.sh holds the seven tests to it. The figures of this change at 22c7b3d3 are in the sections above (the build-time baseline, the escape rows, the gate).

## The dated facts at the pin

Each dated fact of docs/spinel-notes.md, rerun at 22c7b3d31bb98d5a77fa637f91d336e591135688 (the pin) with a reduced probe compiled by the toolchain of this worktree (`spinel PROBE.rb -o PROBE`, then run), from a scratch directory outside the worktree; what each probe printed is below, and the notes carry the same sentences. The FIFO note changed in two places and the threads note gains a clarification; the others hold as they were at d6d4a5f0.

- open3: holds; a probe that requires `open3` and calls `Open3.capture2("echo", "hi")` compiled and printed `hi` and 0, and `spinel-doctor` on it printed `tmpdir.rb:84: warning: unresolved call 'delete' on int receiver`, the warning of d6d4a5f0, so `lint` keeps refusing the three requires.
- Symbol#to_s: holds; a probe printed `false` for `:abc.to_s.equal?(:abc.to_s)` and `true` for `name`.
- String#inspect: holds; a probe printed `"a\xFFb"` for `inspect` and for `dump` of `"a\xffb"`.
- Process.wait: holds; a probe that spawns `sh -c "exit 3"` inside a `Fiber` and waits printed 3.
- private_constant: holds; a probe printed `NameError` for the read of `Owner::NAME` from another class and 7 for `Owner.own`.
- File.file?: changed twice. A probe printed `true` for `File.file?` of a FIFO, `false` for `File.stat(path).file?`, and `link` for `File.ftype` of a link, as at d6d4a5f0. A plain `File.open` of the FIFO beside a thread waited for the writer (1.0 s); a `File.open` with `File::NONBLOCK` answered at once, where at d6d4a5f0 it waited (`sp_open_fifo_aware` of `lib/sp_cold.c` now goes to `open(2)` when the flags hold `O_NONBLOCK`); `IO.sysopen` answered at once. `File#stat` of a file opened by path printed a size of 4 after its path was replaced by a file of 2 bytes, the opened file's, where at d6d4a5f0 it described the path (`sp_io_stat_handle` is an `fstat(2)` kept in the handle); the handle of `IO.for_fd` printed 2, its own file's. The notes name no commit, the checkout being shallow, and task 11.1 judges what `DiskFiles` can drop.
- encodings: holds; a probe printed `ArgumentError` for `downcase`, `upcase`, `capitalize`, `split`, `scan`, and `=~` on `"caf\xE9.md"`, 7 for its `length`, 4 for `index(".")` and `rindex(".")`, 1 for `"\xE3\x81ab".index("a")`, and `IndexError` for `"é abc".byteindex("a", 1)` and `byterindex`, and 3 from offset 0.
- sockets: holds; `make test-one T=test/drivers_socket_probe.rb` printed `ok   drivers_socket_probe.rb` and `1/1 passed`, from the runner shard compiled at the pin with no warning.
- threads: holds, with one clarification; a probe of `Ractor.new` compiled and printed `NameError` when it ran, `src/builtin_names.c` holds the name only in its table, and `docs/limitations.md` of the checkout still describes the M:N runtime with work stealing, a monitor thread's preemption, and `Fiber.scheduler` always nil; it also says every allocation crosses one global heap lock, which the notes now say beside "no global lock" (there is no GVL, execution is parallel).
- dropped-methods: holds; a probe of a module with a called and a never-called signed class method and a `public_class_method` line, compiled with `-c --warn-widen --strict-rbs`, printed no warning.

## The open notes at the pin

Each open note of docs/spinel-notes.md, judged at 22c7b3d31bb98d5a77fa637f91d336e591135688 (the pin) with a reduced probe compiled by the toolchain of this worktree, from a scratch directory outside the worktree (the probe of the nullable local from a scratch copy of the tree, outside the worktree too); the verdict leads each line, and the notes carry the same figures. One pitfall is gone (the nullable local, whose workaround task 11.2 removes) and three investigations the earlier pins left open are closed; the others are still open as far as a probe can tell.

- nullable-local: gone; a probe of a nullable `Data` local, nil-checked, its members read into a new `Data`, printed no warning with `--warn-widen --strict-rbs`, and the compiles of `test/editor_motions.rb` and `test/editor_text_objects.rb` through the guard of `tools/spinel_warnings.sh`, in a scratch copy with `Position.sure` and its three calls replaced by the nullable value, passed (1 widened slot made by Spinel, 116 and 115 declared untyped, counted apart); the workaround is task 11.2's.
- line-slice: still open; a probe of a loop of one-character slices printed 10 ms over 10,000 `é` and 160 ms over 40,000, against 0 ms for ASCII lines (11 ms and 157 ms at d6d4a5f0).
- destructured: still open as far as a probe can tell; a probe of five values of five classes destructured twenty times in one method, one assigned through an attribute chain, printed 1340, the right sum.
- string-returns: still open as far as a probe can tell; a probe of the four reduced shapes printed `beta`, `zz`, `he`, and `true` and `false`, each right.
- empty-array: still open as far as a probe can tell; a probe of a fill of an empty literal passed as a local, an instance variable, a record member, and a method-level local printed 2 for each, so the appends were kept.
- slab: still open; `lib/sp_slab.c` of the checkout releases with `MADV_DONTNEED` at line 492 and marks arenas `MADV_HUGEPAGE` at lines 512 to 520 unless `SPINEL_SLAB_HUGE=0`.
- versioned-entries: still open as far as a probe can tell; a probe of a raising base `Host#stat` and a subclass defining `stat` twice, called from a method taking the base, printed 4 and the raise, right, and `spinel-doctor` printed only an advice line.
- when-const: still open; a probe of `Mode::VISUAL` a Symbol beside `Hi::VISUAL` an Integer, a `case` on the Symbol, printed `none` for `:visual`, qualified or not.
- plugin-link: closed; `test/use_cases_plugins.rb` compiled alone in 22.5 s with `--warn-widen --strict-rbs` and printed no warning about `Host#read_buffer`, where it did not finish at d6d4a5f0 in 40 minutes, and the runner that holds it compiled in 103 s.
- comparable: still open as an unreproduced refusal; a probe of a Comparable class compiled with and without `-c`, `--warn-widen`, `--strict-rbs`, and `SPINEL_WARN_UNRESOLVED=1` printed no refusal.
- desugar: closed; `an_desugar_register` of the program that requires the version, the plugin API, and the domain layer printed 306 ms (0.3 s), and 1258 ms for `bin/carat.rb`, against the 3.3 s of 5d4a2888 for the first.
- runner-links: closed; the gate of this change measured `make test-build` linking the four shards and `make test-run` passing 420 of 420 at the pin.

## The concurrency facts at the pin

The concurrency facts of docs/architecture.md (the Non-goals line, the Principles, the Spinel rules, the Concurrency section, and the Decisions row), confirmed against the sources of the checkout at 22c7b3d31bb98d5a77fa637f91d336e591135688 (the pin) before the lines that named d6d4a5f0 moved to 22c7b3d3; every fact holds, so no task stops. Each line names the source it was read in.

- ractor: holds; no file under `lib/` of the checkout mentions Ractor, `src/builtin_names.c` holds the name in its table of builtin names, `src/core_class_methods.inc` and `src/builtin_method_tables.inc` hold its method names, and `docs/limitations.md` names no Ractor runtime; a probe of `Ractor.new { 1 }` compiled and printed `NameError` when it ran, so the lines that say Ractor has no runtime in Spinel stay.
- fiber-scheduler: holds; the row "A fiber scheduler (`Fiber.set_scheduler`, `Fiber.schedule`, the `Fiber::Scheduler` hooks)" of `docs/limitations.md` says it is not supported and that `Fiber.scheduler` and `Fiber.current_scheduler` are always nil, with blocking IO, `sleep`, and the thread primitives parking the green thread on Spinel's own scheduler, so the fiber runner of the async port stays carat's own.
- threads: holds; the row "`Thread` real parallelism" of `docs/limitations.md` says a true M:N runtime with no GVL, N OS workers over a stop-the-world GC, per-worker run queues with work stealing, and a monitor thread that preempts a CPU-bound thread (about a 10 ms quantum, `SIGURG`), and `docs/thread.md` says individual operations are not made atomic by a global lock, so shared state goes through a `Mutex` or a `Queue`; the same row says every allocation still crosses one global heap lock, which is not an interpreter lock, and the note of docs/spinel-notes.md says so beside "no global lock" (docs/architecture.md keeps its words, being at its byte budget).
- scheduler-aware-io: holds; the row "`Thread` real parallelism" of `docs/limitations.md` says `Kernel#sleep` and blocking I/O are scheduler-aware, a sleeping or I/O-blocked thread freeing its OS worker, which the Concurrency section's "sleep and blocking IO" states.

## Workaround judgments

Each workaround the notes of `docs/spinel-notes.md` name, judged at 22c7b3d31bb98d5a77fa637f91d336e591135688 (the pin) by a reduced probe compiled with `spinel --warn-widen --strict-rbs PROBE.rb -o PROBE` from the toolchain of this worktree and run, from a scratch directory outside the worktree, or by the row the removal ran under; removed or kept, with what the probe printed. Three workarounds are removed by tasks 11.2 to 11.4 (each is a commit of this branch), the others stay, and the notes carry the same verdicts.

- `Mode.visual_kind` (the `==` chain in place of `case mode when VISUAL`): kept. The probe: two modules, `Mode::VISUAL` a Symbol and `Hi::VISUAL` an Integer, and a `case` on the Symbol printed `none` for `:visual`, the `==` form `charwise`, so the folded `when` is still there.
- `KeyNotation` (the `when Key::` branches of `special_name`): kept as the case form, no guard was ever needed. The probe: the reduced `when Key::CR` and `when Key::INSERT` beside a Symbol `INSERT` of another module printed `<CR>`, `<Insert>`, and `?`.
- `Config#merge_runs` (fills the caller's array in place): kept removed. The probe: a reduced fill of an empty literal passed as a local, an instance variable, a record member, and a method-level local printed 2 for each, and `make test-one T=test/domain_rc_parser.rb` passes.
- `HandleKey` (the empty queue the timeout hands to `dispatch`): kept removed. The probe: the same fill printed 2, and `make test-one T=test/editor_key_queue.rb` passes (ok, 1/1 passed, in 39 s).
- `Utf8.boundary` (the guard before an offset `byteindex` or `byterindex`): kept. The probe: `"é abc".byteindex("a", 1)` raised `IndexError` and from offset 0 printed 3.
- `public_class_method` (the lines of `Utf8` and `TerminalBackground`): removed, and refused by lint. The probe: a module of two signed class methods, one called, printed no warning with the line and none without it, and the same answer, 3.
- `Position.sure` (the never-nil helper for a nullable local): removed, task 11.2. The probe: a nullable `Data` local, nil-checked and read, printed no warning with `--warn-widen --strict-rbs`; `test/editor_motions.rb` and `test/editor_text_objects.rb` pass without the helper, and lint refuses a call of it.
- Records with `super()` and writer stores (`Buffer`, `PluginEntry`, `Registers`, `Keymap`): kept. The probe: a reduced struct pinning a `Hash[String, Integer]` and an `Array[String]`, whose `super(a: a, b: {}, c: [])` failed the C compile (`sp_StrIntHash *` from `sp_StrPolyHash *`, `sp_StrArray *` from `sp_IntArray *`), while `super(a: a)` with `self.b = {}` and `self.c = []` ran and printed 4, 1, 1.
- `SPINEL_SLAB_HUGE` (the slab note): kept. The probe: `lib/sp_slab.c` of the checkout still releases chunks with `MADV_DONTNEED` (line 492) and marks arenas `MADV_HUGEPAGE` (lines 512 to 520, the variable read at line 519) unless `SPINEL_SLAB_HUGE` is 0.
- `Utf8.lower` and the explorer tree's lower (the recase over ASCII letters for text with an illegal byte): kept. The probe: `"caf\xE9.md".downcase` raised `ArgumentError`, as CRuby's does, so the ASCII recase of such text stays.
- `CompletionPort` (the base answered a fresh request nobody fills): removed, task 11.4; the base raises as its siblings do. The probe: `make diagnose`, `make dev-build`, `make test-build`, and single compiles of tests ran clean with the raising base.
- `AsyncPort#submit` (the private `submit_job` of `PluginTasks` and `GitRequests` that cast the task to the base): removed, task 11.4; both call the port with their own task. The probe: the same builds ran clean, and a compile of `test/editor_key_hints.rb` and `test/editor_motions.rb` printed no `--strict-rbs` refusal.
- `ListTree#listing` (the port's answer as the method's value, the empty list built in the rescue): kept as the shorter form. The probe: the revert to a local assigned the answer inside a `begin` measured 1 re-narrowing round at `bin/carat.rb` (ratio 3.94, bound 4.4) and at the runner (ratio 5.15, bound 6.2), the figures of the rescue form, so the widening is gone and the rescue form is no longer.
- `ListTree#walk` and `ListTree#visit` (returned the array their caller assigned): removed, task 11.3; both fill the caller's array in place. The probe: the fill printed 2 above, and `make test-one T=test/use_cases_plugin_files.rb` passes.
- `SmokeEditorTest.plain_run` (a one-shot command through `Process.spawn` and `IO.pipe`, never `open3`): kept. The probe: a program using `Open3.capture2("echo", "hi")` compiled and printed `hi` and 0, and `spinel-doctor` printed `tmpdir.rb:84: unresolved call 'delete' on int receiver`, so the lint refusal of `open3`, `tmpdir`, and `tempfile` stays.
- `LineSplice` (and `Buffer`'s line array, `Keymap`'s roots: stores one element at a time, never an empty literal through `super`): kept. The probe: the reduced struct above, whose `[]` stays an `Array[Integer]` in the `super` call.
- `FakeContainers#keep` (packs the open requests in place, reading each listener through `open_at`): kept. The probe: a reduced class with an `Array[Base]` ivar and two subclasses printed the boxed-array warning for `@all[k] = @all[1]` and none for `@all[k] = at(1)`, both printing 2.
- `DiskFiles#read_open` (opens with `IO.sysopen` and `IO.for_fd`, and judges the kind on the descriptor's `stat`): kept. The probe of the dated facts (task 10.1): a `File.open` of a FIFO with `O_NONBLOCK` answers at once and `File#stat` is the descriptor's `fstat(2)`, so a `File.open` form could now replace both; it is left, since both forms answer the same files, no row can fail first, and `test/drivers_disk_files.rb` still holds the FIFO row the plain form fails.
- The workarounds of the open notes (the object with typed readers for a destructured helper, the guard returns of the string returns, the code-point walk for the line slices): kept. The probes of task 10.2 printed the right answers (1340 and `beta`, `zz`, `he`, `true`) and a loop of one-character slices over 40,000 `é` took 160 ms, so only reverting each place would decide it, and no row fails first.
- The lint rules of `test/lint.rb` that enforce these notes: kept with their rows, except that task 11.2 adds the refusal of `Position.sure`.

Candidates left: none other than those above.

## Support probes at the pin

Each support the request names, confirmed at 22c7b3d31bb98d5a77fa637f91d336e591135688 (the pin) by a reduced probe compiled with `spinel --warn-widen --strict-rbs PROBE.rb -o PROBE` from the toolchain of this worktree, from a scratch directory outside the worktree, then run; `spinel-doctor` on each probe reports `clean` and each compile prints no warning. Every support is confirmed, so none is missing or wrong, and task 12.2 judges where each makes carat's code simpler.

- `Array#|`: confirmed. The probe `[1, 2, 3] | [3, 4]` and `union` printed `[1, 2, 3, 4]`, and over strings `["x", "y"] | ["y", "z"]` printed `["x", "y", "z"]`.
- `Array#&`: confirmed. The probe `[1, 2, 3] & [3, 4]` and `intersection` printed `[3]`, `intersect?` printed `true`, and over strings printed `["y"]`.
- `Array#-`: confirmed. The probe `[1, 2, 3] - [3, 4]` and `difference` printed `[1, 2]`, and over strings printed `["x"]`.
- `Array#join`: confirmed. The probe printed `a,b,a` for `["a", "b", "a"].join(",")`, `xy` for `join` with no separator, and `1-2-3` for an array of integers.
- `Array#flatten!`: confirmed. The probe on `[[1, [2]], [3]]` printed `[1, 2, 3]`.
- `Array#compact`: confirmed. The probe on `[1, nil, 2, nil]` printed `[1, 2]`.
- `Array#transpose`: confirmed. The probe printed `[[1, 3], [2, 4]]` for integers and `[["a", "c"], ["b", "d"]]` for strings.
- `String#gsub with a hash`: confirmed. The probe `"a<b>&".gsub(/[<>&]/, "<" => "&lt;", ">" => "&gt;", "&" => "&amp;")` printed `a&lt;b&gt;&amp;`, and a string pattern with a hash printed `a+b`.
- `Kernel#sprintf`: confirmed. The probe printed `0A` for `%02X` of 10, `%FF` for `%%%02X` of 255, and `3:x` for `format("%d:%s", 3, "x")`.
- `Integer.sqrt`: confirmed. The probe printed `4` for 17 and `1000` for 1000000.
- `const_defined?`: confirmed. The probe, a module `Reader` that asks `self.class.const_defined?(:MAX)` and reads `const_get(:MAX)` for a class including a module `Limits` and for one that does not, printed `7`, `0`, `true`, `false`.

## Adoption judgments at the pin

Each place the plan lists, and each hand-written loop a search of `carat/` found for the other supports, read at 22c7b3d31bb98d5a77fa637f91d336e591135688 (the pin) against the supports confirmed above: adopted or left, with its reason. One place is adopted. The plan asks for a row that fails before each rewrite, and a rewrite that keeps the answers has no table row that can fail first (the joins print what the loops print, and a union keeps the order the loops keep), so the row is the group `adopt-places` of `tools/spinel_pin_test.sh`, which fails while the hand-written form of the adopted place stands, the one the plan names for this case; every existing row of the place stays as it is. No adoption raises the allocations of a benchmark scenario past ALLOC_BUDGET or SCENARIO_BUDGETS, adds a Spinel warning, or costs the runner's analysis a round past ANALYSIS_ROUNDS; a place that would is not made.

- `Keymap#group_key`: adopted, because `codes.join(" ")` is the one place where the support is plainly simpler (one line for a loop of seven), it keeps the answer (the decimal codes joined by a space, whose rows are the keymap's group names and the key hints), and it runs once per binding of a group or once per prefix a hint asks for, never per cell. The row that failed first: the group `adopt-places`, red while the loop stood.
- `BufferList#restore_recent`: left, because the loop stops at `RECENT_LIMIT` and normalizes each path before the test, so an array union would build the whole result and then cut it, and reads no simpler.
- `BufferWords`: left, because the single deduplicating append runs once per word of a buffer, and `words | [word]` builds an array for each, more allocations for the same one line.
- `JsonRpcLanguageGateway`: left, because each of `saved` and the published list is one `<<` guarded by `include?`, which a union does not shorten and allocates a new array to do it.
- `ListTree`: left, because the ignore filter of `walk` stops at the file limit, so a difference would filter every name of a directory the limit never reaches, on the finder's key path whose allocations are budgeted.
- `Explorer::Tree#visible`: left, because the test also reads the hidden-file flag per name, so a difference covers half of it and the loop stays.
- `VimPattern.escape`: left, because a `gsub` with a hash needs nine entries for the nine escaped bytes, which is no shorter than the one line of the test, and builds a match and a hash per search key.
- `Json#write_escape`: left, because it already uses `format` for the control bytes and the other branches are single appends of a literal, which a hash does not shorten.
- `FileUri.uri_of`: left, because it already uses `format("%%%02X", b)` and the loop is the byte test, not an escape the support replaces.
- `LinePainter#hex_digit`: left, because it answers a code point for `put_code`, and `format("%x", value)` builds a string for a painter that runs per cell, then needs `getbyte(0)`.
- `GlobalCommand#listed`: left, because it joins the lines of the marked rows read from the buffer by index, so a join needs the array of those lines built first, on a command that carries an undo transaction.
- `PrintCommandHandler`: left, because it appends the lines of a range read from the buffer by index, with the separator before each line after the first of the range, which a join needs an array of those lines for.
- `flatten!`, `compact`, and `transpose`: none found, because a search of `carat/` for a loop that flattens nested arrays, drops nils, or turns rows into columns finds none; `test/lint.rb` keeps `compact!` and `flatten!` in `LINES_MUTATORS` since the buffer's lines are never mutated in place.
- `Integer.sqrt`: none found, because no code of `carat/` takes a square root by hand.
- `const_defined?`: none found, because no module of `carat/` names a constant of a mixin through a splice.
- The notes and the conventions: unchanged, because none contradicts a supported method (`docs/spinel-notes.md` names no method of this list as unsupported).

## Earlier run at 5d4a2888 (superseded)

The tasks of the earlier run, kept as a record with their old IDs (their commits carry the scopes t1-1 to t5-5). Each was ticked then; the merge of main put its result back to main's, so each is delivered anew under the number after the arrow, or, for a review finding, left to a new review round.

- 1.1 (now 7.3): Pin SPINEL_REF at 5d4a28885c4a22bf633db91e758fa282afafa9c6 and move the pin test and its tools_test rows (test: sh tools/spinel_pin_test.sh pin). Reopened: the pin is the commit 7.2 records, not 5d4a2888, and lands only after 7.1 holds.
- 1.2 (now 7.4): Confirm at the new pin that Spinel's header generator is unchanged (test: sh tools/spinel_pin_test.sh header). Reopened: the generator is compared again at the new commit.
- 1.3 (now 9.2): Record the test-build and diagnose seconds at the new pin beside d6d4a5f0's (test: sh tools/spinel_pin_test.sh timing). Reopened: measured at the new commit; the 5d4a2888 figures (test-build over 600 s) are history.
- 1.4 (now 9.3): Record the SP_TIMING phase figures and the size of the generated C at both pins (test: sh tools/spinel_pin_test.sh baseline). Reopened: measured again beside main's figures, which the build-time sprints changed.
- 1.5 (now 9.1): Type the receivers of two-argument slices (test: sh tools/spinel_pin_test.sh poly-slice). Reopened: main typed ManifestCheck.check_actions since; the new commit decides which slices still fail the C compile.
- 2.1 (now 10.1): Recheck the dated facts of docs/spinel-notes.md at the new pin (test: sh tools/spinel_pin_test.sh facts). Reopened: the notes changed on main and are rechecked at the new commit.
- 2.2 (now 10.2): Recheck the open notes at the new pin (test: sh tools/spinel_pin_test.sh open-notes). Reopened: main's notes are rechecked at the new commit.
- 2.3 (now 10.3): Leave no note citing d6d4a5f0 as the pin (test: sh tools/spinel_pin_test.sh pin-cites). Reopened: main's notes cite d6d4a5f0 until the pin moves.
- 2.4 (now 10.4): Confirm the concurrency facts of docs/architecture.md at the new pin (test: sh tools/spinel_pin_test.sh concurrency). Reopened: confirmed at the new commit; main's lines name d6d4a5f0.
- 3.1 (now 11.1): Judge every workaround the notes name at the new pin (test: sh tools/spinel_pin_test.sh workarounds). Reopened: the judgments above were made at 5d4a2888, and main added uses since (Motions.add_start calls Position.sure).
- 3.2 (now 11.2): Drop Position.sure and its three calls and refuse it in lint (test: make test-one T=test/lint_class_methods.rb). Reopened: the removal went with the merge; judged again at the new commit.
- 3.3 (now 11.3): Fill the array of ListTree#walk and ListTree#visit in place (test: make test-one T=test/use_cases_plugin_files.rb). Reopened: ListTree is main's again.
- 4.1 (now 12.1): Confirm each named support with a reduced probe (test: sh tools/spinel_pin_test.sh support-probes). Reopened: the probes are rerun at the new commit.
- 5.1 (review, not renumbered, covered by 12.2): No task adopts the library support the proposal and sprint promise (test: sh tools/spinel_pin_test.sh adoptions).
- 5.2 (review, not renumbered): Missing space after = in `rest =action.start_with?` (test: make test-one T=test/lint_assignment_spacing.rb). The code it named is gone from main's ManifestCheck.
- 5.3 (review, not renumbered): test/lint_assignment_spacing.rb is appended after test/smoke_editor.rb, out of the list's sorted order (test: sh tools/spinel_pin_test.sh map-order).
- 5.4 (review, not renumbered): Task 3.3 leaves no row that fails if ListTree goes back to returning arrays (test: sh tools/spinel_pin_test.sh in-place-guard).
- 5.5 (review, not renumbered): Proposal says deferred.md stays as it is, but the change adds an entry to it (test: sh tools/spinel_pin_test.sh out-of-scope).
- Added in the reopening, now 12.2: adopt each support where it makes the code simpler; the earlier run adopted nothing and entered the task in the deferred file, which the merge dropped.

### The pin at 5d4a2888

Spinel's default branch was at 5d4a28885c4a22bf633db91e758fa282afafa9c6 (2026-12-11, "Merge PR #14698: File.readlines takes a nil separator and an Integer limit as IO#readlines does") when this delivery ran, found with `git ls-remote` on the Spinel repository; the sprint named 4e3d1a2b4 or a later one. `SPINEL_REF` pins that commit, in full, since `make spinel-rev` is the CI cache key. The old pin is d6d4a5f06dde0e9d452227096c5278f04d82596a.

The generator the vendored header comes from (`tools/gen_respond_to_tables.rb` and `tools/builtin_row_gen.rb` of Spinel) is byte for byte the one of d6d4a5f0, so `tools/spinel/gen_respond_to_tables.rb` needs no port, and `make spinel-header` at the new pin leaves `tools/spinel/spinel_rt_responds_generated.h` unchanged (no diff). The generator's comment records that, so the header group fails until it does.

### Workaround judgments at 5d4a2888

Each workaround the notes of `docs/spinel-notes.md` name, judged at 5d4a2888 by reverting it in the tree and running its rows (at `-O 0`, and at `-O 2` where a fill is involved) and the runner's analysis, or by a reduced probe compiled with Spinel from a scratch directory; removed or kept. A revert of the whole-program kind is judged by `make analysis-budget` on the runner alone (re-narrowing rounds), as the notes ask. The recheck of each note itself (task 2) is the probe it names; the lines below add the revert that decides the workaround.

- `Mode.visual_kind` (the guard returns, for the `when CONST` note): kept. The probe: the revert to `case mode when VISUAL` fails four rows of `test/domain_selection.rb` (49 passed, 4 failed: the kind of each mode, and `end_visual`'s kind), and a reduced pair of modules (`Mode::VISUAL` a Symbol, `Hi::VISUAL` an Integer) answers `none` for `when VISUAL` and `charwise` for `==`, so the folded `when` is still there.
- `KeyNotation` (the `when Key::` branches of `special_name`): kept as the case form, no guard return was ever needed. The probe: the reduced `when Key::CR` and `when Key::INSERT` branches beside a Symbol `INSERT` of another module answer `<CR>` and `<Insert>`.
- `Config#merge_runs` (fills the caller's array in place since d6d4a5f0): kept removed. The probe: a reduced `fill(q)` of an empty literal printed 2, and `test/domain_rc_parser.rb` passes.
- `HandleKey` (the empty queue the timeout hands to `dispatch`, which answers nothing): kept removed. The probe: the same reduced fill, and `test/editor_key_queue.rb` passes.
- `Utf8.boundary` (the guards before an offset `byteindex` or `byterindex`, in `MarkdownText`, `PluginApi::Paths`, and the others the sprint names): kept. The probe: `"é abc".byteindex("a", 1)` raises `IndexError` and from offset 0 answers 3, and `test/domain_utf8.rb` passes.
- `Utf8.lower` and the explorer tree's lower (the recase over ASCII letters for text with an illegal byte): kept. The probe: `"caf\xE9.md".downcase` raises `ArgumentError` at 5d4a2888, as CRuby's does, so the ASCII recase of such text stays.
- `public_class_method` (the lines of `Utf8` and `TerminalBackground`): kept removed, and refused by lint. The probe: a reduced module with two signed class methods, one called, prints no warning and answers the same with the line and without it.
- `Position.sure` (the never-nil helper for a nullable local): removed, task 3.2. The probe: with its three calls (`Motions.add_start`, two in `TextObjects.pair`) replaced by the nullable value, `test/editor_motions.rb` and `test/editor_text_objects.rb` pass, `make diagnose-one` of each reports `spinel-doctor: clean`, and `make analysis-budget` on the runner stays at 2 re-narrowing rounds (4 fixpoint rounds, 526 s of analysis on a shared host). No row can fail first, so, as the bump before did for `public_class_method`, the task's red commit is a lint rule that refuses the helper and its calls while they stand.
- Records with `super()` and writer stores (`Buffer`, `PluginEntry`, `Registers`, `Keymap`): kept. The probe: a reduced struct whose `super(a: 1, b: {}, c: [])` pins a `Hash[String, Integer]` and an `Array[String]` still fails to compile (`incompatible-pointer-types`: `sp_StrIntHash *` from `sp_StrPolyHash *`, `sp_StrArray *` from `sp_IntArray *`), while `super(a: 1)` with `self.b = {}` and `self.c = []` runs.
- `LineSplice` (and `Buffer`'s line array, `Keymap`'s roots: the empty literal typed `Array[Integer]`, not coerced into a member of another element type): kept. The probe: the same reduced struct, whose `[]` stays an `Array[Integer]` in a `super` call.
- `SPINEL_SLAB_HUGE` (the slab note): kept. The probe: `lib/sp_slab.c` of the checkout still releases chunks with `MADV_DONTNEED` (line 492) and marks arenas `MADV_HUGEPAGE` (lines 512 to 520) unless `SPINEL_SLAB_HUGE` is 0.
- `ListTree#listing` (the port's answer as the method's value, the empty list built in the rescue): judged gone and kept as the shorter form. The probe: with `listing` reverted to a local assigned the answer inside a `begin`, `make analysis-budget` on the runner stays at 2 re-narrowing rounds (520 s of analysis), so the widening is gone; the rescue form is no longer than the local form, so nothing is simpler to move to, and its comment no longer says the other form costs a round.
- `ListTree#walk` and `ListTree#visit` (return the array their caller assigns, for the empty-array note): removed, task 3.3, the one method of carat left that returned an array to be assigned. The probe: with both filling the caller's array in place and answering nothing, `test/use_cases_plugin_files.rb` (its `list_files` rows below nested directories, with an ignore list and a link) passes at `-O 0` and at `-O 2`. What guards it: guarded only by the existing rows of `test/use_cases_plugin_files.rb`, since both forms answer the same files at 5d4a2888, so no row or lint rule can tell the in-place fill from the returned array; the one that failed first was made by the red commit of task 3.3, a type test commit that edited `carat/use_cases/files/list_tree.rb` to fill a fresh array, which is out of line with the commit-type rule, and no further commit does the like.
- `CompletionPort` (the base answers a fresh request, the keymap's `find_node` and `unbind` walking from `root(mode)`): kept. The probe: the reduced raising base with a subclass defining the method twice, which the note's probe of task 2.2 answered right, does not reproduce the defect; only the whole-program build shows it, and a revert of the base is judged by `make diagnose`, which needs about half an hour at the new pin, so it stays until a reproduction exists.
- `AsyncPort#submit` (the private method that casts the task once, signed with the base): kept. The probe: the reduced base port with a runner and a double, called with an `IdleTask` from one caller and a `Marker` from another, compiled and answered right in all four pairings (task 2.2), so no reduced shape fails first and only a revert in the whole program could decide it.
- `SmokeEditorTest.plain_run` (a one-shot command through `Process.spawn` and `IO.pipe`, never `open3`): kept. The probe: `open3` compiles and prints `hi`, and `spinel-doctor` on it prints the `tmpdir.rb:84` warning (task 2.1), so the lint refusal of `open3`, `tmpdir`, and `tempfile` stays.
- The lint rules of `test/lint.rb` that enforce these notes: kept with their rows, except that task 3.2 adds the refusal of `Position.sure`.

Candidates left: none other than those above; the lint rules of the `super()`, `byteindex`, and `when CONST` notes follow their workarounds.

### Support probes at 5d4a2888

Each support the request names, confirmed at 5d4a2888 by a reduced probe compiled with Spinel from a scratch directory (`spinel $(spin flags) PROBE.rb -o PROBE`, then run), the same probes compiled with the shared toolchain of the main checkout at d6d4a5f0 for comparison. All printed the same at both pins and `spinel-doctor` on each reports `clean`, so no support is missing or wrong, and each support is confirmed.

- `Array#|`: confirmed. The probe `[1, 2, 3] | [3, 4]` and `union` printed `[1, 2, 3, 4]` at both pins.
- `Array#&`: confirmed. The probe `[1, 2, 3] & [3, 4]` and `intersection` printed `[3]`, and `intersect?` printed `true`.
- `Array#-`: confirmed. The probe `[1, 2, 3] - [3, 4]` and `difference` printed `[1, 2]`.
- `Array#join`: confirmed. The probe printed `a,b,a` for `["a", "b", "a"].join(",")`, `xy` for `join` with no separator, and `1-2-3` for an array of integers.
- `Array#flatten!`: confirmed. The probe on `[[1, [2]], [3]]` printed `[1, 2, 3]`.
- `Array#compact`: confirmed. The probe on `[1, nil, 2, nil]` printed `[1, 2]`.
- `Array#transpose`: confirmed. The probe on `[[1, 2], [3, 4]]` printed `[[1, 3], [2, 4]]`.
- `String#gsub with a hash`: confirmed. The probe `"a<b>&".gsub(/[<>&]/, "<" => "&lt;", ">" => "&gt;", "&" => "&amp;")` printed `a&lt;b&gt;&amp;`, and a string pattern with a hash printed `a+b`.
- `Kernel#sprintf`: confirmed. The probe printed `0A` for `%02X` of 10, `%FF` for `%%%02X` of 255, and `3:x` for `format("%d:%s", 3, "x")`.
- `Integer.sqrt`: confirmed. The probe printed `4` for 17 and `1000` for 1000000.
- `const_defined?`: confirmed. The probe, a module `Reader` that asks `self.class.const_defined?(:MAX)` and reads `const_get(:MAX)` for a class including a module `Limits` and for one that does not, printed `7`, `0`, `true`, `false`.

### Adoption judgments at 5d4a2888

Each place the sprint's fourth task lists, and each hand-written loop a search of `carat/` found for the other supports, read at 5d4a2888 against the support confirmed above: adopted or left, with its reason. None is adopted. The sprint asks for a row that fails before each rewrite, and every rewrite below keeps behavior: the escaped set of `VimPattern.escape` is the one Vim's magic mode reads, the joins print what the loops print, and a union keeps the order the loops keep, so no table row can fail first, and `tools/workflow.sh tdd` refuses a test that passes at its red commit. A grep of the source is refused too, so no pin-test group can stand in for the row. The places stay as they are and the sprint's task 4 is entered in `docs/sprints/deferred.md` with them, for a sprint that decides how a behavior-keeping rewrite is proven (for example a lint rule that refuses the hand-written form, as task 3.2 did for `Position.sure`).

- `BufferList#restore_recent` (the deduplicating append, `carat/domain/buffer_list.rb`): left, because the loop stops at `RECENT_LIMIT` and normalizes each path before the test, so an array union would build the whole result and then cut it, and reads no simpler.
- `BufferWords` (the single deduplicating append, `carat/domain/buffer_words.rb`): left, because it runs once per word of a buffer and `words | [word]` builds an array for each, more allocations for the same one line.
- `JsonRpcLanguageGateway` (`saved` and the published list, `carat/adapters/json_rpc_language_gateway.rb`): left, because each is one `<<` guarded by `include?`, which a union does not shorten and allocates a new array to do it.
- `ListTree` (the ignore filter of `walk`, `carat/use_cases/files/list_tree.rb`): left, because the loop stops at the file limit, so a difference would filter every name of a directory the limit never reaches, on the finder's key path whose allocations are budgeted.
- `Explorer::Tree#visible` (`carat/plugins/explorer/tree.rb`): left, because the test also reads the hidden-file flag per name, so a difference covers half of it and the loop stays.
- `VimPattern.escape` (`carat/domain/vim_pattern.rb`): left, because a `gsub` with a hash is shorter but builds a regexp match and a hash per search key, and no row can fail first.
- `Json#write_escape` (`carat/domain/json.rb`): left, because it already uses `format` for the control bytes and the other branches are single appends of a literal, which a hash does not shorten.
- `FileUri.uri_of` (`carat/domain/file_uri.rb`): left, because it already uses `format("%%%02X", b)` and the loop is the byte test, not an escape the support replaces.
- `LinePainter#hex_digit` (`carat/adapters/line_painter.rb`): left, because it answers a code point for `put_code`, and `format("%x", value)` builds a string for a painter that runs per cell, then needs `getbyte(0)`.
- `Keymap#group_key` (`carat/domain/keymap.rb`): left, because `codes.join(" ")` is the one place where the support is plainly simpler, and it keeps behavior, so no row can fail first; it is the first candidate of the deferred entry.
- `GlobalCommand#listed` and `PrintCommandHandler` (the newline-joined loops of `carat/use_cases/search/global_command.rb` and `carat/use_cases/ex/print_command_handler.rb`): left, because each joins the lines of a range read from the buffer by index, and a join needs the array of those lines built first; the same deferred entry.
- `flatten!`, `compact`, and `transpose`: none found, because a search of `carat/` for a loop that flattens nested arrays, drops nils, or turns rows into columns finds none; `test/lint.rb` keeps `compact!` and `flatten!` in `LINES_MUTATORS` since the buffer's lines are never mutated in place.
- `Integer.sqrt`: none found, because no code of `carat/` takes a square root by hand.
- `const_defined?`: none found, because no module of `carat/` names a constant of a mixin through a splice.
- The notes and the conventions: unchanged, because none contradicts a supported method (`docs/spinel-notes.md` names no method of this list as unsupported).
