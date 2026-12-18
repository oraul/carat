feat(rbs): fail every compile on a widened slot or a strict error

## Summary

Makes every compile carat runs fail on a widened slot or a strict-rbs error, wherever it starts or is located, with no scope left in the guard or the Makefile. The layer sprints each typed their layer and added its paths to two scope lists, so anything outside them could regress unseen; with the whole program typed, the scopes are dropped so nothing is forgotten again.

---

## Changes

- Remove the widening and strict scopes from the guard and the Makefile: a slot or a strict-rbs error fails the build anywhere, a refused compile is a failed build named by its errors and is never compiled again without the flag, and the Makefile refuses a run that sets either scope variable.
- Count apart only the slots Spinel makes itself, the ones of a signature that says untyped, and the ones born in files bundled with the toolchain under lib/spinel, with the path anchored to the toolchain so carat code never hides behind the rule.
- Keep the widening scope only behind the explicit counting mode check --count-scope, which the measuring groups of the layer test scripts pass; check and run ignore the environment variable.
- Pass both flags through the guard in every compile carat runs: the analysis budget, build-baseline, widen-origins, make profile, and the header generator, whose signatures were contradicted six times and are fixed.
- Add three probes under tools/probes and tools/rbs_probes.sh, run by make tools-test, that compile a widening probe, a contradicting probe, and a clean probe, so a dropped flag or a returning scope turns the check red; the check is skipped with a message when no compiler is installed.
- Document the rule in docs/conventions.md and docs/spinel-notes.md, with the baseline rows, the widened counts per root, and the phases the bump regressed, before and after the typing, every figure naming its pin d6d4a5f0.
- Tighten ANALYSIS_ROUNDS from 2 to 1, the one re-narrowing round both measured roots need.
- Record the slots born in the toolchain's bundled files in docs/sprints/deferred.md with counts per root and pin, and add the new files to docs/codebase-map.md.
- Add tools/rbs_strict_test.sh with the groups of this change and wire its compile-free groups into tools/tools_test.sh, and adapt the layer test scripts to the scopeless guard.

---

## Testing

- Run sh tools/workflow.sh tdd on the branch in a throwaway worktree: every red and fix pair of the tasks was confirmed, and the run exited 0.
- Run the compile-free groups of tools/rbs_strict_test.sh (docs-rule, deferred, figures, tighten, wired) on the final head, all pass.
- Measure the baseline rows, the widened counts of ten roots, and the analysis phases on Spinel d6d4a5f0, before and after the typing, each tree compiled alone; the failing count is 0 for every root after.
- Run the security review of the worktree diff, whose last round found nothing open.
- Run the code review of the worktree diff in rounds, whose findings became tasks 4.1 to 4.11, each closed test first, and whose last round found nothing open.
- Run BASE=origin/main sh tools/gates.sh pr-body on this body, which passes.

---

## Notes

No editor behavior changes, so the change has no delta spec. The Spinel bump to 5d4a2888 stays held until after compile-root-cause, so no figure is taken there. The root-cause refusal of the runner's strict-rbs compile that the council traced to the untyped Manifest bindings is not reproduced at this base: no compile is refused, the one program that was is the header generator, which this change types, so the typing of the bindings (task 3 of compile-root-cause) is left to that sprint and no row is relaxed. The slots born in the bundled files wait for a Spinel change and are recorded in docs/sprints/deferred.md.
