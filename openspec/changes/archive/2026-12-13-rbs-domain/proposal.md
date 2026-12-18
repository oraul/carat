# Proposal: full RBS coverage of the domain layer

## Why

The user asked on 2026-12-11 for full RBS coverage ("Let's focus on full RBS"), by layer, with the strict checks on so that nothing is forgotten again ("And make strict the RBs, so this way we avoid forgetting things"). Spinel types a method's parameters once for the whole program and every test is in the one runner, so a slot widened to `untyped` in `carat/domain/` is widened for every test, and the Spinel bump to 5d4a2888 made the analysis of such slots expensive. The sprint file is `docs/sprints/sprint.20261211T110412Z.md`; rbs-foundations (merged as 50b97154) added the guard, its two scopes, the baseline target, and the origin counter this change uses.

## What Changes

- Every slot Spinel widens to `untyped` that carat's code controls and that starts in `carat/domain/` is typed away: a void method ends in `nil`, a result that could be `nil` or a value is a typed record or a typed pair of readers, a value read from the parsed JSON or a manifest is converted once at the boundary, and the one reader of a parsed value stays untyped with its reason (task 1). The guard's widening scope names `carat/domain/`, so every compile fails on a slot widened there.
- The guard's strict scope names `carat/domain/`, so every compile fails on a `--strict-rbs` error located there; none is located there at d6d4a5f0, and the errors a call in another layer raises against a signature of the layer are left to that layer's sprint (task 2).
- The guard counts a widened slot whose one located note passes a parameter that a signature declares untyped with a reason (the four `__cond0` slots of the JSON writer) as declared untyped, apart, by a rule that names that kind of chain (task 7).
- The design records the baseline rows and the layer's counts before and after, the analysis seconds, and the runner's re-narrowing rounds; `docs/sprints/deferred.md` records what the guard leaves out, with counts.

## Capabilities

None: no editor behavior changes (`skip_specs`).

## Out of scope

- The use cases, the ports, the adapters, the drivers, the plugins, and the test programs: the other RBS sprints. A slot a caller there starts is counted where it starts.
- The Spinel bump to 5d4a2888: held by the user's decision until every RBS sprint has merged.
- A Spinel change: what needs one goes with its figures to `docs/sprints/deferred.md`.
