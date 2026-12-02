# Proposal: bump Spinel to the head of its master branch

## Why

The user asked on 2026-12-02 for a Spinel bump to land before the async sprint. The pin moves from 2f6c2486 to 13ec4862, about 2876 commits later, so the fixes and library support since the old pin reach carat, and the notes, the concurrency facts, and the workarounds that rest on the old pin are judged again at the new one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it moves a toolchain pin and rewrites documents and tests, and changes no editor behavior.

- Change `SPINEL_REF` in the Makefile to 13ec4862e649cb93f58a39ba544812982b5f367f, regenerate the vendored respond-to header with `make spinel-header`, and fix in carat's code every build, test, diagnose, and bench failure the new Spinel brings; record the compile time of `make test-build` and `make diagnose` beside the old pin's.
- Recheck every note of `docs/spinel-notes.md` that names a Spinel commit or a measurement at the new pin, and rewrite each note whose fact changed.
- Record in `docs/architecture.md` the concurrency facts checked at 13ec4862: Ractor has no runtime, the fiber scheduler is not supported, Spinel threads run in parallel on an M:N scheduler.
- Remove the workarounds the new Spinel no longer needs, each with the test row that keeps its behavior, and add the missing rows for the guards that stay: the queue `HandleKey#dispatch` returns, the `Utf8.boundary` guards, `KeyNotation`'s `when Key::INSERT`, a lint rule for `byteindex` offsets, typed records for two lint helpers, and typed readers for the language gateway and `SymbolOutline`.

## Out of scope

- Pinning an older Spinel to avoid a failure: a failure is fixed in carat's code.
- The async sprint, which this lands before; carat's concurrency stays threads and queues.
- The feature hold of 2026-11-23 for other sprints.

## Docs left unchanged

- CLAUDE.md: unchanged, the bump moves a toolchain pin and changes no hard rule, workflow step, or command of the process.
- docs/conventions.md: unchanged, no make target is added or removed and the stack rules stay.
- docs/workflow.md: unchanged, the workflow's steps are not touched.

## Impact

- `Makefile`, `tools/spinel/`, `docs/spinel-notes.md`, `docs/architecture.md`, `carat/` and `test/` where a workaround goes or a failure is fixed, `tools/spinel_pin_test.sh`.
- No delta specs (`skip_specs: true`).
