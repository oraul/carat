# Proposal: the commit subject guard

## Why

The user's request of 2026-12-04 planned this sprint (docs/sprints/sprint.20261204T092013Z.md): the contributor agent keeps writing commit subjects of 73 to 76 characters although .claude/agents/contributor.md and CLAUDE.md say at most 72, and the workflow catches them only after a start or at the push, which costs reword starts. The same sprint takes the two guard items that waited in docs/sprints/deferred.md: the guard refuses the GROUP make variable the generators now take, and the contributor agent still says the map gives the area of each file. The user decided that this sprint edits tools/agent_guard.sh and .claude/agents/contributor.md, so no task stops to ask.

## What Changes

- The commit subject guard (sprint task 1, commit-subject-guard): the commit arm of git_form in tools/agent_guard.sh refuses a git commit whose subject, the first paragraph of the first -m message or of the first -F file, its lines joined with spaces, is over 72 characters, with a reason naming the length and the limit; the header of the guard names the limit; contributor.md says to count the subject before committing and that the guard refuses a longer one; docs/workflow.md names the guard's check.
- The GROUP make variable (task 2): MAKE_VARS admits GROUP in place of AREA, the guard cases of tools/tools_test.sh follow, and the guard-group group of tools/architecture_map_test.sh joins its default groups.
- The agent wording (task 3): contributor.md says the map gives the group of each file, and agent-wording joins the default groups.

No editor behavior changes, so the change has no delta spec.

## Out of scope

The deferred entry "Rename and delete still follow a directory swapped for a link", and the tools sprint's and the security sprint's guard edits, which follow this delivery.
