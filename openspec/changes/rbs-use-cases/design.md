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

## Risks

- A test of the layer compiles a program for about 45 seconds and the delivery's test-first check runs each twice; the groups are few and each compiles once.
- The scope lines of the Makefile are the lines the other three RBS sprints add their paths to, so the merge of main may conflict there; each line holds one path per word, which resolves by keeping every path.
