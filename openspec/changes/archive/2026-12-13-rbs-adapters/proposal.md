# Proposal: full RBS coverage of the adapters and the drivers

## Why

The user asked on 2026-12-11 for full RBS coverage ("Let's focus on full RBS"), with the strict checks on so that nothing is forgotten again ("And make strict the RBs, so this way we avoid forgetting things"), by layer. This is the layer sprint of `carat/adapters/` (32 files) and `carat/drivers/` (10 files), the fifth of the seven RBS sprints (`docs/sprints/sprint.20261211T110414Z.md`); rbs-foundations built the baseline target, the origin count, the scoped guard, and the reasons on untyped. Spinel types a method's parameters once for the whole program, so a slot an untyped value widens in the adapters is widened for every test of the runner, and the analysis pays for it with re-narrowing rounds. The user decided on 2026-12-11 and 2026-12-12 that this sprint runs in parallel with rbs-use-cases, rbs-plugins, and rbs-domain, each in its own layer, and that the Spinel bump to 5d4a2888 is held until every RBS sprint has merged. This change adds no editor behavior.

## What Changes

- Every slot Spinel widens to `untyped` that starts in `carat/adapters/` or `carat/drivers/` and that carat's code controls is typed away, for `bin/carat.rb`, the test runner, and the test programs measured: a method that ends in a statement of a kind of its own ends in `nil`, a port method's family declares its return, the two ends of a pipe are read through typed locals, a queue is typed, and a JSON value is converted to a typed value at the boundary (task 1).
- The widening scope of the guard names both directories, so every compile fails on a slot that starts there again (task 1).
- Every `--strict-rbs` error located in the two directories is fixed, the signature or the code, whichever is wrong, with a row where the behavior was wrong, and the strict scope names both directories (task 2).
- What is left (the slots Spinel makes itself, the ones of a signature that says `untyped`, the ones an untyped caller in another layer starts) is recorded with counts in `docs/sprints/deferred.md`, and the design records the layer's `--warn-widen` count, its reasoned `untyped` count, and the baseline rows before and after.

## Capabilities

None: no editor behavior changes (`skip_specs`).

## Out of scope

- The other layers (domain, use cases, plugins), the test programs, and the strict switch everywhere: the other RBS sprints.
- The Spinel bump to 5d4a2888 and any Spinel change: what needs one goes with its figures to `docs/sprints/deferred.md`.

## Documents left as they are

- CLAUDE.md: unchanged, the Makefile edit only widens two scope lists with two directories; no command, target, or rule changes.
- docs/conventions.md: unchanged, no target is added or removed, and the command list stays as it is.
- docs/workflow.md: unchanged, no step of the workflow changes.
