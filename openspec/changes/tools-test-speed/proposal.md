# Proposal: tools-test-speed, faster tools tests and a workflow robust to a long stage

## Why

On 2026-12-14 make check-stage S=tools-test passed the runner's 600 s command limit twice during compile-root-cause's verify, which counted it as failed with no exit code; the user answered "If it fails, increase for 800", then "And let's improve it in another PRs :)". The bottleneck council the user asked for found test time, not compile time, to be the next bottleneck of a delivery.

## What Changes

The plan is `openspec/changes/tools-test-speed/plan.md`, 8 tasks, delivered on branch chore/tools-test-speed, right after plans-into-changes and before make-test-workflow and the gated Spinel bump:

- task 1: the tools tests faster where measured seconds show a gain;
- task 2: every check stage run detached with bounded waits and an 800 s ceiling;
- task 3: a stage nearing the limit flagged before it fails;
- task 4: runs_at and prove_gone given the PATH make gives a recipe;
- task 5: a local check that runs the tools tests the way CI does, with no Spinel source;
- task 6: the merger's pull request lookup by the full branch name;
- task 7: a scoped tools-test for the contributor's inner loop;
- task 8: the tools tests kept off the real build stamp.

Planning only: `.openspec.yaml` holds `skip_specs: true`.
