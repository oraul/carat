# Design

## Context

- main is at 33cf1625 and Spinel is pinned at d6d4a5f0, the toolchain of the worktree.
- D1, plans-as-changes (#415), made `openspec/changes/NAME/plan.md` the home of a plan and moved the deferred list to docs/deferred.md. docs/sprints/ still holds the 17 pending sprint files, D1's own finished one, and the finished scan-text-locale one (19 files).
- `plan_check` and `plan_file` of tools/workflow.sh read a plan.md, open or archived. The pending files already pass the format check, so a move needs no rewrite of their format.
- `planner_branch` of tools/docs_lint.sh takes a branch that adds a plan.md for the planner's lane, both queues checked, and `frozen_plans` keeps a plan.md a branch adds its own to edit, so this branch may add the 17 plans and rewrite their citations.

## Decisions

- Three themes, the plan's three tasks in its order, each test first through tools/workflow_test.sh, run by make tools-test.
- The 17 names: the change each sprint file names in its own Decisions line, and the user's "Use these names" for the four that name none (features, deferred, mermaid-diagrams, glass-warm-motion). The 17 are distinct, so no two sprint files merge.
- A move is one `git mv` commit with nothing else changed, so `git log --follow` reaches the sprint file's history; the `.openspec.yaml` and proposal.md come next, then the rewrite of the citations, which a test compares byte for byte with `git show c9bab128:docs/sprints/sprint.TIMESTAMP.md` mapped through one `sed` script.
- The one-time groups of the move read c9bab128 and run only by name, as the other migration groups do; the guard group is a default group and reads the working tree alone.
- A citation of a pending file becomes its plan.md path (the queues name the change instead); a citation of a finished, deleted file is plain text without backticks, as D1 left docs/deferred.md.
- A line of tools/ or .claude/ holds no literal docs/sprints path: a read names plan.md or docs/deferred.md, an absence row or a fixture writes the pattern split (`docs/sp""rints`), and the guard writes its own pattern split, so it passes at HEAD and flags any literal that returns.
- The `[sprint N]` tag of tasks.md and the `## Sprint N` queue sections stay: renaming them is a later chore.
- The queue budgets (6,976 and 10,993 bytes) are never raised: the paths shrink to names, so both queues end smaller.
- CLAUDE.md is not changed. The archived OpenSpec changes are not rewritten.

## Risks

- A move leaves the readers of the sprint files red between its commit and theirs; only the head of the branch is verified, and each task's own proof names its own group.
- The citations of the queues are prose: a test pins each pending file's replacement and the absence of every old path, not the wording.
- A guard that matched a plain `docs/sprints.tsv` (a retired v1 path of two tests) would fail; its pattern stops at a dot.
