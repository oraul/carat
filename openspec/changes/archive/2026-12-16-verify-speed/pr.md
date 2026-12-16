chore(verify-speed): faster verify, tools job, memoized gone verdicts

## Summary

Delivers the council's ranks 2, 4, 5, 7, 9 and 10 as planned in 423, so a verify pass fails sooner, CI runs the tools tests beside the other jobs, the push catches two reds that only CI caught, and a repeated tdd proof stops paying for a gone search twice. It is needed because a delivery takes about 8 hours and a verify pass 13 to 15 minutes, and none of these gains may check less. Every figure is measured at Spinel d6d4a5f0 and main de2e10e7, and no budget, ratio or guard is loosened.

---

## Changes

- Change verify so the stage that failed the last pass runs first at the new head, then every other stage, and a pass counts only when every stage passed at that one head.
- Add the CI job tools with its own setup and make tools-test, move the step out of the job checks, and make spin need checks, generators and tools, so spin stays the one required check and every step still runs.
- Add generators-check to the code and tools stage lists when the diff touches the generators, their check, their templates, the header generator or test/lint.rb, and under no other path.
- Make preflight push run main's pull request scan on the title, the body and the commits, so a forbidden text is refused before the push and not after it.
- Add make dev-bench, which compiles the editor and the key benchmark side by side and keeps every budget and ratio check of dev-build and bench-budget; it is no stage, and naming it in the stage lists is set aside in docs/deferred.md.
- Memoize gone verdicts in the tdd proof by commit, command, sha256 of the installed spinel and pin, under a kind of their own, stored only when the search exits 1 and never from a dirty worktree.
- Add make cache-prune, which removes the cache objects not read in CACHE_DAYS days (default 7), refuses while a compile uses the cache and on a noatime mount, never removes the cache directory or anything outside it, and fails when find or rm fails; it runs only when the user asks for it by hand.
- Document the changes in docs/workflow.md, docs/conventions.md, docs/codebase-map.md, the usage text of tools/workflow.sh and make help, and record the measured figures in the design.
- Defer the overlap of the tdd proof with the compile stages and the naming of dev-bench in the stage lists, each with its figures, in docs/deferred.md.

---

## Testing

- Run the tdd proof of every task, 40 tasks from 1.1 to 9.4, each test failing at its red commit and passing at its fix, and all confirmed.
- Run the pull request body check, sh tools/gates.sh pr-body, on this body, and it passes.
- Run the security review of the diff by the reviewer agent, and it reports no open finding in its last round.
- Run the code review of the diff by the reviewer agent, which found that the prune ignored a failed find or rm and still exited 0, closed by task 9.1 with its own test, then that a comment above the test stub still called it a copy of sleep, closed by task 9.2, then that this text was stale after task 9.2, closed by task 9.3, then that the test stub looped with no bound and could outlive an interrupted test, closed by task 9.4, each with its own test, and its last round reports no open finding.
- Measure at the pin, three runs each, the verify pass with and without the proof overlapping the compile stages, the CI step seconds, generators-check at 132 to 140 s, the joint target at 38 s against 72 s in turn, the gone search at 89 to 95 s against a 24 ms memo read, and the cache before and after a prune; the figures are in the design.

---

## Notes

Rank 6, scoping the timed upstream probes by path, awaits the user and is not done; the overlap of the proof with the compile stages was measured at 77 s a pass but moved two probes toward their bounds, so the proof stays after the last stage and the figures are in docs/deferred.md. The cache prune is built as planned but is never called by Prepare or by any step of the workflow, a test row fails if one does, by the user's decision to say when to sweep. A review finding about test patterns holding a literal address and link was settled by the user's standing rule: the never-pushed commit was rewritten to hold split literals and the finding's task and test were dropped. The stages a delivery runs are those of main's copy of tools/workflow.sh, so the changes to it reach the deliveries after this one merges.
