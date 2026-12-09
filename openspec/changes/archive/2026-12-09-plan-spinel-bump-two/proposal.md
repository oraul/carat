# Proposal: plan the second Spinel bump

## Why

On 2026-12-09 the user asked: "I want a spinel bump! Plan it and put after this task that's running please". The pin has stood at 13ec4862 since the last bump (#348, 2026-12-02), and Spinel's default branch has moved on (its head was 0d9ab3b1a on 2026-12-09). The deliver workflow delivers sprint files, so this plan writes the bump into one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261209T075308Z.md`, one sprint (change spinel-bump-two, branch chore/spinel-bump-two) of three tasks in order: pin Spinel at the newest commit of its default branch when the delivery runs and fix in carat's code what it breaks, recheck the Spinel notes and the concurrency facts at the new pin, and drop the workarounds the new pin no longer needs, each with a test.
- Queue it on track A of `docs/queue-feature.md` right after sweep one, which is delivering now, and before the deferred sprint, sweeps two to eight, mermaid-diagrams, motion, and features.

## Out of scope

- Any delivery. The contributor confirms the newest Spinel commit when the sprint runs.
- Backlog and queue items. No queue line or backlog entry holds the bump, so none moves, and `docs/sprints/deferred.md` stays as it is.
- Any sprint file already written.

## Impact

- `docs/sprints/sprint.20261209T075308Z.md` (new) and `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`).
