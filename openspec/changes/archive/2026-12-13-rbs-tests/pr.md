chore(rbs-tests): sign the test programs and widen both scopes

## Summary

Signs every method of the test programs, the key benchmark, and bin with inline RBS, and brings the widened slots and the strict-rbs errors that carat's code controls and that start there to zero. Spinel types a method's parameters once for the whole program and every test is in the one runner, so an untyped argument a test hands a library method widened it for every test and for the editor; the guard now names test, bench, and bin in both of its scopes so a build fails on one. The lint rule of inline RBS reads those directories through a signing debt list that only shrinks and is gone at the end, and the change adds no editor behavior.

---

## Changes

- Widen the lint rule of inline RBS to test, bench, and bin, with a list of the unsigned programs that only shrinks, a budget of 361 reasoned untyped for the programs that only goes down, and a reason required on every untyped.
- Sign every def and attr of the test programs and of the key benchmark, 1,616 methods, an untyped only where a value is genuinely mixed, each with its reason.
- Remove the 82 widened slots that started in 26 test programs: void plugin methods of the test doubles end in nil, one helper per test types a handed subclass as its base class, and table values and untyped reads go through typed helpers before a signed method.
- Add test, bench, and bin to the widening scope and to the strict scope of the Makefile, so the guard fails a build on a slot or a strict-rbs error started or located there.
- Add tools/rbs_tests_test.sh, one case per group of the change, and wire every group that needs no compile into tools/tools_test.sh.
- Fix the guard test so its groups hold under the scopes a caller exports, as make exports them for tools-test.
- Record in docs/sprints/deferred.md the slots Spinel makes itself and the ones a signature declares untyped, with counts per root and pin, as the user decided to exclude them.
- Document in docs/conventions.md and docs/spinel-notes.md that the rule reads the programs, that the debt is gone, and what signing them taught, and list the new files in docs/codebase-map.md.
- Record in the design the figures before and after at the pin the Makefile names: the runner goes from 3,073 widened slots to 2,516 and from 535 slots starting in the programs to 0, and the runner needs 1 re-narrowing round where it needed 2.

---

## Testing

- Run the test of every task first and again after its fix through the workflow check, all 24 tasks confirmed, the groups that find nothing confirmed as gone searches.
- Run make test-one on test/lint.rb, which passes with 46 slots declared untyped and none made by Spinel counted as a failure.
- Run the guard test group for the exported scopes and the wired group of the programs test, both pass.
- Compile the runner and a named test of each group with the widening scope on test, bench, and bin, 0 slots start there at Spinel d6d4a5f0.
- Run the security review of the diff, which reported no finding, so the change has no review task.
- Run the code review of the diff, which reported no finding, so the change has no review task.

---

## Notes

Every figure is taken at Spinel d6d4a5f0, the pin the Makefile names, since the user holds the bump to 5d4a2888 until every RBS sprint has merged. This sprint ran beside rbs-use-cases, rbs-domain, and rbs-adapters, which have all merged, so the before rows are main at d3a1a197 and the after rows are this branch with those three merged, and only the column of slots starting in the programs is this change's own. By the user's answer of option b, carat/adapters is untouched and the strict scope was added once the adapters had merged. Slots Spinel generates itself, such as the splat parameters, are left out by the guard's rule and never by a raised number, and the returns of void methods that the guard reads as declared untyped stay counted there until the strict sprint tells them apart, both recorded in deferred.md.
