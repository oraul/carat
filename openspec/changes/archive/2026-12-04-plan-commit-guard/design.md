# Design

## Context

The request names one new item, `commit-subject-guard`, which has no backlog entry or queue line, so the user's confirmed wording is its Entry, and two entries of `docs/sprints/deferred.md` from review round 1.1 of the architecture-map change (its tasks 5.6 and 5.7), each with its red test already committed as the `guard-group` and `agent-wording` groups of `tools/architecture_map_test.sh`, run only when named.

## Decisions

- One sprint, three tasks, in the user's order, no split: all three touch the contributor's guard or its agent file, so they belong together and meet no other sprint's delivery before the tools sprint.
- The sprint's Decisions line records that the user decided this sprint edits `tools/agent_guard.sh` and `.claude/agents/contributor.md`, so the contributor does not stop to ask; the permission refusal the deferred entries record is answered by that decision.
- Task 1's subject is the first -m value or the first line of a -F file. The guard already refuses a here-document outright (`tools/agent_guard.sh:212`), so a heredoc message never reaches the new check; the Accepted when keeps a row showing that it stays refused rather than adding a form for it.
- Task 1's sharper line keeps the words "Keep each commit subject at most 72 characters", which the subjects-clean row of `tools/workflow_test.sh` (:1359) reads, or that row follows the new text.
- The Where lines cite main at planning (2a7a12e): MAKE_VARS is now at `tools/agent_guard.sh:93`, not the line 84 the deferred entry names, and the entry keeps its own text whole.
- Tasks 1 and 2 both edit `tools/agent_guard.sh` and the guard cases of `tools/tools_test.sh` in this one delivery, which lands before the tools sprint's guard task and the security sprint's guard edits, one guard edit at a time; the tools sprint triages its entries against main as it then stands, as its own Decisions already say.

## Risks

- The guard is a critical file; a -F path read against the wrong directory would pass a long subject or refuse a good one, so task 1's Accepted when asks for rows with a message file in a project directory and against the -C worktree.
