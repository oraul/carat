# Proposal: plan the async sprint

## Why

The user asked on 2026-12-02 for the async work as one sprint after the Spinel bump, fiber-first behind a port: carat's async work runs behind one async port whose first adapter is a cooperative fiber runner on `IO.select`, since Spinel supports no fiber scheduler. `docs/architecture.md` rejects async with fibers today, so the decision is recorded first. A sprint file is what the deliver workflow delivers, so the plan writes the nine tasks into one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261202T105008Z.md`, one sprint of 9 tasks in the user's order: `async-architecture` (from the request alone), then `background-spike`, `idle-scheduler`, `plugin-tasks`, `task-programs`, `git-signs-tasks`, `finder-streaming`, `program-jobs`, `socket-probe`.
- Move those eight items out of Pool item 8 of `docs/queue-feature.md`; the line keeps its `debug-*` items and is renamed Debugger.

## Out of scope

- Any delivery: the feature hold of 2026-11-23 still stops this sprint until the user lifts it for it.
- The `debug-*` items, which stay on Pool item 8.
- The backlog entries of `docs/backlog/carat/plugins/finder/grep.rb.md` that `finder-streaming` answers, and `docs/sprints/deferred.md`, which the request does not name; the sprint cites the two grep headings in its Where line.

## Impact

- `docs/sprints/sprint.20261202T105008Z.md` and `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`).
