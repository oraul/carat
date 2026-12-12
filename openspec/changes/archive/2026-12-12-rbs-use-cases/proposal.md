# Proposal: the use cases and the ports typed for full RBS

## Why

The user asked on 2026-12-11 for full RBS coverage ("Let's focus on full RBS"), by layer, with the strict checks on so that nothing is forgotten again ("And make strict the RBs, so this way we avoid forgetting things"). Spinel types a method's parameters once for the whole program, so a slot a use case widens to `untyped` is widened for every caller and every test, and the analysis pays for it in re-narrowing rounds. rbs-foundations built the tools (the baseline target, the origin counts, the scoped guard, the reasons on `untyped`) and typed the test helpers; this change types the next layer, `carat/use_cases/` (212 files, 1,041 defs at planning) and `carat/ports/` (11 files, 71 defs), and puts both paths in both scopes of the guard, so every compile fails from then on on a slot widened or a signature contradicted there. The sprint file is `docs/sprints/sprint.20261211T110413Z.md`. This change adds no editor behavior.

## What Changes

- Both scopes of the guard name `carat/use_cases/` and `carat/ports/` (tasks 1.1 and 5.1), and a test of the layer, `tools/rbs_use_cases_test.sh`, holds the rule: no widened slot that carat's code controls starts in the layer and no `--strict-rbs` error is located there, for a test program compiled with the guard's own flags.
- The slots Spinel widens in the layer are typed away (tasks 2.1 to 4.1): the methods of the plugin host's queue and of the key handler that end in a bare return, a modifier, or a push answer a mix of kinds and now end in `nil`; the process and async answers a program read or job takes untyped are read through pinned instance variables; a job is handed to the async port as its base type; a list of program objects is read through a typed reader that takes no list; the answers of the file port are converted where they cross into the layer; the bases of the action and ex handlers answer an Outcome.
- The one `--strict-rbs` error located in the layer is fixed (task 5.2), and the reasoned `untyped` of the layer went down and the count the lint holds with it (task 5.3).
- What the typing leaves (the slots Spinel makes and the ones an untyped caller in another sprint's paths starts) is one entry of `docs/sprints/deferred.md` (task 6.1); the design records the layer's counts, the baseline rows before and after, and the figures taken while the other RBS sprints were open (task 6.2); the notes and the map say what was learned (task 6.3).

## Capabilities

None: no editor behavior changes (`skip_specs`).

## Out of scope

- The domain, the adapters, the drivers, the plugins, and the tests: the other RBS sprints, which run in parallel with this one by the user's decision, each in its own paths.
- A Spinel change: what needs one goes with its figures to `docs/sprints/deferred.md`.
