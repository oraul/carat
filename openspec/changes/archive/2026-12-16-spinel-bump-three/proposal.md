# Proposal: spinel-bump-three, the third Spinel bump

## Why

The user asked for a third Spinel bump ("Only a next bump please, maybe this next bump can improve a bit more our code"), gated on the regression guard of build-repeats (amended on 2026-12-13): the pin moves only if make analysis-budget and make metrics-compare pass at the new commit with their bounds as they stand and no verify step needs over 600 s. This plan was a sprint file until the user dropped that directory on 2026-12-14; plans-into-changes moved it here, its text as it was.

## What Changes

The plan is `openspec/changes/spinel-bump-three/plan.md`, 5 tasks, delivered on branch chore/spinel-bump-three in the themes of tasks.md: the gate and the pin (SPINEL_REF moves from d6d4a5f0 to the newest commit the gate measured, recorded in the design), the miscompiles and refusals the new commit brings fixed in carat's code, the notes and the concurrency facts rechecked at the new pin, the workarounds the new pin no longer needs dropped, and the new Spinel support adopted where it makes carat's code simpler. It changes no editor behavior, so `.openspec.yaml` holds `skip_specs: true`. No budget, ratio, or guard is raised, and an upstream defect is recorded in docs/deferred.md or the Spinel notes only.

## Documentation

- CLAUDE.md: unchanged, because the Makefile's SPINEL_REF line is the one process-file change and no agent, workflow, command, or target changes.
