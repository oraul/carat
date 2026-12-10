# Proposal: plan the third Spinel bump

## Why

On 2026-12-10 the user asked: "Only a next bump please, maybe this next bump can improve a bit more our code". The pin has stood at d6d4a5f0 since spinel-bump-two (#393, 2026-12-10), and Spinel's default branch has moved on (its head was 4e3d1a2b4 on 2026-12-10). Since d6d4a5f0 Spinel gained array set operations, join, flatten!, compact, transpose, gsub with a hash, sprintf, Integer.sqrt, and the const_defined? mixin splice. The user chose the scope: also remove every workaround the new pin no longer needs, and adopt the new support where it makes carat's code simpler. The deliver workflow delivers sprint files, so this plan writes the bump into one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261210T134632Z.md`, one sprint (change spinel-bump-three, branch chore/spinel-bump-three) of four tasks in order:
  - pin Spinel at the newest commit of its default branch when the delivery runs, and fix in carat's code what it breaks
  - recheck the Spinel notes and the concurrency facts at the new pin
  - drop every workaround the new pin no longer needs, each with a test
  - adopt the new Spinel support where it makes carat's code simpler, each with a test and the benchmarks within their budgets
- Queue it on track A of `docs/queue-feature.md`, as the user ordered: after containers-log-view, containers-log-grep, and finder-wide, and before the deferred sprint.

## Out of scope

- Any delivery. The contributor confirms the newest Spinel commit when the sprint runs.
- Any further bump. The user said this is the last one.
- Backlog and queue items. No queue line or backlog entry holds the bump, so none moves at planning, and `docs/sprints/deferred.md` stays as it is.
- Any sprint file already written.

## Impact

- `docs/sprints/sprint.20261210T134632Z.md` (new) and `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`).
