# Tasks

## 1. The counted-apart slots by cause (sprint task 1)

- [x] 1.1 Classify every counted-apart slot of a log by cause, in a mode of the guard (tools/spinel_warnings.sh classes) [sprint 1] (test: sh tools/rbs_escapes_test.sh classes)
- [x] 1.2 Record the table of every root, bin/carat.rb, the runner, and each shard, in the design, summing to the guard's line [sprint 1] (test: sh tools/rbs_escapes_test.sh table)

## 2. The record members (sprint task 2)

- [x] 2.1 Make lint fail a Data or Struct member with no pin, and pin the members of the carat and test records [sprint 2] (test: make test-one T=test/lint.rb)

## 3. The carat-side classes a signature closes (sprint task 3)

- [x] 3.1 Make lint fail a base method that raises NotImplementedError with no return signature, and sign the Host family and the ports in one commit each [sprint 3] (test: make test-one T=test/lint_abstract.rb)
- [x] 3.2 Close the synthesized returns and the `# @rbs skip` returns a signature closes, measured before and after per root [sprint 3] (test: sh tools/rbs_escapes_test.sh closed)

## 4. The ratchet (sprint task 4)

- [x] 4.1 Hold the carat-side counts per root, once each, and fail a compile over them with the root, the class, the counts, and the slots [sprint 4] (test: sh tools/rbs_escapes_test.sh ratchet)

## 5. What only Spinel can change (sprint task 5)

- [x] 5.1 Hold every class only Spinel can change in docs/deferred.md with its figures per root at the pin [sprint 5] (test: sh tools/rbs_escapes_test.sh deferred)

## 6. Review round 1.1 (sprint task 6)

- [x] 6.1 ESCAPE_BUDGET in the environment silently turns off the ratchet of every make target (finding: ESCAPE_BUDGET in the environment silently turns off the ratchet of every make target) [review] (test: sh tools/rbs_escapes_test.sh budget_env)
- [x] 6.2 An assertion of the plugin-layer test is dropped and an archived design is edited so the test passes (finding: An assertion of the plugin-layer test is dropped and an archived design is edited so the test passes) [review] (test: sh tools/rbs_plugins_test.sh untyped)
- [x] 6.3 record_member_problems scans past a one-line record to the next end at the same indent (finding: record_member_problems scans past a one-line record to the next end at the same indent) [review] (test: make test-one T=test/lint_one_line_record.rb)

## 7. Review round 1.2 (sprint task 7)

- [x] 7.1 The budget_env group of rbs_escapes_test.sh is not run by the tools test (finding: The budget_env group of rbs_escapes_test.sh is not run by the tools test) [review] (test: sh tools/rbs_escapes_test.sh wired)
- [x] 7.2 Comment says every tools test script sets CARAT_TOOLS_TEST, but only 12 of 53 do (finding: Comment says every tools test script sets CARAT_TOOLS_TEST, but only 12 of 53 do) [review] (test: sh tools/rbs_escapes_test.sh marker_words)
- [x] 7.3 A record class line with a trailing comment ending in ' end' is read as a one-line record (finding: A record class line with a trailing comment ending in ' end' is read as a one-line record) [review] (test: make test-one T=test/lint_record_comment.rb)

## 8. Review round 1.3 (sprint task 8)

- [x] 8.1 make generators-check fails under the ratchet of task 4.1: the five scaffolds add slots over the held counts of the shards (finding: make generators-check fails under the ratchet of task 4.1) [review] (test: sh tools/rbs_escapes_test.sh generators)

## 9. Review round 1.4 (sprint task 9)

- [x] 9.1 spinel-notes and conventions do not describe the escape ratchet and still say the carat-side counted-apart slots are never failed (finding: spinel-notes and conventions do not describe the escape ratchet and still say the carat-side counted-apart slots are never failed) [review] (test: sh tools/rbs_escapes_test.sh docs)

## 10. Verify fix (sprint task 10)

- [x] 10.1 The escapes test reads the design of the plan's archive, not the change's, once both are archived [review] (test: sh tools/rbs_escapes_test.sh archived)
- [x] 10.2 The plugins test reads the design of the plan's archive, not the change's, once both are archived [review] (test: sh tools/rbs_plugins_test.sh archived)

## 11. CI fix (sprint task 11)

- [x] 11.1 The benchmark program of make bench-budget compiles with no pointer type mismatch in the manual async double (test: sh tools/rbs_escapes_test.sh bench_compile)

## 12. Review round 3.1 (sprint task 12)

- [x] 12.1 The pull request text predates the CI fix of task 11.1 and its Testing figures are stale (finding: The pull request text predates the CI fix of task 11.1 and its Testing figures are stale) [review] (test: sh tools/rbs_escapes_test.sh pr_text)

## 13. Review round 3.2 (sprint task 13)

- [ ] 13.1 Pull request Testing line still counts four review rounds and eight findings (finding: Pull request Testing line still counts four review rounds and eight findings) [review] (test: sh tools/rbs_escapes_test.sh pr_review_count)

## Decided by the user

- The plugin layer's reasoned untyped goes from 8 to 10: the user's answer of 2026-12-15 on task 2.1 ("take the 10 route"): the four Manifest members (actions, commands, options, option_types) are pinned untyped with a reason, as bindings is, the explorer's two lists are typed, the layer's recorded figure and the rows of tools/rbs_plugins_test.sh that read it move to 10, UNTYPED_REASONS stays at 121 (then 119) and PROGRAM_UNTYPED_REASONS at 361, no other figure, budget, ratio or guard is raised, and docs/deferred.md holds the refactor of ManifestCheck that brings the layer back to 6, which is not done here

- The copy of make generators-check compiles against a held budget of its own: the user's answer of 2026-12-15 on the findings of round 1.1 under the standing rule, route (c): tools/escape_budget.txt stays as it is and no held count rises; tools/generators_check.sh derives the copy's budget at run time from the real rows plus the exact slots the five scaffolds add (per shard, never-bound +2 and synth-return +3 at Spinel d6d4a5f0, each with its cause in the design), the ratchet stays on for the copy, and a scaffold that adds one slot more than the held delta, or a real row that rises, still fails the copy's compile
