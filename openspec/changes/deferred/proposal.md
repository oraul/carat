# Proposal: deferred, the plan of sprint 20261203T220602Z

## Why

This plan was a sprint file until the user dropped that directory on 2026-12-14; plans-into-changes moved it here, its text as it was, so the change that delivers it holds it. It holds the work earlier deliveries set aside.

## What Changes

The plan is `openspec/changes/deferred/plan.md`, 7 tasks, delivered on branch chore/deferred-sweep in its order: the backlog, the workflow runner (git configuration, a merged main, the settled count), the terminal's clock and held key, a writable park for sockets, a guard gap, the runner's counters (the user's option A, a failure notice and `:tasks`), and an archived proposal.

The change keeps `skip_specs: true` and no delta spec: the by-name rows of plans-into-changes pin both and a proposal of at most 14 lines for each moved plan; the behavior is held by tests, `docs/design.md`, `docs/architecture.md`, and `docs/compatibility.md`. The design says the rest, the parallel ground included.
