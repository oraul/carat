# Proposal: plan cf-solve-notes, four local ideas for Spinel's class-flow solve

## Why

On 2026-12-14 the user asked how cf_solve and cf_call in Spinel could be changed. The user was told four ideas and offered to record them as local notes, and answered: "About the cf solve, put on spinel notes". The deliver workflow delivers sprint files, so this plan writes one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261214T061617Z.md`, cf-solve-notes (1 task, change cf-solve-notes, branch chore/cf-solve-notes):
  - task 1, `cf-solve-notes`: `docs/spinel-notes.md` gains a short note in its section "Analysis, tests, and the runner", next to the root-cause note. The note records four ideas for Spinel's class-flow solve: skip unreached scopes, a worklist, the fixed shape of a call computed once, and work shared across the three modes. Each idea has what it changes, its figures from a local scratch experiment at d6d4a5f0 where there are any, and what is unknown. The note says these are local notes only and that carat never pins a patched or forked Spinel.
- The sprint is delivered after compile-root-cause merges. It may run beside make-test-workflow.

## Out of scope

- Any delivery, measurement, or code change. The sprint does those.
- Every other planned sprint file, which stays as written, and `docs/sprints/deferred.md`, which this plan does not touch.
- Backlog, queue, and deferred entries: none holds this work, so none moves.
- Anything sent to Spinel or its maintainers (the user's decision: "do not send anything to spinel"), and any patched or forked Spinel pin.

## Impact

- One new sprint file under `docs/sprints/`.
- No delta specs (`skip_specs: true`).
