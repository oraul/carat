# Proposal: plan the Facet design sprint

## Why

The user asked on 2026-12-02 for every Facet design item to go into one sprint. The items wait as one line, Pool item 6 of `docs/queue-feature.md`, with the decided look in `docs/design.md` and a few folded headings in `docs/backlog/`; a sprint file is what the deliver workflow delivers, so the plan writes them into one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261202T093540Z.md`, one sprint of 10 tasks in the user's order: `dim-backdrop`, `float-polish`, `separator-styles`, `glyph-audit`, `plugin-ui-tokens` (its disputed security Low (3) named in its task), `finder-refined`, `key-hints-dock`, `start-gem`, `diagnostic-text`, `explorer-git`.
- Move the whole Facet waves line out of `docs/queue-feature.md`, the later Pool items renumbered.
- Move the backlog headings the queue folded into three of the items out of their backlog files, each copied whole into its task: one into `float-polish` from `docs/backlog/carat/adapters/frame_presenter.rb.md` and one that names it from `docs/backlog/carat/plugins/finder/plugin.rb.md`; three into `finder-refined` from the finder's file; three into `plugin-ui-tokens` from `plugin_syntax.rb.md`, `follow_palette.rb.md`, and `window_requests.rb.md`.

## Out of scope

- Any delivery: the feature hold of 2026-11-23 still stops any sprint from starting until the user lifts it.
- `one-accent`, which `docs/design.md` section 7 names but no queue holds, and the other Pool items.
- `docs/sprints/deferred.md`, whose entries the request does not name.
- `docs/design.md`, whose section 7 sentence naming `float-polish` in the queue changes with the rows `float-polish` closes.

## Impact

- `docs/sprints/sprint.20261202T093540Z.md`, `docs/queue-feature.md`, and five files under `docs/backlog/`.
- No delta specs (`skip_specs: true`).
