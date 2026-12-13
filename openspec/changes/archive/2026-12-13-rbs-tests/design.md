# Design

## Context

The sprint file `docs/sprints/sprint.20261211T110411Z.md` has two tasks: sign every method of `test/`, `bench/`, and `bin/` and widen the lint rule to them (`rbs-lint-every-program`), and leave no widened slot or strict-rbs error starting there (`rbs-tests-unwidened`). Six themes, in order: the lint rule (1), the signing of the test programs by name group (2), the reasons and the docs (3), the widened slots (4), the scopes (5), and what is left with the figures (6); a start applies one theme.

## Decisions

- The toolchain (the user's decision, not asked again): the change is developed and measured on Spinel d6d4a5f0, the toolchain this worktree has; the bump to 5d4a2888 is held until every RBS sprint has merged, so every figure names its pin.
- Parallel sprints (the user's decisions of 2026-12-11 and 2026-12-12): rbs-use-cases (`carat/use_cases/`, `carat/ports/`), rbs-adapters (`carat/adapters/`, `carat/drivers/`), and rbs-domain (`carat/domain/`) run beside this one although the sprint file says it starts after the previous RBS sprint merges; rbs-foundations and rbs-plugins have merged. This change keeps to `test/`, `bench/`, and `bin/`, merges `origin/main` before the archive and before the push whenever main moved, and resolves a conflict test first (the guard's path lists, `docs/queue-feature.md`, the figures of `docs/spinel-notes.md`, the tools tests of rbs-foundations that the open sprints also fix for CI's shallow checkout); the design names below which figures were taken while the other sprints were open.
- What the zero covers (the user's decision of 2026-12-11, "Exclude Spinel's slots"): the widened slots and the `--strict-rbs` errors that carat's code controls and that start in `test/`, `bench/`, and `bin/`. The slots Spinel generates itself (the splat parameters `__condr` and `__condk`, a chain of unlocated notes, a value with no typed form) are left out by the rule of `classify` in `tools/spinel_warnings.sh`, never by a raised number; a slot an untyped caller in another sprint's paths starts is counted where it starts. What is left, with counts, is one entry of `docs/sprints/deferred.md`.
- The signing debt: the rule cannot read 410 programs the day it is widened, so `INLINE_RBS_DEBT` of `test/lint.rb` lists the prefixes of the programs not yet signed, and the lint rule reads everything else. The list only shrinks: a prefix with nothing left to sign fails lint until it is removed, so a batch of signing and its removal from the list are one change, and the last task empties the list and deletes the constant, which leaves the rule as the sprint asks (every Ruby file Spinel compiles). A path that is not under `carat/`, `test/`, `bench/`, or `bin/` is not read, as before.
- The order of the scopes: the scope task (5.2, 5.3) comes after the fixes, so every task's own `make test-one` stays green; until then a group of `tools/rbs_tests_test.sh` reads a compile's log with the guard's own rule (`tools/spinel_warnings.sh check`) against the paths of the group, as `tools/rbs_plugins_test.sh` does, and for `--strict-rbs` also fails an error whose text names a path of the programs. The red of each task is its group of that script, added with its test commit; a group that compiles uses the toolchain of `PREFIX`.
- The reasoned untyped of the programs: the count `UNTYPED_REASONS` (142) holds the library's and is not raised; the programs get a budget of their own (task 3.1), fixed when the debt is empty at the count then found, and only ever lowered. A table value or a block parameter that is genuinely mixed keeps `untyped` with its reason; a test of the refusal of a wrongly typed value keeps its untyped input with its reason.
- The measure of the unsigned: 1,616 defs and attrs of `test/`, `bench/`, and `bin/` have no signature on the base `d3a1a197` (412 of them `def self.main`, 1,199 other helpers of the test programs, 5 in `bench/keys.rb`; `bin/` and `test/runner/` hold none), against the 1,775 of the sprint file at planning; 60 `untyped` there have no reason.

## Baseline (before any change)

Measured on 2026-12-13 at d6d4a5f0 on main `d3a1a197` (the base of this change), the runner `test/runner/run_all.rb` compiled with `make widen-origins`, on four cores:

- widened slots: 3,073 (2,716 distinct); by origin: test side 1,329, carat 1,728, toolchain 16; 0 pins not applied or dropped; 23 builds of `an_elab_points`;
- slots whose chain starts in `test/`, `bench/`, or `bin/` (the guard's rule with those paths as the widening scope): 535, in 228 files of the origin list (the largest `test/editor_finder_groups.rb` 44, `test/plugins_tasks_cancel.rb` 23, `test/plugins_syntax_activate.rb` 23, `test/ports_async_cancel_raise.rb` 21, `test/lint.rb` 20); the rest of the test side's 1,329 is `carat/testing.rb`, `carat/test_support.rb`, and `carat/doubles/`, clean by rbs-foundations;
- analysis: 4 fixpoint rounds (47.9 s) and 2 re-narrowing rounds (4.3 s); the rows of `make build-baseline` are taken once at the end, before and after, in the section the figures task writes.

## The widened slots of the programs (theme 4)

Measured on 2026-12-13 at d6d4a5f0 on four cores, the runner compiled with `make widen-origins` and the log read with the guard's rule against `test/`, `bench/`, and `bin/` as the widening scope (the slots Spinel makes and the ones a signature declares untyped left out by `classify`):

- before: 82 slots start in 26 test programs, none in `bench/keys.rb` or `bin/carat.rb`, none in the domain, ports, config, json, testing, doubles, adapters, and lint tests; the 535 of the baseline above counted every slot whose chain begins in those directories, the ones Spinel makes included (1,663 in the runner) that the rule leaves out;
- the three groups with nothing to fix (4.1, 4.2, 4.3) and the group of the whole of `test/` (4.6) are closed by a search that finds nothing (`gone`): their command passes at the head and has no red commit to show, since no slot started there; the group of 4.6 holds because the fixes of 4.4 and 4.5 leave nothing, and it compiles the runner and one named test of each group (a domain test, an adapters test, a plugin test, an editor test, and the lint test);
- what started the 82: a `-> void` plugin method of a test double that ends in a call on the host or in an `if` or a `case` (the return widened though it is void), fixed by ending it in `nil` (29 methods); `FakeHost` of `test/plugins_syntax_activate.rb`, a subclass of `Host` handed whole to `activate` where the registry hands the base type (21 slots, the parameter of every `activate`), fixed by a helper typed as the base class; each subclass of `AsyncTask` handed whole to `submit`, where another kind meets it (the parameter of the override in `test/editor_finder_grep_cancel.rb`), fixed by one helper `as_task` typed as the base class per test that submits, found by compiling a small root of three tests in 42 s instead of the runner; a table of keys read from an untyped manifest (`manifest.bindings`) handed to `key_of`, fixed by reading the lines through `to_s`; the window answer of `open_scratch`, which the host leaves untyped, handed whole to `report_window`, fixed by reading its three fields;
- after: 0 start in the programs for the runner and for the named tests; the slot of the `submit` override that is left (the parameter `__cond0` of `submit` in `test/editor_finder_grep_cancel.rb`) starts at `carat/use_cases/plugins/git_requests.rb:77`, where a `ProgramJob` is handed whole to the port, and at `carat/doubles/fake_containers.rb:238`, so it is counted where it starts and rbs-use-cases fixes it (its branch wraps the call in `submit_job`); until that sprint merges, the guard of the Makefile fails on that one slot, since `carat/doubles/` is in its widening scope and the chain now ends there, while the chain used to end in a test program, outside the scope.

## Figures before and after the typing

Measured on 2026-12-13 at d6d4a5f0, the pin the Makefile names (the user's decision holds the bump to 5d4a2888 until every RBS sprint has merged, so every figure names its pin and none is taken at 5d4a2888), on four cores; the "before" tree is main as it was at `d3a1a197`, the base of this change, in a copy of its archive, and the "after" tree is this branch with main merged in.

- main merged in: 554a8cd08f84764a5c195b85b02c41f254045a5e
- Figures taken while the other sprints were open: the "before" rows are main at `d3a1a197`, when rbs-use-cases, rbs-domain, and rbs-adapters were still open, and the "after" rows are this branch with those three merged (`80ecfae1`, and the planning of `554a8cd0` after it), so a difference in the widened column, in the C bytes, or in the seconds is the typing of all four sprints together; only the column "starting in the programs" is this change's own (the slots whose chain starts in `test/`, `bench/`, or `bin/` by the guard's rule, 535 to 0 for the runner), and the figures of the other layers are in the designs of those sprints.

Rows of `make build-baseline` (one test is `test/editor_motions.rb`, the edit a comment line inserted after the first line of `carat/domain/buffer.rb` in a copy of the tree), each tree compiled alone on the machine, one compile after the other:

| pin | typing | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | before | one test | cold | 47 | 310 | 17616 | 7591 | 15153 | 36132 | 9367 | 20310754 | 1800 |
| d6d4a5f0 | before | one test | warm | 38 | 321 | 17851 | 7424 | 13987 | 35174 | 0 | 20310754 | 1800 |
| d6d4a5f0 | before | one test | edit | 35 | 285 | 15754 | 6554 | 13104 | 32389 | 604 | 20310756 | 1800 |
| d6d4a5f0 | before | runner | cold | 148 | 672 | 47925 | 16824 | 52552 | 112346 | 27852 | 65514603 | 3073 |
| d6d4a5f0 | before | runner | warm | 123 | 612 | 51396 | 17713 | 50670 | 115174 | 0 | 65514603 | 3073 |
| d6d4a5f0 | before | runner | edit | 123 | 642 | 49898 | 15687 | 50680 | 114394 | 500 | 65514605 | 3073 |
| d6d4a5f0 | after | one test | cold | 52 | 297 | 18789 | 7471 | 11587 | 35080 | 14811 | 20101125 | 1359 |
| d6d4a5f0 | after | one test | warm | 35 | 296 | 16848 | 6943 | 12293 | 32545 | 0 | 20101125 | 1359 |
| d6d4a5f0 | after | one test | edit | 39 | 292 | 19315 | 8526 | 12996 | 36025 | 701 | 20101129 | 1359 |
| d6d4a5f0 | after | runner | cold | 148 | 822 | 50774 | 17382 | 35772 | 97948 | 41114 | 65806122 | 2516 |
| d6d4a5f0 | after | runner | warm | 94 | 642 | 43529 | 15358 | 32912 | 86622 | 0 | 65806122 | 2516 |
| d6d4a5f0 | after | runner | edit | 96 | 629 | 44682 | 16304 | 32109 | 87557 | 407 | 65806126 | 2516 |

The slots per root, from the logs of `make widen-origins` of each root (the programs the groups of `tools/rbs_tests_test.sh` compile and measure): `widened` is the number of slots printed, `located in the programs` those located in a file of `test/`, `bench/`, or `bin/`, which the guard's `classify` counts as made by Spinel, declared untyped, started by a caller elsewhere, or starting there, and `starting in the programs` the slots whose chain starts in the three directories, which the guard fails (the guard's rule with those paths as the widening scope, over the whole log); what is left in the located column is the entry of `docs/sprints/deferred.md` that records them by kind.

| pin | typing | root | widened | located in the programs | starting in the programs |
| --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | before | bin/carat.rb | 1637 | 0 | 0 |
| d6d4a5f0 | before | bench/keys.rb | 1829 | 18 | 1 |
| d6d4a5f0 | before | test/runner/run_all.rb | 3073 | 1088 | 535 |
| d6d4a5f0 | before | test/domain_buffer.rb | 1062 | 1 | 0 |
| d6d4a5f0 | before | test/adapters_container_listing_deadline.rb | 1814 | 13 | 0 |
| d6d4a5f0 | before | test/plugins_tasks.rb | 1811 | 12 | 8 |
| d6d4a5f0 | before | test/editor_finder_groups.rb | 1850 | 35 | 0 |
| d6d4a5f0 | before | test/lint.rb | 42 | 12 | 12 |
| d6d4a5f0 | after | bin/carat.rb | 1183 | 0 | 0 |
| d6d4a5f0 | after | bench/keys.rb | 1384 | 14 | 0 |
| d6d4a5f0 | after | test/runner/run_all.rb | 2516 | 1010 | 0 |
| d6d4a5f0 | after | test/domain_buffer.rb | 731 | 2 | 0 |
| d6d4a5f0 | after | test/adapters_container_listing_deadline.rb | 1370 | 11 | 0 |
| d6d4a5f0 | after | test/plugins_tasks.rb | 1364 | 6 | 0 |
| d6d4a5f0 | after | test/editor_finder_groups.rb | 1409 | 35 | 0 |
| d6d4a5f0 | after | test/lint.rb | 46 | 22 | 0 |

- Reasoned untyped in test/, bench/, and bin/: 0 before, 363 after
- Analysis of the runner: before 98.4 s, fixpoint 4 rounds and re-narrowing 2 rounds; after 80.0 s, fixpoint 9 rounds and re-narrowing 1 round, each compile of the runner alone with `make widen-origins` and `SP_TIMING=1` (the fixpoint 50.1 s before and 32.8 s after, the re-narrowing 4.6 s and 2.2 s); the compile of the same runner beside seven others on the four cores took 119.6 s, so a figure of seconds depends on the load and the rounds do not. The re-narrowing rounds went from 2 to 1 and stay inside the budget of `make analysis-budget` (2), while the fixpoint went from 4 rounds to 9; the seconds cannot be told apart from the typing the other sprints did to the library, so nothing here claims the programs' share of them.
- The reasoned untyped of the programs: none counted before (at `d3a1a197` no program carried a reason and 60 `untyped` there had none), 363 after, the budget `PROGRAM_UNTYPED_REASONS` of `test/lint.rb`, which only goes down; the rise is the reasons the signing wrote, not an untyped added.
