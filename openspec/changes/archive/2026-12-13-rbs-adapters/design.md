# Design

## Context

The sprint file `docs/sprints/sprint.20261211T110414Z.md` has two tasks: type every slot Spinel widens in `carat/adapters/` and `carat/drivers/` (`rbs-adapters-unwidened`) and fix every signature of the two directories that the code contradicts (`rbs-adapters-strict`). Two themes, one per task, in that order; a start applies one theme. Theme 1 has tasks 1.1 to 1.10, one per group of files that a test program of the layer reaches, a red commit for each that adds the group's files to the widening scope of the guard (`RBS_WIDEN_SCOPE` in the Makefile) so a compile of that test fails on each slot widened there, then 1.11 to 1.13, the whole directories in the scope, the figures, and what is left.

## Decisions

- The toolchain (the user's decision, not asked again): the change is developed and measured on the toolchain the worktree has, Spinel d6d4a5f0; the bump to 5d4a2888 is held until every RBS sprint has merged, so every figure names its pin.
- Parallel with the other layer sprints (the user's decisions of 2026-12-11 and 2026-12-12, "So you can make the sprint in parallel", "keep 4 deliveries in parallel", "Go"): rbs-use-cases (`carat/use_cases/`, `carat/ports/`), rbs-plugins (`carat/plugins/`, `carat/plugin_api.rb`, `carat.rb`, `carat/version.rb`), and rbs-domain (`carat/domain/`) run beside this one, which keeps to `carat/adapters/` and `carat/drivers/`. It starts from main as it is, merges origin/main before the archive and again before the push whenever main moved, and resolves a conflict test first: the guard's path lists in the Makefile, `docs/queue-feature.md`, and the figures of `docs/spinel-notes.md`. The figures taken while the other sprints were open are named under Figures.
- What the zero covers (the user's decision of 2026-12-11, "Exclude Spinel's slots"): the widened slots and the `--strict-rbs` errors that carat's code controls and that start in the two directories. A slot Spinel generates itself (the splat parameters `__condr` and `__condk`, a chain with no place, a value with no typed form) is left out by the guard's rule for that kind of slot, never by a raised number; a slot a caller in another sprint's paths starts is counted where it starts. What is left is recorded with counts in `docs/sprints/deferred.md`.
- Where a slot starts is the file of the last located note of its chain (rbs-foundations), so a method of the layer called with an untyped JSON value is typed by converting the value at the call site, in the layer, and a method that returns the value of a call on an override family returns nil or a typed value of its own.
- Work set aside goes in a temporary WIP commit, never a bare `git stash`, since the deliveries share the stash stack.

## The typed adapters and drivers

The two directories (tasks 1.1 to 1.11), measured on 2026-12-12 at d6d4a5f0, the pin this worktree has (the user's decision holds the bump to 5d4a2888 until every RBS sprint has merged, so every figure here is at d6d4a5f0 and the rows of 5d4a2888 are not taken). The machine ran the four layer deliveries of that day side by side, so the seconds move with what else ran, and the counts and the analysis milliseconds are what to compare; the figures were taken while rbs-use-cases, rbs-plugins, and rbs-domain were still open, so they hold what main held when this change began and nothing those three typed.

- main merged in: 50b971542f84634751e7f2b156a6eeabfc8d25be

`origin/main` had not moved since this change began (50b97154, the pull request of rbs-foundations), so there was nothing to merge and the toolchain is the one this worktree has.

- main merged again, before the push: d3a1a197a3f5a46dd20b847c4db0286effcd4d56

Main moved before the push: the pull request of rbs-plugins (the plugin layer, `carat/plugins/`, `carat/plugin_api.rb`, `carat.rb`, `carat/version.rb`) merged first, so the merge of main resolved six conflicts and kept both sides: the two scope lists of the Makefile name both layers; the notes of `docs/spinel-notes.md` and the entries of `docs/sprints/deferred.md` hold both layers' figures; the two sides had each made the shallow-clone check of `tools/rbs_helpers_test.sh` pass and the sweep's recorded count a ceiling, so the test of main's name (`holds`, with its `shallow` group) and this change's `recorded` mode of `tools/untyped_reasons.sh` both stand; and `UNTYPED_REASONS` is 133, the tree's count with the adapters' nine fewer and the plugins' one fewer. The figures of this design were taken before the merge, at d6d4a5f0 while the plugin layer was still open, and are not taken again: the plugin layer's own figures are in the design of rbs-plugins, and what changed in the shared roots is the strict errors, which the plugin layer's typing removed from the plugins and left in the use cases.

- main merged a third time, before the push: 1cfc105a952038e38da45b51a07daa7612c70f30

Main moved again: the pull request of rbs-use-cases (`carat/use_cases/`, `carat/ports/`) merged, so the merge of main resolved six conflicts and kept both sides: the two scope lists of the Makefile name both layers; the notes of `docs/spinel-notes.md` and the entries of `docs/sprints/deferred.md` hold both layers' figures; the tools tests of `tools/tools_test.sh` and `tools/untyped_reasons_test.sh` run the `recorded` group of this change beside the `figure` and `wired` groups of main; and `UNTYPED_REASONS` is 131, the tree's count after both typings. The merged tree compiled with two slots of this layer that the merge made, both started by a call of the port's `submit` that two callers hand different subclasses: `ReadingRebuild` handed its `ReadingTask` straight to the port, and `PluginTasks` its `PluginTask`, while `InputController` and `CommandContainers` hand the base type, so each now goes through a private `submit` signed with `Domain::AsyncTask` (the shape of `AsyncPort#submit` in the notes), and `ContainerListing#run` keeps the answer of `begin_job` in its pinned `@output` before it hands it to `read_within`, `job_status`, and `end_job`, as `ProgramJob` does. After that the compile of each of the nine roots starts no slot in `carat/adapters/` or `carat/drivers/` and no `--strict-rbs` error is located there. The figures of this design were taken before the merge, at d6d4a5f0 while the use-case layer was still open, and are not taken again: the use-case layer's own figures are in the design of rbs-use-cases, and the callers it typed (`ProgramRead`, `ProgramJob`, and `GitRequests`) are the ones the deferred entry of this change names as starting slots in the adapters' paths.

- main merged a fourth time, before the push: 5acf28a423c97df81636597b6eaf74242946f3f8

Main moved a fourth time: the pull request of rbs-domain (`carat/domain/`) merged, so the merge of main resolved five conflicts and kept both sides: the two scope lists of the Makefile name the adapters, the drivers, and the domain layer; the notes of `docs/spinel-notes.md` name every layer's directories in the scope sentence and hold both layers' figures; the map lists `tools/rbs_adapters_test.sh` and `tools/rbs_domain_test.sh`; `tools/rbs_use_cases_test.sh` takes main's ceiling of the recorded count in `group_figures`, with this change's timing-line proof of `group_strict`; and `UNTYPED_REASONS` is 121, the tree's count after the four typings. The merged tree compiled with the guard on (`make test-build`) and started no widened slot and no `--strict-rbs` error in `carat/adapters/` or `carat/drivers/`, so the call the domain layer's entry asks this layer to type (`server.texts[uri]` handed to `LineDelta.change`) is the one `sent_lines` already converts. The figures of this design were taken before the merge, at d6d4a5f0 while the domain layer was still open, and are not taken again.

What was typed, found by compiling a test of each file group, then the runner, `bin/carat.rb`, and the programs below with `--warn-widen` after each change and reading the chains:

- A method whose last statement is of a kind of its own (a `while`, an `if` with no else, a call on an override family, an assignment) or that returns early with a bare `return` ends in `nil` and returns `nil`, so the return of every method of its family is one kind: the pipe ends, the outbox and the queue pop of the drivers, the fiber runner's parking methods, the file create, the idle task's and the reading pacer's slices, the reading rebuild, the four painters, and the assembly's recent-file methods.
- `DiskFiles` ends its void methods (`write`, `create_private`, `mkdir`, `mkdir_private`, `rename`, `delete`) in `nil` as the double does, so a caller of the port reads one kind.
- A JSON value the language gateway, the session, and the clients read is converted to a typed value in a class method of the layer before it reaches a method with a signature, and the readers a caller needs are defined ahead of the caller.
- A value a port answers through a family whose overrides do not all declare a return (`FilePort#home`, `AsyncPort#tick`, `AsyncPort#running`, `TerminalPort#read_key`) is converted where the layer reads it (`.to_s`, `.to_f`, `.to_i`), since the ports belong to the use-case layer.
- The guard's widening scope names `carat/adapters/` and `carat/drivers/` whole in place of their files (task 1.11): a compile of `bin/carat.rb`, of the runner, and of each program below fails on a slot that starts in them.

The rows of `make build-baseline` at d6d4a5f0 before the typing (the tree of main) and after it, the one test `test/editor_motions.rb` and the runner, cold, warm, and after the one-line edit of `carat/domain/buffer.rb`: the runner's analysis (an_*) went from 58,462 ms to 50,259 ms cold and its `--warn-widen` count from 3,261 to 3,107, one test's from 20,337 ms to 17,098 ms and from 1,971 to 1,844, so the typing won back about a seventh of the analysis of both, at 2 re-narrowing rounds before and after (the runner's analysis budget holds at 2).

| pin | typing | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | before | one test | cold | 56 | 308 | 20337 | 9439 | 17476 | 41442 | 11997 | 20317910 | 1971 |
| d6d4a5f0 | before | one test | warm | 42 | 294 | 18904 | 7605 | 16910 | 39202 | 0 | 20317910 | 1971 |
| d6d4a5f0 | before | one test | edit | 41 | 335 | 19332 | 7996 | 15136 | 38215 | 651 | 20317912 | 1971 |
| d6d4a5f0 | after | one test | cold | 46 | 287 | 17098 | 7051 | 13722 | 33899 | 9302 | 20177774 | 1844 |
| d6d4a5f0 | after | one test | warm | 35 | 272 | 16218 | 6820 | 13329 | 32641 | 0 | 20177774 | 1844 |
| d6d4a5f0 | after | one test | edit | 36 | 288 | 16012 | 6532 | 13666 | 33059 | 578 | 20177776 | 1844 |
| d6d4a5f0 | before | runner | cold | 183 | 777 | 58462 | 19338 | 63825 | 137583 | 35899 | 65741485 | 3261 |
| d6d4a5f0 | before | runner | warm | 127 | 632 | 52158 | 18704 | 52914 | 119415 | 0 | 65741485 | 3261 |
| d6d4a5f0 | before | runner | edit | 124 | 624 | 52003 | 17318 | 51133 | 114993 | 431 | 65741487 | 3261 |
| d6d4a5f0 | after | runner | cold | 142 | 620 | 50259 | 16934 | 48602 | 111288 | 22848 | 65562175 | 3107 |
| d6d4a5f0 | after | runner | warm | 115 | 646 | 48010 | 16840 | 48325 | 107679 | 0 | 65562175 | 3107 |
| d6d4a5f0 | after | runner | edit | 114 | 624 | 45720 | 15875 | 47462 | 104892 | 430 | 65562177 | 3107 |

The slots located in the two directories, and the ones that start there wherever they are located, per root, before the typing (the tree of main, read with the guard's rule against the scope of the two directories) and after it: `made by Spinel`, `declared untyped`, and `started by a caller elsewhere` (located in the layer, chain born in another layer) are not counted against the layer, and `starting in the layer` is what the guard fails; the analysis milliseconds and the re-narrowing rounds are those of the `-c` compile of the root on the shared machine.

| pin | typing | root | located in the layer | made by Spinel | declared untyped | started by a caller elsewhere | starting in the layer | analysis ms | re-narrowing rounds |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | before | bin/carat.rb | 371 | 176 | 66 | 9 | 121 | 31745 | 2 |
| d6d4a5f0 | before | test/runner/run_all.rb | 381 | 184 | 66 | 9 | 127 | 98557 | 2 |
| d6d4a5f0 | before | test/domain_buffer.rb | 254 | 124 | 64 | 7 | 61 | 29960 | 2 |
| d6d4a5f0 | before | test/editor_motions.rb | 356 | 177 | 65 | 9 | 107 | 60651 | 2 |
| d6d4a5f0 | before | test/ports_async.rb | 356 | 177 | 65 | 9 | 107 | 63012 | 2 |
| d6d4a5f0 | before | test/use_cases_actions.rb | 356 | 177 | 65 | 9 | 107 | 62229 | 2 |
| d6d4a5f0 | before | test/adapters_hover.rb | 356 | 177 | 65 | 9 | 107 | 48130 | 2 |
| d6d4a5f0 | before | test/drivers_disk_files.rb | 356 | 177 | 65 | 9 | 107 | 49660 | 2 |
| d6d4a5f0 | before | test/plugins_explorer.rb | 356 | 177 | 65 | 9 | 107 | 52164 | 2 |
| d6d4a5f0 | after | bin/carat.rb | 246 | 187 | 53 | 6 | 0 | 50244 | 2 |
| d6d4a5f0 | after | test/runner/run_all.rb | 253 | 194 | 53 | 6 | 0 | 134068 | 2 |
| d6d4a5f0 | after | test/domain_buffer.rb | 194 | 136 | 52 | 6 | 0 | 46921 | 2 |
| d6d4a5f0 | after | test/editor_motions.rb | 247 | 188 | 53 | 6 | 0 | 45128 | 2 |
| d6d4a5f0 | after | test/ports_async.rb | 247 | 188 | 53 | 6 | 0 | 48804 | 2 |
| d6d4a5f0 | after | test/use_cases_actions.rb | 247 | 188 | 53 | 6 | 0 | 44771 | 2 |
| d6d4a5f0 | after | test/adapters_hover.rb | 247 | 188 | 53 | 6 | 0 | 63946 | 2 |
| d6d4a5f0 | after | test/drivers_disk_files.rb | 247 | 188 | 53 | 6 | 0 | 68561 | 2 |
| d6d4a5f0 | after | test/plugins_explorer.rb | 247 | 188 | 53 | 6 | 0 | 59660 | 2 |

- reasoned untyped in carat/adapters/ and carat/drivers/: 64 before, 55 after

`UNTYPED_REASONS` of `test/lint.rb` goes from 143 to 134 here, the count the tree had, and to 133 after the merge of main (the plugin layer's one fewer), then to 121 after the merges of the use cases and the domain layer, the count the tree has (the nine fewer are the adapters' own: a JSON value of a language server is converted at the boundary in place of passed on as a reasoned `untyped`).

What is left in the two directories is one entry of `docs/sprints/deferred.md`: the slots Spinel makes (the splat parameters `__condr` and `__condk`, the returns it synthesizes for the methods it versions), the ones of a signature that says `untyped`, and the ones an untyped caller of the use-case and domain layers starts (`ProgramRead`, `ProgramJob`, `GitRequests`, `CompletionDocs`), with their counts per root.

## The strict adapters and drivers

The two directories (tasks 2.1 and 2.2), measured on 2026-12-13 at d6d4a5f0, the pin this worktree has (the bump to 5d4a2888 is held until every RBS sprint has merged, so the rows of 5d4a2888 are not taken). Each root is compiled as the guard compiles it, with `-c -O 0 --warn-widen --strict-rbs`; Spinel refuses a compile that holds one error anywhere and prints only the errors, so the counts are the distinct `--strict-rbs` lines of the log, and an error is located where Spinel prints it (a call is located at the root of the compile). The figures were taken while rbs-use-cases and rbs-plugins were still open, so the errors located elsewhere are what main held when this change began and nothing those two fixed; `origin/main` had not moved.

What was fixed: one error was located in the two directories, the return pin of `JsonRpcLanguageGateway#content_changes` (declared `Hash[String, untyped]`), which the method's returns made `Hash[String, String]` for the full text, an empty literal for none, and `Hash[String, untyped]` for the delta of `Domain::LineDelta`, so Spinel widened it to untyped. The method now builds one local hash that a full-text change fills and an empty one leaves empty, and returns it or the delta, so every return is the pinned kind: no signature changed, no behavior changed, and the test of the gateway holds the same rows. The strict scope (`RBS_STRICT_SCOPE` in the Makefile) names `carat/adapters/` and `carat/drivers/` whole in place of the file, so a compile fails on an error located in them.

The errors left are not located in the two directories and belong to other layers: in the git plugin (`carat/plugins/git/plugin.rb`: the `@marks` and `@cuts` assignments, and the `add_group` call that passes them, located at the root of the compile) and in the use cases (`carat/use_cases/plugins/file_requests.rb`, the `copied_lines` call), which rbs-plugins and rbs-use-cases fix; the runner holds two more from test programs of the plugins (`test/plugins_containers_table.rb`, `test/plugins_git_docs.rb`), and `test/domain_buffer.rb` the two ivar pins of the git plugin. The guard counts them and never fails them, and they are not recorded as left out of this layer since none starts in it.

| pin | typing | root | --strict-rbs errors | located in the layer | located elsewhere |
| --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | before | bin/carat.rb | 6 | 1 | 5 |
| d6d4a5f0 | before | test/runner/run_all.rb | 8 | 1 | 7 |
| d6d4a5f0 | before | test/domain_buffer.rb | 2 | 0 | 2 |
| d6d4a5f0 | before | test/editor_motions.rb | 6 | 1 | 5 |
| d6d4a5f0 | before | test/ports_async.rb | 6 | 1 | 5 |
| d6d4a5f0 | before | test/use_cases_actions.rb | 6 | 1 | 5 |
| d6d4a5f0 | before | test/adapters_hover.rb | 6 | 1 | 5 |
| d6d4a5f0 | before | test/drivers_disk_files.rb | 6 | 1 | 5 |
| d6d4a5f0 | before | test/plugins_explorer.rb | 6 | 1 | 5 |
| d6d4a5f0 | after | bin/carat.rb | 5 | 0 | 5 |
| d6d4a5f0 | after | test/runner/run_all.rb | 7 | 0 | 7 |
| d6d4a5f0 | after | test/domain_buffer.rb | 2 | 0 | 2 |
| d6d4a5f0 | after | test/editor_motions.rb | 5 | 0 | 5 |
| d6d4a5f0 | after | test/ports_async.rb | 5 | 0 | 5 |
| d6d4a5f0 | after | test/use_cases_actions.rb | 5 | 0 | 5 |
| d6d4a5f0 | after | test/adapters_hover.rb | 5 | 0 | 5 |
| d6d4a5f0 | after | test/drivers_disk_files.rb | 5 | 0 | 5 |
| d6d4a5f0 | after | test/plugins_explorer.rb | 5 | 0 | 5 |

- reasoned untyped in carat/adapters/ and carat/drivers/ (strict): 55 before, 55 after

Every `untyped` left in the signatures of the two directories carries its reason (`sh tools/untyped_reasons.sh bare carat/adapters carat/drivers` prints none), and the count stayed at 55: the fix added a local, not a signature.
