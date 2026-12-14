# Design: plans as changes

## Decisions

- The plan format does not change. plan.md is today's sprint format, byte for byte: a `# Sprint TIMESTAMP` title, a `Decisions:` line, and `## Task N: TITLE` sections each with Source, Heading, Where, Accepted when, and Entry lines. `sprint-check FILE` is renamed `plan-check CHANGE` and only its path changes; the `[sprint N]` tag of tasks.md, read by `sprint_of` and `outcome`, stays as it is.
- `outcome CHANGE` has one argument. It reads openspec/changes/CHANGE/plan.md, so it needs the change's plan while the change is open; a deferred task's whole section goes to docs/deferred.md with a "- From: openspec/changes/CHANGE/plan.md" line, once however often it runs.
- A delivery is `{ change, branch }`. deliver.js refuses it before any agent starts when openspec/changes/CHANGE/plan.md does not exist, and refuses a `sprint` arg as invalid args; `{ change, branch, plan }` still starts the planner.
- The freeze: a branch other than a planner's never modifies or deletes an existing openspec/changes/NAME/plan.md, which tools/docs_lint.sh checks. The one exception is the archive move of the branch's own change's plan.md, byte for byte, into openspec/changes/archive/DATE-CHANGE/plan.md. A planner's branch is one that adds a plan.md outside the archive; it may add and amend plans.
- The planned change's proposal.md must not satisfy a delivery's "unchanged, REASON" line: the `stays` check of tools/gates.sh reads the proposals of the diff, so a plan's pull request that carries a planned change's proposal.md beside a process file could pass the check by accident. A row pins that a delivery's own proposal still satisfies it and another change's does not.
- docs/deferred.md is a `git mv` of docs/sprints/deferred.md, so its history follows. Its entries (30 at main 6ac9947b, after compile-root-cause added nine to the 21 the plan counted) and their "- From:" lines stay as history; one entry's Source line quotes a user request that named the old path, and that path alone is repointed, so the search of task 4.5 finds nothing. tools/backlog_sweeps_sprint_test.sh quotes a pending sprint's wording of the old path, so it puts the path together from two pieces.
- Test rows live in tools/workflow_test.sh, one group per task, each run by `sh tools/workflow_test.sh GROUP`; the groups that read prose of a migration are run only by name, as the file's other one-time groups are. The old groups of sprint-check, outcome, and preflight are rewritten for plan-check and the change, every assertion carried over.
- The 35 finished sprint files are deleted. docs/sprints/sprint.20261214T075947Z.md, the scan-text-locale sprint, merged after the sprint file of this change was written and is in neither the 35 nor the 17 pending; this change leaves it untouched for D2, and says so in the report.

## Order

Theme 1 (workflow.sh) comes first because the others call it, then deliver.js, the freeze, the move of deferred.md, the deletions, and the prose last, since the prose and the map describe the finished state.

## Risks

- deliver.js has about 80 test groups that pass a `sprint` path; each passes `{ change, branch }` with a plan.md fixture after task 2.2, none is dropped.
- The tdd proof replays a task's command in a throwaway worktree: a group that runs spinel puts the toolchain on its own PATH.
- docs/sprints/ holds this change's sprint file and the 17 pending ones, so queue citations of them keep their paths until D2.
