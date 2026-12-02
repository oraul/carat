# Proposal: plan the Spinel bump sprint

## Why

The user asked on 2026-12-02 for a Spinel bump to land before the async sprint: the pin moves from 2f6c2486 to the head of Spinel's master branch, about 2876 commits later, and the notes, the concurrency facts, and the workarounds that rest on the old pin are checked again. A sprint file is what the deliver workflow delivers, so the plan writes the four tasks into one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261202T094742Z.md`, one sprint of 4 tasks in the user's order: `spinel-bump`, `spinel-notes-recheck`, `concurrency-facts`, `spinel-workarounds`.
- Move `spinel-workarounds` out of Pool item 10 of `docs/queue-feature.md`, the rest of that line kept.
- Move the six backlog entries the queue folded into `spinel-workarounds` (each marked "Queue item `spinel-workarounds`") out of their backlog files, each copied whole into its task: from `docs/backlog/carat/use_cases/handle_key.rb.md`, `docs/backlog/carat/domain/ex_range.rb.md`, `key_notation.rb.md`, `json.rb.md`, `utf8.rb.md`, and `docs/backlog/test/lint.rb.md`.

## Out of scope

- Any delivery: the feature hold of 2026-11-23 still stops any sprint from starting until the user lifts it.
- The async sprint itself, Pool item 8 of `docs/queue-feature.md`, which this sprint lands before.
- The entries of `docs/backlog/docs/spinel-notes.md.md` and the other Spinel-related backlog entries the queue did not fold into `spinel-workarounds`, and `docs/sprints/deferred.md`, whose entries the request does not name.

## Impact

- `docs/sprints/sprint.20261202T094742Z.md`, `docs/queue-feature.md`, and six files under `docs/backlog/`.
- No delta specs (`skip_specs: true`).
