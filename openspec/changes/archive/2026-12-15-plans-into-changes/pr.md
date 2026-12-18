chore(sprints): move the pending plans into their changes

## Summary

Moves the 17 pending sprint files into their changes as plan.md, deletes the two finished sprint files and the docs/sprints directory, and rewrites every citation of that directory. The user decided on 2026-12-14 to drop it, since a plan now lives in its change (plans-as-changes, #415) and the sprint directory only repeated it, so the repository keeps one home for a plan. A new guard fails the build if the directory or a path into it comes back.

---

## Changes

- Move each of the 17 pending sprint files with git mv to openspec/changes/NAME/plan.md, with its citations of other sprint files mapped to plan.md paths and docs/sprints/deferred.md to docs/deferred.md
- Add a .openspec.yaml with skip_specs: true and a short proposal.md to each of the 17 changes
- Delete the two finished sprint files and the docs/sprints directory, and the one-shot test of the plans-as-changes sprint with its rows and codebase-map line
- Add tools/sprints_guard.sh, run by default, which fails when docs/sprints exists or is tracked, when a document holds a backticked path into it, or when a script or test of tools or .claude names one, with fixtures for each case
- Make the guard read a path in a fenced code block and in a nested docs file, in backtick and tilde fences, close a fence only on its own marker and on a run as long as its opening
- Change docs/queue-feature.md, docs/queue-backlog.md and docs/deferred.md to name the changes and their plan.md, within their budgets
- Change the sweep, rewrite and workflow tests to read a plan.md or docs/deferred.md instead of a sprint file, and write the old path split in their rows and fixtures

---

## Testing

- Run the test of each of the 19 tasks of the change through the tdd check in a throwaway worktree, each confirmed as red before its fix and green after
- Run sh tools/gates.sh static against origin/main, all gates pass
- Run sh tools/sprints_guard.sh on the tree, it passes
- Run the security review of the diff, no open finding
- Run the code review of the diff over several rounds, it raised four findings on the guard's reading of code fences, each closed by a review task (4.1 to 4.4) with its own red test, and the last round had no finding

---

## Notes

CLAUDE.md is not changed. The archived OpenSpec changes are history and are not rewritten. No queue budget is raised. The change was developed on the toolchain the worktree has, Spinel d6d4a5f0, and the plan merged at main 33cf1625 (#416).
