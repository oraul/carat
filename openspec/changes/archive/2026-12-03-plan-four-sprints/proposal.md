# Proposal: plan four sprints: security, features, deferred, containers

## Why

The user asked on 2026-12-03 for four plannings, one sprint file each: a security and guards sprint, a features sprint, a deferred sprint, and a containers sprint, confirmed as written with no merge and no drop, delivered after the facet and git sprints in that order. The deliver workflow delivers sprint files, so the plan writes the four and moves each item out of its queue, backlog file, or `docs/sprints/deferred.md`.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261203T220600Z.md` (security and guards), 5 tasks in the user's order: `skill-guard`, `risky-config-pager`, `ex-files-lows`, `key-input-lows`, `lane-guard-lows-c` (its parts left after the v1 removal), with their backlog entries.
- Add `docs/sprints/sprint.20261203T220601Z.md` (features), 3 tasks: Sprint 33's `explorer-look`, `background-theme`, `finder-path-safe`, with their backlog entries.
- Add `docs/sprints/sprint.20261203T220602Z.md` (deferred), 7 tasks holding the 10 entries of `docs/sprints/deferred.md`, grouped where they touch the same file.
- Add `docs/sprints/sprint.20261203T220603Z.md` (containers), 4 tasks in the user's order: `container-port`, `containers-panel`, `containers-logs`, `dockerfile-support`, from the scope the user defined.
- Move 48 entries: 38 backlog entries out of their files (four files emptied and removed) and the 10 sections of `docs/sprints/deferred.md`, which is left with its title.
- Remove the five security items and `ex-range-tidy`, whose headings are all ex-files-lows', from the Pool of `docs/queue-backlog.md`; drain Sprint 33 of `docs/queue-feature.md`, take the three container names off its Pool item 9, and record the delivery order in its Decisions.

## Out of scope

- Any delivery.
- The user's council items A, B, D to H, and the debugger items, which stay in the Pool.
- For the containers sprint, by the user's decision: a shell inside a container, Compose, remote hosts, and image building.

## Impact

- The four sprint files, `docs/queue-feature.md`, `docs/queue-backlog.md`, `docs/sprints/deferred.md`, and 20 backlog files.
- No delta specs (`skip_specs: true`).
