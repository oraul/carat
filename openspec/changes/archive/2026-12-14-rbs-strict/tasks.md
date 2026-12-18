# Tasks

## 1. The guard has no scope

- [x] 1.1 A widened slot or a strict-rbs error fails every kind of build wherever it starts or is located, a bundled file of the toolchain aside [sprint 1] (test: sh tools/rbs_strict_test.sh guard)
- [x] 1.2 A compile that --strict-rbs refuses fails at once and is never compiled again [sprint 1] (test: sh tools/rbs_strict_test.sh once)
- [x] 1.3 The runner's compile of make test-build prints no line of compiling again and analyzes once [sprint 1] (gone: ! sh tools/rbs_strict_test.sh runner-once)

## 2. Every compile carries both flags

- [x] 2.1 The header generator is signed so --strict-rbs passes, and its compiles go through the guard with both flags [sprint 1] (test: sh tools/rbs_strict_test.sh header)
- [x] 2.2 The analysis budget, the baseline, and the widening origins compile with both flags through the guard [sprint 1] (test: sh tools/rbs_strict_test.sh measures)
- [x] 2.3 A check run by make compiles a probe that widens a slot and one that contradicts a signature and fails on each [sprint 1] (test: sh tools/rbs_strict_test.sh probes)
- [x] 2.4 Every group of the test that needs no compile has a case in tools/tools_test.sh [sprint 1] (test: sh tools/rbs_strict_test.sh wired)

## 3. The rule and the figures

- [x] 3.1 docs/conventions.md and docs/spinel-notes.md say every compile fails on a widened slot or a strict-rbs error [sprint 2] (test: sh tools/rbs_strict_test.sh docs-rule)
- [x] 3.2 One entry of docs/sprints/deferred.md records the slots born in the toolchain's bundled files, with counts per root and pin [sprint 2] (test: sh tools/rbs_strict_test.sh deferred)
- [x] 3.3 The notes and the design record the baseline rows, the widened counts, and the phases the bump regressed, at the pin the Makefile names [sprint 2] (test: sh tools/rbs_strict_test.sh figures)
- [x] 3.4 ANALYSIS_ROUNDS is 1, the figure both roots measure, and never raised [sprint 2] (test: sh tools/rbs_strict_test.sh tighten)

## 4. Review findings

- [x] 4.1 The bundled-file rule matches /lib/spinel/ anywhere in an origin path (finding: The bundled-file rule matches /lib/spinel/ anywhere in an origin path) [review] (test: sh tools/rbs_strict_test.sh anchor)
- [x] 4.2 The guard still narrows itself when RBS_WIDEN_SCOPE is set in the environment (finding: The guard still narrows itself when RBS_WIDEN_SCOPE is set in the environment) [review] (test: sh tools/rbs_strict_test.sh ignore)
- [x] 4.3 Strict-error measuring groups still set a RBS_STRICT_SCOPE that check ignores (finding: Strict-error measuring groups still set a RBS_STRICT_SCOPE that check ignores) [review] (test: sh tools/rbs_strict_test.sh strict-var)
- [x] 4.4 make profile compiles bench/keys.rb with no RBS flags and outside the guard (finding: make profile compiles bench/keys.rb with no RBS flags and outside the guard) [review] (test: sh tools/rbs_strict_test.sh profile)
- [x] 4.5 make tools-test now needs the Spinel toolchain, which CI does not install for a documentation-only change (finding: make tools-test now needs the Spinel toolchain, which CI does not install for a documentation-only change) [review] (test: sh tools/rbs_strict_test.sh no-spinel)
- [x] 4.6 A refused compile prints its strict-rbs errors twice (finding: A refused compile prints its strict-rbs errors twice) [review] (test: sh tools/rbs_strict_test.sh once-report)
- [x] 4.7 The deferred entry says a carat slot whose chain ends in a bundled file fails, the guard counts it apart (finding: The deferred entry says a carat slot whose chain ends in a bundled file fails, the guard counts it apart) [review] (test: sh tools/rbs_strict_test.sh deferred-where)
- [x] 4.8 The design's list of test groups leaves out deferred-where (finding: The design's list of test groups leaves out deferred-where) [review] (test: sh tools/rbs_strict_test.sh design-groups)
- [x] 4.9 A comment of classify still says a slot is left out of the scope (finding: A comment of classify still says a slot is left out of the scope) [review] (test: sh tools/rbs_strict_test.sh classify-note)
- [x] 4.10 Notes still speak of a scope the guard no longer has (finding: Notes still speak of a scope the guard no longer has) [review] (test: sh tools/rbs_strict_test.sh notes-scope)
- [x] 4.11 The notes still say a slot or a strict-rbs error fails a build only inside scopes (finding: The notes still say a slot or a strict-rbs error fails a build only inside scopes) [review] (test: sh tools/rbs_strict_test.sh notes-wherever)

## 5. CI

- [x] 5.1 A worktree add that fails once is tried again, so a proof run beside another is never refused for it [sprint 1] (test: sh tools/workflow_test.sh tdd-worktree-retry)
