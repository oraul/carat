# Proposal: plan three more backlog sweeps

## Why

The user asked on 2026-12-04 for a new plan to sweep more of the backlog, the files with the most entries, planned three times so each plan takes the next ten, and then: "For the ones that will affect the glass warmer, set on hold and add other files". Sixteen of the largest backlog files cover code Glass warm round 2 will change (the code facet-polish changes, which round 2 re-skins, and the theme, icon, colour, and explorer-row files), so they wait for round 2, and the next files by entry count take their places. The deliver workflow delivers sprint files, so the plan writes three sprint files and moves every entry into them.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261204T215000Z.md` (sweep two, 136 entries), `docs/sprints/sprint.20261204T215001Z.md` (sweep three, 89), and `docs/sprints/sprint.20261204T215002Z.md` (sweep four, 65), ten tasks each, one per backlog file in the order given, each closing as gone the entries whose code or text no longer exists, re-pointing the live ones, and fixing the live ones test first.
- Move the 290 entries of the thirty backlog files into the sprint files whole and remove the emptied files.
- Record the hold of the sixteen backlog files at the top of `docs/queue-backlog.md` and in the Decisions of `docs/queue-feature.md`, with the order: the three sweeps on track A, in order, after the first sweep and deferred, workflow hardening still first.
- Remove `paste-tidy` and `plugin-host-move` from `docs/queue-backlog.md`, every part of them being in these sprints or the first sweep, and narrow `comment-wrap-tidy`, `config-trust-tidy`, `plugin-host-tidy-b`, `ci-trust-lows`, the Pool item 10 groups, `drivers-lsp-lows-b`, `config-guards-c`, `-f`, `sweep-bugs`, `cmdline-tidy`, and `plugin-api-requests` to their parts outside these files.
- Condense the feature queue's Hold decision (the five sprints merged since are named by pull request) so the new decision fits its budget.
- Narrow the deferred sprint's first task (`docs/sprints/sprint.20261203T220602Z.md`) to leave out the thirty files.
- Point the v1-records row of `tools/workflow_test.sh` at two held backlog files, renaming the `tools/tools_test.sh` case that runs the group.

## Out of scope

- Any delivery: the triage happens at delivery, against main then.
- The sixteen held backlog files, kept in place until Glass warm round 2 merges.
- test/adapters_hover.rb and .github/workflows/main.yml, tied at 6 entries and left in the backlog.

## Impact

- Three new sprint files, `docs/queue-feature.md`, `docs/queue-backlog.md`, the deferred sprint file, thirty backlog files removed, and one row each in `tools/workflow_test.sh` and `tools/tools_test.sh`.
- No delta specs (`skip_specs: true`).
- CLAUDE.md: unchanged, no process file changes.
