# Tasks

## 1. The widening scope and the git plugins

- [x] 1.1 The widening scope names carat/plugins/, carat/plugin_api.rb, carat.rb, and carat/version.rb, so a build fails on a slot widened there [sprint 1] (test: sh tools/rbs_plugins_test.sh widen-scope)
- [x] 1.2 No widened slot starts in carat/plugins/git/ or carat/plugins/git_signs/ for the git panel test [sprint 1] (test: sh tools/rbs_plugins_test.sh git)

## 2. The explorer, containers, and finder plugins

- [x] 2.1 No widened slot starts in carat/plugins/explorer/ for the explorer test [sprint 1] (test: sh tools/rbs_plugins_test.sh explorer)
- [x] 2.2 No widened slot starts in carat/plugins/containers/ for the containers panel test [sprint 1] (test: sh tools/rbs_plugins_test.sh containers)
- [x] 2.3 No widened slot starts in carat/plugins/finder/ for the finder test [sprint 1] (test: sh tools/rbs_plugins_test.sh finder)

## 3. The tokenizers

- [x] 3.1 No widened slot starts in carat/plugins/ruby/, carat/plugins/dockerfile/, or carat/plugins/hello/ for the Ruby plugin test [sprint 1] (test: sh tools/rbs_plugins_test.sh tokens)

## 4. The whole layer

- [x] 4.1 No widened slot starts in the layer, plugin_api.rb, carat.rb, carat/version.rb, and the generated registry included, for bin/carat.rb or the test runner [sprint 1] (test: sh tools/rbs_plugins_test.sh layer)
- [x] 4.2 One entry of docs/sprints/deferred.md records the slots Spinel makes and the callers that start the rest, with counts per root and pin [sprint 1] (test: sh tools/rbs_plugins_test.sh deferred)
- [x] 4.3 Every group of the test that needs no compile has a case in tools/tools_test.sh [sprint 1] (test: sh tools/rbs_plugins_test.sh wired)
- [x] 4.4 main is merged in, and the design records the baseline rows, the counts of widened slots, and the reasoned untyped before and after, at the pin the Makefile names [sprint 1] (test: sh tools/rbs_plugins_test.sh figures)

## 5. The strict scope

- [x] 5.1 The strict scope names carat/plugins/, carat/plugin_api.rb, carat.rb, and carat/version.rb, so a build fails on a strict-rbs error located there [sprint 2] (test: sh tools/rbs_plugins_test.sh strict-scope)
- [x] 5.2 No strict-rbs error is located in the layer or names it, for bin/carat.rb and the programs measured [sprint 2] (gone: ! sh tools/rbs_plugins_test.sh strict)
- [x] 5.3 Every untyped left in the layer's signatures carries its reason, and the layer holds fewer than at the start, with the count of test/lint.rb lowered to match [sprint 2] (test: sh tools/rbs_plugins_test.sh untyped)
- [x] 5.4 docs/conventions.md and docs/spinel-notes.md say the scopes name the layer and what typing it taught [sprint 2] (test: sh tools/rbs_plugins_test.sh docs)

## 6. The key benchmark

- [x] 6.1 No strict-rbs error is located in the layer or names it for the key benchmark compile of bench-budget [sprint 2] (test: sh tools/rbs_plugins_test.sh strict-bench)

## 7. Review round 2.1

- [x] 7.1 The pitfall blames a builtin class, but the clash is with bench/keys.rb's top-level encode (finding: The pitfall blames a builtin class, but the clash is with bench/keys.rb's top-level encode) [review] (test: sh tools/rbs_plugins_test.sh pitfall-cause)

## 8. The CI checkout

- [x] 8.1 The foundations figures check does not fail where CI's two-commit checkout lacks the merged commit of main [sprint 2] (test: sh tools/rbs_helpers_test.sh shallow)
- [x] 8.2 The plugin figures check does not fail where CI's two-commit checkout lacks the merged commit of main [sprint 2] (test: sh tools/rbs_plugins_test.sh shallow)

## 9. Review round 3.1

- [x] 9.1 The pull request text predates tasks 8.1 and 8.2 and no longer matches the change (finding: The pull request text predates tasks 8.1 and 8.2 and no longer matches the change) [review] (test: sh tools/rbs_plugins_test.sh pr-text)

## 10. The generated plugin

- [x] 10.1 The plugin that make new-plugin writes widens the return of its on_action, which fails the build of generators-check in CI [sprint 2] (test: sh tools/rbs_plugins_test.sh generated-plugin)

## 11. Review round 1.1

- [x] 11.1 The pitfall says no builtin class has an encode, but Spinel's runtime lists one (finding: The pitfall says no builtin class has an encode, but Spinel's runtime lists one) [review] (test: sh tools/rbs_plugins_test.sh pitfall-builtin)
- [x] 11.2 The Testing section counts one code-review finding, but the tasks hold two [review] findings (finding: The Testing section counts one code-review finding, but the tasks hold two [review] findings) [review] (test: sh tools/rbs_plugins_test.sh pr-findings)

## 12. Review round 1.2

- [x] 12.1 The notes say the layer needed no strict-rbs fix, the design and pull request text say the change removed two errors (finding: The notes say the layer needed no strict-rbs fix, the design and pull request text say the change removed two errors) [review] (test: sh tools/rbs_plugins_test.sh notes-strict)
- [x] 12.2 A comma is missing in the entry's list of declared untyped (finding: A comma is missing in the entry's list of declared untyped) [review] (test: sh tools/rbs_plugins_test.sh deferred-comma)

## 13. Review round 1.3

- [x] 13.1 Testing section lists the no-compile groups run but omits notes-strict and deferred-comma (finding: Testing section lists the no-compile groups run but omits notes-strict and deferred-comma) [review] (test: sh tools/rbs_plugins_test.sh pr-groups)
