chore(workflow): add workflow v2 beside v1

## Summary

Adds workflow v2, a simpler delivery pipeline that runs beside v1 until the user switches: a planner writes every sprint file at once, then one delivery per sprint file runs the OpenSpec loop test first, a security review and a code review of the diff by the built-in commands with every finding looping back, verify, and the merge. v1 grew to a 2,049-line workflow and a 5,115-line run state script whose machinery caused most recent stops, so v2 keeps agents to judgment work and puts every mechanical step in a script whose printed exit code the workflow decides from.

---

## Changes

- Add .claude/workflows/deliver-v2.js, which validates its args, copies main's tools from a fresh fetch into .git/v2/CHANGE, works in a hidden worktree tmp/.v2-CHANGE, loops contributor starts while tasks stay open, archives only after the contributor's own review loop ends clean, re-reviews and re-verifies commits made after the last clean round, and pushes only the reviewed head
- Add tools/v2.sh with sprint-check, open, tdd (each task's red commit fails and its fix passes in a throwaway worktree with the toolchain), outcome (done or deferred sprint tasks, deferred ones kept in docs/sprints/deferred.md), pr, message, preflight, stages, and wait
- Add tools/v2_guard.sh for the v2 runner and merger, whose merge call must squash the head of a listed v2 worktree in origin's repository with the title and message of the pr.md committed there
- Add the v2-planner, v2-contributor, v2-runner, and v2-merger agents, the contributor running the review loop itself before the archive, the built-in security-review and code-review skills with every finding a task applied test first, at most 5 rounds, the contributor and planner hooked to v1's agent_guard.sh contributor profile
- Add tools/v2_test.sh, which tests tools/v2.sh in temporary repositories, the guard, and the workflow with its agents stubbed, run by tools/tools_test.sh as one case
- Change tools/tools_test.sh to plant v2_guard.sh in its guard fixture and count the v2 hook lines
- Document v2 in docs/workflow-v2.md, docs/sprints/deferred.md, the code map, the README, and CLAUDE.md, restoring the planner's never splitting or reordering against the user's decisions

---

## Testing

- Run sh tools/v2_test.sh, 226 of 226 pass, and after the review loop change docs-lint, tools-test with 2515 of 2515 cases, and gates again, all pass
- Run sh tools/v2.sh tdd for every task from 5.1 on, each confirmed with its red commit failing and its fix passing
- Run the security review of the committed diff over eight rounds, every finding fixed with its own red test, the last round with one medium finding at confidence 7, fixed in task 6.10, and none blocking
- Run the code review of the diff over eight rounds, every finding fixed with its own red test, the last round with no findings
- Run make build and every fast stage before the review loop change (docs-lint, dev-build, test-build, test-run, diagnose, bench-budget, metrics, tools-test with 2521 of 2521 cases, gates), all pass

---

## Notes

v2 cannot run until this merges, since each v2 agent's hook fetches its guard from main. CI passing before a merge is left to main's branch protection rather than a recorded green head as in v1. Task 6.1, the review loop itself, has no red commit and is proven by tasks 6.2 to 6.10, and task 2.2 passed at its red commit, so tdd refuses both by design. The main session built this change by hand at the user's request, as an exception to the delivery workflow.
