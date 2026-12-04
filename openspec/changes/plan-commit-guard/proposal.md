# Proposal: plan the commit guard sprint

## Why

The contributor agent keeps writing commit subjects of 73 to 76 characters although `.claude/agents/contributor.md` line 52 and CLAUDE.md say at most 72, and the workflow catches them only after a start or at the push, costing reword starts. The user was asked how to fix the slips and chose, on 2026-12-04, a guard plus a sharper instruction: the contributor's Bash guard refuses a long subject the moment the commit runs, and the agent's line is made sharper. The same sprint takes the two guard entries waiting in `docs/sprints/deferred.md` (GROUP in place of AREA, area to group), which the permission system refused during the architecture-map delivery and the user now decides. The deliver workflow delivers sprint files, so the plan writes the one sprint file and moves the entries into it.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261204T092013Z.md` (commit guard), 3 tasks: the guard's commit subject limit with its tools/tools_test.sh cases and the sharper contributor line; the GROUP make variable; the one word of the contributor's reading list.
- Move the deferred entries "Contributor guard refuses the GROUP make variable that the generators now take" and "The contributor agent still says the map gives the area of each file" into the sprint file whole, and delete them from `docs/sprints/deferred.md`.
- Record the delivery order in the Decisions of `docs/queue-feature.md`: the commit guard sprint after the README sprint and before the tools sprint, track A becoming architecture, README, commit guard, tools, security, sweep, deferred.

## Out of scope

- Any delivery: the fixes happen when the sprint is delivered as commit-subject-guard on bugfix/commit-subject-guard.
- The deferred entry "Rename and delete still follow a directory swapped for a link", which stays in `docs/sprints/deferred.md`.
- Any change to the other sprint files.

## Impact

- The new sprint file, `docs/sprints/deferred.md`, and `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`).
- CLAUDE.md: unchanged, no process file changes.
