chore(domain): type the domain layer under the widening guard

## Summary

Types the whole domain layer, carat/domain/, so that no widened slot that carat's code controls starts there and no strict-rbs error is located there, and makes the compile guard hold both from now on. Spinel types a method's parameters once for the whole program and every test shares one runner, so a slot widened to untyped in the layer is widened everywhere, and 90 distinct ones started in the layer at the pinned Spinel d6d4a5f0, almost all a method signed void whose last statement was not nil.

---

## Changes

- Fix the 90 slots that started in the layer: every void method of the layer ends in nil, so each path answers the same kind and no behavior changes, as a void method's value is never read.
- Change Search.match_at to answer a typed SearchMatch or nil in the new carat/domain/search_match.rb, since Spinel cannot pin a MatchData and met it with nil into untyped.
- Change Json.field and Json.element to read the parsed value in place and fold in their two helpers, and make manifest_check.rb read each untyped member of a manifest into a local where its rules check it.
- Extend the guard in tools/spinel_warnings.sh so that a located widened-slot chain whose only note passes an untyped parameter on untraced counts as declared untyped when that parameter's signature says untyped with a reason lint holds, as Json.generate and Json.pretty_generate do, per the user's choice of option a; the rule names that kind of chain, never a raised number or an allowance for a file, and a chain from a parameter with no reasoned untyped still fails.
- Read the def parameters of that rule at depth 1, so a comma inside a default or a bracket no longer shifts the parameter's position, which closes the one finding of the code review.
- Put carat/domain/ whole into the guard's widening scope and into its strict scope in the Makefile, so a compile fails on a slot widened or a strict-rbs error located in the layer; the strict-rbs count there is zero before and after.
- Record in the design the baseline rows and the layer's slot counts per root at d6d4a5f0 before and after the typing, the strict-rbs errors per root, the four __cond0 slots of carat/domain/json.rb, and which figures were taken while the other sprints were open.
- Record in docs/sprints/deferred.md what the guard leaves out of the layer, with counts per root and pin: the slots Spinel makes itself, those declared untyped with a reason, and the one that a caller elsewhere starts.
- Document what typing the layer taught in docs/spinel-notes.md, docs/conventions.md, docs/codebase-map.md, and docs/queue-feature.md, and add tools/rbs_domain_test.sh with its groups and the test test/domain_last_change_void.rb.
- Fix four failures of verify after the merge of main: the queue file's budget, the backlog sweep's keep_views group, the use cases test's held count, and LastChange#unmeasure, which now ends in nil.

---

## Testing

- Run sh tools/workflow.sh tdd for the change: all 27 tasks confirmed, each test red on its test commit and green on its fix commit, run-exit 0.
- Run sh tools/rbs_guard_test.sh, which holds the rule for a reasoned untyped parameter on both sides and the depth-1 split, all pass.
- Run the groups docs, deferred, guard-rule, and queue-budget of tools/rbs_domain_test.sh and sh tools/untyped_reasons_test.sh docs, all pass, and make docs-lint, all pass.
- Measure at d6d4a5f0 with make widen-origins on bin/carat.rb, the runner, test/domain_buffer.rb, and test/editor_motions.rb: no slot starts in the layer in any root, against 90, 90, 73, and 90 before.
- Run the security review of the diff from origin/main: no finding.
- Run the code review of the diff from origin/main: one finding, that the guard split a def's parameters on every comma, closed by task 8.1 with its own red test, and the next round had no finding.

---

## Notes

The Spinel bump to 5d4a2888 is held by the user's decision until every RBS sprint has merged, so every figure names its pin d6d4a5f0 and none claims analysis time won: the seconds are inside the noise of shared cores and the re-narrowing rounds did not move. rbs-use-cases and rbs-adapters were open beside this change, so a count of a slot located in their layers is theirs and moves when they merge; rbs-plugins merged as d3a1a197 and main is merged in. The one slot a caller elsewhere starts, LineDelta.change handed an untyped list by the language gateway, is left to rbs-adapters, and the slots Spinel generates itself are left out by the guard's rule for that kind, never by a raised number, with counts in docs/sprints/deferred.md.
