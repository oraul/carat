# Proposal: rbs-escapes, the plan of sprint 20261215T021027Z

## Why

On 2026-12-14 the user asked "Do also a check if nothing escaped from adding rbs". A read-only audit found two gaps. Record members need no pin. The editor's 1,172 counted-apart slots include carat-side ones that nothing holds.

## What Changes

The plan is `openspec/changes/rbs-escapes/plan.md`, 5 tasks, delivered on branch chore/rbs-escapes, by the user's order of 2026-12-15 right after make-test-workflow and before verify-speed and use-case-readers (design, Context):

- classify every counted-apart slot by cause;
- pin every record member, and make lint fail an unpinned one;
- close what a signature can close, measured before and after;
- add a ratchet per root on the carat-side counts;
- defer what only Spinel can change, with its figures.

Planning only: it changes no editor behavior, so `.openspec.yaml` holds `skip_specs: true`.
