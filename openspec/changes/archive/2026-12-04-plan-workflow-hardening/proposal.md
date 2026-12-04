# Proposal: plan the workflow hardening sprint

## Why

On 2026-12-04 the orchestrating session met twelve defects of the deliver workflow while it ran deliveries, and patched each in its own session copy of `.claude/workflows/deliver.js`. The user asked to fix the workflow as the priority ("And about the workflow, put as priority to fix"). The deliver workflow delivers sprint files, so this plan writes one sprint file holding the twelve defects as tasks, in the user's order, and records its priority in the queue.

## What Changes

This change plans work only and changes no editor or workflow behavior.

- Add `docs/sprints/sprint.20261204T180731Z.md` (workflow hardening), 12 tasks, one defect each, each test first with a `tools/workflow_test.sh` row:
  - a runner result without run-exit;
  - the dropped brace;
  - an agent with no StructuredOutput;
  - the merge path's verify loop;
  - the push gate fix loop;
  - the gates copy refresh;
  - the stale body.md;
  - positional resume reuse;
  - the tdd start's owner;
  - the reviews argument;
  - the [review] task shape;
  - the contributor's tier.
- Record in the Decisions of `docs/queue-feature.md` that this sprint takes the first free delivery slot, ahead of every waiting sprint on tracks A to D, once it shares no code with a running delivery. Record there too the user's overlap rule: sharing docs/, openspec/, the Makefile, and tools/tools_test.sh is allowed.

## Out of scope

- The delivery itself, as change workflow-hardening on bugfix/workflow-resume-hardening.
- The one-off lines of the session copy:
  - the review limit raised for one change by name;
  - the scopeNote text;
  - the reword of long subjects for one branch;
  - one change's fixed tdd log path and its count counter.
- Any file under carat/, and the other sprint files.

## Impact

- The new sprint file and `docs/queue-feature.md`. No backlog file or deferred entry holds these defects, so none moves.
- No delta specs (`skip_specs: true`).
- CLAUDE.md: unchanged, no process file changes.
