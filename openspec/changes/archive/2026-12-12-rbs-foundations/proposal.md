# Proposal: the foundations of full RBS coverage

## Why

The user asked on 2026-12-11 for full RBS coverage ("Let's focus on full RBS"), with the strict checks on so that nothing is forgotten again ("And make strict the RBs, so this way we avoid forgetting things"), and asked whether the tests themselves widen the library ("Maybe it can be also the test really"). Spinel types a method's parameters once for the whole program and every test is in the one runner, so a slot a test widens is widened for all of them, and the Spinel bump to 5d4a2888 made that expensive (the runner's analysis 643 s against 179 s at d6d4a5f0). The sprint file is `docs/sprints/sprint.20261211T110410Z.md`, the first of seven RBS sprints: it builds the tools every later one measures and guards with, and types the one side every test goes through. This change adds no editor behavior.

## What Changes

- `make build-baseline` prints the build-time baseline rows of the bump (one test and the runner, cold, warm, and after a one-line edit made in a copy of the tree) with the `--warn-widen` count, the same way for every sprint (task 1).
- A counting script reads `--warn-widen`'s output and prints the widened slots per file and per origin, split into test and its helpers against carat's own code, and the design records the numbers at both pins and the order of the remaining RBS sprints (task 2).
- Every Spinel compile carat runs passes `--warn-widen` and `--strict-rbs` and fails on a widened slot or a strict-rbs error located in the scope, two lists of path prefixes a layer adds itself to; one outside the scope is counted and printed (task 3).
- Lint requires a short reason on every `untyped` in a signature under `carat/` and holds the count of reasons so it only goes down (task 4).
- The guard counts a widened slot where its chain starts, not where it is located, and names the kinds of slot Spinel makes itself (the splat parameters it adds, a chain with no place, a value with no typed form) and leaves them out of its count, printed apart; the test harness, the test support, and the doubles are typed so no widened slot that carat's code controls starts there, both scopes name them, and the slots left (Spinel's own, and the ones an untyped caller elsewhere starts) are one entry of `docs/sprints/deferred.md` (task 5).

## Capabilities

None: no editor behavior changes (`skip_specs`).

## Out of scope

- The RBS of the test programs, the layers, the plugins, and the strict switch everywhere: the six sprints after this one.
- A Spinel change: what needs one goes with its figures to `docs/sprints/deferred.md`.
