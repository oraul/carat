feat(rbs): add the RBS baseline and guard tools, type test helpers

## Summary

Adds the tools every RBS sprint measures and guards with, and types the test harness, the test support and the doubles so no widened slot that carat's code controls starts there. The user asked for full RBS coverage with the strict checks on so nothing is forgotten again, and Spinel types a method's parameters once for the whole program, so a slot a test or a double widens is widened for every test in the runner. The guard counts a slot where its chain starts, and the slots Spinel makes itself are left out of its count by a rule that names them, never by a raised number.

---

## Changes

- Add make build-baseline, which prints the build-time rows of one test and of the runner (cold, warm, and after a one-line edit made in a copy of the tree) with the widened count, the same way for every sprint.
- Add make widen-origins, which counts the widened slots of a compile per file and per origin, split into test and its helpers against carat's own code.
- Change tools/spinel_warnings.sh so every Spinel compile passes --warn-widen and --strict-rbs and fails on a widened slot or a strict-rbs error that starts in the widening or strict scope, two lists of paths a layer adds itself to; one outside the scope is counted and printed.
- Change the guard to count a widened slot where its chain starts and to leave out, printed apart, the slots Spinel makes itself (the splat parameters it adds, a chain with no place, a value with no typed form).
- Add a lint rule that requires a short reason on every untyped in a signature under carat/ and holds the count of reasons so it only goes down, and give every untyped signature its reason or its type.
- Type carat/testing.rb, carat/test_support.rb and carat/doubles/ and name them in both scopes, so no widened slot that carat's code controls starts there and no strict-rbs error is located there.
- Fix Testing#table, which kept its row in a field that a nested table clobbered, and MemoryFiles#read_no_link, which now reads through an overridden read.
- Harden build-baseline so it refuses a DIR or EDIT that would delete or write outside its copy of the tree, and make the Makefile's install and pack compiles use the same flags.
- Document the target, the scopes, the reasons on untyped and the figures at the pin in docs/conventions.md, docs/spinel-notes.md, docs/codebase-map.md and docs/queue-feature.md, and record in the design the rows, the origins, the form --strict-rbs takes, and the order of the remaining RBS sprints.
- Add two entries to docs/sprints/deferred.md: --strict-rbs reporting its errors and finishing the compile, and the slots Spinel makes and the ones an untyped caller elsewhere starts, with their counts per root and pin and the callers.

---

## Testing

- Run the delivery's test-first check over every task of the change, each red commit failing and each fix commit passing, and it passes for all of them.
- Run make tools-test, 1093 of 1093 pass.
- Run make test-one on test/doubles_memory_files_override.rb through the guard, which passes with the slots Spinel makes counted apart and not failed.
- Run the security review of the diff over nine rounds; its findings (a build-baseline that could remove the checkout or a directory outside it, and a write through a link) were applied test first as tasks 7.1, 8.1, 9.1, 10.1, 11.1, 12.1 and 12.2, and the last round reported no open finding.
- Run the code review of the diff over the same rounds; its findings (unwired test groups, the nested table row, release compiles without the flags, comment widths and a repeated round number) were applied test first as tasks 6.1 to 6.8, 8.2, 10.2, 10.3, 11.2, 13.1 and 14.1, and the last round reported no open finding.

---

## Notes

The toolchain stays at Spinel d6d4a5f0, since the user decided to hold the bump to 5d4a2888 until every RBS sprint has merged; the figures are recorded at d6d4a5f0 and the figures already taken at 5d4a2888 stay as extra rows that name their pin. What the typing leaves is the slots Spinel makes and the ones started by an untyped caller in program_read, program_job, git_requests, editor_assembly and input_controller, which belong to compile-root-cause and to the sprints that own those callers. This is the first of seven RBS sprints and adds no editor behavior.
