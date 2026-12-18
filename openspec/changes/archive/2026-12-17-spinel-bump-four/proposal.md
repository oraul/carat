# Proposal: spinel-bump-four, the plan of sprint 20261217T162657Z

## Why

On 2026-12-17 the user asked: "Put in the queue to be done after this two tasks the spinel bump", the two tasks being use-case-readers-plugins (#430) and deferred (#431), both merged. The pin has stood at 22c7b3d3 since spinel-bump-three (#427, 2026-12-16), and Spinel's default branch has moved on (26bc71e3 at 17:00Z on 2026-12-17). The user built carat with a newer Spinel and the build stopped on a slot where a ProgramJob and an AsyncTask meet, which the pin here does not widen.

## What Changes

The plan is `openspec/changes/spinel-bump-four/plan.md`, 5 tasks, delivered on branch chore/spinel-bump-four on the recipe of spinel-bump-three: the gate and the pin at the newest commit of Spinel's default branch (with the regenerated header and the pin test moved), the notes and the concurrency facts rechecked, the workarounds the new pin no longer needs dropped, and the new Spinel support adopted where it makes carat's code simpler. The slot of task 5, where a ProgramJob and an AsyncTask meet, is fixed test first inside task 1 right after the pin moves. It changes no editor behavior, so `.openspec.yaml` holds `skip_specs: true`. No budget, ratio, cap, or guard is raised, and nothing is sent to Spinel.

## Docs that stay

- CLAUDE.md: unchanged, the only process file changed is the SPINEL_REF line of the Makefile, a pin value, and no rule, command or step of CLAUDE.md moves.
- docs/conventions.md: unchanged, no command, target or convention changes with the pin.
- docs/workflow.md: unchanged, no workflow step changes with the pin.
