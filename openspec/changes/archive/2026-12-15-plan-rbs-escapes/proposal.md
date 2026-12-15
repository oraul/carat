# Proposal: plan rbs-escapes, a check that nothing escaped the RBS typing

## Why

On 2026-12-14 the user asked why compile-root-cause took so long, then said: "Do also a check if nothing escaped from adding rbs". The session audited main 6ac9947b at Spinel d6d4a5f0, read-only:

- The reasoned-untyped budgets hold exactly.
- Fifteen records (ten in carat/, five in test/) pin none or only some of their Data or Struct members, and lint does not ask them to.
- The editor root counts 1,172 widened slots apart and never fails them. Hundreds of these are carat's own: untraced at signed methods, never bound, synthesized returns, `# @rbs skip` returns, and abstract base methods whose return is only in prose. Nothing stops their number from growing.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `openspec/changes/rbs-escapes/plan.md`, rbs-escapes (5 tasks, change rbs-escapes, branch chore/rbs-escapes), with its `.openspec.yaml` (`skip_specs: true`) and a short proposal.md:
  - task 1: classify every counted-apart slot of bin/carat.rb and of the runner by cause, with figures and the pin;
  - task 2: pin every Data and Struct member of carat/, test/, bench/, and bin/, and make lint fail an unpinned one;
  - task 3: close the carat-side classes a signature can close, and measure the analysis before and after;
  - task 4: add a ratchet per root on the carat-side counts that stay counted apart;
  - task 5: record in docs/deferred.md, with figures, what only Spinel can change.
- The delivery runs after use-case-readers. It never runs beside another delivery that changes the Makefile, if it changes the Makefile itself.

## Out of scope

- Any delivery, measurement, or code change. The plan does those.
- Backlog, queue, and deferred entries: none holds this work, so none moves. The deferred entries this work meets stay where they are.
- Anything sent to Spinel or its maintainers.

## Impact

- One new planned change under `openspec/changes/rbs-escapes/`.
- No delta specs (`skip_specs: true`).
