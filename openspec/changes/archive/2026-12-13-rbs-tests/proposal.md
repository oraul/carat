# Proposal: full RBS coverage of the test programs, the benchmark, and bin

## Why

The user asked on 2026-12-11 for full RBS coverage with the strict checks on so that nothing is forgotten again ("And make strict the RBs, so this way we avoid forgetting things"), and for the tests to be part of it ("Maybe it can be also the test really"). Spinel types a method's parameters once for the whole program and every test is in the one runner, so an untyped argument a test hands a library method widens it for every test and for the editor. The sprint file is `docs/sprints/sprint.20261211T110411Z.md`, the second of the RBS sprints by plan and run beside the layer sprints by the user's decision: it signs every method of `test/`, `bench/`, and `bin/`, widens the lint rule of inline RBS to them, and brings the widened slots and the `--strict-rbs` errors that start there to zero, then adds those directories to both scopes of the guard that rbs-foundations built. This change adds no editor behavior.

## What Changes

- The lint rule that every method and attribute carries inline RBS, and every `untyped` its reason, reads `test/`, `bench/`, and `bin/` besides `carat/`; the programs not yet signed are named in one list that only shrinks and is empty at the end (task 1).
- Every def and attr of those programs is signed, an `untyped` only where a value is genuinely mixed, with its reason; the reasoned count of the programs is held by a budget that only goes down; docs/conventions.md and docs/spinel-notes.md say the rule (task 1).
- No widened slot that carat's code controls starts in a test program, the benchmark, or `bin/`: table values and untyped reads are converted by typed helpers before they reach a signed method, block parameters are typed, and the origin count of rbs-foundations is 0 for those directories (task 2).
- No `--strict-rbs` error is located in them or names them, and both scopes of the guard name `test/`, `bench/`, and `bin/`, so a build fails on one (task 2).
- What stays, the slots Spinel makes itself and the ones that start elsewhere, is one entry of `docs/sprints/deferred.md` with counts; the design records the baseline rows, the `--warn-widen` count, and the runner's re-narrowing rounds before and after, at the pin the sprint ends on.

## Capabilities

None: no editor behavior changes (`skip_specs`).

## Out of scope

- The layers (domain, use cases, ports, adapters, drivers, plugins): their own RBS sprints, run in parallel. A slot started by an untyped caller in another sprint's paths is counted where it starts.
- The Spinel bump to 5d4a2888, held by the user until every RBS sprint has merged.
- A Spinel change: what needs one goes with its figures to `docs/sprints/deferred.md`.
