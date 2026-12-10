# Proposal: the second Spinel bump

## Why

The user asked on 2026-12-09 for a second Spinel bump, after the backlog sweep. The pin moves from 13ec4862 (2026-12-02) to d6d4a5f06dde0e9d452227096c5278f04d82596a, the newest commit of Spinel's default branch when the delivery ran (2026-12-10), so the fixes and library support since the old pin reach carat, and the notes, the concurrency facts, and the workarounds that rest on the old pin are judged again at the new one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it moves a toolchain pin and rewrites documents and tests, and changes no editor behavior.

- Change `SPINEL_REF` in the Makefile to the new commit, regenerate the vendored respond-to header with `make spinel-header` (porting the generator when Spinel's script changed), and fix in carat's code every build, test, diagnose, and bench failure or warning the new Spinel brings; record the compile time of `make test-build` and `make diagnose` beside the old pin's.
- Recheck every note of `docs/spinel-notes.md` that names a Spinel commit or a measurement at the new pin, and rewrite each note whose fact changed; confirm each concurrency fact of `docs/architecture.md` against Spinel's sources at the new pin.
- Remove the workarounds the new Spinel no longer needs, each with the test row that fails first, and keep and record those whose pitfall still holds.

## Out of scope

- Pinning an older Spinel, or raising a budget, to avoid a failure: a failure is fixed in carat's code.
- Any item of a queue line or a backlog file: none holds the bump, and `docs/sprints/deferred.md` stays as it is.

## Docs left unchanged

- CLAUDE.md: unchanged, the bump moves a toolchain pin and changes no hard rule, workflow step, or command.
- docs/conventions.md: unchanged, no make target is added or removed and the stack rules stay.
- docs/workflow.md: unchanged, the workflow's steps are not touched.

## Impact

- `Makefile`, `tools/spinel/`, `tools/spinel_pin_test.sh`, `tools/tools_test.sh`, `docs/spinel-notes.md`, `docs/architecture.md`, and `carat/` and `test/` where a workaround goes or a failure is fixed.
- No delta specs (`skip_specs: true`).
