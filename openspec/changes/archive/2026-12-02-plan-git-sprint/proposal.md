# Proposal: plan the git sprint

## Why

The user asked on 2026-12-02 for the git work as one sprint, from the git items the feature queue already holds, after the async sprint, with no new magit-style design (set aside for later). The same day the user lifted the feature hold of 2026-11-23 entirely ("Lift the hold entirely"), so the planned sprint files may be delivered. A sprint file is what the deliver workflow delivers, so the plan writes the three items into one and records the lifted hold in the queue.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261202T134859Z.md`, one sprint of 3 tasks in the user's order: `git-panel`, `git-push-pull`, `git-diff-blame`, each running its git processes through the async port that the async sprint's `background-spike` builds, never a blocking call on the editor thread.
- Move `git-panel` out of Pool item 9 and `git-push-pull` and `git-diff-blame` out of Pool item 10 of `docs/queue-feature.md`, every other item staying on those lines.
- Remove the "Held:" line under Sprint 33 and record in the Decisions' Hold entry that the hold of 2026-11-23 was lifted entirely on 2026-12-02, with the delivery order of the planned sprint files: the Spinel bump, the async sprint, the facet design sprint, then the git sprint.

## Out of scope

- Any delivery, and any edit of the sprint files already planned.
- `git-signs-tasks`, which stays in the async sprint.
- A magit-style design, which the user set aside for later.
- The backlog entries the tasks cite but the queue did not fold into them (the git_signs safety words, plugin range highlights and virtual text), and `docs/sprints/deferred.md`.

## Impact

- `docs/sprints/sprint.20261202T134859Z.md` and `docs/queue-feature.md`.
- `tools/git_sprint_test.sh`, the test of the review findings the code review raised on the sprint, run by `tools/tools_test.sh`, and its line in `docs/codebase-map.md`.
- No delta specs (`skip_specs: true`).
