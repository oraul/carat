# Proposal: plan the architecture-and-map sprint and update the facet and git sprints

## Why

The user asked on 2026-12-03, after the async sprint merged (#350), for one new sprint that rewrites `docs/architecture.md` to hold only each layer's concept and hard rules, turns `docs/codebase-map.md` into a table of contents with a boundary per context group, makes class header comments the class documentation, and checks all of it in the lint test. The same request updates the planned facet and git sprints and sets the delivery order: the new sprint first, then the facet sprint, then the git sprint. The deliver workflow delivers sprint files, so the plan writes the new one and edits the two the request names.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261203T120216Z.md`, one sprint of 4 tasks in the user's order: `architecture-rules`, `map-contents`, `class-headers`, `map-checks`, with the architecture council's verdict recorded as its decisions.
- Update `docs/sprints/sprint.20261202T093540Z.md` (facet): move `explorer-git` out, add `one-accent` (with the two backlog entries waiting on it), `status-spinner`, and `empty-states` as tasks 10 to 12, refresh every Where line reference against main, and drop the stale feature-hold sentence.
- Update `docs/sprints/sprint.20261202T134859Z.md` (git): add `explorer-git` as task 2, after `git-panel`, reusing its status reader on the async port; `git-push-pull` and `git-diff-blame` become tasks 3 and 4.
- Move "### The current row's label is not bold" out of `docs/backlog/carat/adapters/frame_presenter.rb.md` and "### The head reuses three existing groups" out of `docs/backlog/carat/adapters/tab_bar.rb.md` into `one-accent`.
- Queue `light-theme-contrast` as Pool item 13 of `docs/queue-feature.md`, and record the new delivery order in its Decisions.

## Out of scope

- Any delivery.
- Council items A, B, D to H, which stay out until the user says yes.
- The backlog entries of `docs/architecture.md` and `docs/codebase-map.md`, cited by the new sprint, not moved.

## Impact

- The three sprint files, `docs/queue-feature.md`, and two backlog files.
- No delta specs (`skip_specs: true`).
