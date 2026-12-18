chore(compile-root-cause): find why a compile is slow and cut the load

## Summary

Cuts the time Spinel spends analyzing carat test programs by loading only what each program names, ending the dropped seeds that re-run Spinel's fixpoint, and compiling the test runner as four shards side by side. A test program took tens of seconds to compile because Spinel types every loaded node on every sweep whether or not anything calls it, and carat loaded its whole library into nearly every test. Every figure was measured again at the pinned Spinel d6d4a5f0, and the two tasks that depend on a measured gain land or stay out by that figure.

---

## Changes

- Narrow the require of the test programs and of the library files so each loads only the files it names, behind a lint rule for a file that names a constant it does not require and a load budget that only tightens; test/domain_buffer.rb goes from about 22 s of analysis to 3.7 s.
- Split the test runner into four shards that make test-build compiles side by side, with a check that fails when a test is in no shard or in two; the warm compile gains 28.5 s, beyond the 15 s noise band, and make new-test adds a test to the shard with the fewest.
- Add a check that fails a root whose report shows an_settle_seed_boxes changing slots, and type the key_of inputs, the manifest defs, and the Host family's read_buffer so the dropped seeds stop re-running the fixpoint.
- Change the base Host#read_buffer, Host#move_cursor, and Host#set_segment to answer a failure instead of raising, with a test for each.
- Skip the compile in make build when nothing it compiles changed, make diagnose read the report of test-build, and drop the tools-test rows that repeat a group the every-group row already runs.
- Tighten the analysis warning time to 30 s and hold the other analysis budgets.
- Add the probe scripts and the root-cause note in docs/spinel-notes.md with each cause, its figures, and its probe group, and add the upstream requests S1 to S5 to docs/sprints/deferred.md with their reduced reproducers and figures.
- Add a small job pool for the slow tools tests, run the timed pin probes alone after the pool drains, and put the toolchain on the PATH of each root-cause test script so it passes run alone.
- Fetch the Spinel source at the pin in a CI step of ci.yml and main.yml (make spinel-source, run before the Tools step), since the toolchain cache holds the installed toolchain alone and the five upstream probes of the pin test read Spinel's sources.
- Document the shape of the runner in docs/conventions.md, docs/examples.md, and the code map.

---

## Testing

- Run the tdd proof over the change, which confirms all 59 tasks, a red test before each fix, a pass after it, and the two gone tasks, with exit 0.
- Run sh tools/gates.sh static against origin/main, which passes its trailer, content, snapshots, docs, scenarios, cases, and attribution checks.
- Run the security review of the diff, which raised no security finding in any round.
- Run the code review of the diff in several rounds, which raised twelve findings in stale docs, comments, a stamp, squash titles, a stub, and the pull request text; each is closed by a review task with its own red test, tasks 8.1 to 12.1, 14.1, 16.1, and 16.2.

---

## Notes

The change is developed and measured on the toolchain of the worktree, Spinel d6d4a5f0, and every figure in the design names its pin. The plugins stay in carat.rb because the measured gain, at most 7.1 s on a single test and none on the runner or the editor, is inside the noise band, and the figures and the reason are in the design. What only Spinel can change is recorded with its figures in docs/sprints/deferred.md and is not pursued through a fork pin or an older Spinel. No test, assertion, budget, or guard was skipped, lost, or loosened.
