# Proposal: plan the fourth Spinel bump

## Why

On 2026-12-17 the user asked: "Put in the queue to be done after this two tasks the spinel bump", the two tasks being use-case-readers-plugins (#430) and deferred (#431), both merged by main 0eb84d12. The pin has stood at 22c7b3d3 since spinel-bump-three (#427, 2026-12-16), and Spinel's default branch has moved on (ea213d34 at 07:50Z and 26bc71e3 at 17:00Z on 2026-12-17). Building carat on their own machine with a newer Spinel, the user saw the build stop on a widened slot where a ProgramJob and an AsyncTask meet, which the pin here does not widen. The deliver workflow delivers planned changes, so this run writes the bump into one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `openspec/changes/spinel-bump-four/plan.md` (change spinel-bump-four, branch chore/spinel-bump-four), with its `.openspec.yaml` (`skip_specs: true`) and a short proposal.md, five tasks:
  - pin Spinel at the newest commit of its default branch when the delivery runs, gated by make analysis-budget, make metrics-compare and the 600 s verify steps, and fix in carat's code what it breaks;
  - recheck the Spinel notes, the upstream probes of docs/deferred.md, and the concurrency facts at the new pin;
  - drop every workaround the new pin no longer needs, each with a test;
  - adopt the new Spinel support where it makes carat's code simpler, each with a test and every benchmark within its budget;
  - find and fix test first the slot where a ProgramJob and an AsyncTask meet, delivered inside the first task right after the pin moves.
- Record the order in the Decisions of `docs/queue-feature.md`: spinel-bump-four next, before use-case-readers-language and the rest of its chain.

## Out of scope

- Any delivery, code, Makefile line, or pin. The contributor confirms the newest Spinel commit when the delivery runs.
- Backlog, queue, and deferred entries: none holds the bump, so none moves at planning.
- Anything sent to Spinel or its maintainers (the user's decision of 2026-12-14).

## Impact

- `openspec/changes/spinel-bump-four/` (new) and `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`).
