# Proposal: plan the workflow-fixes sprint first

## Why

The user asked on 2026-12-03 to fix the issues on the merge and in the workflow first, as the priority. The merges of #350 and #351 were refused because the merger chained the message redirect and the merge into one command, and the async delivery stopped or slowed on settled review findings, a review that ran one skill, cached failures replayed on resume, a body that missed the gate's words, one runner start per tdd task, and a hollow red proof. The deliver workflow delivers sprint files, so the plan writes one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work on the workflow and changes no editor behavior.

- Add `docs/sprints/sprint.20261203T134754Z.md`, one sprint of 7 tasks in the user's order: `merge-standalone`, `review-settled`, `review-both-skills`, `resume-at-head`, `body-gate-words`, `verify-one-tdd`, `tdd-real-red`, each proved by a tools test that fails before its fix, with the user's decisions recorded in its Decisions line.
- Record the new delivery order in the Decisions of `docs/queue-feature.md`: workflow fixes, then architecture and map, facet, and git.

## Out of scope

- Any delivery, and any change to the workflow's code, agents, guard, or settings, which the sprint's tasks make.
- The two workflow items of `docs/sprints/deferred.md` (the origin gate before the outcome commit, the conflict on a main already merged), which stay deferred.
- A change to how advisory findings loop: the user decided they keep looping as now.

## Impact

- The new sprint file and `docs/queue-feature.md`; no queue line, backlog entry, or deferred entry is moved.
- No delta specs (`skip_specs: true`).
