# Proposal: plan the last backlog sweep, sweep eight

## Why

On 2026-12-09 the user asked: "Create the last backlog sweep delivery to finish all the rest items needed too please! And finally we will empty the 1300 entries", then "Plan first! For this case please". Main's backlog still holds 33 files, 246 entries. Earlier sweep plans held these files back until Glass warm round 2 merged, because round 2 re-skinned them. Round 2's look sprints, facet-polish, and containers have now merged, so the hold is over. The deliver workflow delivers sprint files, so this plan writes one more sweep. Once the queued sweeps and this one merge, the backlog holds no entry.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261209T055814Z.md`, sweep eight (change backlog-sweep-eight, branch chore/backlog-sweep-eight). It has 18 tasks: one per backlog file for the larger files, and one per folder where the files are small. The tasks holding security entries come first, and docs/compatibility.md comes last.
- Move the 246 entries of the 33 backlog files into the sprint whole, and remove the files. `docs/backlog/` keeps a `.gitkeep`, because the docs name the folder and later findings go there.
- Lift the hold in `docs/queue-backlog.md`. Remove the queue items whose last parts moved, from both queues, and copy each line whole into a task's Entry. Renumber both Pools.
- Queue sweep eight on track A right after sweep seven, before mermaid-diagrams, motion, and features, in the Decisions of `docs/queue-feature.md`.
- Point the v1-records row of `tools/workflow_test.sh` and the backlog-moved group of `tools/readme_rewrite_test.sh` at the sprint file. Until now they read the frame_presenter.rb and compatibility.md backlog files. Rename the two `tools/tools_test.sh` cases that run them.

## Out of scope

- Any delivery. Each entry is triaged against main when sweep eight is delivered.
- The entries in `docs/sprints/deferred.md`. They are not backlog files, and the request names backlog files only.
- Any written sprint file. Sweeps two to seven, the features sprint, and the deferred sprint stay as they are.

## Impact

- `docs/sprints/sprint.20261209T055814Z.md` (new), the 33 removed backlog files, `docs/backlog/.gitkeep`, `docs/queue-backlog.md`, `docs/queue-feature.md`, `tools/workflow_test.sh`, `tools/readme_rewrite_test.sh`, and `tools/tools_test.sh`.
- No delta specs (`skip_specs: true`). The delivery writes any spec its fixes need.
