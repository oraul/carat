# Design

## Context

The sprint file `docs/sprints/sprint.20261211T110412Z.md` has two tasks: type every slot Spinel widens in `carat/domain/` (`rbs-domain-unwidened`, sprint task 1) and fix every signature of the layer that the code contradicts (`rbs-domain-strict`, sprint task 2). Six themes in `tasks.md`: the readers and the boundary (json, manifest check, keymap), the patterns and the options, the buffers and the tables, the reading text, the layer in the scope with the figures, and the strict scope. A start applies one theme.

## Decisions

- The toolchain (the user's decision, not asked again): developed and measured at Spinel d6d4a5f0, the toolchain of this worktree; the bump to 5d4a2888 is held until every RBS sprint has merged, so every figure names its pin.
- Parallel deliveries (the user's decisions of 2026-12-11 and 2026-12-12): this sprint runs beside rbs-use-cases (`carat/use_cases/`, `carat/ports/`), rbs-plugins (`carat/plugins/`, `carat/plugin_api.rb`, `carat.rb`, `carat/version.rb`), and rbs-adapters (`carat/adapters/`, `carat/drivers/`), started from main at 50b97154, kept to the domain layer. Main is merged before the archive and again before the push whenever it moved; a conflict is resolved test first, the likely ones being the two scope lines of the Makefile, `UNTYPED_REASONS` of `test/lint.rb`, `docs/queue-feature.md`, and the figures of `docs/spinel-notes.md`. The figures taken while the other sprints were open are named in the section Figures after the typing.
- What the zero covers (the user's decision of 2026-12-11, "Exclude Spinel's slots"): the widened slots and strict-rbs errors that carat's code controls and that start in `carat/domain/`. The slots Spinel makes itself (the splat parameters `__condr` and `__condk` and the other kinds the guard's `classify` names) and the ones an untyped declaration makes are left out by that rule, never by a raised number; a slot an untyped caller in another sprint's paths starts is counted where it starts. What is left out is recorded with counts in `docs/sprints/deferred.md` (task 5.3).
- Where the work goes (a finding of the measurement, not a guess): at d6d4a5f0 the runner prints 3,261 widened slots; 220 are located in `carat/domain/` and the guard, with the layer in its scope, fails 90 distinct ones that start there. The other located slots are declared untyped, made by Spinel, or started by `test/`, the use cases, or an adapter. Almost all 90 are one shape: a method signed `-> void` whose body ends in a statement that is not `nil` (a modifier `if`, an assignment, a call that answers an Array or a bool), or that meets a bare `return`, so Spinel types its return as the meeting of the kinds, `untyped`. The same shape was met by the doubles (docs/spinel-notes.md, "What typing the test helpers taught"). The rest are `Search.match_at`, whose `MatchData` Spinel cannot pin and meets with `nil`, the untyped members of a parsed manifest handed to rules that name their parameters `untyped`, and the parsed-JSON readers.
- The fix of the shape: a void method ends in `nil` and returns `nil`, so every path answers the same kind, with no change of behavior (a void method's value is never read). The test of a task is the guard itself: its red commit adds the task's files to `RBS_WIDEN_SCOPE`, so `make test-one` of a test that compiles them fails on each slot that starts there, and its fix commit types them, so the same command passes. The last of the group tasks (5.1) replaces the list of files with the directory. A tools test, `tools/rbs_domain_test.sh`, holds the checks that are not a compile (the figures, the scope, the deferred entry, the docs).
- The parsed value stays untyped with its reason, and nothing more: `Json.parse` answers a value of any JSON type, so `Json.field` and `Json.element` keep `untyped` in their signatures (143 reasoned untyped are held by `test/lint.rb`). The two helpers behind them, `object_field` and `array_element`, took a pinned `Hash` and `Array` that the untyped caller widened anyway, so a slot of theirs started in the layer for no gain; they are folded into the two readers, which read the value after the `is_a?` check, the same poly index the generated code already used, and `UNTYPED_REASONS` goes down by the two signatures.
- `Search.match_at` answers a `SearchMatch` or nil (task 2.2): Spinel meets a `MatchData` with `nil` into `untyped`, and cannot pin the type, so a small record holds the match and answers `begin`, `end`, `size`, and `taken?` as the callers read them; the callers in the adapters and the use cases read `begin(0)`, `end(0)`, and `nil?` and need no change.
- A parameter a signature declares untyped (the user's decision of 2026-12-13, option a, "Go with recommendation"; task 7.1, 7.2): `Json.generate` and `Json.pretty_generate` take a value of any JSON type, signed `untyped` with the reason "JSON values are genuinely mixed", and the writer's `write(value, depth)`, `write_array`, `write_object`, and `write_string` are reached from them, so Spinel prints four `__cond0` parameter slots in `carat/domain/json.rb` whose one note, located at the call in the writer, says that an untyped `value` is passed on untraced (the fourth, `write_string`, says the passed `value` is String but was still untyped on round 3, a transient of the same parameter). Nothing in the layer can type them away. The guard's rule in `tools/spinel_warnings.sh` counts such a chain as declared untyped, apart and never failed: a located chain with a single note that names a passed local as untyped and untraced (or as the transient of that), where the local is a parameter of the method the note is located in and the signature of that method in carat says `untyped` for it with a reason after the signature, the same reason `tools/untyped_reasons.sh` and lint hold. The rule names that kind of chain, never a raised number or an allowance for a file; a chain from a parameter whose signature gives no reasoned untyped, or one with more than one note, still counts where it starts. The four slots, and their counts per root at d6d4a5f0, are recorded in the section The guard's rule for a reasoned untyped parameter (task 7.2).
- Review findings are applied test first as the contributor's rules say; each is a `[review]` task of `tasks.md`.

## Figures before the typing

Measured on 2026-12-12 at d6d4a5f0 on the tree of main at 50b97154, on four cores shared with the other deliveries of that day (a row is a measurement of its session; the analysis milliseconds, the rounds, the C bytes, and the counts are the figures that compare). The rows are those of `make build-baseline`, one test being `test/editor_motions.rb` and the edit a comment line inserted after the first line of `carat/domain/buffer.rb` in a copy of the tree.

| pin | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | one test | cold | 97 | 550 | 25838 | 11246 | 17574 | 48156 | 45206 | 20252063 | 1971 |
| d6d4a5f0 | one test | warm | 53 | 517 | 25059 | 9731 | 18297 | 48507 | 0 | 20252063 | 1971 |
| d6d4a5f0 | one test | edit | 46 | 328 | 23202 | 10931 | 16655 | 43022 | 640 | 20252065 | 1971 |
| d6d4a5f0 | runner | cold | 204 | 644 | 50257 | 17459 | 55092 | 119338 | 76401 | 65667554 | 3261 |
| d6d4a5f0 | runner | warm | 126 | 627 | 51933 | 19582 | 53989 | 117861 | 0 | 65667554 | 3261 |
| d6d4a5f0 | runner | edit | 124 | 639 | 51697 | 18182 | 51630 | 115277 | 463 | 65667556 | 3261 |

The analysis of the runner, cold, took 104,393 ms in all, its fixpoint 4 rounds and its re-narrowing 2 rounds; one test took 42,962 ms, its fixpoint 3 rounds and its re-narrowing 2 rounds.

The slots of the layer per root, from `make widen-origins` and the guard's rule with `carat/domain/` in its scope: `widened` is the number of slots printed, `located` those in a file of the layer, `starting` the distinct ones whose chain starts there (what the guard fails), and `strict-rbs errors` those the compile with `--strict-rbs` printed that are located in the layer. The layer holds 156 files and 45 reasoned untyped signature lines in 19 of them.

| pin | typing | root | widened | located in the layer | starting in the layer | strict-rbs errors in the layer |
| --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | before | bin/carat.rb | 1809 | 217 | 90 | 0 |
| d6d4a5f0 | before | test/runner/run_all.rb | 3261 | 220 | 90 | 0 |
| d6d4a5f0 | before | test/domain_buffer.rb | 1163 | 196 | 73 | 0 |
| d6d4a5f0 | before | test/editor_motions.rb | 1971 | 218 | 90 | 0 |

The strict-rbs errors the compiles print (7 for bin/carat.rb and test/editor_motions.rb, 2 for test/domain_buffer.rb, 14 distinct for the runner) are located in `carat/plugins/git/plugin.rb`, `carat/adapters/json_rpc_language_gateway.rb`, `carat/adapters/editor_assembly.rb`, `carat/use_cases/plugins/file_requests.rb`, `test/`, and the root of the runner: none in the layer. Two of them name a signature of the layer, `LineDelta.change` taking `Array[String]` where `JsonRpcLanguageGateway` passes an untyped list, located at the call; they belong to the adapters sprint.

## The guard's rule for a reasoned untyped parameter

The user's decision of 2026-12-13 (option a): a located chain whose only note says that an untyped parameter is passed on untraced is counted as declared untyped, not failed, when the signature in carat of the method the note is located in says untyped for that parameter with a reason that lint holds. `Json.generate` and `Json.pretty_generate` take a value of any JSON type, signed `untyped # JSON values are genuinely mixed`, and hand it to the writer, so the four parameters of the writer in `carat/domain/json.rb` that the value reaches are widened to untyped, each by one note located in `Json::Writer#write`, where the parameter `value` is passed on untraced:

- `write` (line 370): the note at line 77 says the passed `value` is untyped, untraced from there.
- `write_array` (line 400) and `write_object` (line 418): the notes at lines 382 and 384 say the same of `value`.
- `write_string` (line 440): the note at line 380 says the passed `value` is String, but on round 3 of inference it was still untyped and the slot kept that, a transient of the same parameter; the rule reads it the same way, since the local it names is the reasoned untyped parameter of `write`.

The rule is read by `classify` in `tools/spinel_warnings.sh` from the source: the note is the chain's one note and has a location, the local it names is a parameter of the `def` that encloses the note's line, and the signature line above that `def` says `untyped` at that parameter's position (not `Array[untyped]`, not another position) with a reason after the signature. Such a slot is counted in the guard's "declared untyped" line, apart, and never failed, whatever the scope; the rule names that kind of chain, never a raised number or an allowance for a file, and a chain from a parameter with no reasoned untyped still fails where its chain starts (a bare `untyped`, another position, a local that is no parameter, a second note, a file that is not there). `tools/rbs_guard_test.sh reasoned` holds both sides.

Measured at d6d4a5f0 on the tree of this change (after tasks 1.1 to 2.3 and the merge of main at d3a1a197), each root compiled to C with `make widen-origins`; the guard, with `carat/domain/json.rb` in its scope, counts all of them as declared untyped and fails none:

| pin | root | __cond0 slots of carat/domain/json.rb | counted as declared untyped |
| --- | --- | --- | --- |
| d6d4a5f0 | bin/carat.rb | 4 | 4 |
| d6d4a5f0 | test/runner/run_all.rb | 4 | 4 |
| d6d4a5f0 | test/domain_buffer.rb | 0 | 0 |
| d6d4a5f0 | test/editor_motions.rb | 4 | 4 |

`test/domain_buffer.rb` never reaches the writer, so it prints none of the four.

## Risks

- A compile is a minute or two for one test and more for the runner, on shared cores, so the tasks are grouped by file and each red and fix is one compile of one test.
- The scope lists grow by task and are replaced by the directory in task 5.1; a merge of main that touches the same line is resolved by keeping both sides' paths.
