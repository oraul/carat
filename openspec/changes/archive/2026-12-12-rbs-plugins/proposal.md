# Proposal: full RBS coverage of the plugin layer

## Why

The user asked on 2026-12-11 for full RBS coverage ("Let's focus on full RBS") with the strict checks on so that nothing is forgotten again ("And make strict the RBs, so this way we avoid forgetting things"). Spinel types a method's parameters once for the whole program, so a slot the plugins widen is widened for every test and for the editor. The sprint file is `docs/sprints/sprint.20261211T110415Z.md`, the sixth of the RBS sprints: it types `carat/plugins/`, `carat/plugin_api.rb`, `carat.rb`, and `carat/version.rb`, then adds them to both scopes of the guard that rbs-foundations built (`RBS_WIDEN_SCOPE` and `RBS_STRICT_SCOPE`), so every compile fails on a slot widened or a signature contradicted there. This change adds no editor behavior.

## What Changes

- The widening scope names the layer, and the plugins, the plugin API, `carat.rb`, and `carat/version.rb` are typed until no widened slot that carat's code controls starts there, for `bin/carat.rb`, the test runner, and the test programs measured: every void method that Spinel widened ends in `nil`, an empty literal that reaches a pinned slot is typed, and a list of program objects is a class with a typed reader (task 1).
- What stays, the slots Spinel makes itself and the ones an untyped caller in another layer starts, is one entry of `docs/sprints/deferred.md`, with counts; the design records the baseline rows, the `--warn-widen` count, and the reasoned `untyped` count before and after (task 1).
- The strict scope names the layer, and no `--strict-rbs` error is located in it or names it; every `untyped` left in its signatures carries its reason and the count in `test/lint.rb` goes down or stays (task 2).

## Capabilities

None: no editor behavior changes (`skip_specs`).

## Out of scope

- The other layers (domain, use cases, adapters, drivers) and the test programs: their own RBS sprints. A slot an untyped caller of another layer starts is counted where it starts.
- The Spinel bump to 5d4a2888, held by the user until every RBS sprint has merged.
- A Spinel change: what needs one goes with its figures to `docs/sprints/deferred.md`.
