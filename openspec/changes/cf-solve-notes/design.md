# Design: cf-solve-notes

## Context

The user asked how `cf_solve` and `cf_call` in Spinel's class-flow analysis could be changed, was told four ideas, and answered "About the cf solve, put on spinel notes", then decided "do not send anything to spinel". The change records the four ideas in `docs/spinel-notes.md` as local notes. It changes no code, no Makefile, no budget, and no Spinel pin; carat never pins a patched or forked Spinel.

## The facts read locally

Spinel's sources at d6d4a5f0 were read in the local checkout and never changed: `an_cls_facts` (src/analyze_cls.c) runs `cf_solve` three times, the closed directed walk, the open one, and the unified one, and meets the three results with `cf_meet_into`. Each solve's round loop (`CF_ROUNDS` 64) calls `cf_node` on every node of the graph each round, skipping only the scopes of dead protocols (`f.dead`), then runs the method tails; it does not skip the scopes `compute_reachable` (src/analyze.c) left unreached, though reachability is computed before `an_cls_facts` runs. The figures (a local scratch experiment outside the repository, carat main 2d472b65, `-c -O 0 --warn-widen --strict-rbs`) are the ones of the plan, quoted by the note with their pin.

## Decisions

- One bullet in the section "Analysis, tests, and the runner", the last item of the section, after the baseline table, so that it sits directly before the section "The compile root cause" that holds the root-cause note (at main the root-cause note has a section of its own, not a bullet of this one). The section's other bullets and the baseline table stay as they are.
- The note names S5 of `docs/deferred.md` for idea 1 instead of repeating it, and the narrow loading of task 3 of the change compile-root-cause (narrower loads) as carat's own lever for the same cost.
- The citation of the finished sprint file in the plan is plain text for a deleted file; the note cites functions of Spinel by name, since line numbers move with the pin.
- The test is a tools test, `tools/cf_solve_notes_test.sh`, with the groups note, ideas, links, and wired, run by `make tools-test` through rows of `tools/tools_test.sh`, and listed in `docs/codebase-map.md`. It reads documents only, so it needs no toolchain.
- tools-test-speed runs beside this change and owns the Makefile and the tools; this change adds one test script and its rows and edits no other tool.

## Risks

- The figures are from one machine and two runs each; the note says so, and says which are "not measured".
- Spinel's soundness for idea 1 is open (Spinel sets the reachable flag at 14 later sites); the note says so as what is unknown.
