# Design

## Context

The sprint file `docs/sprints/sprint.20261211T110410Z.md` has five tasks: the baseline target (`build-baseline-target`), the widening origins (`rbs-widening-origins`), the scoped guard (`rbs-scoped-guard`), the reasons on untyped (`rbs-untyped-reasons`), and the typed test helpers (`rbs-test-helpers`). Five themes, one per task, in that order; a start applies one theme. Theme 5 was reshaped on 2026-12-11 by the user's answer above: its tasks 5.1 and 5.2 change the guard (a slot counts where it starts; the slots Spinel makes are named and left out), 5.3 to 5.6 name the paths and type them, 5.7 records what is left for the other sprints, 5.8 the figures.

## Decisions

- The toolchain (the user's decisions of 2026-12-11, not asked again): the sprint is developed on the toolchain this worktree has, Spinel d6d4a5f0, the faster pin. The user then decided to hold the Spinel bump to 5d4a2888 until every RBS sprint has merged, so main still pins d6d4a5f0 when this change archives: the figures are measured and recorded at d6d4a5f0, and the figures already taken at 5d4a2888 stay as extra rows that name their pin. Before the archive the branch still merges origin/main; if main's `SPINEL_REF` were 5d4a2888 by then, `tmp/.toolchain` of this worktree would become a link to the installed 5d4a2888 toolchain of the bump's delivery (`/home/user/carat/tmp/.deliver-spinel-bump-three/tmp/.toolchain`) and the measurements would run again there. Every failure or warning a pin shows is fixed in carat's code, never by an older pin or a raised budget. The rows of task 1 and the counts of task 2 were taken at both pins from the start.
- Where a widened slot starts (task 5, the user's answer of 2026-12-11 to the question this sprint stopped on, option (a)): every widened slot and strict-rbs error that carat's code controls and that starts in `carat/testing.rb`, `carat/test_support.rb` or `carat/doubles/` is typed away, to zero. The slots Spinel generates itself (the splat parameters `__condr` and `__condk`, and any other slot no signature in carat can name) are left out of the guard's count by a rule in the guard that names that kind of slot, never by a raised number or an allowance. A slot located in these paths but started by an untyped caller elsewhere (`test/`, a layer) belongs to the sprint that owns the caller: the guard counts it where it starts. The Spinel-made slots and the caller-started ones, with their counts per root and pin and the callers, are one entry of `docs/sprints/deferred.md`, for compile-root-cause and for the sprints that own those callers. The same rule applies to the layer sprints that follow.
- Where the rows come from (task 1): `tools/build_baseline.sh`. It copies the tree (without `.git`, `build`, `tmp`, and `dist`) into `build/baseline/tree` and runs every compile there, so the one-line edit of `carat/domain/buffer.rb` (a comment line inserted after its first line, which moves every line number of the file and so every unit that holds one of its methods) is made in the copy, never in the worktree, and `spin flags` names the copy's include path. Each root gets a `SPINEL_CACHE_DIR` of its own under `build/baseline`, empty for the cold compile and the same for the warm one and the edit one, so the shared `build/spinel-cache` is untouched. The compile is `spinel $(spin flags) ROOT -O 0 --incremental --warn-widen -o OUT` with `SP_TIMING=1`, the flags of `make test-one` and `make test-build` (`DEV_FLAGS`) and `--warn-widen`, one of the two checks the guard of task 3 puts on every compile; the baseline does not carry `--strict-rbs`, which refuses a compile that holds an error anywhere (see The scoped guard), so its rows stay the rows of a compile that finishes.
- The columns are those of the bump's table in `docs/spinel-notes.md`: pin (the first eight digits of `spinel -v`, so a row names the toolchain that ran it, not the Makefile's pin), compile (`one test` or `runner`), cache (`cold`, `warm`, `edit`), wall seconds, then milliseconds from the phase report: `frontend`, the sum of every `an_` phase, `an_cls_facts`, `analysis_fixpoint`, `codegen_program`, `cc_compile`; then the C bytes and the `--warn-widen` count. C bytes come from the compile itself: `SPINEL_SKIP_BUILD_IF` names a script that Spinel runs with the generated C's path before the C compiler, which records the size and answers 1 so the build goes on, so no second analysis is spent on `-c`.
- The test of the table (`tools/build_baseline_test.sh`) feeds a stub toolchain a fixed report, a fixed warning stream, and a C file of known size, and checks every column of the row, the sequence of compiles, the cache directories, the copy, and that the worktree is unchanged.
- The widening origins (task 2) are read from the notes of `--warn-widen`: a slot's origin is the file of the last located note of its chain (the value's "born here" hop), the slot's own file when the chain is untraced; a path under `test/`, `carat/testing.rb`, `carat/test_support.rb`, and `carat/doubles/` is the test side, any other path of carat (`carat/`, `carat.rb`, `bin/`, `bench/`) is carat's own, and a path outside the repository (the toolchain's builtins) is the toolchain's.
- `--strict-rbs` (task 3): in Spinel's source at both pins the check reports `spinel: FILE:LINE: --strict-rbs: ...` and the compile fails afterwards (`collect_mode` is always on, so the first error does not exit); the delivery confirms it by running it and records it here with the seconds each flag adds.
- Review findings are applied test first as the contributor's rules say; each is a `[review]` task of `tasks.md`.
- The review of round 1.1 (tasks 6.1 to 6.5): `make tools-test` now runs the groups origin and unplaced of `tools/rbs_guard_test.sh` and scopes, deferred and figures of `tools/rbs_helpers_test.sh` (testing and doubles compile with the real toolchain and stay with `make check`), and `tools/rbs_review_test.sh wired` fails when a group of the three RBS tests has no case there; `Testing#table` and `Testing#cases` read the label and the expected value of a row before the block runs, so a table run inside a block leaves them alone (`test/testing_nested_table.rb`); `make install` and `make pack` are named in The scoped guard as outside it, since the two spin commands behind them take no flags; two comments of the tools were reworded. A full `make tools-test` then showed three tests broken by earlier tasks of this change: `tools/build_baseline_test.sh` target and design counted the command and the table that task 5.8 repeats in docs/spinel-notes.md and in the design (task 6.6: the design groups read their own section, the note says the baseline rows), and `tools/backlog_sweep_test.sh gateway-comments` found three `# @rbs` pins whose reason from task 4.3 ran past 80 columns (task 6.7), and the comment of `classify` in `tools/spinel_warnings.sh` ran past 76 (task 6.8).
- The review of round 1.2 (task 7.1): `tools/build_baseline.sh run` ran `rm -rf` on BASELINE_DIR as given, so `make build-baseline BASELINE_DIR=` (the root of the checkout plus a slash) or `BASELINE_DIR=..` deleted the working tree or its parent, a quote or dollar sign in it was run as shell by the hook script that holds it, and a BASELINE_EDIT holding `..` made the one-line edit write outside the copy. `run` now refuses, with status 2 and a line `build-baseline: refusing DIR` or `refusing EDIT` before it removes or writes anything: a DIR that is empty, holds a character outside `A-Za-z0-9._/-`, holds a `..` component, equals the tree or contains it, or lies inside the tree anywhere but under `build/` or `tmp/` (`BASELINE_DIR=carat` would delete the code); and an EDIT that starts with `/` or holds a `..` component. The hook script also holds the directory in single quotes, so a checkout path with a space or a quote cannot break it. The group refusals of `tools/build_baseline_test.sh` shows each refusal in a throwaway tree and that a plain directory under `build/` still runs (outside the tree, task 9.1 refuses it).
- The review of round 1.3 (tasks 8.1 and 8.2): the check of task 7.1 let `BASELINE_DIR=build`, `build/`, `tmp`, `tmp/`, and `tmp/.toolchain` through, since the trailing slash of the canonical path satisfied the `build/*` and `tmp/*` arms, so `make build-baseline BASELINE_DIR=tmp` would have removed the toolchain, the Spinel checkout, and every delivery worktree, and `BASELINE_DIR=build` the shared compile cache. `check_values` now requires DIR to lie strictly below `build/` or `tmp/`, with at least one more component, and refuses a first component under `tmp/` that starts with a dot (`.toolchain`, `.spinel`, and the `.deliver-*` worktrees); the group bare-dirs of `tools/build_baseline_test.sh` holds a refuse row for each of them. The bullet of `docs/spinel-notes.md` on the typed test helpers named the row of `Testing#table` `@row`, the name the commit that renamed it to `@table_row` records as the defect; it names `@table_row` now (group notes-row of `tools/rbs_review_test.sh`).
- The review of round 1.4 (task 9.1): `check_values` refused a DIR that is the tree, holds it, or lies in it outside `build/` and `tmp/`, but an absolute DIR outside the tree matched none of those arms, so `make build-baseline BASELINE_DIR=/usr` (or a mistyped absolute path, as root) removed that directory before any compile, and the EXIT trap removed `tree` and `cache-*` in it again. `check_values` now refuses every DIR, absolute or not, that does not lie strictly below the tree's `build/` or `tmp/` (the same rule for the path as given and for its physical path, so a link out of `build/` is refused too); the earlier statement that a plain directory outside the tree still runs no longer holds. The group outside-dirs of `tools/build_baseline_test.sh` refuses stand-ins for `/etc`, `/usr`, a library directory, a root directory, and a directory under the system temporary directory, all inside its own work directory so the red run removes nothing of the system, asserts each keeps its file, and runs an absolute DIR below the tree's `build/`. I chose the strictly-below rule of the finding's first fix over a marker file, since it needs no state and leaves one rule for relative and absolute values.
- The review of round 1.5 (tasks 10.1 to 10.3): `check_values` resolved DIR with `pwd -P` only when DIR existed, so a symlink planted in `build/` or `tmp/` and a DIR below it that did not exist yet (`build/lnk/foo`) passed the check and `run` then wrote the copy of the tree through the link; `check_values` now resolves the deepest existing ancestor of DIR with `pwd -P`, appends the components that do not exist, and refuses a dangling link, and group `symlink-dirs` plants the links and checks that nothing is removed or written through them; group `outside-dirs` of `tools/build_baseline_test.sh` had no case in `tools/tools_test.sh`, so it has one now, and group `wired-more` of `tools/rbs_review_test.sh` fails when a group of `tools/build_baseline_test.sh`, `tools/widen_origins_test.sh`, or `tools/untyped_reasons_test.sh` has no case there; the comment of `check_values` and the comments of its test were re-wrapped within 76 columns, one sentence to a clause (group `baseline-wrap`).
- The review of round 1.6 (tasks 11.1 and 11.2): `run` of `tools/build_baseline.sh` checked the shape of EDIT but not what it is, so an EDIT that is a symlink in the tree, or has a symlink among its directories, was kept by `cp -R` in the copy and the one-line edit was written through it into the file it points to, which can be the file of the worktree; `check_values` now refuses an EDIT with a symlink among its components, and group `symlink-edit` of `tools/build_baseline_test.sh` plants links to a file outside the tree and to one inside it and checks that both stay as they were. The comment above the RBS helper cases of `tools/tools_test.sh` said the groups testing and doubles of `tools/rbs_helpers_test.sh` are left to make check, which runs no such group; it now says they compile with the real toolchain, that the guard every compile carries holds the same rule (both scopes name the helpers), and that the two groups are run by hand (group `helpers-comment` of `tools/rbs_review_test.sh`). I chose the comment over a new stage of `CHECK_STAGES`, since a stage would compile the runner a second time for a rule the guard already fails on.

## Risks

- Wall times depend on the machine and on the other deliveries that share its four cores; a row is a measurement of its session, and the analysis milliseconds, the rounds, the C bytes, and the widened count are the figures that compare.
- The merge of main with the bump touches `test/lint.rb`, `test/lint_class_methods.rb`, `docs/spinel-notes.md`, the Makefile's `SPINEL_REF`, and a few tests: the notes this change adds go to the end of their sections to keep that merge small.

## Baseline rows

The rows of `make build-baseline` before any typing, on the tree of main at 506ea9c8 with this change's tools, on four cores shared with the other deliveries running that day (2026-12-11), one test being `test/editor_motions.rb` and the edit being a comment line inserted after the first line of `carat/domain/buffer.rb` in the copy. The d6d4a5f0 rows came from `make build-baseline`; the 5d4a2888 rows from `make build-baseline PREFIX=<the installed 5d4a2888 toolchain> BASELINE_DIR=build/baseline-5d`, the toolchain of the delivery of the bump. `wall s` is seconds, the phases are milliseconds, `an_*` the sum of every `an_` phase, and `widened` the slots `--warn-widen` printed. Against the bump's table in `docs/spinel-notes.md`, taken without `--warn-widen` on its own tree: the same analysis milliseconds (`an_*` 19,172 against 19,427 for one test cold at d6d4a5f0), so the flag costs no time that shows; the C bytes are larger (20.2 MB against 18.7 MB) because they are the C the incremental build writes, with its unit markers, not the C that `-c` writes.

| pin | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | one test | cold | 52 | 358 | 19172 | 8082 | 15321 | 38454 | 11307 | 20248451 | 2006 |
| d6d4a5f0 | one test | warm | 43 | 342 | 19475 | 8267 | 15827 | 39398 | 0 | 20248451 | 2006 |
| d6d4a5f0 | one test | edit | 42 | 347 | 19233 | 8125 | 15520 | 38777 | 743 | 20248453 | 2006 |
| d6d4a5f0 | runner | cold | 171 | 740 | 56095 | 19519 | 58153 | 128999 | 32277 | 65128803 | 3311 |
| d6d4a5f0 | runner | warm | 143 | 763 | 58093 | 19649 | 60475 | 132893 | 0 | 65128803 | 3311 |
| d6d4a5f0 | runner | edit | 144 | 887 | 57935 | 20017 | 59965 | 132711 | 591 | 65128805 | 3311 |
| 5d4a2888 | one test | cold | 113 | 408 | 41591 | 9172 | 52206 | 99981 | 9758 | 16293914 | 1921 |
| 5d4a2888 | one test | warm | 99 | 348 | 40165 | 8604 | 51395 | 97444 | 0 | 16293914 | 1921 |
| 5d4a2888 | one test | edit | 101 | 335 | 41079 | 9874 | 49791 | 97551 | 735 | 16293916 | 1921 |

The edit changes two bytes of C (the line numbers of the file shift by one digit in places) and misses a few units: the analysis, which is whole-program, runs again in full, so a one-line edit costs what a warm compile costs, at either pin.

The runner at 5d4a2888 has no rows yet:

The runner of main at 506ea9c8 does not compile at 5d4a2888: the C compiler refuses `carat/domain/message_history.rb:19` in `sp_MessageHistory_initialize_entry1` ("assignment to sp_StrArray * from sp_int", with and without `--warn-widen`, in the copy and in this worktree), the versioned entry Spinel makes of `MessageHistory#initialize` taking two integers (`lv___cond0`, `lv___cond1`) and storing the first into `texts`; the one-test compiles above pass, so it needs more of the program than one test. The bump's own delivery compiled its runner (643 s cold at 5d4a2888 in its table) on its tree, which lacks the 93 files main has changed since (the finder sprint, 656bb0ec), so the failure shows when the two meet. It is Spinel's versioned-entry defect of `docs/spinel-notes.md` (the note "new at f34005bf") met by a Struct record's `initialize`, and by the user's decision of 2026-12-11 it is fixed in carat's code once main holds the bump: this change merges main before its archive, finds out then whether the bump's delivery fixed it, fixes it here if not, and records the runner's rows at 5d4a2888 with the after figures (task 5.5).

## Widening origins

The slots Spinel widens to `untyped`, measured on 2026-12-11 on the tree of main at 506ea9c8 with this change's tools, at d6d4a5f0 (the toolchain of this worktree) and at 5d4a2888 (the installed toolchain of the bump's delivery), on four cores shared with the other deliveries of that day, for `bin/carat.rb`, the test runner, and seven test programs: `test/domain_buffer.rb`, `test/editor_motions.rb`, and one test of each layer (`test/ports_async.rb`, `test/use_cases_actions.rb`, `test/adapters_hover.rb`, `test/drivers_disk_files.rb`, `test/plugins_explorer.rb`). Three compiles per root and pin, each with the flags of `spin flags` and `-O 0`:

