# Design

## Context

The sprint file `docs/sprints/sprint.20261211T110416Z.md` has two tasks: turn `--strict-rbs` and the `--warn-widen` failure on for the whole program in every compile (`rbs-strict-everywhere`), and record what full RBS coverage won back and say the rule in the conventions and the notes (`rbs-coverage-figures`). Three themes, in order: the guard (1), the compiles that carry the flags and the probes (2), the docs and the figures (3); a start applies one theme.

## Decisions

- The toolchain (the user's decision, not asked again): the change is developed and measured on Spinel d6d4a5f0, the toolchain this worktree has; the bump to 5d4a2888 is held until after compile-root-cause, so every figure names its pin. Every other RBS sprint has merged (rbs-tests, `a1c3f2f7`, last), and so have build-repeats (#404) and the root-cause plan (#405): no other delivery runs.
- The root-cause refusal (the user's decision, not asked again): the council found that the runner's `--strict-rbs` refusal, which made the guard compile it again without the flag, was probably caused by `test/plugins_git_docs.rb:60` and `test/plugins_containers_table.rb:61` handing `manifest.bindings` (untyped in `Manifest`, `carat/plugin_api.rb:59`) to `key_of`; typing it is task 3 of compile-root-cause, not this sprint's. Measured on 2026-12-13 at d6d4a5f0 on main `a1c3f2f7`: no compile is refused. `bin/carat.rb`, the runner (`-c -O 0` and the development compile of `make test-build`, `--incremental`), `bench/keys.rb`, `bin/carat-gen-config.rb`, and `make test-one` of those two tests all pass `--strict-rbs` with no error (rbs-tests typed the call sites that fed `key_of`), so no row of this sprint needs that typing and none is relaxed. The one program refused is `tools/spinel/gen_respond_to_tables.rb`, task 2.1.
- No scope: `RBS_WIDEN_SCOPE` and `RBS_STRICT_SCOPE` leave the Makefile, and the Makefile refuses a make run that sets either (an environment variable or a command-line one), so nothing can narrow a build silently. In `tools/spinel_warnings.sh` the strict scope and the second compile without the flag are gone: Spinel refuses the whole compile on any error and writes nothing, so a refused compile is a failed build, named by its errors, and the runner is analyzed once. The widening scope stays in the script only behind an explicit counting mode, `check --count-scope LABEL FILE...`, which the tools tests and the measuring groups of the layer scripts (`rbs_*_test.sh`) pass to count what starts in a layer; `check` without the flag and `run` ignore `RBS_WIDEN_SCOPE` whatever the environment holds (set, empty or not), so a script run by hand with the variable set (`tools/rbs_probes.sh`, `tools/generators_check.sh header`, `tools/analysis_budget.sh`, `tools/widen_origins.sh`) is still the whole program. A refused compile of `tools/widen_origins.sh run` prints its errors once: the guard's `check` prints them, and the tail of the log that follows leaves out the lines the guard printed (task 4.6). `tools/build_baseline.sh run` passes the flag only when `BASELINE_COUNT_SCOPE=1` is set, which the before rows below set with the scope; nothing else reads the variable, and no make target sets either. The measuring groups pass only `RBS_WIDEN_SCOPE`: the guard reads no strict scope, so each of their strict checks looks for a `--strict-rbs` error anywhere in the root and says so in its label.
- What fails, and what does not: every widened slot fails except (a) the splat parameters and the chains Spinel makes itself, (b) the slots of a signature that says `untyped` with its reason (lint holds those), as before, and (c) a slot born in a file bundled with the toolchain, a path under `lib/spinel/` (the builtins and the packages of the installed Spinel, e.g. `builtins/process_detach.rb`, `builtins/enumerable.rb`, `packages/pty/pty.rb`): carat's code does not control them, so they are counted apart with the slots Spinel makes ("made by Spinel"), and one entry of `docs/sprints/deferred.md` records them with their counts. A chain whose last located note is in the bundled file starts there. The path is anchored to the toolchain: it is absolute, and it holds `lib/spinel/` outside the repository root, or under the root's `tmp/` (the default toolchain prefix); a relative path, a path in the repository outside `tmp/`, and a `lib/spinel/` that lies only above the root (a checkout under `/x/lib/spinel/`) are carat's own code, so their slots fail. A `--strict-rbs` error always fails, located or not.
- The roots measured (every program Spinel compiles has a root among them, or is compiled by the runner): `bin/carat.rb`, `test/runner/run_all.rb` (every test program), `bench/keys.rb`, `bin/carat-gen-config.rb`, `tools/spinel/gen_respond_to_tables.rb`, and a named test of each group; the 410 test programs are not compiled one by one (about 40 s each, four hours), the runner holds all of them and a widened slot a test starts is in the runner's log.
- Before the scope went (the base `a1c3f2f7`, `-c -O 0`, `--warn-widen --strict-rbs`): `bin/carat.rb` 1,183 slots, 1 outside the scope (`process_detach.rb`, bundled); the runner 2,514 slots, 9 outside the scope, all in the toolchain (`process_detach.rb`, `pty.rb`, `enumerable.rb`); `bench/keys.rb` 1,384 and 1 outside, the same bundled file (those counts left out the slots Spinel makes itself, which the scope never failed; counted by the origin of the chain alone, as task 3.2 does, the toolchain's files hold 2, 16, and 2 of them, see the deferred entry); `bin/carat-gen-config.rb` 0; 0 `--strict-rbs` errors in each; `tools/spinel/gen_respond_to_tables.rb` 0 slots and 6 errors, which the scopes (no path of `tools/`) counted and never failed, and which the guard would compile again without the flag for. The runner's `make test-build` shows no "compiling again" line at this base.
- The probes (task 2.3): two Ruby files under `tools/probes/` (not `test/`, which the runner compiles), one that widens a parameter to `untyped` and one that hands a call the wrong type, compiled by a Makefile target through the Makefile's `RBS_FLAGS` and the guard; `make tools-test` runs it and fails unless each probe fails and a clean third probe passes, so a flag dropped from `RBS_FLAGS`, a scope that comes back, or a guard that counts instead of failing turns the check red. The probes need `spinel` on the path, which CI installs only when the checks run: `make tools-test` also runs on a documentation-only change, with no toolchain (`tools/ci_scope.sh`), so `tools/rbs_probes.sh` exits 2 with a message that names the missing compiler (a red check exits 1, so a missing compiler is never read as a probe that fails the guard), and `make tools-test` passes `--skip-missing`, which prints that the probes were skipped and exits 0; `make rbs-probes` run by hand has no flag and fails. A failing probe passes only when the guard printed a line of Spinel's own report for it, so a compiler that dies without a report cannot make it pass either (task 4.5).
- The analysis budget: at d6d4a5f0 both roots need 1 re-narrowing round (`bin/carat.rb` 1 round, 0.7 s; the runner 1 round, 2.1 s, 9 fixpoint rounds; the section "Figures before and after the typing"), so `ANALYSIS_ROUNDS` goes from 2 to 1, by a row that fails at 2 (task 3.4); `ANALYSIS_MS` (45,000, a warning) is not touched: the runner's analysis takes 74 to 77 s on four cores and the figure is machine dependent, so tightening it would only produce a warning; the ratio bounds are not touched either.

## Figures before and after the typing

Measured on 2026-12-13 at d6d4a5f0, the pin the Makefile names: the user's decision holds the bump to 5d4a2888 until after compile-root-cause, so every figure names its pin and none is taken at 5d4a2888 (the figures of the bump's own delivery, the runner's fixpoint 349 s against 58 s, are the sprint file's, and not repeated here). The "before" tree is main as rbs-foundations began from it (`506ea9c8`, no layer typed, extracted from its archive in a directory outside the worktree) and the "after" tree is this branch with every other RBS sprint merged; so a difference is the typing of all seven RBS sprints together, not this change's alone: this change itself typed one program, the header generator (2 widened slots in the before tree, none after, and the 6 `--strict-rbs` errors the sprint found in it at its base), and turned the guard on everywhere.

- main merged in: a1c3f2f7c410b02b3325907ed760cc6942ce5a59
- Figures taken while the other sprints were open: none; rbs-tests (`a1c3f2f7`) merged last of the RBS sprints, then build-repeats and the root-cause plan, and no other delivery ran on the machine, each tree compiled alone, one compile after the other, on four cores.

Rows of `make build-baseline` (one test is `test/editor_motions.rb`, the edit a comment line inserted after the first line of `carat/domain/buffer.rb` in a copy of the tree). The after rows are `make build-baseline` of this branch, whose flags carry `--warn-widen --strict-rbs` through the guard; the before rows are the same script of this branch run in the before tree with the flags `-O 0 --incremental --warn-widen`, no `--strict-rbs` (the before tree contradicts its signatures, and Spinel refuses a compile for one) and the guard's widening narrowed to nowhere (`BASELINE_COUNT_SCOPE=1 RBS_WIDEN_SCOPE=nowhere/`, which `check --count-scope` reads) so it counts the slots and does not fail on them. `wall s` is seconds, the phases are milliseconds, and `widened` the lines `--warn-widen` printed.

| pin | typing | compile | cache | wall s | frontend | an_* | analysis | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened | peak MB |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | before | one test | cold | 41 | 317 | 16236 | 28609 | 6853 | 12604 | 32160 | 6670 | 20308522 | 2006 | 693 |
| d6d4a5f0 | before | one test | warm | 34 | 305 | 16155 | 28937 | 6733 | 12988 | 32386 | 0 | 20308522 | 2006 | 693 |
| d6d4a5f0 | before | one test | edit | 36 | 310 | 15976 | 29235 | 6745 | 13425 | 32655 | 572 | 20308524 | 2006 | 695 |
| d6d4a5f0 | before | runner | cold | 134 | 693 | 46463 | 93583 | 16113 | 48047 | 105760 | 20416 | 65196184 | 3311 | 1497 |
| d6d4a5f0 | before | runner | warm | 113 | 782 | 44693 | 91981 | 15949 | 48128 | 104696 | 0 | 65196184 | 3311 | 1497 |
| d6d4a5f0 | before | runner | edit | 119 | 664 | 47038 | 97303 | 16990 | 51253 | 110650 | 411 | 65196186 | 3311 | 1502 |
| d6d4a5f0 | after | one test | cold | 35 | 302 | 15155 | 23024 | 7029 | 8039 | 26463 | 6480 | 20102496 | 1359 | 682 |
| d6d4a5f0 | after | one test | warm | 31 | 286 | 16165 | 25532 | 6720 | 9604 | 28852 | 0 | 20102496 | 1359 | 682 |
| d6d4a5f0 | after | one test | edit | 31 | 296 | 16294 | 25254 | 6853 | 9176 | 28394 | 591 | 20102500 | 1359 | 687 |
| d6d4a5f0 | after | runner | cold | 118 | 606 | 43537 | 75953 | 16467 | 33125 | 88177 | 21361 | 65453671 | 2514 | 1486 |
| d6d4a5f0 | after | runner | warm | 96 | 649 | 45947 | 76676 | 16430 | 31530 | 88012 | 0 | 65453671 | 2514 | 1486 |
| d6d4a5f0 | after | runner | edit | 94 | 652 | 44388 | 73577 | 16805 | 29985 | 84927 | 417 | 65453675 | 2514 | 1483 |

The slots per root, from one compile of each (`-c -O 0 --warn-widen`, with `--strict-rbs` after only) read with the guard of this branch, the whole program and no scope: `widened` is the lines printed, `failing the guard` the slots it fails (a slot whose chain starts in carat's own code, wherever it is located), `made by Spinel` the ones it counts apart because Spinel makes them (the splat parameters, a synthesized node, a value with no typed form, and the ones born in the toolchain's bundled files), `declared untyped` the ones of a signature that says `untyped` with its reason, and `born in a bundled file` the ones of the second kind whose chain starts under `lib/spinel/`, which the deferred entry records. The widened total cannot reach 0 while Spinel makes slots itself (1,650 of the runner's), so what goes to 0 is the failing column, the count the sprint asks of every root: it was 297 of the 1,171 widened slots of `test/domain_buffer.rb` (the sprint file's 1,169 was the planning count) and 1,075 of the runner's 3,311.

| pin | typing | root | widened | failing the guard | made by Spinel | declared untyped | born in a bundled file |
| --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | before | bin/carat.rb | 1811 | 449 | 1017 | 209 | 2 |
| d6d4a5f0 | before | bin/carat-gen-config.rb | 1 | 1 | 0 | 0 | 0 |
| d6d4a5f0 | before | bench/keys.rb | 2040 | 467 | 1178 | 221 | 2 |
| d6d4a5f0 | before | tools/spinel/gen_respond_to_tables.rb | 2 | 2 | 0 | 0 | 0 |
| d6d4a5f0 | before | test/runner/run_all.rb | 3311 | 1075 | 1652 | 349 | 16 |
| d6d4a5f0 | before | test/domain_buffer.rb | 1171 | 297 | 561 | 209 | 1 |
| d6d4a5f0 | before | test/adapters_container_listing_deadline.rb | 2018 | 468 | 1162 | 228 | 2 |
| d6d4a5f0 | before | test/plugins_tasks.rb | 2015 | 473 | 1155 | 228 | 2 |
| d6d4a5f0 | before | test/editor_finder_groups.rb | 2068 | 479 | 1186 | 236 | 2 |
| d6d4a5f0 | before | test/lint.rb | 46 | 16 | 0 | 30 | 0 |
| d6d4a5f0 | after | bin/carat.rb | 1183 | 0 | 995 | 163 | 2 |
| d6d4a5f0 | after | bin/carat-gen-config.rb | 0 | 0 | 0 | 0 | 0 |
| d6d4a5f0 | after | bench/keys.rb | 1384 | 0 | 1154 | 174 | 2 |
| d6d4a5f0 | after | tools/spinel/gen_respond_to_tables.rb | 0 | 0 | 0 | 0 | 0 |
| d6d4a5f0 | after | test/runner/run_all.rb | 2514 | 0 | 1650 | 750 | 16 |
| d6d4a5f0 | after | test/domain_buffer.rb | 731 | 0 | 540 | 165 | 1 |
| d6d4a5f0 | after | test/adapters_container_listing_deadline.rb | 1370 | 0 | 1144 | 178 | 2 |
| d6d4a5f0 | after | test/plugins_tasks.rb | 1364 | 0 | 1139 | 178 | 2 |
| d6d4a5f0 | after | test/editor_finder_groups.rb | 1409 | 0 | 1168 | 186 | 2 |
| d6d4a5f0 | after | test/lint.rb | 44 | 0 | 0 | 44 | 0 |

The phases the bump regressed, of the runner compiled cold (the rows above), in seconds at d6d4a5f0: `analysis` is the whole of Spinel's analysis, `analysis_fixpoint` its fixpoint, `infer_param_types_settle` and `infer_write_types` the two passes that made most of the bump's fixpoint (called 19 and 26 times before the typing, 12 and 16 after), and `an_late_widen` and `an_method_backstops` the late widening and the method backstops.

| pin | typing | phase | seconds |
| --- | --- | --- | --- |
| d6d4a5f0 | before | analysis | 93.6 |
| d6d4a5f0 | after | analysis | 76.0 |
| d6d4a5f0 | before | analysis_fixpoint | 48.0 |
| d6d4a5f0 | after | analysis_fixpoint | 33.1 |
| d6d4a5f0 | before | infer_param_types_settle | 8.2 |
| d6d4a5f0 | after | infer_param_types_settle | 5.4 |
| d6d4a5f0 | before | infer_write_types | 10.7 |
| d6d4a5f0 | after | infer_write_types | 7.2 |
| d6d4a5f0 | before | an_late_widen | 4.5 |
| d6d4a5f0 | after | an_late_widen | 4.5 |
| d6d4a5f0 | before | an_method_backstops | 5.0 |
| d6d4a5f0 | after | an_method_backstops | 3.2 |

- Analysis of the runner: before 93.6 s, fixpoint 4 rounds and re-narrowing 2 rounds; after 76.0 s, fixpoint 9 rounds and re-narrowing 1 round, each cold compile alone (the fixpoint 48.0 s before and 33.1 s after, the re-narrowing 4.4 s and 2.1 s); the typing took a fifth of the analysis away, with more fixpoint rounds each cheaper, and `an_late_widen` did not move, since it works on what Spinel itself makes. The re-narrowing went from 2 rounds to 1, which `ANALYSIS_ROUNDS` now holds (task 3.4).
- Analysis of bin/carat.rb: before 27.3 s and re-narrowing 2 rounds; after 25.2 s and re-narrowing 1 round, each compile alone (the fixpoint 12.2 s with 3 rounds before and 9.3 s with 7 after, the re-narrowing 1.5 s and 0.7 s).
- The seconds are those of this machine on 2026-12-13 and move with its load (the cold, warm, and edit rows of one tree run the same analysis and differ by up to 6 percent), so the figures that compare are the widened and failing counts, the rounds, and the C bytes; the figures at 5d4a2888 of the phases the bump regressed (the runner's `infer_param_types_settle` 120 s and `infer_write_types` 116 s, `an_late_widen` 72.9 s, `an_method_backstops` 51.4 s) wait for the bump's own delivery, which this change does not take.

## Tests

`tools/rbs_strict_test.sh` holds the groups of this change: `guard`, `once`, `runner-once`, `header`, `measures`, `probes`, `wired`, `docs-rule`, `deferred`, `figures`, `tighten`, `anchor`, `ignore`, `strict-var`, `profile`, `no-spinel`, `once-report`, `deferred-where`, `design-groups`, `classify-note`, `notes-scope`, and `notes-wherever`. The groups that need no compile have a case in `tools/tools_test.sh`. A group that compiles uses the toolchain of `PREFIX`, as the Makefile does.
- `make profile` (task 4.4, a review finding): the profiling build of `bench/keys.rb` is a compile of carat's like `make bench`, so it goes through the guard with `$(RBS_FLAGS)` and its output is the variable `PROFILE_BIN` (default `build/profile/keys`, which the tests point away from the tree); only `spin install` and `spin pack`, which take no compiler flags, stay outside, and the docs list `profile` among the compiles that carry both flags.
