# Proposal: verify-speed, the plan of sprint 20261215T091609Z

## Why

A delivery takes about 8 h, and a verify pass 13 to 15 min. The bottleneck council ranked ten changes. tools-test-speed (#422) delivered ranks 1 and 3. This plan holds the ranks the user's request places next: 2, 4, 5, 7, 9, and 10.

## What Changes

The plan is `openspec/changes/verify-speed/plan.md`, 6 tasks, delivered on branch chore/verify-speed after make-test-workflow and rbs-escapes, and before the gated Spinel bump:

- verify runs a failed stage first; starting the tdd proof when it starts was measured and dropped (the proof stays after the last stage);
- Tools runs as a CI job of its own;
- generators-check and the pull request text scan run before the push;
- dev-build and bench-budget share one make -j target, only if measured clean;
- the tdd proof memoizes gone verdicts;
- a cache-prune target exists and runs only when the user asks for it, by hand: no step of the workflow calls it.

It is planning only and changes no editor behavior, so `.openspec.yaml` holds `skip_specs: true`.
