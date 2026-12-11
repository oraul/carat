# Proposal: the third Spinel bump

## Why

The user asked on 2026-12-10 for a third Spinel bump ("Only a next bump please, maybe this next bump can improve a bit more our code"), and on 2026-12-11 asked for it to be delivered so that the container work waiting on it can use it once it is merged. The pin moves from d6d4a5f06dde0e9d452227096c5278f04d82596a to 5d4a28885c4a22bf633db91e758fa282afafa9c6, the newest commit of Spinel's default branch when the delivery ran, so the fixes and library support since the old pin reach carat, and the notes, the concurrency facts, and the workarounds that rest on the old pin are judged again at the new one. A probe of 2026-12-11 showed the analysis of a large editor test compiling in 97 s at the newer Spinel where the old pin ran past 280 s.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it moves a toolchain pin and rewrites documents and tests, and changes no editor behavior.

- Change `SPINEL_REF` in the Makefile to the new commit, confirm the vendored respond-to header with `make spinel-header` (porting the generator when Spinel's script changed), and fix in carat's code every build, test, diagnose, and bench failure or warning the new Spinel brings; record the compile time of `make test-build` and `make diagnose` beside the old pin's.
- Record in the Spinel notes, at the old pin and at the new one, the baseline a later sprint on the build-time bottlenecks starts from: the `SP_TIMING=1` phase figures and the size of the generated C for one editor test and for the runner's build, cold and with a warm cache. This change measures and records; it chases no bottleneck.
- Recheck every note of `docs/spinel-notes.md` that names a Spinel commit or a measurement at the new pin, and rewrite each note whose fact changed; confirm each concurrency fact of `docs/architecture.md` against Spinel's sources at the new pin.
- Remove the workarounds the new Spinel no longer needs, each with the test row that fails first, and keep and record those whose pitfall still holds.
- Confirm the library support the new Spinel brings (the array set operations, join, flatten!, compact, transpose, gsub with a hash, sprintf, Integer.sqrt, the const_defined? mixin splice) with a reduced probe each, and judge each place it could make carat's code simpler: none is adopted, since a rewrite that keeps behavior has no row that can fail first, and the places left go to `docs/sprints/deferred.md`.

## Out of scope

- Pinning an older Spinel, or raising a budget, to avoid a failure: a failure is fixed in carat's code.
- Chasing the build-time bottlenecks: a separate sprint analyses them after this bump merges; this change records only the baseline.
- The containers log view, the log grep, and the wide finder: they wait on this bump.
- Any item of a queue line or a backlog file other than the notes' own open entries a removal closes: none holds the bump, and `docs/sprints/deferred.md` gains only the entry of the sprint's task 4 (the adoption places left) and no other.

## Docs left unchanged

- CLAUDE.md: unchanged, the bump moves a toolchain pin and changes no hard rule, workflow step, or command.
- docs/conventions.md: unchanged unless task 4 finds a rule a supported method now contradicts; no make target is added or removed.
- docs/workflow.md: unchanged, the workflow's steps are not touched.

## Impact

- `Makefile`, `tools/spinel/`, `tools/spinel_pin_test.sh`, `tools/tools_test.sh`, `docs/spinel-notes.md`, `docs/architecture.md`, `docs/backlog/docs/spinel-notes.md.md`, and `carat/` and `test/` where a workaround goes, a support is adopted, or a failure is fixed.
- No delta specs (`skip_specs: true`).
