chore(rbs): type the adapters and drivers and fix their signatures

## Summary

Types every slot Spinel widens to untyped that starts in carat/adapters/ and carat/drivers/ and that carat's code controls, and fixes the one --strict-rbs error located there, so a compile now fails on a slot or a signature error that starts in those two directories. Spinel types a method's parameters once for the whole program, so a widened slot in the adapters costs every test of the runner re-narrowing and analysis time, and the user asked for full RBS coverage by layer with the strict checks on. The change is measured at the toolchain this worktree has, Spinel d6d4a5f0, since the bump to 5d4a2888 is held until every RBS sprint has merged.

---

## Changes

- Type the widened slots of the adapters and drivers: a method that ends in a statement of a kind of its own ends in nil, the pipe ends and the queue pop are read through typed locals, and the JSON values of the language gateway, session, and clients are converted to typed values at the boundary.
- Name carat/adapters/ and carat/drivers/ whole in the widening scope and the strict scope of the Makefile, so no widened slot and no --strict-rbs error starts there again.
- Fix the return pin of the gateway's content_changes by building one typed local hash, with no signature or behavior change, and compare the sent lines in place so the whole sent document is copied only when the lines differ.
- Hand the writer thread of the process runner its own queue instead of the shared outboxes array, and check that the server holds the uri of a publication before it builds diagnostics.
- Add tools/rbs_adapters_test.sh and extend tools/untyped_reasons.sh with a recorded check, so the sweep reads a design's recorded count of reasoned untyped as a ceiling of the tree's count, and wire the new groups into tools/tools_test.sh.
- Document the figures: the design records the widened and strict counts, the untyped count (64 before, 55 after), and the baseline rows before and after at d6d4a5f0, and docs/spinel-notes.md names the shapes that widened and the fix.
- Record in docs/sprints/deferred.md what the typing leaves in the two directories with counts per root: the slots Spinel makes, the ones of a signature that says untyped, and the ones an untyped caller in another layer starts.
- Pass a merged-in commit a shallow clone lacks: the figures checks of rbs_helpers_test.sh and rbs_adapters_test.sh read HEAD's ancestry through holds_commit, which CI's two-commit checkout cannot answer, so it passes there and still fails in a whole clone for a commit it does not hold.
- Prove the strict group of rbs_use_cases_test.sh ran its compile from the analysis timing line a clean compile always prints, not from a strict error line the merged tree no longer has, and hold it with the compiling group use-cases-strict of the adapters test.
- Archive the change as openspec/changes/archive/2026-12-13-rbs-adapters, with no delta spec since no editor behavior changes.

---

## Testing

- Run sh tools/workflow.sh tdd for the change: every one of the 41 tasks (1.1 to 15.2) is confirmed, each failing test commit red before its fix and green after it.
- Run the security review of the worktree diff against origin/main in each review round: its findings, with the code review's, became the review tasks 3.1 to 15.2, each closed with its own test, and none is left open.
- Run the code review of the worktree diff against origin/main in each review round: the findings of rounds 1.1 to 1.6 and 2.1, of the round 1.1 after the CI failure, of round 3.1, and of the round 1.1 after round 3.1, of its round 1.2 (the float bound of server_count), and of its round 1.3 (the commit with no trailer and the float percent) were all applied test first, and the last round before the archive ended with no finding.
- Compare the baseline rows of make build-baseline at d6d4a5f0 before and after the typing: the runner's --warn-widen count goes from 3,261 to 3,107 and its cold analysis from 58,462 ms to 50,259 ms, one test's from 1,971 to 1,844 and from 20,337 ms to 17,098 ms, at 2 re-narrowing rounds before and after.
- Compile bin/carat.rb, the test runner, and seven test programs with the guard on: no widened slot and no --strict-rbs error starts in the two directories any more, where 121 slots started in bin/carat.rb and 127 in the runner before the typing.

---

## Notes

The user decided on 2026-12-11 and 2026-12-12 that this sprint runs in parallel with rbs-use-cases, rbs-plugins, and rbs-domain, each in its own layer, so the figures were taken while those three were open and hold what main held when this change began, which had not moved. The user also decided that the zero covers only what carat's code controls, so the splat parameters Spinel adds and the returns it synthesizes are left out by the guard's rule, never by a raised number. The 5 to 7 --strict-rbs errors left per root are located in the git plugin and the use cases and belong to rbs-plugins and rbs-use-cases. Spinel stays at d6d4a5f0 until every RBS sprint has merged. The commit 0f29c42d, the test commit that wired the float count test, was pushed without the Co-Authored-By trailer of CLAUDE.md; the pushed history is not rewritten, so the squash message carries the Co-Authored-By trailer, and the merger's guard on it checks that.