- `make widen-origins T=ROOT` (`-c --warn-widen`): `widened` is the number of slots printed, `origin test`, `origin carat`, and `origin toolchain` split them by the side of the file where the value was born, `pins not applied` the warnings of other kinds that say a pin is not applied or dropped (an override's return, a `# @rbs` pin or an ivar pin), and `elab builds` the `builds=` of `an_elab_points` in its `SP_TIMING=1` report.
- `spinel $(spin flags) ROOT -c -O 0 --strict-rbs`: `strict-rbs errors` is the number of `--strict-rbs:` lines on standard error. At both pins the compile prints them with a file and a line, and fails (status 1) after the analysis; the count is what that compile printed. The errors of a call are located at the compile root, line 0 (`test/runner/run_all.rb:0` for the runner), and the others at the line of the pin or of the code that contradicts it.
- `spinel $(spin flags) ROOT -O 0 --emit-rbs -o OUT` (what `make types` runs for `bin/carat.rb`, the output kept outside the tree, since the compiler reads every `.rbs` file it finds there): `untyped in types` is the number of lines of the printed signatures that hold `untyped`.

| pin | root | widened | origin test | origin carat | origin toolchain | strict-rbs errors | untyped in types | pins not applied | elab builds |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | bin/carat.rb | 1811 | 0 | 1809 | 2 | 7 | 446 | 0 | 18 |
| d6d4a5f0 | test/runner/run_all.rb | 3311 | 1377 | 1918 | 16 | 20 | 933 | 0 | 23 |
| d6d4a5f0 | test/domain_buffer.rb | 1171 | 16 | 1154 | 1 | 2 | 421 | 0 | 18 |
| d6d4a5f0 | test/editor_motions.rb | 2006 | 210 | 1794 | 2 | 7 | 490 | 0 | 18 |
| d6d4a5f0 | test/ports_async.rb | 2008 | 212 | 1794 | 2 | 7 | 489 | 0 | 18 |
| d6d4a5f0 | test/use_cases_actions.rb | 2013 | 217 | 1794 | 2 | 7 | 490 | 0 | 18 |
| d6d4a5f0 | test/adapters_hover.rb | 2013 | 214 | 1797 | 2 | 7 | 495 | 0 | 18 |
| d6d4a5f0 | test/drivers_disk_files.rb | 2023 | 213 | 1808 | 2 | 7 | 490 | 0 | 18 |
| d6d4a5f0 | test/plugins_explorer.rb | 2014 | 216 | 1796 | 2 | 7 | 491 | 0 | 18 |
| 5d4a2888 | bin/carat.rb | 1815 | 0 | 1813 | 2 | 7 | 447 | 0 | 19 |
| 5d4a2888 | test/runner/run_all.rb | 3321 | 1379 | 1923 | 19 | 20 | 936 | 0 | 25 |
| 5d4a2888 | test/domain_buffer.rb | 1138 | 16 | 1121 | 1 | 3 | 421 | 0 | 18 |
| 5d4a2888 | test/editor_motions.rb | 1921 | 206 | 1714 | 1 | 5 | 486 | 0 | 19 |
| 5d4a2888 | test/ports_async.rb | 1299 | 186 | 1112 | 1 | 3 | 457 | 0 | 18 |
| 5d4a2888 | test/use_cases_actions.rb | 1928 | 213 | 1714 | 1 | 5 | 486 | 0 | 19 |
| 5d4a2888 | test/adapters_hover.rb | 1934 | 210 | 1723 | 1 | 5 | 491 | 0 | 19 |
| 5d4a2888 | test/drivers_disk_files.rb | 1325 | 192 | 1132 | 1 | 3 | 461 | 0 | 18 |
| 5d4a2888 | test/plugins_explorer.rb | 1303 | 192 | 1110 | 1 | 3 | 457 | 0 | 18 |

Reading the table: `bin/carat.rb` has 1,811 slots at d6d4a5f0 and none starts in a test, so carat's own code widens about 1,800 slots in every program, and a test program adds the few it starts itself (16 for `test/domain_buffer.rb`, 186 to 217 for the others). The runner holds every test, so its test side adds up: 1,377 of 3,311 slots start in `test/` and its helpers at d6d4a5f0 (41.6 percent) and 1,379 of 3,321 at 5d4a2888 (41.5 percent), against 1,918 and 1,923 that start in carat's own code, and 16 and 19 in the toolchain's builtins. No pin is reported as not applied or dropped anywhere, and the strict compile prints errors at both pins that task 3 turns into the guard's scope. The widened counts of the pins differ little for the runner and for `bin/carat.rb`; for a one test program they differ (1,299 at 5d4a2888 against 2,008 at d6d4a5f0 for `test/ports_async.rb`), which this change does not explain.

The widened compile of `-c` took, at d6d4a5f0 and at 5d4a2888: `bin/carat.rb` 40 and 94 seconds, `test/editor_motions.rb` 42 and 100, `test/domain_buffer.rb` 35 and 122, the runner 139 and 599 (the analysis alone 120 and 554 seconds).

The files and the origins with most slots, the eight first of each list, for `bin/carat.rb`, the runner, and `test/domain_buffer.rb`:

- d6d4a5f0, bin/carat.rb, per file: carat/plugins/git/plugin.rb 73, carat/adapters/json_rpc_language_gateway.rb 70, carat/plugins/explorer/plugin.rb 60, carat/drivers/process_runner.rb 40, carat/plugins/git/file_view.rb 40, carat/domain/json.rb 37, carat/drivers/disk_files.rb 36, carat/plugins/containers/plugin.rb 36
- d6d4a5f0, bin/carat.rb, per origin: carat/plugins/git/plugin.rb 73, carat/adapters/json_rpc_language_gateway.rb 71, carat/plugins/explorer/plugin.rb 60, carat/plugins/git/file_view.rb 40, carat/domain/json.rb 37, carat/drivers/process_runner.rb 37, carat/drivers/disk_files.rb 36, carat/plugins/containers/plugin.rb 36
- d6d4a5f0, test/runner/run_all.rb, per file: carat/plugins/git/plugin.rb 77, carat/adapters/json_rpc_language_gateway.rb 70, carat/plugins/explorer/plugin.rb 63, carat/doubles/memory_files.rb 50, test/editor_finder_groups.rb 45, carat/plugins/finder/plugin.rb 42, carat/plugins/git/file_view.rb 42, carat/drivers/process_runner.rb 40
- d6d4a5f0, test/runner/run_all.rb, per origin: carat/plugins/git/plugin.rb 77, carat/adapters/json_rpc_language_gateway.rb 71, carat/plugins/explorer/plugin.rb 63, carat/doubles/memory_files.rb 50, test/editor_finder_groups.rb 44, carat/plugins/finder/plugin.rb 43, carat/doubles/manual_async.rb 42, carat/plugins/git/file_view.rb 42
- d6d4a5f0, test/domain_buffer.rb, per file: carat/plugins/git/plugin.rb 45, carat/adapters/json_rpc_language_gateway.rb 39, carat/drivers/disk_files.rb 36, carat/plugins/explorer/plugin.rb 35, carat/domain/json.rb 31, carat/plugins/containers/plugin.rb 29, carat/drivers/process_runner.rb 27, carat/drivers/fiber_runner.rb 25
- d6d4a5f0, test/domain_buffer.rb, per origin: carat/plugins/git/plugin.rb 45, carat/adapters/json_rpc_language_gateway.rb 40, carat/drivers/disk_files.rb 36, carat/plugins/explorer/plugin.rb 35, carat/domain/json.rb 31, carat/plugins/containers/plugin.rb 29, carat/use_cases/plugins/plugin_events.rb 26, carat/domain/vim_pattern.rb 24
- 5d4a2888, bin/carat.rb, per file: carat/plugins/git/plugin.rb 73, carat/adapters/json_rpc_language_gateway.rb 70, carat/plugins/explorer/plugin.rb 60, carat/domain/json.rb 41, carat/drivers/process_runner.rb 40, carat/plugins/git/file_view.rb 40, carat/drivers/disk_files.rb 36, carat/plugins/containers/plugin.rb 36
- 5d4a2888, bin/carat.rb, per origin: carat/plugins/git/plugin.rb 73, carat/adapters/json_rpc_language_gateway.rb 71, carat/plugins/explorer/plugin.rb 60, carat/domain/json.rb 41, carat/plugins/git/file_view.rb 40, carat/drivers/process_runner.rb 37, carat/drivers/disk_files.rb 36, carat/plugins/containers/plugin.rb 36
- 5d4a2888, test/runner/run_all.rb, per file: carat/plugins/git/plugin.rb 77, carat/adapters/json_rpc_language_gateway.rb 70, carat/plugins/explorer/plugin.rb 63, carat/doubles/memory_files.rb 50, test/editor_finder_groups.rb 45, carat/plugins/finder/plugin.rb 42, carat/plugins/git/file_view.rb 42, carat/domain/json.rb 41
- 5d4a2888, test/runner/run_all.rb, per origin: carat/plugins/git/plugin.rb 77, carat/adapters/json_rpc_language_gateway.rb 71, carat/plugins/explorer/plugin.rb 63, carat/doubles/memory_files.rb 50, test/editor_finder_groups.rb 44, carat/plugins/finder/plugin.rb 43, carat/doubles/manual_async.rb 42, carat/plugins/git/file_view.rb 42
- 5d4a2888, test/domain_buffer.rb, per file: carat/plugins/git/plugin.rb 43, carat/plugins/explorer/plugin.rb 42, carat/adapters/json_rpc_language_gateway.rb 39, carat/drivers/disk_files.rb 36, carat/drivers/process_runner.rb 27, carat/domain/json.rb 25, carat/plugins/containers/plugin.rb 25, carat/use_cases/plugins/plugin_link.rb 25
- 5d4a2888, test/domain_buffer.rb, per origin: carat/plugins/git/plugin.rb 43, carat/plugins/explorer/plugin.rb 42, carat/adapters/json_rpc_language_gateway.rb 40, carat/drivers/disk_files.rb 36, carat/plugins/finder/plugin.rb 30, carat/plugins/git_signs/plugin.rb 28, carat/use_cases/plugins/plugin_events.rb 26, carat/domain/json.rb 25

The slots of the runner by the sprint that owns the file where they are, and by the sprint that owns the file where they start: `rbs-foundations` owns `carat/testing.rb`, `carat/test_support.rb`, and `carat/doubles/`, `rbs-tests` `test/`, `bench/`, and `bin/`, `rbs-domain` `carat/domain/`, `rbs-use-cases` `carat/use_cases/` and `carat/ports/`, `rbs-adapters` `carat/adapters/` and `carat/drivers/`, and `rbs-plugins` `carat/plugins/`, `carat/plugin_api.rb`, and the files directly under `carat/`; the builtins of the toolchain, which no sprint owns, are the last row of each pin.

| pin | sprint | slots in its files | slots it starts |
| --- | --- | --- | --- |
| d6d4a5f0 | rbs-foundations | 224 | 244 |
| d6d4a5f0 | rbs-tests | 1173 | 1133 |
| d6d4a5f0 | rbs-domain | 220 | 232 |
| d6d4a5f0 | rbs-use-cases | 810 | 821 |
| d6d4a5f0 | rbs-adapters | 418 | 414 |
| d6d4a5f0 | rbs-plugins | 450 | 451 |
| d6d4a5f0 | toolchain | 16 | 16 |
| 5d4a2888 | rbs-foundations | 224 | 244 |
| 5d4a2888 | rbs-tests | 1173 | 1135 |
| 5d4a2888 | rbs-domain | 227 | 237 |
| 5d4a2888 | rbs-use-cases | 810 | 821 |
| 5d4a2888 | rbs-adapters | 418 | 414 |
| 5d4a2888 | rbs-plugins | 450 | 451 |
| 5d4a2888 | toolchain | 19 | 19 |

The sprint file's rule: `rbs-tests` follows this sprint when the test side starts most of the runner's slots, else it follows the layer sprints, which go in the order of the slots they start. At 5d4a2888, the pin carat ends on, the test side starts 41.5 percent of them, so it does not, and the layer sprints go in the order of the last column, `rbs-use-cases` 821, `rbs-plugins` 451, `rbs-adapters` 414, `rbs-domain` 237, then `rbs-tests` (1,135 slots, the largest single block once this sprint's task 5 has typed the helpers) and `rbs-strict` last, which turns the checks on in every compile. The order at d6d4a5f0 is the same.

Order of the remaining RBS sprints: rbs-use-cases, rbs-plugins, rbs-adapters, rbs-domain, rbs-tests, rbs-strict.

## The scoped guard

What `--strict-rbs` does, found by running it (task 3.4) on `bin/carat.rb`, one test, and the runner: at d6d4a5f0 and at 5d4a2888 alike it refuses the compile. Each error prints as `spinel: FILE:LINE: --strict-rbs: ...` (`FILE:` alone for some ivar pins, and a call is located at the compile root, line 0: `bin/carat.rb:0`), the compile exits with status 1 after the analysis and writes no file, no C and no binary; with no error it is the compile it was. So one error anywhere, in any file, stops the build of every program that loads it, which is every program, outside the scope too. `--warn-widen` has no such effect: it prints the slots and the compile goes on.

The form of the guard follows from that. `tools/spinel_warnings.sh` reads the scopes from `RBS_WIDEN_SCOPE` and `RBS_STRICT_SCOPE`, two Makefile variables (exported, empty at this change: the paths of task 5 are added by its first commit) that list files and directories with a trailing slash. A slot `--warn-widen` prints (the chain of notes after it prints with it) fails the build when its file is in the widening scope, and is counted and printed otherwise, never streamed (a runner has thousands). A `--strict-rbs` error fails the build when it is located in the strict scope, or has no place; when the compile fails with errors that are all outside the scope, the guard compiles again without the flag, so the build goes on, and counts them. `run` mode does it for `dev-build`, `test-build`, `bench-budget`, `test-one`, `bench`, `types`, `build`, and `gen-config`, and the wrapper spinel-doctor runs does it for `diagnose` and `diagnose-one`, once per root: the guard writes a line in the log naming the root it was refused for, so the later legs of that root do not ask again. Every compile carries `RBS_FLAGS` (`--warn-widen --strict-rbs`): `spin build` takes them after its `--`, which makes it compile every time, and `make gen-config` builds `carat-gen-config` with `spin build` and runs it, since `spin run` takes no compiler flags. CI compiles only through these targets. `make profile`, `make analysis-budget`, `make widen-origins`, and `make build-baseline` are measurements, not builds, and do not carry the guard. `make install` and `make pack` carry no guard either, on another ground (the review of round 1.1): `spin install` and `spin pack` take no compiler flags (only `spin build` and `spin test` take them after `--`), so they cannot carry `RBS_FLAGS`; they compile the code `make build` compiles, which the guard checks, and `make check` runs that build first.

The seconds the flags add, measured on 2026-12-11 with `spinel $(spin flags) ROOT -c -O 0 FLAGS` (the C generation, without the C compiler, which the flags do not touch; at 5d4a2888 the runner of this tree does not compile to a binary, see Baseline rows), on four cores shared with the other deliveries of that day and with the tools tests of this change, so a figure is the measurement of its session. `analysis ms` is the report's `analysis` phase, which a refused compile does not reach (`-`); `strict-rbs errors` is the number of lines the compile printed, `widened` the slots `--warn-widen` printed:

| pin | compile | flags | status | wall s | analysis ms | strict-rbs errors | widened |
| --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | test/editor_motions.rb | none | 0 | 37 | 32833 | 0 | 0 |
| d6d4a5f0 | test/editor_motions.rb | --warn-widen | 0 | 39 | 33747 | 0 | 2006 |
| d6d4a5f0 | test/editor_motions.rb | --warn-widen --strict-rbs | 1 | 34 | - | 7 | 0 |
| d6d4a5f0 | test/runner/run_all.rb | none | 0 | 116 | 101933 | 0 | 0 |
| d6d4a5f0 | test/runner/run_all.rb | --warn-widen | 0 | 132 | 114774 | 0 | 3311 |
| d6d4a5f0 | test/runner/run_all.rb | --warn-widen --strict-rbs | 1 | 115 | - | 20 | 0 |
| 5d4a2888 | test/editor_motions.rb | none | 0 | 96 | 89816 | 0 | 0 |
| 5d4a2888 | test/editor_motions.rb | --warn-widen | 0 | 102 | 95197 | 0 | 1921 |
| 5d4a2888 | test/editor_motions.rb | --warn-widen --strict-rbs | 1 | 88 | - | 5 | 0 |
| 5d4a2888 | test/runner/run_all.rb | none | 0 | 584 | 543568 | 0 | 0 |
| 5d4a2888 | test/runner/run_all.rb | --warn-widen | 0 | 616 | 572700 | 0 | 3321 |
| 5d4a2888 | test/runner/run_all.rb | --warn-widen --strict-rbs | 1 | 550 | - | 20 | 0 |

- guarded compile at d6d4a5f0, test/editor_motions.rb: 73 s, the refused compile 34 s and the second 39 s
- guarded compile at d6d4a5f0, test/runner/run_all.rb: 247 s, the refused compile 115 s and the second 132 s
- guarded compile at 5d4a2888, test/editor_motions.rb: 190 s, the refused compile 88 s and the second 102 s
- guarded compile at 5d4a2888, test/runner/run_all.rb: 1166 s, the refused compile 550 s and the second 616 s

Reading the table: `--warn-widen` adds 2 s to one test and 16 s to the runner at d6d4a5f0, 6 s and 32 s at 5d4a2888 (analysis 32,833 to 33,747 ms, 101,933 to 114,774 ms, 89,816 to 95,197 ms, 543,568 to 572,700 ms: the flag prints the slots, which the analysis has found anyway). `--strict-rbs` alone costs less than a plain compile, since the refused compile stops after the analysis; what it costs is the second compile, while errors remain outside the scope: a guarded compile takes the refused one and the second, about twice the plain compile at both pins (1.97 and 2.13 times at d6d4a5f0, 1.98 and 2.00 at 5d4a2888 for one test and the runner), 1,166 s for the runner at 5d4a2888 against 584 s. That is temporary by construction (it ends when no error is left, the last of the RBS sprints turning the scope to the whole tree), and it is the reason the request to Spinel is in `docs/sprints/deferred.md` (a `--strict-rbs` that reports its errors with their places and lets the compile finish), with these figures; the guard then compiles once.

The compile of the tree runs the guard for real: `test/domain_buffer.rb` at d6d4a5f0 with both flags refused the compile for two errors in `carat/plugins/git/plugin.rb`, compiled again, and passed with `1009 widened slot(s) and 2 --strict-rbs error(s) outside the scope`, and with `RBS_STRICT_SCOPE=carat/plugins/git/plugin.rb` failed on the two without a second compile.

## The reasons on untyped

What an `untyped` in a signature under `carat/` has to say for itself (task 4), found by compiling a probe class with `spinel --emit-rbs` at d6d4a5f0 and then the tree.

- Form: a trailing ` # reason` on the line of the signature, as `#: (untyped) -> Integer # JSON values are genuinely mixed`, `# @rbs @items: Array[untyped] # a list of program objects behind a typed reader`, and `attr_reader :value #: untyped # a JSON value`. Spinel reads the part before the second `#` and takes the rest as an ordinary comment: the probe's parameter types, pins, and attribute type came out the same with and without a reason, and the sweep left the widened slots of `test/lint.rb` (46) and of `test/lint_untyped_reasons.rb` (47) as they were. A reason is a word or more after the `#`, short, and it says why the value is mixed (the JSON value of a server's message, a list behind a typed reader, a plugin's table).
- Refused forms: rbs-inline's ` -- reason` after a `#:` signature stops the compile (`inline RBS syntax error: expected a token pEOF`), and after the type of an `attr_*` it stops it too (`unexpected token after the type`); `# @rbs` lines take it, but one form on every line is one rule for lint to read, so the trailing `#` is the form.
- Rule: `LintTest.untyped_reason_problem` (test/lint.rb) fails a line that signs an `untyped` (the word, not a part of a longer name, in the type after `#:`, after `# @rbs`, or after the `#:` of an `attr_*`) with no reason, and `test/lint_untyped_reasons.rb` holds a known good and a known bad row of each shape. A line of prose that names the word is no signature.
- Count: `UNTYPED_REASONS` in `test/lint.rb` is the one place the number of reasoned untyped is held, and lint fails when the tree has more (`LintTest.untyped_reasons_problem`, with a row one above the count failing and the count itself passing); a tree with fewer passes and says the number can be lowered. `tools/untyped_reasons.sh` is the same rule with no compile (`count`, `bare`, `held`, `check`), and `tools/untyped_reasons_test.sh` runs it on fixed trees and on `carat/`.
- Sweep: 143 reasoned untyped under `carat/`, each given a reason by what it holds: 41 are the JSON values of a language server's message (the adapters), 34 are pinned lists of program objects behind a typed reader, 15 the values of `Carat::Json`, 8 a parsed manifest, 6 the rows of a test table, and the rest the plugin list of the generated registry, the edit list and the keymap lines of the plugin API, an outbox, a queue, and the bytes a non-blocking read returns. None is typed in this change: typing a slot changes what Spinel infers for every program, and the RBS sprints that follow do it layer by layer and lower `UNTYPED_REASONS` as each one does.
- Readers: four rules of `test/lint.rb` read a signature or a pin and now cut the reason off first, found by running lint on the swept tree: the return of a method for the predicate rule (seven `-> bool # reason` lines read as a type of their own), the return of the element reader, the pinned `Array[untyped]` of the shared list rule (which would have stopped seeing every pin that has a reason, silently), and the type of an `attr_reader` for the holder rule.

## The typed test helpers

The helpers every test goes through (task 5), measured on 2026-12-11 at d6d4a5f0, the pin main names (the user's decision of the same day holds the bump to 5d4a2888 until every RBS sprint has merged, so the figures after the typing are taken at d6d4a5f0 only, and the rows already taken at 5d4a2888 stay as extra rows that name their pin).

- main merged in: 506ea9c8adeaaaef38e930d80e12b58528a08fa8

`origin/main` had not moved since this change began (506ea9c8, the plan of the RBS sprints), so the merge brought nothing and the toolchain is the one this worktree has.

What the guard counts (tasks 5.1 and 5.2): a slot is counted where its chain starts, the file of the last note of the chain that has a location; the slots Spinel makes itself are named by a rule in `classify` of `tools/spinel_warnings.sh` and left out of the count (the splat parameters `__condr` and `__condk`, a chain of notes with no location that says by construction, never bound, or a synthesized node, a chain that ends at a value with no typed form), and so are the slots of a signature that says `untyped`, which Spinel reports as untraced and lint holds with their reasons. All of them are printed apart (`N widened slot(s) made by Spinel and M declared untyped`), never failed. Both scopes name `carat/testing.rb`, `carat/test_support.rb`, and `carat/doubles/` (task 5.3; `test_support.rb` holds only requires, so its scope entry is the whole of task 5.5).

What was typed (tasks 5.4 and 5.6), found by compiling `test/editor_motions.rb` and the runner with `--warn-widen` after each change and reading the chains:

- `Testing#table` and `cases` hold the row in `@table_row` and read it through `cell` and `list`, which take only an index: a reader that takes an array widens it for every caller, one `__cond0` slot each; both end in nil, so their return no longer carries the rows.
- Every void method of a double ends in `nil`: when two definitions of a family return different kinds (an Array and an Integer, an Array and nil) Spinel widens the return of all of them, `-> void` or not.
- `FakeProcesses` takes the ends of `IO.pipe` apart by a multiple assignment, which types them (`pipe[0]` is untyped), in one typed method both `begin_capture` and `begin_job` call, reads its held writers through a typed reader, and converts `found.to_i` after the nil check.
- `MemoryFiles#read` and `read_no_link` go through one typed `contents`; `MemoryQueue#pop` reads the oldest message through a typed reader; `FakeContainers#release` answers its held calls through `waiting_first`, which takes no list (so `call_at`, which took the list, is gone and `UNTYPED_REASONS` holds at 143); `ManualAsync#tick` converts what a task runs with `to_s`.
- Two defects of earlier tasks of this change surfaced: the generated registry no longer matched its generator after task 4.3 (task 4.5 teaches the generator the reason), and the held row's first name, `@row`, was read by lint as a list shared with every local named row.

A return pin of an override cannot be added in a double alone: Spinel applies it only when every definition of the family declares it ("the return type of NAME is not applied", a warning that fails a build), so those returns wait for their port and their driver, which the deferred entry names.

The rows of `make build-baseline` after the typing, on four cores shared with the other deliveries of that day, against the rows of the same pin before it (section Baseline rows): the runner's analysis (an_*) is 56,303 ms cold against 56,095 ms before and its `--warn-widen` count 3,258 against 3,311, one test's analysis 21,218 ms against 19,172 ms and its count 1,974 against 2,006, so at d6d4a5f0 the typing of the helpers wins back no analysis time that shows; the slots it removes are 53 of 3,311 in the runner.

| pin | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | one test | cold | 55 | 370 | 21218 | 8857 | 15872 | 42340 | 9408 | 20257376 | 1974 |
| d6d4a5f0 | one test | warm | 43 | 319 | 19598 | 7952 | 15919 | 39716 | 0 | 20257376 | 1974 |
| d6d4a5f0 | one test | edit | 44 | 366 | 20292 | 8638 | 16079 | 40544 | 731 | 20257378 | 1974 |
| d6d4a5f0 | runner | cold | 167 | 744 | 56303 | 20399 | 59204 | 130128 | 26696 | 65188677 | 3258 |
| d6d4a5f0 | runner | warm | 139 | 787 | 55047 | 19132 | 60122 | 129617 | 0 | 65188677 | 3258 |
| d6d4a5f0 | runner | edit | 140 | 811 | 56109 | 19296 | 59684 | 130016 | 486 | 65188679 | 3258 |

The slots located in the helpers' paths or starting there, per root, before the typing (at both pins, read from the logs of the Widening origins section with the guard's rule) and after it (at d6d4a5f0): `made by Spinel (splat, other)` and `declared untyped` are left out of the count, `started by a caller elsewhere` is located in a double but starts in a layer or in `test/` and is counted there, and `starting in the helpers` is what the guard fails, which the typing brought to 0 everywhere, as it did the `--strict-rbs` errors located there (0 for every root; the runner's 20 errors are located in `carat/plugins/git/plugin.rb`, `carat/adapters/json_rpc_language_gateway.rb`, `test/`, `carat/use_cases/plugins/file_requests.rb`, and `carat/adapters/editor_assembly.rb`, or at the root of the compile).

| pin | typing | root | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere | starting in the helpers |
| --- | --- | --- | --- | --- | --- | --- |
| 5d4a2888 | before | bin/carat.rb | 0 (0, 0) | 0 | 0 | 0 |
| 5d4a2888 | before | test/runner/run_all.rb | 144 (88, 56) | 17 | 7 | 57 |
| 5d4a2888 | before | test/domain_buffer.rb | 2 (0, 2) | 9 | 0 | 4 |
| 5d4a2888 | before | test/editor_motions.rb | 136 (80, 56) | 16 | 6 | 26 |
| 5d4a2888 | before | test/ports_async.rb | 121 (68, 53) | 16 | 6 | 21 |
| 5d4a2888 | before | test/use_cases_actions.rb | 136 (80, 56) | 16 | 6 | 26 |
| 5d4a2888 | before | test/adapters_hover.rb | 136 (80, 56) | 16 | 6 | 26 |
| 5d4a2888 | before | test/drivers_disk_files.rb | 127 (72, 55) | 16 | 6 | 22 |
| 5d4a2888 | before | test/plugins_explorer.rb | 123 (68, 55) | 16 | 6 | 22 |
| d6d4a5f0 | before | bin/carat.rb | 0 (0, 0) | 0 | 0 | 0 |
| d6d4a5f0 | before | test/runner/run_all.rb | 144 (88, 56) | 17 | 7 | 57 |
| d6d4a5f0 | before | test/domain_buffer.rb | 2 (0, 2) | 9 | 0 | 4 |
| d6d4a5f0 | before | test/editor_motions.rb | 140 (84, 56) | 16 | 6 | 26 |
| d6d4a5f0 | before | test/ports_async.rb | 140 (84, 56) | 16 | 6 | 26 |
| d6d4a5f0 | before | test/use_cases_actions.rb | 140 (84, 56) | 16 | 6 | 26 |
| d6d4a5f0 | before | test/adapters_hover.rb | 140 (84, 56) | 16 | 6 | 26 |
| d6d4a5f0 | before | test/drivers_disk_files.rb | 142 (86, 56) | 16 | 6 | 26 |
| d6d4a5f0 | before | test/plugins_explorer.rb | 140 (84, 56) | 16 | 6 | 26 |
| d6d4a5f0 | after | bin/carat.rb | 0 (0, 0) | 0 | 0 | 0 |
| d6d4a5f0 | after | test/runner/run_all.rb | 150 (88, 62) | 11 | 7 | 0 |
| d6d4a5f0 | after | test/domain_buffer.rb | 2 (0, 2) | 7 | 0 | 0 |
| d6d4a5f0 | after | test/editor_motions.rb | 145 (84, 61) | 10 | 6 | 0 |
| d6d4a5f0 | after | test/ports_async.rb | 145 (84, 61) | 10 | 6 | 0 |
| d6d4a5f0 | after | test/use_cases_actions.rb | 145 (84, 61) | 10 | 6 | 0 |
| d6d4a5f0 | after | test/adapters_hover.rb | 145 (84, 61) | 10 | 6 | 0 |
| d6d4a5f0 | after | test/drivers_disk_files.rb | 147 (86, 61) | 10 | 6 | 0 |
| d6d4a5f0 | after | test/plugins_explorer.rb | 145 (84, 61) | 10 | 6 | 0 |

`make test-build` passes at d6d4a5f0 with both scopes naming the helpers (1,035 widened slots and 14 strict-rbs errors counted outside, 1,655 made by Spinel and 338 declared untyped counted apart; the guard compiles twice while errors remain outside the strict scope), and `make test-run` of that runner passed 404 of 410: `adapters_config_gateway` fails here for a reason unrelated to this change (a file made unreadable is readable by the root user these deliveries run as), `smoke_editor` needs the built editor, and `config_sync`, `lint`, `lint_groups`, and `lint_map_tree` are the defects above, which pass after their fixes.
