# Tasks

## 1. The inline RBS rule reads every program

- [x] 1.1 The lint rule of inline RBS reads test/, bench/, and bin/ besides carat/, the programs not yet signed named in one list that only shrinks [sprint 1] (test: make test-one T=test/lint.rb)
- [x] 1.2 bench/keys.rb signs every method and leaves the signing debt [sprint 1] (test: sh tools/rbs_tests_test.sh bench)

## 2. Sign the test programs

- [x] 2.1 Every method of the domain, ports, config, json, testing, and doubles tests is signed and leaves the signing debt [sprint 1] (test: sh tools/rbs_tests_test.sh sign-domain)
- [x] 2.2 Every method of the adapters tests is signed and leaves the signing debt [sprint 1] (test: sh tools/rbs_tests_test.sh sign-adapters)
- [x] 2.3 Every method of the use case, drivers, plugins, docs, and smoke tests is signed and leaves the signing debt [sprint 1] (test: sh tools/rbs_tests_test.sh sign-use)
- [x] 2.4 Every method of the editor tests whose name starts with a to e is signed and leaves the signing debt [sprint 1] (test: sh tools/rbs_tests_test.sh sign-editor-ae)
- [x] 2.5 Every method of the editor tests whose name starts with f is signed and leaves the signing debt [sprint 1] (test: sh tools/rbs_tests_test.sh sign-editor-f)
- [x] 2.6 Every method of the editor tests whose name starts with g to z is signed and leaves the signing debt [sprint 1] (test: sh tools/rbs_tests_test.sh sign-editor-gz)
- [x] 2.7 Every method of the lint tests is signed and the signing debt is gone from test/lint.rb [sprint 1] (test: sh tools/rbs_tests_test.sh sign-lint)

## 3. The reasons and the docs

- [x] 3.1 The reasoned untyped of test/, bench/, and bin/ is held by a budget that only goes down, and no untyped there lacks its reason [sprint 1] (test: sh tools/rbs_tests_test.sh untyped)
- [x] 3.2 docs/conventions.md and docs/spinel-notes.md say the rule reads the programs, the debt is gone, and what signing them taught [sprint 1] (test: sh tools/rbs_tests_test.sh docs-rule)

## 4. No widened slot starts in a program

- [x] 4.1 No widened slot starts in bench/ or bin/ for the key benchmark and bin/carat.rb [sprint 2] (gone: ! sh tools/rbs_tests_test.sh unwidened-bin)
- [x] 4.2 No widened slot starts in the domain, ports, config, json, testing, and doubles tests for the runner [sprint 2] (gone: ! sh tools/rbs_tests_test.sh unwidened-domain)
- [x] 4.3 No widened slot starts in the adapters tests for the runner [sprint 2] (gone: ! sh tools/rbs_tests_test.sh unwidened-adapters)
- [x] 4.4 No widened slot starts in the use case, drivers, plugins, docs, and smoke tests for the runner [sprint 2] (test: sh tools/rbs_tests_test.sh unwidened-use)
- [x] 4.5 No widened slot starts in the editor tests for the runner [sprint 2] (test: sh tools/rbs_tests_test.sh unwidened-editor)
- [x] 4.6 No widened slot starts in the lint tests, or anywhere in test/ or test/runner/, for the runner and for a named test of each group [sprint 2] (gone: ! sh tools/rbs_tests_test.sh unwidened-all)

## 5. The scopes

- [x] 5.1 No strict-rbs error is located in test/, bench/, or bin/ or names them, for the programs measured [sprint 2] (gone: ! sh tools/rbs_tests_test.sh strict)
- [x] 5.2 The widening scope names test/, bench/, and bin/, so a build fails on a slot started there [sprint 2] (test: sh tools/rbs_tests_test.sh widen-scope)
- [x] 5.3 The strict scope names test/, bench/, and bin/, so a build fails on a strict-rbs error located there [sprint 2] (test: sh tools/rbs_tests_test.sh strict-scope)

## 6. What is left and the figures

- [x] 6.1 One entry of docs/sprints/deferred.md records the slots Spinel makes and the callers elsewhere that start the rest, with counts per root and pin [sprint 2] (test: sh tools/rbs_tests_test.sh deferred)
- [x] 6.2 Every group of the test that needs no compile has a case in tools/tools_test.sh [sprint 2] (test: sh tools/rbs_tests_test.sh wired)
- [x] 6.3 main is merged in, and the design records the baseline rows, the counts of widened slots, the runner's re-narrowing rounds, and the reasoned untyped before and after, at the pin the Makefile names [sprint 2] (test: sh tools/rbs_tests_test.sh figures)

## 7. The verify fix

- [x] 7.1 The groups of the guard test hold under the scopes a caller exports, as make exports them for tools-test [sprint 2] (test: sh tools/rbs_guard_test.sh exported)

## 8. The CI fix

- [x] 8.1 The test program that make new-test writes signs its helper and its main, so make lint passes on the generators' output [sprint 2] (test: sh tools/rbs_tests_test.sh generated)

## 9. The CI fix, the lint test

- [ ] 9.1 The lint test builds with no unresolved call on a poly receiver, its readers and keywords signed with the record they return [sprint 2] (test: sh tools/rbs_tests_test.sh lint-builds)
