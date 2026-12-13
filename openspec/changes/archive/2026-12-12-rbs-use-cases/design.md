# Design

## Context

The sprint file `docs/sprints/sprint.20261211T110413Z.md` has two tasks: type every slot Spinel widens in `carat/use_cases/` and `carat/ports/` (`rbs-use-cases-unwidened`), and fix every signature there that the code contradicts (`rbs-use-cases-strict`). The themes of `tasks.md` follow the code each touches: the scope and the test (theme 1), the plugin host (2), keys, ex commands, and completion (3), the file port's answers (4), the strict checks (5), and what is left with the figures and the notes (6). A start applies one theme.

## Decisions

- The toolchain (the user's decision, not asked again): the change is developed and measured on the toolchain this worktree has, Spinel d6d4a5f0, since the bump to 5d4a2888 is held until every RBS sprint has merged; every figure names its pin.
- The parallel run (the user's decisions of 2026-12-11 and 2026-12-12, "So you can make the sprint in parallel", "keep 4 deliveries in parallel", "Go"): this change runs beside rbs-plugins (`carat/plugins/`, `carat/plugin_api.rb`, `carat.rb`, `carat/version.rb`), rbs-adapters (`carat/adapters/` and `carat/drivers/`), and rbs-domain (`carat/domain/`), though its sprint file says it starts after the previous RBS sprint merges: it starts from main as it is, keeps to `carat/use_cases/` and `carat/ports/`, and merges origin/main before the archive and again before the push whenever main moved, resolving a conflict test first (the paths of both scopes in the Makefile, `docs/queue-feature.md`, the figures of `docs/spinel-notes.md`). The figures that were taken while the other sprints were open are named where they are recorded.
- What the zero covers (the user's decision of 2026-12-11, "Exclude Spinel's slots"): the widened slots and the strict-rbs errors that carat's code controls and that start in the layer. The slots Spinel generates itself (`__condr` and `__condk`, and the other kinds the rule of `classify` in `tools/spinel_warnings.sh` names) are left out by that rule, never by a raised number, and a slot an untyped caller in another sprint's paths starts is counted where it starts. What is left out is recorded with its counts in `docs/sprints/deferred.md` (task 6.1).
- Where a slot starts decides who fixes it: the guard counts a slot where the last located note of its chain is, so a call in the layer to a method of a port whose family returns a mix of kinds (a driver, a double, and a raising base) starts its slot in the layer, and is converted there, at the call, since the drivers belong to rbs-adapters and a port's return pin is applied only when every definition of the family declares it.
- The test of the layer, `tools/rbs_use_cases_test.sh`, compiles `test/editor_motions.rb` with the flags of the guard, which loads the doubles and so every family a double joins, and reads the log with the guard's own rule against the paths each group names. At d6d4a5f0 that program starts 81 slots in the layer, the same set as `bin/carat.rb` (76) and the runner (91) with the ones a test hands in, so one root stands for the three; the figures of task 6.2 are taken on all nine roots of rbs-foundations. The groups that need no compile run from `tools/tools_test.sh`.
- Review findings are applied test first as the contributor's rules say; each is a `[review]` task of `tasks.md`.

## What the typing found

Measured at d6d4a5f0 on the tree of main at 50b97154 (the merge of rbs-foundations), with `make widen-origins` and the guard's rule against `carat/use_cases/` and `carat/ports/`: `bin/carat.rb` starts 76 slots in the layer, the runner 91, `test/editor_motions.rb` 81, and the ports none. The chains fall into five kinds, each fixed where it starts:

- A method that ends in a bare `return`, an `if` modifier, an assignment, or a push answers a mix of kinds (a bool and nothing, an Array and nothing), and `-> void` does not make Spinel apply the return: `PluginEvents#flush` was the start of the chain of more than half of the 76, every method that returned its value (`PluginHost#flush`, `register`, `answer`, a listener's `ended`) widened with it. Such a method ends in `nil`.
- An answer of a port whose family disagrees (a driver's `IO.pipe` end, which types `untyped`, a double's `String`, a raising base) widens every slot it is passed to: the output of `begin_capture` and `begin_job`, the text of `read_within`, a path from `cwd` and `real_path`, a text from `read`. A pinned instance variable keeps the type the signature says (`@output: IO?`, `@text: String?`), a `.to_s` converts the scalar answers, and a private method with a pinned return stands for the list.
- A reader that takes a list widens it for every caller (a `__cond0` slot): the queue's round and the edit list are held in an instance variable pinned `Array[untyped]` and read through a reader that takes only the index, as `Testing#table` does.
- A subclass handed to a port method that two callers hand different subclasses (`AsyncPort#submit`) goes through a private method signed with the base type, as `InputController#submit` does.
- A base that raises (`ActionHandler#call`, `ExHandler#call`) joins `nil` into the return of every handler: the base answers an Outcome, as `FilePort#stat` answers `PathInfo.missing` for the same reason.

## The figures

Measured on 2026-12-12 at d6d4a5f0, the pin this worktree has (the user's decision holds the bump to 5d4a2888 until every RBS sprint has merged, so no figure of this change is taken at 5d4a2888 and every one names its pin), with `make build-baseline`, `make widen-origins`, and the guard's rule against `carat/use_cases/` and `carat/ports/`. The figures before are those of the tree of main at the commit below, taken again here in a detached worktree of that commit, not copied from the design of rbs-foundations; the figures after are those of this change's head. A slot is counted where its chain starts, as the guard counts it.

- main merged in: d3a1a197a3f5a46dd20b847c4db0286effcd4d56
- figures taken while the other sprints were open: all of them, on four cores that rbs-domain, rbs-adapters, and rbs-plugins were compiling on too (a load average of 4 to 5 throughout), so the wall seconds of a row compare badly and the analysis milliseconds and the counts compare well; main had moved only to 50b97154 when they were taken, and rbs-plugins merged after (its typing of carat/plugins/ is in the tree since the merge of main, so the tree's count of reasoned untyped is 140, one lower than the 141 measured here, and no figure of the tables holds a line of it), and the counts of the paths those sprints own (the slots located in them, and the six this layer shows as started by their callers) are those of main's files, which each of them will lower when it merges
- reasoned untyped in the layer: 12 before, 10 after
- reasoned untyped under carat: 143 before, 140 after
- analysis seconds won back: the runner's an_* is 47,936 ms cold against 46,234 ms before (1.7 seconds, 3.5 percent) and 48,286 ms on the edit row against 47,784, while its warm row reads 54,281 ms before and 47,238 ms after, which is the noise between two rows of one tree, not a win (the cold and warm rows of the same tree differ by up to 6 seconds); one test's an_* is 16,113 ms cold before and 16,885 ms after, 16,892 ms warm before and 16,051 after, so the typing wins back no analysis time of one test that shows, though it removes 188 of its 1,971 slots and 197 of the runner's 3,261
- re-narrowing rounds won back: none, the fixpoint takes 3 rounds for `bin/carat.rb` and one test and 4 for the runner, and the re-narrowing 2 for each, before and after; the builds of the elaboration (`an_elab_points`) fell from 18 to 17 for the release binary and a test program and stayed at 23 for the runner
- the guard: the compile of each root with `--strict-rbs` reports 1 error located in the layer before (the list a plugin's request hands, task 5.2) in every root but `test/domain_buffer.rb`, and none after; the errors located outside it are as many after (6, 13 for the runner, 2 for `test/domain_buffer.rb`) as before, which rbs-adapters, rbs-domain, and rbs-plugins fix in their paths

The rows of `make build-baseline`, on four cores shared with the other deliveries of that day, one test being `test/editor_motions.rb` and the edit being one line of `carat/domain/buffer.rb`:

| pin | typing | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | before | one test | cold | 49 | 272 | 16113 | 6847 | 13101 | 32500 | 13812 | 20254865 | 1971 |
| d6d4a5f0 | before | one test | warm | 36 | 290 | 16892 | 7186 | 13848 | 34012 | 0 | 20254865 | 1971 |
| d6d4a5f0 | before | one test | edit | 36 | 277 | 16361 | 7031 | 13434 | 33311 | 609 | 20254867 | 1971 |
| d6d4a5f0 | before | runner | cold | 141 | 626 | 47936 | 17161 | 49316 | 108292 | 25050 | 65670700 | 3261 |
| d6d4a5f0 | before | runner | warm | 132 | 869 | 54281 | 16955 | 51760 | 120224 | 0 | 65670700 | 3261 |
| d6d4a5f0 | before | runner | edit | 120 | 657 | 48286 | 18576 | 51928 | 111491 | 440 | 65670702 | 3261 |
| d6d4a5f0 | after | one test | cold | 44 | 287 | 16885 | 7660 | 13267 | 33498 | 8048 | 20234058 | 1783 |
| d6d4a5f0 | after | one test | warm | 34 | 289 | 16051 | 7010 | 13286 | 32588 | 0 | 20234058 | 1783 |
| d6d4a5f0 | after | one test | edit | 36 | 277 | 16208 | 6911 | 12870 | 32602 | 594 | 20234060 | 1783 |
| d6d4a5f0 | after | runner | cold | 174 | 609 | 46234 | 16294 | 51048 | 108752 | 56258 | 65639932 | 3064 |
| d6d4a5f0 | after | runner | warm | 120 | 616 | 47238 | 17681 | 54164 | 112199 | 0 | 65639932 | 3064 |
| d6d4a5f0 | after | runner | edit | 117 | 608 | 47784 | 16334 | 48005 | 108882 | 410 | 65639934 | 3064 |

The slots located in the layer, per root, before the typing (the tree of main) and after it: `located in the layer` is every slot whose warning is in a file of `carat/use_cases/` or `carat/ports/`; `starting in the layer` is what the guard fails (the last located note of the chain is in the layer, and Spinel does not make the slot and no signature declares it untyped), which the typing brought to 0 in every root; `made by Spinel` and `declared untyped` are left out of the count, and `started by a caller elsewhere` is located in the layer but starts in a file of another sprint (the deferred entry names the callers); `strict-rbs errors located` is the errors the compile with `--strict-rbs` reports in the layer; `elab builds` is the `an_elab_points` builds of the compile:

| pin | typing | root | located in the layer | starting in the layer | made by Spinel | declared untyped | started by a caller elsewhere | strict-rbs errors located | elab builds |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | before | bin/carat.rb | 715 | 76 | 577 | 61 | 6 | 1 | 18 |
| d6d4a5f0 | before | test/runner/run_all.rb | 740 | 91 | 598 | 64 | 6 | 1 | 23 |
| d6d4a5f0 | before | test/domain_buffer.rb | 379 | 52 | 266 | 59 | 7 | 0 | 18 |
| d6d4a5f0 | before | test/editor_motions.rb | 730 | 81 | 589 | 64 | 6 | 1 | 18 |
| d6d4a5f0 | before | test/ports_async.rb | 730 | 81 | 589 | 64 | 6 | 1 | 18 |
| d6d4a5f0 | before | test/use_cases_actions.rb | 730 | 81 | 589 | 64 | 6 | 1 | 18 |
| d6d4a5f0 | before | test/adapters_hover.rb | 730 | 81 | 589 | 64 | 6 | 1 | 18 |
| d6d4a5f0 | before | test/drivers_disk_files.rb | 730 | 81 | 589 | 64 | 6 | 1 | 18 |
| d6d4a5f0 | before | test/plugins_explorer.rb | 730 | 81 | 589 | 64 | 6 | 1 | 18 |
| d6d4a5f0 | after | bin/carat.rb | 575 | 0 | 528 | 41 | 6 | 0 | 17 |
| d6d4a5f0 | after | test/runner/run_all.rb | 613 | 0 | 550 | 57 | 6 | 0 | 23 |
| d6d4a5f0 | after | test/domain_buffer.rb | 264 | 0 | 218 | 39 | 7 | 0 | 17 |
| d6d4a5f0 | after | test/editor_motions.rb | 604 | 0 | 541 | 57 | 6 | 0 | 17 |
| d6d4a5f0 | after | test/ports_async.rb | 604 | 0 | 541 | 57 | 6 | 0 | 17 |
| d6d4a5f0 | after | test/use_cases_actions.rb | 604 | 0 | 541 | 57 | 6 | 0 | 17 |
| d6d4a5f0 | after | test/adapters_hover.rb | 604 | 0 | 541 | 57 | 6 | 0 | 17 |
| d6d4a5f0 | after | test/drivers_disk_files.rb | 604 | 0 | 541 | 57 | 6 | 0 | 17 |
| d6d4a5f0 | after | test/plugins_explorer.rb | 604 | 0 | 541 | 57 | 6 | 0 | 17 |

## Risks

- A test of the layer compiles a program for about 45 seconds and the delivery's test-first check runs each twice; the groups are few and each compiles once.
- The scope lines of the Makefile are the lines the other three RBS sprints add their paths to, so the merge of main may conflict there; each line holds one path per word, which resolves by keeping every path.
