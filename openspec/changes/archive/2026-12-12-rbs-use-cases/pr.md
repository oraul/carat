chore(rbs): type the use cases and ports for full RBS

## Summary

Types the use cases and the ports (carat/use_cases/ and carat/ports/) so that no widened slot that carat's code controls starts there and no strict-rbs error is located there, and puts both paths in both scopes of the RBS guard. Spinel types a method's parameters once for the whole program, so a slot widened to untyped in this layer slows the analysis for every caller and every test, and the guard now fails every compile that widens one again. The slots are fixed where they start, measured on the toolchain this tree has (Spinel d6d4a5f0), since the bump to 5d4a2888 is held by the user's decision until every RBS sprint has merged.

---

## Changes

- Add carat/use_cases/ and carat/ports/ to the widening scope and the strict scope of the guard in the Makefile, so every compile fails on a widened slot or a strict-rbs error that starts or is located there.
- Fix the 76 (release binary) to 91 (runner) widened slots that started in the layer: the plugin event queue, the router, the key handler, the dispatcher, the ex and action handlers, and the completion popup methods that ended in a bare return, a modifier, or a push now end in nil, and the bases of the action and ex handlers answer an Outcome.
- Change the program reads, the jobs, the edit list, and the syntax tokens of the plugin host to read their values through pinned instance variables and typed readers that take no list, and hand a job to the async port as its base type.
- Convert the answers of the file port (a text, a path, a list of names) where they cross into the use cases, so the disagreement of the drivers and doubles no longer widens the slots they are passed to.
- Fix the one strict-rbs error located in the layer by copying the list a plugin's request hands typed, and lower the reasoned untyped of the layer from 12 to 10 and the count the lint holds from 143 to 140 once rbs-plugins' one is merged in.
- Add tools/rbs_use_cases_test.sh, the test of the layer, whose groups compile a program with the guard's own flags or read the docs, and run the groups that need no compile from tools/tools_test.sh.
- Change tools/untyped_reasons_test.sh so the held count must be at most the figure the design's sweep recorded, read from the design, and wire its figure group into tools-test.
- Document in the design the layer's counts per root before and after, the analysis rows of make build-baseline, and the figures taken while the other sprints were open, and record in docs/sprints/deferred.md the slots Spinel makes and the ones callers in other sprints start, with counts per root and pin.
- Document what typing the layer taught in docs/spinel-notes.md, list the test of the layer in docs/codebase-map.md, and name the layer among the clean ones in docs/conventions.md.

---

## Testing

- Run the delivery's test-first proof (tools/workflow.sh tdd) on the head, which confirmed all 18 tasks: each test fails on its red commit and passes on its fix.
- Run BASE=origin/main sh tools/gates.sh static on the head, every gate ok.
- Run the groups of tools/rbs_use_cases_test.sh, which compile a test program at d6d4a5f0 with the guard's flags and find 0 widened slots starting in the layer and 0 strict-rbs errors located in it, as the design records for the nine roots.
- Run the security review of the diff, the last round with no finding.
- Run the code review of the diff over its rounds and read the CI run, which found four issues (a hard-coded figure and a group not run by make tools-test or CI in the reasoned untyped test, a figures group that failed in a shallow checkout, and this text gone stale), all fixed test first, and the last round with no finding.

---

## Notes

Developed on Spinel d6d4a5f0, so every figure names that pin, and no figure was taken at 5d4a2888. The figures were taken on main at 50b97154 while rbs-domain, rbs-adapters, and rbs-plugins were compiling on the same four cores, so the wall seconds compare badly and the counts compare well; main had not moved since, so no figure holds a line of another sprint. The typing wins back no analysis time of one test that shows (the runner's analysis reads 47,936 ms cold before and 46,234 ms after) and no re-narrowing round, though it removes 188 of the 1,971 slots of one test and 197 of the 3,261 of the runner. What is left is one entry of docs/sprints/deferred.md: the slots Spinel makes itself (the splat parameters and the returns of versioned methods), the declared untyped, and 6 slots (7 in test/domain_buffer.rb) started by callers in carat/domain/ and carat/adapters/, which rbs-domain and rbs-adapters type in their paths.
