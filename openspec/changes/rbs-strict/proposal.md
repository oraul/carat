# Proposal: strict RBS in every compile

## Why

The user asked on 2026-12-11 for full RBS coverage with the strict checks on so that nothing is forgotten again ("And make strict the RBs, so this way we avoid forgetting things"). The layer sprints each typed their layer and added its paths to two lists of the guard (`RBS_WIDEN_SCOPE`, `RBS_STRICT_SCOPE`); this is the last of them. The sprint file is `docs/sprints/sprint.20261211T110416Z.md`: the scopes give way to the whole program, so every compile carat runs fails on a widened slot or a `--strict-rbs` error wherever it starts or is located, and the conventions and the notes say the rule. This change adds no editor behavior.

## What Changes

- The guard (`tools/spinel_warnings.sh`) has no scope: a slot `--warn-widen` prints fails the build wherever its chain starts, a `--strict-rbs` error fails it wherever it is located or whether it has a place, and a build is never compiled again without the flag. Only the slots Spinel makes itself, the ones of a signature that says `untyped`, and the ones born in a file bundled with the toolchain (`lib/spinel/`) are counted apart, as before. The Makefile defines no scope and refuses one (task 1).
- Every compile carat runs carries `--warn-widen` and `--strict-rbs` and goes through the guard: the ones of the Makefile already do, and so do the repeat compile of the analysis budget, `make analysis-budget`, `make build-baseline`, `make widen-origins`, and the header generator (`tools/spinel/gen_respond_to_tables.rb`, a program no layer named, whose signatures were contradicted six times and are fixed) (task 2).
- A check run by `make tools-test` compiles a probe that widens a slot and one that contradicts a signature, through the Makefile's flags and the guard, and fails unless each fails, so the strictness cannot be dropped silently (task 2).
- `docs/conventions.md` and `docs/spinel-notes.md` say the rule; the notes record the baseline rows at the pin, the `--warn-widen` count from 1,169 to 0, and how the phases the bump regressed moved with the typing; `ANALYSIS_ROUNDS` is tightened where the figures allow (task 3).

## Capabilities

None: no editor behavior changes (`skip_specs`).

## Out of scope

- The Spinel bump to 5d4a2888, held by the user until after compile-root-cause; every figure names its pin (d6d4a5f0).
- The typing of `Manifest#bindings` that the root-cause council proposes (task 3 of compile-root-cause): at this base no compile is refused, see the design.
- A Spinel change: what needs one goes with its figures to `docs/sprints/deferred.md`.
